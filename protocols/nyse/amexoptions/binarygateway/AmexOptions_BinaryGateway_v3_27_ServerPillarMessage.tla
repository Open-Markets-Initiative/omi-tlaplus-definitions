-------- MODULE AmexOptions_BinaryGateway_v3_27_ServerPillarMessage --------
(***************************************************************************)
(* New York Stock Exchange Binary Gateway v3.27                            *)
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
(* Note: Server Message is chosen by the Msg Type each of its messages     *)
(* begins with: those 2 bytes are read at offset 0 before one is picked,   *)
(* and each message states its own.                                        *)
(*                                                                         *)
(* Note: Server Sequenced Message is framed by Seq Msg Length, which       *)
(* states the 4 bytes of Seq Msg Header beside it and the message that     *)
(* follows: the choice is read from that many bytes and must take them     *)
(* all.                                                                    *)
(*                                                                         *)
(* Note: Underlying Symbol Reference Data Message is as wide as Seq Msg    *)
(* Length says, which is the frame it is read from.                        *)
(*                                                                         *)
(* Note: Series Reference Data Message is as wide as Seq Msg Length says,  *)
(* which is the frame it is read from.                                     *)
(*                                                                         *)
(* Note: Minimum Price Variant Class Reference Data Message is as wide as  *)
(* Seq Msg Length says, which is the frame it is read from.                *)
(*                                                                         *)
(* Note: Minimum Price Variant Level Reference Data Message is as wide as  *)
(* Seq Msg Length says, which is the frame it is read from.                *)
(*                                                                         *)
(* Note: Mpid Configuration Message is as wide as Seq Msg Length says,     *)
(* which is the frame it is read from.                                     *)
(*                                                                         *)
(* Note: Options Market Maker Symbol Appointment Reference Data Message is *)
(* as wide as Seq Msg Length says, which is the frame it is read from.     *)
(*                                                                         *)
(* Note: Session Configuration Acknowledgement Message is as wide as Seq   *)
(* Msg Length says, which is the frame it is read from.                    *)
(*                                                                         *)
(* Note: Seq Msg Length frames this record, so it is as long as what the   *)
(* record holds: 137 carries none of them, and each of the others states   *)
(* its own length.                                                         *)
(*                                                                         *)
(* Note: Order And Cancel Replace Acknowledgement Message is as wide as    *)
(* Seq Msg Length says, which is the frame it is read from.                *)
(*                                                                         *)
(* Note: Bulk Quote Acknowledgment Type 294 Message is as wide as Seq Msg  *)
(* Length says, which is the frame it is read from.                        *)
(*                                                                         *)
(* Note: Bulk Quote Acknowledgment Message is as wide as Seq Msg Length    *)
(* says, which is the frame it is read from.                               *)
(*                                                                         *)
(* Note: Order Single Complex Modify Cancel Request Acknowledgment And     *)
(* Urout Message is as wide as Seq Msg Length says, which is the frame it  *)
(* is read from.                                                           *)
(*                                                                         *)
(* Note: Order Priority Update Acknowledgment Message is as wide as Seq    *)
(* Msg Length says, which is the frame it is read from.                    *)
(*                                                                         *)
(* Note: Seq Msg Length frames this record, so it is as long as what the   *)
(* record holds: 136 carries none of them, and each of the others states   *)
(* its own length.                                                         *)
(*                                                                         *)
(* Note: Execution Report Message is as wide as Seq Msg Length says, which *)
(* is the frame it is read from.                                           *)
(*                                                                         *)
(* Note: Trade Bust Correct Message is as wide as Seq Msg Length says,     *)
(* which is the frame it is read from.                                     *)
(*                                                                         *)
(* Note: Application Layer Reject Message is as wide as Seq Msg Length     *)
(* says, which is the frame it is read from.                               *)
(*                                                                         *)
(* Note: Risk Control Acknowledgement Message is as wide as Seq Msg Length *)
(* says, which is the frame it is read from.                               *)
(*                                                                         *)
(* Note: Risk Control Alert Message is as wide as Seq Msg Length says,     *)
(* which is the frame it is read from.                                     *)
(*                                                                         *)
(* Note: Complex Series Request Acknowledgement Message is as wide as Seq  *)
(* Msg Length says, which is the frame it is read from.                    *)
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
(* Login Response, framed by Msg Length                                    *)
(***************************************************************************)

LoginResponse ==
    [ username : Sample(16),
      status   : Sample(1) ]

EncodeLoginResponseBody(message) ==
    message.username
        \o message.status

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeLoginResponse(message) ==
    LET body == EncodeLoginResponseBody(message)
    IN  EncodeUIntLE(514, 2) \o EncodeUIntLE(Len(body) + 4, 2) \o body

DecodeLoginResponse(bytes) ==
    LET msgType == ReadUIntLE(bytes, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET length == ReadUIntLE(msgType.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET username == ReadBytes(framed, 16) IN IF ~username.ok THEN Fail ELSE
    LET status == ReadBytes(username.rest, 1) IN IF ~status.ok THEN Fail ELSE
    IF status.rest # << >> THEN Fail ELSE
    Ok([ username |-> username.value,
         status   |-> status.value ], beyond)

ZeroLoginResponse ==
    [ username |-> [i \in 1 .. 16 |-> 0],
      status   |-> [i \in 1 .. 1 |-> 0] ]

(* Login Response at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponse ==
    { ZeroLoginResponse }
        \cup { [ZeroLoginResponse EXCEPT !.username = one] : one \in Sample(16) }
        \cup { [ZeroLoginResponse EXCEPT !.status = one] : one \in Sample(1) }

(***************************************************************************)
(* Stream Id: 8 bytes                                                      *)
(***************************************************************************)

StreamId ==
    [ sess  : Sample(4),
      value : Sample(4) ]

EncodeStreamId(message) ==
    message.sess
        \o message.value

DecodeStreamId(bytes) ==
    LET sess == ReadBytes(bytes, 4) IN IF ~sess.ok THEN Fail ELSE
    LET value == ReadBytes(sess.rest, 4) IN IF ~value.ok THEN Fail ELSE
    Ok([ sess  |-> sess.value,
         value |-> value.value ], value.rest)

ZeroStreamId ==
    [ sess  |-> [i \in 1 .. 4 |-> 0],
      value |-> [i \in 1 .. 4 |-> 0] ]

(* Stream Id at zero, then each field in turn at the values it is checked at *)
CheckedStreamId ==
    { ZeroStreamId }
        \cup { [ZeroStreamId EXCEPT !.sess = one] : one \in Sample(4) }
        \cup { [ZeroStreamId EXCEPT !.value = one] : one \in Sample(4) }

(***************************************************************************)
(* Stream Avail, framed by Msg Length                                      *)
(***************************************************************************)

StreamAvail ==
    [ streamId : StreamId,
      nextSeq  : Sample(8),
      access   : Sample(1) ]

EncodeStreamAvailBody(message) ==
    EncodeStreamId(message.streamId)
        \o message.nextSeq
        \o message.access

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeStreamAvail(message) ==
    LET body == EncodeStreamAvailBody(message)
    IN  EncodeUIntLE(515, 2) \o EncodeUIntLE(Len(body) + 4, 2) \o body

DecodeStreamAvail(bytes) ==
    LET msgType == ReadUIntLE(bytes, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET length == ReadUIntLE(msgType.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET streamId == DecodeStreamId(framed) IN IF ~streamId.ok THEN Fail ELSE
    LET nextSeq == ReadBytes(streamId.rest, 8) IN IF ~nextSeq.ok THEN Fail ELSE
    LET access == ReadBytes(nextSeq.rest, 1) IN IF ~access.ok THEN Fail ELSE
    IF access.rest # << >> THEN Fail ELSE
    Ok([ streamId |-> streamId.value,
         nextSeq  |-> nextSeq.value,
         access   |-> access.value ], beyond)

ZeroStreamAvail ==
    [ streamId |-> ZeroStreamId,
      nextSeq  |-> [i \in 1 .. 8 |-> 0],
      access   |-> [i \in 1 .. 1 |-> 0] ]

(* Stream Avail at zero, then each field in turn at the values it is checked at *)
CheckedStreamAvail ==
    { ZeroStreamAvail }
        \cup { [ZeroStreamAvail EXCEPT !.streamId = one] : one \in CheckedStreamId }
        \cup { [ZeroStreamAvail EXCEPT !.nextSeq = one] : one \in Sample(8) }
        \cup { [ZeroStreamAvail EXCEPT !.access = one] : one \in Sample(1) }

(***************************************************************************)
(* Heartbeat, framed by Msg Length                                         *)
(***************************************************************************)

Heartbeat == [ empty : {0} ]  \* reads nothing of its own

EncodeHeartbeatBody(message) == << >>  \* frames no bytes of its own

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeHeartbeat(message) ==
    LET body == EncodeHeartbeatBody(message)
    IN  EncodeUIntLE(516, 2) \o EncodeUIntLE(Len(body) + 4, 2) \o body

DecodeHeartbeat(bytes) ==
    LET msgType == ReadUIntLE(bytes, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET length == ReadUIntLE(msgType.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    IF framed # << >> THEN Fail ELSE
    Ok([empty |-> 0], beyond)

ZeroHeartbeat == [empty |-> 0]

(* Heartbeat at zero, then each field in turn at the values it is checked at *)
CheckedHeartbeat == { ZeroHeartbeat }

(***************************************************************************)
(* Stream Id: 8 bytes                                                      *)
(***************************************************************************)

StreamId2 ==
    [ sess  : Sample(4),
      value : Sample(4) ]

EncodeStreamId2(message) ==
    message.sess
        \o message.value

DecodeStreamId2(bytes) ==
    LET sess == ReadBytes(bytes, 4) IN IF ~sess.ok THEN Fail ELSE
    LET value == ReadBytes(sess.rest, 4) IN IF ~value.ok THEN Fail ELSE
    Ok([ sess  |-> sess.value,
         value |-> value.value ], value.rest)

ZeroStreamId2 ==
    [ sess  |-> [i \in 1 .. 4 |-> 0],
      value |-> [i \in 1 .. 4 |-> 0] ]

(* Stream Id at zero, then each field in turn at the values it is checked at *)
CheckedStreamId2 ==
    { ZeroStreamId2 }
        \cup { [ZeroStreamId2 EXCEPT !.sess = one] : one \in Sample(4) }
        \cup { [ZeroStreamId2 EXCEPT !.value = one] : one \in Sample(4) }

(***************************************************************************)
(* Open Response, framed by Msg Length                                     *)
(***************************************************************************)

OpenResponse ==
    [ streamId : StreamId2,
      status   : Sample(1),
      access   : Sample(1) ]

EncodeOpenResponseBody(message) ==
    EncodeStreamId2(message.streamId)
        \o message.status
        \o message.access

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeOpenResponse(message) ==
    LET body == EncodeOpenResponseBody(message)
    IN  EncodeUIntLE(518, 2) \o EncodeUIntLE(Len(body) + 4, 2) \o body

DecodeOpenResponse(bytes) ==
    LET msgType == ReadUIntLE(bytes, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET length == ReadUIntLE(msgType.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET streamId == DecodeStreamId2(framed) IN IF ~streamId.ok THEN Fail ELSE
    LET status == ReadBytes(streamId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    LET access == ReadBytes(status.rest, 1) IN IF ~access.ok THEN Fail ELSE
    IF access.rest # << >> THEN Fail ELSE
    Ok([ streamId |-> streamId.value,
         status   |-> status.value,
         access   |-> access.value ], beyond)

ZeroOpenResponse ==
    [ streamId |-> ZeroStreamId2,
      status   |-> [i \in 1 .. 1 |-> 0],
      access   |-> [i \in 1 .. 1 |-> 0] ]

(* Open Response at zero, then each field in turn at the values it is checked at *)
CheckedOpenResponse ==
    { ZeroOpenResponse }
        \cup { [ZeroOpenResponse EXCEPT !.streamId = one] : one \in CheckedStreamId2 }
        \cup { [ZeroOpenResponse EXCEPT !.status = one] : one \in Sample(1) }
        \cup { [ZeroOpenResponse EXCEPT !.access = one] : one \in Sample(1) }

(***************************************************************************)
(* Stream Id: 8 bytes                                                      *)
(***************************************************************************)

StreamId3 ==
    [ sess  : Sample(4),
      value : Sample(4) ]

EncodeStreamId3(message) ==
    message.sess
        \o message.value

DecodeStreamId3(bytes) ==
    LET sess == ReadBytes(bytes, 4) IN IF ~sess.ok THEN Fail ELSE
    LET value == ReadBytes(sess.rest, 4) IN IF ~value.ok THEN Fail ELSE
    Ok([ sess  |-> sess.value,
         value |-> value.value ], value.rest)

ZeroStreamId3 ==
    [ sess  |-> [i \in 1 .. 4 |-> 0],
      value |-> [i \in 1 .. 4 |-> 0] ]

(* Stream Id at zero, then each field in turn at the values it is checked at *)
CheckedStreamId3 ==
    { ZeroStreamId3 }
        \cup { [ZeroStreamId3 EXCEPT !.sess = one] : one \in Sample(4) }
        \cup { [ZeroStreamId3 EXCEPT !.value = one] : one \in Sample(4) }

(***************************************************************************)
(* Close Response, framed by Msg Length                                    *)
(***************************************************************************)

CloseResponse ==
    [ streamId : StreamId3,
      status   : Sample(1) ]

EncodeCloseResponseBody(message) ==
    EncodeStreamId3(message.streamId)
        \o message.status

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeCloseResponse(message) ==
    LET body == EncodeCloseResponseBody(message)
    IN  EncodeUIntLE(520, 2) \o EncodeUIntLE(Len(body) + 4, 2) \o body

DecodeCloseResponse(bytes) ==
    LET msgType == ReadUIntLE(bytes, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET length == ReadUIntLE(msgType.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET streamId == DecodeStreamId3(framed) IN IF ~streamId.ok THEN Fail ELSE
    LET status == ReadBytes(streamId.rest, 1) IN IF ~status.ok THEN Fail ELSE
    IF status.rest # << >> THEN Fail ELSE
    Ok([ streamId |-> streamId.value,
         status   |-> status.value ], beyond)

ZeroCloseResponse ==
    [ streamId |-> ZeroStreamId3,
      status   |-> [i \in 1 .. 1 |-> 0] ]

(* Close Response at zero, then each field in turn at the values it is checked at *)
CheckedCloseResponse ==
    { ZeroCloseResponse }
        \cup { [ZeroCloseResponse EXCEPT !.streamId = one] : one \in CheckedStreamId3 }
        \cup { [ZeroCloseResponse EXCEPT !.status = one] : one \in Sample(1) }

(***************************************************************************)
(* Stream Id: 8 bytes                                                      *)
(***************************************************************************)

StreamId4 ==
    [ sess  : Sample(4),
      value : Sample(4) ]

EncodeStreamId4(message) ==
    message.sess
        \o message.value

DecodeStreamId4(bytes) ==
    LET sess == ReadBytes(bytes, 4) IN IF ~sess.ok THEN Fail ELSE
    LET value == ReadBytes(sess.rest, 4) IN IF ~value.ok THEN Fail ELSE
    Ok([ sess  |-> sess.value,
         value |-> value.value ], value.rest)

ZeroStreamId4 ==
    [ sess  |-> [i \in 1 .. 4 |-> 0],
      value |-> [i \in 1 .. 4 |-> 0] ]

(* Stream Id at zero, then each field in turn at the values it is checked at *)
CheckedStreamId4 ==
    { ZeroStreamId4 }
        \cup { [ZeroStreamId4 EXCEPT !.sess = one] : one \in Sample(4) }
        \cup { [ZeroStreamId4 EXCEPT !.value = one] : one \in Sample(4) }

(***************************************************************************)
(* Seq Msg Id: 16 bytes                                                    *)
(***************************************************************************)

SeqMsgId ==
    [ streamId : StreamId4,
      seq      : Sample(8) ]

EncodeSeqMsgId(message) ==
    EncodeStreamId4(message.streamId)
        \o message.seq

DecodeSeqMsgId(bytes) ==
    LET streamId == DecodeStreamId4(bytes) IN IF ~streamId.ok THEN Fail ELSE
    LET seq == ReadBytes(streamId.rest, 8) IN IF ~seq.ok THEN Fail ELSE
    Ok([ streamId |-> streamId.value,
         seq      |-> seq.value ], seq.rest)

ZeroSeqMsgId ==
    [ streamId |-> ZeroStreamId4,
      seq      |-> [i \in 1 .. 8 |-> 0] ]

(* Seq Msg Id at zero, then each field in turn at the values it is checked at *)
CheckedSeqMsgId ==
    { ZeroSeqMsgId }
        \cup { [ZeroSeqMsgId EXCEPT !.streamId = one] : one \in CheckedStreamId4 }
        \cup { [ZeroSeqMsgId EXCEPT !.seq = one] : one \in Sample(8) }

(***************************************************************************)
(* Underlying Symbol Reference Data Message: 54 bytes                      *)
(***************************************************************************)

UnderlyingSymbolReferenceDataMessage ==
    [ transactTimeU648     : Sample(8),
      symbolId             : Sample(4),
      nyseSymbol           : Sample(24),
      listedMic            : Sample(4),
      underlyingType       : Sample(1),
      maxOrderPrice        : Sample(8),
      mpvClassId           : Sample(2),
      testSymbolIndicator  : Sample(1),
      channelId            : Sample(1),
      legalWidthMultiplier : Sample(1) ]

EncodeUnderlyingSymbolReferenceDataMessage(message) ==
    message.transactTimeU648
        \o message.symbolId
        \o message.nyseSymbol
        \o message.listedMic
        \o message.underlyingType
        \o message.maxOrderPrice
        \o message.mpvClassId
        \o message.testSymbolIndicator
        \o message.channelId
        \o message.legalWidthMultiplier

DecodeUnderlyingSymbolReferenceDataMessage(bytes) ==
    LET transactTimeU648 == ReadBytes(bytes, 8) IN IF ~transactTimeU648.ok THEN Fail ELSE
    LET symbolId == ReadBytes(transactTimeU648.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET nyseSymbol == ReadBytes(symbolId.rest, 24) IN IF ~nyseSymbol.ok THEN Fail ELSE
    LET listedMic == ReadBytes(nyseSymbol.rest, 4) IN IF ~listedMic.ok THEN Fail ELSE
    LET underlyingType == ReadBytes(listedMic.rest, 1) IN IF ~underlyingType.ok THEN Fail ELSE
    LET maxOrderPrice == ReadBytes(underlyingType.rest, 8) IN IF ~maxOrderPrice.ok THEN Fail ELSE
    LET mpvClassId == ReadBytes(maxOrderPrice.rest, 2) IN IF ~mpvClassId.ok THEN Fail ELSE
    LET testSymbolIndicator == ReadBytes(mpvClassId.rest, 1) IN IF ~testSymbolIndicator.ok THEN Fail ELSE
    LET channelId == ReadBytes(testSymbolIndicator.rest, 1) IN IF ~channelId.ok THEN Fail ELSE
    LET legalWidthMultiplier == ReadBytes(channelId.rest, 1) IN IF ~legalWidthMultiplier.ok THEN Fail ELSE
    Ok([ transactTimeU648     |-> transactTimeU648.value,
         symbolId             |-> symbolId.value,
         nyseSymbol           |-> nyseSymbol.value,
         listedMic            |-> listedMic.value,
         underlyingType       |-> underlyingType.value,
         maxOrderPrice        |-> maxOrderPrice.value,
         mpvClassId           |-> mpvClassId.value,
         testSymbolIndicator  |-> testSymbolIndicator.value,
         channelId            |-> channelId.value,
         legalWidthMultiplier |-> legalWidthMultiplier.value ], legalWidthMultiplier.rest)

ZeroUnderlyingSymbolReferenceDataMessage ==
    [ transactTimeU648     |-> [i \in 1 .. 8 |-> 0],
      symbolId             |-> [i \in 1 .. 4 |-> 0],
      nyseSymbol           |-> [i \in 1 .. 24 |-> 0],
      listedMic            |-> [i \in 1 .. 4 |-> 0],
      underlyingType       |-> [i \in 1 .. 1 |-> 0],
      maxOrderPrice        |-> [i \in 1 .. 8 |-> 0],
      mpvClassId           |-> [i \in 1 .. 2 |-> 0],
      testSymbolIndicator  |-> [i \in 1 .. 1 |-> 0],
      channelId            |-> [i \in 1 .. 1 |-> 0],
      legalWidthMultiplier |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Symbol Reference Data Message at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingSymbolReferenceDataMessage ==
    { ZeroUnderlyingSymbolReferenceDataMessage }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.transactTimeU648 = one] : one \in Sample(8) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.nyseSymbol = one] : one \in Sample(24) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.listedMic = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.underlyingType = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.maxOrderPrice = one] : one \in Sample(8) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.mpvClassId = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.testSymbolIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.channelId = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingSymbolReferenceDataMessage EXCEPT !.legalWidthMultiplier = one] : one \in Sample(1) }

(***************************************************************************)
(* Series Reference Data Message: 63 bytes                                 *)
(***************************************************************************)

SeriesReferenceDataMessage ==
    [ transactTimeU648     : Sample(8),
      seriesIndex          : Sample(4),
      symbolId             : Sample(4),
      occSymbolRoot        : Sample(24),
      putOrCall            : Sample(1),
      strikePrice          : Sample(8),
      maturityDate         : Sample(8),
      contractMultiplier   : Sample(4),
      seriesType           : Sample(1),
      closingOnlyIndicator : Sample(1) ]

EncodeSeriesReferenceDataMessage(message) ==
    message.transactTimeU648
        \o message.seriesIndex
        \o message.symbolId
        \o message.occSymbolRoot
        \o message.putOrCall
        \o message.strikePrice
        \o message.maturityDate
        \o message.contractMultiplier
        \o message.seriesType
        \o message.closingOnlyIndicator

DecodeSeriesReferenceDataMessage(bytes) ==
    LET transactTimeU648 == ReadBytes(bytes, 8) IN IF ~transactTimeU648.ok THEN Fail ELSE
    LET seriesIndex == ReadBytes(transactTimeU648.rest, 4) IN IF ~seriesIndex.ok THEN Fail ELSE
    LET symbolId == ReadBytes(seriesIndex.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET occSymbolRoot == ReadBytes(symbolId.rest, 24) IN IF ~occSymbolRoot.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(occSymbolRoot.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(putOrCall.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(strikePrice.rest, 8) IN IF ~maturityDate.ok THEN Fail ELSE
    LET contractMultiplier == ReadBytes(maturityDate.rest, 4) IN IF ~contractMultiplier.ok THEN Fail ELSE
    LET seriesType == ReadBytes(contractMultiplier.rest, 1) IN IF ~seriesType.ok THEN Fail ELSE
    LET closingOnlyIndicator == ReadBytes(seriesType.rest, 1) IN IF ~closingOnlyIndicator.ok THEN Fail ELSE
    Ok([ transactTimeU648     |-> transactTimeU648.value,
         seriesIndex          |-> seriesIndex.value,
         symbolId             |-> symbolId.value,
         occSymbolRoot        |-> occSymbolRoot.value,
         putOrCall            |-> putOrCall.value,
         strikePrice          |-> strikePrice.value,
         maturityDate         |-> maturityDate.value,
         contractMultiplier   |-> contractMultiplier.value,
         seriesType           |-> seriesType.value,
         closingOnlyIndicator |-> closingOnlyIndicator.value ], closingOnlyIndicator.rest)

ZeroSeriesReferenceDataMessage ==
    [ transactTimeU648     |-> [i \in 1 .. 8 |-> 0],
      seriesIndex          |-> [i \in 1 .. 4 |-> 0],
      symbolId             |-> [i \in 1 .. 4 |-> 0],
      occSymbolRoot        |-> [i \in 1 .. 24 |-> 0],
      putOrCall            |-> [i \in 1 .. 1 |-> 0],
      strikePrice          |-> [i \in 1 .. 8 |-> 0],
      maturityDate         |-> [i \in 1 .. 8 |-> 0],
      contractMultiplier   |-> [i \in 1 .. 4 |-> 0],
      seriesType           |-> [i \in 1 .. 1 |-> 0],
      closingOnlyIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Series Reference Data Message at zero, then each field in turn at the values it is checked at *)
CheckedSeriesReferenceDataMessage ==
    { ZeroSeriesReferenceDataMessage }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.transactTimeU648 = one] : one \in Sample(8) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.seriesIndex = one] : one \in Sample(4) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.occSymbolRoot = one] : one \in Sample(24) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.maturityDate = one] : one \in Sample(8) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.contractMultiplier = one] : one \in Sample(4) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.seriesType = one] : one \in Sample(1) }
        \cup { [ZeroSeriesReferenceDataMessage EXCEPT !.closingOnlyIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Minimum Price Variant Class Reference Data Message: 46 bytes            *)
(***************************************************************************)

MinimumPriceVariantClassReferenceDataMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      mpvClassName           : Sample(20),
      mpvClassId             : Sample(2),
      rpimpv                 : Sample(8),
      luldmpv                : Sample(8) ]

EncodeMinimumPriceVariantClassReferenceDataMessage(message) ==
    message.transactTimeTimestamp8
        \o message.mpvClassName
        \o message.mpvClassId
        \o message.rpimpv
        \o message.luldmpv

DecodeMinimumPriceVariantClassReferenceDataMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET mpvClassName == ReadBytes(transactTimeTimestamp8.rest, 20) IN IF ~mpvClassName.ok THEN Fail ELSE
    LET mpvClassId == ReadBytes(mpvClassName.rest, 2) IN IF ~mpvClassId.ok THEN Fail ELSE
    LET rpimpv == ReadBytes(mpvClassId.rest, 8) IN IF ~rpimpv.ok THEN Fail ELSE
    LET luldmpv == ReadBytes(rpimpv.rest, 8) IN IF ~luldmpv.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         mpvClassName           |-> mpvClassName.value,
         mpvClassId             |-> mpvClassId.value,
         rpimpv                 |-> rpimpv.value,
         luldmpv                |-> luldmpv.value ], luldmpv.rest)

ZeroMinimumPriceVariantClassReferenceDataMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      mpvClassName           |-> [i \in 1 .. 20 |-> 0],
      mpvClassId             |-> [i \in 1 .. 2 |-> 0],
      rpimpv                 |-> [i \in 1 .. 8 |-> 0],
      luldmpv                |-> [i \in 1 .. 8 |-> 0] ]

(* Minimum Price Variant Class Reference Data Message at zero, then each field in turn at the values it is checked at *)
CheckedMinimumPriceVariantClassReferenceDataMessage ==
    { ZeroMinimumPriceVariantClassReferenceDataMessage }
        \cup { [ZeroMinimumPriceVariantClassReferenceDataMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroMinimumPriceVariantClassReferenceDataMessage EXCEPT !.mpvClassName = one] : one \in Sample(20) }
        \cup { [ZeroMinimumPriceVariantClassReferenceDataMessage EXCEPT !.mpvClassId = one] : one \in Sample(2) }
        \cup { [ZeroMinimumPriceVariantClassReferenceDataMessage EXCEPT !.rpimpv = one] : one \in Sample(8) }
        \cup { [ZeroMinimumPriceVariantClassReferenceDataMessage EXCEPT !.luldmpv = one] : one \in Sample(8) }

(***************************************************************************)
(* Mpv Level Definition: 50 bytes                                          *)
(***************************************************************************)

MpvLevelDefinition ==
    [ mpvLevelName         : Sample(24),
      orderEntryLimitPrice : Sample(8),
      quotingMpv           : Sample(8),
      tradingMpv           : Sample(8),
      mpvClassId           : Sample(2) ]

EncodeMpvLevelDefinition(message) ==
    message.mpvLevelName
        \o message.orderEntryLimitPrice
        \o message.quotingMpv
        \o message.tradingMpv
        \o message.mpvClassId

DecodeMpvLevelDefinition(bytes) ==
    LET mpvLevelName == ReadBytes(bytes, 24) IN IF ~mpvLevelName.ok THEN Fail ELSE
    LET orderEntryLimitPrice == ReadBytes(mpvLevelName.rest, 8) IN IF ~orderEntryLimitPrice.ok THEN Fail ELSE
    LET quotingMpv == ReadBytes(orderEntryLimitPrice.rest, 8) IN IF ~quotingMpv.ok THEN Fail ELSE
    LET tradingMpv == ReadBytes(quotingMpv.rest, 8) IN IF ~tradingMpv.ok THEN Fail ELSE
    LET mpvClassId == ReadBytes(tradingMpv.rest, 2) IN IF ~mpvClassId.ok THEN Fail ELSE
    Ok([ mpvLevelName         |-> mpvLevelName.value,
         orderEntryLimitPrice |-> orderEntryLimitPrice.value,
         quotingMpv           |-> quotingMpv.value,
         tradingMpv           |-> tradingMpv.value,
         mpvClassId           |-> mpvClassId.value ], mpvClassId.rest)

ZeroMpvLevelDefinition ==
    [ mpvLevelName         |-> [i \in 1 .. 24 |-> 0],
      orderEntryLimitPrice |-> [i \in 1 .. 8 |-> 0],
      quotingMpv           |-> [i \in 1 .. 8 |-> 0],
      tradingMpv           |-> [i \in 1 .. 8 |-> 0],
      mpvClassId           |-> [i \in 1 .. 2 |-> 0] ]

(* Mpv Level Definition at zero, then each field in turn at the values it is checked at *)
CheckedMpvLevelDefinition ==
    { ZeroMpvLevelDefinition }
        \cup { [ZeroMpvLevelDefinition EXCEPT !.mpvLevelName = one] : one \in Sample(24) }
        \cup { [ZeroMpvLevelDefinition EXCEPT !.orderEntryLimitPrice = one] : one \in Sample(8) }
        \cup { [ZeroMpvLevelDefinition EXCEPT !.quotingMpv = one] : one \in Sample(8) }
        \cup { [ZeroMpvLevelDefinition EXCEPT !.tradingMpv = one] : one \in Sample(8) }
        \cup { [ZeroMpvLevelDefinition EXCEPT !.mpvClassId = one] : one \in Sample(2) }

(* A run of Mpv Level Definition, written one after another *)
RECURSIVE EncodeMpvLevelDefinitionList(_)
EncodeMpvLevelDefinitionList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMpvLevelDefinition(Head(messages)) \o EncodeMpvLevelDefinitionList(Tail(messages))

(* As many Mpv Level Definition as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadMpvLevelDefinitionAll(_)
ReadMpvLevelDefinitionAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeMpvLevelDefinition(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMpvLevelDefinitionAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mpv Level Definition of each kind, for the lists that carry them *)
OneMpvLevelDefinition == { ZeroMpvLevelDefinition }

(***************************************************************************)
(* Minimum Price Variant Level Reference Data Message                      *)
(***************************************************************************)

MinimumPriceVariantLevelReferenceDataMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      mpvLevelDefinition     : SampleLists(OneMpvLevelDefinition) ]

EncodeMinimumPriceVariantLevelReferenceDataMessage(message) ==
    message.transactTimeTimestamp8
        \o EncodeMpvLevelDefinitionList(message.mpvLevelDefinition)

DecodeMinimumPriceVariantLevelReferenceDataMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET mpvLevelDefinition == ReadMpvLevelDefinitionAll(transactTimeTimestamp8.rest) IN IF ~mpvLevelDefinition.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         mpvLevelDefinition     |-> mpvLevelDefinition.value ], mpvLevelDefinition.rest)

ZeroMinimumPriceVariantLevelReferenceDataMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      mpvLevelDefinition     |-> << >> ]

(* Minimum Price Variant Level Reference Data Message at zero, then each field in turn at the values it is checked at *)
CheckedMinimumPriceVariantLevelReferenceDataMessage ==
    { ZeroMinimumPriceVariantLevelReferenceDataMessage }
        \cup { [ZeroMinimumPriceVariantLevelReferenceDataMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroMinimumPriceVariantLevelReferenceDataMessage EXCEPT !.mpvLevelDefinition = one] : one \in SampleLists(OneMpvLevelDefinition) }

(***************************************************************************)
(* Mpid Configuration Message: 79 bytes                                    *)
(***************************************************************************)

MpidConfigurationMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      mpidStatus             : Sample(1),
      mpid                   : Sample(4),
      username               : Sample(16),
      reserved50             : Sample(50) ]

EncodeMpidConfigurationMessage(message) ==
    message.transactTimeTimestamp8
        \o message.mpidStatus
        \o message.mpid
        \o message.username
        \o message.reserved50

DecodeMpidConfigurationMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET mpidStatus == ReadBytes(transactTimeTimestamp8.rest, 1) IN IF ~mpidStatus.ok THEN Fail ELSE
    LET mpid == ReadBytes(mpidStatus.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET username == ReadBytes(mpid.rest, 16) IN IF ~username.ok THEN Fail ELSE
    LET reserved50 == ReadBytes(username.rest, 50) IN IF ~reserved50.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         mpidStatus             |-> mpidStatus.value,
         mpid                   |-> mpid.value,
         username               |-> username.value,
         reserved50             |-> reserved50.value ], reserved50.rest)

ZeroMpidConfigurationMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      mpidStatus             |-> [i \in 1 .. 1 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      username               |-> [i \in 1 .. 16 |-> 0],
      reserved50             |-> [i \in 1 .. 50 |-> 0] ]

(* Mpid Configuration Message at zero, then each field in turn at the values it is checked at *)
CheckedMpidConfigurationMessage ==
    { ZeroMpidConfigurationMessage }
        \cup { [ZeroMpidConfigurationMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroMpidConfigurationMessage EXCEPT !.mpidStatus = one] : one \in Sample(1) }
        \cup { [ZeroMpidConfigurationMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroMpidConfigurationMessage EXCEPT !.username = one] : one \in Sample(16) }
        \cup { [ZeroMpidConfigurationMessage EXCEPT !.reserved50 = one] : one \in Sample(50) }

(***************************************************************************)
(* Options Market Maker Symbol Appointment Reference Data Message: 102     *)
(* bytes                                                                   *)
(***************************************************************************)

OptionsMarketMakerSymbolAppointmentReferenceDataMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      symbolId               : Sample(4),
      nyseSymbol             : Sample(24),
      marketMaker            : Sample(10),
      mpid                   : Sample(4),
      mmType                 : Sample(1),
      appointmentStatus      : Sample(1),
      reserved50             : Sample(50) ]

EncodeOptionsMarketMakerSymbolAppointmentReferenceDataMessage(message) ==
    message.transactTimeTimestamp8
        \o message.symbolId
        \o message.nyseSymbol
        \o message.marketMaker
        \o message.mpid
        \o message.mmType
        \o message.appointmentStatus
        \o message.reserved50

DecodeOptionsMarketMakerSymbolAppointmentReferenceDataMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET symbolId == ReadBytes(transactTimeTimestamp8.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET nyseSymbol == ReadBytes(symbolId.rest, 24) IN IF ~nyseSymbol.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(nyseSymbol.rest, 10) IN IF ~marketMaker.ok THEN Fail ELSE
    LET mpid == ReadBytes(marketMaker.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET mmType == ReadBytes(mpid.rest, 1) IN IF ~mmType.ok THEN Fail ELSE
    LET appointmentStatus == ReadBytes(mmType.rest, 1) IN IF ~appointmentStatus.ok THEN Fail ELSE
    LET reserved50 == ReadBytes(appointmentStatus.rest, 50) IN IF ~reserved50.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         symbolId               |-> symbolId.value,
         nyseSymbol             |-> nyseSymbol.value,
         marketMaker            |-> marketMaker.value,
         mpid                   |-> mpid.value,
         mmType                 |-> mmType.value,
         appointmentStatus      |-> appointmentStatus.value,
         reserved50             |-> reserved50.value ], reserved50.rest)

ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      symbolId               |-> [i \in 1 .. 4 |-> 0],
      nyseSymbol             |-> [i \in 1 .. 24 |-> 0],
      marketMaker            |-> [i \in 1 .. 10 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      mmType                 |-> [i \in 1 .. 1 |-> 0],
      appointmentStatus      |-> [i \in 1 .. 1 |-> 0],
      reserved50             |-> [i \in 1 .. 50 |-> 0] ]

(* Options Market Maker Symbol Appointment Reference Data Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsMarketMakerSymbolAppointmentReferenceDataMessage ==
    { ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage }
        \cup { [ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage EXCEPT !.nyseSymbol = one] : one \in Sample(24) }
        \cup { [ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage EXCEPT !.marketMaker = one] : one \in Sample(10) }
        \cup { [ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage EXCEPT !.mmType = one] : one \in Sample(1) }
        \cup { [ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage EXCEPT !.appointmentStatus = one] : one \in Sample(1) }
        \cup { [ZeroOptionsMarketMakerSymbolAppointmentReferenceDataMessage EXCEPT !.reserved50 = one] : one \in Sample(50) }

(***************************************************************************)
(* Session Configuration Acknowledgement Message: 94 bytes                 *)
(***************************************************************************)

SessionConfigurationAcknowledgementMessage ==
    [ transactTimeTimestamp8             : Sample(8),
      userSessionType                    : Sample(1),
      userSessionStatus                  : Sample(1),
      username                           : Sample(16),
      mic                                : Sample(4),
      cancelOnDisconnect                 : Sample(1),
      throttlePreference                 : Sample(1),
      throttleWindow                     : Sample(2),
      throttleThreshold                  : Sample(2),
      symbolEligibility                  : Sample(1),
      maxOrderQuantity                   : Sample(4),
      selfTradePrevention                : Sample(1),
      orderPriorityUpdateAckSubscription : Sample(1),
      ackStatus                          : Sample(1),
      boldDesignation                    : Sample(1),
      reserved49                         : Sample(49) ]

EncodeSessionConfigurationAcknowledgementMessage(message) ==
    message.transactTimeTimestamp8
        \o message.userSessionType
        \o message.userSessionStatus
        \o message.username
        \o message.mic
        \o message.cancelOnDisconnect
        \o message.throttlePreference
        \o message.throttleWindow
        \o message.throttleThreshold
        \o message.symbolEligibility
        \o message.maxOrderQuantity
        \o message.selfTradePrevention
        \o message.orderPriorityUpdateAckSubscription
        \o message.ackStatus
        \o message.boldDesignation
        \o message.reserved49

DecodeSessionConfigurationAcknowledgementMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET userSessionType == ReadBytes(transactTimeTimestamp8.rest, 1) IN IF ~userSessionType.ok THEN Fail ELSE
    LET userSessionStatus == ReadBytes(userSessionType.rest, 1) IN IF ~userSessionStatus.ok THEN Fail ELSE
    LET username == ReadBytes(userSessionStatus.rest, 16) IN IF ~username.ok THEN Fail ELSE
    LET mic == ReadBytes(username.rest, 4) IN IF ~mic.ok THEN Fail ELSE
    LET cancelOnDisconnect == ReadBytes(mic.rest, 1) IN IF ~cancelOnDisconnect.ok THEN Fail ELSE
    LET throttlePreference == ReadBytes(cancelOnDisconnect.rest, 1) IN IF ~throttlePreference.ok THEN Fail ELSE
    LET throttleWindow == ReadBytes(throttlePreference.rest, 2) IN IF ~throttleWindow.ok THEN Fail ELSE
    LET throttleThreshold == ReadBytes(throttleWindow.rest, 2) IN IF ~throttleThreshold.ok THEN Fail ELSE
    LET symbolEligibility == ReadBytes(throttleThreshold.rest, 1) IN IF ~symbolEligibility.ok THEN Fail ELSE
    LET maxOrderQuantity == ReadBytes(symbolEligibility.rest, 4) IN IF ~maxOrderQuantity.ok THEN Fail ELSE
    LET selfTradePrevention == ReadBytes(maxOrderQuantity.rest, 1) IN IF ~selfTradePrevention.ok THEN Fail ELSE
    LET orderPriorityUpdateAckSubscription == ReadBytes(selfTradePrevention.rest, 1) IN IF ~orderPriorityUpdateAckSubscription.ok THEN Fail ELSE
    LET ackStatus == ReadBytes(orderPriorityUpdateAckSubscription.rest, 1) IN IF ~ackStatus.ok THEN Fail ELSE
    LET boldDesignation == ReadBytes(ackStatus.rest, 1) IN IF ~boldDesignation.ok THEN Fail ELSE
    LET reserved49 == ReadBytes(boldDesignation.rest, 49) IN IF ~reserved49.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8             |-> transactTimeTimestamp8.value,
         userSessionType                    |-> userSessionType.value,
         userSessionStatus                  |-> userSessionStatus.value,
         username                           |-> username.value,
         mic                                |-> mic.value,
         cancelOnDisconnect                 |-> cancelOnDisconnect.value,
         throttlePreference                 |-> throttlePreference.value,
         throttleWindow                     |-> throttleWindow.value,
         throttleThreshold                  |-> throttleThreshold.value,
         symbolEligibility                  |-> symbolEligibility.value,
         maxOrderQuantity                   |-> maxOrderQuantity.value,
         selfTradePrevention                |-> selfTradePrevention.value,
         orderPriorityUpdateAckSubscription |-> orderPriorityUpdateAckSubscription.value,
         ackStatus                          |-> ackStatus.value,
         boldDesignation                    |-> boldDesignation.value,
         reserved49                         |-> reserved49.value ], reserved49.rest)

ZeroSessionConfigurationAcknowledgementMessage ==
    [ transactTimeTimestamp8             |-> [i \in 1 .. 8 |-> 0],
      userSessionType                    |-> [i \in 1 .. 1 |-> 0],
      userSessionStatus                  |-> [i \in 1 .. 1 |-> 0],
      username                           |-> [i \in 1 .. 16 |-> 0],
      mic                                |-> [i \in 1 .. 4 |-> 0],
      cancelOnDisconnect                 |-> [i \in 1 .. 1 |-> 0],
      throttlePreference                 |-> [i \in 1 .. 1 |-> 0],
      throttleWindow                     |-> [i \in 1 .. 2 |-> 0],
      throttleThreshold                  |-> [i \in 1 .. 2 |-> 0],
      symbolEligibility                  |-> [i \in 1 .. 1 |-> 0],
      maxOrderQuantity                   |-> [i \in 1 .. 4 |-> 0],
      selfTradePrevention                |-> [i \in 1 .. 1 |-> 0],
      orderPriorityUpdateAckSubscription |-> [i \in 1 .. 1 |-> 0],
      ackStatus                          |-> [i \in 1 .. 1 |-> 0],
      boldDesignation                    |-> [i \in 1 .. 1 |-> 0],
      reserved49                         |-> [i \in 1 .. 49 |-> 0] ]

(* Session Configuration Acknowledgement Message at zero, then each field in turn at the values it is checked at *)
CheckedSessionConfigurationAcknowledgementMessage ==
    { ZeroSessionConfigurationAcknowledgementMessage }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.userSessionType = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.userSessionStatus = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.username = one] : one \in Sample(16) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.mic = one] : one \in Sample(4) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.cancelOnDisconnect = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.throttlePreference = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.throttleWindow = one] : one \in Sample(2) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.throttleThreshold = one] : one \in Sample(2) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.symbolEligibility = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.maxOrderQuantity = one] : one \in Sample(4) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.selfTradePrevention = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.orderPriorityUpdateAckSubscription = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.ackStatus = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.boldDesignation = one] : one \in Sample(1) }
        \cup { [ZeroSessionConfigurationAcknowledgementMessage EXCEPT !.reserved49 = one] : one \in Sample(49) }

(***************************************************************************)
(* Sub Msg Header: 4 bytes                                                 *)
(***************************************************************************)

SubMsgHeader ==
    [ subMsgType   : Sample(2),
      subMsgLength : Sample(2) ]

EncodeSubMsgHeader(message) ==
    message.subMsgType
        \o message.subMsgLength

DecodeSubMsgHeader(bytes) ==
    LET subMsgType == ReadBytes(bytes, 2) IN IF ~subMsgType.ok THEN Fail ELSE
    LET subMsgLength == ReadBytes(subMsgType.rest, 2) IN IF ~subMsgLength.ok THEN Fail ELSE
    Ok([ subMsgType   |-> subMsgType.value,
         subMsgLength |-> subMsgLength.value ], subMsgLength.rest)

ZeroSubMsgHeader ==
    [ subMsgType   |-> [i \in 1 .. 2 |-> 0],
      subMsgLength |-> [i \in 1 .. 2 |-> 0] ]

(* Sub Msg Header at zero, then each field in turn at the values it is checked at *)
CheckedSubMsgHeader ==
    { ZeroSubMsgHeader }
        \cup { [ZeroSubMsgHeader EXCEPT !.subMsgType = one] : one \in Sample(2) }
        \cup { [ZeroSubMsgHeader EXCEPT !.subMsgLength = one] : one \in Sample(2) }

(***************************************************************************)
(* Optional Order Add On: 47 bytes                                         *)
(***************************************************************************)

OptionalOrderAddOn ==
    [ subMsgHeader    : SubMsgHeader,
      stopPx          : Sample(8),
      maxFloor        : Sample(4),
      deliverToCompId : Sample(5),
      clearingFirm    : Sample(5),
      optionalData    : Sample(16),
      clearingAccount : Sample(5) ]

EncodeOptionalOrderAddOn(message) ==
    EncodeSubMsgHeader(message.subMsgHeader)
        \o message.stopPx
        \o message.maxFloor
        \o message.deliverToCompId
        \o message.clearingFirm
        \o message.optionalData
        \o message.clearingAccount

DecodeOptionalOrderAddOn(bytes) ==
    LET subMsgHeader == DecodeSubMsgHeader(bytes) IN IF ~subMsgHeader.ok THEN Fail ELSE
    LET stopPx == ReadBytes(subMsgHeader.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(stopPx.rest, 4) IN IF ~maxFloor.ok THEN Fail ELSE
    LET deliverToCompId == ReadBytes(maxFloor.rest, 5) IN IF ~deliverToCompId.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(deliverToCompId.rest, 5) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET optionalData == ReadBytes(clearingFirm.rest, 16) IN IF ~optionalData.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(optionalData.rest, 5) IN IF ~clearingAccount.ok THEN Fail ELSE
    Ok([ subMsgHeader    |-> subMsgHeader.value,
         stopPx          |-> stopPx.value,
         maxFloor        |-> maxFloor.value,
         deliverToCompId |-> deliverToCompId.value,
         clearingFirm    |-> clearingFirm.value,
         optionalData    |-> optionalData.value,
         clearingAccount |-> clearingAccount.value ], clearingAccount.rest)

ZeroOptionalOrderAddOn ==
    [ subMsgHeader    |-> ZeroSubMsgHeader,
      stopPx          |-> [i \in 1 .. 8 |-> 0],
      maxFloor        |-> [i \in 1 .. 4 |-> 0],
      deliverToCompId |-> [i \in 1 .. 5 |-> 0],
      clearingFirm    |-> [i \in 1 .. 5 |-> 0],
      optionalData    |-> [i \in 1 .. 16 |-> 0],
      clearingAccount |-> [i \in 1 .. 5 |-> 0] ]

(* Optional Order Add On at zero, then each field in turn at the values it is checked at *)
CheckedOptionalOrderAddOn ==
    { ZeroOptionalOrderAddOn }
        \cup { [ZeroOptionalOrderAddOn EXCEPT !.subMsgHeader = one] : one \in CheckedSubMsgHeader }
        \cup { [ZeroOptionalOrderAddOn EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroOptionalOrderAddOn EXCEPT !.maxFloor = one] : one \in Sample(4) }
        \cup { [ZeroOptionalOrderAddOn EXCEPT !.deliverToCompId = one] : one \in Sample(5) }
        \cup { [ZeroOptionalOrderAddOn EXCEPT !.clearingFirm = one] : one \in Sample(5) }
        \cup { [ZeroOptionalOrderAddOn EXCEPT !.optionalData = one] : one \in Sample(16) }
        \cup { [ZeroOptionalOrderAddOn EXCEPT !.clearingAccount = one] : one \in Sample(5) }

(***************************************************************************)
(* What Seq Msg Length decides is present                                  *)
(***************************************************************************)

OptionalOrderAddOnCode == 184  \* 0xb8
SeqMsgLengthNoneCode == 137  \* 

SeqMsgLengthChoice ==
    [ tag : {OptionalOrderAddOnCode}, body : OptionalOrderAddOn ]
        \cup [ tag : {SeqMsgLengthNoneCode}, body : {[empty |-> 0]} ]

EncodeSeqMsgLengthChoice(message) ==
    CASE message.tag = OptionalOrderAddOnCode -> EncodeOptionalOrderAddOn(message.body)
      [] OTHER -> << >>

DecodeSeqMsgLengthChoice(tag, bytes) ==
    LET read ==
            CASE tag = OptionalOrderAddOnCode -> DecodeOptionalOrderAddOn(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSeqMsgLengthChoice == [tag |-> OptionalOrderAddOnCode, body |-> ZeroOptionalOrderAddOn]

(* Each Seq Msg Length in turn, at the values the message it names is checked at *)
CheckedSeqMsgLengthChoice ==
    { [tag |-> OptionalOrderAddOnCode, body |-> one] : one \in CheckedOptionalOrderAddOn }
        \cup { [tag |-> SeqMsgLengthNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Order And Cancel Replace Acknowledgement Message                        *)
(***************************************************************************)

OrderAndCancelReplaceAcknowledgementMessage ==
    [ symbolId                  : Sample(4),
      mpid                      : Sample(4),
      marketMaker               : Sample(10),
      mpSubId                   : Sample(4),
      clOrdId                   : Sample(8),
      origClOrdId               : Sample(8),
      bitfieldOrderInstructions : Sample(16),
      price                     : Sample(8),
      orderQty                  : Sample(4),
      minQty                    : Sample(4),
      userData                  : Sample(10),
      transactTimeTimestamp8    : Sample(8),
      orderId                   : Sample(8),
      leavesQty                 : Sample(4),
      workingPrice              : Sample(8),
      workingAwayFromDisplay    : Sample(1),
      preLiquidityIndicator     : Sample(4),
      reasonCode                : Sample(2),
      ackType                   : Sample(1),
      bitfieldFlowIndicator     : Sample(1),
      legOpenClose              : Sample(8),
      auctionId                 : Sample(8),
      seqMsgLengthChoice        : SeqMsgLengthChoice ]

EncodeOrderAndCancelReplaceAcknowledgementMessage(message) ==
    message.symbolId
        \o message.mpid
        \o message.marketMaker
        \o message.mpSubId
        \o message.clOrdId
        \o message.origClOrdId
        \o message.bitfieldOrderInstructions
        \o message.price
        \o message.orderQty
        \o message.minQty
        \o message.userData
        \o message.transactTimeTimestamp8
        \o message.orderId
        \o message.leavesQty
        \o message.workingPrice
        \o message.workingAwayFromDisplay
        \o message.preLiquidityIndicator
        \o message.reasonCode
        \o message.ackType
        \o message.bitfieldFlowIndicator
        \o message.legOpenClose
        \o message.auctionId
        \o EncodeSeqMsgLengthChoice(message.seqMsgLengthChoice)

DecodeOrderAndCancelReplaceAcknowledgementMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET mpid == ReadBytes(symbolId.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(mpid.rest, 10) IN IF ~marketMaker.ok THEN Fail ELSE
    LET mpSubId == ReadBytes(marketMaker.rest, 4) IN IF ~mpSubId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(mpSubId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(clOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET bitfieldOrderInstructions == ReadBytes(origClOrdId.rest, 16) IN IF ~bitfieldOrderInstructions.ok THEN Fail ELSE
    LET price == ReadBytes(bitfieldOrderInstructions.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET minQty == ReadBytes(orderQty.rest, 4) IN IF ~minQty.ok THEN Fail ELSE
    LET userData == ReadBytes(minQty.rest, 10) IN IF ~userData.ok THEN Fail ELSE
    LET transactTimeTimestamp8 == ReadBytes(userData.rest, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET orderId == ReadBytes(transactTimeTimestamp8.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(orderId.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET workingPrice == ReadBytes(leavesQty.rest, 8) IN IF ~workingPrice.ok THEN Fail ELSE
    LET workingAwayFromDisplay == ReadBytes(workingPrice.rest, 1) IN IF ~workingAwayFromDisplay.ok THEN Fail ELSE
    LET preLiquidityIndicator == ReadBytes(workingAwayFromDisplay.rest, 4) IN IF ~preLiquidityIndicator.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(preLiquidityIndicator.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET ackType == ReadBytes(reasonCode.rest, 1) IN IF ~ackType.ok THEN Fail ELSE
    LET bitfieldFlowIndicator == ReadBytes(ackType.rest, 1) IN IF ~bitfieldFlowIndicator.ok THEN Fail ELSE
    LET legOpenClose == ReadBytes(bitfieldFlowIndicator.rest, 8) IN IF ~legOpenClose.ok THEN Fail ELSE
    LET auctionId == ReadBytes(legOpenClose.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET seqMsgLengthChoice == DecodeSeqMsgLengthChoice(Len(bytes) + 4, auctionId.rest) IN IF ~seqMsgLengthChoice.ok THEN Fail ELSE
    Ok([ symbolId                  |-> symbolId.value,
         mpid                      |-> mpid.value,
         marketMaker               |-> marketMaker.value,
         mpSubId                   |-> mpSubId.value,
         clOrdId                   |-> clOrdId.value,
         origClOrdId               |-> origClOrdId.value,
         bitfieldOrderInstructions |-> bitfieldOrderInstructions.value,
         price                     |-> price.value,
         orderQty                  |-> orderQty.value,
         minQty                    |-> minQty.value,
         userData                  |-> userData.value,
         transactTimeTimestamp8    |-> transactTimeTimestamp8.value,
         orderId                   |-> orderId.value,
         leavesQty                 |-> leavesQty.value,
         workingPrice              |-> workingPrice.value,
         workingAwayFromDisplay    |-> workingAwayFromDisplay.value,
         preLiquidityIndicator     |-> preLiquidityIndicator.value,
         reasonCode                |-> reasonCode.value,
         ackType                   |-> ackType.value,
         bitfieldFlowIndicator     |-> bitfieldFlowIndicator.value,
         legOpenClose              |-> legOpenClose.value,
         auctionId                 |-> auctionId.value,
         seqMsgLengthChoice        |-> seqMsgLengthChoice.value ], seqMsgLengthChoice.rest)

ZeroOrderAndCancelReplaceAcknowledgementMessage ==
    [ symbolId                  |-> [i \in 1 .. 4 |-> 0],
      mpid                      |-> [i \in 1 .. 4 |-> 0],
      marketMaker               |-> [i \in 1 .. 10 |-> 0],
      mpSubId                   |-> [i \in 1 .. 4 |-> 0],
      clOrdId                   |-> [i \in 1 .. 8 |-> 0],
      origClOrdId               |-> [i \in 1 .. 8 |-> 0],
      bitfieldOrderInstructions |-> [i \in 1 .. 16 |-> 0],
      price                     |-> [i \in 1 .. 8 |-> 0],
      orderQty                  |-> [i \in 1 .. 4 |-> 0],
      minQty                    |-> [i \in 1 .. 4 |-> 0],
      userData                  |-> [i \in 1 .. 10 |-> 0],
      transactTimeTimestamp8    |-> [i \in 1 .. 8 |-> 0],
      orderId                   |-> [i \in 1 .. 8 |-> 0],
      leavesQty                 |-> [i \in 1 .. 4 |-> 0],
      workingPrice              |-> [i \in 1 .. 8 |-> 0],
      workingAwayFromDisplay    |-> [i \in 1 .. 1 |-> 0],
      preLiquidityIndicator     |-> [i \in 1 .. 4 |-> 0],
      reasonCode                |-> [i \in 1 .. 2 |-> 0],
      ackType                   |-> [i \in 1 .. 1 |-> 0],
      bitfieldFlowIndicator     |-> [i \in 1 .. 1 |-> 0],
      legOpenClose              |-> [i \in 1 .. 8 |-> 0],
      auctionId                 |-> [i \in 1 .. 8 |-> 0],
      seqMsgLengthChoice        |-> ZeroSeqMsgLengthChoice ]

(* Order And Cancel Replace Acknowledgement Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderAndCancelReplaceAcknowledgementMessage ==
    { ZeroOrderAndCancelReplaceAcknowledgementMessage }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.marketMaker = one] : one \in Sample(10) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.mpSubId = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.bitfieldOrderInstructions = one] : one \in Sample(16) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.minQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.userData = one] : one \in Sample(10) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.workingPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.workingAwayFromDisplay = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.preLiquidityIndicator = one] : one \in Sample(4) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.ackType = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.bitfieldFlowIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.legOpenClose = one] : one \in Sample(8) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroOrderAndCancelReplaceAcknowledgementMessage EXCEPT !.seqMsgLengthChoice = one] : one \in CheckedSeqMsgLengthChoice }

(***************************************************************************)
(* Quote Ack Group: 21 bytes                                               *)
(***************************************************************************)

QuoteAckGroup ==
    [ seriesIndex            : Sample(4),
      sideU81                : Sample(1),
      ackType                : Sample(1),
      price                  : Sample(8),
      quantity               : Sample(4),
      reasonCode             : Sample(2),
      workingAwayFromDisplay : Sample(1) ]

EncodeQuoteAckGroup(message) ==
    message.seriesIndex
        \o message.sideU81
        \o message.ackType
        \o message.price
        \o message.quantity
        \o message.reasonCode
        \o message.workingAwayFromDisplay

DecodeQuoteAckGroup(bytes) ==
    LET seriesIndex == ReadBytes(bytes, 4) IN IF ~seriesIndex.ok THEN Fail ELSE
    LET sideU81 == ReadBytes(seriesIndex.rest, 1) IN IF ~sideU81.ok THEN Fail ELSE
    LET ackType == ReadBytes(sideU81.rest, 1) IN IF ~ackType.ok THEN Fail ELSE
    LET price == ReadBytes(ackType.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(quantity.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET workingAwayFromDisplay == ReadBytes(reasonCode.rest, 1) IN IF ~workingAwayFromDisplay.ok THEN Fail ELSE
    Ok([ seriesIndex            |-> seriesIndex.value,
         sideU81                |-> sideU81.value,
         ackType                |-> ackType.value,
         price                  |-> price.value,
         quantity               |-> quantity.value,
         reasonCode             |-> reasonCode.value,
         workingAwayFromDisplay |-> workingAwayFromDisplay.value ], workingAwayFromDisplay.rest)

ZeroQuoteAckGroup ==
    [ seriesIndex            |-> [i \in 1 .. 4 |-> 0],
      sideU81                |-> [i \in 1 .. 1 |-> 0],
      ackType                |-> [i \in 1 .. 1 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      quantity               |-> [i \in 1 .. 4 |-> 0],
      reasonCode             |-> [i \in 1 .. 2 |-> 0],
      workingAwayFromDisplay |-> [i \in 1 .. 1 |-> 0] ]

(* Quote Ack Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteAckGroup ==
    { ZeroQuoteAckGroup }
        \cup { [ZeroQuoteAckGroup EXCEPT !.seriesIndex = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckGroup EXCEPT !.sideU81 = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckGroup EXCEPT !.ackType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckGroup EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckGroup EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroQuoteAckGroup EXCEPT !.workingAwayFromDisplay = one] : one \in Sample(1) }

(* A run of Quote Ack Group, written one after another *)
RECURSIVE EncodeQuoteAckGroupList(_)
EncodeQuoteAckGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteAckGroup(Head(messages)) \o EncodeQuoteAckGroupList(Tail(messages))

(* As many Quote Ack Group as the field that counts them says *)
RECURSIVE ReadQuoteAckGroupList(_, _)
ReadQuoteAckGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteAckGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteAckGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Ack Group of each kind, for the lists that carry them *)
OneQuoteAckGroup == { ZeroQuoteAckGroup }

(***************************************************************************)
(* Bulk Quote Acknowledgment Type 294 Message                              *)
(***************************************************************************)

BulkQuoteAcknowledgmentType294Message ==
    [ transactTimeTimestamp8 : Sample(8),
      mpid                   : Sample(4),
      marketMaker            : Sample(10),
      subId                  : Sample(4),
      clOrdId                : Sample(8),
      bitfieldFlowIndicator  : Sample(1),
      selfTradeTypeU81       : Sample(1),
      groupId                : Sample(4),
      quoteAckGroup          : SampleLists(OneQuoteAckGroup) ]

EncodeBulkQuoteAcknowledgmentType294Message(message) ==
    message.transactTimeTimestamp8
        \o message.mpid
        \o message.marketMaker
        \o message.subId
        \o message.clOrdId
        \o message.bitfieldFlowIndicator
        \o message.selfTradeTypeU81
        \o message.groupId
        \o EncodeUIntBE(Len(message.quoteAckGroup), 1)
        \o EncodeQuoteAckGroupList(message.quoteAckGroup)

DecodeBulkQuoteAcknowledgmentType294Message(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET mpid == ReadBytes(transactTimeTimestamp8.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(mpid.rest, 10) IN IF ~marketMaker.ok THEN Fail ELSE
    LET subId == ReadBytes(marketMaker.rest, 4) IN IF ~subId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(subId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET bitfieldFlowIndicator == ReadBytes(clOrdId.rest, 1) IN IF ~bitfieldFlowIndicator.ok THEN Fail ELSE
    LET selfTradeTypeU81 == ReadBytes(bitfieldFlowIndicator.rest, 1) IN IF ~selfTradeTypeU81.ok THEN Fail ELSE
    LET groupId == ReadBytes(selfTradeTypeU81.rest, 4) IN IF ~groupId.ok THEN Fail ELSE
    LET repeatingGroups == ReadUIntBE(groupId.rest, 1) IN IF ~repeatingGroups.ok THEN Fail ELSE
    LET quoteAckGroup == ReadQuoteAckGroupList(repeatingGroups.rest, repeatingGroups.value) IN IF ~quoteAckGroup.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         mpid                   |-> mpid.value,
         marketMaker            |-> marketMaker.value,
         subId                  |-> subId.value,
         clOrdId                |-> clOrdId.value,
         bitfieldFlowIndicator  |-> bitfieldFlowIndicator.value,
         selfTradeTypeU81       |-> selfTradeTypeU81.value,
         groupId                |-> groupId.value,
         quoteAckGroup          |-> quoteAckGroup.value ], quoteAckGroup.rest)

ZeroBulkQuoteAcknowledgmentType294Message ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      marketMaker            |-> [i \in 1 .. 10 |-> 0],
      subId                  |-> [i \in 1 .. 4 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      bitfieldFlowIndicator  |-> [i \in 1 .. 1 |-> 0],
      selfTradeTypeU81       |-> [i \in 1 .. 1 |-> 0],
      groupId                |-> [i \in 1 .. 4 |-> 0],
      quoteAckGroup          |-> << >> ]

(* Bulk Quote Acknowledgment Type 294 Message at zero, then each field in turn at the values it is checked at *)
CheckedBulkQuoteAcknowledgmentType294Message ==
    { ZeroBulkQuoteAcknowledgmentType294Message }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.marketMaker = one] : one \in Sample(10) }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.subId = one] : one \in Sample(4) }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.bitfieldFlowIndicator = one] : one \in Sample(1) }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.selfTradeTypeU81 = one] : one \in Sample(1) }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.groupId = one] : one \in Sample(4) }
        \cup { [ZeroBulkQuoteAcknowledgmentType294Message EXCEPT !.quoteAckGroup = one] : one \in SampleLists(OneQuoteAckGroup) }

(***************************************************************************)
(* Quote Ack With Id Group: 29 bytes                                       *)
(***************************************************************************)

QuoteAckWithIdGroup ==
    [ seriesIndex            : Sample(4),
      sideU81                : Sample(1),
      ackType                : Sample(1),
      price                  : Sample(8),
      quantity               : Sample(4),
      reasonCode             : Sample(2),
      workingAwayFromDisplay : Sample(1),
      orderId                : Sample(8) ]

EncodeQuoteAckWithIdGroup(message) ==
    message.seriesIndex
        \o message.sideU81
        \o message.ackType
        \o message.price
        \o message.quantity
        \o message.reasonCode
        \o message.workingAwayFromDisplay
        \o message.orderId

DecodeQuoteAckWithIdGroup(bytes) ==
    LET seriesIndex == ReadBytes(bytes, 4) IN IF ~seriesIndex.ok THEN Fail ELSE
    LET sideU81 == ReadBytes(seriesIndex.rest, 1) IN IF ~sideU81.ok THEN Fail ELSE
    LET ackType == ReadBytes(sideU81.rest, 1) IN IF ~ackType.ok THEN Fail ELSE
    LET price == ReadBytes(ackType.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 4) IN IF ~quantity.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(quantity.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET workingAwayFromDisplay == ReadBytes(reasonCode.rest, 1) IN IF ~workingAwayFromDisplay.ok THEN Fail ELSE
    LET orderId == ReadBytes(workingAwayFromDisplay.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    Ok([ seriesIndex            |-> seriesIndex.value,
         sideU81                |-> sideU81.value,
         ackType                |-> ackType.value,
         price                  |-> price.value,
         quantity               |-> quantity.value,
         reasonCode             |-> reasonCode.value,
         workingAwayFromDisplay |-> workingAwayFromDisplay.value,
         orderId                |-> orderId.value ], orderId.rest)

ZeroQuoteAckWithIdGroup ==
    [ seriesIndex            |-> [i \in 1 .. 4 |-> 0],
      sideU81                |-> [i \in 1 .. 1 |-> 0],
      ackType                |-> [i \in 1 .. 1 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      quantity               |-> [i \in 1 .. 4 |-> 0],
      reasonCode             |-> [i \in 1 .. 2 |-> 0],
      workingAwayFromDisplay |-> [i \in 1 .. 1 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0] ]

(* Quote Ack With Id Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteAckWithIdGroup ==
    { ZeroQuoteAckWithIdGroup }
        \cup { [ZeroQuoteAckWithIdGroup EXCEPT !.seriesIndex = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckWithIdGroup EXCEPT !.sideU81 = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckWithIdGroup EXCEPT !.ackType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckWithIdGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckWithIdGroup EXCEPT !.quantity = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckWithIdGroup EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroQuoteAckWithIdGroup EXCEPT !.workingAwayFromDisplay = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckWithIdGroup EXCEPT !.orderId = one] : one \in Sample(8) }

(* A run of Quote Ack With Id Group, written one after another *)
RECURSIVE EncodeQuoteAckWithIdGroupList(_)
EncodeQuoteAckWithIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteAckWithIdGroup(Head(messages)) \o EncodeQuoteAckWithIdGroupList(Tail(messages))

(* As many Quote Ack With Id Group as the field that counts them says *)
RECURSIVE ReadQuoteAckWithIdGroupList(_, _)
ReadQuoteAckWithIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteAckWithIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteAckWithIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Ack With Id Group of each kind, for the lists that carry them *)
OneQuoteAckWithIdGroup == { ZeroQuoteAckWithIdGroup }

(***************************************************************************)
(* Bulk Quote Acknowledgment Message                                       *)
(***************************************************************************)

BulkQuoteAcknowledgmentMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      mpid                   : Sample(4),
      marketMaker            : Sample(10),
      subId                  : Sample(4),
      clOrdId                : Sample(8),
      bitfieldFlowIndicator  : Sample(1),
      selfTradeTypeU81       : Sample(1),
      groupId                : Sample(4),
      quoteAckWithIdGroup    : SampleLists(OneQuoteAckWithIdGroup) ]

EncodeBulkQuoteAcknowledgmentMessage(message) ==
    message.transactTimeTimestamp8
        \o message.mpid
        \o message.marketMaker
        \o message.subId
        \o message.clOrdId
        \o message.bitfieldFlowIndicator
        \o message.selfTradeTypeU81
        \o message.groupId
        \o EncodeUIntBE(Len(message.quoteAckWithIdGroup), 1)
        \o EncodeQuoteAckWithIdGroupList(message.quoteAckWithIdGroup)

DecodeBulkQuoteAcknowledgmentMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET mpid == ReadBytes(transactTimeTimestamp8.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(mpid.rest, 10) IN IF ~marketMaker.ok THEN Fail ELSE
    LET subId == ReadBytes(marketMaker.rest, 4) IN IF ~subId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(subId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET bitfieldFlowIndicator == ReadBytes(clOrdId.rest, 1) IN IF ~bitfieldFlowIndicator.ok THEN Fail ELSE
    LET selfTradeTypeU81 == ReadBytes(bitfieldFlowIndicator.rest, 1) IN IF ~selfTradeTypeU81.ok THEN Fail ELSE
    LET groupId == ReadBytes(selfTradeTypeU81.rest, 4) IN IF ~groupId.ok THEN Fail ELSE
    LET repeatingGroups == ReadUIntBE(groupId.rest, 1) IN IF ~repeatingGroups.ok THEN Fail ELSE
    LET quoteAckWithIdGroup == ReadQuoteAckWithIdGroupList(repeatingGroups.rest, repeatingGroups.value) IN IF ~quoteAckWithIdGroup.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         mpid                   |-> mpid.value,
         marketMaker            |-> marketMaker.value,
         subId                  |-> subId.value,
         clOrdId                |-> clOrdId.value,
         bitfieldFlowIndicator  |-> bitfieldFlowIndicator.value,
         selfTradeTypeU81       |-> selfTradeTypeU81.value,
         groupId                |-> groupId.value,
         quoteAckWithIdGroup    |-> quoteAckWithIdGroup.value ], quoteAckWithIdGroup.rest)

ZeroBulkQuoteAcknowledgmentMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      marketMaker            |-> [i \in 1 .. 10 |-> 0],
      subId                  |-> [i \in 1 .. 4 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      bitfieldFlowIndicator  |-> [i \in 1 .. 1 |-> 0],
      selfTradeTypeU81       |-> [i \in 1 .. 1 |-> 0],
      groupId                |-> [i \in 1 .. 4 |-> 0],
      quoteAckWithIdGroup    |-> << >> ]

(* Bulk Quote Acknowledgment Message at zero, then each field in turn at the values it is checked at *)
CheckedBulkQuoteAcknowledgmentMessage ==
    { ZeroBulkQuoteAcknowledgmentMessage }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.marketMaker = one] : one \in Sample(10) }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.subId = one] : one \in Sample(4) }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.bitfieldFlowIndicator = one] : one \in Sample(1) }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.selfTradeTypeU81 = one] : one \in Sample(1) }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.groupId = one] : one \in Sample(4) }
        \cup { [ZeroBulkQuoteAcknowledgmentMessage EXCEPT !.quoteAckWithIdGroup = one] : one \in SampleLists(OneQuoteAckWithIdGroup) }

(***************************************************************************)
(* Order Single Complex Modify Cancel Request Acknowledgment And Urout     *)
(* Message: 108 bytes                                                      *)
(***************************************************************************)

OrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      symbolId               : Sample(4),
      mpid                   : Sample(4),
      orderId                : Sample(8),
      refClOrdId             : Sample(8),
      origClOrdId            : Sample(8),
      price                  : Sample(8),
      orderQty               : Sample(4),
      leavesQty              : Sample(4),
      sideU81                : Sample(1),
      locateReqdU81          : Sample(1),
      reasonCode             : Sample(2),
      ackType                : Sample(1),
      bitfieldFlowIndicator  : Sample(1),
      userData               : Sample(10),
      groupId                : Sample(4),
      marketMaker            : Sample(10),
      targetCancelUsername   : Sample(16),
      targetCancelMpid       : Sample(4),
      bulkAction             : Sample(1),
      cancelScope            : Sample(1) ]

EncodeOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage(message) ==
    message.transactTimeTimestamp8
        \o message.symbolId
        \o message.mpid
        \o message.orderId
        \o message.refClOrdId
        \o message.origClOrdId
        \o message.price
        \o message.orderQty
        \o message.leavesQty
        \o message.sideU81
        \o message.locateReqdU81
        \o message.reasonCode
        \o message.ackType
        \o message.bitfieldFlowIndicator
        \o message.userData
        \o message.groupId
        \o message.marketMaker
        \o message.targetCancelUsername
        \o message.targetCancelMpid
        \o message.bulkAction
        \o message.cancelScope

DecodeOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET symbolId == ReadBytes(transactTimeTimestamp8.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET mpid == ReadBytes(symbolId.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET orderId == ReadBytes(mpid.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET refClOrdId == ReadBytes(orderId.rest, 8) IN IF ~refClOrdId.ok THEN Fail ELSE
    LET origClOrdId == ReadBytes(refClOrdId.rest, 8) IN IF ~origClOrdId.ok THEN Fail ELSE
    LET price == ReadBytes(origClOrdId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderQty == ReadBytes(price.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(orderQty.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET sideU81 == ReadBytes(leavesQty.rest, 1) IN IF ~sideU81.ok THEN Fail ELSE
    LET locateReqdU81 == ReadBytes(sideU81.rest, 1) IN IF ~locateReqdU81.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(locateReqdU81.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET ackType == ReadBytes(reasonCode.rest, 1) IN IF ~ackType.ok THEN Fail ELSE
    LET bitfieldFlowIndicator == ReadBytes(ackType.rest, 1) IN IF ~bitfieldFlowIndicator.ok THEN Fail ELSE
    LET userData == ReadBytes(bitfieldFlowIndicator.rest, 10) IN IF ~userData.ok THEN Fail ELSE
    LET groupId == ReadBytes(userData.rest, 4) IN IF ~groupId.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(groupId.rest, 10) IN IF ~marketMaker.ok THEN Fail ELSE
    LET targetCancelUsername == ReadBytes(marketMaker.rest, 16) IN IF ~targetCancelUsername.ok THEN Fail ELSE
    LET targetCancelMpid == ReadBytes(targetCancelUsername.rest, 4) IN IF ~targetCancelMpid.ok THEN Fail ELSE
    LET bulkAction == ReadBytes(targetCancelMpid.rest, 1) IN IF ~bulkAction.ok THEN Fail ELSE
    LET cancelScope == ReadBytes(bulkAction.rest, 1) IN IF ~cancelScope.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         symbolId               |-> symbolId.value,
         mpid                   |-> mpid.value,
         orderId                |-> orderId.value,
         refClOrdId             |-> refClOrdId.value,
         origClOrdId            |-> origClOrdId.value,
         price                  |-> price.value,
         orderQty               |-> orderQty.value,
         leavesQty              |-> leavesQty.value,
         sideU81                |-> sideU81.value,
         locateReqdU81          |-> locateReqdU81.value,
         reasonCode             |-> reasonCode.value,
         ackType                |-> ackType.value,
         bitfieldFlowIndicator  |-> bitfieldFlowIndicator.value,
         userData               |-> userData.value,
         groupId                |-> groupId.value,
         marketMaker            |-> marketMaker.value,
         targetCancelUsername   |-> targetCancelUsername.value,
         targetCancelMpid       |-> targetCancelMpid.value,
         bulkAction             |-> bulkAction.value,
         cancelScope            |-> cancelScope.value ], cancelScope.rest)

ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      symbolId               |-> [i \in 1 .. 4 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      refClOrdId             |-> [i \in 1 .. 8 |-> 0],
      origClOrdId            |-> [i \in 1 .. 8 |-> 0],
      price                  |-> [i \in 1 .. 8 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      leavesQty              |-> [i \in 1 .. 4 |-> 0],
      sideU81                |-> [i \in 1 .. 1 |-> 0],
      locateReqdU81          |-> [i \in 1 .. 1 |-> 0],
      reasonCode             |-> [i \in 1 .. 2 |-> 0],
      ackType                |-> [i \in 1 .. 1 |-> 0],
      bitfieldFlowIndicator  |-> [i \in 1 .. 1 |-> 0],
      userData               |-> [i \in 1 .. 10 |-> 0],
      groupId                |-> [i \in 1 .. 4 |-> 0],
      marketMaker            |-> [i \in 1 .. 10 |-> 0],
      targetCancelUsername   |-> [i \in 1 .. 16 |-> 0],
      targetCancelMpid       |-> [i \in 1 .. 4 |-> 0],
      bulkAction             |-> [i \in 1 .. 1 |-> 0],
      cancelScope            |-> [i \in 1 .. 1 |-> 0] ]

(* Order Single Complex Modify Cancel Request Acknowledgment And Urout Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage ==
    { ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.refClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.origClOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.sideU81 = one] : one \in Sample(1) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.locateReqdU81 = one] : one \in Sample(1) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.ackType = one] : one \in Sample(1) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.bitfieldFlowIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.userData = one] : one \in Sample(10) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.groupId = one] : one \in Sample(4) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.marketMaker = one] : one \in Sample(10) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.targetCancelUsername = one] : one \in Sample(16) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.targetCancelMpid = one] : one \in Sample(4) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.bulkAction = one] : one \in Sample(1) }
        \cup { [ZeroOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage EXCEPT !.cancelScope = one] : one \in Sample(1) }

(***************************************************************************)
(* Order Priority Update Acknowledgment Message: 60 bytes                  *)
(***************************************************************************)

OrderPriorityUpdateAcknowledgmentMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      symbolId               : Sample(4),
      mpid                   : Sample(4),
      orderId                : Sample(8),
      clOrdId                : Sample(8),
      workingPrice           : Sample(8),
      orderQty               : Sample(4),
      workingAwayFromDisplay : Sample(1),
      preLiquidityIndicator  : Sample(4),
      ackType                : Sample(1),
      userData               : Sample(10) ]

EncodeOrderPriorityUpdateAcknowledgmentMessage(message) ==
    message.transactTimeTimestamp8
        \o message.symbolId
        \o message.mpid
        \o message.orderId
        \o message.clOrdId
        \o message.workingPrice
        \o message.orderQty
        \o message.workingAwayFromDisplay
        \o message.preLiquidityIndicator
        \o message.ackType
        \o message.userData

DecodeOrderPriorityUpdateAcknowledgmentMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET symbolId == ReadBytes(transactTimeTimestamp8.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET mpid == ReadBytes(symbolId.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET orderId == ReadBytes(mpid.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET workingPrice == ReadBytes(clOrdId.rest, 8) IN IF ~workingPrice.ok THEN Fail ELSE
    LET orderQty == ReadBytes(workingPrice.rest, 4) IN IF ~orderQty.ok THEN Fail ELSE
    LET workingAwayFromDisplay == ReadBytes(orderQty.rest, 1) IN IF ~workingAwayFromDisplay.ok THEN Fail ELSE
    LET preLiquidityIndicator == ReadBytes(workingAwayFromDisplay.rest, 4) IN IF ~preLiquidityIndicator.ok THEN Fail ELSE
    LET ackType == ReadBytes(preLiquidityIndicator.rest, 1) IN IF ~ackType.ok THEN Fail ELSE
    LET userData == ReadBytes(ackType.rest, 10) IN IF ~userData.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         symbolId               |-> symbolId.value,
         mpid                   |-> mpid.value,
         orderId                |-> orderId.value,
         clOrdId                |-> clOrdId.value,
         workingPrice           |-> workingPrice.value,
         orderQty               |-> orderQty.value,
         workingAwayFromDisplay |-> workingAwayFromDisplay.value,
         preLiquidityIndicator  |-> preLiquidityIndicator.value,
         ackType                |-> ackType.value,
         userData               |-> userData.value ], userData.rest)

ZeroOrderPriorityUpdateAcknowledgmentMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      symbolId               |-> [i \in 1 .. 4 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      workingPrice           |-> [i \in 1 .. 8 |-> 0],
      orderQty               |-> [i \in 1 .. 4 |-> 0],
      workingAwayFromDisplay |-> [i \in 1 .. 1 |-> 0],
      preLiquidityIndicator  |-> [i \in 1 .. 4 |-> 0],
      ackType                |-> [i \in 1 .. 1 |-> 0],
      userData               |-> [i \in 1 .. 10 |-> 0] ]

(* Order Priority Update Acknowledgment Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderPriorityUpdateAcknowledgmentMessage ==
    { ZeroOrderPriorityUpdateAcknowledgmentMessage }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.workingPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.orderQty = one] : one \in Sample(4) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.workingAwayFromDisplay = one] : one \in Sample(1) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.preLiquidityIndicator = one] : one \in Sample(4) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.ackType = one] : one \in Sample(1) }
        \cup { [ZeroOrderPriorityUpdateAcknowledgmentMessage EXCEPT !.userData = one] : one \in Sample(10) }

(***************************************************************************)
(* Sub Msg Header: 4 bytes                                                 *)
(***************************************************************************)

SubMsgHeader2 ==
    [ subMsgType   : Sample(2),
      subMsgLength : Sample(2) ]

EncodeSubMsgHeader2(message) ==
    message.subMsgType
        \o message.subMsgLength

DecodeSubMsgHeader2(bytes) ==
    LET subMsgType == ReadBytes(bytes, 2) IN IF ~subMsgType.ok THEN Fail ELSE
    LET subMsgLength == ReadBytes(subMsgType.rest, 2) IN IF ~subMsgLength.ok THEN Fail ELSE
    Ok([ subMsgType   |-> subMsgType.value,
         subMsgLength |-> subMsgLength.value ], subMsgLength.rest)

ZeroSubMsgHeader2 ==
    [ subMsgType   |-> [i \in 1 .. 2 |-> 0],
      subMsgLength |-> [i \in 1 .. 2 |-> 0] ]

(* Sub Msg Header at zero, then each field in turn at the values it is checked at *)
CheckedSubMsgHeader2 ==
    { ZeroSubMsgHeader2 }
        \cup { [ZeroSubMsgHeader2 EXCEPT !.subMsgType = one] : one \in Sample(2) }
        \cup { [ZeroSubMsgHeader2 EXCEPT !.subMsgLength = one] : one \in Sample(2) }

(***************************************************************************)
(* Optional Order Add On: 47 bytes                                         *)
(***************************************************************************)

OptionalOrderAddOn2 ==
    [ subMsgHeader    : SubMsgHeader2,
      stopPx          : Sample(8),
      maxFloor        : Sample(4),
      deliverToCompId : Sample(5),
      clearingFirm    : Sample(5),
      optionalData    : Sample(16),
      clearingAccount : Sample(5) ]

EncodeOptionalOrderAddOn2(message) ==
    EncodeSubMsgHeader2(message.subMsgHeader)
        \o message.stopPx
        \o message.maxFloor
        \o message.deliverToCompId
        \o message.clearingFirm
        \o message.optionalData
        \o message.clearingAccount

DecodeOptionalOrderAddOn2(bytes) ==
    LET subMsgHeader == DecodeSubMsgHeader2(bytes) IN IF ~subMsgHeader.ok THEN Fail ELSE
    LET stopPx == ReadBytes(subMsgHeader.rest, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET maxFloor == ReadBytes(stopPx.rest, 4) IN IF ~maxFloor.ok THEN Fail ELSE
    LET deliverToCompId == ReadBytes(maxFloor.rest, 5) IN IF ~deliverToCompId.ok THEN Fail ELSE
    LET clearingFirm == ReadBytes(deliverToCompId.rest, 5) IN IF ~clearingFirm.ok THEN Fail ELSE
    LET optionalData == ReadBytes(clearingFirm.rest, 16) IN IF ~optionalData.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(optionalData.rest, 5) IN IF ~clearingAccount.ok THEN Fail ELSE
    Ok([ subMsgHeader    |-> subMsgHeader.value,
         stopPx          |-> stopPx.value,
         maxFloor        |-> maxFloor.value,
         deliverToCompId |-> deliverToCompId.value,
         clearingFirm    |-> clearingFirm.value,
         optionalData    |-> optionalData.value,
         clearingAccount |-> clearingAccount.value ], clearingAccount.rest)

ZeroOptionalOrderAddOn2 ==
    [ subMsgHeader    |-> ZeroSubMsgHeader2,
      stopPx          |-> [i \in 1 .. 8 |-> 0],
      maxFloor        |-> [i \in 1 .. 4 |-> 0],
      deliverToCompId |-> [i \in 1 .. 5 |-> 0],
      clearingFirm    |-> [i \in 1 .. 5 |-> 0],
      optionalData    |-> [i \in 1 .. 16 |-> 0],
      clearingAccount |-> [i \in 1 .. 5 |-> 0] ]

(* Optional Order Add On at zero, then each field in turn at the values it is checked at *)
CheckedOptionalOrderAddOn2 ==
    { ZeroOptionalOrderAddOn2 }
        \cup { [ZeroOptionalOrderAddOn2 EXCEPT !.subMsgHeader = one] : one \in CheckedSubMsgHeader2 }
        \cup { [ZeroOptionalOrderAddOn2 EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroOptionalOrderAddOn2 EXCEPT !.maxFloor = one] : one \in Sample(4) }
        \cup { [ZeroOptionalOrderAddOn2 EXCEPT !.deliverToCompId = one] : one \in Sample(5) }
        \cup { [ZeroOptionalOrderAddOn2 EXCEPT !.clearingFirm = one] : one \in Sample(5) }
        \cup { [ZeroOptionalOrderAddOn2 EXCEPT !.optionalData = one] : one \in Sample(16) }
        \cup { [ZeroOptionalOrderAddOn2 EXCEPT !.clearingAccount = one] : one \in Sample(5) }

(***************************************************************************)
(* What Seq Msg Length decides is present                                  *)
(***************************************************************************)

OptionalOrderAddOnCode2 == 183  \* 0xb7
SeqMsgLengthNoneCode2 == 136  \* 

SeqMsgLengthChoice2 ==
    [ tag : {OptionalOrderAddOnCode2}, body : OptionalOrderAddOn2 ]
        \cup [ tag : {SeqMsgLengthNoneCode2}, body : {[empty |-> 0]} ]

EncodeSeqMsgLengthChoice2(message) ==
    CASE message.tag = OptionalOrderAddOnCode2 -> EncodeOptionalOrderAddOn2(message.body)
      [] OTHER -> << >>

DecodeSeqMsgLengthChoice2(tag, bytes) ==
    LET read ==
            CASE tag = OptionalOrderAddOnCode2 -> DecodeOptionalOrderAddOn2(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSeqMsgLengthChoice2 == [tag |-> OptionalOrderAddOnCode2, body |-> ZeroOptionalOrderAddOn2]

(* Each Seq Msg Length in turn, at the values the message it names is checked at *)
CheckedSeqMsgLengthChoice2 ==
    { [tag |-> OptionalOrderAddOnCode2, body |-> one] : one \in CheckedOptionalOrderAddOn2 }
        \cup { [tag |-> SeqMsgLengthNoneCode2, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Execution Report Message                                                *)
(***************************************************************************)

ExecutionReportMessage ==
    [ transactTimeU648         : Sample(8),
      symbolId                 : Sample(4),
      mpid                     : Sample(4),
      orderId                  : Sample(8),
      clOrdId                  : Sample(8),
      dealId                   : Sample(8),
      lastPx                   : Sample(8),
      leavesQty                : Sample(4),
      cumQty                   : Sample(4),
      lastQty                  : Sample(4),
      liquidityIndicator       : Sample(4),
      multilegReportingType    : Sample(1),
      reserved1                : Sample(1),
      reserved2                : Sample(2),
      locateReqdU81            : Sample(1),
      participantType          : Sample(1),
      reasonCode               : Sample(2),
      userData                 : Sample(10),
      sideU81                  : Sample(1),
      marketMaker              : Sample(10),
      contraMarketMaker        : Sample(10),
      contraClearingFirm       : Sample(5),
      contraMpid               : Sample(4),
      contraOpenClose          : Sample(1),
      contraCustomerOrFirm     : Sample(1),
      contraClearingAccount    : Sample(5),
      contraCrossType          : Sample(2),
      contraCoveredOrUncovered : Sample(1),
      coveredOrUncovered       : Sample(1),
      crossId                  : Sample(8),
      openCloseU81             : Sample(1),
      seqMsgLengthChoice       : SeqMsgLengthChoice2 ]

EncodeExecutionReportMessage(message) ==
    message.transactTimeU648
        \o message.symbolId
        \o message.mpid
        \o message.orderId
        \o message.clOrdId
        \o message.dealId
        \o message.lastPx
        \o message.leavesQty
        \o message.cumQty
        \o message.lastQty
        \o message.liquidityIndicator
        \o message.multilegReportingType
        \o message.reserved1
        \o message.reserved2
        \o message.locateReqdU81
        \o message.participantType
        \o message.reasonCode
        \o message.userData
        \o message.sideU81
        \o message.marketMaker
        \o message.contraMarketMaker
        \o message.contraClearingFirm
        \o message.contraMpid
        \o message.contraOpenClose
        \o message.contraCustomerOrFirm
        \o message.contraClearingAccount
        \o message.contraCrossType
        \o message.contraCoveredOrUncovered
        \o message.coveredOrUncovered
        \o message.crossId
        \o message.openCloseU81
        \o EncodeSeqMsgLengthChoice2(message.seqMsgLengthChoice)

DecodeExecutionReportMessage(bytes) ==
    LET transactTimeU648 == ReadBytes(bytes, 8) IN IF ~transactTimeU648.ok THEN Fail ELSE
    LET symbolId == ReadBytes(transactTimeU648.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET mpid == ReadBytes(symbolId.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET orderId == ReadBytes(mpid.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET dealId == ReadBytes(clOrdId.rest, 8) IN IF ~dealId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(dealId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastPx.rest, 4) IN IF ~leavesQty.ok THEN Fail ELSE
    LET cumQty == ReadBytes(leavesQty.rest, 4) IN IF ~cumQty.ok THEN Fail ELSE
    LET lastQty == ReadBytes(cumQty.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET liquidityIndicator == ReadBytes(lastQty.rest, 4) IN IF ~liquidityIndicator.ok THEN Fail ELSE
    LET multilegReportingType == ReadBytes(liquidityIndicator.rest, 1) IN IF ~multilegReportingType.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(multilegReportingType.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET reserved2 == ReadBytes(reserved1.rest, 2) IN IF ~reserved2.ok THEN Fail ELSE
    LET locateReqdU81 == ReadBytes(reserved2.rest, 1) IN IF ~locateReqdU81.ok THEN Fail ELSE
    LET participantType == ReadBytes(locateReqdU81.rest, 1) IN IF ~participantType.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(participantType.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET userData == ReadBytes(reasonCode.rest, 10) IN IF ~userData.ok THEN Fail ELSE
    LET sideU81 == ReadBytes(userData.rest, 1) IN IF ~sideU81.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(sideU81.rest, 10) IN IF ~marketMaker.ok THEN Fail ELSE
    LET contraMarketMaker == ReadBytes(marketMaker.rest, 10) IN IF ~contraMarketMaker.ok THEN Fail ELSE
    LET contraClearingFirm == ReadBytes(contraMarketMaker.rest, 5) IN IF ~contraClearingFirm.ok THEN Fail ELSE
    LET contraMpid == ReadBytes(contraClearingFirm.rest, 4) IN IF ~contraMpid.ok THEN Fail ELSE
    LET contraOpenClose == ReadBytes(contraMpid.rest, 1) IN IF ~contraOpenClose.ok THEN Fail ELSE
    LET contraCustomerOrFirm == ReadBytes(contraOpenClose.rest, 1) IN IF ~contraCustomerOrFirm.ok THEN Fail ELSE
    LET contraClearingAccount == ReadBytes(contraCustomerOrFirm.rest, 5) IN IF ~contraClearingAccount.ok THEN Fail ELSE
    LET contraCrossType == ReadBytes(contraClearingAccount.rest, 2) IN IF ~contraCrossType.ok THEN Fail ELSE
    LET contraCoveredOrUncovered == ReadBytes(contraCrossType.rest, 1) IN IF ~contraCoveredOrUncovered.ok THEN Fail ELSE
    LET coveredOrUncovered == ReadBytes(contraCoveredOrUncovered.rest, 1) IN IF ~coveredOrUncovered.ok THEN Fail ELSE
    LET crossId == ReadBytes(coveredOrUncovered.rest, 8) IN IF ~crossId.ok THEN Fail ELSE
    LET openCloseU81 == ReadBytes(crossId.rest, 1) IN IF ~openCloseU81.ok THEN Fail ELSE
    LET seqMsgLengthChoice == DecodeSeqMsgLengthChoice2(Len(bytes) + 4, openCloseU81.rest) IN IF ~seqMsgLengthChoice.ok THEN Fail ELSE
    Ok([ transactTimeU648         |-> transactTimeU648.value,
         symbolId                 |-> symbolId.value,
         mpid                     |-> mpid.value,
         orderId                  |-> orderId.value,
         clOrdId                  |-> clOrdId.value,
         dealId                   |-> dealId.value,
         lastPx                   |-> lastPx.value,
         leavesQty                |-> leavesQty.value,
         cumQty                   |-> cumQty.value,
         lastQty                  |-> lastQty.value,
         liquidityIndicator       |-> liquidityIndicator.value,
         multilegReportingType    |-> multilegReportingType.value,
         reserved1                |-> reserved1.value,
         reserved2                |-> reserved2.value,
         locateReqdU81            |-> locateReqdU81.value,
         participantType          |-> participantType.value,
         reasonCode               |-> reasonCode.value,
         userData                 |-> userData.value,
         sideU81                  |-> sideU81.value,
         marketMaker              |-> marketMaker.value,
         contraMarketMaker        |-> contraMarketMaker.value,
         contraClearingFirm       |-> contraClearingFirm.value,
         contraMpid               |-> contraMpid.value,
         contraOpenClose          |-> contraOpenClose.value,
         contraCustomerOrFirm     |-> contraCustomerOrFirm.value,
         contraClearingAccount    |-> contraClearingAccount.value,
         contraCrossType          |-> contraCrossType.value,
         contraCoveredOrUncovered |-> contraCoveredOrUncovered.value,
         coveredOrUncovered       |-> coveredOrUncovered.value,
         crossId                  |-> crossId.value,
         openCloseU81             |-> openCloseU81.value,
         seqMsgLengthChoice       |-> seqMsgLengthChoice.value ], seqMsgLengthChoice.rest)

ZeroExecutionReportMessage ==
    [ transactTimeU648         |-> [i \in 1 .. 8 |-> 0],
      symbolId                 |-> [i \in 1 .. 4 |-> 0],
      mpid                     |-> [i \in 1 .. 4 |-> 0],
      orderId                  |-> [i \in 1 .. 8 |-> 0],
      clOrdId                  |-> [i \in 1 .. 8 |-> 0],
      dealId                   |-> [i \in 1 .. 8 |-> 0],
      lastPx                   |-> [i \in 1 .. 8 |-> 0],
      leavesQty                |-> [i \in 1 .. 4 |-> 0],
      cumQty                   |-> [i \in 1 .. 4 |-> 0],
      lastQty                  |-> [i \in 1 .. 4 |-> 0],
      liquidityIndicator       |-> [i \in 1 .. 4 |-> 0],
      multilegReportingType    |-> [i \in 1 .. 1 |-> 0],
      reserved1                |-> [i \in 1 .. 1 |-> 0],
      reserved2                |-> [i \in 1 .. 2 |-> 0],
      locateReqdU81            |-> [i \in 1 .. 1 |-> 0],
      participantType          |-> [i \in 1 .. 1 |-> 0],
      reasonCode               |-> [i \in 1 .. 2 |-> 0],
      userData                 |-> [i \in 1 .. 10 |-> 0],
      sideU81                  |-> [i \in 1 .. 1 |-> 0],
      marketMaker              |-> [i \in 1 .. 10 |-> 0],
      contraMarketMaker        |-> [i \in 1 .. 10 |-> 0],
      contraClearingFirm       |-> [i \in 1 .. 5 |-> 0],
      contraMpid               |-> [i \in 1 .. 4 |-> 0],
      contraOpenClose          |-> [i \in 1 .. 1 |-> 0],
      contraCustomerOrFirm     |-> [i \in 1 .. 1 |-> 0],
      contraClearingAccount    |-> [i \in 1 .. 5 |-> 0],
      contraCrossType          |-> [i \in 1 .. 2 |-> 0],
      contraCoveredOrUncovered |-> [i \in 1 .. 1 |-> 0],
      coveredOrUncovered       |-> [i \in 1 .. 1 |-> 0],
      crossId                  |-> [i \in 1 .. 8 |-> 0],
      openCloseU81             |-> [i \in 1 .. 1 |-> 0],
      seqMsgLengthChoice       |-> ZeroSeqMsgLengthChoice2 ]

(* Execution Report Message at zero, then each field in turn at the values it is checked at *)
CheckedExecutionReportMessage ==
    { ZeroExecutionReportMessage }
        \cup { [ZeroExecutionReportMessage EXCEPT !.transactTimeU648 = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.dealId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.leavesQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.cumQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.liquidityIndicator = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.multilegReportingType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.reserved2 = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.locateReqdU81 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.participantType = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.userData = one] : one \in Sample(10) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.sideU81 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.marketMaker = one] : one \in Sample(10) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.contraMarketMaker = one] : one \in Sample(10) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.contraClearingFirm = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.contraMpid = one] : one \in Sample(4) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.contraOpenClose = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.contraCustomerOrFirm = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.contraClearingAccount = one] : one \in Sample(5) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.contraCrossType = one] : one \in Sample(2) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.contraCoveredOrUncovered = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.coveredOrUncovered = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.crossId = one] : one \in Sample(8) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.openCloseU81 = one] : one \in Sample(1) }
        \cup { [ZeroExecutionReportMessage EXCEPT !.seqMsgLengthChoice = one] : one \in CheckedSeqMsgLengthChoice2 }

(***************************************************************************)
(* Stream Id: 8 bytes                                                      *)
(***************************************************************************)

StreamId5 ==
    [ sess  : Sample(4),
      value : Sample(4) ]

EncodeStreamId5(message) ==
    message.sess
        \o message.value

DecodeStreamId5(bytes) ==
    LET sess == ReadBytes(bytes, 4) IN IF ~sess.ok THEN Fail ELSE
    LET value == ReadBytes(sess.rest, 4) IN IF ~value.ok THEN Fail ELSE
    Ok([ sess  |-> sess.value,
         value |-> value.value ], value.rest)

ZeroStreamId5 ==
    [ sess  |-> [i \in 1 .. 4 |-> 0],
      value |-> [i \in 1 .. 4 |-> 0] ]

(* Stream Id at zero, then each field in turn at the values it is checked at *)
CheckedStreamId5 ==
    { ZeroStreamId5 }
        \cup { [ZeroStreamId5 EXCEPT !.sess = one] : one \in Sample(4) }
        \cup { [ZeroStreamId5 EXCEPT !.value = one] : one \in Sample(4) }

(***************************************************************************)
(* Ref Seq Msg Id: 16 bytes                                                *)
(***************************************************************************)

RefSeqMsgId ==
    [ streamId : StreamId5,
      seq      : Sample(8) ]

EncodeRefSeqMsgId(message) ==
    EncodeStreamId5(message.streamId)
        \o message.seq

DecodeRefSeqMsgId(bytes) ==
    LET streamId == DecodeStreamId5(bytes) IN IF ~streamId.ok THEN Fail ELSE
    LET seq == ReadBytes(streamId.rest, 8) IN IF ~seq.ok THEN Fail ELSE
    Ok([ streamId |-> streamId.value,
         seq      |-> seq.value ], seq.rest)

ZeroRefSeqMsgId ==
    [ streamId |-> ZeroStreamId5,
      seq      |-> [i \in 1 .. 8 |-> 0] ]

(* Ref Seq Msg Id at zero, then each field in turn at the values it is checked at *)
CheckedRefSeqMsgId ==
    { ZeroRefSeqMsgId }
        \cup { [ZeroRefSeqMsgId EXCEPT !.streamId = one] : one \in CheckedStreamId5 }
        \cup { [ZeroRefSeqMsgId EXCEPT !.seq = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Bust Correct Message: 81 bytes                                    *)
(***************************************************************************)

TradeBustCorrectMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      symbolId               : Sample(4),
      mpid                   : Sample(4),
      orderId                : Sample(8),
      clOrdId                : Sample(8),
      refSeqMsgId            : RefSeqMsgId,
      dealId                 : Sample(8),
      lastPx                 : Sample(8),
      lastQty                : Sample(4),
      reasonCode             : Sample(2),
      userData               : Sample(10),
      bustCorrectIndicator   : Sample(1) ]

EncodeTradeBustCorrectMessage(message) ==
    message.transactTimeTimestamp8
        \o message.symbolId
        \o message.mpid
        \o message.orderId
        \o message.clOrdId
        \o EncodeRefSeqMsgId(message.refSeqMsgId)
        \o message.dealId
        \o message.lastPx
        \o message.lastQty
        \o message.reasonCode
        \o message.userData
        \o message.bustCorrectIndicator

DecodeTradeBustCorrectMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET symbolId == ReadBytes(transactTimeTimestamp8.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET mpid == ReadBytes(symbolId.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET orderId == ReadBytes(mpid.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(orderId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET refSeqMsgId == DecodeRefSeqMsgId(clOrdId.rest) IN IF ~refSeqMsgId.ok THEN Fail ELSE
    LET dealId == ReadBytes(refSeqMsgId.rest, 8) IN IF ~dealId.ok THEN Fail ELSE
    LET lastPx == ReadBytes(dealId.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 4) IN IF ~lastQty.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(lastQty.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET userData == ReadBytes(reasonCode.rest, 10) IN IF ~userData.ok THEN Fail ELSE
    LET bustCorrectIndicator == ReadBytes(userData.rest, 1) IN IF ~bustCorrectIndicator.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         symbolId               |-> symbolId.value,
         mpid                   |-> mpid.value,
         orderId                |-> orderId.value,
         clOrdId                |-> clOrdId.value,
         refSeqMsgId            |-> refSeqMsgId.value,
         dealId                 |-> dealId.value,
         lastPx                 |-> lastPx.value,
         lastQty                |-> lastQty.value,
         reasonCode             |-> reasonCode.value,
         userData               |-> userData.value,
         bustCorrectIndicator   |-> bustCorrectIndicator.value ], bustCorrectIndicator.rest)

ZeroTradeBustCorrectMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      symbolId               |-> [i \in 1 .. 4 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      orderId                |-> [i \in 1 .. 8 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      refSeqMsgId            |-> ZeroRefSeqMsgId,
      dealId                 |-> [i \in 1 .. 8 |-> 0],
      lastPx                 |-> [i \in 1 .. 8 |-> 0],
      lastQty                |-> [i \in 1 .. 4 |-> 0],
      reasonCode             |-> [i \in 1 .. 2 |-> 0],
      userData               |-> [i \in 1 .. 10 |-> 0],
      bustCorrectIndicator   |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Bust Correct Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeBustCorrectMessage ==
    { ZeroTradeBustCorrectMessage }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.refSeqMsgId = one] : one \in CheckedRefSeqMsgId }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.dealId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.lastQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.userData = one] : one \in Sample(10) }
        \cup { [ZeroTradeBustCorrectMessage EXCEPT !.bustCorrectIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Application Layer Reject Message: 41 bytes                              *)
(***************************************************************************)

ApplicationLayerRejectMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      symbolId               : Sample(4),
      mpid                   : Sample(4),
      clOrdId                : Sample(8),
      reasonCode             : Sample(2),
      rejectType             : Sample(1),
      userData               : Sample(10),
      reserved4              : Sample(4) ]

EncodeApplicationLayerRejectMessage(message) ==
    message.transactTimeTimestamp8
        \o message.symbolId
        \o message.mpid
        \o message.clOrdId
        \o message.reasonCode
        \o message.rejectType
        \o message.userData
        \o message.reserved4

DecodeApplicationLayerRejectMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET symbolId == ReadBytes(transactTimeTimestamp8.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET mpid == ReadBytes(symbolId.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(mpid.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(clOrdId.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET rejectType == ReadBytes(reasonCode.rest, 1) IN IF ~rejectType.ok THEN Fail ELSE
    LET userData == ReadBytes(rejectType.rest, 10) IN IF ~userData.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(userData.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         symbolId               |-> symbolId.value,
         mpid                   |-> mpid.value,
         clOrdId                |-> clOrdId.value,
         reasonCode             |-> reasonCode.value,
         rejectType             |-> rejectType.value,
         userData               |-> userData.value,
         reserved4              |-> reserved4.value ], reserved4.rest)

ZeroApplicationLayerRejectMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      symbolId               |-> [i \in 1 .. 4 |-> 0],
      mpid                   |-> [i \in 1 .. 4 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      reasonCode             |-> [i \in 1 .. 2 |-> 0],
      rejectType             |-> [i \in 1 .. 1 |-> 0],
      userData               |-> [i \in 1 .. 10 |-> 0],
      reserved4              |-> [i \in 1 .. 4 |-> 0] ]

(* Application Layer Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedApplicationLayerRejectMessage ==
    { ZeroApplicationLayerRejectMessage }
        \cup { [ZeroApplicationLayerRejectMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroApplicationLayerRejectMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroApplicationLayerRejectMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroApplicationLayerRejectMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroApplicationLayerRejectMessage EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroApplicationLayerRejectMessage EXCEPT !.rejectType = one] : one \in Sample(1) }
        \cup { [ZeroApplicationLayerRejectMessage EXCEPT !.userData = one] : one \in Sample(10) }
        \cup { [ZeroApplicationLayerRejectMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }

(***************************************************************************)
(* Risk Control Acknowledgement Message: 310 bytes                         *)
(***************************************************************************)

RiskControlAcknowledgementMessage ==
    [ symbolId                     : Sample(4),
      mpid                         : Sample(4),
      marketMaker                  : Sample(10),
      mpSubId                      : Sample(4),
      reserved4                    : Sample(4),
      clearingNumber               : Sample(5),
      clOrdId                      : Sample(8),
      riskAckType                  : Sample(1),
      riskUserCrd                  : Sample(4),
      riskUserType                 : Sample(1),
      riskControlType              : Sample(1),
      riskControlActivation        : Sample(1),
      riskActionType               : Sample(1),
      usdLimit                     : Sample(8),
      timeLimit                    : Sample(4),
      percentageLimit              : Sample(4),
      countLimit                   : Sample(4),
      breachActionResponse         : Sample(1),
      iocAttribution               : Sample(1),
      usdCalculation1              : Sample(8),
      usdCalculation2              : Sample(8),
      usdCalculation3              : Sample(8),
      usdCalculation4              : Sample(8),
      countCalculation             : Sample(4),
      blockedByBreachIndicator     : Sample(1),
      blockedByKillSwitchIndicator : Sample(1),
      reinstatementRequiredBySelf  : Sample(1),
      reinstatementRequiredByOther : Sample(1),
      riskRangeId                  : Sample(1),
      riskMinimumValue             : Sample(8),
      priceScale                   : Sample(1),
      reserved190                  : Sample(190) ]

EncodeRiskControlAcknowledgementMessage(message) ==
    message.symbolId
        \o message.mpid
        \o message.marketMaker
        \o message.mpSubId
        \o message.reserved4
        \o message.clearingNumber
        \o message.clOrdId
        \o message.riskAckType
        \o message.riskUserCrd
        \o message.riskUserType
        \o message.riskControlType
        \o message.riskControlActivation
        \o message.riskActionType
        \o message.usdLimit
        \o message.timeLimit
        \o message.percentageLimit
        \o message.countLimit
        \o message.breachActionResponse
        \o message.iocAttribution
        \o message.usdCalculation1
        \o message.usdCalculation2
        \o message.usdCalculation3
        \o message.usdCalculation4
        \o message.countCalculation
        \o message.blockedByBreachIndicator
        \o message.blockedByKillSwitchIndicator
        \o message.reinstatementRequiredBySelf
        \o message.reinstatementRequiredByOther
        \o message.riskRangeId
        \o message.riskMinimumValue
        \o message.priceScale
        \o message.reserved190

DecodeRiskControlAcknowledgementMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET mpid == ReadBytes(symbolId.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(mpid.rest, 10) IN IF ~marketMaker.ok THEN Fail ELSE
    LET mpSubId == ReadBytes(marketMaker.rest, 4) IN IF ~mpSubId.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(mpSubId.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET clearingNumber == ReadBytes(reserved4.rest, 5) IN IF ~clearingNumber.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(clearingNumber.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET riskAckType == ReadBytes(clOrdId.rest, 1) IN IF ~riskAckType.ok THEN Fail ELSE
    LET riskUserCrd == ReadBytes(riskAckType.rest, 4) IN IF ~riskUserCrd.ok THEN Fail ELSE
    LET riskUserType == ReadBytes(riskUserCrd.rest, 1) IN IF ~riskUserType.ok THEN Fail ELSE
    LET riskControlType == ReadBytes(riskUserType.rest, 1) IN IF ~riskControlType.ok THEN Fail ELSE
    LET riskControlActivation == ReadBytes(riskControlType.rest, 1) IN IF ~riskControlActivation.ok THEN Fail ELSE
    LET riskActionType == ReadBytes(riskControlActivation.rest, 1) IN IF ~riskActionType.ok THEN Fail ELSE
    LET usdLimit == ReadBytes(riskActionType.rest, 8) IN IF ~usdLimit.ok THEN Fail ELSE
    LET timeLimit == ReadBytes(usdLimit.rest, 4) IN IF ~timeLimit.ok THEN Fail ELSE
    LET percentageLimit == ReadBytes(timeLimit.rest, 4) IN IF ~percentageLimit.ok THEN Fail ELSE
    LET countLimit == ReadBytes(percentageLimit.rest, 4) IN IF ~countLimit.ok THEN Fail ELSE
    LET breachActionResponse == ReadBytes(countLimit.rest, 1) IN IF ~breachActionResponse.ok THEN Fail ELSE
    LET iocAttribution == ReadBytes(breachActionResponse.rest, 1) IN IF ~iocAttribution.ok THEN Fail ELSE
    LET usdCalculation1 == ReadBytes(iocAttribution.rest, 8) IN IF ~usdCalculation1.ok THEN Fail ELSE
    LET usdCalculation2 == ReadBytes(usdCalculation1.rest, 8) IN IF ~usdCalculation2.ok THEN Fail ELSE
    LET usdCalculation3 == ReadBytes(usdCalculation2.rest, 8) IN IF ~usdCalculation3.ok THEN Fail ELSE
    LET usdCalculation4 == ReadBytes(usdCalculation3.rest, 8) IN IF ~usdCalculation4.ok THEN Fail ELSE
    LET countCalculation == ReadBytes(usdCalculation4.rest, 4) IN IF ~countCalculation.ok THEN Fail ELSE
    LET blockedByBreachIndicator == ReadBytes(countCalculation.rest, 1) IN IF ~blockedByBreachIndicator.ok THEN Fail ELSE
    LET blockedByKillSwitchIndicator == ReadBytes(blockedByBreachIndicator.rest, 1) IN IF ~blockedByKillSwitchIndicator.ok THEN Fail ELSE
    LET reinstatementRequiredBySelf == ReadBytes(blockedByKillSwitchIndicator.rest, 1) IN IF ~reinstatementRequiredBySelf.ok THEN Fail ELSE
    LET reinstatementRequiredByOther == ReadBytes(reinstatementRequiredBySelf.rest, 1) IN IF ~reinstatementRequiredByOther.ok THEN Fail ELSE
    LET riskRangeId == ReadBytes(reinstatementRequiredByOther.rest, 1) IN IF ~riskRangeId.ok THEN Fail ELSE
    LET riskMinimumValue == ReadBytes(riskRangeId.rest, 8) IN IF ~riskMinimumValue.ok THEN Fail ELSE
    LET priceScale == ReadBytes(riskMinimumValue.rest, 1) IN IF ~priceScale.ok THEN Fail ELSE
    LET reserved190 == ReadBytes(priceScale.rest, 190) IN IF ~reserved190.ok THEN Fail ELSE
    Ok([ symbolId                     |-> symbolId.value,
         mpid                         |-> mpid.value,
         marketMaker                  |-> marketMaker.value,
         mpSubId                      |-> mpSubId.value,
         reserved4                    |-> reserved4.value,
         clearingNumber               |-> clearingNumber.value,
         clOrdId                      |-> clOrdId.value,
         riskAckType                  |-> riskAckType.value,
         riskUserCrd                  |-> riskUserCrd.value,
         riskUserType                 |-> riskUserType.value,
         riskControlType              |-> riskControlType.value,
         riskControlActivation        |-> riskControlActivation.value,
         riskActionType               |-> riskActionType.value,
         usdLimit                     |-> usdLimit.value,
         timeLimit                    |-> timeLimit.value,
         percentageLimit              |-> percentageLimit.value,
         countLimit                   |-> countLimit.value,
         breachActionResponse         |-> breachActionResponse.value,
         iocAttribution               |-> iocAttribution.value,
         usdCalculation1              |-> usdCalculation1.value,
         usdCalculation2              |-> usdCalculation2.value,
         usdCalculation3              |-> usdCalculation3.value,
         usdCalculation4              |-> usdCalculation4.value,
         countCalculation             |-> countCalculation.value,
         blockedByBreachIndicator     |-> blockedByBreachIndicator.value,
         blockedByKillSwitchIndicator |-> blockedByKillSwitchIndicator.value,
         reinstatementRequiredBySelf  |-> reinstatementRequiredBySelf.value,
         reinstatementRequiredByOther |-> reinstatementRequiredByOther.value,
         riskRangeId                  |-> riskRangeId.value,
         riskMinimumValue             |-> riskMinimumValue.value,
         priceScale                   |-> priceScale.value,
         reserved190                  |-> reserved190.value ], reserved190.rest)

ZeroRiskControlAcknowledgementMessage ==
    [ symbolId                     |-> [i \in 1 .. 4 |-> 0],
      mpid                         |-> [i \in 1 .. 4 |-> 0],
      marketMaker                  |-> [i \in 1 .. 10 |-> 0],
      mpSubId                      |-> [i \in 1 .. 4 |-> 0],
      reserved4                    |-> [i \in 1 .. 4 |-> 0],
      clearingNumber               |-> [i \in 1 .. 5 |-> 0],
      clOrdId                      |-> [i \in 1 .. 8 |-> 0],
      riskAckType                  |-> [i \in 1 .. 1 |-> 0],
      riskUserCrd                  |-> [i \in 1 .. 4 |-> 0],
      riskUserType                 |-> [i \in 1 .. 1 |-> 0],
      riskControlType              |-> [i \in 1 .. 1 |-> 0],
      riskControlActivation        |-> [i \in 1 .. 1 |-> 0],
      riskActionType               |-> [i \in 1 .. 1 |-> 0],
      usdLimit                     |-> [i \in 1 .. 8 |-> 0],
      timeLimit                    |-> [i \in 1 .. 4 |-> 0],
      percentageLimit              |-> [i \in 1 .. 4 |-> 0],
      countLimit                   |-> [i \in 1 .. 4 |-> 0],
      breachActionResponse         |-> [i \in 1 .. 1 |-> 0],
      iocAttribution               |-> [i \in 1 .. 1 |-> 0],
      usdCalculation1              |-> [i \in 1 .. 8 |-> 0],
      usdCalculation2              |-> [i \in 1 .. 8 |-> 0],
      usdCalculation3              |-> [i \in 1 .. 8 |-> 0],
      usdCalculation4              |-> [i \in 1 .. 8 |-> 0],
      countCalculation             |-> [i \in 1 .. 4 |-> 0],
      blockedByBreachIndicator     |-> [i \in 1 .. 1 |-> 0],
      blockedByKillSwitchIndicator |-> [i \in 1 .. 1 |-> 0],
      reinstatementRequiredBySelf  |-> [i \in 1 .. 1 |-> 0],
      reinstatementRequiredByOther |-> [i \in 1 .. 1 |-> 0],
      riskRangeId                  |-> [i \in 1 .. 1 |-> 0],
      riskMinimumValue             |-> [i \in 1 .. 8 |-> 0],
      priceScale                   |-> [i \in 1 .. 1 |-> 0],
      reserved190                  |-> [i \in 1 .. 190 |-> 0] ]

(* Risk Control Acknowledgement Message at zero, then each field in turn at the values it is checked at *)
CheckedRiskControlAcknowledgementMessage ==
    { ZeroRiskControlAcknowledgementMessage }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.marketMaker = one] : one \in Sample(10) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.mpSubId = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.clearingNumber = one] : one \in Sample(5) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.riskAckType = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.riskUserCrd = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.riskUserType = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.riskControlType = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.riskControlActivation = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.riskActionType = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.usdLimit = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.timeLimit = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.percentageLimit = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.countLimit = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.breachActionResponse = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.iocAttribution = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.usdCalculation1 = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.usdCalculation2 = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.usdCalculation3 = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.usdCalculation4 = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.countCalculation = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.blockedByBreachIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.blockedByKillSwitchIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.reinstatementRequiredBySelf = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.reinstatementRequiredByOther = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.riskRangeId = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.riskMinimumValue = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.priceScale = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAcknowledgementMessage EXCEPT !.reserved190 = one] : one \in Sample(190) }

(***************************************************************************)
(* Risk Control Alert Message: 301 bytes                                   *)
(***************************************************************************)

RiskControlAlertMessage ==
    [ symbolId                     : Sample(4),
      mpid                         : Sample(4),
      marketMaker                  : Sample(10),
      mpSubId                      : Sample(4),
      reserved4                    : Sample(4),
      clearingNumber               : Sample(5),
      riskUserCrd                  : Sample(4),
      riskUserType                 : Sample(1),
      riskControlType              : Sample(1),
      usdLimit                     : Sample(8),
      timeLimit                    : Sample(4),
      percentageLimit              : Sample(4),
      countLimit                   : Sample(4),
      breachActionResponse         : Sample(1),
      iocAttribution               : Sample(1),
      usdCalculation1              : Sample(8),
      usdCalculation2              : Sample(8),
      usdCalculation3              : Sample(8),
      usdCalculation4              : Sample(8),
      countCalculation             : Sample(4),
      riskActionType               : Sample(1),
      thresholdBreachLevel         : Sample(1),
      blockedByBreachIndicator     : Sample(1),
      blockedByKillSwitchIndicator : Sample(1),
      reinstatementRequiredBySelf  : Sample(1),
      reinstatementRequiredByOther : Sample(1),
      reserved200                  : Sample(200) ]

EncodeRiskControlAlertMessage(message) ==
    message.symbolId
        \o message.mpid
        \o message.marketMaker
        \o message.mpSubId
        \o message.reserved4
        \o message.clearingNumber
        \o message.riskUserCrd
        \o message.riskUserType
        \o message.riskControlType
        \o message.usdLimit
        \o message.timeLimit
        \o message.percentageLimit
        \o message.countLimit
        \o message.breachActionResponse
        \o message.iocAttribution
        \o message.usdCalculation1
        \o message.usdCalculation2
        \o message.usdCalculation3
        \o message.usdCalculation4
        \o message.countCalculation
        \o message.riskActionType
        \o message.thresholdBreachLevel
        \o message.blockedByBreachIndicator
        \o message.blockedByKillSwitchIndicator
        \o message.reinstatementRequiredBySelf
        \o message.reinstatementRequiredByOther
        \o message.reserved200

DecodeRiskControlAlertMessage(bytes) ==
    LET symbolId == ReadBytes(bytes, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET mpid == ReadBytes(symbolId.rest, 4) IN IF ~mpid.ok THEN Fail ELSE
    LET marketMaker == ReadBytes(mpid.rest, 10) IN IF ~marketMaker.ok THEN Fail ELSE
    LET mpSubId == ReadBytes(marketMaker.rest, 4) IN IF ~mpSubId.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(mpSubId.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET clearingNumber == ReadBytes(reserved4.rest, 5) IN IF ~clearingNumber.ok THEN Fail ELSE
    LET riskUserCrd == ReadBytes(clearingNumber.rest, 4) IN IF ~riskUserCrd.ok THEN Fail ELSE
    LET riskUserType == ReadBytes(riskUserCrd.rest, 1) IN IF ~riskUserType.ok THEN Fail ELSE
    LET riskControlType == ReadBytes(riskUserType.rest, 1) IN IF ~riskControlType.ok THEN Fail ELSE
    LET usdLimit == ReadBytes(riskControlType.rest, 8) IN IF ~usdLimit.ok THEN Fail ELSE
    LET timeLimit == ReadBytes(usdLimit.rest, 4) IN IF ~timeLimit.ok THEN Fail ELSE
    LET percentageLimit == ReadBytes(timeLimit.rest, 4) IN IF ~percentageLimit.ok THEN Fail ELSE
    LET countLimit == ReadBytes(percentageLimit.rest, 4) IN IF ~countLimit.ok THEN Fail ELSE
    LET breachActionResponse == ReadBytes(countLimit.rest, 1) IN IF ~breachActionResponse.ok THEN Fail ELSE
    LET iocAttribution == ReadBytes(breachActionResponse.rest, 1) IN IF ~iocAttribution.ok THEN Fail ELSE
    LET usdCalculation1 == ReadBytes(iocAttribution.rest, 8) IN IF ~usdCalculation1.ok THEN Fail ELSE
    LET usdCalculation2 == ReadBytes(usdCalculation1.rest, 8) IN IF ~usdCalculation2.ok THEN Fail ELSE
    LET usdCalculation3 == ReadBytes(usdCalculation2.rest, 8) IN IF ~usdCalculation3.ok THEN Fail ELSE
    LET usdCalculation4 == ReadBytes(usdCalculation3.rest, 8) IN IF ~usdCalculation4.ok THEN Fail ELSE
    LET countCalculation == ReadBytes(usdCalculation4.rest, 4) IN IF ~countCalculation.ok THEN Fail ELSE
    LET riskActionType == ReadBytes(countCalculation.rest, 1) IN IF ~riskActionType.ok THEN Fail ELSE
    LET thresholdBreachLevel == ReadBytes(riskActionType.rest, 1) IN IF ~thresholdBreachLevel.ok THEN Fail ELSE
    LET blockedByBreachIndicator == ReadBytes(thresholdBreachLevel.rest, 1) IN IF ~blockedByBreachIndicator.ok THEN Fail ELSE
    LET blockedByKillSwitchIndicator == ReadBytes(blockedByBreachIndicator.rest, 1) IN IF ~blockedByKillSwitchIndicator.ok THEN Fail ELSE
    LET reinstatementRequiredBySelf == ReadBytes(blockedByKillSwitchIndicator.rest, 1) IN IF ~reinstatementRequiredBySelf.ok THEN Fail ELSE
    LET reinstatementRequiredByOther == ReadBytes(reinstatementRequiredBySelf.rest, 1) IN IF ~reinstatementRequiredByOther.ok THEN Fail ELSE
    LET reserved200 == ReadBytes(reinstatementRequiredByOther.rest, 200) IN IF ~reserved200.ok THEN Fail ELSE
    Ok([ symbolId                     |-> symbolId.value,
         mpid                         |-> mpid.value,
         marketMaker                  |-> marketMaker.value,
         mpSubId                      |-> mpSubId.value,
         reserved4                    |-> reserved4.value,
         clearingNumber               |-> clearingNumber.value,
         riskUserCrd                  |-> riskUserCrd.value,
         riskUserType                 |-> riskUserType.value,
         riskControlType              |-> riskControlType.value,
         usdLimit                     |-> usdLimit.value,
         timeLimit                    |-> timeLimit.value,
         percentageLimit              |-> percentageLimit.value,
         countLimit                   |-> countLimit.value,
         breachActionResponse         |-> breachActionResponse.value,
         iocAttribution               |-> iocAttribution.value,
         usdCalculation1              |-> usdCalculation1.value,
         usdCalculation2              |-> usdCalculation2.value,
         usdCalculation3              |-> usdCalculation3.value,
         usdCalculation4              |-> usdCalculation4.value,
         countCalculation             |-> countCalculation.value,
         riskActionType               |-> riskActionType.value,
         thresholdBreachLevel         |-> thresholdBreachLevel.value,
         blockedByBreachIndicator     |-> blockedByBreachIndicator.value,
         blockedByKillSwitchIndicator |-> blockedByKillSwitchIndicator.value,
         reinstatementRequiredBySelf  |-> reinstatementRequiredBySelf.value,
         reinstatementRequiredByOther |-> reinstatementRequiredByOther.value,
         reserved200                  |-> reserved200.value ], reserved200.rest)

ZeroRiskControlAlertMessage ==
    [ symbolId                     |-> [i \in 1 .. 4 |-> 0],
      mpid                         |-> [i \in 1 .. 4 |-> 0],
      marketMaker                  |-> [i \in 1 .. 10 |-> 0],
      mpSubId                      |-> [i \in 1 .. 4 |-> 0],
      reserved4                    |-> [i \in 1 .. 4 |-> 0],
      clearingNumber               |-> [i \in 1 .. 5 |-> 0],
      riskUserCrd                  |-> [i \in 1 .. 4 |-> 0],
      riskUserType                 |-> [i \in 1 .. 1 |-> 0],
      riskControlType              |-> [i \in 1 .. 1 |-> 0],
      usdLimit                     |-> [i \in 1 .. 8 |-> 0],
      timeLimit                    |-> [i \in 1 .. 4 |-> 0],
      percentageLimit              |-> [i \in 1 .. 4 |-> 0],
      countLimit                   |-> [i \in 1 .. 4 |-> 0],
      breachActionResponse         |-> [i \in 1 .. 1 |-> 0],
      iocAttribution               |-> [i \in 1 .. 1 |-> 0],
      usdCalculation1              |-> [i \in 1 .. 8 |-> 0],
      usdCalculation2              |-> [i \in 1 .. 8 |-> 0],
      usdCalculation3              |-> [i \in 1 .. 8 |-> 0],
      usdCalculation4              |-> [i \in 1 .. 8 |-> 0],
      countCalculation             |-> [i \in 1 .. 4 |-> 0],
      riskActionType               |-> [i \in 1 .. 1 |-> 0],
      thresholdBreachLevel         |-> [i \in 1 .. 1 |-> 0],
      blockedByBreachIndicator     |-> [i \in 1 .. 1 |-> 0],
      blockedByKillSwitchIndicator |-> [i \in 1 .. 1 |-> 0],
      reinstatementRequiredBySelf  |-> [i \in 1 .. 1 |-> 0],
      reinstatementRequiredByOther |-> [i \in 1 .. 1 |-> 0],
      reserved200                  |-> [i \in 1 .. 200 |-> 0] ]

(* Risk Control Alert Message at zero, then each field in turn at the values it is checked at *)
CheckedRiskControlAlertMessage ==
    { ZeroRiskControlAlertMessage }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.mpid = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.marketMaker = one] : one \in Sample(10) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.mpSubId = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.clearingNumber = one] : one \in Sample(5) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.riskUserCrd = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.riskUserType = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.riskControlType = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.usdLimit = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.timeLimit = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.percentageLimit = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.countLimit = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.breachActionResponse = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.iocAttribution = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.usdCalculation1 = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.usdCalculation2 = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.usdCalculation3 = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.usdCalculation4 = one] : one \in Sample(8) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.countCalculation = one] : one \in Sample(4) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.riskActionType = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.thresholdBreachLevel = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.blockedByBreachIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.blockedByKillSwitchIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.reinstatementRequiredBySelf = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.reinstatementRequiredByOther = one] : one \in Sample(1) }
        \cup { [ZeroRiskControlAlertMessage EXCEPT !.reserved200 = one] : one \in Sample(200) }

(***************************************************************************)
(* Leg Group: 7 bytes                                                      *)
(***************************************************************************)

LegGroup ==
    [ legSymbolId : Sample(4),
      legRatioQty : Sample(2),
      legSide     : Sample(1) ]

EncodeLegGroup(message) ==
    message.legSymbolId
        \o message.legRatioQty
        \o message.legSide

DecodeLegGroup(bytes) ==
    LET legSymbolId == ReadBytes(bytes, 4) IN IF ~legSymbolId.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSymbolId.rest, 2) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(legRatioQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ legSymbolId |-> legSymbolId.value,
         legRatioQty |-> legRatioQty.value,
         legSide     |-> legSide.value ], legSide.rest)

ZeroLegGroup ==
    [ legSymbolId |-> [i \in 1 .. 4 |-> 0],
      legRatioQty |-> [i \in 1 .. 2 |-> 0],
      legSide     |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Group at zero, then each field in turn at the values it is checked at *)
CheckedLegGroup ==
    { ZeroLegGroup }
        \cup { [ZeroLegGroup EXCEPT !.legSymbolId = one] : one \in Sample(4) }
        \cup { [ZeroLegGroup EXCEPT !.legRatioQty = one] : one \in Sample(2) }
        \cup { [ZeroLegGroup EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Leg Group, written one after another *)
RECURSIVE EncodeLegGroupList(_)
EncodeLegGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegGroup(Head(messages)) \o EncodeLegGroupList(Tail(messages))

(* As many Leg Group as the field that counts them says *)
RECURSIVE ReadLegGroupList(_, _)
ReadLegGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Leg Group of each kind, for the lists that carry them *)
OneLegGroup == { ZeroLegGroup }

(***************************************************************************)
(* Complex Series Request Acknowledgement Message                          *)
(***************************************************************************)

ComplexSeriesRequestAcknowledgementMessage ==
    [ transactTimeTimestamp8 : Sample(8),
      clOrdId                : Sample(8),
      reasonCode             : Sample(2),
      symbolId               : Sample(4),
      sideU81                : Sample(1),
      legGroup               : SampleLists(OneLegGroup) ]

EncodeComplexSeriesRequestAcknowledgementMessage(message) ==
    message.transactTimeTimestamp8
        \o message.clOrdId
        \o message.reasonCode
        \o message.symbolId
        \o message.sideU81
        \o EncodeUIntBE(Len(message.legGroup), 1)
        \o EncodeLegGroupList(message.legGroup)

DecodeComplexSeriesRequestAcknowledgementMessage(bytes) ==
    LET transactTimeTimestamp8 == ReadBytes(bytes, 8) IN IF ~transactTimeTimestamp8.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(transactTimeTimestamp8.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET reasonCode == ReadBytes(clOrdId.rest, 2) IN IF ~reasonCode.ok THEN Fail ELSE
    LET symbolId == ReadBytes(reasonCode.rest, 4) IN IF ~symbolId.ok THEN Fail ELSE
    LET sideU81 == ReadBytes(symbolId.rest, 1) IN IF ~sideU81.ok THEN Fail ELSE
    LET repeatingGroups == ReadUIntBE(sideU81.rest, 1) IN IF ~repeatingGroups.ok THEN Fail ELSE
    LET legGroup == ReadLegGroupList(repeatingGroups.rest, repeatingGroups.value) IN IF ~legGroup.ok THEN Fail ELSE
    Ok([ transactTimeTimestamp8 |-> transactTimeTimestamp8.value,
         clOrdId                |-> clOrdId.value,
         reasonCode             |-> reasonCode.value,
         symbolId               |-> symbolId.value,
         sideU81                |-> sideU81.value,
         legGroup               |-> legGroup.value ], legGroup.rest)

ZeroComplexSeriesRequestAcknowledgementMessage ==
    [ transactTimeTimestamp8 |-> [i \in 1 .. 8 |-> 0],
      clOrdId                |-> [i \in 1 .. 8 |-> 0],
      reasonCode             |-> [i \in 1 .. 2 |-> 0],
      symbolId               |-> [i \in 1 .. 4 |-> 0],
      sideU81                |-> [i \in 1 .. 1 |-> 0],
      legGroup               |-> << >> ]

(* Complex Series Request Acknowledgement Message at zero, then each field in turn at the values it is checked at *)
CheckedComplexSeriesRequestAcknowledgementMessage ==
    { ZeroComplexSeriesRequestAcknowledgementMessage }
        \cup { [ZeroComplexSeriesRequestAcknowledgementMessage EXCEPT !.transactTimeTimestamp8 = one] : one \in Sample(8) }
        \cup { [ZeroComplexSeriesRequestAcknowledgementMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroComplexSeriesRequestAcknowledgementMessage EXCEPT !.reasonCode = one] : one \in Sample(2) }
        \cup { [ZeroComplexSeriesRequestAcknowledgementMessage EXCEPT !.symbolId = one] : one \in Sample(4) }
        \cup { [ZeroComplexSeriesRequestAcknowledgementMessage EXCEPT !.sideU81 = one] : one \in Sample(1) }
        \cup { [ZeroComplexSeriesRequestAcknowledgementMessage EXCEPT !.legGroup = one] : one \in SampleLists(OneLegGroup) }

(***************************************************************************)
(* Server Sequenced Message, selected by Seq Msg Type                      *)
(***************************************************************************)

UnderlyingSymbolReferenceDataMessageCode == 563  \* 0x233
SeriesReferenceDataMessageCode == 564  \* 0x234
MinimumPriceVariantClassReferenceDataMessageCode == 560  \* 0x230
MinimumPriceVariantLevelReferenceDataMessageCode == 561  \* 0x231
MpidConfigurationMessageCode == 626  \* 0x272
OptionsMarketMakerSymbolAppointmentReferenceDataMessageCode == 2099  \* 0x833
SessionConfigurationAcknowledgementMessageCode == 545  \* 0x221
OrderAndCancelReplaceAcknowledgementMessageCode == 617  \* 0x269
BulkQuoteAcknowledgmentType294MessageCode == 660  \* 0x294
BulkQuoteAcknowledgmentMessageCode == 776  \* 0x308
OrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessageCode == 632  \* 0x278
OrderPriorityUpdateAcknowledgmentMessageCode == 616  \* 0x268
ExecutionReportMessageCode == 661  \* 0x295
TradeBustCorrectMessageCode == 659  \* 0x293
ApplicationLayerRejectMessageCode == 615  \* 0x267
RiskControlAcknowledgementMessageCode == 818  \* 0x332
RiskControlAlertMessageCode == 819  \* 0x333
ComplexSeriesRequestAcknowledgementMessageCode == 856  \* 0x358

ServerSequencedMessage ==
    [ tag : {UnderlyingSymbolReferenceDataMessageCode}, body : UnderlyingSymbolReferenceDataMessage ]
        \cup [ tag : {SeriesReferenceDataMessageCode}, body : SeriesReferenceDataMessage ]
        \cup [ tag : {MinimumPriceVariantClassReferenceDataMessageCode}, body : MinimumPriceVariantClassReferenceDataMessage ]
        \cup [ tag : {MinimumPriceVariantLevelReferenceDataMessageCode}, body : MinimumPriceVariantLevelReferenceDataMessage ]
        \cup [ tag : {MpidConfigurationMessageCode}, body : MpidConfigurationMessage ]
        \cup [ tag : {OptionsMarketMakerSymbolAppointmentReferenceDataMessageCode}, body : OptionsMarketMakerSymbolAppointmentReferenceDataMessage ]
        \cup [ tag : {SessionConfigurationAcknowledgementMessageCode}, body : SessionConfigurationAcknowledgementMessage ]
        \cup [ tag : {OrderAndCancelReplaceAcknowledgementMessageCode}, body : OrderAndCancelReplaceAcknowledgementMessage ]
        \cup [ tag : {BulkQuoteAcknowledgmentType294MessageCode}, body : BulkQuoteAcknowledgmentType294Message ]
        \cup [ tag : {BulkQuoteAcknowledgmentMessageCode}, body : BulkQuoteAcknowledgmentMessage ]
        \cup [ tag : {OrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessageCode}, body : OrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage ]
        \cup [ tag : {OrderPriorityUpdateAcknowledgmentMessageCode}, body : OrderPriorityUpdateAcknowledgmentMessage ]
        \cup [ tag : {ExecutionReportMessageCode}, body : ExecutionReportMessage ]
        \cup [ tag : {TradeBustCorrectMessageCode}, body : TradeBustCorrectMessage ]
        \cup [ tag : {ApplicationLayerRejectMessageCode}, body : ApplicationLayerRejectMessage ]
        \cup [ tag : {RiskControlAcknowledgementMessageCode}, body : RiskControlAcknowledgementMessage ]
        \cup [ tag : {RiskControlAlertMessageCode}, body : RiskControlAlertMessage ]
        \cup [ tag : {ComplexSeriesRequestAcknowledgementMessageCode}, body : ComplexSeriesRequestAcknowledgementMessage ]

EncodeServerSequencedMessage(message) ==
    CASE message.tag = UnderlyingSymbolReferenceDataMessageCode -> EncodeUnderlyingSymbolReferenceDataMessage(message.body)
      [] message.tag = SeriesReferenceDataMessageCode -> EncodeSeriesReferenceDataMessage(message.body)
      [] message.tag = MinimumPriceVariantClassReferenceDataMessageCode -> EncodeMinimumPriceVariantClassReferenceDataMessage(message.body)
      [] message.tag = MinimumPriceVariantLevelReferenceDataMessageCode -> EncodeMinimumPriceVariantLevelReferenceDataMessage(message.body)
      [] message.tag = MpidConfigurationMessageCode -> EncodeMpidConfigurationMessage(message.body)
      [] message.tag = OptionsMarketMakerSymbolAppointmentReferenceDataMessageCode -> EncodeOptionsMarketMakerSymbolAppointmentReferenceDataMessage(message.body)
      [] message.tag = SessionConfigurationAcknowledgementMessageCode -> EncodeSessionConfigurationAcknowledgementMessage(message.body)
      [] message.tag = OrderAndCancelReplaceAcknowledgementMessageCode -> EncodeOrderAndCancelReplaceAcknowledgementMessage(message.body)
      [] message.tag = BulkQuoteAcknowledgmentType294MessageCode -> EncodeBulkQuoteAcknowledgmentType294Message(message.body)
      [] message.tag = BulkQuoteAcknowledgmentMessageCode -> EncodeBulkQuoteAcknowledgmentMessage(message.body)
      [] message.tag = OrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessageCode -> EncodeOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage(message.body)
      [] message.tag = OrderPriorityUpdateAcknowledgmentMessageCode -> EncodeOrderPriorityUpdateAcknowledgmentMessage(message.body)
      [] message.tag = ExecutionReportMessageCode -> EncodeExecutionReportMessage(message.body)
      [] message.tag = TradeBustCorrectMessageCode -> EncodeTradeBustCorrectMessage(message.body)
      [] message.tag = ApplicationLayerRejectMessageCode -> EncodeApplicationLayerRejectMessage(message.body)
      [] message.tag = RiskControlAcknowledgementMessageCode -> EncodeRiskControlAcknowledgementMessage(message.body)
      [] message.tag = RiskControlAlertMessageCode -> EncodeRiskControlAlertMessage(message.body)
      [] message.tag = ComplexSeriesRequestAcknowledgementMessageCode -> EncodeComplexSeriesRequestAcknowledgementMessage(message.body)

DecodeServerSequencedMessage(tag, bytes) ==
    LET read ==
            CASE tag = UnderlyingSymbolReferenceDataMessageCode -> DecodeUnderlyingSymbolReferenceDataMessage(bytes)
              [] tag = SeriesReferenceDataMessageCode -> DecodeSeriesReferenceDataMessage(bytes)
              [] tag = MinimumPriceVariantClassReferenceDataMessageCode -> DecodeMinimumPriceVariantClassReferenceDataMessage(bytes)
              [] tag = MinimumPriceVariantLevelReferenceDataMessageCode -> DecodeMinimumPriceVariantLevelReferenceDataMessage(bytes)
              [] tag = MpidConfigurationMessageCode -> DecodeMpidConfigurationMessage(bytes)
              [] tag = OptionsMarketMakerSymbolAppointmentReferenceDataMessageCode -> DecodeOptionsMarketMakerSymbolAppointmentReferenceDataMessage(bytes)
              [] tag = SessionConfigurationAcknowledgementMessageCode -> DecodeSessionConfigurationAcknowledgementMessage(bytes)
              [] tag = OrderAndCancelReplaceAcknowledgementMessageCode -> DecodeOrderAndCancelReplaceAcknowledgementMessage(bytes)
              [] tag = BulkQuoteAcknowledgmentType294MessageCode -> DecodeBulkQuoteAcknowledgmentType294Message(bytes)
              [] tag = BulkQuoteAcknowledgmentMessageCode -> DecodeBulkQuoteAcknowledgmentMessage(bytes)
              [] tag = OrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessageCode -> DecodeOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage(bytes)
              [] tag = OrderPriorityUpdateAcknowledgmentMessageCode -> DecodeOrderPriorityUpdateAcknowledgmentMessage(bytes)
              [] tag = ExecutionReportMessageCode -> DecodeExecutionReportMessage(bytes)
              [] tag = TradeBustCorrectMessageCode -> DecodeTradeBustCorrectMessage(bytes)
              [] tag = ApplicationLayerRejectMessageCode -> DecodeApplicationLayerRejectMessage(bytes)
              [] tag = RiskControlAcknowledgementMessageCode -> DecodeRiskControlAcknowledgementMessage(bytes)
              [] tag = RiskControlAlertMessageCode -> DecodeRiskControlAlertMessage(bytes)
              [] tag = ComplexSeriesRequestAcknowledgementMessageCode -> DecodeComplexSeriesRequestAcknowledgementMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerSequencedMessage == [tag |-> UnderlyingSymbolReferenceDataMessageCode, body |-> ZeroUnderlyingSymbolReferenceDataMessage]

(* Each Server Sequenced Message in turn, at the values the message it names is checked at *)
CheckedServerSequencedMessage ==
    { [tag |-> UnderlyingSymbolReferenceDataMessageCode, body |-> one] : one \in CheckedUnderlyingSymbolReferenceDataMessage }
        \cup { [tag |-> SeriesReferenceDataMessageCode, body |-> one] : one \in CheckedSeriesReferenceDataMessage }
        \cup { [tag |-> MinimumPriceVariantClassReferenceDataMessageCode, body |-> one] : one \in CheckedMinimumPriceVariantClassReferenceDataMessage }
        \cup { [tag |-> MinimumPriceVariantLevelReferenceDataMessageCode, body |-> one] : one \in CheckedMinimumPriceVariantLevelReferenceDataMessage }
        \cup { [tag |-> MpidConfigurationMessageCode, body |-> one] : one \in CheckedMpidConfigurationMessage }
        \cup { [tag |-> OptionsMarketMakerSymbolAppointmentReferenceDataMessageCode, body |-> one] : one \in CheckedOptionsMarketMakerSymbolAppointmentReferenceDataMessage }
        \cup { [tag |-> SessionConfigurationAcknowledgementMessageCode, body |-> one] : one \in CheckedSessionConfigurationAcknowledgementMessage }
        \cup { [tag |-> OrderAndCancelReplaceAcknowledgementMessageCode, body |-> one] : one \in CheckedOrderAndCancelReplaceAcknowledgementMessage }
        \cup { [tag |-> BulkQuoteAcknowledgmentType294MessageCode, body |-> one] : one \in CheckedBulkQuoteAcknowledgmentType294Message }
        \cup { [tag |-> BulkQuoteAcknowledgmentMessageCode, body |-> one] : one \in CheckedBulkQuoteAcknowledgmentMessage }
        \cup { [tag |-> OrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessageCode, body |-> one] : one \in CheckedOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage }
        \cup { [tag |-> OrderPriorityUpdateAcknowledgmentMessageCode, body |-> one] : one \in CheckedOrderPriorityUpdateAcknowledgmentMessage }
        \cup { [tag |-> ExecutionReportMessageCode, body |-> one] : one \in CheckedExecutionReportMessage }
        \cup { [tag |-> TradeBustCorrectMessageCode, body |-> one] : one \in CheckedTradeBustCorrectMessage }
        \cup { [tag |-> ApplicationLayerRejectMessageCode, body |-> one] : one \in CheckedApplicationLayerRejectMessage }
        \cup { [tag |-> RiskControlAcknowledgementMessageCode, body |-> one] : one \in CheckedRiskControlAcknowledgementMessage }
        \cup { [tag |-> RiskControlAlertMessageCode, body |-> one] : one \in CheckedRiskControlAlertMessage }
        \cup { [tag |-> ComplexSeriesRequestAcknowledgementMessageCode, body |-> one] : one \in CheckedComplexSeriesRequestAcknowledgementMessage }

(***************************************************************************)
(* Server Seq Msg, framed by Msg Length                                    *)
(***************************************************************************)

ServerSeqMsg ==
    [ seqMsgId               : SeqMsgId,
      reserved4              : Sample(4),
      timestamp              : Sample(8),
      serverSequencedMessage : ServerSequencedMessage ]

EncodeServerSeqMsgBody(message) ==
    EncodeSeqMsgId(message.seqMsgId)
        \o message.reserved4
        \o message.timestamp
        \o EncodeUIntLE(message.serverSequencedMessage.tag, 2)
        \o EncodeUIntLE(Len(EncodeServerSequencedMessage(message.serverSequencedMessage)) + 4, 2)
        \o EncodeServerSequencedMessage(message.serverSequencedMessage)

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeServerSeqMsg(message) ==
    LET body == EncodeServerSeqMsgBody(message)
    IN  EncodeUIntLE(2309, 2) \o EncodeUIntLE(Len(body) + 4, 2) \o body

DecodeServerSeqMsg(bytes) ==
    LET msgType == ReadUIntLE(bytes, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET length == ReadUIntLE(msgType.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET seqMsgId == DecodeSeqMsgId(framed) IN IF ~seqMsgId.ok THEN Fail ELSE
    LET reserved4 == ReadBytes(seqMsgId.rest, 4) IN IF ~reserved4.ok THEN Fail ELSE
    LET timestamp == ReadBytes(reserved4.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET seqMsgType == ReadUIntLE(timestamp.rest, 2) IN IF ~seqMsgType.ok THEN Fail ELSE
    LET seqMsgLength == ReadUIntLE(seqMsgType.rest, 2) IN IF ~seqMsgLength.ok THEN Fail ELSE
    LET serverSequencedMessageSize == seqMsgLength.value - 4 IN
    IF serverSequencedMessageSize < 0 \/ Len(seqMsgLength.rest) < serverSequencedMessageSize THEN Fail ELSE
    LET serverSequencedMessageFramed == SubSeq(seqMsgLength.rest, 1, serverSequencedMessageSize)
        serverSequencedMessageBeyond == SubSeq(seqMsgLength.rest, serverSequencedMessageSize + 1, Len(seqMsgLength.rest))
        serverSequencedMessage == DecodeServerSequencedMessage(seqMsgType.value, serverSequencedMessageFramed)
    IN  IF ~serverSequencedMessage.ok \/ serverSequencedMessage.rest # << >> THEN Fail ELSE
    IF serverSequencedMessageBeyond # << >> THEN Fail ELSE
    Ok([ seqMsgId               |-> seqMsgId.value,
         reserved4              |-> reserved4.value,
         timestamp              |-> timestamp.value,
         serverSequencedMessage |-> serverSequencedMessage.value ], beyond)

ZeroServerSeqMsg ==
    [ seqMsgId               |-> ZeroSeqMsgId,
      reserved4              |-> [i \in 1 .. 4 |-> 0],
      timestamp              |-> [i \in 1 .. 8 |-> 0],
      serverSequencedMessage |-> ZeroServerSequencedMessage ]

(* Server Seq Msg at zero, then each field in turn at the values it is checked at *)
CheckedServerSeqMsg ==
    { ZeroServerSeqMsg }
        \cup { [ZeroServerSeqMsg EXCEPT !.seqMsgId = one] : one \in CheckedSeqMsgId }
        \cup { [ZeroServerSeqMsg EXCEPT !.reserved4 = one] : one \in Sample(4) }
        \cup { [ZeroServerSeqMsg EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroServerSeqMsg EXCEPT !.serverSequencedMessage = one] : one \in CheckedServerSequencedMessage }

(***************************************************************************)
(* Server Message, selected by Msg Type                                    *)
(***************************************************************************)

LoginResponseCode == 514  \* 0x202
StreamAvailCode == 515  \* 0x203
HeartbeatCode == 516  \* 0x204
OpenResponseCode == 518  \* 0x206
CloseResponseCode == 520  \* 0x208
ServerSeqMsgCode == 2309  \* 0x905

ServerMessage ==
    [ tag : {LoginResponseCode}, body : LoginResponse ]
        \cup [ tag : {StreamAvailCode}, body : StreamAvail ]
        \cup [ tag : {HeartbeatCode}, body : Heartbeat ]
        \cup [ tag : {OpenResponseCode}, body : OpenResponse ]
        \cup [ tag : {CloseResponseCode}, body : CloseResponse ]
        \cup [ tag : {ServerSeqMsgCode}, body : ServerSeqMsg ]

EncodeServerMessage(message) ==
    CASE message.tag = LoginResponseCode -> EncodeLoginResponse(message.body)
      [] message.tag = StreamAvailCode -> EncodeStreamAvail(message.body)
      [] message.tag = HeartbeatCode -> EncodeHeartbeat(message.body)
      [] message.tag = OpenResponseCode -> EncodeOpenResponse(message.body)
      [] message.tag = CloseResponseCode -> EncodeCloseResponse(message.body)
      [] message.tag = ServerSeqMsgCode -> EncodeServerSeqMsg(message.body)

DecodeServerMessage(tag, bytes) ==
    LET read ==
            CASE tag = LoginResponseCode -> DecodeLoginResponse(bytes)
              [] tag = StreamAvailCode -> DecodeStreamAvail(bytes)
              [] tag = HeartbeatCode -> DecodeHeartbeat(bytes)
              [] tag = OpenResponseCode -> DecodeOpenResponse(bytes)
              [] tag = CloseResponseCode -> DecodeCloseResponse(bytes)
              [] tag = ServerSeqMsgCode -> DecodeServerSeqMsg(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroServerMessage == [tag |-> LoginResponseCode, body |-> ZeroLoginResponse]

(* Each Server Message in turn, at the values the message it names is checked at *)
CheckedServerMessage ==
    { [tag |-> LoginResponseCode, body |-> one] : one \in CheckedLoginResponse }
        \cup { [tag |-> StreamAvailCode, body |-> one] : one \in CheckedStreamAvail }
        \cup { [tag |-> HeartbeatCode, body |-> one] : one \in CheckedHeartbeat }
        \cup { [tag |-> OpenResponseCode, body |-> one] : one \in CheckedOpenResponse }
        \cup { [tag |-> CloseResponseCode, body |-> one] : one \in CheckedCloseResponse }
        \cup { [tag |-> ServerSeqMsgCode, body |-> one] : one \in CheckedServerSeqMsg }

(***************************************************************************)
(* Server Pillar Message                                                   *)
(***************************************************************************)

ServerPillarMessage ==
    [ serverMessage : ServerMessage ]

EncodeServerPillarMessage(message) ==
    EncodeServerMessage(message.serverMessage)

DecodeServerPillarMessage(bytes) ==
    IF Len(bytes) < 2 THEN Fail ELSE
    LET serverMessage == DecodeServerMessage(DecodeUIntLE(SubSeq(bytes, 1, 2)), bytes) IN IF ~serverMessage.ok THEN Fail ELSE
    Ok([ serverMessage |-> serverMessage.value ], serverMessage.rest)

ZeroServerPillarMessage ==
    [ serverMessage |-> ZeroServerMessage ]

(* Server Pillar Message at zero, then each field in turn at the values it is checked at *)
CheckedServerPillarMessage ==
    { ZeroServerPillarMessage }
        \cup { [ZeroServerPillarMessage EXCEPT !.serverMessage = one] : one \in CheckedServerMessage }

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

(* Every Login Response decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginResponse ==
    \A message \in CheckedLoginResponse :
        LET read == DecodeLoginResponse(EncodeLoginResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Id decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamId ==
    \A message \in CheckedStreamId :
        LET read == DecodeStreamId(EncodeStreamId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Avail decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamAvail ==
    \A message \in CheckedStreamAvail :
        LET read == DecodeStreamAvail(EncodeStreamAvail(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Heartbeat decodes back to what was encoded, and leaves nothing over *)
RoundTripHeartbeat ==
    \A message \in CheckedHeartbeat :
        LET read == DecodeHeartbeat(EncodeHeartbeat(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Id decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamId2 ==
    \A message \in CheckedStreamId2 :
        LET read == DecodeStreamId2(EncodeStreamId2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open Response decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenResponse ==
    \A message \in CheckedOpenResponse :
        LET read == DecodeOpenResponse(EncodeOpenResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Id decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamId3 ==
    \A message \in CheckedStreamId3 :
        LET read == DecodeStreamId3(EncodeStreamId3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Close Response decodes back to what was encoded, and leaves nothing over *)
RoundTripCloseResponse ==
    \A message \in CheckedCloseResponse :
        LET read == DecodeCloseResponse(EncodeCloseResponse(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Id decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamId4 ==
    \A message \in CheckedStreamId4 :
        LET read == DecodeStreamId4(EncodeStreamId4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Seq Msg Id decodes back to what was encoded, and leaves nothing over *)
RoundTripSeqMsgId ==
    \A message \in CheckedSeqMsgId :
        LET read == DecodeSeqMsgId(EncodeSeqMsgId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Symbol Reference Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingSymbolReferenceDataMessage ==
    \A message \in CheckedUnderlyingSymbolReferenceDataMessage :
        LET read == DecodeUnderlyingSymbolReferenceDataMessage(EncodeUnderlyingSymbolReferenceDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Series Reference Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSeriesReferenceDataMessage ==
    \A message \in CheckedSeriesReferenceDataMessage :
        LET read == DecodeSeriesReferenceDataMessage(EncodeSeriesReferenceDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Minimum Price Variant Class Reference Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMinimumPriceVariantClassReferenceDataMessage ==
    \A message \in CheckedMinimumPriceVariantClassReferenceDataMessage :
        LET read == DecodeMinimumPriceVariantClassReferenceDataMessage(EncodeMinimumPriceVariantClassReferenceDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mpv Level Definition decodes back to what was encoded, and leaves nothing over *)
RoundTripMpvLevelDefinition ==
    \A message \in CheckedMpvLevelDefinition :
        LET read == DecodeMpvLevelDefinition(EncodeMpvLevelDefinition(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Minimum Price Variant Level Reference Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMinimumPriceVariantLevelReferenceDataMessage ==
    \A message \in CheckedMinimumPriceVariantLevelReferenceDataMessage :
        LET read == DecodeMinimumPriceVariantLevelReferenceDataMessage(EncodeMinimumPriceVariantLevelReferenceDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mpid Configuration Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMpidConfigurationMessage ==
    \A message \in CheckedMpidConfigurationMessage :
        LET read == DecodeMpidConfigurationMessage(EncodeMpidConfigurationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Options Market Maker Symbol Appointment Reference Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionsMarketMakerSymbolAppointmentReferenceDataMessage ==
    \A message \in CheckedOptionsMarketMakerSymbolAppointmentReferenceDataMessage :
        LET read == DecodeOptionsMarketMakerSymbolAppointmentReferenceDataMessage(EncodeOptionsMarketMakerSymbolAppointmentReferenceDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Session Configuration Acknowledgement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSessionConfigurationAcknowledgementMessage ==
    \A message \in CheckedSessionConfigurationAcknowledgementMessage :
        LET read == DecodeSessionConfigurationAcknowledgementMessage(EncodeSessionConfigurationAcknowledgementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sub Msg Header decodes back to what was encoded, and leaves nothing over *)
RoundTripSubMsgHeader ==
    \A message \in CheckedSubMsgHeader :
        LET read == DecodeSubMsgHeader(EncodeSubMsgHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Optional Order Add On decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionalOrderAddOn ==
    \A message \in CheckedOptionalOrderAddOn :
        LET read == DecodeOptionalOrderAddOn(EncodeOptionalOrderAddOn(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order And Cancel Replace Acknowledgement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderAndCancelReplaceAcknowledgementMessage ==
    \A message \in CheckedOrderAndCancelReplaceAcknowledgementMessage :
        LET read == DecodeOrderAndCancelReplaceAcknowledgementMessage(EncodeOrderAndCancelReplaceAcknowledgementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Ack Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteAckGroup ==
    \A message \in CheckedQuoteAckGroup :
        LET read == DecodeQuoteAckGroup(EncodeQuoteAckGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulk Quote Acknowledgment Type 294 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBulkQuoteAcknowledgmentType294Message ==
    \A message \in CheckedBulkQuoteAcknowledgmentType294Message :
        LET read == DecodeBulkQuoteAcknowledgmentType294Message(EncodeBulkQuoteAcknowledgmentType294Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Ack With Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteAckWithIdGroup ==
    \A message \in CheckedQuoteAckWithIdGroup :
        LET read == DecodeQuoteAckWithIdGroup(EncodeQuoteAckWithIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulk Quote Acknowledgment Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBulkQuoteAcknowledgmentMessage ==
    \A message \in CheckedBulkQuoteAcknowledgmentMessage :
        LET read == DecodeBulkQuoteAcknowledgmentMessage(EncodeBulkQuoteAcknowledgmentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Single Complex Modify Cancel Request Acknowledgment And Urout Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage ==
    \A message \in CheckedOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage :
        LET read == DecodeOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage(EncodeOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Priority Update Acknowledgment Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderPriorityUpdateAcknowledgmentMessage ==
    \A message \in CheckedOrderPriorityUpdateAcknowledgmentMessage :
        LET read == DecodeOrderPriorityUpdateAcknowledgmentMessage(EncodeOrderPriorityUpdateAcknowledgmentMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sub Msg Header decodes back to what was encoded, and leaves nothing over *)
RoundTripSubMsgHeader2 ==
    \A message \in CheckedSubMsgHeader2 :
        LET read == DecodeSubMsgHeader2(EncodeSubMsgHeader2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Optional Order Add On decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionalOrderAddOn2 ==
    \A message \in CheckedOptionalOrderAddOn2 :
        LET read == DecodeOptionalOrderAddOn2(EncodeOptionalOrderAddOn2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Execution Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExecutionReportMessage ==
    \A message \in CheckedExecutionReportMessage :
        LET read == DecodeExecutionReportMessage(EncodeExecutionReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stream Id decodes back to what was encoded, and leaves nothing over *)
RoundTripStreamId5 ==
    \A message \in CheckedStreamId5 :
        LET read == DecodeStreamId5(EncodeStreamId5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ref Seq Msg Id decodes back to what was encoded, and leaves nothing over *)
RoundTripRefSeqMsgId ==
    \A message \in CheckedRefSeqMsgId :
        LET read == DecodeRefSeqMsgId(EncodeRefSeqMsgId(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Bust Correct Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBustCorrectMessage ==
    \A message \in CheckedTradeBustCorrectMessage :
        LET read == DecodeTradeBustCorrectMessage(EncodeTradeBustCorrectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Application Layer Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripApplicationLayerRejectMessage ==
    \A message \in CheckedApplicationLayerRejectMessage :
        LET read == DecodeApplicationLayerRejectMessage(EncodeApplicationLayerRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Control Acknowledgement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskControlAcknowledgementMessage ==
    \A message \in CheckedRiskControlAcknowledgementMessage :
        LET read == DecodeRiskControlAcknowledgementMessage(EncodeRiskControlAcknowledgementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Risk Control Alert Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRiskControlAlertMessage ==
    \A message \in CheckedRiskControlAlertMessage :
        LET read == DecodeRiskControlAlertMessage(EncodeRiskControlAlertMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegGroup ==
    \A message \in CheckedLegGroup :
        LET read == DecodeLegGroup(EncodeLegGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Complex Series Request Acknowledgement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripComplexSeriesRequestAcknowledgementMessage ==
    \A message \in CheckedComplexSeriesRequestAcknowledgementMessage :
        LET read == DecodeComplexSeriesRequestAcknowledgementMessage(EncodeComplexSeriesRequestAcknowledgementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Seq Msg decodes back to what was encoded, and leaves nothing over *)
RoundTripServerSeqMsg ==
    \A message \in CheckedServerSeqMsg :
        LET read == DecodeServerSeqMsg(EncodeServerSeqMsg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Server Pillar Message decodes back to what was encoded, and leaves nothing over *)
RoundTripServerPillarMessage ==
    \A message \in CheckedServerPillarMessage :
        LET read == DecodeServerPillarMessage(EncodeServerPillarMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Seq Msg Length is selected by the Seq Msg Length it is written under *)
SelectsSeqMsgLengthChoice ==
    \A message \in CheckedSeqMsgLengthChoice :
        LET sent == EncodeSeqMsgLengthChoice(message)
            read == DecodeSeqMsgLengthChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Seq Msg Length is selected by the Seq Msg Length it is written under *)
SelectsSeqMsgLengthChoice2 ==
    \A message \in CheckedSeqMsgLengthChoice2 :
        LET sent == EncodeSeqMsgLengthChoice2(message)
            read == DecodeSeqMsgLengthChoice2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Server Sequenced Message is selected by the Seq Msg Type it is written under *)
SelectsServerSequencedMessage ==
    \A message \in CheckedServerSequencedMessage :
        LET sent == EncodeServerSequencedMessage(message)
            read == DecodeServerSequencedMessage(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Server Message written out and then looked at is selected by the Msg Type it wrote *)
SelectsServerMessage ==
    \A message \in CheckedServerMessage :
        LET sent == EncodeServerMessage(message)
            read == DecodeServerMessage(DecodeUIntLE(SubSeq(sent, 1, 2)), sent)
        IN  Len(sent) >= 2 /\ read.ok /\ read.value.tag = message.tag

(* Msg Length is written from the bytes it frames *)
FramesLoginResponse ==
    \A message \in CheckedLoginResponse :
        LET bytes == EncodeLoginResponse(message)
        IN  DecodeUIntLE(SubSeq(bytes, 3, 4)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesStreamAvail ==
    \A message \in CheckedStreamAvail :
        LET bytes == EncodeStreamAvail(message)
        IN  DecodeUIntLE(SubSeq(bytes, 3, 4)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesHeartbeat ==
    \A message \in CheckedHeartbeat :
        LET bytes == EncodeHeartbeat(message)
        IN  DecodeUIntLE(SubSeq(bytes, 3, 4)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesOpenResponse ==
    \A message \in CheckedOpenResponse :
        LET bytes == EncodeOpenResponse(message)
        IN  DecodeUIntLE(SubSeq(bytes, 3, 4)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesCloseResponse ==
    \A message \in CheckedCloseResponse :
        LET bytes == EncodeCloseResponse(message)
        IN  DecodeUIntLE(SubSeq(bytes, 3, 4)) = Len(bytes) - 0

(* Msg Length is written from the bytes it frames *)
FramesServerSeqMsg ==
    \A message \in CheckedServerSeqMsg :
        LET bytes == EncodeServerSeqMsg(message)
        IN  DecodeUIntLE(SubSeq(bytes, 3, 4)) = Len(bytes) - 0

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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* Login Response laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponse ==
    << [ value |-> [ username |-> Placed(5, 16),
                     status   |-> Placed(21, 1) ],
         sent  |-> <<2, 2, 21, 0>> \o Placed(5, 17) ] >>

(* Login Response writes every byte where the model places it, and reads it from there *)
LayoutLoginResponse ==
    \A at \in DOMAIN LaidLoginResponse :
        LET laid == LaidLoginResponse[at]
            read == DecodeLoginResponse(laid.sent)
        IN  /\ EncodeLoginResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Id laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamId ==
    << [ value |-> [ sess  |-> Placed(1, 4),
                     value |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Stream Id writes every byte where the model places it, and reads it from there *)
LayoutStreamId ==
    \A at \in DOMAIN LaidStreamId :
        LET laid == LaidStreamId[at]
            read == DecodeStreamId(laid.sent)
        IN  /\ EncodeStreamId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Avail laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamAvail ==
    << [ value |-> [ streamId |-> LaidStreamId[1].value,
                     nextSeq  |-> Placed(13, 8),
                     access   |-> Placed(21, 1) ],
         sent  |-> <<3, 2, 21, 0>> \o LaidStreamId[1].sent \o Placed(13, 9) ] >>

(* Stream Avail writes every byte where the model places it, and reads it from there *)
LayoutStreamAvail ==
    \A at \in DOMAIN LaidStreamAvail :
        LET laid == LaidStreamAvail[at]
            read == DecodeStreamAvail(laid.sent)
        IN  /\ EncodeStreamAvail(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Heartbeat laid out: what each field holds, and the bytes the model sends it as *)
LaidHeartbeat ==
    << [ value |-> [empty |-> 0],
         sent  |-> <<4, 2, 4, 0>> ] >>

(* Heartbeat writes every byte where the model places it, and reads it from there *)
LayoutHeartbeat ==
    \A at \in DOMAIN LaidHeartbeat :
        LET laid == LaidHeartbeat[at]
            read == DecodeHeartbeat(laid.sent)
        IN  /\ EncodeHeartbeat(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Id laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamId2 ==
    << [ value |-> [ sess  |-> Placed(1, 4),
                     value |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Stream Id writes every byte where the model places it, and reads it from there *)
LayoutStreamId2 ==
    \A at \in DOMAIN LaidStreamId2 :
        LET laid == LaidStreamId2[at]
            read == DecodeStreamId2(laid.sent)
        IN  /\ EncodeStreamId2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Response laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenResponse ==
    << [ value |-> [ streamId |-> LaidStreamId2[1].value,
                     status   |-> Placed(13, 1),
                     access   |-> Placed(14, 1) ],
         sent  |-> <<6, 2, 14, 0>> \o LaidStreamId2[1].sent \o Placed(13, 2) ] >>

(* Open Response writes every byte where the model places it, and reads it from there *)
LayoutOpenResponse ==
    \A at \in DOMAIN LaidOpenResponse :
        LET laid == LaidOpenResponse[at]
            read == DecodeOpenResponse(laid.sent)
        IN  /\ EncodeOpenResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Id laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamId3 ==
    << [ value |-> [ sess  |-> Placed(1, 4),
                     value |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Stream Id writes every byte where the model places it, and reads it from there *)
LayoutStreamId3 ==
    \A at \in DOMAIN LaidStreamId3 :
        LET laid == LaidStreamId3[at]
            read == DecodeStreamId3(laid.sent)
        IN  /\ EncodeStreamId3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Close Response laid out: what each field holds, and the bytes the model sends it as *)
LaidCloseResponse ==
    << [ value |-> [ streamId |-> LaidStreamId3[1].value,
                     status   |-> Placed(13, 1) ],
         sent  |-> <<8, 2, 13, 0>> \o LaidStreamId3[1].sent \o Placed(13, 1) ] >>

(* Close Response writes every byte where the model places it, and reads it from there *)
LayoutCloseResponse ==
    \A at \in DOMAIN LaidCloseResponse :
        LET laid == LaidCloseResponse[at]
            read == DecodeCloseResponse(laid.sent)
        IN  /\ EncodeCloseResponse(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Id laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamId4 ==
    << [ value |-> [ sess  |-> Placed(1, 4),
                     value |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Stream Id writes every byte where the model places it, and reads it from there *)
LayoutStreamId4 ==
    \A at \in DOMAIN LaidStreamId4 :
        LET laid == LaidStreamId4[at]
            read == DecodeStreamId4(laid.sent)
        IN  /\ EncodeStreamId4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Seq Msg Id laid out: what each field holds, and the bytes the model sends it as *)
LaidSeqMsgId ==
    << [ value |-> [ streamId |-> LaidStreamId4[1].value,
                     seq      |-> Placed(9, 8) ],
         sent  |-> LaidStreamId4[1].sent \o Placed(9, 8) ] >>

(* Seq Msg Id writes every byte where the model places it, and reads it from there *)
LayoutSeqMsgId ==
    \A at \in DOMAIN LaidSeqMsgId :
        LET laid == LaidSeqMsgId[at]
            read == DecodeSeqMsgId(laid.sent)
        IN  /\ EncodeSeqMsgId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Symbol Reference Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingSymbolReferenceDataMessage ==
    << [ value |-> [ transactTimeU648     |-> Placed(1, 8),
                     symbolId             |-> Placed(9, 4),
                     nyseSymbol           |-> Placed(13, 24),
                     listedMic            |-> Placed(37, 4),
                     underlyingType       |-> Placed(41, 1),
                     maxOrderPrice        |-> Placed(42, 8),
                     mpvClassId           |-> Placed(50, 2),
                     testSymbolIndicator  |-> Placed(52, 1),
                     channelId            |-> Placed(53, 1),
                     legalWidthMultiplier |-> Placed(54, 1) ],
         sent  |-> Placed(1, 54) ] >>

(* Underlying Symbol Reference Data Message writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingSymbolReferenceDataMessage ==
    \A at \in DOMAIN LaidUnderlyingSymbolReferenceDataMessage :
        LET laid == LaidUnderlyingSymbolReferenceDataMessage[at]
            read == DecodeUnderlyingSymbolReferenceDataMessage(laid.sent)
        IN  /\ EncodeUnderlyingSymbolReferenceDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Series Reference Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSeriesReferenceDataMessage ==
    << [ value |-> [ transactTimeU648     |-> Placed(1, 8),
                     seriesIndex          |-> Placed(9, 4),
                     symbolId             |-> Placed(13, 4),
                     occSymbolRoot        |-> Placed(17, 24),
                     putOrCall            |-> Placed(41, 1),
                     strikePrice          |-> Placed(42, 8),
                     maturityDate         |-> Placed(50, 8),
                     contractMultiplier   |-> Placed(58, 4),
                     seriesType           |-> Placed(62, 1),
                     closingOnlyIndicator |-> Placed(63, 1) ],
         sent  |-> Placed(1, 63) ] >>

(* Series Reference Data Message writes every byte where the model places it, and reads it from there *)
LayoutSeriesReferenceDataMessage ==
    \A at \in DOMAIN LaidSeriesReferenceDataMessage :
        LET laid == LaidSeriesReferenceDataMessage[at]
            read == DecodeSeriesReferenceDataMessage(laid.sent)
        IN  /\ EncodeSeriesReferenceDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Minimum Price Variant Class Reference Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMinimumPriceVariantClassReferenceDataMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     mpvClassName           |-> Placed(9, 20),
                     mpvClassId             |-> Placed(29, 2),
                     rpimpv                 |-> Placed(31, 8),
                     luldmpv                |-> Placed(39, 8) ],
         sent  |-> Placed(1, 46) ] >>

(* Minimum Price Variant Class Reference Data Message writes every byte where the model places it, and reads it from there *)
LayoutMinimumPriceVariantClassReferenceDataMessage ==
    \A at \in DOMAIN LaidMinimumPriceVariantClassReferenceDataMessage :
        LET laid == LaidMinimumPriceVariantClassReferenceDataMessage[at]
            read == DecodeMinimumPriceVariantClassReferenceDataMessage(laid.sent)
        IN  /\ EncodeMinimumPriceVariantClassReferenceDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mpv Level Definition laid out: what each field holds, and the bytes the model sends it as *)
LaidMpvLevelDefinition ==
    << [ value |-> [ mpvLevelName         |-> Placed(1, 24),
                     orderEntryLimitPrice |-> Placed(25, 8),
                     quotingMpv           |-> Placed(33, 8),
                     tradingMpv           |-> Placed(41, 8),
                     mpvClassId           |-> Placed(49, 2) ],
         sent  |-> Placed(1, 50) ] >>

(* Mpv Level Definition writes every byte where the model places it, and reads it from there *)
LayoutMpvLevelDefinition ==
    \A at \in DOMAIN LaidMpvLevelDefinition :
        LET laid == LaidMpvLevelDefinition[at]
            read == DecodeMpvLevelDefinition(laid.sent)
        IN  /\ EncodeMpvLevelDefinition(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Minimum Price Variant Level Reference Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMinimumPriceVariantLevelReferenceDataMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     mpvLevelDefinition     |-> <<LaidMpvLevelDefinition[1].value, LaidMpvLevelDefinition[1].value>> ],
         sent  |-> Placed(1, 8) \o LaidMpvLevelDefinition[1].sent \o LaidMpvLevelDefinition[1].sent ] >>

(* Minimum Price Variant Level Reference Data Message writes every byte where the model places it, and reads it from there *)
LayoutMinimumPriceVariantLevelReferenceDataMessage ==
    \A at \in DOMAIN LaidMinimumPriceVariantLevelReferenceDataMessage :
        LET laid == LaidMinimumPriceVariantLevelReferenceDataMessage[at]
            read == DecodeMinimumPriceVariantLevelReferenceDataMessage(laid.sent)
        IN  /\ EncodeMinimumPriceVariantLevelReferenceDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mpid Configuration Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMpidConfigurationMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     mpidStatus             |-> Placed(9, 1),
                     mpid                   |-> Placed(10, 4),
                     username               |-> Placed(14, 16),
                     reserved50             |-> Placed(30, 50) ],
         sent  |-> Placed(1, 79) ] >>

(* Mpid Configuration Message writes every byte where the model places it, and reads it from there *)
LayoutMpidConfigurationMessage ==
    \A at \in DOMAIN LaidMpidConfigurationMessage :
        LET laid == LaidMpidConfigurationMessage[at]
            read == DecodeMpidConfigurationMessage(laid.sent)
        IN  /\ EncodeMpidConfigurationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Market Maker Symbol Appointment Reference Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsMarketMakerSymbolAppointmentReferenceDataMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     symbolId               |-> Placed(9, 4),
                     nyseSymbol             |-> Placed(13, 24),
                     marketMaker            |-> Placed(37, 10),
                     mpid                   |-> Placed(47, 4),
                     mmType                 |-> Placed(51, 1),
                     appointmentStatus      |-> Placed(52, 1),
                     reserved50             |-> Placed(53, 50) ],
         sent  |-> Placed(1, 102) ] >>

(* Options Market Maker Symbol Appointment Reference Data Message writes every byte where the model places it, and reads it from there *)
LayoutOptionsMarketMakerSymbolAppointmentReferenceDataMessage ==
    \A at \in DOMAIN LaidOptionsMarketMakerSymbolAppointmentReferenceDataMessage :
        LET laid == LaidOptionsMarketMakerSymbolAppointmentReferenceDataMessage[at]
            read == DecodeOptionsMarketMakerSymbolAppointmentReferenceDataMessage(laid.sent)
        IN  /\ EncodeOptionsMarketMakerSymbolAppointmentReferenceDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Session Configuration Acknowledgement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSessionConfigurationAcknowledgementMessage ==
    << [ value |-> [ transactTimeTimestamp8             |-> Placed(1, 8),
                     userSessionType                    |-> Placed(9, 1),
                     userSessionStatus                  |-> Placed(10, 1),
                     username                           |-> Placed(11, 16),
                     mic                                |-> Placed(27, 4),
                     cancelOnDisconnect                 |-> Placed(31, 1),
                     throttlePreference                 |-> Placed(32, 1),
                     throttleWindow                     |-> Placed(33, 2),
                     throttleThreshold                  |-> Placed(35, 2),
                     symbolEligibility                  |-> Placed(37, 1),
                     maxOrderQuantity                   |-> Placed(38, 4),
                     selfTradePrevention                |-> Placed(42, 1),
                     orderPriorityUpdateAckSubscription |-> Placed(43, 1),
                     ackStatus                          |-> Placed(44, 1),
                     boldDesignation                    |-> Placed(45, 1),
                     reserved49                         |-> Placed(46, 49) ],
         sent  |-> Placed(1, 94) ] >>

(* Session Configuration Acknowledgement Message writes every byte where the model places it, and reads it from there *)
LayoutSessionConfigurationAcknowledgementMessage ==
    \A at \in DOMAIN LaidSessionConfigurationAcknowledgementMessage :
        LET laid == LaidSessionConfigurationAcknowledgementMessage[at]
            read == DecodeSessionConfigurationAcknowledgementMessage(laid.sent)
        IN  /\ EncodeSessionConfigurationAcknowledgementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sub Msg Header laid out: what each field holds, and the bytes the model sends it as *)
LaidSubMsgHeader ==
    << [ value |-> [ subMsgType   |-> Placed(1, 2),
                     subMsgLength |-> Placed(3, 2) ],
         sent  |-> Placed(1, 4) ] >>

(* Sub Msg Header writes every byte where the model places it, and reads it from there *)
LayoutSubMsgHeader ==
    \A at \in DOMAIN LaidSubMsgHeader :
        LET laid == LaidSubMsgHeader[at]
            read == DecodeSubMsgHeader(laid.sent)
        IN  /\ EncodeSubMsgHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Optional Order Add On laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionalOrderAddOn ==
    << [ value |-> [ subMsgHeader    |-> LaidSubMsgHeader[1].value,
                     stopPx          |-> Placed(5, 8),
                     maxFloor        |-> Placed(13, 4),
                     deliverToCompId |-> Placed(17, 5),
                     clearingFirm    |-> Placed(22, 5),
                     optionalData    |-> Placed(27, 16),
                     clearingAccount |-> Placed(43, 5) ],
         sent  |-> LaidSubMsgHeader[1].sent \o Placed(5, 43) ] >>

(* Optional Order Add On writes every byte where the model places it, and reads it from there *)
LayoutOptionalOrderAddOn ==
    \A at \in DOMAIN LaidOptionalOrderAddOn :
        LET laid == LaidOptionalOrderAddOn[at]
            read == DecodeOptionalOrderAddOn(laid.sent)
        IN  /\ EncodeOptionalOrderAddOn(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order And Cancel Replace Acknowledgement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderAndCancelReplaceAcknowledgementMessage ==
    LET first ==
            [ symbolId                  |-> Placed(1, 4),
              mpid                      |-> Placed(5, 4),
              marketMaker               |-> Placed(9, 10),
              mpSubId                   |-> Placed(19, 4),
              clOrdId                   |-> Placed(23, 8),
              origClOrdId               |-> Placed(31, 8),
              bitfieldOrderInstructions |-> Placed(39, 16),
              price                     |-> Placed(55, 8),
              orderQty                  |-> Placed(63, 4),
              minQty                    |-> Placed(67, 4),
              userData                  |-> Placed(71, 10),
              transactTimeTimestamp8    |-> Placed(81, 8),
              orderId                   |-> Placed(89, 8),
              leavesQty                 |-> Placed(97, 4),
              workingPrice              |-> Placed(101, 8),
              workingAwayFromDisplay    |-> Placed(109, 1),
              preLiquidityIndicator     |-> Placed(110, 4),
              reasonCode                |-> Placed(114, 2),
              ackType                   |-> Placed(116, 1),
              bitfieldFlowIndicator     |-> Placed(117, 1),
              legOpenClose              |-> Placed(118, 8),
              auctionId                 |-> Placed(126, 8),
              seqMsgLengthChoice        |-> [tag |-> OptionalOrderAddOnCode, body |-> LaidOptionalOrderAddOn[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 133) \o LaidOptionalOrderAddOn[1].sent ],
       [ value |-> [first EXCEPT !.seqMsgLengthChoice = [tag |-> SeqMsgLengthNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 133) ] >>

(* Order And Cancel Replace Acknowledgement Message writes every byte where the model places it, and reads it from there *)
LayoutOrderAndCancelReplaceAcknowledgementMessage ==
    \A at \in DOMAIN LaidOrderAndCancelReplaceAcknowledgementMessage :
        LET laid == LaidOrderAndCancelReplaceAcknowledgementMessage[at]
            read == DecodeOrderAndCancelReplaceAcknowledgementMessage(laid.sent)
        IN  /\ EncodeOrderAndCancelReplaceAcknowledgementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Ack Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteAckGroup ==
    << [ value |-> [ seriesIndex            |-> Placed(1, 4),
                     sideU81                |-> Placed(5, 1),
                     ackType                |-> Placed(6, 1),
                     price                  |-> Placed(7, 8),
                     quantity               |-> Placed(15, 4),
                     reasonCode             |-> Placed(19, 2),
                     workingAwayFromDisplay |-> Placed(21, 1) ],
         sent  |-> Placed(1, 21) ] >>

(* Quote Ack Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteAckGroup ==
    \A at \in DOMAIN LaidQuoteAckGroup :
        LET laid == LaidQuoteAckGroup[at]
            read == DecodeQuoteAckGroup(laid.sent)
        IN  /\ EncodeQuoteAckGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulk Quote Acknowledgment Type 294 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBulkQuoteAcknowledgmentType294Message ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     mpid                   |-> Placed(9, 4),
                     marketMaker            |-> Placed(13, 10),
                     subId                  |-> Placed(23, 4),
                     clOrdId                |-> Placed(27, 8),
                     bitfieldFlowIndicator  |-> Placed(35, 1),
                     selfTradeTypeU81       |-> Placed(36, 1),
                     groupId                |-> Placed(37, 4),
                     quoteAckGroup          |-> <<LaidQuoteAckGroup[1].value, LaidQuoteAckGroup[1].value>> ],
         sent  |-> Placed(1, 40) \o <<2>> \o LaidQuoteAckGroup[1].sent \o LaidQuoteAckGroup[1].sent ] >>

(* Bulk Quote Acknowledgment Type 294 Message writes every byte where the model places it, and reads it from there *)
LayoutBulkQuoteAcknowledgmentType294Message ==
    \A at \in DOMAIN LaidBulkQuoteAcknowledgmentType294Message :
        LET laid == LaidBulkQuoteAcknowledgmentType294Message[at]
            read == DecodeBulkQuoteAcknowledgmentType294Message(laid.sent)
        IN  /\ EncodeBulkQuoteAcknowledgmentType294Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Ack With Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteAckWithIdGroup ==
    << [ value |-> [ seriesIndex            |-> Placed(1, 4),
                     sideU81                |-> Placed(5, 1),
                     ackType                |-> Placed(6, 1),
                     price                  |-> Placed(7, 8),
                     quantity               |-> Placed(15, 4),
                     reasonCode             |-> Placed(19, 2),
                     workingAwayFromDisplay |-> Placed(21, 1),
                     orderId                |-> Placed(22, 8) ],
         sent  |-> Placed(1, 29) ] >>

(* Quote Ack With Id Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteAckWithIdGroup ==
    \A at \in DOMAIN LaidQuoteAckWithIdGroup :
        LET laid == LaidQuoteAckWithIdGroup[at]
            read == DecodeQuoteAckWithIdGroup(laid.sent)
        IN  /\ EncodeQuoteAckWithIdGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulk Quote Acknowledgment Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBulkQuoteAcknowledgmentMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     mpid                   |-> Placed(9, 4),
                     marketMaker            |-> Placed(13, 10),
                     subId                  |-> Placed(23, 4),
                     clOrdId                |-> Placed(27, 8),
                     bitfieldFlowIndicator  |-> Placed(35, 1),
                     selfTradeTypeU81       |-> Placed(36, 1),
                     groupId                |-> Placed(37, 4),
                     quoteAckWithIdGroup    |-> <<LaidQuoteAckWithIdGroup[1].value, LaidQuoteAckWithIdGroup[1].value>> ],
         sent  |-> Placed(1, 40) \o <<2>> \o LaidQuoteAckWithIdGroup[1].sent \o LaidQuoteAckWithIdGroup[1].sent ] >>

(* Bulk Quote Acknowledgment Message writes every byte where the model places it, and reads it from there *)
LayoutBulkQuoteAcknowledgmentMessage ==
    \A at \in DOMAIN LaidBulkQuoteAcknowledgmentMessage :
        LET laid == LaidBulkQuoteAcknowledgmentMessage[at]
            read == DecodeBulkQuoteAcknowledgmentMessage(laid.sent)
        IN  /\ EncodeBulkQuoteAcknowledgmentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Single Complex Modify Cancel Request Acknowledgment And Urout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     symbolId               |-> Placed(9, 4),
                     mpid                   |-> Placed(13, 4),
                     orderId                |-> Placed(17, 8),
                     refClOrdId             |-> Placed(25, 8),
                     origClOrdId            |-> Placed(33, 8),
                     price                  |-> Placed(41, 8),
                     orderQty               |-> Placed(49, 4),
                     leavesQty              |-> Placed(53, 4),
                     sideU81                |-> Placed(57, 1),
                     locateReqdU81          |-> Placed(58, 1),
                     reasonCode             |-> Placed(59, 2),
                     ackType                |-> Placed(61, 1),
                     bitfieldFlowIndicator  |-> Placed(62, 1),
                     userData               |-> Placed(63, 10),
                     groupId                |-> Placed(73, 4),
                     marketMaker            |-> Placed(77, 10),
                     targetCancelUsername   |-> Placed(87, 16),
                     targetCancelMpid       |-> Placed(103, 4),
                     bulkAction             |-> Placed(107, 1),
                     cancelScope            |-> Placed(108, 1) ],
         sent  |-> Placed(1, 108) ] >>

(* Order Single Complex Modify Cancel Request Acknowledgment And Urout Message writes every byte where the model places it, and reads it from there *)
LayoutOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage ==
    \A at \in DOMAIN LaidOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage :
        LET laid == LaidOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage[at]
            read == DecodeOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage(laid.sent)
        IN  /\ EncodeOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Priority Update Acknowledgment Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderPriorityUpdateAcknowledgmentMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     symbolId               |-> Placed(9, 4),
                     mpid                   |-> Placed(13, 4),
                     orderId                |-> Placed(17, 8),
                     clOrdId                |-> Placed(25, 8),
                     workingPrice           |-> Placed(33, 8),
                     orderQty               |-> Placed(41, 4),
                     workingAwayFromDisplay |-> Placed(45, 1),
                     preLiquidityIndicator  |-> Placed(46, 4),
                     ackType                |-> Placed(50, 1),
                     userData               |-> Placed(51, 10) ],
         sent  |-> Placed(1, 60) ] >>

(* Order Priority Update Acknowledgment Message writes every byte where the model places it, and reads it from there *)
LayoutOrderPriorityUpdateAcknowledgmentMessage ==
    \A at \in DOMAIN LaidOrderPriorityUpdateAcknowledgmentMessage :
        LET laid == LaidOrderPriorityUpdateAcknowledgmentMessage[at]
            read == DecodeOrderPriorityUpdateAcknowledgmentMessage(laid.sent)
        IN  /\ EncodeOrderPriorityUpdateAcknowledgmentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sub Msg Header laid out: what each field holds, and the bytes the model sends it as *)
LaidSubMsgHeader2 ==
    << [ value |-> [ subMsgType   |-> Placed(1, 2),
                     subMsgLength |-> Placed(3, 2) ],
         sent  |-> Placed(1, 4) ] >>

(* Sub Msg Header writes every byte where the model places it, and reads it from there *)
LayoutSubMsgHeader2 ==
    \A at \in DOMAIN LaidSubMsgHeader2 :
        LET laid == LaidSubMsgHeader2[at]
            read == DecodeSubMsgHeader2(laid.sent)
        IN  /\ EncodeSubMsgHeader2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Optional Order Add On laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionalOrderAddOn2 ==
    << [ value |-> [ subMsgHeader    |-> LaidSubMsgHeader2[1].value,
                     stopPx          |-> Placed(5, 8),
                     maxFloor        |-> Placed(13, 4),
                     deliverToCompId |-> Placed(17, 5),
                     clearingFirm    |-> Placed(22, 5),
                     optionalData    |-> Placed(27, 16),
                     clearingAccount |-> Placed(43, 5) ],
         sent  |-> LaidSubMsgHeader2[1].sent \o Placed(5, 43) ] >>

(* Optional Order Add On writes every byte where the model places it, and reads it from there *)
LayoutOptionalOrderAddOn2 ==
    \A at \in DOMAIN LaidOptionalOrderAddOn2 :
        LET laid == LaidOptionalOrderAddOn2[at]
            read == DecodeOptionalOrderAddOn2(laid.sent)
        IN  /\ EncodeOptionalOrderAddOn2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Execution Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExecutionReportMessage ==
    LET first ==
            [ transactTimeU648         |-> Placed(1, 8),
              symbolId                 |-> Placed(9, 4),
              mpid                     |-> Placed(13, 4),
              orderId                  |-> Placed(17, 8),
              clOrdId                  |-> Placed(25, 8),
              dealId                   |-> Placed(33, 8),
              lastPx                   |-> Placed(41, 8),
              leavesQty                |-> Placed(49, 4),
              cumQty                   |-> Placed(53, 4),
              lastQty                  |-> Placed(57, 4),
              liquidityIndicator       |-> Placed(61, 4),
              multilegReportingType    |-> Placed(65, 1),
              reserved1                |-> Placed(66, 1),
              reserved2                |-> Placed(67, 2),
              locateReqdU81            |-> Placed(69, 1),
              participantType          |-> Placed(70, 1),
              reasonCode               |-> Placed(71, 2),
              userData                 |-> Placed(73, 10),
              sideU81                  |-> Placed(83, 1),
              marketMaker              |-> Placed(84, 10),
              contraMarketMaker        |-> Placed(94, 10),
              contraClearingFirm       |-> Placed(104, 5),
              contraMpid               |-> Placed(109, 4),
              contraOpenClose          |-> Placed(113, 1),
              contraCustomerOrFirm     |-> Placed(114, 1),
              contraClearingAccount    |-> Placed(115, 5),
              contraCrossType          |-> Placed(120, 2),
              contraCoveredOrUncovered |-> Placed(122, 1),
              coveredOrUncovered       |-> Placed(123, 1),
              crossId                  |-> Placed(124, 8),
              openCloseU81             |-> Placed(132, 1),
              seqMsgLengthChoice       |-> [tag |-> OptionalOrderAddOnCode2, body |-> LaidOptionalOrderAddOn2[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 132) \o LaidOptionalOrderAddOn2[1].sent ],
       [ value |-> [first EXCEPT !.seqMsgLengthChoice = [tag |-> SeqMsgLengthNoneCode2, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 132) ] >>

(* Execution Report Message writes every byte where the model places it, and reads it from there *)
LayoutExecutionReportMessage ==
    \A at \in DOMAIN LaidExecutionReportMessage :
        LET laid == LaidExecutionReportMessage[at]
            read == DecodeExecutionReportMessage(laid.sent)
        IN  /\ EncodeExecutionReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stream Id laid out: what each field holds, and the bytes the model sends it as *)
LaidStreamId5 ==
    << [ value |-> [ sess  |-> Placed(1, 4),
                     value |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Stream Id writes every byte where the model places it, and reads it from there *)
LayoutStreamId5 ==
    \A at \in DOMAIN LaidStreamId5 :
        LET laid == LaidStreamId5[at]
            read == DecodeStreamId5(laid.sent)
        IN  /\ EncodeStreamId5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ref Seq Msg Id laid out: what each field holds, and the bytes the model sends it as *)
LaidRefSeqMsgId ==
    << [ value |-> [ streamId |-> LaidStreamId5[1].value,
                     seq      |-> Placed(9, 8) ],
         sent  |-> LaidStreamId5[1].sent \o Placed(9, 8) ] >>

(* Ref Seq Msg Id writes every byte where the model places it, and reads it from there *)
LayoutRefSeqMsgId ==
    \A at \in DOMAIN LaidRefSeqMsgId :
        LET laid == LaidRefSeqMsgId[at]
            read == DecodeRefSeqMsgId(laid.sent)
        IN  /\ EncodeRefSeqMsgId(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Bust Correct Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBustCorrectMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     symbolId               |-> Placed(9, 4),
                     mpid                   |-> Placed(13, 4),
                     orderId                |-> Placed(17, 8),
                     clOrdId                |-> Placed(25, 8),
                     refSeqMsgId            |-> LaidRefSeqMsgId[1].value,
                     dealId                 |-> Placed(49, 8),
                     lastPx                 |-> Placed(57, 8),
                     lastQty                |-> Placed(65, 4),
                     reasonCode             |-> Placed(69, 2),
                     userData               |-> Placed(71, 10),
                     bustCorrectIndicator   |-> Placed(81, 1) ],
         sent  |-> Placed(1, 32) \o LaidRefSeqMsgId[1].sent \o Placed(49, 33) ] >>

(* Trade Bust Correct Message writes every byte where the model places it, and reads it from there *)
LayoutTradeBustCorrectMessage ==
    \A at \in DOMAIN LaidTradeBustCorrectMessage :
        LET laid == LaidTradeBustCorrectMessage[at]
            read == DecodeTradeBustCorrectMessage(laid.sent)
        IN  /\ EncodeTradeBustCorrectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Application Layer Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidApplicationLayerRejectMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     symbolId               |-> Placed(9, 4),
                     mpid                   |-> Placed(13, 4),
                     clOrdId                |-> Placed(17, 8),
                     reasonCode             |-> Placed(25, 2),
                     rejectType             |-> Placed(27, 1),
                     userData               |-> Placed(28, 10),
                     reserved4              |-> Placed(38, 4) ],
         sent  |-> Placed(1, 41) ] >>

(* Application Layer Reject Message writes every byte where the model places it, and reads it from there *)
LayoutApplicationLayerRejectMessage ==
    \A at \in DOMAIN LaidApplicationLayerRejectMessage :
        LET laid == LaidApplicationLayerRejectMessage[at]
            read == DecodeApplicationLayerRejectMessage(laid.sent)
        IN  /\ EncodeApplicationLayerRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Control Acknowledgement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskControlAcknowledgementMessage ==
    LET first ==
            [ symbolId                     |-> Placed(1, 4),
              mpid                         |-> Placed(5, 4),
              marketMaker                  |-> Placed(9, 10),
              mpSubId                      |-> Placed(19, 4),
              reserved4                    |-> Placed(23, 4),
              clearingNumber               |-> Placed(27, 5),
              clOrdId                      |-> Placed(32, 8),
              riskAckType                  |-> Placed(40, 1),
              riskUserCrd                  |-> Placed(41, 4),
              riskUserType                 |-> Placed(45, 1),
              riskControlType              |-> Placed(46, 1),
              riskControlActivation        |-> Placed(47, 1),
              riskActionType               |-> Placed(48, 1),
              usdLimit                     |-> Placed(49, 8),
              timeLimit                    |-> Placed(57, 4),
              percentageLimit              |-> Placed(61, 4),
              countLimit                   |-> Placed(65, 4),
              breachActionResponse         |-> Placed(69, 1),
              iocAttribution               |-> Placed(70, 1),
              usdCalculation1              |-> Placed(71, 8),
              usdCalculation2              |-> Placed(79, 8),
              usdCalculation3              |-> Placed(87, 8),
              usdCalculation4              |-> Placed(95, 8),
              countCalculation             |-> Placed(103, 4),
              blockedByBreachIndicator     |-> Placed(107, 1),
              blockedByKillSwitchIndicator |-> Placed(108, 1),
              reinstatementRequiredBySelf  |-> Placed(109, 1),
              reinstatementRequiredByOther |-> Placed(110, 1),
              riskRangeId                  |-> Placed(111, 1),
              riskMinimumValue             |-> Placed(112, 8),
              priceScale                   |-> Placed(120, 1),
              reserved190                  |-> Placed(121, 190) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 310) ],
       [ value |-> [first EXCEPT !.symbolId = Paged(1, 4), !.mpid = Paged(5, 4), !.marketMaker = Paged(9, 10), !.mpSubId = Paged(19, 4), !.reserved4 = Paged(23, 4), !.clearingNumber = Paged(27, 5), !.clOrdId = Paged(32, 8), !.riskAckType = Paged(40, 1), !.riskUserCrd = Paged(41, 4), !.riskUserType = Paged(45, 1), !.riskControlType = Paged(46, 1), !.riskControlActivation = Paged(47, 1), !.riskActionType = Paged(48, 1), !.usdLimit = Paged(49, 8), !.timeLimit = Paged(57, 4), !.percentageLimit = Paged(61, 4), !.countLimit = Paged(65, 4), !.breachActionResponse = Paged(69, 1), !.iocAttribution = Paged(70, 1), !.usdCalculation1 = Paged(71, 8), !.usdCalculation2 = Paged(79, 8), !.usdCalculation3 = Paged(87, 8), !.usdCalculation4 = Paged(95, 8), !.countCalculation = Paged(103, 4), !.blockedByBreachIndicator = Paged(107, 1), !.blockedByKillSwitchIndicator = Paged(108, 1), !.reinstatementRequiredBySelf = Paged(109, 1), !.reinstatementRequiredByOther = Paged(110, 1), !.riskRangeId = Paged(111, 1), !.riskMinimumValue = Paged(112, 8), !.priceScale = Paged(120, 1), !.reserved190 = Paged(121, 190)],
         sent  |-> Paged(1, 310) ] >>

(* Risk Control Acknowledgement Message writes every byte where the model places it, and reads it from there *)
LayoutRiskControlAcknowledgementMessage ==
    \A at \in DOMAIN LaidRiskControlAcknowledgementMessage :
        LET laid == LaidRiskControlAcknowledgementMessage[at]
            read == DecodeRiskControlAcknowledgementMessage(laid.sent)
        IN  /\ EncodeRiskControlAcknowledgementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Risk Control Alert Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRiskControlAlertMessage ==
    LET first ==
            [ symbolId                     |-> Placed(1, 4),
              mpid                         |-> Placed(5, 4),
              marketMaker                  |-> Placed(9, 10),
              mpSubId                      |-> Placed(19, 4),
              reserved4                    |-> Placed(23, 4),
              clearingNumber               |-> Placed(27, 5),
              riskUserCrd                  |-> Placed(32, 4),
              riskUserType                 |-> Placed(36, 1),
              riskControlType              |-> Placed(37, 1),
              usdLimit                     |-> Placed(38, 8),
              timeLimit                    |-> Placed(46, 4),
              percentageLimit              |-> Placed(50, 4),
              countLimit                   |-> Placed(54, 4),
              breachActionResponse         |-> Placed(58, 1),
              iocAttribution               |-> Placed(59, 1),
              usdCalculation1              |-> Placed(60, 8),
              usdCalculation2              |-> Placed(68, 8),
              usdCalculation3              |-> Placed(76, 8),
              usdCalculation4              |-> Placed(84, 8),
              countCalculation             |-> Placed(92, 4),
              riskActionType               |-> Placed(96, 1),
              thresholdBreachLevel         |-> Placed(97, 1),
              blockedByBreachIndicator     |-> Placed(98, 1),
              blockedByKillSwitchIndicator |-> Placed(99, 1),
              reinstatementRequiredBySelf  |-> Placed(100, 1),
              reinstatementRequiredByOther |-> Placed(101, 1),
              reserved200                  |-> Placed(102, 200) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 301) ],
       [ value |-> [first EXCEPT !.symbolId = Paged(1, 4), !.mpid = Paged(5, 4), !.marketMaker = Paged(9, 10), !.mpSubId = Paged(19, 4), !.reserved4 = Paged(23, 4), !.clearingNumber = Paged(27, 5), !.riskUserCrd = Paged(32, 4), !.riskUserType = Paged(36, 1), !.riskControlType = Paged(37, 1), !.usdLimit = Paged(38, 8), !.timeLimit = Paged(46, 4), !.percentageLimit = Paged(50, 4), !.countLimit = Paged(54, 4), !.breachActionResponse = Paged(58, 1), !.iocAttribution = Paged(59, 1), !.usdCalculation1 = Paged(60, 8), !.usdCalculation2 = Paged(68, 8), !.usdCalculation3 = Paged(76, 8), !.usdCalculation4 = Paged(84, 8), !.countCalculation = Paged(92, 4), !.riskActionType = Paged(96, 1), !.thresholdBreachLevel = Paged(97, 1), !.blockedByBreachIndicator = Paged(98, 1), !.blockedByKillSwitchIndicator = Paged(99, 1), !.reinstatementRequiredBySelf = Paged(100, 1), !.reinstatementRequiredByOther = Paged(101, 1), !.reserved200 = Paged(102, 200)],
         sent  |-> Paged(1, 301) ] >>

(* Risk Control Alert Message writes every byte where the model places it, and reads it from there *)
LayoutRiskControlAlertMessage ==
    \A at \in DOMAIN LaidRiskControlAlertMessage :
        LET laid == LaidRiskControlAlertMessage[at]
            read == DecodeRiskControlAlertMessage(laid.sent)
        IN  /\ EncodeRiskControlAlertMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegGroup ==
    << [ value |-> [ legSymbolId |-> Placed(1, 4),
                     legRatioQty |-> Placed(5, 2),
                     legSide     |-> Placed(7, 1) ],
         sent  |-> Placed(1, 7) ] >>

(* Leg Group writes every byte where the model places it, and reads it from there *)
LayoutLegGroup ==
    \A at \in DOMAIN LaidLegGroup :
        LET laid == LaidLegGroup[at]
            read == DecodeLegGroup(laid.sent)
        IN  /\ EncodeLegGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Complex Series Request Acknowledgement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidComplexSeriesRequestAcknowledgementMessage ==
    << [ value |-> [ transactTimeTimestamp8 |-> Placed(1, 8),
                     clOrdId                |-> Placed(9, 8),
                     reasonCode             |-> Placed(17, 2),
                     symbolId               |-> Placed(19, 4),
                     sideU81                |-> Placed(23, 1),
                     legGroup               |-> <<LaidLegGroup[1].value, LaidLegGroup[1].value>> ],
         sent  |-> Placed(1, 23) \o <<2>> \o LaidLegGroup[1].sent \o LaidLegGroup[1].sent ] >>

(* Complex Series Request Acknowledgement Message writes every byte where the model places it, and reads it from there *)
LayoutComplexSeriesRequestAcknowledgementMessage ==
    \A at \in DOMAIN LaidComplexSeriesRequestAcknowledgementMessage :
        LET laid == LaidComplexSeriesRequestAcknowledgementMessage[at]
            read == DecodeComplexSeriesRequestAcknowledgementMessage(laid.sent)
        IN  /\ EncodeComplexSeriesRequestAcknowledgementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Seq Msg laid out: what each field holds, and the bytes the model sends it as *)
LaidServerSeqMsg ==
    LET first ==
            [ seqMsgId               |-> LaidSeqMsgId[1].value,
              reserved4              |-> Placed(21, 4),
              timestamp              |-> Placed(25, 8),
              serverSequencedMessage |-> [tag |-> UnderlyingSymbolReferenceDataMessageCode, body |-> LaidUnderlyingSymbolReferenceDataMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<5, 9, 90, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<51, 2, 58, 0>> \o LaidUnderlyingSymbolReferenceDataMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> SeriesReferenceDataMessageCode, body |-> LaidSeriesReferenceDataMessage[1].value]],
         sent  |-> <<5, 9, 99, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<52, 2, 67, 0>> \o LaidSeriesReferenceDataMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> MinimumPriceVariantClassReferenceDataMessageCode, body |-> LaidMinimumPriceVariantClassReferenceDataMessage[1].value]],
         sent  |-> <<5, 9, 82, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<48, 2, 50, 0>> \o LaidMinimumPriceVariantClassReferenceDataMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> MinimumPriceVariantLevelReferenceDataMessageCode, body |-> LaidMinimumPriceVariantLevelReferenceDataMessage[1].value]],
         sent  |-> <<5, 9, 144, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<49, 2, 112, 0>> \o LaidMinimumPriceVariantLevelReferenceDataMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> MpidConfigurationMessageCode, body |-> LaidMpidConfigurationMessage[1].value]],
         sent  |-> <<5, 9, 115, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<114, 2, 83, 0>> \o LaidMpidConfigurationMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> OptionsMarketMakerSymbolAppointmentReferenceDataMessageCode, body |-> LaidOptionsMarketMakerSymbolAppointmentReferenceDataMessage[1].value]],
         sent  |-> <<5, 9, 138, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<51, 8, 106, 0>> \o LaidOptionsMarketMakerSymbolAppointmentReferenceDataMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> SessionConfigurationAcknowledgementMessageCode, body |-> LaidSessionConfigurationAcknowledgementMessage[1].value]],
         sent  |-> <<5, 9, 130, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<33, 2, 98, 0>> \o LaidSessionConfigurationAcknowledgementMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> OrderAndCancelReplaceAcknowledgementMessageCode, body |-> LaidOrderAndCancelReplaceAcknowledgementMessage[1].value]],
         sent  |-> <<5, 9, 216, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<105, 2, 184, 0>> \o LaidOrderAndCancelReplaceAcknowledgementMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> BulkQuoteAcknowledgmentType294MessageCode, body |-> LaidBulkQuoteAcknowledgmentType294Message[1].value]],
         sent  |-> <<5, 9, 119, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<148, 2, 87, 0>> \o LaidBulkQuoteAcknowledgmentType294Message[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> BulkQuoteAcknowledgmentMessageCode, body |-> LaidBulkQuoteAcknowledgmentMessage[1].value]],
         sent  |-> <<5, 9, 135, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<8, 3, 103, 0>> \o LaidBulkQuoteAcknowledgmentMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> OrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessageCode, body |-> LaidOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage[1].value]],
         sent  |-> <<5, 9, 144, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<120, 2, 112, 0>> \o LaidOrderSingleComplexModifyCancelRequestAcknowledgmentAndUroutMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> OrderPriorityUpdateAcknowledgmentMessageCode, body |-> LaidOrderPriorityUpdateAcknowledgmentMessage[1].value]],
         sent  |-> <<5, 9, 96, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<104, 2, 64, 0>> \o LaidOrderPriorityUpdateAcknowledgmentMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> ExecutionReportMessageCode, body |-> LaidExecutionReportMessage[1].value]],
         sent  |-> <<5, 9, 215, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<149, 2, 183, 0>> \o LaidExecutionReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> TradeBustCorrectMessageCode, body |-> LaidTradeBustCorrectMessage[1].value]],
         sent  |-> <<5, 9, 117, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<147, 2, 85, 0>> \o LaidTradeBustCorrectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> ApplicationLayerRejectMessageCode, body |-> LaidApplicationLayerRejectMessage[1].value]],
         sent  |-> <<5, 9, 77, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<103, 2, 45, 0>> \o LaidApplicationLayerRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> RiskControlAcknowledgementMessageCode, body |-> LaidRiskControlAcknowledgementMessage[1].value]],
         sent  |-> <<5, 9, 90, 1>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<50, 3, 58, 1>> \o LaidRiskControlAcknowledgementMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> RiskControlAlertMessageCode, body |-> LaidRiskControlAlertMessage[1].value]],
         sent  |-> <<5, 9, 81, 1>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<51, 3, 49, 1>> \o LaidRiskControlAlertMessage[1].sent ],
       [ value |-> [first EXCEPT !.serverSequencedMessage = [tag |-> ComplexSeriesRequestAcknowledgementMessageCode, body |-> LaidComplexSeriesRequestAcknowledgementMessage[1].value]],
         sent  |-> <<5, 9, 74, 0>> \o LaidSeqMsgId[1].sent \o Placed(21, 12) \o <<88, 3, 42, 0>> \o LaidComplexSeriesRequestAcknowledgementMessage[1].sent ] >>

(* Server Seq Msg writes every byte where the model places it, and reads it from there *)
LayoutServerSeqMsg ==
    \A at \in DOMAIN LaidServerSeqMsg :
        LET laid == LaidServerSeqMsg[at]
            read == DecodeServerSeqMsg(laid.sent)
        IN  /\ EncodeServerSeqMsg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Server Pillar Message laid out: what each field holds, and the bytes the model sends it as *)
LaidServerPillarMessage ==
    << [ value |-> [ serverMessage |-> [tag |-> LoginResponseCode, body |-> LaidLoginResponse[1].value] ],
         sent  |-> LaidLoginResponse[1].sent ],
       [ value |-> [ serverMessage |-> [tag |-> StreamAvailCode, body |-> LaidStreamAvail[1].value] ],
         sent  |-> LaidStreamAvail[1].sent ],
       [ value |-> [ serverMessage |-> [tag |-> HeartbeatCode, body |-> LaidHeartbeat[1].value] ],
         sent  |-> LaidHeartbeat[1].sent ],
       [ value |-> [ serverMessage |-> [tag |-> OpenResponseCode, body |-> LaidOpenResponse[1].value] ],
         sent  |-> LaidOpenResponse[1].sent ],
       [ value |-> [ serverMessage |-> [tag |-> CloseResponseCode, body |-> LaidCloseResponse[1].value] ],
         sent  |-> LaidCloseResponse[1].sent ],
       [ value |-> [ serverMessage |-> [tag |-> ServerSeqMsgCode, body |-> LaidServerSeqMsg[1].value] ],
         sent  |-> LaidServerSeqMsg[1].sent ] >>

(* Server Pillar Message writes every byte where the model places it, and reads it from there *)
LayoutServerPillarMessage ==
    \A at \in DOMAIN LaidServerPillarMessage :
        LET laid == LaidServerPillarMessage[at]
            read == DecodeServerPillarMessage(laid.sent)
        IN  /\ EncodeServerPillarMessage(laid.value) = laid.sent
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

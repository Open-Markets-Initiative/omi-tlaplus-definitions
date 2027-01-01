-------------------- MODULE PsxEquities_MatchView_v1_1 ---------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Match View v1.1                                                *)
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
(* Note: a Message Count of 0 marks Heartbeat and carries no Message.      *)
(*                                                                         *)
(* Note: a Message Length of any value but 0 reads Message Data.           *)
(*                                                                         *)
(* Note: a Message that ends the session is the last of its Packet:        *)
(* nothing may follow it.                                                  *)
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
(* Best Bid And Offer Message: 28 bytes                                    *)
(***************************************************************************)

BestBidAndOfferMessage ==
    [ symbol   : Sample(8),
      bidPrice : Sample(10),
      askPrice : Sample(10) ]

EncodeBestBidAndOfferMessage(message) ==
    message.symbol
        \o message.bidPrice
        \o message.askPrice

DecodeBestBidAndOfferMessage(bytes) ==
    LET symbol == ReadBytes(bytes, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(symbol.rest, 10) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askPrice == ReadBytes(bidPrice.rest, 10) IN IF ~askPrice.ok THEN Fail ELSE
    Ok([ symbol   |-> symbol.value,
         bidPrice |-> bidPrice.value,
         askPrice |-> askPrice.value ], askPrice.rest)

ZeroBestBidAndOfferMessage ==
    [ symbol   |-> [i \in 1 .. 8 |-> 0],
      bidPrice |-> [i \in 1 .. 10 |-> 0],
      askPrice |-> [i \in 1 .. 10 |-> 0] ]

(* Best Bid And Offer Message at zero, then each field in turn at the values it is checked at *)
CheckedBestBidAndOfferMessage ==
    { ZeroBestBidAndOfferMessage }
        \cup { [ZeroBestBidAndOfferMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroBestBidAndOfferMessage EXCEPT !.bidPrice = one] : one \in Sample(10) }
        \cup { [ZeroBestBidAndOfferMessage EXCEPT !.askPrice = one] : one \in Sample(10) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

BestBidAndOfferMessageCode == 85  \* "U"

Payload ==
    [ tag : {BestBidAndOfferMessageCode}, body : BestBidAndOfferMessage ]

EncodePayload(message) ==
    CASE message.tag = BestBidAndOfferMessageCode -> EncodeBestBidAndOfferMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = BestBidAndOfferMessageCode -> DecodeBestBidAndOfferMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> BestBidAndOfferMessageCode, body |-> ZeroBestBidAndOfferMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> BestBidAndOfferMessageCode, body |-> one] : one \in CheckedBestBidAndOfferMessage }

(***************************************************************************)
(* Message Data                                                            *)
(***************************************************************************)

MessageData ==
    [ timestamp : Sample(8),
      payload   : Payload ]

EncodeMessageData(message) ==
    message.timestamp
        \o EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

DecodeMessageData(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET messageType == ReadUIntBE(timestamp.rest, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ timestamp |-> timestamp.value,
         payload   |-> payload.value ], payload.rest)

ZeroMessageData ==
    [ timestamp |-> [i \in 1 .. 8 |-> 0],
      payload   |-> ZeroPayload ]

(* Message Data at zero, then each field in turn at the values it is checked at *)
CheckedMessageData ==
    { ZeroMessageData }
        \cup { [ZeroMessageData EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroMessageData EXCEPT !.payload = one] : one \in CheckedPayload }

(***************************************************************************)
(* Message Body, selected by Message Length                                *)
(***************************************************************************)

EndOfSessionCode == 0  \* 0x00

MessageBody2 ==
    [ tag : {EndOfSessionCode}, body : {[empty |-> 0]} ]
        \cup { choice \in { [tag |-> Len(EncodeMessageData(one)), body |-> one] : one \in MessageData } : choice.tag \notin {EndOfSessionCode} }

EncodeMessageBody2(message) ==
    CASE message.tag = EndOfSessionCode -> << >>
      [] OTHER -> EncodeMessageData(message.body)

DecodeMessageBody2(tag, bytes) ==
    LET read ==
            CASE tag = EndOfSessionCode -> Ok([empty |-> 0], bytes)
              [] OTHER -> DecodeMessageData(bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessageBody2 == [tag |-> EndOfSessionCode, body |-> [empty |-> 0]]

(* Each Message Body in turn, at the values the message it names is checked at *)
CheckedMessageBody2 ==
    { [tag |-> EndOfSessionCode, body |-> [empty |-> 0]] }
        \cup { choice \in { [tag |-> Len(EncodeMessageData(one)), body |-> one] : one \in CheckedMessageData } : choice.tag \notin {EndOfSessionCode} }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ messageBody : MessageBody2 ]

EncodeMessageBody(message) ==
    EncodeMessageBody2(message.messageBody)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageBody == DecodeMessageBody2(Len(bytes), bytes) IN IF ~messageBody.ok THEN Fail ELSE
    Ok([ messageBody |-> messageBody.value ], messageBody.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ messageBody |-> ZeroMessageBody2 ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.messageBody = one] : one \in CheckedMessageBody2 }

(* Does a Message end the session? Nothing may follow one that does *)
EndsSessionMessage(message) == message.messageBody.tag \in {EndOfSessionCode}

(* A run of Message, written one after another *)
RECURSIVE EncodeMessageList(_)
EncodeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessage(Head(messages)) \o EncodeMessageList(Tail(messages))

(* As many Message as the field that counts them says *)
(* Only the last of them may end the session, so one that does with more of them counted fails *)
RECURSIVE ReadMessageList(_, _)
ReadMessageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE IF EndsSessionMessage(one.value) /\ count > 1 THEN Fail
             ELSE LET more == ReadMessageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.messageBody = [tag |-> EndOfSessionCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.messageBody = [tag |-> Len(EncodeMessageData(ZeroMessageData)), body |-> ZeroMessageData]] }

(* The runs of Message checked: none, one, two of a kind and each kind followed by *)
(* another, keeping those in which only the last may end the session *)
SampleMessageLists ==
    { run \in SampleLists(OneMessage) \cup { <<one, other>> : one \in OneMessage, other \in OneMessage } :
          \A at \in 1 .. Len(run) - 1 : ~EndsSessionMessage(run[at]) }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ session        : Sample(10),
      sequenceNumber : Sample(4),
      message        : SampleMessageLists ]

EncodePacket(message) ==
    message.session
        \o message.sequenceNumber
        \o EncodeUIntLE(Len(message.message), 2)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET session == ReadBytes(bytes, 10) IN IF ~session.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(session.rest, 4) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET messageCount == ReadUIntLE(sequenceNumber.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET message == ReadMessageList(messageCount.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ session        |-> session.value,
         sequenceNumber |-> sequenceNumber.value,
         message        |-> message.value ], message.rest)

ZeroPacket ==
    [ session        |-> [i \in 1 .. 10 |-> 0],
      sequenceNumber |-> [i \in 1 .. 4 |-> 0],
      message        |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(10) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.message = one] : one \in SampleMessageLists }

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

(* Every Best Bid And Offer Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestBidAndOfferMessage ==
    \A message \in CheckedBestBidAndOfferMessage :
        LET read == DecodeBestBidAndOfferMessage(EncodeBestBidAndOfferMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Message Data decodes back to what was encoded, and leaves nothing over *)
RoundTripMessageData ==
    \A message \in CheckedMessageData :
        LET read == DecodeMessageData(EncodeMessageData(message))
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

(* A Payload is selected by the Message Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Message Body is selected by the Message Length it is written under *)
SelectsMessageBody2 ==
    \A message \in CheckedMessageBody2 :
        LET sent == EncodeMessageBody2(message)
            read == DecodeMessageBody2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

(* A Message that ends the session is the last of its Packet: a run with one after it does not decode *)
EndsSessionLastMessage ==
    \A last \in { one \in OneMessage : EndsSessionMessage(one) } :
        \A after \in OneMessage :
            ~ReadMessageList(EncodeMessageList(<<last, after>>), 2).ok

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

(* Best Bid And Offer Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestBidAndOfferMessage ==
    << [ value |-> [ symbol   |-> Placed(1, 8),
                     bidPrice |-> Placed(9, 10),
                     askPrice |-> Placed(19, 10) ],
         sent  |-> Placed(1, 28) ] >>

(* Best Bid And Offer Message writes every byte where the model places it, and reads it from there *)
LayoutBestBidAndOfferMessage ==
    \A at \in DOMAIN LaidBestBidAndOfferMessage :
        LET laid == LaidBestBidAndOfferMessage[at]
            read == DecodeBestBidAndOfferMessage(laid.sent)
        IN  /\ EncodeBestBidAndOfferMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message Data laid out: what each field holds, and the bytes the model sends it as *)
LaidMessageData ==
    << [ value |-> [ timestamp |-> Placed(1, 8),
                     payload   |-> [tag |-> BestBidAndOfferMessageCode, body |-> LaidBestBidAndOfferMessage[1].value] ],
         sent  |-> Placed(1, 8) \o <<85>> \o LaidBestBidAndOfferMessage[1].sent ] >>

(* Message Data writes every byte where the model places it, and reads it from there *)
LayoutMessageData ==
    \A at \in DOMAIN LaidMessageData :
        LET laid == LaidMessageData[at]
            read == DecodeMessageData(laid.sent)
        IN  /\ EncodeMessageData(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ messageBody |-> [tag |-> EndOfSessionCode, body |-> [empty |-> 0]] ],
         sent  |-> <<0, 0>> ],
       [ value |-> [ messageBody |-> [tag |-> 37, body |-> LaidMessageData[1].value] ],
         sent  |-> <<37, 0>> \o LaidMessageData[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ session        |-> Placed(1, 10),
                     sequenceNumber |-> Placed(11, 4),
                     message        |-> <<LaidMessage[2].value, LaidMessage[1].value>> ],
         sent  |-> Placed(1, 14) \o <<2, 0>> \o LaidMessage[2].sent \o LaidMessage[1].sent ] >>

(* Packet writes every byte where the model places it, and reads it from there *)
LayoutPacket ==
    \A at \in DOMAIN LaidPacket :
        LET laid == LaidPacket[at]
            read == DecodePacket(laid.sent)
        IN  /\ EncodePacket(laid.value) = laid.sent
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

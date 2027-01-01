-------------------- MODULE LinkAts_ExtendedTrade_v4_13 --------------------
(***************************************************************************)
(* OTC Markets Group  v4.13                                                *)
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
(* Note: a Message Count of 0 marks Heartbeat Packet and carries no        *)
(* Message.                                                                *)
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
(* Start Of Spin Message: 17 bytes                                         *)
(***************************************************************************)

StartOfSpinMessage ==
    [ channelSeqNum      : Sample(4),
      spinType           : Sample(1),
      spinStartTimeMilli : Sample(8),
      spinLastSeqNum     : Sample(4) ]

EncodeStartOfSpinMessage(message) ==
    message.channelSeqNum
        \o message.spinType
        \o message.spinStartTimeMilli
        \o message.spinLastSeqNum

DecodeStartOfSpinMessage(bytes) ==
    LET channelSeqNum == ReadBytes(bytes, 4) IN IF ~channelSeqNum.ok THEN Fail ELSE
    LET spinType == ReadBytes(channelSeqNum.rest, 1) IN IF ~spinType.ok THEN Fail ELSE
    LET spinStartTimeMilli == ReadBytes(spinType.rest, 8) IN IF ~spinStartTimeMilli.ok THEN Fail ELSE
    LET spinLastSeqNum == ReadBytes(spinStartTimeMilli.rest, 4) IN IF ~spinLastSeqNum.ok THEN Fail ELSE
    Ok([ channelSeqNum      |-> channelSeqNum.value,
         spinType           |-> spinType.value,
         spinStartTimeMilli |-> spinStartTimeMilli.value,
         spinLastSeqNum     |-> spinLastSeqNum.value ], spinLastSeqNum.rest)

ZeroStartOfSpinMessage ==
    [ channelSeqNum      |-> [i \in 1 .. 4 |-> 0],
      spinType           |-> [i \in 1 .. 1 |-> 0],
      spinStartTimeMilli |-> [i \in 1 .. 8 |-> 0],
      spinLastSeqNum     |-> [i \in 1 .. 4 |-> 0] ]

(* Start Of Spin Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfSpinMessage ==
    { ZeroStartOfSpinMessage }
        \cup { [ZeroStartOfSpinMessage EXCEPT !.channelSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroStartOfSpinMessage EXCEPT !.spinType = one] : one \in Sample(1) }
        \cup { [ZeroStartOfSpinMessage EXCEPT !.spinStartTimeMilli = one] : one \in Sample(8) }
        \cup { [ZeroStartOfSpinMessage EXCEPT !.spinLastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* End Of Spin Message: 21 bytes                                           *)
(***************************************************************************)

EndOfSpinMessage ==
    [ channelSeqNum    : Sample(4),
      spinType         : Sample(1),
      spinMsgCt        : Sample(4),
      spinEndTimeMilli : Sample(8),
      spinLastSeqNum   : Sample(4) ]

EncodeEndOfSpinMessage(message) ==
    message.channelSeqNum
        \o message.spinType
        \o message.spinMsgCt
        \o message.spinEndTimeMilli
        \o message.spinLastSeqNum

DecodeEndOfSpinMessage(bytes) ==
    LET channelSeqNum == ReadBytes(bytes, 4) IN IF ~channelSeqNum.ok THEN Fail ELSE
    LET spinType == ReadBytes(channelSeqNum.rest, 1) IN IF ~spinType.ok THEN Fail ELSE
    LET spinMsgCt == ReadBytes(spinType.rest, 4) IN IF ~spinMsgCt.ok THEN Fail ELSE
    LET spinEndTimeMilli == ReadBytes(spinMsgCt.rest, 8) IN IF ~spinEndTimeMilli.ok THEN Fail ELSE
    LET spinLastSeqNum == ReadBytes(spinEndTimeMilli.rest, 4) IN IF ~spinLastSeqNum.ok THEN Fail ELSE
    Ok([ channelSeqNum    |-> channelSeqNum.value,
         spinType         |-> spinType.value,
         spinMsgCt        |-> spinMsgCt.value,
         spinEndTimeMilli |-> spinEndTimeMilli.value,
         spinLastSeqNum   |-> spinLastSeqNum.value ], spinLastSeqNum.rest)

ZeroEndOfSpinMessage ==
    [ channelSeqNum    |-> [i \in 1 .. 4 |-> 0],
      spinType         |-> [i \in 1 .. 1 |-> 0],
      spinMsgCt        |-> [i \in 1 .. 4 |-> 0],
      spinEndTimeMilli |-> [i \in 1 .. 8 |-> 0],
      spinLastSeqNum   |-> [i \in 1 .. 4 |-> 0] ]

(* End Of Spin Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfSpinMessage ==
    { ZeroEndOfSpinMessage }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.channelSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.spinType = one] : one \in Sample(1) }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.spinMsgCt = one] : one \in Sample(4) }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.spinEndTimeMilli = one] : one \in Sample(8) }
        \cup { [ZeroEndOfSpinMessage EXCEPT !.spinLastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Market Open Message: 20 bytes                                           *)
(***************************************************************************)

MarketOpenMessage ==
    [ channelSeqNum : Sample(4),
      marketOpen    : Sample(8),
      marketClose   : Sample(8) ]

EncodeMarketOpenMessage(message) ==
    message.channelSeqNum
        \o message.marketOpen
        \o message.marketClose

DecodeMarketOpenMessage(bytes) ==
    LET channelSeqNum == ReadBytes(bytes, 4) IN IF ~channelSeqNum.ok THEN Fail ELSE
    LET marketOpen == ReadBytes(channelSeqNum.rest, 8) IN IF ~marketOpen.ok THEN Fail ELSE
    LET marketClose == ReadBytes(marketOpen.rest, 8) IN IF ~marketClose.ok THEN Fail ELSE
    Ok([ channelSeqNum |-> channelSeqNum.value,
         marketOpen    |-> marketOpen.value,
         marketClose   |-> marketClose.value ], marketClose.rest)

ZeroMarketOpenMessage ==
    [ channelSeqNum |-> [i \in 1 .. 4 |-> 0],
      marketOpen    |-> [i \in 1 .. 8 |-> 0],
      marketClose   |-> [i \in 1 .. 8 |-> 0] ]

(* Market Open Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketOpenMessage ==
    { ZeroMarketOpenMessage }
        \cup { [ZeroMarketOpenMessage EXCEPT !.channelSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMarketOpenMessage EXCEPT !.marketOpen = one] : one \in Sample(8) }
        \cup { [ZeroMarketOpenMessage EXCEPT !.marketClose = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Close Message: 16 bytes                                          *)
(***************************************************************************)

MarketCloseMessage ==
    [ channelSeqNum        : Sample(4),
      marketCloseTimeMilli : Sample(8),
      marketMsgCt          : Sample(4) ]

EncodeMarketCloseMessage(message) ==
    message.channelSeqNum
        \o message.marketCloseTimeMilli
        \o message.marketMsgCt

DecodeMarketCloseMessage(bytes) ==
    LET channelSeqNum == ReadBytes(bytes, 4) IN IF ~channelSeqNum.ok THEN Fail ELSE
    LET marketCloseTimeMilli == ReadBytes(channelSeqNum.rest, 8) IN IF ~marketCloseTimeMilli.ok THEN Fail ELSE
    LET marketMsgCt == ReadBytes(marketCloseTimeMilli.rest, 4) IN IF ~marketMsgCt.ok THEN Fail ELSE
    Ok([ channelSeqNum        |-> channelSeqNum.value,
         marketCloseTimeMilli |-> marketCloseTimeMilli.value,
         marketMsgCt          |-> marketMsgCt.value ], marketMsgCt.rest)

ZeroMarketCloseMessage ==
    [ channelSeqNum        |-> [i \in 1 .. 4 |-> 0],
      marketCloseTimeMilli |-> [i \in 1 .. 8 |-> 0],
      marketMsgCt          |-> [i \in 1 .. 4 |-> 0] ]

(* Market Close Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketCloseMessage ==
    { ZeroMarketCloseMessage }
        \cup { [ZeroMarketCloseMessage EXCEPT !.channelSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMarketCloseMessage EXCEPT !.marketCloseTimeMilli = one] : one \in Sample(8) }
        \cup { [ZeroMarketCloseMessage EXCEPT !.marketMsgCt = one] : one \in Sample(4) }

(***************************************************************************)
(* Extended Trade Message: 51 bytes                                        *)
(***************************************************************************)

ExtendedTradeMessage ==
    [ channelSeqNum   : Sample(4),
      tradeId         : Sample(8),
      tradeAction     : Sample(1),
      tradeFlags      : Sample(1),
      securityId      : Sample(4),
      tradeStatus     : Sample(1),
      venue           : Sample(3),
      deprecatedUtf85 : Sample(5),
      tradePrice      : Sample(8),
      tradeSize       : Sample(8),
      tradeTimeMilli  : Sample(8) ]

EncodeExtendedTradeMessage(message) ==
    message.channelSeqNum
        \o message.tradeId
        \o message.tradeAction
        \o message.tradeFlags
        \o message.securityId
        \o message.tradeStatus
        \o message.venue
        \o message.deprecatedUtf85
        \o message.tradePrice
        \o message.tradeSize
        \o message.tradeTimeMilli

DecodeExtendedTradeMessage(bytes) ==
    LET channelSeqNum == ReadBytes(bytes, 4) IN IF ~channelSeqNum.ok THEN Fail ELSE
    LET tradeId == ReadBytes(channelSeqNum.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradeAction == ReadBytes(tradeId.rest, 1) IN IF ~tradeAction.ok THEN Fail ELSE
    LET tradeFlags == ReadBytes(tradeAction.rest, 1) IN IF ~tradeFlags.ok THEN Fail ELSE
    LET securityId == ReadBytes(tradeFlags.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET tradeStatus == ReadBytes(securityId.rest, 1) IN IF ~tradeStatus.ok THEN Fail ELSE
    LET venue == ReadBytes(tradeStatus.rest, 3) IN IF ~venue.ok THEN Fail ELSE
    LET deprecatedUtf85 == ReadBytes(venue.rest, 5) IN IF ~deprecatedUtf85.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(deprecatedUtf85.rest, 8) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradeSize == ReadBytes(tradePrice.rest, 8) IN IF ~tradeSize.ok THEN Fail ELSE
    LET tradeTimeMilli == ReadBytes(tradeSize.rest, 8) IN IF ~tradeTimeMilli.ok THEN Fail ELSE
    Ok([ channelSeqNum   |-> channelSeqNum.value,
         tradeId         |-> tradeId.value,
         tradeAction     |-> tradeAction.value,
         tradeFlags      |-> tradeFlags.value,
         securityId      |-> securityId.value,
         tradeStatus     |-> tradeStatus.value,
         venue           |-> venue.value,
         deprecatedUtf85 |-> deprecatedUtf85.value,
         tradePrice      |-> tradePrice.value,
         tradeSize       |-> tradeSize.value,
         tradeTimeMilli  |-> tradeTimeMilli.value ], tradeTimeMilli.rest)

ZeroExtendedTradeMessage ==
    [ channelSeqNum   |-> [i \in 1 .. 4 |-> 0],
      tradeId         |-> [i \in 1 .. 8 |-> 0],
      tradeAction     |-> [i \in 1 .. 1 |-> 0],
      tradeFlags      |-> [i \in 1 .. 1 |-> 0],
      securityId      |-> [i \in 1 .. 4 |-> 0],
      tradeStatus     |-> [i \in 1 .. 1 |-> 0],
      venue           |-> [i \in 1 .. 3 |-> 0],
      deprecatedUtf85 |-> [i \in 1 .. 5 |-> 0],
      tradePrice      |-> [i \in 1 .. 8 |-> 0],
      tradeSize       |-> [i \in 1 .. 8 |-> 0],
      tradeTimeMilli  |-> [i \in 1 .. 8 |-> 0] ]

(* Extended Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedExtendedTradeMessage ==
    { ZeroExtendedTradeMessage }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.channelSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.tradeAction = one] : one \in Sample(1) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.tradeFlags = one] : one \in Sample(1) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.tradeStatus = one] : one \in Sample(1) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.venue = one] : one \in Sample(3) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.deprecatedUtf85 = one] : one \in Sample(5) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.tradePrice = one] : one \in Sample(8) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.tradeSize = one] : one \in Sample(8) }
        \cup { [ZeroExtendedTradeMessage EXCEPT !.tradeTimeMilli = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

StartOfSpinMessageCode == 11  \* 0x0b
EndOfSpinMessageCode == 12  \* 0x0c
MarketOpenMessageCode == 13  \* 0x0d
MarketCloseMessageCode == 14  \* 0x0e
ExtendedTradeMessageCode == 18  \* 0x12

Payload ==
    [ tag : {StartOfSpinMessageCode}, body : StartOfSpinMessage ]
        \cup [ tag : {EndOfSpinMessageCode}, body : EndOfSpinMessage ]
        \cup [ tag : {MarketOpenMessageCode}, body : MarketOpenMessage ]
        \cup [ tag : {MarketCloseMessageCode}, body : MarketCloseMessage ]
        \cup [ tag : {ExtendedTradeMessageCode}, body : ExtendedTradeMessage ]

EncodePayload(message) ==
    CASE message.tag = StartOfSpinMessageCode -> EncodeStartOfSpinMessage(message.body)
      [] message.tag = EndOfSpinMessageCode -> EncodeEndOfSpinMessage(message.body)
      [] message.tag = MarketOpenMessageCode -> EncodeMarketOpenMessage(message.body)
      [] message.tag = MarketCloseMessageCode -> EncodeMarketCloseMessage(message.body)
      [] message.tag = ExtendedTradeMessageCode -> EncodeExtendedTradeMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = StartOfSpinMessageCode -> DecodeStartOfSpinMessage(bytes)
              [] tag = EndOfSpinMessageCode -> DecodeEndOfSpinMessage(bytes)
              [] tag = MarketOpenMessageCode -> DecodeMarketOpenMessage(bytes)
              [] tag = MarketCloseMessageCode -> DecodeMarketCloseMessage(bytes)
              [] tag = ExtendedTradeMessageCode -> DecodeExtendedTradeMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> StartOfSpinMessageCode, body |-> ZeroStartOfSpinMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> StartOfSpinMessageCode, body |-> one] : one \in CheckedStartOfSpinMessage }
        \cup { [tag |-> EndOfSpinMessageCode, body |-> one] : one \in CheckedEndOfSpinMessage }
        \cup { [tag |-> MarketOpenMessageCode, body |-> one] : one \in CheckedMarketOpenMessage }
        \cup { [tag |-> MarketCloseMessageCode, body |-> one] : one \in CheckedMarketCloseMessage }
        \cup { [tag |-> ExtendedTradeMessageCode, body |-> one] : one \in CheckedExtendedTradeMessage }

(***************************************************************************)
(* Message, framed by Message Size                                         *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Size counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ payload |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Message, written one after another *)
RECURSIVE EncodeMessageList(_)
EncodeMessageList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMessage(Head(messages)) \o EncodeMessageList(Tail(messages))

(* As many Message as the field that counts them says *)
RECURSIVE ReadMessageList(_, _)
ReadMessageList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMessage(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMessageList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Message of each kind, for the lists that carry them *)
OneMessage ==
    { [ZeroMessage EXCEPT !.payload = [tag |-> StartOfSpinMessageCode, body |-> ZeroStartOfSpinMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EndOfSpinMessageCode, body |-> ZeroEndOfSpinMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketOpenMessageCode, body |-> ZeroMarketOpenMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MarketCloseMessageCode, body |-> ZeroMarketCloseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ExtendedTradeMessageCode, body |-> ZeroExtendedTradeMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ packetSize  : Sample(2),
      seqNum      : Sample(4),
      packetFlag  : Sample(1),
      packetMilli : Sample(4),
      message     : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.packetSize
        \o message.seqNum
        \o message.packetFlag
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.packetMilli
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET packetSize == ReadBytes(bytes, 2) IN IF ~packetSize.ok THEN Fail ELSE
    LET seqNum == ReadBytes(packetSize.rest, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET packetFlag == ReadBytes(seqNum.rest, 1) IN IF ~packetFlag.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(packetFlag.rest, 1) IN IF ~messageCount.ok THEN Fail ELSE
    LET packetMilli == ReadBytes(messageCount.rest, 4) IN IF ~packetMilli.ok THEN Fail ELSE
    LET message == ReadMessageList(packetMilli.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ packetSize  |-> packetSize.value,
         seqNum      |-> seqNum.value,
         packetFlag  |-> packetFlag.value,
         packetMilli |-> packetMilli.value,
         message     |-> message.value ], message.rest)

ZeroPacket ==
    [ packetSize  |-> [i \in 1 .. 2 |-> 0],
      seqNum      |-> [i \in 1 .. 4 |-> 0],
      packetFlag  |-> [i \in 1 .. 1 |-> 0],
      packetMilli |-> [i \in 1 .. 4 |-> 0],
      message     |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.packetSize = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.packetFlag = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.packetMilli = one] : one \in Sample(4) }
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

(* Every Start Of Spin Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStartOfSpinMessage ==
    \A message \in CheckedStartOfSpinMessage :
        LET read == DecodeStartOfSpinMessage(EncodeStartOfSpinMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Spin Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfSpinMessage ==
    \A message \in CheckedEndOfSpinMessage :
        LET read == DecodeEndOfSpinMessage(EncodeEndOfSpinMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Open Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketOpenMessage ==
    \A message \in CheckedMarketOpenMessage :
        LET read == DecodeMarketOpenMessage(EncodeMarketOpenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Close Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketCloseMessage ==
    \A message \in CheckedMarketCloseMessage :
        LET read == DecodeMarketCloseMessage(EncodeMarketCloseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Extended Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripExtendedTradeMessage ==
    \A message \in CheckedExtendedTradeMessage :
        LET read == DecodeExtendedTradeMessage(EncodeExtendedTradeMessage(message))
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

(* Message Size is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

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

(* Start Of Spin Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStartOfSpinMessage ==
    << [ value |-> [ channelSeqNum      |-> Placed(1, 4),
                     spinType           |-> Placed(5, 1),
                     spinStartTimeMilli |-> Placed(6, 8),
                     spinLastSeqNum     |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Start Of Spin Message writes every byte where the model places it, and reads it from there *)
LayoutStartOfSpinMessage ==
    \A at \in DOMAIN LaidStartOfSpinMessage :
        LET laid == LaidStartOfSpinMessage[at]
            read == DecodeStartOfSpinMessage(laid.sent)
        IN  /\ EncodeStartOfSpinMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Spin Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfSpinMessage ==
    << [ value |-> [ channelSeqNum    |-> Placed(1, 4),
                     spinType         |-> Placed(5, 1),
                     spinMsgCt        |-> Placed(6, 4),
                     spinEndTimeMilli |-> Placed(10, 8),
                     spinLastSeqNum   |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* End Of Spin Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfSpinMessage ==
    \A at \in DOMAIN LaidEndOfSpinMessage :
        LET laid == LaidEndOfSpinMessage[at]
            read == DecodeEndOfSpinMessage(laid.sent)
        IN  /\ EncodeEndOfSpinMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Open Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketOpenMessage ==
    << [ value |-> [ channelSeqNum |-> Placed(1, 4),
                     marketOpen    |-> Placed(5, 8),
                     marketClose   |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Market Open Message writes every byte where the model places it, and reads it from there *)
LayoutMarketOpenMessage ==
    \A at \in DOMAIN LaidMarketOpenMessage :
        LET laid == LaidMarketOpenMessage[at]
            read == DecodeMarketOpenMessage(laid.sent)
        IN  /\ EncodeMarketOpenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Close Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketCloseMessage ==
    << [ value |-> [ channelSeqNum        |-> Placed(1, 4),
                     marketCloseTimeMilli |-> Placed(5, 8),
                     marketMsgCt          |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Market Close Message writes every byte where the model places it, and reads it from there *)
LayoutMarketCloseMessage ==
    \A at \in DOMAIN LaidMarketCloseMessage :
        LET laid == LaidMarketCloseMessage[at]
            read == DecodeMarketCloseMessage(laid.sent)
        IN  /\ EncodeMarketCloseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Extended Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidExtendedTradeMessage ==
    << [ value |-> [ channelSeqNum   |-> Placed(1, 4),
                     tradeId         |-> Placed(5, 8),
                     tradeAction     |-> Placed(13, 1),
                     tradeFlags      |-> Placed(14, 1),
                     securityId      |-> Placed(15, 4),
                     tradeStatus     |-> Placed(19, 1),
                     venue           |-> Placed(20, 3),
                     deprecatedUtf85 |-> Placed(23, 5),
                     tradePrice      |-> Placed(28, 8),
                     tradeSize       |-> Placed(36, 8),
                     tradeTimeMilli  |-> Placed(44, 8) ],
         sent  |-> Placed(1, 51) ] >>

(* Extended Trade Message writes every byte where the model places it, and reads it from there *)
LayoutExtendedTradeMessage ==
    \A at \in DOMAIN LaidExtendedTradeMessage :
        LET laid == LaidExtendedTradeMessage[at]
            read == DecodeExtendedTradeMessage(laid.sent)
        IN  /\ EncodeExtendedTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> StartOfSpinMessageCode, body |-> LaidStartOfSpinMessage[1].value] ],
         sent  |-> <<0, 20, 11>> \o LaidStartOfSpinMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EndOfSpinMessageCode, body |-> LaidEndOfSpinMessage[1].value] ],
         sent  |-> <<0, 24, 12>> \o LaidEndOfSpinMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketOpenMessageCode, body |-> LaidMarketOpenMessage[1].value] ],
         sent  |-> <<0, 23, 13>> \o LaidMarketOpenMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketCloseMessageCode, body |-> LaidMarketCloseMessage[1].value] ],
         sent  |-> <<0, 19, 14>> \o LaidMarketCloseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ExtendedTradeMessageCode, body |-> LaidExtendedTradeMessage[1].value] ],
         sent  |-> <<0, 54, 18>> \o LaidExtendedTradeMessage[1].sent ] >>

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
    << [ value |-> [ packetSize  |-> Placed(1, 2),
                     seqNum      |-> Placed(3, 4),
                     packetFlag  |-> Placed(7, 1),
                     packetMilli |-> Placed(9, 4),
                     message     |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 7) \o <<2>> \o Placed(9, 4) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

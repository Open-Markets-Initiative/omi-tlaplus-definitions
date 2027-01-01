----------------- MODULE Moex_Asts_OrderListSnapshot_v1_2 ------------------
(***************************************************************************)
(* Moscow Exchange SIMBA ASTS Order List Snapshot v1.2                     *)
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
(* Note: Message is of no one width: each is read by its own fields, and   *)
(* since every reading of it takes at least 8 bytes off the reader the run *)
(* ends where the data does.                                               *)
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
(* Market Data Packet Header: 16 bytes                                     *)
(***************************************************************************)

MarketDataPacketHeader ==
    [ msgSeqNum   : Sample(4),
      msgSize     : Sample(2),
      msgFlags    : Sample(2),
      sendingTime : Sample(8) ]

EncodeMarketDataPacketHeader(message) ==
    message.msgSeqNum
        \o message.msgSize
        \o message.msgFlags
        \o message.sendingTime

DecodeMarketDataPacketHeader(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET msgSize == ReadBytes(msgSeqNum.rest, 2) IN IF ~msgSize.ok THEN Fail ELSE
    LET msgFlags == ReadBytes(msgSize.rest, 2) IN IF ~msgFlags.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(msgFlags.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         msgSize     |-> msgSize.value,
         msgFlags    |-> msgFlags.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroMarketDataPacketHeader ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      msgSize     |-> [i \in 1 .. 2 |-> 0],
      msgFlags    |-> [i \in 1 .. 2 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataPacketHeader ==
    { ZeroMarketDataPacketHeader }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgSize = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgFlags = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Order Book Snapshot Md Entries Group: 37 bytes                          *)
(***************************************************************************)

OrderBookSnapshotMdEntriesGroup ==
    [ mdEntryId    : Sample(8),
      transactTime : Sample(8),
      mdEntryPx    : Sample(8),
      mdEntrySize  : Sample(8),
      mdFlags      : Sample(4),
      mdEntryType  : Sample(1) ]

EncodeOrderBookSnapshotMdEntriesGroup(message) ==
    message.mdEntryId
        \o message.transactTime
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.mdFlags
        \o message.mdEntryType

DecodeOrderBookSnapshotMdEntriesGroup(bytes) ==
    LET mdEntryId == ReadBytes(bytes, 8) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET transactTime == ReadBytes(mdEntryId.rest, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(transactTime.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET mdFlags == ReadBytes(mdEntrySize.rest, 4) IN IF ~mdFlags.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdFlags.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    Ok([ mdEntryId    |-> mdEntryId.value,
         transactTime |-> transactTime.value,
         mdEntryPx    |-> mdEntryPx.value,
         mdEntrySize  |-> mdEntrySize.value,
         mdFlags      |-> mdFlags.value,
         mdEntryType  |-> mdEntryType.value ], mdEntryType.rest)

ZeroOrderBookSnapshotMdEntriesGroup ==
    [ mdEntryId    |-> [i \in 1 .. 8 |-> 0],
      transactTime |-> [i \in 1 .. 8 |-> 0],
      mdEntryPx    |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize  |-> [i \in 1 .. 8 |-> 0],
      mdFlags      |-> [i \in 1 .. 4 |-> 0],
      mdEntryType  |-> [i \in 1 .. 1 |-> 0] ]

(* Order Book Snapshot Md Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookSnapshotMdEntriesGroup ==
    { ZeroOrderBookSnapshotMdEntriesGroup }
        \cup { [ZeroOrderBookSnapshotMdEntriesGroup EXCEPT !.mdEntryId = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookSnapshotMdEntriesGroup EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookSnapshotMdEntriesGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookSnapshotMdEntriesGroup EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroOrderBookSnapshotMdEntriesGroup EXCEPT !.mdFlags = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookSnapshotMdEntriesGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }

(* A run of Order Book Snapshot Md Entries Group, written one after another *)
RECURSIVE EncodeOrderBookSnapshotMdEntriesGroupList(_)
EncodeOrderBookSnapshotMdEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrderBookSnapshotMdEntriesGroup(Head(messages)) \o EncodeOrderBookSnapshotMdEntriesGroupList(Tail(messages))

(* As many Order Book Snapshot Md Entries Group as the field that counts them says *)
RECURSIVE ReadOrderBookSnapshotMdEntriesGroupList(_, _)
ReadOrderBookSnapshotMdEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrderBookSnapshotMdEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrderBookSnapshotMdEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Order Book Snapshot Md Entries Group of each kind, for the lists that carry them *)
OneOrderBookSnapshotMdEntriesGroup == { ZeroOrderBookSnapshotMdEntriesGroup }

(***************************************************************************)
(* Order Book Snapshot Md Entries Groups                                   *)
(***************************************************************************)

OrderBookSnapshotMdEntriesGroups ==
    [ blockLength                     : Sample(2),
      orderBookSnapshotMdEntriesGroup : SampleLists(OneOrderBookSnapshotMdEntriesGroup) ]

EncodeOrderBookSnapshotMdEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.orderBookSnapshotMdEntriesGroup), 1)
        \o EncodeOrderBookSnapshotMdEntriesGroupList(message.orderBookSnapshotMdEntriesGroup)

DecodeOrderBookSnapshotMdEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET orderBookSnapshotMdEntriesGroup == ReadOrderBookSnapshotMdEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~orderBookSnapshotMdEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength                     |-> blockLength.value,
         orderBookSnapshotMdEntriesGroup |-> orderBookSnapshotMdEntriesGroup.value ], orderBookSnapshotMdEntriesGroup.rest)

ZeroOrderBookSnapshotMdEntriesGroups ==
    [ blockLength                     |-> [i \in 1 .. 2 |-> 0],
      orderBookSnapshotMdEntriesGroup |-> << >> ]

(* Order Book Snapshot Md Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookSnapshotMdEntriesGroups ==
    { ZeroOrderBookSnapshotMdEntriesGroups }
        \cup { [ZeroOrderBookSnapshotMdEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOrderBookSnapshotMdEntriesGroups EXCEPT !.orderBookSnapshotMdEntriesGroup = one] : one \in SampleLists(OneOrderBookSnapshotMdEntriesGroup) }

(***************************************************************************)
(* Order Book Snapshot Message                                             *)
(***************************************************************************)

OrderBookSnapshotMessage ==
    [ lastMsgSeqNumProcessed           : Sample(4),
      rptSeq                           : Sample(4),
      board                            : Sample(4),
      symbol                           : Sample(12),
      orderBookSnapshotMdEntriesGroups : OrderBookSnapshotMdEntriesGroups ]

EncodeOrderBookSnapshotMessage(message) ==
    message.lastMsgSeqNumProcessed
        \o message.rptSeq
        \o message.board
        \o message.symbol
        \o EncodeOrderBookSnapshotMdEntriesGroups(message.orderBookSnapshotMdEntriesGroups)

DecodeOrderBookSnapshotMessage(bytes) ==
    LET lastMsgSeqNumProcessed == ReadBytes(bytes, 4) IN IF ~lastMsgSeqNumProcessed.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(lastMsgSeqNumProcessed.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET board == ReadBytes(rptSeq.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    LET orderBookSnapshotMdEntriesGroups == DecodeOrderBookSnapshotMdEntriesGroups(symbol.rest) IN IF ~orderBookSnapshotMdEntriesGroups.ok THEN Fail ELSE
    Ok([ lastMsgSeqNumProcessed           |-> lastMsgSeqNumProcessed.value,
         rptSeq                           |-> rptSeq.value,
         board                            |-> board.value,
         symbol                           |-> symbol.value,
         orderBookSnapshotMdEntriesGroups |-> orderBookSnapshotMdEntriesGroups.value ], orderBookSnapshotMdEntriesGroups.rest)

ZeroOrderBookSnapshotMessage ==
    [ lastMsgSeqNumProcessed           |-> [i \in 1 .. 4 |-> 0],
      rptSeq                           |-> [i \in 1 .. 4 |-> 0],
      board                            |-> [i \in 1 .. 4 |-> 0],
      symbol                           |-> [i \in 1 .. 12 |-> 0],
      orderBookSnapshotMdEntriesGroups |-> ZeroOrderBookSnapshotMdEntriesGroups ]

(* Order Book Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderBookSnapshotMessage ==
    { ZeroOrderBookSnapshotMessage }
        \cup { [ZeroOrderBookSnapshotMessage EXCEPT !.lastMsgSeqNumProcessed = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookSnapshotMessage EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookSnapshotMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroOrderBookSnapshotMessage EXCEPT !.symbol = one] : one \in Sample(12) }
        \cup { [ZeroOrderBookSnapshotMessage EXCEPT !.orderBookSnapshotMdEntriesGroups = one] : one \in CheckedOrderBookSnapshotMdEntriesGroups }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

HeartbeatMessageCode == 1  \* 0x01
OrderBookSnapshotMessageCode == 7  \* 0x07

Payload ==
    [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {OrderBookSnapshotMessageCode}, body : OrderBookSnapshotMessage ]

EncodePayload(message) ==
    CASE message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = OrderBookSnapshotMessageCode -> EncodeOrderBookSnapshotMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = OrderBookSnapshotMessageCode -> DecodeOrderBookSnapshotMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> OrderBookSnapshotMessageCode, body |-> one] : one \in CheckedOrderBookSnapshotMessage }

(***************************************************************************)
(* Message                                                                 *)
(***************************************************************************)

Message ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeMessage(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

DecodeMessage(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

ZeroMessage ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      schemaId    |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0],
      payload     |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.payload = one] : one \in CheckedPayload }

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
OneMessage ==
    { [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderBookSnapshotMessageCode, body |-> ZeroOrderBookSnapshotMessage]] }

(***************************************************************************)
(* Udp Packet                                                              *)
(***************************************************************************)

UdpPacket ==
    [ marketDataPacketHeader : MarketDataPacketHeader,
      message                : SampleLists(OneMessage) ]

EncodeUdpPacket(message) ==
    EncodeMarketDataPacketHeader(message.marketDataPacketHeader)
        \o EncodeMessageList(message.message)

DecodeUdpPacket(bytes) ==
    LET marketDataPacketHeader == DecodeMarketDataPacketHeader(bytes) IN IF ~marketDataPacketHeader.ok THEN Fail ELSE
    LET message == ReadMessageAll(marketDataPacketHeader.rest) IN IF ~message.ok THEN Fail ELSE
    Ok([ marketDataPacketHeader |-> marketDataPacketHeader.value,
         message                |-> message.value ], message.rest)

ZeroUdpPacket ==
    [ marketDataPacketHeader |-> ZeroMarketDataPacketHeader,
      message                |-> << >> ]

(* Udp Packet at zero, then each field in turn at the values it is checked at *)
CheckedUdpPacket ==
    { ZeroUdpPacket }
        \cup { [ZeroUdpPacket EXCEPT !.marketDataPacketHeader = one] : one \in CheckedMarketDataPacketHeader }
        \cup { [ZeroUdpPacket EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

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

(* Every Market Data Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataPacketHeader ==
    \A message \in CheckedMarketDataPacketHeader :
        LET read == DecodeMarketDataPacketHeader(EncodeMarketDataPacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Book Snapshot Md Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookSnapshotMdEntriesGroup ==
    \A message \in CheckedOrderBookSnapshotMdEntriesGroup :
        LET read == DecodeOrderBookSnapshotMdEntriesGroup(EncodeOrderBookSnapshotMdEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Book Snapshot Md Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookSnapshotMdEntriesGroups ==
    \A message \in CheckedOrderBookSnapshotMdEntriesGroups :
        LET read == DecodeOrderBookSnapshotMdEntriesGroups(EncodeOrderBookSnapshotMdEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Book Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderBookSnapshotMessage ==
    \A message \in CheckedOrderBookSnapshotMessage :
        LET read == DecodeOrderBookSnapshotMessage(EncodeOrderBookSnapshotMessage(message))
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

(* Every Udp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripUdpPacket ==
    \A message \in CheckedUdpPacket :
        LET read == DecodeUdpPacket(EncodeUdpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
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

(* Market Data Packet Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataPacketHeader ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     msgSize     |-> Placed(5, 2),
                     msgFlags    |-> Placed(7, 2),
                     sendingTime |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Market Data Packet Header writes every byte where the model places it, and reads it from there *)
LayoutMarketDataPacketHeader ==
    \A at \in DOMAIN LaidMarketDataPacketHeader :
        LET laid == LaidMarketDataPacketHeader[at]
            read == DecodeMarketDataPacketHeader(laid.sent)
        IN  /\ EncodeMarketDataPacketHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Book Snapshot Md Entries Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookSnapshotMdEntriesGroup ==
    << [ value |-> [ mdEntryId    |-> Placed(1, 8),
                     transactTime |-> Placed(9, 8),
                     mdEntryPx    |-> Placed(17, 8),
                     mdEntrySize  |-> Placed(25, 8),
                     mdFlags      |-> Placed(33, 4),
                     mdEntryType  |-> Placed(37, 1) ],
         sent  |-> Placed(1, 37) ] >>

(* Order Book Snapshot Md Entries Group writes every byte where the model places it, and reads it from there *)
LayoutOrderBookSnapshotMdEntriesGroup ==
    \A at \in DOMAIN LaidOrderBookSnapshotMdEntriesGroup :
        LET laid == LaidOrderBookSnapshotMdEntriesGroup[at]
            read == DecodeOrderBookSnapshotMdEntriesGroup(laid.sent)
        IN  /\ EncodeOrderBookSnapshotMdEntriesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Book Snapshot Md Entries Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookSnapshotMdEntriesGroups ==
    << [ value |-> [ blockLength                     |-> Placed(1, 2),
                     orderBookSnapshotMdEntriesGroup |-> <<LaidOrderBookSnapshotMdEntriesGroup[1].value, LaidOrderBookSnapshotMdEntriesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOrderBookSnapshotMdEntriesGroup[1].sent \o LaidOrderBookSnapshotMdEntriesGroup[1].sent ] >>

(* Order Book Snapshot Md Entries Groups writes every byte where the model places it, and reads it from there *)
LayoutOrderBookSnapshotMdEntriesGroups ==
    \A at \in DOMAIN LaidOrderBookSnapshotMdEntriesGroups :
        LET laid == LaidOrderBookSnapshotMdEntriesGroups[at]
            read == DecodeOrderBookSnapshotMdEntriesGroups(laid.sent)
        IN  /\ EncodeOrderBookSnapshotMdEntriesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Book Snapshot Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderBookSnapshotMessage ==
    << [ value |-> [ lastMsgSeqNumProcessed           |-> Placed(1, 4),
                     rptSeq                           |-> Placed(5, 4),
                     board                            |-> Placed(9, 4),
                     symbol                           |-> Placed(13, 12),
                     orderBookSnapshotMdEntriesGroups |-> LaidOrderBookSnapshotMdEntriesGroups[1].value ],
         sent  |-> Placed(1, 24) \o LaidOrderBookSnapshotMdEntriesGroups[1].sent ] >>

(* Order Book Snapshot Message writes every byte where the model places it, and reads it from there *)
LayoutOrderBookSnapshotMessage ==
    \A at \in DOMAIN LaidOrderBookSnapshotMessage :
        LET laid == LaidOrderBookSnapshotMessage[at]
            read == DecodeOrderBookSnapshotMessage(laid.sent)
        IN  /\ EncodeOrderBookSnapshotMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ blockLength |-> Placed(1, 2),
              schemaId    |-> Placed(5, 2),
              version     |-> Placed(7, 2),
              payload     |-> [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<1, 0>> \o Placed(5, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderBookSnapshotMessageCode, body |-> LaidOrderBookSnapshotMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<7, 0>> \o Placed(5, 4) \o LaidOrderBookSnapshotMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Udp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUdpPacket ==
    << [ value |-> [ marketDataPacketHeader |-> LaidMarketDataPacketHeader[1].value,
                     message                |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMarketDataPacketHeader[1].sent \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

(* Udp Packet writes every byte where the model places it, and reads it from there *)
LayoutUdpPacket ==
    \A at \in DOMAIN LaidUdpPacket :
        LET laid == LaidUdpPacket[at]
            read == DecodeUdpPacket(laid.sent)
        IN  /\ EncodeUdpPacket(laid.value) = laid.sent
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

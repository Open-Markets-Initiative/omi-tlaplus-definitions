------------------- MODULE Spectra_FutInfoReplay_v9_9_0 --------------------
(***************************************************************************)
(* Moscow Exchange SIMBA Spectra Futures Instrument Replay v9.9.0          *)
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
(* Sequence Reset Message: 4 bytes                                         *)
(***************************************************************************)

SequenceResetMessage ==
    [ newSeqNo : Sample(4) ]

EncodeSequenceResetMessage(message) ==
    message.newSeqNo

DecodeSequenceResetMessage(bytes) ==
    LET newSeqNo == ReadBytes(bytes, 4) IN IF ~newSeqNo.ok THEN Fail ELSE
    Ok([ newSeqNo |-> newSeqNo.value ], newSeqNo.rest)

ZeroSequenceResetMessage ==
    [ newSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceResetMessage ==
    { ZeroSequenceResetMessage }
        \cup { [ZeroSequenceResetMessage EXCEPT !.newSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Md Feed Types Group: 33 bytes                                           *)
(***************************************************************************)

MdFeedTypesGroup ==
    [ mdFeedType  : Sample(25),
      marketDepth : Sample(4),
      mdBookType  : Sample(4) ]

EncodeMdFeedTypesGroup(message) ==
    message.mdFeedType
        \o message.marketDepth
        \o message.mdBookType

DecodeMdFeedTypesGroup(bytes) ==
    LET mdFeedType == ReadBytes(bytes, 25) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(mdFeedType.rest, 4) IN IF ~marketDepth.ok THEN Fail ELSE
    LET mdBookType == ReadBytes(marketDepth.rest, 4) IN IF ~mdBookType.ok THEN Fail ELSE
    Ok([ mdFeedType  |-> mdFeedType.value,
         marketDepth |-> marketDepth.value,
         mdBookType  |-> mdBookType.value ], mdBookType.rest)

ZeroMdFeedTypesGroup ==
    [ mdFeedType  |-> [i \in 1 .. 25 |-> 0],
      marketDepth |-> [i \in 1 .. 4 |-> 0],
      mdBookType  |-> [i \in 1 .. 4 |-> 0] ]

(* Md Feed Types Group at zero, then each field in turn at the values it is checked at *)
CheckedMdFeedTypesGroup ==
    { ZeroMdFeedTypesGroup }
        \cup { [ZeroMdFeedTypesGroup EXCEPT !.mdFeedType = one] : one \in Sample(25) }
        \cup { [ZeroMdFeedTypesGroup EXCEPT !.marketDepth = one] : one \in Sample(4) }
        \cup { [ZeroMdFeedTypesGroup EXCEPT !.mdBookType = one] : one \in Sample(4) }

(* A run of Md Feed Types Group, written one after another *)
RECURSIVE EncodeMdFeedTypesGroupList(_)
EncodeMdFeedTypesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMdFeedTypesGroup(Head(messages)) \o EncodeMdFeedTypesGroupList(Tail(messages))

(* As many Md Feed Types Group as the field that counts them says *)
RECURSIVE ReadMdFeedTypesGroupList(_, _)
ReadMdFeedTypesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMdFeedTypesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMdFeedTypesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Md Feed Types Group of each kind, for the lists that carry them *)
OneMdFeedTypesGroup == { ZeroMdFeedTypesGroup }

(***************************************************************************)
(* Md Feed Types Groups                                                    *)
(***************************************************************************)

MdFeedTypesGroups ==
    [ blockLength      : Sample(2),
      mdFeedTypesGroup : SampleLists(OneMdFeedTypesGroup) ]

EncodeMdFeedTypesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.mdFeedTypesGroup), 1)
        \o EncodeMdFeedTypesGroupList(message.mdFeedTypesGroup)

DecodeMdFeedTypesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET mdFeedTypesGroup == ReadMdFeedTypesGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~mdFeedTypesGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         mdFeedTypesGroup |-> mdFeedTypesGroup.value ], mdFeedTypesGroup.rest)

ZeroMdFeedTypesGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      mdFeedTypesGroup |-> << >> ]

(* Md Feed Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedMdFeedTypesGroups ==
    { ZeroMdFeedTypesGroups }
        \cup { [ZeroMdFeedTypesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroMdFeedTypesGroups EXCEPT !.mdFeedTypesGroup = one] : one \in SampleLists(OneMdFeedTypesGroup) }

(***************************************************************************)
(* Underlyings Group: 37 bytes                                             *)
(***************************************************************************)

UnderlyingsGroup ==
    [ underlyingSymbol     : Sample(25),
      underlyingBoard      : Sample(4),
      underlyingSecurityId : Sample(4),
      underlyingFutureId   : Sample(4) ]

EncodeUnderlyingsGroup(message) ==
    message.underlyingSymbol
        \o message.underlyingBoard
        \o message.underlyingSecurityId
        \o message.underlyingFutureId

DecodeUnderlyingsGroup(bytes) ==
    LET underlyingSymbol == ReadBytes(bytes, 25) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingBoard == ReadBytes(underlyingSymbol.rest, 4) IN IF ~underlyingBoard.ok THEN Fail ELSE
    LET underlyingSecurityId == ReadBytes(underlyingBoard.rest, 4) IN IF ~underlyingSecurityId.ok THEN Fail ELSE
    LET underlyingFutureId == ReadBytes(underlyingSecurityId.rest, 4) IN IF ~underlyingFutureId.ok THEN Fail ELSE
    Ok([ underlyingSymbol     |-> underlyingSymbol.value,
         underlyingBoard      |-> underlyingBoard.value,
         underlyingSecurityId |-> underlyingSecurityId.value,
         underlyingFutureId   |-> underlyingFutureId.value ], underlyingFutureId.rest)

ZeroUnderlyingsGroup ==
    [ underlyingSymbol     |-> [i \in 1 .. 25 |-> 0],
      underlyingBoard      |-> [i \in 1 .. 4 |-> 0],
      underlyingSecurityId |-> [i \in 1 .. 4 |-> 0],
      underlyingFutureId   |-> [i \in 1 .. 4 |-> 0] ]

(* Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingsGroup ==
    { ZeroUnderlyingsGroup }
        \cup { [ZeroUnderlyingsGroup EXCEPT !.underlyingSymbol = one] : one \in Sample(25) }
        \cup { [ZeroUnderlyingsGroup EXCEPT !.underlyingBoard = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingsGroup EXCEPT !.underlyingSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingsGroup EXCEPT !.underlyingFutureId = one] : one \in Sample(4) }

(* A run of Underlyings Group, written one after another *)
RECURSIVE EncodeUnderlyingsGroupList(_)
EncodeUnderlyingsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeUnderlyingsGroup(Head(messages)) \o EncodeUnderlyingsGroupList(Tail(messages))

(* As many Underlyings Group as the field that counts them says *)
RECURSIVE ReadUnderlyingsGroupList(_, _)
ReadUnderlyingsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeUnderlyingsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadUnderlyingsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Underlyings Group of each kind, for the lists that carry them *)
OneUnderlyingsGroup == { ZeroUnderlyingsGroup }

(***************************************************************************)
(* Underlyings Groups                                                      *)
(***************************************************************************)

UnderlyingsGroups ==
    [ blockLength      : Sample(2),
      underlyingsGroup : SampleLists(OneUnderlyingsGroup) ]

EncodeUnderlyingsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.underlyingsGroup), 1)
        \o EncodeUnderlyingsGroupList(message.underlyingsGroup)

DecodeUnderlyingsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET underlyingsGroup == ReadUnderlyingsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~underlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         underlyingsGroup |-> underlyingsGroup.value ], underlyingsGroup.rest)

ZeroUnderlyingsGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      underlyingsGroup |-> << >> ]

(* Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingsGroups ==
    { ZeroUnderlyingsGroups }
        \cup { [ZeroUnderlyingsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingsGroups EXCEPT !.underlyingsGroup = one] : one \in SampleLists(OneUnderlyingsGroup) }

(***************************************************************************)
(* Legs Group: 33 bytes                                                    *)
(***************************************************************************)

LegsGroup ==
    [ legSymbol     : Sample(25),
      legSecurityId : Sample(4),
      legRatioQty   : Sample(4) ]

EncodeLegsGroup(message) ==
    message.legSymbol
        \o message.legSecurityId
        \o message.legRatioQty

DecodeLegsGroup(bytes) ==
    LET legSymbol == ReadBytes(bytes, 25) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legSymbol.rest, 4) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSecurityId.rest, 4) IN IF ~legRatioQty.ok THEN Fail ELSE
    Ok([ legSymbol     |-> legSymbol.value,
         legSecurityId |-> legSecurityId.value,
         legRatioQty   |-> legRatioQty.value ], legRatioQty.rest)

ZeroLegsGroup ==
    [ legSymbol     |-> [i \in 1 .. 25 |-> 0],
      legSecurityId |-> [i \in 1 .. 4 |-> 0],
      legRatioQty   |-> [i \in 1 .. 4 |-> 0] ]

(* Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroup ==
    { ZeroLegsGroup }
        \cup { [ZeroLegsGroup EXCEPT !.legSymbol = one] : one \in Sample(25) }
        \cup { [ZeroLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(4) }
        \cup { [ZeroLegsGroup EXCEPT !.legRatioQty = one] : one \in Sample(4) }

(* A run of Legs Group, written one after another *)
RECURSIVE EncodeLegsGroupList(_)
EncodeLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLegsGroup(Head(messages)) \o EncodeLegsGroupList(Tail(messages))

(* As many Legs Group as the field that counts them says *)
RECURSIVE ReadLegsGroupList(_, _)
ReadLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Legs Group of each kind, for the lists that carry them *)
OneLegsGroup == { ZeroLegsGroup }

(***************************************************************************)
(* Legs Groups                                                             *)
(***************************************************************************)

LegsGroups ==
    [ blockLength : Sample(2),
      legsGroup   : SampleLists(OneLegsGroup) ]

EncodeLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.legsGroup), 1)
        \o EncodeLegsGroupList(message.legsGroup)

DecodeLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET legsGroup == ReadLegsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~legsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         legsGroup   |-> legsGroup.value ], legsGroup.rest)

ZeroLegsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      legsGroup   |-> << >> ]

(* Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedLegsGroups ==
    { ZeroLegsGroups }
        \cup { [ZeroLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLegsGroups EXCEPT !.legsGroup = one] : one \in SampleLists(OneLegsGroup) }

(***************************************************************************)
(* Instr Attrib Group: 35 bytes                                            *)
(***************************************************************************)

InstrAttribGroup ==
    [ instrAttribType  : Sample(4),
      instrAttribValue : Sample(31) ]

EncodeInstrAttribGroup(message) ==
    message.instrAttribType
        \o message.instrAttribValue

DecodeInstrAttribGroup(bytes) ==
    LET instrAttribType == ReadBytes(bytes, 4) IN IF ~instrAttribType.ok THEN Fail ELSE
    LET instrAttribValue == ReadBytes(instrAttribType.rest, 31) IN IF ~instrAttribValue.ok THEN Fail ELSE
    Ok([ instrAttribType  |-> instrAttribType.value,
         instrAttribValue |-> instrAttribValue.value ], instrAttribValue.rest)

ZeroInstrAttribGroup ==
    [ instrAttribType  |-> [i \in 1 .. 4 |-> 0],
      instrAttribValue |-> [i \in 1 .. 31 |-> 0] ]

(* Instr Attrib Group at zero, then each field in turn at the values it is checked at *)
CheckedInstrAttribGroup ==
    { ZeroInstrAttribGroup }
        \cup { [ZeroInstrAttribGroup EXCEPT !.instrAttribType = one] : one \in Sample(4) }
        \cup { [ZeroInstrAttribGroup EXCEPT !.instrAttribValue = one] : one \in Sample(31) }

(* A run of Instr Attrib Group, written one after another *)
RECURSIVE EncodeInstrAttribGroupList(_)
EncodeInstrAttribGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrAttribGroup(Head(messages)) \o EncodeInstrAttribGroupList(Tail(messages))

(* As many Instr Attrib Group as the field that counts them says *)
RECURSIVE ReadInstrAttribGroupList(_, _)
ReadInstrAttribGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrAttribGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrAttribGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instr Attrib Group of each kind, for the lists that carry them *)
OneInstrAttribGroup == { ZeroInstrAttribGroup }

(***************************************************************************)
(* Instr Attrib Groups                                                     *)
(***************************************************************************)

InstrAttribGroups ==
    [ blockLength      : Sample(2),
      instrAttribGroup : SampleLists(OneInstrAttribGroup) ]

EncodeInstrAttribGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.instrAttribGroup), 1)
        \o EncodeInstrAttribGroupList(message.instrAttribGroup)

DecodeInstrAttribGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET instrAttribGroup == ReadInstrAttribGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~instrAttribGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         instrAttribGroup |-> instrAttribGroup.value ], instrAttribGroup.rest)

ZeroInstrAttribGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      instrAttribGroup |-> << >> ]

(* Instr Attrib Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstrAttribGroups ==
    { ZeroInstrAttribGroups }
        \cup { [ZeroInstrAttribGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstrAttribGroups EXCEPT !.instrAttribGroup = one] : one \in SampleLists(OneInstrAttribGroup) }

(***************************************************************************)
(* Events Group: 16 bytes                                                  *)
(***************************************************************************)

EventsGroup ==
    [ eventType : Sample(4),
      eventDate : Sample(4),
      eventTime : Sample(8) ]

EncodeEventsGroup(message) ==
    message.eventType
        \o message.eventDate
        \o message.eventTime

DecodeEventsGroup(bytes) ==
    LET eventType == ReadBytes(bytes, 4) IN IF ~eventType.ok THEN Fail ELSE
    LET eventDate == ReadBytes(eventType.rest, 4) IN IF ~eventDate.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventDate.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ eventType |-> eventType.value,
         eventDate |-> eventDate.value,
         eventTime |-> eventTime.value ], eventTime.rest)

ZeroEventsGroup ==
    [ eventType |-> [i \in 1 .. 4 |-> 0],
      eventDate |-> [i \in 1 .. 4 |-> 0],
      eventTime |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup ==
    { ZeroEventsGroup }
        \cup { [ZeroEventsGroup EXCEPT !.eventType = one] : one \in Sample(4) }
        \cup { [ZeroEventsGroup EXCEPT !.eventDate = one] : one \in Sample(4) }
        \cup { [ZeroEventsGroup EXCEPT !.eventTime = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroupList(_)
EncodeEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup(Head(messages)) \o EncodeEventsGroupList(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroupList(_, _)
ReadEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup == { ZeroEventsGroup }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup) ]

EncodeEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroupList(message.eventsGroup)

DecodeEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups ==
    { ZeroEventsGroups }
        \cup { [ZeroEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup) }

(***************************************************************************)
(* Security Desc                                                           *)
(***************************************************************************)

SecurityDesc ==
    [ securityDescData : SampleBytes ]

EncodeSecurityDesc(message) ==
    EncodeUIntLE(Len(message.securityDescData), 2)
        \o message.securityDescData

DecodeSecurityDesc(bytes) ==
    LET securityDescLength == ReadUIntLE(bytes, 2) IN IF ~securityDescLength.ok THEN Fail ELSE
    LET securityDescData == ReadBytes(securityDescLength.rest, securityDescLength.value) IN IF ~securityDescData.ok THEN Fail ELSE
    Ok([ securityDescData |-> securityDescData.value ], securityDescData.rest)

ZeroSecurityDesc ==
    [ securityDescData |-> << >> ]

(* Security Desc at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDesc ==
    { ZeroSecurityDesc }
        \cup { [ZeroSecurityDesc EXCEPT !.securityDescData = one] : one \in SampleBytes }

(***************************************************************************)
(* Quotation List                                                          *)
(***************************************************************************)

QuotationList ==
    [ quotationListData : SampleBytes ]

EncodeQuotationList(message) ==
    EncodeUIntLE(Len(message.quotationListData), 2)
        \o message.quotationListData

DecodeQuotationList(bytes) ==
    LET quotationListLength == ReadUIntLE(bytes, 2) IN IF ~quotationListLength.ok THEN Fail ELSE
    LET quotationListData == ReadBytes(quotationListLength.rest, quotationListLength.value) IN IF ~quotationListData.ok THEN Fail ELSE
    Ok([ quotationListData |-> quotationListData.value ], quotationListData.rest)

ZeroQuotationList ==
    [ quotationListData |-> << >> ]

(* Quotation List at zero, then each field in turn at the values it is checked at *)
CheckedQuotationList ==
    { ZeroQuotationList }
        \cup { [ZeroQuotationList EXCEPT !.quotationListData = one] : one \in SampleBytes }

(***************************************************************************)
(* Security Definition Message                                             *)
(***************************************************************************)

SecurityDefinitionMessage ==
    [ totNumReports                             : Sample(4),
      symbol                                    : Sample(25),
      securityId                                : Sample(4),
      securityAltId                             : Sample(25),
      securityAltIdSource                       : Sample(1),
      securityType                              : Sample(4),
      cfiCode                                   : Sample(6),
      strikePrice                               : Sample(8),
      contractMultiplier                        : Sample(4),
      securityTradingStatus                     : Sample(1),
      currency                                  : Sample(3),
      marketSegmentId                           : Sample(1),
      tradingSessionId                          : Sample(1),
      exchangeTradingSessionIdInt32NullOptional : Sample(4),
      volatility                                : Sample(8),
      highLimitPx                               : Sample(8),
      lowLimitPx                                : Sample(8),
      minPriceIncrement                         : Sample(8),
      minPriceIncrementAmount                   : Sample(8),
      initialMarginOnBuy                        : Sample(8),
      initialMarginOnSell                       : Sample(8),
      initialMarginSyntetic                     : Sample(8),
      theorPrice                                : Sample(8),
      theorPriceLimit                           : Sample(8),
      underlyingQty                             : Sample(8),
      underlyingCurrency                        : Sample(3),
      flags                                     : Sample(8),
      minPriceIncrementAmountCurr               : Sample(8),
      settlPriceOpen                            : Sample(8),
      valuationMethod                           : Sample(4),
      riskFreeRate                              : Sample(8),
      fixedSpotDiscount                         : Sample(8),
      projectedSpotDiscount                     : Sample(8),
      settlCurrency                             : Sample(3),
      negativePrices                            : Sample(1),
      derivativeContractMultiplier              : Sample(4),
      interestRateRiskUp                        : Sample(8),
      interestRateRiskDown                      : Sample(8),
      riskFreeRate2                             : Sample(8),
      interestRate2RiskUp                       : Sample(8),
      interestRate2RiskDown                     : Sample(8),
      settlPrice                                : Sample(8),
      tradeModeId                               : Sample(4),
      groupMask                                 : Sample(8),
      sectionId                                 : Sample(4),
      baseContractId                            : Sample(4),
      tradePeriodAccess                         : Sample(8),
      highLimitPxWeekend                        : Sample(8),
      lowLimitPxWeekend                         : Sample(8),
      clearingSettlPrice                        : Sample(8),
      mdFeedTypesGroups                         : MdFeedTypesGroups,
      underlyingsGroups                         : UnderlyingsGroups,
      legsGroups                                : LegsGroups,
      instrAttribGroups                         : InstrAttribGroups,
      eventsGroups                              : EventsGroups,
      securityDesc                              : SecurityDesc,
      quotationList                             : QuotationList ]

EncodeSecurityDefinitionMessage(message) ==
    message.totNumReports
        \o message.symbol
        \o message.securityId
        \o message.securityAltId
        \o message.securityAltIdSource
        \o message.securityType
        \o message.cfiCode
        \o message.strikePrice
        \o message.contractMultiplier
        \o message.securityTradingStatus
        \o message.currency
        \o message.marketSegmentId
        \o message.tradingSessionId
        \o message.exchangeTradingSessionIdInt32NullOptional
        \o message.volatility
        \o message.highLimitPx
        \o message.lowLimitPx
        \o message.minPriceIncrement
        \o message.minPriceIncrementAmount
        \o message.initialMarginOnBuy
        \o message.initialMarginOnSell
        \o message.initialMarginSyntetic
        \o message.theorPrice
        \o message.theorPriceLimit
        \o message.underlyingQty
        \o message.underlyingCurrency
        \o message.flags
        \o message.minPriceIncrementAmountCurr
        \o message.settlPriceOpen
        \o message.valuationMethod
        \o message.riskFreeRate
        \o message.fixedSpotDiscount
        \o message.projectedSpotDiscount
        \o message.settlCurrency
        \o message.negativePrices
        \o message.derivativeContractMultiplier
        \o message.interestRateRiskUp
        \o message.interestRateRiskDown
        \o message.riskFreeRate2
        \o message.interestRate2RiskUp
        \o message.interestRate2RiskDown
        \o message.settlPrice
        \o message.tradeModeId
        \o message.groupMask
        \o message.sectionId
        \o message.baseContractId
        \o message.tradePeriodAccess
        \o message.highLimitPxWeekend
        \o message.lowLimitPxWeekend
        \o message.clearingSettlPrice
        \o EncodeMdFeedTypesGroups(message.mdFeedTypesGroups)
        \o EncodeUnderlyingsGroups(message.underlyingsGroups)
        \o EncodeLegsGroups(message.legsGroups)
        \o EncodeInstrAttribGroups(message.instrAttribGroups)
        \o EncodeEventsGroups(message.eventsGroups)
        \o EncodeSecurityDesc(message.securityDesc)
        \o EncodeQuotationList(message.quotationList)

DecodeSecurityDefinitionMessage(bytes) ==
    LET totNumReports == ReadBytes(bytes, 4) IN IF ~totNumReports.ok THEN Fail ELSE
    LET symbol == ReadBytes(totNumReports.rest, 25) IN IF ~symbol.ok THEN Fail ELSE
    LET securityId == ReadBytes(symbol.rest, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET securityAltId == ReadBytes(securityId.rest, 25) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId.rest, 1) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityAltIdSource.rest, 4) IN IF ~securityType.ok THEN Fail ELSE
    LET cfiCode == ReadBytes(securityType.rest, 6) IN IF ~cfiCode.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(cfiCode.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET contractMultiplier == ReadBytes(strikePrice.rest, 4) IN IF ~contractMultiplier.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(contractMultiplier.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET currency == ReadBytes(securityTradingStatus.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(currency.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET exchangeTradingSessionIdInt32NullOptional == ReadBytes(tradingSessionId.rest, 4) IN IF ~exchangeTradingSessionIdInt32NullOptional.ok THEN Fail ELSE
    LET volatility == ReadBytes(exchangeTradingSessionIdInt32NullOptional.rest, 8) IN IF ~volatility.ok THEN Fail ELSE
    LET highLimitPx == ReadBytes(volatility.rest, 8) IN IF ~highLimitPx.ok THEN Fail ELSE
    LET lowLimitPx == ReadBytes(highLimitPx.rest, 8) IN IF ~lowLimitPx.ok THEN Fail ELSE
    LET minPriceIncrement == ReadBytes(lowLimitPx.rest, 8) IN IF ~minPriceIncrement.ok THEN Fail ELSE
    LET minPriceIncrementAmount == ReadBytes(minPriceIncrement.rest, 8) IN IF ~minPriceIncrementAmount.ok THEN Fail ELSE
    LET initialMarginOnBuy == ReadBytes(minPriceIncrementAmount.rest, 8) IN IF ~initialMarginOnBuy.ok THEN Fail ELSE
    LET initialMarginOnSell == ReadBytes(initialMarginOnBuy.rest, 8) IN IF ~initialMarginOnSell.ok THEN Fail ELSE
    LET initialMarginSyntetic == ReadBytes(initialMarginOnSell.rest, 8) IN IF ~initialMarginSyntetic.ok THEN Fail ELSE
    LET theorPrice == ReadBytes(initialMarginSyntetic.rest, 8) IN IF ~theorPrice.ok THEN Fail ELSE
    LET theorPriceLimit == ReadBytes(theorPrice.rest, 8) IN IF ~theorPriceLimit.ok THEN Fail ELSE
    LET underlyingQty == ReadBytes(theorPriceLimit.rest, 8) IN IF ~underlyingQty.ok THEN Fail ELSE
    LET underlyingCurrency == ReadBytes(underlyingQty.rest, 3) IN IF ~underlyingCurrency.ok THEN Fail ELSE
    LET flags == ReadBytes(underlyingCurrency.rest, 8) IN IF ~flags.ok THEN Fail ELSE
    LET minPriceIncrementAmountCurr == ReadBytes(flags.rest, 8) IN IF ~minPriceIncrementAmountCurr.ok THEN Fail ELSE
    LET settlPriceOpen == ReadBytes(minPriceIncrementAmountCurr.rest, 8) IN IF ~settlPriceOpen.ok THEN Fail ELSE
    LET valuationMethod == ReadBytes(settlPriceOpen.rest, 4) IN IF ~valuationMethod.ok THEN Fail ELSE
    LET riskFreeRate == ReadBytes(valuationMethod.rest, 8) IN IF ~riskFreeRate.ok THEN Fail ELSE
    LET fixedSpotDiscount == ReadBytes(riskFreeRate.rest, 8) IN IF ~fixedSpotDiscount.ok THEN Fail ELSE
    LET projectedSpotDiscount == ReadBytes(fixedSpotDiscount.rest, 8) IN IF ~projectedSpotDiscount.ok THEN Fail ELSE
    LET settlCurrency == ReadBytes(projectedSpotDiscount.rest, 3) IN IF ~settlCurrency.ok THEN Fail ELSE
    LET negativePrices == ReadBytes(settlCurrency.rest, 1) IN IF ~negativePrices.ok THEN Fail ELSE
    LET derivativeContractMultiplier == ReadBytes(negativePrices.rest, 4) IN IF ~derivativeContractMultiplier.ok THEN Fail ELSE
    LET interestRateRiskUp == ReadBytes(derivativeContractMultiplier.rest, 8) IN IF ~interestRateRiskUp.ok THEN Fail ELSE
    LET interestRateRiskDown == ReadBytes(interestRateRiskUp.rest, 8) IN IF ~interestRateRiskDown.ok THEN Fail ELSE
    LET riskFreeRate2 == ReadBytes(interestRateRiskDown.rest, 8) IN IF ~riskFreeRate2.ok THEN Fail ELSE
    LET interestRate2RiskUp == ReadBytes(riskFreeRate2.rest, 8) IN IF ~interestRate2RiskUp.ok THEN Fail ELSE
    LET interestRate2RiskDown == ReadBytes(interestRate2RiskUp.rest, 8) IN IF ~interestRate2RiskDown.ok THEN Fail ELSE
    LET settlPrice == ReadBytes(interestRate2RiskDown.rest, 8) IN IF ~settlPrice.ok THEN Fail ELSE
    LET tradeModeId == ReadBytes(settlPrice.rest, 4) IN IF ~tradeModeId.ok THEN Fail ELSE
    LET groupMask == ReadBytes(tradeModeId.rest, 8) IN IF ~groupMask.ok THEN Fail ELSE
    LET sectionId == ReadBytes(groupMask.rest, 4) IN IF ~sectionId.ok THEN Fail ELSE
    LET baseContractId == ReadBytes(sectionId.rest, 4) IN IF ~baseContractId.ok THEN Fail ELSE
    LET tradePeriodAccess == ReadBytes(baseContractId.rest, 8) IN IF ~tradePeriodAccess.ok THEN Fail ELSE
    LET highLimitPxWeekend == ReadBytes(tradePeriodAccess.rest, 8) IN IF ~highLimitPxWeekend.ok THEN Fail ELSE
    LET lowLimitPxWeekend == ReadBytes(highLimitPxWeekend.rest, 8) IN IF ~lowLimitPxWeekend.ok THEN Fail ELSE
    LET clearingSettlPrice == ReadBytes(lowLimitPxWeekend.rest, 8) IN IF ~clearingSettlPrice.ok THEN Fail ELSE
    LET mdFeedTypesGroups == DecodeMdFeedTypesGroups(clearingSettlPrice.rest) IN IF ~mdFeedTypesGroups.ok THEN Fail ELSE
    LET underlyingsGroups == DecodeUnderlyingsGroups(mdFeedTypesGroups.rest) IN IF ~underlyingsGroups.ok THEN Fail ELSE
    LET legsGroups == DecodeLegsGroups(underlyingsGroups.rest) IN IF ~legsGroups.ok THEN Fail ELSE
    LET instrAttribGroups == DecodeInstrAttribGroups(legsGroups.rest) IN IF ~instrAttribGroups.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups(instrAttribGroups.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    LET securityDesc == DecodeSecurityDesc(eventsGroups.rest) IN IF ~securityDesc.ok THEN Fail ELSE
    LET quotationList == DecodeQuotationList(securityDesc.rest) IN IF ~quotationList.ok THEN Fail ELSE
    Ok([ totNumReports                             |-> totNumReports.value,
         symbol                                    |-> symbol.value,
         securityId                                |-> securityId.value,
         securityAltId                             |-> securityAltId.value,
         securityAltIdSource                       |-> securityAltIdSource.value,
         securityType                              |-> securityType.value,
         cfiCode                                   |-> cfiCode.value,
         strikePrice                               |-> strikePrice.value,
         contractMultiplier                        |-> contractMultiplier.value,
         securityTradingStatus                     |-> securityTradingStatus.value,
         currency                                  |-> currency.value,
         marketSegmentId                           |-> marketSegmentId.value,
         tradingSessionId                          |-> tradingSessionId.value,
         exchangeTradingSessionIdInt32NullOptional |-> exchangeTradingSessionIdInt32NullOptional.value,
         volatility                                |-> volatility.value,
         highLimitPx                               |-> highLimitPx.value,
         lowLimitPx                                |-> lowLimitPx.value,
         minPriceIncrement                         |-> minPriceIncrement.value,
         minPriceIncrementAmount                   |-> minPriceIncrementAmount.value,
         initialMarginOnBuy                        |-> initialMarginOnBuy.value,
         initialMarginOnSell                       |-> initialMarginOnSell.value,
         initialMarginSyntetic                     |-> initialMarginSyntetic.value,
         theorPrice                                |-> theorPrice.value,
         theorPriceLimit                           |-> theorPriceLimit.value,
         underlyingQty                             |-> underlyingQty.value,
         underlyingCurrency                        |-> underlyingCurrency.value,
         flags                                     |-> flags.value,
         minPriceIncrementAmountCurr               |-> minPriceIncrementAmountCurr.value,
         settlPriceOpen                            |-> settlPriceOpen.value,
         valuationMethod                           |-> valuationMethod.value,
         riskFreeRate                              |-> riskFreeRate.value,
         fixedSpotDiscount                         |-> fixedSpotDiscount.value,
         projectedSpotDiscount                     |-> projectedSpotDiscount.value,
         settlCurrency                             |-> settlCurrency.value,
         negativePrices                            |-> negativePrices.value,
         derivativeContractMultiplier              |-> derivativeContractMultiplier.value,
         interestRateRiskUp                        |-> interestRateRiskUp.value,
         interestRateRiskDown                      |-> interestRateRiskDown.value,
         riskFreeRate2                             |-> riskFreeRate2.value,
         interestRate2RiskUp                       |-> interestRate2RiskUp.value,
         interestRate2RiskDown                     |-> interestRate2RiskDown.value,
         settlPrice                                |-> settlPrice.value,
         tradeModeId                               |-> tradeModeId.value,
         groupMask                                 |-> groupMask.value,
         sectionId                                 |-> sectionId.value,
         baseContractId                            |-> baseContractId.value,
         tradePeriodAccess                         |-> tradePeriodAccess.value,
         highLimitPxWeekend                        |-> highLimitPxWeekend.value,
         lowLimitPxWeekend                         |-> lowLimitPxWeekend.value,
         clearingSettlPrice                        |-> clearingSettlPrice.value,
         mdFeedTypesGroups                         |-> mdFeedTypesGroups.value,
         underlyingsGroups                         |-> underlyingsGroups.value,
         legsGroups                                |-> legsGroups.value,
         instrAttribGroups                         |-> instrAttribGroups.value,
         eventsGroups                              |-> eventsGroups.value,
         securityDesc                              |-> securityDesc.value,
         quotationList                             |-> quotationList.value ], quotationList.rest)

ZeroSecurityDefinitionMessage ==
    [ totNumReports                             |-> [i \in 1 .. 4 |-> 0],
      symbol                                    |-> [i \in 1 .. 25 |-> 0],
      securityId                                |-> [i \in 1 .. 4 |-> 0],
      securityAltId                             |-> [i \in 1 .. 25 |-> 0],
      securityAltIdSource                       |-> [i \in 1 .. 1 |-> 0],
      securityType                              |-> [i \in 1 .. 4 |-> 0],
      cfiCode                                   |-> [i \in 1 .. 6 |-> 0],
      strikePrice                               |-> [i \in 1 .. 8 |-> 0],
      contractMultiplier                        |-> [i \in 1 .. 4 |-> 0],
      securityTradingStatus                     |-> [i \in 1 .. 1 |-> 0],
      currency                                  |-> [i \in 1 .. 3 |-> 0],
      marketSegmentId                           |-> [i \in 1 .. 1 |-> 0],
      tradingSessionId                          |-> [i \in 1 .. 1 |-> 0],
      exchangeTradingSessionIdInt32NullOptional |-> [i \in 1 .. 4 |-> 0],
      volatility                                |-> [i \in 1 .. 8 |-> 0],
      highLimitPx                               |-> [i \in 1 .. 8 |-> 0],
      lowLimitPx                                |-> [i \in 1 .. 8 |-> 0],
      minPriceIncrement                         |-> [i \in 1 .. 8 |-> 0],
      minPriceIncrementAmount                   |-> [i \in 1 .. 8 |-> 0],
      initialMarginOnBuy                        |-> [i \in 1 .. 8 |-> 0],
      initialMarginOnSell                       |-> [i \in 1 .. 8 |-> 0],
      initialMarginSyntetic                     |-> [i \in 1 .. 8 |-> 0],
      theorPrice                                |-> [i \in 1 .. 8 |-> 0],
      theorPriceLimit                           |-> [i \in 1 .. 8 |-> 0],
      underlyingQty                             |-> [i \in 1 .. 8 |-> 0],
      underlyingCurrency                        |-> [i \in 1 .. 3 |-> 0],
      flags                                     |-> [i \in 1 .. 8 |-> 0],
      minPriceIncrementAmountCurr               |-> [i \in 1 .. 8 |-> 0],
      settlPriceOpen                            |-> [i \in 1 .. 8 |-> 0],
      valuationMethod                           |-> [i \in 1 .. 4 |-> 0],
      riskFreeRate                              |-> [i \in 1 .. 8 |-> 0],
      fixedSpotDiscount                         |-> [i \in 1 .. 8 |-> 0],
      projectedSpotDiscount                     |-> [i \in 1 .. 8 |-> 0],
      settlCurrency                             |-> [i \in 1 .. 3 |-> 0],
      negativePrices                            |-> [i \in 1 .. 1 |-> 0],
      derivativeContractMultiplier              |-> [i \in 1 .. 4 |-> 0],
      interestRateRiskUp                        |-> [i \in 1 .. 8 |-> 0],
      interestRateRiskDown                      |-> [i \in 1 .. 8 |-> 0],
      riskFreeRate2                             |-> [i \in 1 .. 8 |-> 0],
      interestRate2RiskUp                       |-> [i \in 1 .. 8 |-> 0],
      interestRate2RiskDown                     |-> [i \in 1 .. 8 |-> 0],
      settlPrice                                |-> [i \in 1 .. 8 |-> 0],
      tradeModeId                               |-> [i \in 1 .. 4 |-> 0],
      groupMask                                 |-> [i \in 1 .. 8 |-> 0],
      sectionId                                 |-> [i \in 1 .. 4 |-> 0],
      baseContractId                            |-> [i \in 1 .. 4 |-> 0],
      tradePeriodAccess                         |-> [i \in 1 .. 8 |-> 0],
      highLimitPxWeekend                        |-> [i \in 1 .. 8 |-> 0],
      lowLimitPxWeekend                         |-> [i \in 1 .. 8 |-> 0],
      clearingSettlPrice                        |-> [i \in 1 .. 8 |-> 0],
      mdFeedTypesGroups                         |-> ZeroMdFeedTypesGroups,
      underlyingsGroups                         |-> ZeroUnderlyingsGroups,
      legsGroups                                |-> ZeroLegsGroups,
      instrAttribGroups                         |-> ZeroInstrAttribGroups,
      eventsGroups                              |-> ZeroEventsGroups,
      securityDesc                              |-> ZeroSecurityDesc,
      quotationList                             |-> ZeroQuotationList ]

(* Security Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionMessage ==
    { ZeroSecurityDefinitionMessage }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.totNumReports = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.symbol = one] : one \in Sample(25) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityAltId = one] : one \in Sample(25) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityAltIdSource = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityType = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.cfiCode = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.contractMultiplier = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.exchangeTradingSessionIdInt32NullOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.volatility = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.highLimitPx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lowLimitPx = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minPriceIncrement = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minPriceIncrementAmount = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.initialMarginOnBuy = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.initialMarginOnSell = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.initialMarginSyntetic = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.theorPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.theorPriceLimit = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.underlyingQty = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.underlyingCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.flags = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.minPriceIncrementAmountCurr = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlPriceOpen = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.valuationMethod = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.riskFreeRate = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.fixedSpotDiscount = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.projectedSpotDiscount = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlCurrency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.negativePrices = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.derivativeContractMultiplier = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.interestRateRiskUp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.interestRateRiskDown = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.riskFreeRate2 = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.interestRate2RiskUp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.interestRate2RiskDown = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.settlPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.tradeModeId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.groupMask = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.sectionId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.baseContractId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.tradePeriodAccess = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.highLimitPxWeekend = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lowLimitPxWeekend = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.clearingSettlPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.mdFeedTypesGroups = one] : one \in CheckedMdFeedTypesGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.underlyingsGroups = one] : one \in CheckedUnderlyingsGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.legsGroups = one] : one \in CheckedLegsGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.instrAttribGroups = one] : one \in CheckedInstrAttribGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityDesc = one] : one \in CheckedSecurityDesc }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.quotationList = one] : one \in CheckedQuotationList }

(***************************************************************************)
(* Trading Session Status Message: 48 bytes                                *)
(***************************************************************************)

TradingSessionStatusMessage ==
    [ tradSesOpenTime                           : Sample(8),
      tradSesCloseTime                          : Sample(8),
      tradingSessionId                          : Sample(1),
      exchangeTradingSessionIdInt32NullOptional : Sample(4),
      tradSesStatus                             : Sample(1),
      marketSegmentId                           : Sample(1),
      tradSesEvent                              : Sample(1),
      tradePeriodId                             : Sample(8),
      settlSessBegin                            : Sample(8),
      clrSessBegin                              : Sample(8) ]

EncodeTradingSessionStatusMessage(message) ==
    message.tradSesOpenTime
        \o message.tradSesCloseTime
        \o message.tradingSessionId
        \o message.exchangeTradingSessionIdInt32NullOptional
        \o message.tradSesStatus
        \o message.marketSegmentId
        \o message.tradSesEvent
        \o message.tradePeriodId
        \o message.settlSessBegin
        \o message.clrSessBegin

DecodeTradingSessionStatusMessage(bytes) ==
    LET tradSesOpenTime == ReadBytes(bytes, 8) IN IF ~tradSesOpenTime.ok THEN Fail ELSE
    LET tradSesCloseTime == ReadBytes(tradSesOpenTime.rest, 8) IN IF ~tradSesCloseTime.ok THEN Fail ELSE
    LET tradingSessionId == ReadBytes(tradSesCloseTime.rest, 1) IN IF ~tradingSessionId.ok THEN Fail ELSE
    LET exchangeTradingSessionIdInt32NullOptional == ReadBytes(tradingSessionId.rest, 4) IN IF ~exchangeTradingSessionIdInt32NullOptional.ok THEN Fail ELSE
    LET tradSesStatus == ReadBytes(exchangeTradingSessionIdInt32NullOptional.rest, 1) IN IF ~tradSesStatus.ok THEN Fail ELSE
    LET marketSegmentId == ReadBytes(tradSesStatus.rest, 1) IN IF ~marketSegmentId.ok THEN Fail ELSE
    LET tradSesEvent == ReadBytes(marketSegmentId.rest, 1) IN IF ~tradSesEvent.ok THEN Fail ELSE
    LET tradePeriodId == ReadBytes(tradSesEvent.rest, 8) IN IF ~tradePeriodId.ok THEN Fail ELSE
    LET settlSessBegin == ReadBytes(tradePeriodId.rest, 8) IN IF ~settlSessBegin.ok THEN Fail ELSE
    LET clrSessBegin == ReadBytes(settlSessBegin.rest, 8) IN IF ~clrSessBegin.ok THEN Fail ELSE
    Ok([ tradSesOpenTime                           |-> tradSesOpenTime.value,
         tradSesCloseTime                          |-> tradSesCloseTime.value,
         tradingSessionId                          |-> tradingSessionId.value,
         exchangeTradingSessionIdInt32NullOptional |-> exchangeTradingSessionIdInt32NullOptional.value,
         tradSesStatus                             |-> tradSesStatus.value,
         marketSegmentId                           |-> marketSegmentId.value,
         tradSesEvent                              |-> tradSesEvent.value,
         tradePeriodId                             |-> tradePeriodId.value,
         settlSessBegin                            |-> settlSessBegin.value,
         clrSessBegin                              |-> clrSessBegin.value ], clrSessBegin.rest)

ZeroTradingSessionStatusMessage ==
    [ tradSesOpenTime                           |-> [i \in 1 .. 8 |-> 0],
      tradSesCloseTime                          |-> [i \in 1 .. 8 |-> 0],
      tradingSessionId                          |-> [i \in 1 .. 1 |-> 0],
      exchangeTradingSessionIdInt32NullOptional |-> [i \in 1 .. 4 |-> 0],
      tradSesStatus                             |-> [i \in 1 .. 1 |-> 0],
      marketSegmentId                           |-> [i \in 1 .. 1 |-> 0],
      tradSesEvent                              |-> [i \in 1 .. 1 |-> 0],
      tradePeriodId                             |-> [i \in 1 .. 8 |-> 0],
      settlSessBegin                            |-> [i \in 1 .. 8 |-> 0],
      clrSessBegin                              |-> [i \in 1 .. 8 |-> 0] ]

(* Trading Session Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionStatusMessage ==
    { ZeroTradingSessionStatusMessage }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesOpenTime = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesCloseTime = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradingSessionId = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.exchangeTradingSessionIdInt32NullOptional = one] : one \in Sample(4) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.marketSegmentId = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradSesEvent = one] : one \in Sample(1) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradePeriodId = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.settlSessBegin = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.clrSessBegin = one] : one \in Sample(8) }

(***************************************************************************)
(* Underlying Symbol Text                                                  *)
(***************************************************************************)

UnderlyingSymbolText ==
    [ underlyingSymbolTextData : SampleBytes ]

EncodeUnderlyingSymbolText(message) ==
    EncodeUIntLE(Len(message.underlyingSymbolTextData), 2)
        \o message.underlyingSymbolTextData

DecodeUnderlyingSymbolText(bytes) ==
    LET underlyingSymbolTextLength == ReadUIntLE(bytes, 2) IN IF ~underlyingSymbolTextLength.ok THEN Fail ELSE
    LET underlyingSymbolTextData == ReadBytes(underlyingSymbolTextLength.rest, underlyingSymbolTextLength.value) IN IF ~underlyingSymbolTextData.ok THEN Fail ELSE
    Ok([ underlyingSymbolTextData |-> underlyingSymbolTextData.value ], underlyingSymbolTextData.rest)

ZeroUnderlyingSymbolText ==
    [ underlyingSymbolTextData |-> << >> ]

(* Underlying Symbol Text at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingSymbolText ==
    { ZeroUnderlyingSymbolText }
        \cup { [ZeroUnderlyingSymbolText EXCEPT !.underlyingSymbolTextData = one] : one \in SampleBytes }

(***************************************************************************)
(* Discrete Auction Underlyings Group                                      *)
(***************************************************************************)

DiscreteAuctionUnderlyingsGroup ==
    [ underlyingSymbolText : UnderlyingSymbolText ]

EncodeDiscreteAuctionUnderlyingsGroup(message) ==
    EncodeUnderlyingSymbolText(message.underlyingSymbolText)

DecodeDiscreteAuctionUnderlyingsGroup(bytes) ==
    LET underlyingSymbolText == DecodeUnderlyingSymbolText(bytes) IN IF ~underlyingSymbolText.ok THEN Fail ELSE
    Ok([ underlyingSymbolText |-> underlyingSymbolText.value ], underlyingSymbolText.rest)

ZeroDiscreteAuctionUnderlyingsGroup ==
    [ underlyingSymbolText |-> ZeroUnderlyingSymbolText ]

(* Discrete Auction Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedDiscreteAuctionUnderlyingsGroup ==
    { ZeroDiscreteAuctionUnderlyingsGroup }
        \cup { [ZeroDiscreteAuctionUnderlyingsGroup EXCEPT !.underlyingSymbolText = one] : one \in CheckedUnderlyingSymbolText }

(* A run of Discrete Auction Underlyings Group, written one after another *)
RECURSIVE EncodeDiscreteAuctionUnderlyingsGroupList(_)
EncodeDiscreteAuctionUnderlyingsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeDiscreteAuctionUnderlyingsGroup(Head(messages)) \o EncodeDiscreteAuctionUnderlyingsGroupList(Tail(messages))

(* As many Discrete Auction Underlyings Group as the field that counts them says *)
RECURSIVE ReadDiscreteAuctionUnderlyingsGroupList(_, _)
ReadDiscreteAuctionUnderlyingsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeDiscreteAuctionUnderlyingsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadDiscreteAuctionUnderlyingsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Discrete Auction Underlyings Group of each kind, for the lists that carry them *)
OneDiscreteAuctionUnderlyingsGroup == { ZeroDiscreteAuctionUnderlyingsGroup }

(***************************************************************************)
(* Discrete Auction Underlyings Groups                                     *)
(***************************************************************************)

DiscreteAuctionUnderlyingsGroups ==
    [ blockLength                     : Sample(2),
      discreteAuctionUnderlyingsGroup : SampleLists(OneDiscreteAuctionUnderlyingsGroup) ]

EncodeDiscreteAuctionUnderlyingsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.discreteAuctionUnderlyingsGroup), 1)
        \o EncodeDiscreteAuctionUnderlyingsGroupList(message.discreteAuctionUnderlyingsGroup)

DecodeDiscreteAuctionUnderlyingsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroupUint8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroupUint8.ok THEN Fail ELSE
    LET discreteAuctionUnderlyingsGroup == ReadDiscreteAuctionUnderlyingsGroupList(numInGroupUint8.rest, numInGroupUint8.value) IN IF ~discreteAuctionUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength                     |-> blockLength.value,
         discreteAuctionUnderlyingsGroup |-> discreteAuctionUnderlyingsGroup.value ], discreteAuctionUnderlyingsGroup.rest)

ZeroDiscreteAuctionUnderlyingsGroups ==
    [ blockLength                     |-> [i \in 1 .. 2 |-> 0],
      discreteAuctionUnderlyingsGroup |-> << >> ]

(* Discrete Auction Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedDiscreteAuctionUnderlyingsGroups ==
    { ZeroDiscreteAuctionUnderlyingsGroups }
        \cup { [ZeroDiscreteAuctionUnderlyingsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroDiscreteAuctionUnderlyingsGroups EXCEPT !.discreteAuctionUnderlyingsGroup = one] : one \in SampleLists(OneDiscreteAuctionUnderlyingsGroup) }

(***************************************************************************)
(* Discrete Auction Message                                                *)
(***************************************************************************)

DiscreteAuctionMessage ==
    [ tradSesOpenTime                  : Sample(8),
      tradSesCloseTimeFrom             : Sample(8),
      tradSesCloseTimeTill             : Sample(8),
      auctionId                        : Sample(8),
      exchangeTradingSessionIdInt32    : Sample(4),
      eventIdOpen                      : Sample(4),
      eventIdClose                     : Sample(4),
      tradePeriodId                    : Sample(8),
      discreteAuctionUnderlyingsGroups : DiscreteAuctionUnderlyingsGroups ]

EncodeDiscreteAuctionMessage(message) ==
    message.tradSesOpenTime
        \o message.tradSesCloseTimeFrom
        \o message.tradSesCloseTimeTill
        \o message.auctionId
        \o message.exchangeTradingSessionIdInt32
        \o message.eventIdOpen
        \o message.eventIdClose
        \o message.tradePeriodId
        \o EncodeDiscreteAuctionUnderlyingsGroups(message.discreteAuctionUnderlyingsGroups)

DecodeDiscreteAuctionMessage(bytes) ==
    LET tradSesOpenTime == ReadBytes(bytes, 8) IN IF ~tradSesOpenTime.ok THEN Fail ELSE
    LET tradSesCloseTimeFrom == ReadBytes(tradSesOpenTime.rest, 8) IN IF ~tradSesCloseTimeFrom.ok THEN Fail ELSE
    LET tradSesCloseTimeTill == ReadBytes(tradSesCloseTimeFrom.rest, 8) IN IF ~tradSesCloseTimeTill.ok THEN Fail ELSE
    LET auctionId == ReadBytes(tradSesCloseTimeTill.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET exchangeTradingSessionIdInt32 == ReadBytes(auctionId.rest, 4) IN IF ~exchangeTradingSessionIdInt32.ok THEN Fail ELSE
    LET eventIdOpen == ReadBytes(exchangeTradingSessionIdInt32.rest, 4) IN IF ~eventIdOpen.ok THEN Fail ELSE
    LET eventIdClose == ReadBytes(eventIdOpen.rest, 4) IN IF ~eventIdClose.ok THEN Fail ELSE
    LET tradePeriodId == ReadBytes(eventIdClose.rest, 8) IN IF ~tradePeriodId.ok THEN Fail ELSE
    LET discreteAuctionUnderlyingsGroups == DecodeDiscreteAuctionUnderlyingsGroups(tradePeriodId.rest) IN IF ~discreteAuctionUnderlyingsGroups.ok THEN Fail ELSE
    Ok([ tradSesOpenTime                  |-> tradSesOpenTime.value,
         tradSesCloseTimeFrom             |-> tradSesCloseTimeFrom.value,
         tradSesCloseTimeTill             |-> tradSesCloseTimeTill.value,
         auctionId                        |-> auctionId.value,
         exchangeTradingSessionIdInt32    |-> exchangeTradingSessionIdInt32.value,
         eventIdOpen                      |-> eventIdOpen.value,
         eventIdClose                     |-> eventIdClose.value,
         tradePeriodId                    |-> tradePeriodId.value,
         discreteAuctionUnderlyingsGroups |-> discreteAuctionUnderlyingsGroups.value ], discreteAuctionUnderlyingsGroups.rest)

ZeroDiscreteAuctionMessage ==
    [ tradSesOpenTime                  |-> [i \in 1 .. 8 |-> 0],
      tradSesCloseTimeFrom             |-> [i \in 1 .. 8 |-> 0],
      tradSesCloseTimeTill             |-> [i \in 1 .. 8 |-> 0],
      auctionId                        |-> [i \in 1 .. 8 |-> 0],
      exchangeTradingSessionIdInt32    |-> [i \in 1 .. 4 |-> 0],
      eventIdOpen                      |-> [i \in 1 .. 4 |-> 0],
      eventIdClose                     |-> [i \in 1 .. 4 |-> 0],
      tradePeriodId                    |-> [i \in 1 .. 8 |-> 0],
      discreteAuctionUnderlyingsGroups |-> ZeroDiscreteAuctionUnderlyingsGroups ]

(* Discrete Auction Message at zero, then each field in turn at the values it is checked at *)
CheckedDiscreteAuctionMessage ==
    { ZeroDiscreteAuctionMessage }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.tradSesOpenTime = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.tradSesCloseTimeFrom = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.tradSesCloseTimeTill = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.exchangeTradingSessionIdInt32 = one] : one \in Sample(4) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.eventIdOpen = one] : one \in Sample(4) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.eventIdClose = one] : one \in Sample(4) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.tradePeriodId = one] : one \in Sample(8) }
        \cup { [ZeroDiscreteAuctionMessage EXCEPT !.discreteAuctionUnderlyingsGroups = one] : one \in CheckedDiscreteAuctionUnderlyingsGroups }

(***************************************************************************)
(* Security Group Status Message: 38 bytes                                 *)
(***************************************************************************)

SecurityGroupStatusMessage ==
    [ securityGroupId        : Sample(8),
      haltType               : Sample(1),
      tradeModeMask          : Sample(4),
      groupMaskOptional      : Sample(8),
      sectionIdOptional      : Sample(4),
      baseContractIdOptional : Sample(4),
      securityTradingStatus  : Sample(1),
      statusChangeTime       : Sample(8) ]

EncodeSecurityGroupStatusMessage(message) ==
    message.securityGroupId
        \o message.haltType
        \o message.tradeModeMask
        \o message.groupMaskOptional
        \o message.sectionIdOptional
        \o message.baseContractIdOptional
        \o message.securityTradingStatus
        \o message.statusChangeTime

DecodeSecurityGroupStatusMessage(bytes) ==
    LET securityGroupId == ReadBytes(bytes, 8) IN IF ~securityGroupId.ok THEN Fail ELSE
    LET haltType == ReadBytes(securityGroupId.rest, 1) IN IF ~haltType.ok THEN Fail ELSE
    LET tradeModeMask == ReadBytes(haltType.rest, 4) IN IF ~tradeModeMask.ok THEN Fail ELSE
    LET groupMaskOptional == ReadBytes(tradeModeMask.rest, 8) IN IF ~groupMaskOptional.ok THEN Fail ELSE
    LET sectionIdOptional == ReadBytes(groupMaskOptional.rest, 4) IN IF ~sectionIdOptional.ok THEN Fail ELSE
    LET baseContractIdOptional == ReadBytes(sectionIdOptional.rest, 4) IN IF ~baseContractIdOptional.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(baseContractIdOptional.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET statusChangeTime == ReadBytes(securityTradingStatus.rest, 8) IN IF ~statusChangeTime.ok THEN Fail ELSE
    Ok([ securityGroupId        |-> securityGroupId.value,
         haltType               |-> haltType.value,
         tradeModeMask          |-> tradeModeMask.value,
         groupMaskOptional      |-> groupMaskOptional.value,
         sectionIdOptional      |-> sectionIdOptional.value,
         baseContractIdOptional |-> baseContractIdOptional.value,
         securityTradingStatus  |-> securityTradingStatus.value,
         statusChangeTime       |-> statusChangeTime.value ], statusChangeTime.rest)

ZeroSecurityGroupStatusMessage ==
    [ securityGroupId        |-> [i \in 1 .. 8 |-> 0],
      haltType               |-> [i \in 1 .. 1 |-> 0],
      tradeModeMask          |-> [i \in 1 .. 4 |-> 0],
      groupMaskOptional      |-> [i \in 1 .. 8 |-> 0],
      sectionIdOptional      |-> [i \in 1 .. 4 |-> 0],
      baseContractIdOptional |-> [i \in 1 .. 4 |-> 0],
      securityTradingStatus  |-> [i \in 1 .. 1 |-> 0],
      statusChangeTime       |-> [i \in 1 .. 8 |-> 0] ]

(* Security Group Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityGroupStatusMessage ==
    { ZeroSecurityGroupStatusMessage }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.securityGroupId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.haltType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.tradeModeMask = one] : one \in Sample(4) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.groupMaskOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.sectionIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.baseContractIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityGroupStatusMessage EXCEPT !.statusChangeTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

HeartbeatMessageCode == 1  \* 0x01
SequenceResetMessageCode == 2  \* 0x02
SecurityDefinitionMessageCode == 27  \* 0x1b
TradingSessionStatusMessageCode == 26  \* 0x1a
DiscreteAuctionMessageCode == 24  \* 0x18
SecurityGroupStatusMessageCode == 22  \* 0x16

Payload ==
    [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {SequenceResetMessageCode}, body : SequenceResetMessage ]
        \cup [ tag : {SecurityDefinitionMessageCode}, body : SecurityDefinitionMessage ]
        \cup [ tag : {TradingSessionStatusMessageCode}, body : TradingSessionStatusMessage ]
        \cup [ tag : {DiscreteAuctionMessageCode}, body : DiscreteAuctionMessage ]
        \cup [ tag : {SecurityGroupStatusMessageCode}, body : SecurityGroupStatusMessage ]

EncodePayload(message) ==
    CASE message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = SequenceResetMessageCode -> EncodeSequenceResetMessage(message.body)
      [] message.tag = SecurityDefinitionMessageCode -> EncodeSecurityDefinitionMessage(message.body)
      [] message.tag = TradingSessionStatusMessageCode -> EncodeTradingSessionStatusMessage(message.body)
      [] message.tag = DiscreteAuctionMessageCode -> EncodeDiscreteAuctionMessage(message.body)
      [] message.tag = SecurityGroupStatusMessageCode -> EncodeSecurityGroupStatusMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = SequenceResetMessageCode -> DecodeSequenceResetMessage(bytes)
              [] tag = SecurityDefinitionMessageCode -> DecodeSecurityDefinitionMessage(bytes)
              [] tag = TradingSessionStatusMessageCode -> DecodeTradingSessionStatusMessage(bytes)
              [] tag = DiscreteAuctionMessageCode -> DecodeDiscreteAuctionMessage(bytes)
              [] tag = SecurityGroupStatusMessageCode -> DecodeSecurityGroupStatusMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> SequenceResetMessageCode, body |-> one] : one \in CheckedSequenceResetMessage }
        \cup { [tag |-> SecurityDefinitionMessageCode, body |-> one] : one \in CheckedSecurityDefinitionMessage }
        \cup { [tag |-> TradingSessionStatusMessageCode, body |-> one] : one \in CheckedTradingSessionStatusMessage }
        \cup { [tag |-> DiscreteAuctionMessageCode, body |-> one] : one \in CheckedDiscreteAuctionMessage }
        \cup { [tag |-> SecurityGroupStatusMessageCode, body |-> one] : one \in CheckedSecurityGroupStatusMessage }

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
      [ZeroMessage EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> ZeroSecurityDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingSessionStatusMessageCode, body |-> ZeroTradingSessionStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DiscreteAuctionMessageCode, body |-> ZeroDiscreteAuctionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityGroupStatusMessageCode, body |-> ZeroSecurityGroupStatusMessage]] }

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

(* Every Sequence Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceResetMessage ==
    \A message \in CheckedSequenceResetMessage :
        LET read == DecodeSequenceResetMessage(EncodeSequenceResetMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Feed Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMdFeedTypesGroup ==
    \A message \in CheckedMdFeedTypesGroup :
        LET read == DecodeMdFeedTypesGroup(EncodeMdFeedTypesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Feed Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMdFeedTypesGroups ==
    \A message \in CheckedMdFeedTypesGroups :
        LET read == DecodeMdFeedTypesGroups(EncodeMdFeedTypesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingsGroup ==
    \A message \in CheckedUnderlyingsGroup :
        LET read == DecodeUnderlyingsGroup(EncodeUnderlyingsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingsGroups ==
    \A message \in CheckedUnderlyingsGroups :
        LET read == DecodeUnderlyingsGroups(EncodeUnderlyingsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroup ==
    \A message \in CheckedLegsGroup :
        LET read == DecodeLegsGroup(EncodeLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLegsGroups ==
    \A message \in CheckedLegsGroups :
        LET read == DecodeLegsGroups(EncodeLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instr Attrib Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrAttribGroup ==
    \A message \in CheckedInstrAttribGroup :
        LET read == DecodeInstrAttribGroup(EncodeInstrAttribGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instr Attrib Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrAttribGroups ==
    \A message \in CheckedInstrAttribGroups :
        LET read == DecodeInstrAttribGroups(EncodeInstrAttribGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup ==
    \A message \in CheckedEventsGroup :
        LET read == DecodeEventsGroup(EncodeEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups ==
    \A message \in CheckedEventsGroups :
        LET read == DecodeEventsGroups(EncodeEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Desc decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDesc ==
    \A message \in CheckedSecurityDesc :
        LET read == DecodeSecurityDesc(EncodeSecurityDesc(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quotation List decodes back to what was encoded, and leaves nothing over *)
RoundTripQuotationList ==
    \A message \in CheckedQuotationList :
        LET read == DecodeQuotationList(EncodeQuotationList(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionMessage ==
    \A message \in CheckedSecurityDefinitionMessage :
        LET read == DecodeSecurityDefinitionMessage(EncodeSecurityDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Session Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingSessionStatusMessage ==
    \A message \in CheckedTradingSessionStatusMessage :
        LET read == DecodeTradingSessionStatusMessage(EncodeTradingSessionStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Symbol Text decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingSymbolText ==
    \A message \in CheckedUnderlyingSymbolText :
        LET read == DecodeUnderlyingSymbolText(EncodeUnderlyingSymbolText(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discrete Auction Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscreteAuctionUnderlyingsGroup ==
    \A message \in CheckedDiscreteAuctionUnderlyingsGroup :
        LET read == DecodeDiscreteAuctionUnderlyingsGroup(EncodeDiscreteAuctionUnderlyingsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discrete Auction Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscreteAuctionUnderlyingsGroups ==
    \A message \in CheckedDiscreteAuctionUnderlyingsGroups :
        LET read == DecodeDiscreteAuctionUnderlyingsGroups(EncodeDiscreteAuctionUnderlyingsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Discrete Auction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDiscreteAuctionMessage ==
    \A message \in CheckedDiscreteAuctionMessage :
        LET read == DecodeDiscreteAuctionMessage(EncodeDiscreteAuctionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Group Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityGroupStatusMessage ==
    \A message \in CheckedSecurityGroupStatusMessage :
        LET read == DecodeSecurityGroupStatusMessage(EncodeSecurityGroupStatusMessage(message))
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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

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

(* Sequence Reset Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceResetMessage ==
    << [ value |-> [ newSeqNo |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Sequence Reset Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceResetMessage ==
    \A at \in DOMAIN LaidSequenceResetMessage :
        LET laid == LaidSequenceResetMessage[at]
            read == DecodeSequenceResetMessage(laid.sent)
        IN  /\ EncodeSequenceResetMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Feed Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMdFeedTypesGroup ==
    << [ value |-> [ mdFeedType  |-> Placed(1, 25),
                     marketDepth |-> Placed(26, 4),
                     mdBookType  |-> Placed(30, 4) ],
         sent  |-> Placed(1, 33) ] >>

(* Md Feed Types Group writes every byte where the model places it, and reads it from there *)
LayoutMdFeedTypesGroup ==
    \A at \in DOMAIN LaidMdFeedTypesGroup :
        LET laid == LaidMdFeedTypesGroup[at]
            read == DecodeMdFeedTypesGroup(laid.sent)
        IN  /\ EncodeMdFeedTypesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Feed Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMdFeedTypesGroups ==
    << [ value |-> [ blockLength      |-> Placed(1, 2),
                     mdFeedTypesGroup |-> <<LaidMdFeedTypesGroup[1].value, LaidMdFeedTypesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidMdFeedTypesGroup[1].sent \o LaidMdFeedTypesGroup[1].sent ] >>

(* Md Feed Types Groups writes every byte where the model places it, and reads it from there *)
LayoutMdFeedTypesGroups ==
    \A at \in DOMAIN LaidMdFeedTypesGroups :
        LET laid == LaidMdFeedTypesGroups[at]
            read == DecodeMdFeedTypesGroups(laid.sent)
        IN  /\ EncodeMdFeedTypesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingsGroup ==
    << [ value |-> [ underlyingSymbol     |-> Placed(1, 25),
                     underlyingBoard      |-> Placed(26, 4),
                     underlyingSecurityId |-> Placed(30, 4),
                     underlyingFutureId   |-> Placed(34, 4) ],
         sent  |-> Placed(1, 37) ] >>

(* Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingsGroup ==
    \A at \in DOMAIN LaidUnderlyingsGroup :
        LET laid == LaidUnderlyingsGroup[at]
            read == DecodeUnderlyingsGroup(laid.sent)
        IN  /\ EncodeUnderlyingsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingsGroups ==
    << [ value |-> [ blockLength      |-> Placed(1, 2),
                     underlyingsGroup |-> <<LaidUnderlyingsGroup[1].value, LaidUnderlyingsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidUnderlyingsGroup[1].sent \o LaidUnderlyingsGroup[1].sent ] >>

(* Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingsGroups ==
    \A at \in DOMAIN LaidUnderlyingsGroups :
        LET laid == LaidUnderlyingsGroups[at]
            read == DecodeUnderlyingsGroups(laid.sent)
        IN  /\ EncodeUnderlyingsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroup ==
    << [ value |-> [ legSymbol     |-> Placed(1, 25),
                     legSecurityId |-> Placed(26, 4),
                     legRatioQty   |-> Placed(30, 4) ],
         sent  |-> Placed(1, 33) ] >>

(* Legs Group writes every byte where the model places it, and reads it from there *)
LayoutLegsGroup ==
    \A at \in DOMAIN LaidLegsGroup :
        LET laid == LaidLegsGroup[at]
            read == DecodeLegsGroup(laid.sent)
        IN  /\ EncodeLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLegsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     legsGroup   |-> <<LaidLegsGroup[1].value, LaidLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidLegsGroup[1].sent \o LaidLegsGroup[1].sent ] >>

(* Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutLegsGroups ==
    \A at \in DOMAIN LaidLegsGroups :
        LET laid == LaidLegsGroups[at]
            read == DecodeLegsGroups(laid.sent)
        IN  /\ EncodeLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instr Attrib Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrAttribGroup ==
    << [ value |-> [ instrAttribType  |-> Placed(1, 4),
                     instrAttribValue |-> Placed(5, 31) ],
         sent  |-> Placed(1, 35) ] >>

(* Instr Attrib Group writes every byte where the model places it, and reads it from there *)
LayoutInstrAttribGroup ==
    \A at \in DOMAIN LaidInstrAttribGroup :
        LET laid == LaidInstrAttribGroup[at]
            read == DecodeInstrAttribGroup(laid.sent)
        IN  /\ EncodeInstrAttribGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instr Attrib Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrAttribGroups ==
    << [ value |-> [ blockLength      |-> Placed(1, 2),
                     instrAttribGroup |-> <<LaidInstrAttribGroup[1].value, LaidInstrAttribGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidInstrAttribGroup[1].sent \o LaidInstrAttribGroup[1].sent ] >>

(* Instr Attrib Groups writes every byte where the model places it, and reads it from there *)
LayoutInstrAttribGroups ==
    \A at \in DOMAIN LaidInstrAttribGroups :
        LET laid == LaidInstrAttribGroups[at]
            read == DecodeInstrAttribGroups(laid.sent)
        IN  /\ EncodeInstrAttribGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup ==
    << [ value |-> [ eventType |-> Placed(1, 4),
                     eventDate |-> Placed(5, 4),
                     eventTime |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup ==
    \A at \in DOMAIN LaidEventsGroup :
        LET laid == LaidEventsGroup[at]
            read == DecodeEventsGroup(laid.sent)
        IN  /\ EncodeEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup[1].value, LaidEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup[1].sent \o LaidEventsGroup[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups ==
    \A at \in DOMAIN LaidEventsGroups :
        LET laid == LaidEventsGroups[at]
            read == DecodeEventsGroups(laid.sent)
        IN  /\ EncodeEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Desc laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDesc ==
    << [ value |-> [ securityDescData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Security Desc writes every byte where the model places it, and reads it from there *)
LayoutSecurityDesc ==
    \A at \in DOMAIN LaidSecurityDesc :
        LET laid == LaidSecurityDesc[at]
            read == DecodeSecurityDesc(laid.sent)
        IN  /\ EncodeSecurityDesc(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quotation List laid out: what each field holds, and the bytes the model sends it as *)
LaidQuotationList ==
    << [ value |-> [ quotationListData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Quotation List writes every byte where the model places it, and reads it from there *)
LayoutQuotationList ==
    \A at \in DOMAIN LaidQuotationList :
        LET laid == LaidQuotationList[at]
            read == DecodeQuotationList(laid.sent)
        IN  /\ EncodeQuotationList(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionMessage ==
    LET first ==
            [ totNumReports                             |-> Placed(1, 4),
              symbol                                    |-> Placed(5, 25),
              securityId                                |-> Placed(30, 4),
              securityAltId                             |-> Placed(34, 25),
              securityAltIdSource                       |-> Placed(59, 1),
              securityType                              |-> Placed(60, 4),
              cfiCode                                   |-> Placed(64, 6),
              strikePrice                               |-> Placed(70, 8),
              contractMultiplier                        |-> Placed(78, 4),
              securityTradingStatus                     |-> Placed(82, 1),
              currency                                  |-> Placed(83, 3),
              marketSegmentId                           |-> Placed(86, 1),
              tradingSessionId                          |-> Placed(87, 1),
              exchangeTradingSessionIdInt32NullOptional |-> Placed(88, 4),
              volatility                                |-> Placed(92, 8),
              highLimitPx                               |-> Placed(100, 8),
              lowLimitPx                                |-> Placed(108, 8),
              minPriceIncrement                         |-> Placed(116, 8),
              minPriceIncrementAmount                   |-> Placed(124, 8),
              initialMarginOnBuy                        |-> Placed(132, 8),
              initialMarginOnSell                       |-> Placed(140, 8),
              initialMarginSyntetic                     |-> Placed(148, 8),
              theorPrice                                |-> Placed(156, 8),
              theorPriceLimit                           |-> Placed(164, 8),
              underlyingQty                             |-> Placed(172, 8),
              underlyingCurrency                        |-> Placed(180, 3),
              flags                                     |-> Placed(183, 8),
              minPriceIncrementAmountCurr               |-> Placed(191, 8),
              settlPriceOpen                            |-> Placed(199, 8),
              valuationMethod                           |-> Placed(207, 4),
              riskFreeRate                              |-> Placed(211, 8),
              fixedSpotDiscount                         |-> Placed(219, 8),
              projectedSpotDiscount                     |-> Placed(227, 8),
              settlCurrency                             |-> Placed(235, 3),
              negativePrices                            |-> Placed(238, 1),
              derivativeContractMultiplier              |-> Placed(239, 4),
              interestRateRiskUp                        |-> Placed(243, 8),
              interestRateRiskDown                      |-> Placed(251, 8),
              riskFreeRate2                             |-> Placed(259, 8),
              interestRate2RiskUp                       |-> Placed(267, 8),
              interestRate2RiskDown                     |-> Placed(275, 8),
              settlPrice                                |-> Placed(283, 8),
              tradeModeId                               |-> Placed(291, 4),
              groupMask                                 |-> Placed(295, 8),
              sectionId                                 |-> Placed(303, 4),
              baseContractId                            |-> Placed(307, 4),
              tradePeriodAccess                         |-> Placed(311, 8),
              highLimitPxWeekend                        |-> Placed(319, 8),
              lowLimitPxWeekend                         |-> Placed(327, 8),
              clearingSettlPrice                        |-> Placed(335, 8),
              mdFeedTypesGroups                         |-> LaidMdFeedTypesGroups[1].value,
              underlyingsGroups                         |-> LaidUnderlyingsGroups[1].value,
              legsGroups                                |-> LaidLegsGroups[1].value,
              instrAttribGroups                         |-> LaidInstrAttribGroups[1].value,
              eventsGroups                              |-> LaidEventsGroups[1].value,
              securityDesc                              |-> LaidSecurityDesc[1].value,
              quotationList                             |-> LaidQuotationList[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 342) \o LaidMdFeedTypesGroups[1].sent \o LaidUnderlyingsGroups[1].sent \o LaidLegsGroups[1].sent \o LaidInstrAttribGroups[1].sent \o LaidEventsGroups[1].sent \o LaidSecurityDesc[1].sent \o LaidQuotationList[1].sent ],
       [ value |-> [first EXCEPT !.totNumReports = Paged(1, 4), !.symbol = Paged(5, 25), !.securityId = Paged(30, 4), !.securityAltId = Paged(34, 25), !.securityAltIdSource = Paged(59, 1), !.securityType = Paged(60, 4), !.cfiCode = Paged(64, 6), !.strikePrice = Paged(70, 8), !.contractMultiplier = Paged(78, 4), !.securityTradingStatus = Paged(82, 1), !.currency = Paged(83, 3), !.marketSegmentId = Paged(86, 1), !.tradingSessionId = Paged(87, 1), !.exchangeTradingSessionIdInt32NullOptional = Paged(88, 4), !.volatility = Paged(92, 8), !.highLimitPx = Paged(100, 8), !.lowLimitPx = Paged(108, 8), !.minPriceIncrement = Paged(116, 8), !.minPriceIncrementAmount = Paged(124, 8), !.initialMarginOnBuy = Paged(132, 8), !.initialMarginOnSell = Paged(140, 8), !.initialMarginSyntetic = Paged(148, 8), !.theorPrice = Paged(156, 8), !.theorPriceLimit = Paged(164, 8), !.underlyingQty = Paged(172, 8), !.underlyingCurrency = Paged(180, 3), !.flags = Paged(183, 8), !.minPriceIncrementAmountCurr = Paged(191, 8), !.settlPriceOpen = Paged(199, 8), !.valuationMethod = Paged(207, 4), !.riskFreeRate = Paged(211, 8), !.fixedSpotDiscount = Paged(219, 8), !.projectedSpotDiscount = Paged(227, 8), !.settlCurrency = Paged(235, 3), !.negativePrices = Paged(238, 1), !.derivativeContractMultiplier = Paged(239, 4), !.interestRateRiskUp = Paged(243, 8), !.interestRateRiskDown = Paged(251, 8), !.riskFreeRate2 = Paged(259, 8), !.interestRate2RiskUp = Paged(267, 8), !.interestRate2RiskDown = Paged(275, 8), !.settlPrice = Paged(283, 8), !.tradeModeId = Paged(291, 4), !.groupMask = Paged(295, 8), !.sectionId = Paged(303, 4), !.baseContractId = Paged(307, 4), !.tradePeriodAccess = Paged(311, 8), !.highLimitPxWeekend = Paged(319, 8), !.lowLimitPxWeekend = Paged(327, 8), !.clearingSettlPrice = Paged(335, 8)],
         sent  |-> Paged(1, 342) \o LaidMdFeedTypesGroups[1].sent \o LaidUnderlyingsGroups[1].sent \o LaidLegsGroups[1].sent \o LaidInstrAttribGroups[1].sent \o LaidEventsGroups[1].sent \o LaidSecurityDesc[1].sent \o LaidQuotationList[1].sent ] >>

(* Security Definition Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionMessage :
        LET laid == LaidSecurityDefinitionMessage[at]
            read == DecodeSecurityDefinitionMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionStatusMessage ==
    << [ value |-> [ tradSesOpenTime                           |-> Placed(1, 8),
                     tradSesCloseTime                          |-> Placed(9, 8),
                     tradingSessionId                          |-> Placed(17, 1),
                     exchangeTradingSessionIdInt32NullOptional |-> Placed(18, 4),
                     tradSesStatus                             |-> Placed(22, 1),
                     marketSegmentId                           |-> Placed(23, 1),
                     tradSesEvent                              |-> Placed(24, 1),
                     tradePeriodId                             |-> Placed(25, 8),
                     settlSessBegin                            |-> Placed(33, 8),
                     clrSessBegin                              |-> Placed(41, 8) ],
         sent  |-> Placed(1, 48) ] >>

(* Trading Session Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionStatusMessage ==
    \A at \in DOMAIN LaidTradingSessionStatusMessage :
        LET laid == LaidTradingSessionStatusMessage[at]
            read == DecodeTradingSessionStatusMessage(laid.sent)
        IN  /\ EncodeTradingSessionStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Symbol Text laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingSymbolText ==
    << [ value |-> [ underlyingSymbolTextData |-> Placed(3, 3) ],
         sent  |-> <<3, 0>> \o Placed(3, 3) ] >>

(* Underlying Symbol Text writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingSymbolText ==
    \A at \in DOMAIN LaidUnderlyingSymbolText :
        LET laid == LaidUnderlyingSymbolText[at]
            read == DecodeUnderlyingSymbolText(laid.sent)
        IN  /\ EncodeUnderlyingSymbolText(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discrete Auction Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscreteAuctionUnderlyingsGroup ==
    << [ value |-> [ underlyingSymbolText |-> LaidUnderlyingSymbolText[1].value ],
         sent  |-> LaidUnderlyingSymbolText[1].sent ] >>

(* Discrete Auction Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutDiscreteAuctionUnderlyingsGroup ==
    \A at \in DOMAIN LaidDiscreteAuctionUnderlyingsGroup :
        LET laid == LaidDiscreteAuctionUnderlyingsGroup[at]
            read == DecodeDiscreteAuctionUnderlyingsGroup(laid.sent)
        IN  /\ EncodeDiscreteAuctionUnderlyingsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discrete Auction Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscreteAuctionUnderlyingsGroups ==
    << [ value |-> [ blockLength                     |-> Placed(1, 2),
                     discreteAuctionUnderlyingsGroup |-> <<LaidDiscreteAuctionUnderlyingsGroup[1].value, LaidDiscreteAuctionUnderlyingsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidDiscreteAuctionUnderlyingsGroup[1].sent \o LaidDiscreteAuctionUnderlyingsGroup[1].sent ] >>

(* Discrete Auction Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutDiscreteAuctionUnderlyingsGroups ==
    \A at \in DOMAIN LaidDiscreteAuctionUnderlyingsGroups :
        LET laid == LaidDiscreteAuctionUnderlyingsGroups[at]
            read == DecodeDiscreteAuctionUnderlyingsGroups(laid.sent)
        IN  /\ EncodeDiscreteAuctionUnderlyingsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Discrete Auction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDiscreteAuctionMessage ==
    << [ value |-> [ tradSesOpenTime                  |-> Placed(1, 8),
                     tradSesCloseTimeFrom             |-> Placed(9, 8),
                     tradSesCloseTimeTill             |-> Placed(17, 8),
                     auctionId                        |-> Placed(25, 8),
                     exchangeTradingSessionIdInt32    |-> Placed(33, 4),
                     eventIdOpen                      |-> Placed(37, 4),
                     eventIdClose                     |-> Placed(41, 4),
                     tradePeriodId                    |-> Placed(45, 8),
                     discreteAuctionUnderlyingsGroups |-> LaidDiscreteAuctionUnderlyingsGroups[1].value ],
         sent  |-> Placed(1, 52) \o LaidDiscreteAuctionUnderlyingsGroups[1].sent ] >>

(* Discrete Auction Message writes every byte where the model places it, and reads it from there *)
LayoutDiscreteAuctionMessage ==
    \A at \in DOMAIN LaidDiscreteAuctionMessage :
        LET laid == LaidDiscreteAuctionMessage[at]
            read == DecodeDiscreteAuctionMessage(laid.sent)
        IN  /\ EncodeDiscreteAuctionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Group Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityGroupStatusMessage ==
    << [ value |-> [ securityGroupId        |-> Placed(1, 8),
                     haltType               |-> Placed(9, 1),
                     tradeModeMask          |-> Placed(10, 4),
                     groupMaskOptional      |-> Placed(14, 8),
                     sectionIdOptional      |-> Placed(22, 4),
                     baseContractIdOptional |-> Placed(26, 4),
                     securityTradingStatus  |-> Placed(30, 1),
                     statusChangeTime       |-> Placed(31, 8) ],
         sent  |-> Placed(1, 38) ] >>

(* Security Group Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityGroupStatusMessage ==
    \A at \in DOMAIN LaidSecurityGroupStatusMessage :
        LET laid == LaidSecurityGroupStatusMessage[at]
            read == DecodeSecurityGroupStatusMessage(laid.sent)
        IN  /\ EncodeSecurityGroupStatusMessage(laid.value) = laid.sent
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
       [ value |-> [first EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> LaidSequenceResetMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o Placed(5, 4) \o LaidSequenceResetMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> LaidSecurityDefinitionMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<27, 0>> \o Placed(5, 4) \o LaidSecurityDefinitionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradingSessionStatusMessageCode, body |-> LaidTradingSessionStatusMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<26, 0>> \o Placed(5, 4) \o LaidTradingSessionStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DiscreteAuctionMessageCode, body |-> LaidDiscreteAuctionMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<24, 0>> \o Placed(5, 4) \o LaidDiscreteAuctionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityGroupStatusMessageCode, body |-> LaidSecurityGroupStatusMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<22, 0>> \o Placed(5, 4) \o LaidSecurityGroupStatusMessage[1].sent ] >>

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

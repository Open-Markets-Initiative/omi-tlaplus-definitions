-------------------- MODULE OkxDigital_MarketData_v1_0 ---------------------
(***************************************************************************)
(* OKX Market Data v1.0                                                    *)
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
(* Bbo Tbt Channel Event Message: 74 bytes                                 *)
(***************************************************************************)

BboTbtChannelEventMessage ==
    [ instIdCode    : Sample(8),
      tsUs          : Sample(8),
      outTime       : Sample(8),
      seqId         : Sample(8),
      askPxMantissa : Sample(8),
      askSzMantissa : Sample(8),
      bidPxMantissa : Sample(8),
      bidSzMantissa : Sample(8),
      askOrdCount   : Sample(4),
      bidOrdCount   : Sample(4),
      pxExponent    : Sample(1),
      szExponent    : Sample(1) ]

EncodeBboTbtChannelEventMessage(message) ==
    message.instIdCode
        \o message.tsUs
        \o message.outTime
        \o message.seqId
        \o message.askPxMantissa
        \o message.askSzMantissa
        \o message.bidPxMantissa
        \o message.bidSzMantissa
        \o message.askOrdCount
        \o message.bidOrdCount
        \o message.pxExponent
        \o message.szExponent

DecodeBboTbtChannelEventMessage(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsUs == ReadBytes(instIdCode.rest, 8) IN IF ~tsUs.ok THEN Fail ELSE
    LET outTime == ReadBytes(tsUs.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    LET seqId == ReadBytes(outTime.rest, 8) IN IF ~seqId.ok THEN Fail ELSE
    LET askPxMantissa == ReadBytes(seqId.rest, 8) IN IF ~askPxMantissa.ok THEN Fail ELSE
    LET askSzMantissa == ReadBytes(askPxMantissa.rest, 8) IN IF ~askSzMantissa.ok THEN Fail ELSE
    LET bidPxMantissa == ReadBytes(askSzMantissa.rest, 8) IN IF ~bidPxMantissa.ok THEN Fail ELSE
    LET bidSzMantissa == ReadBytes(bidPxMantissa.rest, 8) IN IF ~bidSzMantissa.ok THEN Fail ELSE
    LET askOrdCount == ReadBytes(bidSzMantissa.rest, 4) IN IF ~askOrdCount.ok THEN Fail ELSE
    LET bidOrdCount == ReadBytes(askOrdCount.rest, 4) IN IF ~bidOrdCount.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(bidOrdCount.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET szExponent == ReadBytes(pxExponent.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    Ok([ instIdCode    |-> instIdCode.value,
         tsUs          |-> tsUs.value,
         outTime       |-> outTime.value,
         seqId         |-> seqId.value,
         askPxMantissa |-> askPxMantissa.value,
         askSzMantissa |-> askSzMantissa.value,
         bidPxMantissa |-> bidPxMantissa.value,
         bidSzMantissa |-> bidSzMantissa.value,
         askOrdCount   |-> askOrdCount.value,
         bidOrdCount   |-> bidOrdCount.value,
         pxExponent    |-> pxExponent.value,
         szExponent    |-> szExponent.value ], szExponent.rest)

ZeroBboTbtChannelEventMessage ==
    [ instIdCode    |-> [i \in 1 .. 8 |-> 0],
      tsUs          |-> [i \in 1 .. 8 |-> 0],
      outTime       |-> [i \in 1 .. 8 |-> 0],
      seqId         |-> [i \in 1 .. 8 |-> 0],
      askPxMantissa |-> [i \in 1 .. 8 |-> 0],
      askSzMantissa |-> [i \in 1 .. 8 |-> 0],
      bidPxMantissa |-> [i \in 1 .. 8 |-> 0],
      bidSzMantissa |-> [i \in 1 .. 8 |-> 0],
      askOrdCount   |-> [i \in 1 .. 4 |-> 0],
      bidOrdCount   |-> [i \in 1 .. 4 |-> 0],
      pxExponent    |-> [i \in 1 .. 1 |-> 0],
      szExponent    |-> [i \in 1 .. 1 |-> 0] ]

(* Bbo Tbt Channel Event Message at zero, then each field in turn at the values it is checked at *)
CheckedBboTbtChannelEventMessage ==
    { ZeroBboTbtChannelEventMessage }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.tsUs = one] : one \in Sample(8) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.outTime = one] : one \in Sample(8) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.seqId = one] : one \in Sample(8) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.askPxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.askSzMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.bidPxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.bidSzMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.askOrdCount = one] : one \in Sample(4) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.bidOrdCount = one] : one \in Sample(4) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroBboTbtChannelEventMessage EXCEPT !.szExponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Asks Group: 20 bytes                                                    *)
(***************************************************************************)

AsksGroup ==
    [ pxMantissa : Sample(8),
      szMantissa : Sample(8),
      ordCount   : Sample(4) ]

EncodeAsksGroup(message) ==
    message.pxMantissa
        \o message.szMantissa
        \o message.ordCount

DecodeAsksGroup(bytes) ==
    LET pxMantissa == ReadBytes(bytes, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(pxMantissa.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET ordCount == ReadBytes(szMantissa.rest, 4) IN IF ~ordCount.ok THEN Fail ELSE
    Ok([ pxMantissa |-> pxMantissa.value,
         szMantissa |-> szMantissa.value,
         ordCount   |-> ordCount.value ], ordCount.rest)

ZeroAsksGroup ==
    [ pxMantissa |-> [i \in 1 .. 8 |-> 0],
      szMantissa |-> [i \in 1 .. 8 |-> 0],
      ordCount   |-> [i \in 1 .. 4 |-> 0] ]

(* Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroup ==
    { ZeroAsksGroup }
        \cup { [ZeroAsksGroup EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAsksGroup EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAsksGroup EXCEPT !.ordCount = one] : one \in Sample(4) }

(* A run of Asks Group, written one after another *)
RECURSIVE EncodeAsksGroupList(_)
EncodeAsksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAsksGroup(Head(messages)) \o EncodeAsksGroupList(Tail(messages))

(* As many Asks Group as the field that counts them says *)
RECURSIVE ReadAsksGroupList(_, _)
ReadAsksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAsksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAsksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Asks Group of each kind, for the lists that carry them *)
OneAsksGroup == { ZeroAsksGroup }

(***************************************************************************)
(* Asks Groups                                                             *)
(***************************************************************************)

AsksGroups ==
    [ blockLength : Sample(2),
      asksGroup   : SampleLists(OneAsksGroup) ]

EncodeAsksGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.asksGroup), 2)
        \o EncodeAsksGroupList(message.asksGroup)

DecodeAsksGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET asksGroup == ReadAsksGroupList(numInGroup.rest, numInGroup.value) IN IF ~asksGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         asksGroup   |-> asksGroup.value ], asksGroup.rest)

ZeroAsksGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      asksGroup   |-> << >> ]

(* Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroups ==
    { ZeroAsksGroups }
        \cup { [ZeroAsksGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAsksGroups EXCEPT !.asksGroup = one] : one \in SampleLists(OneAsksGroup) }

(***************************************************************************)
(* Bids Group: 20 bytes                                                    *)
(***************************************************************************)

BidsGroup ==
    [ pxMantissa : Sample(8),
      szMantissa : Sample(8),
      ordCount   : Sample(4) ]

EncodeBidsGroup(message) ==
    message.pxMantissa
        \o message.szMantissa
        \o message.ordCount

DecodeBidsGroup(bytes) ==
    LET pxMantissa == ReadBytes(bytes, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(pxMantissa.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET ordCount == ReadBytes(szMantissa.rest, 4) IN IF ~ordCount.ok THEN Fail ELSE
    Ok([ pxMantissa |-> pxMantissa.value,
         szMantissa |-> szMantissa.value,
         ordCount   |-> ordCount.value ], ordCount.rest)

ZeroBidsGroup ==
    [ pxMantissa |-> [i \in 1 .. 8 |-> 0],
      szMantissa |-> [i \in 1 .. 8 |-> 0],
      ordCount   |-> [i \in 1 .. 4 |-> 0] ]

(* Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroup ==
    { ZeroBidsGroup }
        \cup { [ZeroBidsGroup EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidsGroup EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidsGroup EXCEPT !.ordCount = one] : one \in Sample(4) }

(* A run of Bids Group, written one after another *)
RECURSIVE EncodeBidsGroupList(_)
EncodeBidsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBidsGroup(Head(messages)) \o EncodeBidsGroupList(Tail(messages))

(* As many Bids Group as the field that counts them says *)
RECURSIVE ReadBidsGroupList(_, _)
ReadBidsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBidsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBidsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bids Group of each kind, for the lists that carry them *)
OneBidsGroup == { ZeroBidsGroup }

(***************************************************************************)
(* Bids Groups                                                             *)
(***************************************************************************)

BidsGroups ==
    [ blockLength : Sample(2),
      bidsGroup   : SampleLists(OneBidsGroup) ]

EncodeBidsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.bidsGroup), 2)
        \o EncodeBidsGroupList(message.bidsGroup)

DecodeBidsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET bidsGroup == ReadBidsGroupList(numInGroup.rest, numInGroup.value) IN IF ~bidsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         bidsGroup   |-> bidsGroup.value ], bidsGroup.rest)

ZeroBidsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      bidsGroup   |-> << >> ]

(* Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroups ==
    { ZeroBidsGroups }
        \cup { [ZeroBidsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBidsGroups EXCEPT !.bidsGroup = one] : one \in SampleLists(OneBidsGroup) }

(***************************************************************************)
(* Books L 2 Tbt Channel Event Message                                     *)
(***************************************************************************)

BooksL2TbtChannelEventMessage ==
    [ instIdCode : Sample(8),
      tsUs       : Sample(8),
      outTime    : Sample(8),
      seqId      : Sample(8),
      prevSeqId  : Sample(8),
      pxExponent : Sample(1),
      szExponent : Sample(1),
      asksGroups : AsksGroups,
      bidsGroups : BidsGroups ]

EncodeBooksL2TbtChannelEventMessage(message) ==
    message.instIdCode
        \o message.tsUs
        \o message.outTime
        \o message.seqId
        \o message.prevSeqId
        \o message.pxExponent
        \o message.szExponent
        \o EncodeAsksGroups(message.asksGroups)
        \o EncodeBidsGroups(message.bidsGroups)

DecodeBooksL2TbtChannelEventMessage(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsUs == ReadBytes(instIdCode.rest, 8) IN IF ~tsUs.ok THEN Fail ELSE
    LET outTime == ReadBytes(tsUs.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    LET seqId == ReadBytes(outTime.rest, 8) IN IF ~seqId.ok THEN Fail ELSE
    LET prevSeqId == ReadBytes(seqId.rest, 8) IN IF ~prevSeqId.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(prevSeqId.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET szExponent == ReadBytes(pxExponent.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    LET asksGroups == DecodeAsksGroups(szExponent.rest) IN IF ~asksGroups.ok THEN Fail ELSE
    LET bidsGroups == DecodeBidsGroups(asksGroups.rest) IN IF ~bidsGroups.ok THEN Fail ELSE
    Ok([ instIdCode |-> instIdCode.value,
         tsUs       |-> tsUs.value,
         outTime    |-> outTime.value,
         seqId      |-> seqId.value,
         prevSeqId  |-> prevSeqId.value,
         pxExponent |-> pxExponent.value,
         szExponent |-> szExponent.value,
         asksGroups |-> asksGroups.value,
         bidsGroups |-> bidsGroups.value ], bidsGroups.rest)

ZeroBooksL2TbtChannelEventMessage ==
    [ instIdCode |-> [i \in 1 .. 8 |-> 0],
      tsUs       |-> [i \in 1 .. 8 |-> 0],
      outTime    |-> [i \in 1 .. 8 |-> 0],
      seqId      |-> [i \in 1 .. 8 |-> 0],
      prevSeqId  |-> [i \in 1 .. 8 |-> 0],
      pxExponent |-> [i \in 1 .. 1 |-> 0],
      szExponent |-> [i \in 1 .. 1 |-> 0],
      asksGroups |-> ZeroAsksGroups,
      bidsGroups |-> ZeroBidsGroups ]

(* Books L 2 Tbt Channel Event Message at zero, then each field in turn at the values it is checked at *)
CheckedBooksL2TbtChannelEventMessage ==
    { ZeroBooksL2TbtChannelEventMessage }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.tsUs = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.outTime = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.seqId = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.prevSeqId = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.szExponent = one] : one \in Sample(1) }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.asksGroups = one] : one \in CheckedAsksGroups }
        \cup { [ZeroBooksL2TbtChannelEventMessage EXCEPT !.bidsGroups = one] : one \in CheckedBidsGroups }

(***************************************************************************)
(* Books L 2 Tbt Exponent Update Event Message: 42 bytes                   *)
(***************************************************************************)

BooksL2TbtExponentUpdateEventMessage ==
    [ instIdCode : Sample(8),
      tsUs       : Sample(8),
      outTime    : Sample(8),
      seqId      : Sample(8),
      prevSeqId  : Sample(8),
      pxExponent : Sample(1),
      szExponent : Sample(1) ]

EncodeBooksL2TbtExponentUpdateEventMessage(message) ==
    message.instIdCode
        \o message.tsUs
        \o message.outTime
        \o message.seqId
        \o message.prevSeqId
        \o message.pxExponent
        \o message.szExponent

DecodeBooksL2TbtExponentUpdateEventMessage(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsUs == ReadBytes(instIdCode.rest, 8) IN IF ~tsUs.ok THEN Fail ELSE
    LET outTime == ReadBytes(tsUs.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    LET seqId == ReadBytes(outTime.rest, 8) IN IF ~seqId.ok THEN Fail ELSE
    LET prevSeqId == ReadBytes(seqId.rest, 8) IN IF ~prevSeqId.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(prevSeqId.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET szExponent == ReadBytes(pxExponent.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    Ok([ instIdCode |-> instIdCode.value,
         tsUs       |-> tsUs.value,
         outTime    |-> outTime.value,
         seqId      |-> seqId.value,
         prevSeqId  |-> prevSeqId.value,
         pxExponent |-> pxExponent.value,
         szExponent |-> szExponent.value ], szExponent.rest)

ZeroBooksL2TbtExponentUpdateEventMessage ==
    [ instIdCode |-> [i \in 1 .. 8 |-> 0],
      tsUs       |-> [i \in 1 .. 8 |-> 0],
      outTime    |-> [i \in 1 .. 8 |-> 0],
      seqId      |-> [i \in 1 .. 8 |-> 0],
      prevSeqId  |-> [i \in 1 .. 8 |-> 0],
      pxExponent |-> [i \in 1 .. 1 |-> 0],
      szExponent |-> [i \in 1 .. 1 |-> 0] ]

(* Books L 2 Tbt Exponent Update Event Message at zero, then each field in turn at the values it is checked at *)
CheckedBooksL2TbtExponentUpdateEventMessage ==
    { ZeroBooksL2TbtExponentUpdateEventMessage }
        \cup { [ZeroBooksL2TbtExponentUpdateEventMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtExponentUpdateEventMessage EXCEPT !.tsUs = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtExponentUpdateEventMessage EXCEPT !.outTime = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtExponentUpdateEventMessage EXCEPT !.seqId = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtExponentUpdateEventMessage EXCEPT !.prevSeqId = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtExponentUpdateEventMessage EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroBooksL2TbtExponentUpdateEventMessage EXCEPT !.szExponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Asks Group: 20 bytes                                                    *)
(***************************************************************************)

AsksGroup2 ==
    [ pxMantissa : Sample(8),
      szMantissa : Sample(8),
      ordCount   : Sample(4) ]

EncodeAsksGroup2(message) ==
    message.pxMantissa
        \o message.szMantissa
        \o message.ordCount

DecodeAsksGroup2(bytes) ==
    LET pxMantissa == ReadBytes(bytes, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(pxMantissa.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET ordCount == ReadBytes(szMantissa.rest, 4) IN IF ~ordCount.ok THEN Fail ELSE
    Ok([ pxMantissa |-> pxMantissa.value,
         szMantissa |-> szMantissa.value,
         ordCount   |-> ordCount.value ], ordCount.rest)

ZeroAsksGroup2 ==
    [ pxMantissa |-> [i \in 1 .. 8 |-> 0],
      szMantissa |-> [i \in 1 .. 8 |-> 0],
      ordCount   |-> [i \in 1 .. 4 |-> 0] ]

(* Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroup2 ==
    { ZeroAsksGroup2 }
        \cup { [ZeroAsksGroup2 EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAsksGroup2 EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAsksGroup2 EXCEPT !.ordCount = one] : one \in Sample(4) }

(* A run of Asks Group, written one after another *)
RECURSIVE EncodeAsksGroup2List(_)
EncodeAsksGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAsksGroup2(Head(messages)) \o EncodeAsksGroup2List(Tail(messages))

(* As many Asks Group as the field that counts them says *)
RECURSIVE ReadAsksGroup2List(_, _)
ReadAsksGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAsksGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAsksGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Asks Group of each kind, for the lists that carry them *)
OneAsksGroup2 == { ZeroAsksGroup2 }

(***************************************************************************)
(* Asks Groups                                                             *)
(***************************************************************************)

AsksGroups2 ==
    [ blockLength : Sample(2),
      asksGroup   : SampleLists(OneAsksGroup2) ]

EncodeAsksGroups2(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.asksGroup), 2)
        \o EncodeAsksGroup2List(message.asksGroup)

DecodeAsksGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET asksGroup == ReadAsksGroup2List(numInGroup.rest, numInGroup.value) IN IF ~asksGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         asksGroup   |-> asksGroup.value ], asksGroup.rest)

ZeroAsksGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      asksGroup   |-> << >> ]

(* Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroups2 ==
    { ZeroAsksGroups2 }
        \cup { [ZeroAsksGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAsksGroups2 EXCEPT !.asksGroup = one] : one \in SampleLists(OneAsksGroup2) }

(***************************************************************************)
(* Bids Group: 20 bytes                                                    *)
(***************************************************************************)

BidsGroup2 ==
    [ pxMantissa : Sample(8),
      szMantissa : Sample(8),
      ordCount   : Sample(4) ]

EncodeBidsGroup2(message) ==
    message.pxMantissa
        \o message.szMantissa
        \o message.ordCount

DecodeBidsGroup2(bytes) ==
    LET pxMantissa == ReadBytes(bytes, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(pxMantissa.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET ordCount == ReadBytes(szMantissa.rest, 4) IN IF ~ordCount.ok THEN Fail ELSE
    Ok([ pxMantissa |-> pxMantissa.value,
         szMantissa |-> szMantissa.value,
         ordCount   |-> ordCount.value ], ordCount.rest)

ZeroBidsGroup2 ==
    [ pxMantissa |-> [i \in 1 .. 8 |-> 0],
      szMantissa |-> [i \in 1 .. 8 |-> 0],
      ordCount   |-> [i \in 1 .. 4 |-> 0] ]

(* Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroup2 ==
    { ZeroBidsGroup2 }
        \cup { [ZeroBidsGroup2 EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidsGroup2 EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidsGroup2 EXCEPT !.ordCount = one] : one \in Sample(4) }

(* A run of Bids Group, written one after another *)
RECURSIVE EncodeBidsGroup2List(_)
EncodeBidsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBidsGroup2(Head(messages)) \o EncodeBidsGroup2List(Tail(messages))

(* As many Bids Group as the field that counts them says *)
RECURSIVE ReadBidsGroup2List(_, _)
ReadBidsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBidsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBidsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bids Group of each kind, for the lists that carry them *)
OneBidsGroup2 == { ZeroBidsGroup2 }

(***************************************************************************)
(* Bids Groups                                                             *)
(***************************************************************************)

BidsGroups2 ==
    [ blockLength : Sample(2),
      bidsGroup   : SampleLists(OneBidsGroup2) ]

EncodeBidsGroups2(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.bidsGroup), 2)
        \o EncodeBidsGroup2List(message.bidsGroup)

DecodeBidsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET bidsGroup == ReadBidsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~bidsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         bidsGroup   |-> bidsGroup.value ], bidsGroup.rest)

ZeroBidsGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      bidsGroup   |-> << >> ]

(* Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroups2 ==
    { ZeroBidsGroups2 }
        \cup { [ZeroBidsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBidsGroups2 EXCEPT !.bidsGroup = one] : one \in SampleLists(OneBidsGroup2) }

(***************************************************************************)
(* Books L 2 Tbt Elp Channel Event Message                                 *)
(***************************************************************************)

BooksL2TbtElpChannelEventMessage ==
    [ instIdCode : Sample(8),
      tsUs       : Sample(8),
      outTime    : Sample(8),
      seqId      : Sample(8),
      prevSeqId  : Sample(8),
      pxExponent : Sample(1),
      szExponent : Sample(1),
      asksGroups : AsksGroups2,
      bidsGroups : BidsGroups2 ]

EncodeBooksL2TbtElpChannelEventMessage(message) ==
    message.instIdCode
        \o message.tsUs
        \o message.outTime
        \o message.seqId
        \o message.prevSeqId
        \o message.pxExponent
        \o message.szExponent
        \o EncodeAsksGroups2(message.asksGroups)
        \o EncodeBidsGroups2(message.bidsGroups)

DecodeBooksL2TbtElpChannelEventMessage(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsUs == ReadBytes(instIdCode.rest, 8) IN IF ~tsUs.ok THEN Fail ELSE
    LET outTime == ReadBytes(tsUs.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    LET seqId == ReadBytes(outTime.rest, 8) IN IF ~seqId.ok THEN Fail ELSE
    LET prevSeqId == ReadBytes(seqId.rest, 8) IN IF ~prevSeqId.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(prevSeqId.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET szExponent == ReadBytes(pxExponent.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    LET asksGroups == DecodeAsksGroups2(szExponent.rest) IN IF ~asksGroups.ok THEN Fail ELSE
    LET bidsGroups == DecodeBidsGroups2(asksGroups.rest) IN IF ~bidsGroups.ok THEN Fail ELSE
    Ok([ instIdCode |-> instIdCode.value,
         tsUs       |-> tsUs.value,
         outTime    |-> outTime.value,
         seqId      |-> seqId.value,
         prevSeqId  |-> prevSeqId.value,
         pxExponent |-> pxExponent.value,
         szExponent |-> szExponent.value,
         asksGroups |-> asksGroups.value,
         bidsGroups |-> bidsGroups.value ], bidsGroups.rest)

ZeroBooksL2TbtElpChannelEventMessage ==
    [ instIdCode |-> [i \in 1 .. 8 |-> 0],
      tsUs       |-> [i \in 1 .. 8 |-> 0],
      outTime    |-> [i \in 1 .. 8 |-> 0],
      seqId      |-> [i \in 1 .. 8 |-> 0],
      prevSeqId  |-> [i \in 1 .. 8 |-> 0],
      pxExponent |-> [i \in 1 .. 1 |-> 0],
      szExponent |-> [i \in 1 .. 1 |-> 0],
      asksGroups |-> ZeroAsksGroups2,
      bidsGroups |-> ZeroBidsGroups2 ]

(* Books L 2 Tbt Elp Channel Event Message at zero, then each field in turn at the values it is checked at *)
CheckedBooksL2TbtElpChannelEventMessage ==
    { ZeroBooksL2TbtElpChannelEventMessage }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.tsUs = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.outTime = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.seqId = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.prevSeqId = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.szExponent = one] : one \in Sample(1) }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.asksGroups = one] : one \in CheckedAsksGroups2 }
        \cup { [ZeroBooksL2TbtElpChannelEventMessage EXCEPT !.bidsGroups = one] : one \in CheckedBidsGroups2 }

(***************************************************************************)
(* Books L 2 Tbt Elp Exponent Update Event Message: 42 bytes               *)
(***************************************************************************)

BooksL2TbtElpExponentUpdateEventMessage ==
    [ instIdCode : Sample(8),
      tsUs       : Sample(8),
      outTime    : Sample(8),
      seqId      : Sample(8),
      prevSeqId  : Sample(8),
      pxExponent : Sample(1),
      szExponent : Sample(1) ]

EncodeBooksL2TbtElpExponentUpdateEventMessage(message) ==
    message.instIdCode
        \o message.tsUs
        \o message.outTime
        \o message.seqId
        \o message.prevSeqId
        \o message.pxExponent
        \o message.szExponent

DecodeBooksL2TbtElpExponentUpdateEventMessage(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsUs == ReadBytes(instIdCode.rest, 8) IN IF ~tsUs.ok THEN Fail ELSE
    LET outTime == ReadBytes(tsUs.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    LET seqId == ReadBytes(outTime.rest, 8) IN IF ~seqId.ok THEN Fail ELSE
    LET prevSeqId == ReadBytes(seqId.rest, 8) IN IF ~prevSeqId.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(prevSeqId.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET szExponent == ReadBytes(pxExponent.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    Ok([ instIdCode |-> instIdCode.value,
         tsUs       |-> tsUs.value,
         outTime    |-> outTime.value,
         seqId      |-> seqId.value,
         prevSeqId  |-> prevSeqId.value,
         pxExponent |-> pxExponent.value,
         szExponent |-> szExponent.value ], szExponent.rest)

ZeroBooksL2TbtElpExponentUpdateEventMessage ==
    [ instIdCode |-> [i \in 1 .. 8 |-> 0],
      tsUs       |-> [i \in 1 .. 8 |-> 0],
      outTime    |-> [i \in 1 .. 8 |-> 0],
      seqId      |-> [i \in 1 .. 8 |-> 0],
      prevSeqId  |-> [i \in 1 .. 8 |-> 0],
      pxExponent |-> [i \in 1 .. 1 |-> 0],
      szExponent |-> [i \in 1 .. 1 |-> 0] ]

(* Books L 2 Tbt Elp Exponent Update Event Message at zero, then each field in turn at the values it is checked at *)
CheckedBooksL2TbtElpExponentUpdateEventMessage ==
    { ZeroBooksL2TbtElpExponentUpdateEventMessage }
        \cup { [ZeroBooksL2TbtElpExponentUpdateEventMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpExponentUpdateEventMessage EXCEPT !.tsUs = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpExponentUpdateEventMessage EXCEPT !.outTime = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpExponentUpdateEventMessage EXCEPT !.seqId = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpExponentUpdateEventMessage EXCEPT !.prevSeqId = one] : one \in Sample(8) }
        \cup { [ZeroBooksL2TbtElpExponentUpdateEventMessage EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroBooksL2TbtElpExponentUpdateEventMessage EXCEPT !.szExponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Trades Channel Event Message: 62 bytes                                  *)
(***************************************************************************)

TradesChannelEventMessage ==
    [ instIdCode : Sample(8),
      tsUs       : Sample(8),
      outTime    : Sample(8),
      seqId      : Sample(8),
      pxMantissa : Sample(8),
      szMantissa : Sample(8),
      tradeId    : Sample(8),
      count      : Sample(2),
      side       : Sample(1),
      pxExponent : Sample(1),
      szExponent : Sample(1),
      source     : Sample(1) ]

EncodeTradesChannelEventMessage(message) ==
    message.instIdCode
        \o message.tsUs
        \o message.outTime
        \o message.seqId
        \o message.pxMantissa
        \o message.szMantissa
        \o message.tradeId
        \o message.count
        \o message.side
        \o message.pxExponent
        \o message.szExponent
        \o message.source

DecodeTradesChannelEventMessage(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsUs == ReadBytes(instIdCode.rest, 8) IN IF ~tsUs.ok THEN Fail ELSE
    LET outTime == ReadBytes(tsUs.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    LET seqId == ReadBytes(outTime.rest, 8) IN IF ~seqId.ok THEN Fail ELSE
    LET pxMantissa == ReadBytes(seqId.rest, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(pxMantissa.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET tradeId == ReadBytes(szMantissa.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET count == ReadBytes(tradeId.rest, 2) IN IF ~count.ok THEN Fail ELSE
    LET side == ReadBytes(count.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(side.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET szExponent == ReadBytes(pxExponent.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    LET source == ReadBytes(szExponent.rest, 1) IN IF ~source.ok THEN Fail ELSE
    Ok([ instIdCode |-> instIdCode.value,
         tsUs       |-> tsUs.value,
         outTime    |-> outTime.value,
         seqId      |-> seqId.value,
         pxMantissa |-> pxMantissa.value,
         szMantissa |-> szMantissa.value,
         tradeId    |-> tradeId.value,
         count      |-> count.value,
         side       |-> side.value,
         pxExponent |-> pxExponent.value,
         szExponent |-> szExponent.value,
         source     |-> source.value ], source.rest)

ZeroTradesChannelEventMessage ==
    [ instIdCode |-> [i \in 1 .. 8 |-> 0],
      tsUs       |-> [i \in 1 .. 8 |-> 0],
      outTime    |-> [i \in 1 .. 8 |-> 0],
      seqId      |-> [i \in 1 .. 8 |-> 0],
      pxMantissa |-> [i \in 1 .. 8 |-> 0],
      szMantissa |-> [i \in 1 .. 8 |-> 0],
      tradeId    |-> [i \in 1 .. 8 |-> 0],
      count      |-> [i \in 1 .. 2 |-> 0],
      side       |-> [i \in 1 .. 1 |-> 0],
      pxExponent |-> [i \in 1 .. 1 |-> 0],
      szExponent |-> [i \in 1 .. 1 |-> 0],
      source     |-> [i \in 1 .. 1 |-> 0] ]

(* Trades Channel Event Message at zero, then each field in turn at the values it is checked at *)
CheckedTradesChannelEventMessage ==
    { ZeroTradesChannelEventMessage }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.tsUs = one] : one \in Sample(8) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.outTime = one] : one \in Sample(8) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.seqId = one] : one \in Sample(8) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.count = one] : one \in Sample(2) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.szExponent = one] : one \in Sample(1) }
        \cup { [ZeroTradesChannelEventMessage EXCEPT !.source = one] : one \in Sample(1) }

(***************************************************************************)
(* Asks Group: 20 bytes                                                    *)
(***************************************************************************)

AsksGroup3 ==
    [ pxMantissa : Sample(8),
      szMantissa : Sample(8),
      ordCount   : Sample(4) ]

EncodeAsksGroup3(message) ==
    message.pxMantissa
        \o message.szMantissa
        \o message.ordCount

DecodeAsksGroup3(bytes) ==
    LET pxMantissa == ReadBytes(bytes, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(pxMantissa.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET ordCount == ReadBytes(szMantissa.rest, 4) IN IF ~ordCount.ok THEN Fail ELSE
    Ok([ pxMantissa |-> pxMantissa.value,
         szMantissa |-> szMantissa.value,
         ordCount   |-> ordCount.value ], ordCount.rest)

ZeroAsksGroup3 ==
    [ pxMantissa |-> [i \in 1 .. 8 |-> 0],
      szMantissa |-> [i \in 1 .. 8 |-> 0],
      ordCount   |-> [i \in 1 .. 4 |-> 0] ]

(* Asks Group at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroup3 ==
    { ZeroAsksGroup3 }
        \cup { [ZeroAsksGroup3 EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAsksGroup3 EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAsksGroup3 EXCEPT !.ordCount = one] : one \in Sample(4) }

(* A run of Asks Group, written one after another *)
RECURSIVE EncodeAsksGroup3List(_)
EncodeAsksGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAsksGroup3(Head(messages)) \o EncodeAsksGroup3List(Tail(messages))

(* As many Asks Group as the field that counts them says *)
RECURSIVE ReadAsksGroup3List(_, _)
ReadAsksGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAsksGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAsksGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Asks Group of each kind, for the lists that carry them *)
OneAsksGroup3 == { ZeroAsksGroup3 }

(***************************************************************************)
(* Asks Groups                                                             *)
(***************************************************************************)

AsksGroups3 ==
    [ blockLength : Sample(2),
      asksGroup   : SampleLists(OneAsksGroup3) ]

EncodeAsksGroups3(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.asksGroup), 2)
        \o EncodeAsksGroup3List(message.asksGroup)

DecodeAsksGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET asksGroup == ReadAsksGroup3List(numInGroup.rest, numInGroup.value) IN IF ~asksGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         asksGroup   |-> asksGroup.value ], asksGroup.rest)

ZeroAsksGroups3 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      asksGroup   |-> << >> ]

(* Asks Groups at zero, then each field in turn at the values it is checked at *)
CheckedAsksGroups3 ==
    { ZeroAsksGroups3 }
        \cup { [ZeroAsksGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAsksGroups3 EXCEPT !.asksGroup = one] : one \in SampleLists(OneAsksGroup3) }

(***************************************************************************)
(* Bids Group: 20 bytes                                                    *)
(***************************************************************************)

BidsGroup3 ==
    [ pxMantissa : Sample(8),
      szMantissa : Sample(8),
      ordCount   : Sample(4) ]

EncodeBidsGroup3(message) ==
    message.pxMantissa
        \o message.szMantissa
        \o message.ordCount

DecodeBidsGroup3(bytes) ==
    LET pxMantissa == ReadBytes(bytes, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(pxMantissa.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET ordCount == ReadBytes(szMantissa.rest, 4) IN IF ~ordCount.ok THEN Fail ELSE
    Ok([ pxMantissa |-> pxMantissa.value,
         szMantissa |-> szMantissa.value,
         ordCount   |-> ordCount.value ], ordCount.rest)

ZeroBidsGroup3 ==
    [ pxMantissa |-> [i \in 1 .. 8 |-> 0],
      szMantissa |-> [i \in 1 .. 8 |-> 0],
      ordCount   |-> [i \in 1 .. 4 |-> 0] ]

(* Bids Group at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroup3 ==
    { ZeroBidsGroup3 }
        \cup { [ZeroBidsGroup3 EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidsGroup3 EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroBidsGroup3 EXCEPT !.ordCount = one] : one \in Sample(4) }

(* A run of Bids Group, written one after another *)
RECURSIVE EncodeBidsGroup3List(_)
EncodeBidsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBidsGroup3(Head(messages)) \o EncodeBidsGroup3List(Tail(messages))

(* As many Bids Group as the field that counts them says *)
RECURSIVE ReadBidsGroup3List(_, _)
ReadBidsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBidsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBidsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bids Group of each kind, for the lists that carry them *)
OneBidsGroup3 == { ZeroBidsGroup3 }

(***************************************************************************)
(* Bids Groups                                                             *)
(***************************************************************************)

BidsGroups3 ==
    [ blockLength : Sample(2),
      bidsGroup   : SampleLists(OneBidsGroup3) ]

EncodeBidsGroups3(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.bidsGroup), 2)
        \o EncodeBidsGroup3List(message.bidsGroup)

DecodeBidsGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET bidsGroup == ReadBidsGroup3List(numInGroup.rest, numInGroup.value) IN IF ~bidsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         bidsGroup   |-> bidsGroup.value ], bidsGroup.rest)

ZeroBidsGroups3 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      bidsGroup   |-> << >> ]

(* Bids Groups at zero, then each field in turn at the values it is checked at *)
CheckedBidsGroups3 ==
    { ZeroBidsGroups3 }
        \cup { [ZeroBidsGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBidsGroups3 EXCEPT !.bidsGroup = one] : one \in SampleLists(OneBidsGroup3) }

(***************************************************************************)
(* Snapshot Depth Response Event Message                                   *)
(***************************************************************************)

SnapshotDepthResponseEventMessage ==
    [ instIdCode : Sample(8),
      tsUs       : Sample(8),
      seqId      : Sample(8),
      pxExponent : Sample(1),
      szExponent : Sample(1),
      asksGroups : AsksGroups3,
      bidsGroups : BidsGroups3 ]

EncodeSnapshotDepthResponseEventMessage(message) ==
    message.instIdCode
        \o message.tsUs
        \o message.seqId
        \o message.pxExponent
        \o message.szExponent
        \o EncodeAsksGroups3(message.asksGroups)
        \o EncodeBidsGroups3(message.bidsGroups)

DecodeSnapshotDepthResponseEventMessage(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsUs == ReadBytes(instIdCode.rest, 8) IN IF ~tsUs.ok THEN Fail ELSE
    LET seqId == ReadBytes(tsUs.rest, 8) IN IF ~seqId.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(seqId.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET szExponent == ReadBytes(pxExponent.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    LET asksGroups == DecodeAsksGroups3(szExponent.rest) IN IF ~asksGroups.ok THEN Fail ELSE
    LET bidsGroups == DecodeBidsGroups3(asksGroups.rest) IN IF ~bidsGroups.ok THEN Fail ELSE
    Ok([ instIdCode |-> instIdCode.value,
         tsUs       |-> tsUs.value,
         seqId      |-> seqId.value,
         pxExponent |-> pxExponent.value,
         szExponent |-> szExponent.value,
         asksGroups |-> asksGroups.value,
         bidsGroups |-> bidsGroups.value ], bidsGroups.rest)

ZeroSnapshotDepthResponseEventMessage ==
    [ instIdCode |-> [i \in 1 .. 8 |-> 0],
      tsUs       |-> [i \in 1 .. 8 |-> 0],
      seqId      |-> [i \in 1 .. 8 |-> 0],
      pxExponent |-> [i \in 1 .. 1 |-> 0],
      szExponent |-> [i \in 1 .. 1 |-> 0],
      asksGroups |-> ZeroAsksGroups3,
      bidsGroups |-> ZeroBidsGroups3 ]

(* Snapshot Depth Response Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotDepthResponseEventMessage ==
    { ZeroSnapshotDepthResponseEventMessage }
        \cup { [ZeroSnapshotDepthResponseEventMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotDepthResponseEventMessage EXCEPT !.tsUs = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotDepthResponseEventMessage EXCEPT !.seqId = one] : one \in Sample(8) }
        \cup { [ZeroSnapshotDepthResponseEventMessage EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotDepthResponseEventMessage EXCEPT !.szExponent = one] : one \in Sample(1) }
        \cup { [ZeroSnapshotDepthResponseEventMessage EXCEPT !.asksGroups = one] : one \in CheckedAsksGroups3 }
        \cup { [ZeroSnapshotDepthResponseEventMessage EXCEPT !.bidsGroups = one] : one \in CheckedBidsGroups3 }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

BboTbtChannelEventMessageCode == 1000  \* 0x3e8
BooksL2TbtChannelEventMessageCode == 1001  \* 0x3e9
BooksL2TbtExponentUpdateEventMessageCode == 1002  \* 0x3ea
BooksL2TbtElpChannelEventMessageCode == 1003  \* 0x3eb
BooksL2TbtElpExponentUpdateEventMessageCode == 1004  \* 0x3ec
TradesChannelEventMessageCode == 1005  \* 0x3ed
SnapshotDepthResponseEventMessageCode == 1006  \* 0x3ee

Payload ==
    [ tag : {BboTbtChannelEventMessageCode}, body : BboTbtChannelEventMessage ]
        \cup [ tag : {BooksL2TbtChannelEventMessageCode}, body : BooksL2TbtChannelEventMessage ]
        \cup [ tag : {BooksL2TbtExponentUpdateEventMessageCode}, body : BooksL2TbtExponentUpdateEventMessage ]
        \cup [ tag : {BooksL2TbtElpChannelEventMessageCode}, body : BooksL2TbtElpChannelEventMessage ]
        \cup [ tag : {BooksL2TbtElpExponentUpdateEventMessageCode}, body : BooksL2TbtElpExponentUpdateEventMessage ]
        \cup [ tag : {TradesChannelEventMessageCode}, body : TradesChannelEventMessage ]
        \cup [ tag : {SnapshotDepthResponseEventMessageCode}, body : SnapshotDepthResponseEventMessage ]

EncodePayload(message) ==
    CASE message.tag = BboTbtChannelEventMessageCode -> EncodeBboTbtChannelEventMessage(message.body)
      [] message.tag = BooksL2TbtChannelEventMessageCode -> EncodeBooksL2TbtChannelEventMessage(message.body)
      [] message.tag = BooksL2TbtExponentUpdateEventMessageCode -> EncodeBooksL2TbtExponentUpdateEventMessage(message.body)
      [] message.tag = BooksL2TbtElpChannelEventMessageCode -> EncodeBooksL2TbtElpChannelEventMessage(message.body)
      [] message.tag = BooksL2TbtElpExponentUpdateEventMessageCode -> EncodeBooksL2TbtElpExponentUpdateEventMessage(message.body)
      [] message.tag = TradesChannelEventMessageCode -> EncodeTradesChannelEventMessage(message.body)
      [] message.tag = SnapshotDepthResponseEventMessageCode -> EncodeSnapshotDepthResponseEventMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = BboTbtChannelEventMessageCode -> DecodeBboTbtChannelEventMessage(bytes)
              [] tag = BooksL2TbtChannelEventMessageCode -> DecodeBooksL2TbtChannelEventMessage(bytes)
              [] tag = BooksL2TbtExponentUpdateEventMessageCode -> DecodeBooksL2TbtExponentUpdateEventMessage(bytes)
              [] tag = BooksL2TbtElpChannelEventMessageCode -> DecodeBooksL2TbtElpChannelEventMessage(bytes)
              [] tag = BooksL2TbtElpExponentUpdateEventMessageCode -> DecodeBooksL2TbtElpExponentUpdateEventMessage(bytes)
              [] tag = TradesChannelEventMessageCode -> DecodeTradesChannelEventMessage(bytes)
              [] tag = SnapshotDepthResponseEventMessageCode -> DecodeSnapshotDepthResponseEventMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> BboTbtChannelEventMessageCode, body |-> ZeroBboTbtChannelEventMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> BboTbtChannelEventMessageCode, body |-> one] : one \in CheckedBboTbtChannelEventMessage }
        \cup { [tag |-> BooksL2TbtChannelEventMessageCode, body |-> one] : one \in CheckedBooksL2TbtChannelEventMessage }
        \cup { [tag |-> BooksL2TbtExponentUpdateEventMessageCode, body |-> one] : one \in CheckedBooksL2TbtExponentUpdateEventMessage }
        \cup { [tag |-> BooksL2TbtElpChannelEventMessageCode, body |-> one] : one \in CheckedBooksL2TbtElpChannelEventMessage }
        \cup { [tag |-> BooksL2TbtElpExponentUpdateEventMessageCode, body |-> one] : one \in CheckedBooksL2TbtElpExponentUpdateEventMessage }
        \cup { [tag |-> TradesChannelEventMessageCode, body |-> one] : one \in CheckedTradesChannelEventMessage }
        \cup { [tag |-> SnapshotDepthResponseEventMessageCode, body |-> one] : one \in CheckedSnapshotDepthResponseEventMessage }

(***************************************************************************)
(* Sbe Message                                                             *)
(***************************************************************************)

SbeMessage ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeSbeMessage(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

DecodeSbeMessage(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

ZeroSbeMessage ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      schemaId    |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0],
      payload     |-> ZeroPayload ]

(* Sbe Message at zero, then each field in turn at the values it is checked at *)
CheckedSbeMessage ==
    { ZeroSbeMessage }
        \cup { [ZeroSbeMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroSbeMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroSbeMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroSbeMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(***************************************************************************)
(* Frame                                                                   *)
(***************************************************************************)

Frame ==
    [ sbeMessage : SbeMessage ]

EncodeFrame(message) ==
    EncodeSbeMessage(message.sbeMessage)

DecodeFrame(bytes) ==
    LET sbeMessage == DecodeSbeMessage(bytes) IN IF ~sbeMessage.ok THEN Fail ELSE
    Ok([ sbeMessage |-> sbeMessage.value ], sbeMessage.rest)

ZeroFrame ==
    [ sbeMessage |-> ZeroSbeMessage ]

(* Frame at zero, then each field in turn at the values it is checked at *)
CheckedFrame ==
    { ZeroFrame }
        \cup { [ZeroFrame EXCEPT !.sbeMessage = one] : one \in CheckedSbeMessage }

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

(* Every Bbo Tbt Channel Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBboTbtChannelEventMessage ==
    \A message \in CheckedBboTbtChannelEventMessage :
        LET read == DecodeBboTbtChannelEventMessage(EncodeBboTbtChannelEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroup ==
    \A message \in CheckedAsksGroup :
        LET read == DecodeAsksGroup(EncodeAsksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroups ==
    \A message \in CheckedAsksGroups :
        LET read == DecodeAsksGroups(EncodeAsksGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroup ==
    \A message \in CheckedBidsGroup :
        LET read == DecodeBidsGroup(EncodeBidsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroups ==
    \A message \in CheckedBidsGroups :
        LET read == DecodeBidsGroups(EncodeBidsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Books L 2 Tbt Channel Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBooksL2TbtChannelEventMessage ==
    \A message \in CheckedBooksL2TbtChannelEventMessage :
        LET read == DecodeBooksL2TbtChannelEventMessage(EncodeBooksL2TbtChannelEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Books L 2 Tbt Exponent Update Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBooksL2TbtExponentUpdateEventMessage ==
    \A message \in CheckedBooksL2TbtExponentUpdateEventMessage :
        LET read == DecodeBooksL2TbtExponentUpdateEventMessage(EncodeBooksL2TbtExponentUpdateEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroup2 ==
    \A message \in CheckedAsksGroup2 :
        LET read == DecodeAsksGroup2(EncodeAsksGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroups2 ==
    \A message \in CheckedAsksGroups2 :
        LET read == DecodeAsksGroups2(EncodeAsksGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroup2 ==
    \A message \in CheckedBidsGroup2 :
        LET read == DecodeBidsGroup2(EncodeBidsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroups2 ==
    \A message \in CheckedBidsGroups2 :
        LET read == DecodeBidsGroups2(EncodeBidsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Books L 2 Tbt Elp Channel Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBooksL2TbtElpChannelEventMessage ==
    \A message \in CheckedBooksL2TbtElpChannelEventMessage :
        LET read == DecodeBooksL2TbtElpChannelEventMessage(EncodeBooksL2TbtElpChannelEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Books L 2 Tbt Elp Exponent Update Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBooksL2TbtElpExponentUpdateEventMessage ==
    \A message \in CheckedBooksL2TbtElpExponentUpdateEventMessage :
        LET read == DecodeBooksL2TbtElpExponentUpdateEventMessage(EncodeBooksL2TbtElpExponentUpdateEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trades Channel Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradesChannelEventMessage ==
    \A message \in CheckedTradesChannelEventMessage :
        LET read == DecodeTradesChannelEventMessage(EncodeTradesChannelEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroup3 ==
    \A message \in CheckedAsksGroup3 :
        LET read == DecodeAsksGroup3(EncodeAsksGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Asks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAsksGroups3 ==
    \A message \in CheckedAsksGroups3 :
        LET read == DecodeAsksGroups3(EncodeAsksGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroup3 ==
    \A message \in CheckedBidsGroup3 :
        LET read == DecodeBidsGroup3(EncodeBidsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBidsGroups3 ==
    \A message \in CheckedBidsGroups3 :
        LET read == DecodeBidsGroups3(EncodeBidsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Snapshot Depth Response Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotDepthResponseEventMessage ==
    \A message \in CheckedSnapshotDepthResponseEventMessage :
        LET read == DecodeSnapshotDepthResponseEventMessage(EncodeSnapshotDepthResponseEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sbe Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSbeMessage ==
    \A message \in CheckedSbeMessage :
        LET read == DecodeSbeMessage(EncodeSbeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripFrame ==
    \A message \in CheckedFrame :
        LET read == DecodeFrame(EncodeFrame(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

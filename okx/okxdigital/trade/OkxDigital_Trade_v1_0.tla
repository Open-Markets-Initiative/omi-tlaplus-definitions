----------------------- MODULE OkxDigital_Trade_v1_0 -----------------------
(***************************************************************************)
(* OKX Trade v1.0                                                          *)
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
(* Place Order Message: 62 bytes                                           *)
(***************************************************************************)

PlaceOrderMessage ==
    [ id             : Sample(8),
      instIdCode     : Sample(8),
      side           : Sample(1),
      ordType        : Sample(1),
      tdMode         : Sample(1),
      szExponent     : Sample(1),
      szMantissa     : Sample(8),
      pxExponent     : Sample(1),
      pxMantissa     : Sample(8),
      clOrdId        : Sample(8),
      expTime        : Sample(8),
      tag            : Sample(8),
      rpiTakerAccess : Sample(1) ]

EncodePlaceOrderMessage(message) ==
    message.id
        \o message.instIdCode
        \o message.side
        \o message.ordType
        \o message.tdMode
        \o message.szExponent
        \o message.szMantissa
        \o message.pxExponent
        \o message.pxMantissa
        \o message.clOrdId
        \o message.expTime
        \o message.tag
        \o message.rpiTakerAccess

DecodePlaceOrderMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET instIdCode == ReadBytes(id.rest, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET side == ReadBytes(instIdCode.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET tdMode == ReadBytes(ordType.rest, 1) IN IF ~tdMode.ok THEN Fail ELSE
    LET szExponent == ReadBytes(tdMode.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(szExponent.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(szMantissa.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET pxMantissa == ReadBytes(pxExponent.rest, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(pxMantissa.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET expTime == ReadBytes(clOrdId.rest, 8) IN IF ~expTime.ok THEN Fail ELSE
    LET tag == ReadBytes(expTime.rest, 8) IN IF ~tag.ok THEN Fail ELSE
    LET rpiTakerAccess == ReadBytes(tag.rest, 1) IN IF ~rpiTakerAccess.ok THEN Fail ELSE
    Ok([ id             |-> id.value,
         instIdCode     |-> instIdCode.value,
         side           |-> side.value,
         ordType        |-> ordType.value,
         tdMode         |-> tdMode.value,
         szExponent     |-> szExponent.value,
         szMantissa     |-> szMantissa.value,
         pxExponent     |-> pxExponent.value,
         pxMantissa     |-> pxMantissa.value,
         clOrdId        |-> clOrdId.value,
         expTime        |-> expTime.value,
         tag            |-> tag.value,
         rpiTakerAccess |-> rpiTakerAccess.value ], rpiTakerAccess.rest)

ZeroPlaceOrderMessage ==
    [ id             |-> [i \in 1 .. 8 |-> 0],
      instIdCode     |-> [i \in 1 .. 8 |-> 0],
      side           |-> [i \in 1 .. 1 |-> 0],
      ordType        |-> [i \in 1 .. 1 |-> 0],
      tdMode         |-> [i \in 1 .. 1 |-> 0],
      szExponent     |-> [i \in 1 .. 1 |-> 0],
      szMantissa     |-> [i \in 1 .. 8 |-> 0],
      pxExponent     |-> [i \in 1 .. 1 |-> 0],
      pxMantissa     |-> [i \in 1 .. 8 |-> 0],
      clOrdId        |-> [i \in 1 .. 8 |-> 0],
      expTime        |-> [i \in 1 .. 8 |-> 0],
      tag            |-> [i \in 1 .. 8 |-> 0],
      rpiTakerAccess |-> [i \in 1 .. 1 |-> 0] ]

(* Place Order Message at zero, then each field in turn at the values it is checked at *)
CheckedPlaceOrderMessage ==
    { ZeroPlaceOrderMessage }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.tdMode = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.szExponent = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.expTime = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.tag = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderMessage EXCEPT !.rpiTakerAccess = one] : one \in Sample(1) }

(***************************************************************************)
(* Place Order Response Message: 72 bytes                                  *)
(***************************************************************************)

PlaceOrderResponseMessage ==
    [ id         : Sample(8),
      code       : Sample(4),
      subCode    : Sample(4),
      ordId      : Sample(8),
      instIdCode : Sample(8),
      tsOptional : Sample(8),
      clOrdId    : Sample(8),
      tag        : Sample(8),
      inTime     : Sample(8),
      outTime    : Sample(8) ]

EncodePlaceOrderResponseMessage(message) ==
    message.id
        \o message.code
        \o message.subCode
        \o message.ordId
        \o message.instIdCode
        \o message.tsOptional
        \o message.clOrdId
        \o message.tag
        \o message.inTime
        \o message.outTime

DecodePlaceOrderResponseMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET code == ReadBytes(id.rest, 4) IN IF ~code.ok THEN Fail ELSE
    LET subCode == ReadBytes(code.rest, 4) IN IF ~subCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(subCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET instIdCode == ReadBytes(ordId.rest, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsOptional == ReadBytes(instIdCode.rest, 8) IN IF ~tsOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(tsOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET tag == ReadBytes(clOrdId.rest, 8) IN IF ~tag.ok THEN Fail ELSE
    LET inTime == ReadBytes(tag.rest, 8) IN IF ~inTime.ok THEN Fail ELSE
    LET outTime == ReadBytes(inTime.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    Ok([ id         |-> id.value,
         code       |-> code.value,
         subCode    |-> subCode.value,
         ordId      |-> ordId.value,
         instIdCode |-> instIdCode.value,
         tsOptional |-> tsOptional.value,
         clOrdId    |-> clOrdId.value,
         tag        |-> tag.value,
         inTime     |-> inTime.value,
         outTime    |-> outTime.value ], outTime.rest)

ZeroPlaceOrderResponseMessage ==
    [ id         |-> [i \in 1 .. 8 |-> 0],
      code       |-> [i \in 1 .. 4 |-> 0],
      subCode    |-> [i \in 1 .. 4 |-> 0],
      ordId      |-> [i \in 1 .. 8 |-> 0],
      instIdCode |-> [i \in 1 .. 8 |-> 0],
      tsOptional |-> [i \in 1 .. 8 |-> 0],
      clOrdId    |-> [i \in 1 .. 8 |-> 0],
      tag        |-> [i \in 1 .. 8 |-> 0],
      inTime     |-> [i \in 1 .. 8 |-> 0],
      outTime    |-> [i \in 1 .. 8 |-> 0] ]

(* Place Order Response Message at zero, then each field in turn at the values it is checked at *)
CheckedPlaceOrderResponseMessage ==
    { ZeroPlaceOrderResponseMessage }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.code = one] : one \in Sample(4) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.subCode = one] : one \in Sample(4) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.tsOptional = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.tag = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.inTime = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrderResponseMessage EXCEPT !.outTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Place Orders Group: 46 bytes                                            *)
(***************************************************************************)

PlaceOrdersGroup ==
    [ instIdCode     : Sample(8),
      side           : Sample(1),
      ordType        : Sample(1),
      tdMode         : Sample(1),
      szExponent     : Sample(1),
      szMantissa     : Sample(8),
      pxExponent     : Sample(1),
      pxMantissa     : Sample(8),
      clOrdId        : Sample(8),
      tag            : Sample(8),
      rpiTakerAccess : Sample(1) ]

EncodePlaceOrdersGroup(message) ==
    message.instIdCode
        \o message.side
        \o message.ordType
        \o message.tdMode
        \o message.szExponent
        \o message.szMantissa
        \o message.pxExponent
        \o message.pxMantissa
        \o message.clOrdId
        \o message.tag
        \o message.rpiTakerAccess

DecodePlaceOrdersGroup(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET side == ReadBytes(instIdCode.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET ordType == ReadBytes(side.rest, 1) IN IF ~ordType.ok THEN Fail ELSE
    LET tdMode == ReadBytes(ordType.rest, 1) IN IF ~tdMode.ok THEN Fail ELSE
    LET szExponent == ReadBytes(tdMode.rest, 1) IN IF ~szExponent.ok THEN Fail ELSE
    LET szMantissa == ReadBytes(szExponent.rest, 8) IN IF ~szMantissa.ok THEN Fail ELSE
    LET pxExponent == ReadBytes(szMantissa.rest, 1) IN IF ~pxExponent.ok THEN Fail ELSE
    LET pxMantissa == ReadBytes(pxExponent.rest, 8) IN IF ~pxMantissa.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(pxMantissa.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET tag == ReadBytes(clOrdId.rest, 8) IN IF ~tag.ok THEN Fail ELSE
    LET rpiTakerAccess == ReadBytes(tag.rest, 1) IN IF ~rpiTakerAccess.ok THEN Fail ELSE
    Ok([ instIdCode     |-> instIdCode.value,
         side           |-> side.value,
         ordType        |-> ordType.value,
         tdMode         |-> tdMode.value,
         szExponent     |-> szExponent.value,
         szMantissa     |-> szMantissa.value,
         pxExponent     |-> pxExponent.value,
         pxMantissa     |-> pxMantissa.value,
         clOrdId        |-> clOrdId.value,
         tag            |-> tag.value,
         rpiTakerAccess |-> rpiTakerAccess.value ], rpiTakerAccess.rest)

ZeroPlaceOrdersGroup ==
    [ instIdCode     |-> [i \in 1 .. 8 |-> 0],
      side           |-> [i \in 1 .. 1 |-> 0],
      ordType        |-> [i \in 1 .. 1 |-> 0],
      tdMode         |-> [i \in 1 .. 1 |-> 0],
      szExponent     |-> [i \in 1 .. 1 |-> 0],
      szMantissa     |-> [i \in 1 .. 8 |-> 0],
      pxExponent     |-> [i \in 1 .. 1 |-> 0],
      pxMantissa     |-> [i \in 1 .. 8 |-> 0],
      clOrdId        |-> [i \in 1 .. 8 |-> 0],
      tag            |-> [i \in 1 .. 8 |-> 0],
      rpiTakerAccess |-> [i \in 1 .. 1 |-> 0] ]

(* Place Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedPlaceOrdersGroup ==
    { ZeroPlaceOrdersGroup }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.ordType = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.tdMode = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.szExponent = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.szMantissa = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.pxExponent = one] : one \in Sample(1) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.pxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.tag = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersGroup EXCEPT !.rpiTakerAccess = one] : one \in Sample(1) }

(* A run of Place Orders Group, written one after another *)
RECURSIVE EncodePlaceOrdersGroupList(_)
EncodePlaceOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePlaceOrdersGroup(Head(messages)) \o EncodePlaceOrdersGroupList(Tail(messages))

(* As many Place Orders Group as the field that counts them says *)
RECURSIVE ReadPlaceOrdersGroupList(_, _)
ReadPlaceOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePlaceOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPlaceOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Place Orders Group of each kind, for the lists that carry them *)
OnePlaceOrdersGroup == { ZeroPlaceOrdersGroup }

(***************************************************************************)
(* Place Orders Groups                                                     *)
(***************************************************************************)

PlaceOrdersGroups ==
    [ blockLength      : Sample(2),
      placeOrdersGroup : SampleLists(OnePlaceOrdersGroup) ]

EncodePlaceOrdersGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.placeOrdersGroup), 2)
        \o EncodePlaceOrdersGroupList(message.placeOrdersGroup)

DecodePlaceOrdersGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET placeOrdersGroup == ReadPlaceOrdersGroupList(numInGroup.rest, numInGroup.value) IN IF ~placeOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         placeOrdersGroup |-> placeOrdersGroup.value ], placeOrdersGroup.rest)

ZeroPlaceOrdersGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      placeOrdersGroup |-> << >> ]

(* Place Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedPlaceOrdersGroups ==
    { ZeroPlaceOrdersGroups }
        \cup { [ZeroPlaceOrdersGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroPlaceOrdersGroups EXCEPT !.placeOrdersGroup = one] : one \in SampleLists(OnePlaceOrdersGroup) }

(***************************************************************************)
(* Place Orders Message                                                    *)
(***************************************************************************)

PlaceOrdersMessage ==
    [ id                : Sample(8),
      expTime           : Sample(8),
      placeOrdersGroups : PlaceOrdersGroups ]

EncodePlaceOrdersMessage(message) ==
    message.id
        \o message.expTime
        \o EncodePlaceOrdersGroups(message.placeOrdersGroups)

DecodePlaceOrdersMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET expTime == ReadBytes(id.rest, 8) IN IF ~expTime.ok THEN Fail ELSE
    LET placeOrdersGroups == DecodePlaceOrdersGroups(expTime.rest) IN IF ~placeOrdersGroups.ok THEN Fail ELSE
    Ok([ id                |-> id.value,
         expTime           |-> expTime.value,
         placeOrdersGroups |-> placeOrdersGroups.value ], placeOrdersGroups.rest)

ZeroPlaceOrdersMessage ==
    [ id                |-> [i \in 1 .. 8 |-> 0],
      expTime           |-> [i \in 1 .. 8 |-> 0],
      placeOrdersGroups |-> ZeroPlaceOrdersGroups ]

(* Place Orders Message at zero, then each field in turn at the values it is checked at *)
CheckedPlaceOrdersMessage ==
    { ZeroPlaceOrdersMessage }
        \cup { [ZeroPlaceOrdersMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersMessage EXCEPT !.expTime = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersMessage EXCEPT !.placeOrdersGroups = one] : one \in CheckedPlaceOrdersGroups }

(***************************************************************************)
(* Place Orders Response Group: 64 bytes                                   *)
(***************************************************************************)

PlaceOrdersResponseGroup ==
    [ sCode      : Sample(4),
      subCode    : Sample(4),
      ordId      : Sample(8),
      instIdCode : Sample(8),
      tsOptional : Sample(8),
      clOrdId    : Sample(8),
      tag        : Sample(8),
      inTime     : Sample(8),
      outTime    : Sample(8) ]

EncodePlaceOrdersResponseGroup(message) ==
    message.sCode
        \o message.subCode
        \o message.ordId
        \o message.instIdCode
        \o message.tsOptional
        \o message.clOrdId
        \o message.tag
        \o message.inTime
        \o message.outTime

DecodePlaceOrdersResponseGroup(bytes) ==
    LET sCode == ReadBytes(bytes, 4) IN IF ~sCode.ok THEN Fail ELSE
    LET subCode == ReadBytes(sCode.rest, 4) IN IF ~subCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(subCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET instIdCode == ReadBytes(ordId.rest, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET tsOptional == ReadBytes(instIdCode.rest, 8) IN IF ~tsOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(tsOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET tag == ReadBytes(clOrdId.rest, 8) IN IF ~tag.ok THEN Fail ELSE
    LET inTime == ReadBytes(tag.rest, 8) IN IF ~inTime.ok THEN Fail ELSE
    LET outTime == ReadBytes(inTime.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    Ok([ sCode      |-> sCode.value,
         subCode    |-> subCode.value,
         ordId      |-> ordId.value,
         instIdCode |-> instIdCode.value,
         tsOptional |-> tsOptional.value,
         clOrdId    |-> clOrdId.value,
         tag        |-> tag.value,
         inTime     |-> inTime.value,
         outTime    |-> outTime.value ], outTime.rest)

ZeroPlaceOrdersResponseGroup ==
    [ sCode      |-> [i \in 1 .. 4 |-> 0],
      subCode    |-> [i \in 1 .. 4 |-> 0],
      ordId      |-> [i \in 1 .. 8 |-> 0],
      instIdCode |-> [i \in 1 .. 8 |-> 0],
      tsOptional |-> [i \in 1 .. 8 |-> 0],
      clOrdId    |-> [i \in 1 .. 8 |-> 0],
      tag        |-> [i \in 1 .. 8 |-> 0],
      inTime     |-> [i \in 1 .. 8 |-> 0],
      outTime    |-> [i \in 1 .. 8 |-> 0] ]

(* Place Orders Response Group at zero, then each field in turn at the values it is checked at *)
CheckedPlaceOrdersResponseGroup ==
    { ZeroPlaceOrdersResponseGroup }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.sCode = one] : one \in Sample(4) }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.subCode = one] : one \in Sample(4) }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.tsOptional = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.tag = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.inTime = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersResponseGroup EXCEPT !.outTime = one] : one \in Sample(8) }

(* A run of Place Orders Response Group, written one after another *)
RECURSIVE EncodePlaceOrdersResponseGroupList(_)
EncodePlaceOrdersResponseGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePlaceOrdersResponseGroup(Head(messages)) \o EncodePlaceOrdersResponseGroupList(Tail(messages))

(* As many Place Orders Response Group as the field that counts them says *)
RECURSIVE ReadPlaceOrdersResponseGroupList(_, _)
ReadPlaceOrdersResponseGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePlaceOrdersResponseGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPlaceOrdersResponseGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Place Orders Response Group of each kind, for the lists that carry them *)
OnePlaceOrdersResponseGroup == { ZeroPlaceOrdersResponseGroup }

(***************************************************************************)
(* Place Orders Response Groups                                            *)
(***************************************************************************)

PlaceOrdersResponseGroups ==
    [ blockLength              : Sample(2),
      placeOrdersResponseGroup : SampleLists(OnePlaceOrdersResponseGroup) ]

EncodePlaceOrdersResponseGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.placeOrdersResponseGroup), 2)
        \o EncodePlaceOrdersResponseGroupList(message.placeOrdersResponseGroup)

DecodePlaceOrdersResponseGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET placeOrdersResponseGroup == ReadPlaceOrdersResponseGroupList(numInGroup.rest, numInGroup.value) IN IF ~placeOrdersResponseGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         placeOrdersResponseGroup |-> placeOrdersResponseGroup.value ], placeOrdersResponseGroup.rest)

ZeroPlaceOrdersResponseGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      placeOrdersResponseGroup |-> << >> ]

(* Place Orders Response Groups at zero, then each field in turn at the values it is checked at *)
CheckedPlaceOrdersResponseGroups ==
    { ZeroPlaceOrdersResponseGroups }
        \cup { [ZeroPlaceOrdersResponseGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroPlaceOrdersResponseGroups EXCEPT !.placeOrdersResponseGroup = one] : one \in SampleLists(OnePlaceOrdersResponseGroup) }

(***************************************************************************)
(* Place Orders Response Message                                           *)
(***************************************************************************)

PlaceOrdersResponseMessage ==
    [ id                        : Sample(8),
      code                      : Sample(4),
      placeOrdersResponseGroups : PlaceOrdersResponseGroups ]

EncodePlaceOrdersResponseMessage(message) ==
    message.id
        \o message.code
        \o EncodePlaceOrdersResponseGroups(message.placeOrdersResponseGroups)

DecodePlaceOrdersResponseMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET code == ReadBytes(id.rest, 4) IN IF ~code.ok THEN Fail ELSE
    LET placeOrdersResponseGroups == DecodePlaceOrdersResponseGroups(code.rest) IN IF ~placeOrdersResponseGroups.ok THEN Fail ELSE
    Ok([ id                        |-> id.value,
         code                      |-> code.value,
         placeOrdersResponseGroups |-> placeOrdersResponseGroups.value ], placeOrdersResponseGroups.rest)

ZeroPlaceOrdersResponseMessage ==
    [ id                        |-> [i \in 1 .. 8 |-> 0],
      code                      |-> [i \in 1 .. 4 |-> 0],
      placeOrdersResponseGroups |-> ZeroPlaceOrdersResponseGroups ]

(* Place Orders Response Message at zero, then each field in turn at the values it is checked at *)
CheckedPlaceOrdersResponseMessage ==
    { ZeroPlaceOrdersResponseMessage }
        \cup { [ZeroPlaceOrdersResponseMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroPlaceOrdersResponseMessage EXCEPT !.code = one] : one \in Sample(4) }
        \cup { [ZeroPlaceOrdersResponseMessage EXCEPT !.placeOrdersResponseGroups = one] : one \in CheckedPlaceOrdersResponseGroups }

(***************************************************************************)
(* Amend Order Message: 67 bytes                                           *)
(***************************************************************************)

AmendOrderMessage ==
    [ id             : Sample(8),
      instIdCode     : Sample(8),
      ordId          : Sample(8),
      clOrdId        : Sample(8),
      newSzExponent  : Sample(1),
      newSzMantissa  : Sample(8),
      newPxExponent  : Sample(1),
      newPxMantissa  : Sample(8),
      reqId          : Sample(8),
      expTime        : Sample(8),
      rpiTakerAccess : Sample(1) ]

EncodeAmendOrderMessage(message) ==
    message.id
        \o message.instIdCode
        \o message.ordId
        \o message.clOrdId
        \o message.newSzExponent
        \o message.newSzMantissa
        \o message.newPxExponent
        \o message.newPxMantissa
        \o message.reqId
        \o message.expTime
        \o message.rpiTakerAccess

DecodeAmendOrderMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET instIdCode == ReadBytes(id.rest, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(instIdCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(ordId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET newSzExponent == ReadBytes(clOrdId.rest, 1) IN IF ~newSzExponent.ok THEN Fail ELSE
    LET newSzMantissa == ReadBytes(newSzExponent.rest, 8) IN IF ~newSzMantissa.ok THEN Fail ELSE
    LET newPxExponent == ReadBytes(newSzMantissa.rest, 1) IN IF ~newPxExponent.ok THEN Fail ELSE
    LET newPxMantissa == ReadBytes(newPxExponent.rest, 8) IN IF ~newPxMantissa.ok THEN Fail ELSE
    LET reqId == ReadBytes(newPxMantissa.rest, 8) IN IF ~reqId.ok THEN Fail ELSE
    LET expTime == ReadBytes(reqId.rest, 8) IN IF ~expTime.ok THEN Fail ELSE
    LET rpiTakerAccess == ReadBytes(expTime.rest, 1) IN IF ~rpiTakerAccess.ok THEN Fail ELSE
    Ok([ id             |-> id.value,
         instIdCode     |-> instIdCode.value,
         ordId          |-> ordId.value,
         clOrdId        |-> clOrdId.value,
         newSzExponent  |-> newSzExponent.value,
         newSzMantissa  |-> newSzMantissa.value,
         newPxExponent  |-> newPxExponent.value,
         newPxMantissa  |-> newPxMantissa.value,
         reqId          |-> reqId.value,
         expTime        |-> expTime.value,
         rpiTakerAccess |-> rpiTakerAccess.value ], rpiTakerAccess.rest)

ZeroAmendOrderMessage ==
    [ id             |-> [i \in 1 .. 8 |-> 0],
      instIdCode     |-> [i \in 1 .. 8 |-> 0],
      ordId          |-> [i \in 1 .. 8 |-> 0],
      clOrdId        |-> [i \in 1 .. 8 |-> 0],
      newSzExponent  |-> [i \in 1 .. 1 |-> 0],
      newSzMantissa  |-> [i \in 1 .. 8 |-> 0],
      newPxExponent  |-> [i \in 1 .. 1 |-> 0],
      newPxMantissa  |-> [i \in 1 .. 8 |-> 0],
      reqId          |-> [i \in 1 .. 8 |-> 0],
      expTime        |-> [i \in 1 .. 8 |-> 0],
      rpiTakerAccess |-> [i \in 1 .. 1 |-> 0] ]

(* Amend Order Message at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrderMessage ==
    { ZeroAmendOrderMessage }
        \cup { [ZeroAmendOrderMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.newSzExponent = one] : one \in Sample(1) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.newSzMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.newPxExponent = one] : one \in Sample(1) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.newPxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.reqId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.expTime = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderMessage EXCEPT !.rpiTakerAccess = one] : one \in Sample(1) }

(***************************************************************************)
(* Amend Order Response Message: 64 bytes                                  *)
(***************************************************************************)

AmendOrderResponseMessage ==
    [ id           : Sample(8),
      codeOptional : Sample(4),
      subCode      : Sample(4),
      ordId        : Sample(8),
      reqId        : Sample(8),
      tsOptional   : Sample(8),
      clOrdId      : Sample(8),
      inTime       : Sample(8),
      outTime      : Sample(8) ]

EncodeAmendOrderResponseMessage(message) ==
    message.id
        \o message.codeOptional
        \o message.subCode
        \o message.ordId
        \o message.reqId
        \o message.tsOptional
        \o message.clOrdId
        \o message.inTime
        \o message.outTime

DecodeAmendOrderResponseMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET codeOptional == ReadBytes(id.rest, 4) IN IF ~codeOptional.ok THEN Fail ELSE
    LET subCode == ReadBytes(codeOptional.rest, 4) IN IF ~subCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(subCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET reqId == ReadBytes(ordId.rest, 8) IN IF ~reqId.ok THEN Fail ELSE
    LET tsOptional == ReadBytes(reqId.rest, 8) IN IF ~tsOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(tsOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET inTime == ReadBytes(clOrdId.rest, 8) IN IF ~inTime.ok THEN Fail ELSE
    LET outTime == ReadBytes(inTime.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    Ok([ id           |-> id.value,
         codeOptional |-> codeOptional.value,
         subCode      |-> subCode.value,
         ordId        |-> ordId.value,
         reqId        |-> reqId.value,
         tsOptional   |-> tsOptional.value,
         clOrdId      |-> clOrdId.value,
         inTime       |-> inTime.value,
         outTime      |-> outTime.value ], outTime.rest)

ZeroAmendOrderResponseMessage ==
    [ id           |-> [i \in 1 .. 8 |-> 0],
      codeOptional |-> [i \in 1 .. 4 |-> 0],
      subCode      |-> [i \in 1 .. 4 |-> 0],
      ordId        |-> [i \in 1 .. 8 |-> 0],
      reqId        |-> [i \in 1 .. 8 |-> 0],
      tsOptional   |-> [i \in 1 .. 8 |-> 0],
      clOrdId      |-> [i \in 1 .. 8 |-> 0],
      inTime       |-> [i \in 1 .. 8 |-> 0],
      outTime      |-> [i \in 1 .. 8 |-> 0] ]

(* Amend Order Response Message at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrderResponseMessage ==
    { ZeroAmendOrderResponseMessage }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.codeOptional = one] : one \in Sample(4) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.subCode = one] : one \in Sample(4) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.reqId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.tsOptional = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.inTime = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrderResponseMessage EXCEPT !.outTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Amend Orders Group: 51 bytes                                            *)
(***************************************************************************)

AmendOrdersGroup ==
    [ instIdCode     : Sample(8),
      ordId          : Sample(8),
      clOrdId        : Sample(8),
      newSzExponent  : Sample(1),
      newSzMantissa  : Sample(8),
      newPxExponent  : Sample(1),
      newPxMantissa  : Sample(8),
      reqId          : Sample(8),
      rpiTakerAccess : Sample(1) ]

EncodeAmendOrdersGroup(message) ==
    message.instIdCode
        \o message.ordId
        \o message.clOrdId
        \o message.newSzExponent
        \o message.newSzMantissa
        \o message.newPxExponent
        \o message.newPxMantissa
        \o message.reqId
        \o message.rpiTakerAccess

DecodeAmendOrdersGroup(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(instIdCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(ordId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET newSzExponent == ReadBytes(clOrdId.rest, 1) IN IF ~newSzExponent.ok THEN Fail ELSE
    LET newSzMantissa == ReadBytes(newSzExponent.rest, 8) IN IF ~newSzMantissa.ok THEN Fail ELSE
    LET newPxExponent == ReadBytes(newSzMantissa.rest, 1) IN IF ~newPxExponent.ok THEN Fail ELSE
    LET newPxMantissa == ReadBytes(newPxExponent.rest, 8) IN IF ~newPxMantissa.ok THEN Fail ELSE
    LET reqId == ReadBytes(newPxMantissa.rest, 8) IN IF ~reqId.ok THEN Fail ELSE
    LET rpiTakerAccess == ReadBytes(reqId.rest, 1) IN IF ~rpiTakerAccess.ok THEN Fail ELSE
    Ok([ instIdCode     |-> instIdCode.value,
         ordId          |-> ordId.value,
         clOrdId        |-> clOrdId.value,
         newSzExponent  |-> newSzExponent.value,
         newSzMantissa  |-> newSzMantissa.value,
         newPxExponent  |-> newPxExponent.value,
         newPxMantissa  |-> newPxMantissa.value,
         reqId          |-> reqId.value,
         rpiTakerAccess |-> rpiTakerAccess.value ], rpiTakerAccess.rest)

ZeroAmendOrdersGroup ==
    [ instIdCode     |-> [i \in 1 .. 8 |-> 0],
      ordId          |-> [i \in 1 .. 8 |-> 0],
      clOrdId        |-> [i \in 1 .. 8 |-> 0],
      newSzExponent  |-> [i \in 1 .. 1 |-> 0],
      newSzMantissa  |-> [i \in 1 .. 8 |-> 0],
      newPxExponent  |-> [i \in 1 .. 1 |-> 0],
      newPxMantissa  |-> [i \in 1 .. 8 |-> 0],
      reqId          |-> [i \in 1 .. 8 |-> 0],
      rpiTakerAccess |-> [i \in 1 .. 1 |-> 0] ]

(* Amend Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrdersGroup ==
    { ZeroAmendOrdersGroup }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.newSzExponent = one] : one \in Sample(1) }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.newSzMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.newPxExponent = one] : one \in Sample(1) }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.newPxMantissa = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.reqId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersGroup EXCEPT !.rpiTakerAccess = one] : one \in Sample(1) }

(* A run of Amend Orders Group, written one after another *)
RECURSIVE EncodeAmendOrdersGroupList(_)
EncodeAmendOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAmendOrdersGroup(Head(messages)) \o EncodeAmendOrdersGroupList(Tail(messages))

(* As many Amend Orders Group as the field that counts them says *)
RECURSIVE ReadAmendOrdersGroupList(_, _)
ReadAmendOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAmendOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAmendOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Amend Orders Group of each kind, for the lists that carry them *)
OneAmendOrdersGroup == { ZeroAmendOrdersGroup }

(***************************************************************************)
(* Amend Orders Groups                                                     *)
(***************************************************************************)

AmendOrdersGroups ==
    [ blockLength      : Sample(2),
      amendOrdersGroup : SampleLists(OneAmendOrdersGroup) ]

EncodeAmendOrdersGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.amendOrdersGroup), 2)
        \o EncodeAmendOrdersGroupList(message.amendOrdersGroup)

DecodeAmendOrdersGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET amendOrdersGroup == ReadAmendOrdersGroupList(numInGroup.rest, numInGroup.value) IN IF ~amendOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         amendOrdersGroup |-> amendOrdersGroup.value ], amendOrdersGroup.rest)

ZeroAmendOrdersGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      amendOrdersGroup |-> << >> ]

(* Amend Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrdersGroups ==
    { ZeroAmendOrdersGroups }
        \cup { [ZeroAmendOrdersGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAmendOrdersGroups EXCEPT !.amendOrdersGroup = one] : one \in SampleLists(OneAmendOrdersGroup) }

(***************************************************************************)
(* Amend Orders Message                                                    *)
(***************************************************************************)

AmendOrdersMessage ==
    [ id                : Sample(8),
      expTime           : Sample(8),
      amendOrdersGroups : AmendOrdersGroups ]

EncodeAmendOrdersMessage(message) ==
    message.id
        \o message.expTime
        \o EncodeAmendOrdersGroups(message.amendOrdersGroups)

DecodeAmendOrdersMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET expTime == ReadBytes(id.rest, 8) IN IF ~expTime.ok THEN Fail ELSE
    LET amendOrdersGroups == DecodeAmendOrdersGroups(expTime.rest) IN IF ~amendOrdersGroups.ok THEN Fail ELSE
    Ok([ id                |-> id.value,
         expTime           |-> expTime.value,
         amendOrdersGroups |-> amendOrdersGroups.value ], amendOrdersGroups.rest)

ZeroAmendOrdersMessage ==
    [ id                |-> [i \in 1 .. 8 |-> 0],
      expTime           |-> [i \in 1 .. 8 |-> 0],
      amendOrdersGroups |-> ZeroAmendOrdersGroups ]

(* Amend Orders Message at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrdersMessage ==
    { ZeroAmendOrdersMessage }
        \cup { [ZeroAmendOrdersMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersMessage EXCEPT !.expTime = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersMessage EXCEPT !.amendOrdersGroups = one] : one \in CheckedAmendOrdersGroups }

(***************************************************************************)
(* Amend Orders Response Group: 56 bytes                                   *)
(***************************************************************************)

AmendOrdersResponseGroup ==
    [ sCode   : Sample(4),
      subCode : Sample(4),
      ordId   : Sample(8),
      reqId   : Sample(8),
      ts      : Sample(8),
      clOrdId : Sample(8),
      inTime  : Sample(8),
      outTime : Sample(8) ]

EncodeAmendOrdersResponseGroup(message) ==
    message.sCode
        \o message.subCode
        \o message.ordId
        \o message.reqId
        \o message.ts
        \o message.clOrdId
        \o message.inTime
        \o message.outTime

DecodeAmendOrdersResponseGroup(bytes) ==
    LET sCode == ReadBytes(bytes, 4) IN IF ~sCode.ok THEN Fail ELSE
    LET subCode == ReadBytes(sCode.rest, 4) IN IF ~subCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(subCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET reqId == ReadBytes(ordId.rest, 8) IN IF ~reqId.ok THEN Fail ELSE
    LET ts == ReadBytes(reqId.rest, 8) IN IF ~ts.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(ts.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET inTime == ReadBytes(clOrdId.rest, 8) IN IF ~inTime.ok THEN Fail ELSE
    LET outTime == ReadBytes(inTime.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    Ok([ sCode   |-> sCode.value,
         subCode |-> subCode.value,
         ordId   |-> ordId.value,
         reqId   |-> reqId.value,
         ts      |-> ts.value,
         clOrdId |-> clOrdId.value,
         inTime  |-> inTime.value,
         outTime |-> outTime.value ], outTime.rest)

ZeroAmendOrdersResponseGroup ==
    [ sCode   |-> [i \in 1 .. 4 |-> 0],
      subCode |-> [i \in 1 .. 4 |-> 0],
      ordId   |-> [i \in 1 .. 8 |-> 0],
      reqId   |-> [i \in 1 .. 8 |-> 0],
      ts      |-> [i \in 1 .. 8 |-> 0],
      clOrdId |-> [i \in 1 .. 8 |-> 0],
      inTime  |-> [i \in 1 .. 8 |-> 0],
      outTime |-> [i \in 1 .. 8 |-> 0] ]

(* Amend Orders Response Group at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrdersResponseGroup ==
    { ZeroAmendOrdersResponseGroup }
        \cup { [ZeroAmendOrdersResponseGroup EXCEPT !.sCode = one] : one \in Sample(4) }
        \cup { [ZeroAmendOrdersResponseGroup EXCEPT !.subCode = one] : one \in Sample(4) }
        \cup { [ZeroAmendOrdersResponseGroup EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersResponseGroup EXCEPT !.reqId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersResponseGroup EXCEPT !.ts = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersResponseGroup EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersResponseGroup EXCEPT !.inTime = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersResponseGroup EXCEPT !.outTime = one] : one \in Sample(8) }

(* A run of Amend Orders Response Group, written one after another *)
RECURSIVE EncodeAmendOrdersResponseGroupList(_)
EncodeAmendOrdersResponseGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAmendOrdersResponseGroup(Head(messages)) \o EncodeAmendOrdersResponseGroupList(Tail(messages))

(* As many Amend Orders Response Group as the field that counts them says *)
RECURSIVE ReadAmendOrdersResponseGroupList(_, _)
ReadAmendOrdersResponseGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAmendOrdersResponseGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAmendOrdersResponseGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Amend Orders Response Group of each kind, for the lists that carry them *)
OneAmendOrdersResponseGroup == { ZeroAmendOrdersResponseGroup }

(***************************************************************************)
(* Amend Orders Response Groups                                            *)
(***************************************************************************)

AmendOrdersResponseGroups ==
    [ blockLength              : Sample(2),
      amendOrdersResponseGroup : SampleLists(OneAmendOrdersResponseGroup) ]

EncodeAmendOrdersResponseGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.amendOrdersResponseGroup), 2)
        \o EncodeAmendOrdersResponseGroupList(message.amendOrdersResponseGroup)

DecodeAmendOrdersResponseGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET amendOrdersResponseGroup == ReadAmendOrdersResponseGroupList(numInGroup.rest, numInGroup.value) IN IF ~amendOrdersResponseGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         amendOrdersResponseGroup |-> amendOrdersResponseGroup.value ], amendOrdersResponseGroup.rest)

ZeroAmendOrdersResponseGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      amendOrdersResponseGroup |-> << >> ]

(* Amend Orders Response Groups at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrdersResponseGroups ==
    { ZeroAmendOrdersResponseGroups }
        \cup { [ZeroAmendOrdersResponseGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroAmendOrdersResponseGroups EXCEPT !.amendOrdersResponseGroup = one] : one \in SampleLists(OneAmendOrdersResponseGroup) }

(***************************************************************************)
(* Amend Orders Response Message                                           *)
(***************************************************************************)

AmendOrdersResponseMessage ==
    [ id                        : Sample(8),
      codeOptional              : Sample(4),
      amendOrdersResponseGroups : AmendOrdersResponseGroups ]

EncodeAmendOrdersResponseMessage(message) ==
    message.id
        \o message.codeOptional
        \o EncodeAmendOrdersResponseGroups(message.amendOrdersResponseGroups)

DecodeAmendOrdersResponseMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET codeOptional == ReadBytes(id.rest, 4) IN IF ~codeOptional.ok THEN Fail ELSE
    LET amendOrdersResponseGroups == DecodeAmendOrdersResponseGroups(codeOptional.rest) IN IF ~amendOrdersResponseGroups.ok THEN Fail ELSE
    Ok([ id                        |-> id.value,
         codeOptional              |-> codeOptional.value,
         amendOrdersResponseGroups |-> amendOrdersResponseGroups.value ], amendOrdersResponseGroups.rest)

ZeroAmendOrdersResponseMessage ==
    [ id                        |-> [i \in 1 .. 8 |-> 0],
      codeOptional              |-> [i \in 1 .. 4 |-> 0],
      amendOrdersResponseGroups |-> ZeroAmendOrdersResponseGroups ]

(* Amend Orders Response Message at zero, then each field in turn at the values it is checked at *)
CheckedAmendOrdersResponseMessage ==
    { ZeroAmendOrdersResponseMessage }
        \cup { [ZeroAmendOrdersResponseMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroAmendOrdersResponseMessage EXCEPT !.codeOptional = one] : one \in Sample(4) }
        \cup { [ZeroAmendOrdersResponseMessage EXCEPT !.amendOrdersResponseGroups = one] : one \in CheckedAmendOrdersResponseGroups }

(***************************************************************************)
(* Cancel Order Message: 32 bytes                                          *)
(***************************************************************************)

CancelOrderMessage ==
    [ id         : Sample(8),
      instIdCode : Sample(8),
      ordId      : Sample(8),
      clOrdId    : Sample(8) ]

EncodeCancelOrderMessage(message) ==
    message.id
        \o message.instIdCode
        \o message.ordId
        \o message.clOrdId

DecodeCancelOrderMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET instIdCode == ReadBytes(id.rest, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(instIdCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(ordId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    Ok([ id         |-> id.value,
         instIdCode |-> instIdCode.value,
         ordId      |-> ordId.value,
         clOrdId    |-> clOrdId.value ], clOrdId.rest)

ZeroCancelOrderMessage ==
    [ id         |-> [i \in 1 .. 8 |-> 0],
      instIdCode |-> [i \in 1 .. 8 |-> 0],
      ordId      |-> [i \in 1 .. 8 |-> 0],
      clOrdId    |-> [i \in 1 .. 8 |-> 0] ]

(* Cancel Order Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderMessage ==
    { ZeroCancelOrderMessage }
        \cup { [ZeroCancelOrderMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderMessage EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderMessage EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }

(***************************************************************************)
(* Cancel Order Response Message: 52 bytes                                 *)
(***************************************************************************)

CancelOrderResponseMessage ==
    [ id           : Sample(8),
      codeOptional : Sample(4),
      ordId        : Sample(8),
      tsOptional   : Sample(8),
      clOrdId      : Sample(8),
      inTime       : Sample(8),
      outTime      : Sample(8) ]

EncodeCancelOrderResponseMessage(message) ==
    message.id
        \o message.codeOptional
        \o message.ordId
        \o message.tsOptional
        \o message.clOrdId
        \o message.inTime
        \o message.outTime

DecodeCancelOrderResponseMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET codeOptional == ReadBytes(id.rest, 4) IN IF ~codeOptional.ok THEN Fail ELSE
    LET ordId == ReadBytes(codeOptional.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET tsOptional == ReadBytes(ordId.rest, 8) IN IF ~tsOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(tsOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET inTime == ReadBytes(clOrdId.rest, 8) IN IF ~inTime.ok THEN Fail ELSE
    LET outTime == ReadBytes(inTime.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    Ok([ id           |-> id.value,
         codeOptional |-> codeOptional.value,
         ordId        |-> ordId.value,
         tsOptional   |-> tsOptional.value,
         clOrdId      |-> clOrdId.value,
         inTime       |-> inTime.value,
         outTime      |-> outTime.value ], outTime.rest)

ZeroCancelOrderResponseMessage ==
    [ id           |-> [i \in 1 .. 8 |-> 0],
      codeOptional |-> [i \in 1 .. 4 |-> 0],
      ordId        |-> [i \in 1 .. 8 |-> 0],
      tsOptional   |-> [i \in 1 .. 8 |-> 0],
      clOrdId      |-> [i \in 1 .. 8 |-> 0],
      inTime       |-> [i \in 1 .. 8 |-> 0],
      outTime      |-> [i \in 1 .. 8 |-> 0] ]

(* Cancel Order Response Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrderResponseMessage ==
    { ZeroCancelOrderResponseMessage }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.codeOptional = one] : one \in Sample(4) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.tsOptional = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.inTime = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrderResponseMessage EXCEPT !.outTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Cancel Orders Group: 24 bytes                                           *)
(***************************************************************************)

CancelOrdersGroup ==
    [ instIdCode : Sample(8),
      ordId      : Sample(8),
      clOrdId    : Sample(8) ]

EncodeCancelOrdersGroup(message) ==
    message.instIdCode
        \o message.ordId
        \o message.clOrdId

DecodeCancelOrdersGroup(bytes) ==
    LET instIdCode == ReadBytes(bytes, 8) IN IF ~instIdCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(instIdCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(ordId.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    Ok([ instIdCode |-> instIdCode.value,
         ordId      |-> ordId.value,
         clOrdId    |-> clOrdId.value ], clOrdId.rest)

ZeroCancelOrdersGroup ==
    [ instIdCode |-> [i \in 1 .. 8 |-> 0],
      ordId      |-> [i \in 1 .. 8 |-> 0],
      clOrdId    |-> [i \in 1 .. 8 |-> 0] ]

(* Cancel Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrdersGroup ==
    { ZeroCancelOrdersGroup }
        \cup { [ZeroCancelOrdersGroup EXCEPT !.instIdCode = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrdersGroup EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrdersGroup EXCEPT !.clOrdId = one] : one \in Sample(8) }

(* A run of Cancel Orders Group, written one after another *)
RECURSIVE EncodeCancelOrdersGroupList(_)
EncodeCancelOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCancelOrdersGroup(Head(messages)) \o EncodeCancelOrdersGroupList(Tail(messages))

(* As many Cancel Orders Group as the field that counts them says *)
RECURSIVE ReadCancelOrdersGroupList(_, _)
ReadCancelOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCancelOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCancelOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cancel Orders Group of each kind, for the lists that carry them *)
OneCancelOrdersGroup == { ZeroCancelOrdersGroup }

(***************************************************************************)
(* Cancel Orders Groups                                                    *)
(***************************************************************************)

CancelOrdersGroups ==
    [ blockLength       : Sample(2),
      cancelOrdersGroup : SampleLists(OneCancelOrdersGroup) ]

EncodeCancelOrdersGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.cancelOrdersGroup), 2)
        \o EncodeCancelOrdersGroupList(message.cancelOrdersGroup)

DecodeCancelOrdersGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET cancelOrdersGroup == ReadCancelOrdersGroupList(numInGroup.rest, numInGroup.value) IN IF ~cancelOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         cancelOrdersGroup |-> cancelOrdersGroup.value ], cancelOrdersGroup.rest)

ZeroCancelOrdersGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      cancelOrdersGroup |-> << >> ]

(* Cancel Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrdersGroups ==
    { ZeroCancelOrdersGroups }
        \cup { [ZeroCancelOrdersGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroCancelOrdersGroups EXCEPT !.cancelOrdersGroup = one] : one \in SampleLists(OneCancelOrdersGroup) }

(***************************************************************************)
(* Cancel Orders Message                                                   *)
(***************************************************************************)

CancelOrdersMessage ==
    [ id                 : Sample(8),
      cancelOrdersGroups : CancelOrdersGroups ]

EncodeCancelOrdersMessage(message) ==
    message.id
        \o EncodeCancelOrdersGroups(message.cancelOrdersGroups)

DecodeCancelOrdersMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET cancelOrdersGroups == DecodeCancelOrdersGroups(id.rest) IN IF ~cancelOrdersGroups.ok THEN Fail ELSE
    Ok([ id                 |-> id.value,
         cancelOrdersGroups |-> cancelOrdersGroups.value ], cancelOrdersGroups.rest)

ZeroCancelOrdersMessage ==
    [ id                 |-> [i \in 1 .. 8 |-> 0],
      cancelOrdersGroups |-> ZeroCancelOrdersGroups ]

(* Cancel Orders Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrdersMessage ==
    { ZeroCancelOrdersMessage }
        \cup { [ZeroCancelOrdersMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrdersMessage EXCEPT !.cancelOrdersGroups = one] : one \in CheckedCancelOrdersGroups }

(***************************************************************************)
(* Cancel Orders Response Group: 44 bytes                                  *)
(***************************************************************************)

CancelOrdersResponseGroup ==
    [ sCode      : Sample(4),
      ordId      : Sample(8),
      tsOptional : Sample(8),
      clOrdId    : Sample(8),
      inTime     : Sample(8),
      outTime    : Sample(8) ]

EncodeCancelOrdersResponseGroup(message) ==
    message.sCode
        \o message.ordId
        \o message.tsOptional
        \o message.clOrdId
        \o message.inTime
        \o message.outTime

DecodeCancelOrdersResponseGroup(bytes) ==
    LET sCode == ReadBytes(bytes, 4) IN IF ~sCode.ok THEN Fail ELSE
    LET ordId == ReadBytes(sCode.rest, 8) IN IF ~ordId.ok THEN Fail ELSE
    LET tsOptional == ReadBytes(ordId.rest, 8) IN IF ~tsOptional.ok THEN Fail ELSE
    LET clOrdId == ReadBytes(tsOptional.rest, 8) IN IF ~clOrdId.ok THEN Fail ELSE
    LET inTime == ReadBytes(clOrdId.rest, 8) IN IF ~inTime.ok THEN Fail ELSE
    LET outTime == ReadBytes(inTime.rest, 8) IN IF ~outTime.ok THEN Fail ELSE
    Ok([ sCode      |-> sCode.value,
         ordId      |-> ordId.value,
         tsOptional |-> tsOptional.value,
         clOrdId    |-> clOrdId.value,
         inTime     |-> inTime.value,
         outTime    |-> outTime.value ], outTime.rest)

ZeroCancelOrdersResponseGroup ==
    [ sCode      |-> [i \in 1 .. 4 |-> 0],
      ordId      |-> [i \in 1 .. 8 |-> 0],
      tsOptional |-> [i \in 1 .. 8 |-> 0],
      clOrdId    |-> [i \in 1 .. 8 |-> 0],
      inTime     |-> [i \in 1 .. 8 |-> 0],
      outTime    |-> [i \in 1 .. 8 |-> 0] ]

(* Cancel Orders Response Group at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrdersResponseGroup ==
    { ZeroCancelOrdersResponseGroup }
        \cup { [ZeroCancelOrdersResponseGroup EXCEPT !.sCode = one] : one \in Sample(4) }
        \cup { [ZeroCancelOrdersResponseGroup EXCEPT !.ordId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrdersResponseGroup EXCEPT !.tsOptional = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrdersResponseGroup EXCEPT !.clOrdId = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrdersResponseGroup EXCEPT !.inTime = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrdersResponseGroup EXCEPT !.outTime = one] : one \in Sample(8) }

(* A run of Cancel Orders Response Group, written one after another *)
RECURSIVE EncodeCancelOrdersResponseGroupList(_)
EncodeCancelOrdersResponseGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCancelOrdersResponseGroup(Head(messages)) \o EncodeCancelOrdersResponseGroupList(Tail(messages))

(* As many Cancel Orders Response Group as the field that counts them says *)
RECURSIVE ReadCancelOrdersResponseGroupList(_, _)
ReadCancelOrdersResponseGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCancelOrdersResponseGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCancelOrdersResponseGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cancel Orders Response Group of each kind, for the lists that carry them *)
OneCancelOrdersResponseGroup == { ZeroCancelOrdersResponseGroup }

(***************************************************************************)
(* Cancel Orders Response Groups                                           *)
(***************************************************************************)

CancelOrdersResponseGroups ==
    [ blockLength               : Sample(2),
      cancelOrdersResponseGroup : SampleLists(OneCancelOrdersResponseGroup) ]

EncodeCancelOrdersResponseGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.cancelOrdersResponseGroup), 2)
        \o EncodeCancelOrdersResponseGroupList(message.cancelOrdersResponseGroup)

DecodeCancelOrdersResponseGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET cancelOrdersResponseGroup == ReadCancelOrdersResponseGroupList(numInGroup.rest, numInGroup.value) IN IF ~cancelOrdersResponseGroup.ok THEN Fail ELSE
    Ok([ blockLength               |-> blockLength.value,
         cancelOrdersResponseGroup |-> cancelOrdersResponseGroup.value ], cancelOrdersResponseGroup.rest)

ZeroCancelOrdersResponseGroups ==
    [ blockLength               |-> [i \in 1 .. 2 |-> 0],
      cancelOrdersResponseGroup |-> << >> ]

(* Cancel Orders Response Groups at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrdersResponseGroups ==
    { ZeroCancelOrdersResponseGroups }
        \cup { [ZeroCancelOrdersResponseGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroCancelOrdersResponseGroups EXCEPT !.cancelOrdersResponseGroup = one] : one \in SampleLists(OneCancelOrdersResponseGroup) }

(***************************************************************************)
(* Cancel Orders Response Message                                          *)
(***************************************************************************)

CancelOrdersResponseMessage ==
    [ id                         : Sample(8),
      codeOptional               : Sample(4),
      cancelOrdersResponseGroups : CancelOrdersResponseGroups ]

EncodeCancelOrdersResponseMessage(message) ==
    message.id
        \o message.codeOptional
        \o EncodeCancelOrdersResponseGroups(message.cancelOrdersResponseGroups)

DecodeCancelOrdersResponseMessage(bytes) ==
    LET id == ReadBytes(bytes, 8) IN IF ~id.ok THEN Fail ELSE
    LET codeOptional == ReadBytes(id.rest, 4) IN IF ~codeOptional.ok THEN Fail ELSE
    LET cancelOrdersResponseGroups == DecodeCancelOrdersResponseGroups(codeOptional.rest) IN IF ~cancelOrdersResponseGroups.ok THEN Fail ELSE
    Ok([ id                         |-> id.value,
         codeOptional               |-> codeOptional.value,
         cancelOrdersResponseGroups |-> cancelOrdersResponseGroups.value ], cancelOrdersResponseGroups.rest)

ZeroCancelOrdersResponseMessage ==
    [ id                         |-> [i \in 1 .. 8 |-> 0],
      codeOptional               |-> [i \in 1 .. 4 |-> 0],
      cancelOrdersResponseGroups |-> ZeroCancelOrdersResponseGroups ]

(* Cancel Orders Response Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelOrdersResponseMessage ==
    { ZeroCancelOrdersResponseMessage }
        \cup { [ZeroCancelOrdersResponseMessage EXCEPT !.id = one] : one \in Sample(8) }
        \cup { [ZeroCancelOrdersResponseMessage EXCEPT !.codeOptional = one] : one \in Sample(4) }
        \cup { [ZeroCancelOrdersResponseMessage EXCEPT !.cancelOrdersResponseGroups = one] : one \in CheckedCancelOrdersResponseGroups }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

PlaceOrderMessageCode == 1  \* 0x01
PlaceOrderResponseMessageCode == 2  \* 0x02
PlaceOrdersMessageCode == 3  \* 0x03
PlaceOrdersResponseMessageCode == 4  \* 0x04
AmendOrderMessageCode == 5  \* 0x05
AmendOrderResponseMessageCode == 6  \* 0x06
AmendOrdersMessageCode == 7  \* 0x07
AmendOrdersResponseMessageCode == 8  \* 0x08
CancelOrderMessageCode == 9  \* 0x09
CancelOrderResponseMessageCode == 10  \* 0x0a
CancelOrdersMessageCode == 11  \* 0x0b
CancelOrdersResponseMessageCode == 12  \* 0x0c

Payload ==
    [ tag : {PlaceOrderMessageCode}, body : PlaceOrderMessage ]
        \cup [ tag : {PlaceOrderResponseMessageCode}, body : PlaceOrderResponseMessage ]
        \cup [ tag : {PlaceOrdersMessageCode}, body : PlaceOrdersMessage ]
        \cup [ tag : {PlaceOrdersResponseMessageCode}, body : PlaceOrdersResponseMessage ]
        \cup [ tag : {AmendOrderMessageCode}, body : AmendOrderMessage ]
        \cup [ tag : {AmendOrderResponseMessageCode}, body : AmendOrderResponseMessage ]
        \cup [ tag : {AmendOrdersMessageCode}, body : AmendOrdersMessage ]
        \cup [ tag : {AmendOrdersResponseMessageCode}, body : AmendOrdersResponseMessage ]
        \cup [ tag : {CancelOrderMessageCode}, body : CancelOrderMessage ]
        \cup [ tag : {CancelOrderResponseMessageCode}, body : CancelOrderResponseMessage ]
        \cup [ tag : {CancelOrdersMessageCode}, body : CancelOrdersMessage ]
        \cup [ tag : {CancelOrdersResponseMessageCode}, body : CancelOrdersResponseMessage ]

EncodePayload(message) ==
    CASE message.tag = PlaceOrderMessageCode -> EncodePlaceOrderMessage(message.body)
      [] message.tag = PlaceOrderResponseMessageCode -> EncodePlaceOrderResponseMessage(message.body)
      [] message.tag = PlaceOrdersMessageCode -> EncodePlaceOrdersMessage(message.body)
      [] message.tag = PlaceOrdersResponseMessageCode -> EncodePlaceOrdersResponseMessage(message.body)
      [] message.tag = AmendOrderMessageCode -> EncodeAmendOrderMessage(message.body)
      [] message.tag = AmendOrderResponseMessageCode -> EncodeAmendOrderResponseMessage(message.body)
      [] message.tag = AmendOrdersMessageCode -> EncodeAmendOrdersMessage(message.body)
      [] message.tag = AmendOrdersResponseMessageCode -> EncodeAmendOrdersResponseMessage(message.body)
      [] message.tag = CancelOrderMessageCode -> EncodeCancelOrderMessage(message.body)
      [] message.tag = CancelOrderResponseMessageCode -> EncodeCancelOrderResponseMessage(message.body)
      [] message.tag = CancelOrdersMessageCode -> EncodeCancelOrdersMessage(message.body)
      [] message.tag = CancelOrdersResponseMessageCode -> EncodeCancelOrdersResponseMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = PlaceOrderMessageCode -> DecodePlaceOrderMessage(bytes)
              [] tag = PlaceOrderResponseMessageCode -> DecodePlaceOrderResponseMessage(bytes)
              [] tag = PlaceOrdersMessageCode -> DecodePlaceOrdersMessage(bytes)
              [] tag = PlaceOrdersResponseMessageCode -> DecodePlaceOrdersResponseMessage(bytes)
              [] tag = AmendOrderMessageCode -> DecodeAmendOrderMessage(bytes)
              [] tag = AmendOrderResponseMessageCode -> DecodeAmendOrderResponseMessage(bytes)
              [] tag = AmendOrdersMessageCode -> DecodeAmendOrdersMessage(bytes)
              [] tag = AmendOrdersResponseMessageCode -> DecodeAmendOrdersResponseMessage(bytes)
              [] tag = CancelOrderMessageCode -> DecodeCancelOrderMessage(bytes)
              [] tag = CancelOrderResponseMessageCode -> DecodeCancelOrderResponseMessage(bytes)
              [] tag = CancelOrdersMessageCode -> DecodeCancelOrdersMessage(bytes)
              [] tag = CancelOrdersResponseMessageCode -> DecodeCancelOrdersResponseMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> PlaceOrderMessageCode, body |-> ZeroPlaceOrderMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> PlaceOrderMessageCode, body |-> one] : one \in CheckedPlaceOrderMessage }
        \cup { [tag |-> PlaceOrderResponseMessageCode, body |-> one] : one \in CheckedPlaceOrderResponseMessage }
        \cup { [tag |-> PlaceOrdersMessageCode, body |-> one] : one \in CheckedPlaceOrdersMessage }
        \cup { [tag |-> PlaceOrdersResponseMessageCode, body |-> one] : one \in CheckedPlaceOrdersResponseMessage }
        \cup { [tag |-> AmendOrderMessageCode, body |-> one] : one \in CheckedAmendOrderMessage }
        \cup { [tag |-> AmendOrderResponseMessageCode, body |-> one] : one \in CheckedAmendOrderResponseMessage }
        \cup { [tag |-> AmendOrdersMessageCode, body |-> one] : one \in CheckedAmendOrdersMessage }
        \cup { [tag |-> AmendOrdersResponseMessageCode, body |-> one] : one \in CheckedAmendOrdersResponseMessage }
        \cup { [tag |-> CancelOrderMessageCode, body |-> one] : one \in CheckedCancelOrderMessage }
        \cup { [tag |-> CancelOrderResponseMessageCode, body |-> one] : one \in CheckedCancelOrderResponseMessage }
        \cup { [tag |-> CancelOrdersMessageCode, body |-> one] : one \in CheckedCancelOrdersMessage }
        \cup { [tag |-> CancelOrdersResponseMessageCode, body |-> one] : one \in CheckedCancelOrdersResponseMessage }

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

(* Every Place Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPlaceOrderMessage ==
    \A message \in CheckedPlaceOrderMessage :
        LET read == DecodePlaceOrderMessage(EncodePlaceOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Place Order Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPlaceOrderResponseMessage ==
    \A message \in CheckedPlaceOrderResponseMessage :
        LET read == DecodePlaceOrderResponseMessage(EncodePlaceOrderResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Place Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripPlaceOrdersGroup ==
    \A message \in CheckedPlaceOrdersGroup :
        LET read == DecodePlaceOrdersGroup(EncodePlaceOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Place Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripPlaceOrdersGroups ==
    \A message \in CheckedPlaceOrdersGroups :
        LET read == DecodePlaceOrdersGroups(EncodePlaceOrdersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Place Orders Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPlaceOrdersMessage ==
    \A message \in CheckedPlaceOrdersMessage :
        LET read == DecodePlaceOrdersMessage(EncodePlaceOrdersMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Place Orders Response Group decodes back to what was encoded, and leaves nothing over *)
RoundTripPlaceOrdersResponseGroup ==
    \A message \in CheckedPlaceOrdersResponseGroup :
        LET read == DecodePlaceOrdersResponseGroup(EncodePlaceOrdersResponseGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Place Orders Response Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripPlaceOrdersResponseGroups ==
    \A message \in CheckedPlaceOrdersResponseGroups :
        LET read == DecodePlaceOrdersResponseGroups(EncodePlaceOrdersResponseGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Place Orders Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPlaceOrdersResponseMessage ==
    \A message \in CheckedPlaceOrdersResponseMessage :
        LET read == DecodePlaceOrdersResponseMessage(EncodePlaceOrdersResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrderMessage ==
    \A message \in CheckedAmendOrderMessage :
        LET read == DecodeAmendOrderMessage(EncodeAmendOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Order Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrderResponseMessage ==
    \A message \in CheckedAmendOrderResponseMessage :
        LET read == DecodeAmendOrderResponseMessage(EncodeAmendOrderResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrdersGroup ==
    \A message \in CheckedAmendOrdersGroup :
        LET read == DecodeAmendOrdersGroup(EncodeAmendOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrdersGroups ==
    \A message \in CheckedAmendOrdersGroups :
        LET read == DecodeAmendOrdersGroups(EncodeAmendOrdersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Orders Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrdersMessage ==
    \A message \in CheckedAmendOrdersMessage :
        LET read == DecodeAmendOrdersMessage(EncodeAmendOrdersMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Orders Response Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrdersResponseGroup ==
    \A message \in CheckedAmendOrdersResponseGroup :
        LET read == DecodeAmendOrdersResponseGroup(EncodeAmendOrdersResponseGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Orders Response Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrdersResponseGroups ==
    \A message \in CheckedAmendOrdersResponseGroups :
        LET read == DecodeAmendOrdersResponseGroups(EncodeAmendOrdersResponseGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Amend Orders Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAmendOrdersResponseMessage ==
    \A message \in CheckedAmendOrdersResponseMessage :
        LET read == DecodeAmendOrdersResponseMessage(EncodeAmendOrdersResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderMessage ==
    \A message \in CheckedCancelOrderMessage :
        LET read == DecodeCancelOrderMessage(EncodeCancelOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Order Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrderResponseMessage ==
    \A message \in CheckedCancelOrderResponseMessage :
        LET read == DecodeCancelOrderResponseMessage(EncodeCancelOrderResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrdersGroup ==
    \A message \in CheckedCancelOrdersGroup :
        LET read == DecodeCancelOrdersGroup(EncodeCancelOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrdersGroups ==
    \A message \in CheckedCancelOrdersGroups :
        LET read == DecodeCancelOrdersGroups(EncodeCancelOrdersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Orders Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrdersMessage ==
    \A message \in CheckedCancelOrdersMessage :
        LET read == DecodeCancelOrdersMessage(EncodeCancelOrdersMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Orders Response Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrdersResponseGroup ==
    \A message \in CheckedCancelOrdersResponseGroup :
        LET read == DecodeCancelOrdersResponseGroup(EncodeCancelOrdersResponseGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Orders Response Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrdersResponseGroups ==
    \A message \in CheckedCancelOrdersResponseGroups :
        LET read == DecodeCancelOrdersResponseGroups(EncodeCancelOrdersResponseGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Orders Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelOrdersResponseMessage ==
    \A message \in CheckedCancelOrdersResponseMessage :
        LET read == DecodeCancelOrdersResponseMessage(EncodeCancelOrdersResponseMessage(message))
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

-------------- MODULE Euronext_Optiq_OrderEntryGateway_v6_70 ---------------
(***************************************************************************)
(* Euronext Order Entry Gateway v6.70                                      *)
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
(* Free Text Group: 18 bytes                                               *)
(***************************************************************************)

FreeTextGroup ==
    [ freeText : Sample(18) ]

EncodeFreeTextGroup(message) ==
    message.freeText

DecodeFreeTextGroup(bytes) ==
    LET freeText == ReadBytes(bytes, 18) IN IF ~freeText.ok THEN Fail ELSE
    Ok([ freeText |-> freeText.value ], freeText.rest)

ZeroFreeTextGroup ==
    [ freeText |-> [i \in 1 .. 18 |-> 0] ]

(* Free Text Group at zero, then each field in turn at the values it is checked at *)
CheckedFreeTextGroup ==
    { ZeroFreeTextGroup }
        \cup { [ZeroFreeTextGroup EXCEPT !.freeText = one] : one \in Sample(18) }

(* A run of Free Text Group, written one after another *)
RECURSIVE EncodeFreeTextGroupList(_)
EncodeFreeTextGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFreeTextGroup(Head(messages)) \o EncodeFreeTextGroupList(Tail(messages))

(* As many Free Text Group as the field that counts them says *)
RECURSIVE ReadFreeTextGroupList(_, _)
ReadFreeTextGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFreeTextGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFreeTextGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Free Text Group of each kind, for the lists that carry them *)
OneFreeTextGroup == { ZeroFreeTextGroup }

(***************************************************************************)
(* Free Text Groups                                                        *)
(***************************************************************************)

FreeTextGroups ==
    [ blockLengthShort : Sample(1),
      freeTextGroup    : SampleLists(OneFreeTextGroup) ]

EncodeFreeTextGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.freeTextGroup), 1)
        \o EncodeFreeTextGroupList(message.freeTextGroup)

DecodeFreeTextGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET freeTextGroup == ReadFreeTextGroupList(numInGroup.rest, numInGroup.value) IN IF ~freeTextGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         freeTextGroup    |-> freeTextGroup.value ], freeTextGroup.rest)

ZeroFreeTextGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      freeTextGroup    |-> << >> ]

(* Free Text Groups at zero, then each field in turn at the values it is checked at *)
CheckedFreeTextGroups ==
    { ZeroFreeTextGroups }
        \cup { [ZeroFreeTextGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroFreeTextGroups EXCEPT !.freeTextGroup = one] : one \in SampleLists(OneFreeTextGroup) }

(***************************************************************************)
(* Mifid Short Codes Group: 12 bytes                                       *)
(***************************************************************************)

MifidShortCodesGroup ==
    [ investmentDecisionWFirmShortCode : Sample(4),
      nonExecutingBrokerShortCode      : Sample(4),
      clientIdentificationShortcode    : Sample(4) ]

EncodeMifidShortCodesGroup(message) ==
    message.investmentDecisionWFirmShortCode
        \o message.nonExecutingBrokerShortCode
        \o message.clientIdentificationShortcode

DecodeMifidShortCodesGroup(bytes) ==
    LET investmentDecisionWFirmShortCode == ReadBytes(bytes, 4) IN IF ~investmentDecisionWFirmShortCode.ok THEN Fail ELSE
    LET nonExecutingBrokerShortCode == ReadBytes(investmentDecisionWFirmShortCode.rest, 4) IN IF ~nonExecutingBrokerShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(nonExecutingBrokerShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    Ok([ investmentDecisionWFirmShortCode |-> investmentDecisionWFirmShortCode.value,
         nonExecutingBrokerShortCode      |-> nonExecutingBrokerShortCode.value,
         clientIdentificationShortcode    |-> clientIdentificationShortcode.value ], clientIdentificationShortcode.rest)

ZeroMifidShortCodesGroup ==
    [ investmentDecisionWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      nonExecutingBrokerShortCode      |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode    |-> [i \in 1 .. 4 |-> 0] ]

(* Mifid Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedMifidShortCodesGroup ==
    { ZeroMifidShortCodesGroup }
        \cup { [ZeroMifidShortCodesGroup EXCEPT !.investmentDecisionWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMifidShortCodesGroup EXCEPT !.nonExecutingBrokerShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMifidShortCodesGroup EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }

(* A run of Mifid Short Codes Group, written one after another *)
RECURSIVE EncodeMifidShortCodesGroupList(_)
EncodeMifidShortCodesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMifidShortCodesGroup(Head(messages)) \o EncodeMifidShortCodesGroupList(Tail(messages))

(* As many Mifid Short Codes Group as the field that counts them says *)
RECURSIVE ReadMifidShortCodesGroupList(_, _)
ReadMifidShortCodesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMifidShortCodesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMifidShortCodesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mifid Short Codes Group of each kind, for the lists that carry them *)
OneMifidShortCodesGroup == { ZeroMifidShortCodesGroup }

(***************************************************************************)
(* Mifid Short Codes Groups                                                *)
(***************************************************************************)

MifidShortCodesGroups ==
    [ blockLengthShort     : Sample(1),
      mifidShortCodesGroup : SampleLists(OneMifidShortCodesGroup) ]

EncodeMifidShortCodesGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mifidShortCodesGroup), 1)
        \o EncodeMifidShortCodesGroupList(message.mifidShortCodesGroup)

DecodeMifidShortCodesGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mifidShortCodesGroup == ReadMifidShortCodesGroupList(numInGroup.rest, numInGroup.value) IN IF ~mifidShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort     |-> blockLengthShort.value,
         mifidShortCodesGroup |-> mifidShortCodesGroup.value ], mifidShortCodesGroup.rest)

ZeroMifidShortCodesGroups ==
    [ blockLengthShort     |-> [i \in 1 .. 1 |-> 0],
      mifidShortCodesGroup |-> << >> ]

(* Mifid Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedMifidShortCodesGroups ==
    { ZeroMifidShortCodesGroups }
        \cup { [ZeroMifidShortCodesGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMifidShortCodesGroups EXCEPT !.mifidShortCodesGroup = one] : one \in SampleLists(OneMifidShortCodesGroup) }

(***************************************************************************)
(* Order Optional Fields Group: 50 bytes                                   *)
(***************************************************************************)

OrderOptionalFieldsGroup ==
    [ stopPx                   : Sample(8),
      undisclosedPrice         : Sample(8),
      disclosedQty             : Sample(8),
      minOrderQty              : Sample(8),
      quoteReqIdOptional       : Sample(8),
      orderExpirationTime      : Sample(4),
      orderExpirationDate      : Sample(2),
      pegOffset                : Sample(1),
      tradingSession           : Sample(1),
      undisclosedIcebergType   : Sample(1),
      stopTriggeredTimeInForce : Sample(1) ]

EncodeOrderOptionalFieldsGroup(message) ==
    message.stopPx
        \o message.undisclosedPrice
        \o message.disclosedQty
        \o message.minOrderQty
        \o message.quoteReqIdOptional
        \o message.orderExpirationTime
        \o message.orderExpirationDate
        \o message.pegOffset
        \o message.tradingSession
        \o message.undisclosedIcebergType
        \o message.stopTriggeredTimeInForce

DecodeOrderOptionalFieldsGroup(bytes) ==
    LET stopPx == ReadBytes(bytes, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET undisclosedPrice == ReadBytes(stopPx.rest, 8) IN IF ~undisclosedPrice.ok THEN Fail ELSE
    LET disclosedQty == ReadBytes(undisclosedPrice.rest, 8) IN IF ~disclosedQty.ok THEN Fail ELSE
    LET minOrderQty == ReadBytes(disclosedQty.rest, 8) IN IF ~minOrderQty.ok THEN Fail ELSE
    LET quoteReqIdOptional == ReadBytes(minOrderQty.rest, 8) IN IF ~quoteReqIdOptional.ok THEN Fail ELSE
    LET orderExpirationTime == ReadBytes(quoteReqIdOptional.rest, 4) IN IF ~orderExpirationTime.ok THEN Fail ELSE
    LET orderExpirationDate == ReadBytes(orderExpirationTime.rest, 2) IN IF ~orderExpirationDate.ok THEN Fail ELSE
    LET pegOffset == ReadBytes(orderExpirationDate.rest, 1) IN IF ~pegOffset.ok THEN Fail ELSE
    LET tradingSession == ReadBytes(pegOffset.rest, 1) IN IF ~tradingSession.ok THEN Fail ELSE
    LET undisclosedIcebergType == ReadBytes(tradingSession.rest, 1) IN IF ~undisclosedIcebergType.ok THEN Fail ELSE
    LET stopTriggeredTimeInForce == ReadBytes(undisclosedIcebergType.rest, 1) IN IF ~stopTriggeredTimeInForce.ok THEN Fail ELSE
    Ok([ stopPx                   |-> stopPx.value,
         undisclosedPrice         |-> undisclosedPrice.value,
         disclosedQty             |-> disclosedQty.value,
         minOrderQty              |-> minOrderQty.value,
         quoteReqIdOptional       |-> quoteReqIdOptional.value,
         orderExpirationTime      |-> orderExpirationTime.value,
         orderExpirationDate      |-> orderExpirationDate.value,
         pegOffset                |-> pegOffset.value,
         tradingSession           |-> tradingSession.value,
         undisclosedIcebergType   |-> undisclosedIcebergType.value,
         stopTriggeredTimeInForce |-> stopTriggeredTimeInForce.value ], stopTriggeredTimeInForce.rest)

ZeroOrderOptionalFieldsGroup ==
    [ stopPx                   |-> [i \in 1 .. 8 |-> 0],
      undisclosedPrice         |-> [i \in 1 .. 8 |-> 0],
      disclosedQty             |-> [i \in 1 .. 8 |-> 0],
      minOrderQty              |-> [i \in 1 .. 8 |-> 0],
      quoteReqIdOptional       |-> [i \in 1 .. 8 |-> 0],
      orderExpirationTime      |-> [i \in 1 .. 4 |-> 0],
      orderExpirationDate      |-> [i \in 1 .. 2 |-> 0],
      pegOffset                |-> [i \in 1 .. 1 |-> 0],
      tradingSession           |-> [i \in 1 .. 1 |-> 0],
      undisclosedIcebergType   |-> [i \in 1 .. 1 |-> 0],
      stopTriggeredTimeInForce |-> [i \in 1 .. 1 |-> 0] ]

(* Order Optional Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedOrderOptionalFieldsGroup ==
    { ZeroOrderOptionalFieldsGroup }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.undisclosedPrice = one] : one \in Sample(8) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.disclosedQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.minOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.quoteReqIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.orderExpirationTime = one] : one \in Sample(4) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.orderExpirationDate = one] : one \in Sample(2) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.pegOffset = one] : one \in Sample(1) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.tradingSession = one] : one \in Sample(1) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.undisclosedIcebergType = one] : one \in Sample(1) }
        \cup { [ZeroOrderOptionalFieldsGroup EXCEPT !.stopTriggeredTimeInForce = one] : one \in Sample(1) }

(* A run of Order Optional Fields Group, written one after another *)
RECURSIVE EncodeOrderOptionalFieldsGroupList(_)
EncodeOrderOptionalFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrderOptionalFieldsGroup(Head(messages)) \o EncodeOrderOptionalFieldsGroupList(Tail(messages))

(* As many Order Optional Fields Group as the field that counts them says *)
RECURSIVE ReadOrderOptionalFieldsGroupList(_, _)
ReadOrderOptionalFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrderOptionalFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrderOptionalFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Order Optional Fields Group of each kind, for the lists that carry them *)
OneOrderOptionalFieldsGroup == { ZeroOrderOptionalFieldsGroup }

(***************************************************************************)
(* Order Optional Fields Groups                                            *)
(***************************************************************************)

OrderOptionalFieldsGroups ==
    [ blockLengthShort         : Sample(1),
      orderOptionalFieldsGroup : SampleLists(OneOrderOptionalFieldsGroup) ]

EncodeOrderOptionalFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.orderOptionalFieldsGroup), 1)
        \o EncodeOrderOptionalFieldsGroupList(message.orderOptionalFieldsGroup)

DecodeOrderOptionalFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET orderOptionalFieldsGroup == ReadOrderOptionalFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~orderOptionalFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort         |-> blockLengthShort.value,
         orderOptionalFieldsGroup |-> orderOptionalFieldsGroup.value ], orderOptionalFieldsGroup.rest)

ZeroOrderOptionalFieldsGroups ==
    [ blockLengthShort         |-> [i \in 1 .. 1 |-> 0],
      orderOptionalFieldsGroup |-> << >> ]

(* Order Optional Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedOrderOptionalFieldsGroups ==
    { ZeroOrderOptionalFieldsGroups }
        \cup { [ZeroOrderOptionalFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroOrderOptionalFieldsGroups EXCEPT !.orderOptionalFieldsGroup = one] : one \in SampleLists(OneOrderOptionalFieldsGroup) }

(***************************************************************************)
(* Order Clearing Fields Group: 35 bytes                                   *)
(***************************************************************************)

OrderClearingFieldsGroup ==
    [ clearingFirmId       : Sample(8),
      clientId             : Sample(8),
      accountNumber        : Sample(12),
      technicalOrigin      : Sample(1),
      openClose            : Sample(2),
      clearingInstruction  : Sample(2),
      accountTypeCross     : Sample(1),
      tradingCapacityCross : Sample(1) ]

EncodeOrderClearingFieldsGroup(message) ==
    message.clearingFirmId
        \o message.clientId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstruction
        \o message.accountTypeCross
        \o message.tradingCapacityCross

DecodeOrderClearingFieldsGroup(bytes) ==
    LET clearingFirmId == ReadBytes(bytes, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET clientId == ReadBytes(clearingFirmId.rest, 8) IN IF ~clientId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(clientId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(openClose.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountTypeCross == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountTypeCross.ok THEN Fail ELSE
    LET tradingCapacityCross == ReadBytes(accountTypeCross.rest, 1) IN IF ~tradingCapacityCross.ok THEN Fail ELSE
    Ok([ clearingFirmId       |-> clearingFirmId.value,
         clientId             |-> clientId.value,
         accountNumber        |-> accountNumber.value,
         technicalOrigin      |-> technicalOrigin.value,
         openClose            |-> openClose.value,
         clearingInstruction  |-> clearingInstruction.value,
         accountTypeCross     |-> accountTypeCross.value,
         tradingCapacityCross |-> tradingCapacityCross.value ], tradingCapacityCross.rest)

ZeroOrderClearingFieldsGroup ==
    [ clearingFirmId       |-> [i \in 1 .. 8 |-> 0],
      clientId             |-> [i \in 1 .. 8 |-> 0],
      accountNumber        |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin      |-> [i \in 1 .. 1 |-> 0],
      openClose            |-> [i \in 1 .. 2 |-> 0],
      clearingInstruction  |-> [i \in 1 .. 2 |-> 0],
      accountTypeCross     |-> [i \in 1 .. 1 |-> 0],
      tradingCapacityCross |-> [i \in 1 .. 1 |-> 0] ]

(* Order Clearing Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedOrderClearingFieldsGroup ==
    { ZeroOrderClearingFieldsGroup }
        \cup { [ZeroOrderClearingFieldsGroup EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroOrderClearingFieldsGroup EXCEPT !.clientId = one] : one \in Sample(8) }
        \cup { [ZeroOrderClearingFieldsGroup EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroOrderClearingFieldsGroup EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroOrderClearingFieldsGroup EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroOrderClearingFieldsGroup EXCEPT !.clearingInstruction = one] : one \in Sample(2) }
        \cup { [ZeroOrderClearingFieldsGroup EXCEPT !.accountTypeCross = one] : one \in Sample(1) }
        \cup { [ZeroOrderClearingFieldsGroup EXCEPT !.tradingCapacityCross = one] : one \in Sample(1) }

(* A run of Order Clearing Fields Group, written one after another *)
RECURSIVE EncodeOrderClearingFieldsGroupList(_)
EncodeOrderClearingFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOrderClearingFieldsGroup(Head(messages)) \o EncodeOrderClearingFieldsGroupList(Tail(messages))

(* As many Order Clearing Fields Group as the field that counts them says *)
RECURSIVE ReadOrderClearingFieldsGroupList(_, _)
ReadOrderClearingFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOrderClearingFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOrderClearingFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Order Clearing Fields Group of each kind, for the lists that carry them *)
OneOrderClearingFieldsGroup == { ZeroOrderClearingFieldsGroup }

(***************************************************************************)
(* Order Clearing Fields Groups                                            *)
(***************************************************************************)

OrderClearingFieldsGroups ==
    [ blockLengthShort         : Sample(1),
      orderClearingFieldsGroup : SampleLists(OneOrderClearingFieldsGroup) ]

EncodeOrderClearingFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.orderClearingFieldsGroup), 1)
        \o EncodeOrderClearingFieldsGroupList(message.orderClearingFieldsGroup)

DecodeOrderClearingFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET orderClearingFieldsGroup == ReadOrderClearingFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~orderClearingFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort         |-> blockLengthShort.value,
         orderClearingFieldsGroup |-> orderClearingFieldsGroup.value ], orderClearingFieldsGroup.rest)

ZeroOrderClearingFieldsGroups ==
    [ blockLengthShort         |-> [i \in 1 .. 1 |-> 0],
      orderClearingFieldsGroup |-> << >> ]

(* Order Clearing Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedOrderClearingFieldsGroups ==
    { ZeroOrderClearingFieldsGroups }
        \cup { [ZeroOrderClearingFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroOrderClearingFieldsGroups EXCEPT !.orderClearingFieldsGroup = one] : one \in SampleLists(OneOrderClearingFieldsGroup) }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups ==
    { ZeroNotUsedGroups }
        \cup { [ZeroNotUsedGroups EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Other Not Used Groups: 2 bytes                                          *)
(***************************************************************************)

OtherNotUsedGroups ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeOtherNotUsedGroups(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeOtherNotUsedGroups(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroOtherNotUsedGroups ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Other Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtherNotUsedGroups ==
    { ZeroOtherNotUsedGroups }
        \cup { [ZeroOtherNotUsedGroups EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroOtherNotUsedGroups EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Additional Infos Group: 16 bytes                                        *)
(***************************************************************************)

AdditionalInfosGroup ==
    [ longClientId : Sample(16) ]

EncodeAdditionalInfosGroup(message) ==
    message.longClientId

DecodeAdditionalInfosGroup(bytes) ==
    LET longClientId == ReadBytes(bytes, 16) IN IF ~longClientId.ok THEN Fail ELSE
    Ok([ longClientId |-> longClientId.value ], longClientId.rest)

ZeroAdditionalInfosGroup ==
    [ longClientId |-> [i \in 1 .. 16 |-> 0] ]

(* Additional Infos Group at zero, then each field in turn at the values it is checked at *)
CheckedAdditionalInfosGroup ==
    { ZeroAdditionalInfosGroup }
        \cup { [ZeroAdditionalInfosGroup EXCEPT !.longClientId = one] : one \in Sample(16) }

(* A run of Additional Infos Group, written one after another *)
RECURSIVE EncodeAdditionalInfosGroupList(_)
EncodeAdditionalInfosGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAdditionalInfosGroup(Head(messages)) \o EncodeAdditionalInfosGroupList(Tail(messages))

(* As many Additional Infos Group as the field that counts them says *)
RECURSIVE ReadAdditionalInfosGroupList(_, _)
ReadAdditionalInfosGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAdditionalInfosGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAdditionalInfosGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Additional Infos Group of each kind, for the lists that carry them *)
OneAdditionalInfosGroup == { ZeroAdditionalInfosGroup }

(***************************************************************************)
(* Additional Infos Groups                                                 *)
(***************************************************************************)

AdditionalInfosGroups ==
    [ blockLengthShort     : Sample(1),
      additionalInfosGroup : SampleLists(OneAdditionalInfosGroup) ]

EncodeAdditionalInfosGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.additionalInfosGroup), 1)
        \o EncodeAdditionalInfosGroupList(message.additionalInfosGroup)

DecodeAdditionalInfosGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET additionalInfosGroup == ReadAdditionalInfosGroupList(numInGroup.rest, numInGroup.value) IN IF ~additionalInfosGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort     |-> blockLengthShort.value,
         additionalInfosGroup |-> additionalInfosGroup.value ], additionalInfosGroup.rest)

ZeroAdditionalInfosGroups ==
    [ blockLengthShort     |-> [i \in 1 .. 1 |-> 0],
      additionalInfosGroup |-> << >> ]

(* Additional Infos Groups at zero, then each field in turn at the values it is checked at *)
CheckedAdditionalInfosGroups ==
    { ZeroAdditionalInfosGroups }
        \cup { [ZeroAdditionalInfosGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroAdditionalInfosGroups EXCEPT !.additionalInfosGroup = one] : one \in SampleLists(OneAdditionalInfosGroup) }

(***************************************************************************)
(* Optional Ids Group: 4 bytes                                             *)
(***************************************************************************)

OptionalIdsGroup ==
    [ lpid : Sample(4) ]

EncodeOptionalIdsGroup(message) ==
    message.lpid

DecodeOptionalIdsGroup(bytes) ==
    LET lpid == ReadBytes(bytes, 4) IN IF ~lpid.ok THEN Fail ELSE
    Ok([ lpid |-> lpid.value ], lpid.rest)

ZeroOptionalIdsGroup ==
    [ lpid |-> [i \in 1 .. 4 |-> 0] ]

(* Optional Ids Group at zero, then each field in turn at the values it is checked at *)
CheckedOptionalIdsGroup ==
    { ZeroOptionalIdsGroup }
        \cup { [ZeroOptionalIdsGroup EXCEPT !.lpid = one] : one \in Sample(4) }

(* A run of Optional Ids Group, written one after another *)
RECURSIVE EncodeOptionalIdsGroupList(_)
EncodeOptionalIdsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOptionalIdsGroup(Head(messages)) \o EncodeOptionalIdsGroupList(Tail(messages))

(* As many Optional Ids Group as the field that counts them says *)
RECURSIVE ReadOptionalIdsGroupList(_, _)
ReadOptionalIdsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOptionalIdsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOptionalIdsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Optional Ids Group of each kind, for the lists that carry them *)
OneOptionalIdsGroup == { ZeroOptionalIdsGroup }

(***************************************************************************)
(* Optional Ids Groups                                                     *)
(***************************************************************************)

OptionalIdsGroups ==
    [ blockLengthShort : Sample(1),
      optionalIdsGroup : SampleLists(OneOptionalIdsGroup) ]

EncodeOptionalIdsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.optionalIdsGroup), 1)
        \o EncodeOptionalIdsGroupList(message.optionalIdsGroup)

DecodeOptionalIdsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET optionalIdsGroup == ReadOptionalIdsGroupList(numInGroup.rest, numInGroup.value) IN IF ~optionalIdsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         optionalIdsGroup |-> optionalIdsGroup.value ], optionalIdsGroup.rest)

ZeroOptionalIdsGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      optionalIdsGroup |-> << >> ]

(* Optional Ids Groups at zero, then each field in turn at the values it is checked at *)
CheckedOptionalIdsGroups ==
    { ZeroOptionalIdsGroups }
        \cup { [ZeroOptionalIdsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroOptionalIdsGroups EXCEPT !.optionalIdsGroup = one] : one \in SampleLists(OneOptionalIdsGroup) }

(***************************************************************************)
(* New Order Message                                                       *)
(***************************************************************************)

NewOrderMessage ==
    [ clMsgSeqNum                  : Sample(4),
      firmId                       : Sample(8),
      sendingTime                  : Sample(8),
      clientOrderId                : Sample(8),
      symbolIndex                  : Sample(4),
      emm                          : Sample(1),
      side                         : Sample(1),
      orderType                    : Sample(1),
      timeInForce                  : Sample(1),
      orderPxOptional              : Sample(8),
      orderQty                     : Sample(8),
      executionWithinFirmShortCode : Sample(4),
      tradingCapacity              : Sample(1),
      accountType                  : Sample(1),
      lpRoleOptional               : Sample(1),
      executionInstruction         : Sample(1),
      darkExecutionInstruction     : Sample(1),
      mifidIndicators              : Sample(1),
      stpid                        : Sample(2),
      nonExecutingClientId         : Sample(2),
      ioiIdOptional                : Sample(8),
      freeTextGroups               : FreeTextGroups,
      mifidShortCodesGroups        : MifidShortCodesGroups,
      orderOptionalFieldsGroups    : OrderOptionalFieldsGroups,
      orderClearingFieldsGroups    : OrderClearingFieldsGroups,
      notUsedGroups                : NotUsedGroups,
      otherNotUsedGroups           : OtherNotUsedGroups,
      additionalInfosGroups        : AdditionalInfosGroups,
      optionalIdsGroups            : OptionalIdsGroups ]

EncodeNewOrderMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.side
        \o message.orderType
        \o message.timeInForce
        \o message.orderPxOptional
        \o message.orderQty
        \o message.executionWithinFirmShortCode
        \o message.tradingCapacity
        \o message.accountType
        \o message.lpRoleOptional
        \o message.executionInstruction
        \o message.darkExecutionInstruction
        \o message.mifidIndicators
        \o message.stpid
        \o message.nonExecutingClientId
        \o message.ioiIdOptional
        \o EncodeFreeTextGroups(message.freeTextGroups)
        \o EncodeMifidShortCodesGroups(message.mifidShortCodesGroups)
        \o EncodeOrderOptionalFieldsGroups(message.orderOptionalFieldsGroups)
        \o EncodeOrderClearingFieldsGroups(message.orderClearingFieldsGroups)
        \o EncodeNotUsedGroups(message.notUsedGroups)
        \o EncodeOtherNotUsedGroups(message.otherNotUsedGroups)
        \o EncodeAdditionalInfosGroups(message.additionalInfosGroups)
        \o EncodeOptionalIdsGroups(message.optionalIdsGroups)

DecodeNewOrderMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET side == ReadBytes(emm.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderType == ReadBytes(side.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET orderPxOptional == ReadBytes(timeInForce.rest, 8) IN IF ~orderPxOptional.ok THEN Fail ELSE
    LET orderQty == ReadBytes(orderPxOptional.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(orderQty.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(executionWithinFirmShortCode.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET accountType == ReadBytes(tradingCapacity.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET lpRoleOptional == ReadBytes(accountType.rest, 1) IN IF ~lpRoleOptional.ok THEN Fail ELSE
    LET executionInstruction == ReadBytes(lpRoleOptional.rest, 1) IN IF ~executionInstruction.ok THEN Fail ELSE
    LET darkExecutionInstruction == ReadBytes(executionInstruction.rest, 1) IN IF ~darkExecutionInstruction.ok THEN Fail ELSE
    LET mifidIndicators == ReadBytes(darkExecutionInstruction.rest, 1) IN IF ~mifidIndicators.ok THEN Fail ELSE
    LET stpid == ReadBytes(mifidIndicators.rest, 2) IN IF ~stpid.ok THEN Fail ELSE
    LET nonExecutingClientId == ReadBytes(stpid.rest, 2) IN IF ~nonExecutingClientId.ok THEN Fail ELSE
    LET ioiIdOptional == ReadBytes(nonExecutingClientId.rest, 8) IN IF ~ioiIdOptional.ok THEN Fail ELSE
    LET freeTextGroups == DecodeFreeTextGroups(ioiIdOptional.rest) IN IF ~freeTextGroups.ok THEN Fail ELSE
    LET mifidShortCodesGroups == DecodeMifidShortCodesGroups(freeTextGroups.rest) IN IF ~mifidShortCodesGroups.ok THEN Fail ELSE
    LET orderOptionalFieldsGroups == DecodeOrderOptionalFieldsGroups(mifidShortCodesGroups.rest) IN IF ~orderOptionalFieldsGroups.ok THEN Fail ELSE
    LET orderClearingFieldsGroups == DecodeOrderClearingFieldsGroups(orderOptionalFieldsGroups.rest) IN IF ~orderClearingFieldsGroups.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups(orderClearingFieldsGroups.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    LET otherNotUsedGroups == DecodeOtherNotUsedGroups(notUsedGroups.rest) IN IF ~otherNotUsedGroups.ok THEN Fail ELSE
    LET additionalInfosGroups == DecodeAdditionalInfosGroups(otherNotUsedGroups.rest) IN IF ~additionalInfosGroups.ok THEN Fail ELSE
    LET optionalIdsGroups == DecodeOptionalIdsGroups(additionalInfosGroups.rest) IN IF ~optionalIdsGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                  |-> clMsgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTime                  |-> sendingTime.value,
         clientOrderId                |-> clientOrderId.value,
         symbolIndex                  |-> symbolIndex.value,
         emm                          |-> emm.value,
         side                         |-> side.value,
         orderType                    |-> orderType.value,
         timeInForce                  |-> timeInForce.value,
         orderPxOptional              |-> orderPxOptional.value,
         orderQty                     |-> orderQty.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         tradingCapacity              |-> tradingCapacity.value,
         accountType                  |-> accountType.value,
         lpRoleOptional               |-> lpRoleOptional.value,
         executionInstruction         |-> executionInstruction.value,
         darkExecutionInstruction     |-> darkExecutionInstruction.value,
         mifidIndicators              |-> mifidIndicators.value,
         stpid                        |-> stpid.value,
         nonExecutingClientId         |-> nonExecutingClientId.value,
         ioiIdOptional                |-> ioiIdOptional.value,
         freeTextGroups               |-> freeTextGroups.value,
         mifidShortCodesGroups        |-> mifidShortCodesGroups.value,
         orderOptionalFieldsGroups    |-> orderOptionalFieldsGroups.value,
         orderClearingFieldsGroups    |-> orderClearingFieldsGroups.value,
         notUsedGroups                |-> notUsedGroups.value,
         otherNotUsedGroups           |-> otherNotUsedGroups.value,
         additionalInfosGroups        |-> additionalInfosGroups.value,
         optionalIdsGroups            |-> optionalIdsGroups.value ], optionalIdsGroups.rest)

ZeroNewOrderMessage ==
    [ clMsgSeqNum                  |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTime                  |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                  |-> [i \in 1 .. 4 |-> 0],
      emm                          |-> [i \in 1 .. 1 |-> 0],
      side                         |-> [i \in 1 .. 1 |-> 0],
      orderType                    |-> [i \in 1 .. 1 |-> 0],
      timeInForce                  |-> [i \in 1 .. 1 |-> 0],
      orderPxOptional              |-> [i \in 1 .. 8 |-> 0],
      orderQty                     |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      tradingCapacity              |-> [i \in 1 .. 1 |-> 0],
      accountType                  |-> [i \in 1 .. 1 |-> 0],
      lpRoleOptional               |-> [i \in 1 .. 1 |-> 0],
      executionInstruction         |-> [i \in 1 .. 1 |-> 0],
      darkExecutionInstruction     |-> [i \in 1 .. 1 |-> 0],
      mifidIndicators              |-> [i \in 1 .. 1 |-> 0],
      stpid                        |-> [i \in 1 .. 2 |-> 0],
      nonExecutingClientId         |-> [i \in 1 .. 2 |-> 0],
      ioiIdOptional                |-> [i \in 1 .. 8 |-> 0],
      freeTextGroups               |-> ZeroFreeTextGroups,
      mifidShortCodesGroups        |-> ZeroMifidShortCodesGroups,
      orderOptionalFieldsGroups    |-> ZeroOrderOptionalFieldsGroups,
      orderClearingFieldsGroups    |-> ZeroOrderClearingFieldsGroups,
      notUsedGroups                |-> ZeroNotUsedGroups,
      otherNotUsedGroups           |-> ZeroOtherNotUsedGroups,
      additionalInfosGroups        |-> ZeroAdditionalInfosGroups,
      optionalIdsGroups            |-> ZeroOptionalIdsGroups ]

(* New Order Message at zero, then each field in turn at the values it is checked at *)
CheckedNewOrderMessage ==
    { ZeroNewOrderMessage }
        \cup { [ZeroNewOrderMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderPxOptional = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNewOrderMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.lpRoleOptional = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.executionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.darkExecutionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.mifidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroNewOrderMessage EXCEPT !.stpid = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderMessage EXCEPT !.nonExecutingClientId = one] : one \in Sample(2) }
        \cup { [ZeroNewOrderMessage EXCEPT !.ioiIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroNewOrderMessage EXCEPT !.freeTextGroups = one] : one \in CheckedFreeTextGroups }
        \cup { [ZeroNewOrderMessage EXCEPT !.mifidShortCodesGroups = one] : one \in CheckedMifidShortCodesGroups }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderOptionalFieldsGroups = one] : one \in CheckedOrderOptionalFieldsGroups }
        \cup { [ZeroNewOrderMessage EXCEPT !.orderClearingFieldsGroups = one] : one \in CheckedOrderClearingFieldsGroups }
        \cup { [ZeroNewOrderMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups }
        \cup { [ZeroNewOrderMessage EXCEPT !.otherNotUsedGroups = one] : one \in CheckedOtherNotUsedGroups }
        \cup { [ZeroNewOrderMessage EXCEPT !.additionalInfosGroups = one] : one \in CheckedAdditionalInfosGroups }
        \cup { [ZeroNewOrderMessage EXCEPT !.optionalIdsGroups = one] : one \in CheckedOptionalIdsGroups }

(***************************************************************************)
(* Mifid Fields Group: 9 bytes                                             *)
(***************************************************************************)

MifidFieldsGroup ==
    [ executionWithinFirmShortCodeOptional : Sample(4),
      clientIdentificationShortcode        : Sample(4),
      mifidIndicatorsOptional              : Sample(1) ]

EncodeMifidFieldsGroup(message) ==
    message.executionWithinFirmShortCodeOptional
        \o message.clientIdentificationShortcode
        \o message.mifidIndicatorsOptional

DecodeMifidFieldsGroup(bytes) ==
    LET executionWithinFirmShortCodeOptional == ReadBytes(bytes, 4) IN IF ~executionWithinFirmShortCodeOptional.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCodeOptional.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET mifidIndicatorsOptional == ReadBytes(clientIdentificationShortcode.rest, 1) IN IF ~mifidIndicatorsOptional.ok THEN Fail ELSE
    Ok([ executionWithinFirmShortCodeOptional |-> executionWithinFirmShortCodeOptional.value,
         clientIdentificationShortcode        |-> clientIdentificationShortcode.value,
         mifidIndicatorsOptional              |-> mifidIndicatorsOptional.value ], mifidIndicatorsOptional.rest)

ZeroMifidFieldsGroup ==
    [ executionWithinFirmShortCodeOptional |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode        |-> [i \in 1 .. 4 |-> 0],
      mifidIndicatorsOptional              |-> [i \in 1 .. 1 |-> 0] ]

(* Mifid Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroup ==
    { ZeroMifidFieldsGroup }
        \cup { [ZeroMifidFieldsGroup EXCEPT !.executionWithinFirmShortCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup EXCEPT !.mifidIndicatorsOptional = one] : one \in Sample(1) }

(* A run of Mifid Fields Group, written one after another *)
RECURSIVE EncodeMifidFieldsGroupList(_)
EncodeMifidFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMifidFieldsGroup(Head(messages)) \o EncodeMifidFieldsGroupList(Tail(messages))

(* As many Mifid Fields Group as the field that counts them says *)
RECURSIVE ReadMifidFieldsGroupList(_, _)
ReadMifidFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMifidFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMifidFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mifid Fields Group of each kind, for the lists that carry them *)
OneMifidFieldsGroup == { ZeroMifidFieldsGroup }

(***************************************************************************)
(* Mifid Fields Groups                                                     *)
(***************************************************************************)

MifidFieldsGroups ==
    [ blockLengthShort : Sample(1),
      mifidFieldsGroup : SampleLists(OneMifidFieldsGroup) ]

EncodeMifidFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mifidFieldsGroup), 1)
        \o EncodeMifidFieldsGroupList(message.mifidFieldsGroup)

DecodeMifidFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mifidFieldsGroup == ReadMifidFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~mifidFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         mifidFieldsGroup |-> mifidFieldsGroup.value ], mifidFieldsGroup.rest)

ZeroMifidFieldsGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      mifidFieldsGroup |-> << >> ]

(* Mifid Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroups ==
    { ZeroMifidFieldsGroups }
        \cup { [ZeroMifidFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMifidFieldsGroups EXCEPT !.mifidFieldsGroup = one] : one \in SampleLists(OneMifidFieldsGroup) }

(***************************************************************************)
(* Ack Message                                                             *)
(***************************************************************************)

AckMessage ==
    [ msgSeqNum                : Sample(4),
      firmId                   : Sample(8),
      sendingTimeOptional      : Sample(8),
      oegInFromMember          : Sample(8),
      oegOutTimeToMe           : Sample(8),
      bookIn                   : Sample(8),
      bookOutTimeOptional      : Sample(8),
      oegInFromMeOptional      : Sample(8),
      oegOutToMemberOptional   : Sample(8),
      clientOrderIdOptional    : Sample(8),
      origClientOrderId        : Sample(8),
      symbolIndex              : Sample(4),
      emm                      : Sample(1),
      sideOptional             : Sample(1),
      ackType                  : Sample(1),
      ackPhase                 : Sample(1),
      orderIdOptional          : Sample(8),
      orderPriority            : Sample(8),
      orderPxOptional          : Sample(8),
      orderQtyOptional         : Sample(8),
      ackQualifiers            : Sample(1),
      orderTolerablePrice      : Sample(8),
      orderQualifiersExtension : Sample(2),
      mifidFieldsGroups        : MifidFieldsGroups ]

EncodeAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookIn
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.clientOrderIdOptional
        \o message.origClientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.sideOptional
        \o message.ackType
        \o message.ackPhase
        \o message.orderIdOptional
        \o message.orderPriority
        \o message.orderPxOptional
        \o message.orderQtyOptional
        \o message.ackQualifiers
        \o message.orderTolerablePrice
        \o message.orderQualifiersExtension
        \o EncodeMifidFieldsGroups(message.mifidFieldsGroups)

DecodeAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmId.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookIn == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET clientOrderIdOptional == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~clientOrderIdOptional.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(clientOrderIdOptional.rest, 8) IN IF ~origClientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(origClientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(emm.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET ackType == ReadBytes(sideOptional.rest, 1) IN IF ~ackType.ok THEN Fail ELSE
    LET ackPhase == ReadBytes(ackType.rest, 1) IN IF ~ackPhase.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(ackPhase.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET orderPriority == ReadBytes(orderIdOptional.rest, 8) IN IF ~orderPriority.ok THEN Fail ELSE
    LET orderPxOptional == ReadBytes(orderPriority.rest, 8) IN IF ~orderPxOptional.ok THEN Fail ELSE
    LET orderQtyOptional == ReadBytes(orderPxOptional.rest, 8) IN IF ~orderQtyOptional.ok THEN Fail ELSE
    LET ackQualifiers == ReadBytes(orderQtyOptional.rest, 1) IN IF ~ackQualifiers.ok THEN Fail ELSE
    LET orderTolerablePrice == ReadBytes(ackQualifiers.rest, 8) IN IF ~orderTolerablePrice.ok THEN Fail ELSE
    LET orderQualifiersExtension == ReadBytes(orderTolerablePrice.rest, 2) IN IF ~orderQualifiersExtension.ok THEN Fail ELSE
    LET mifidFieldsGroups == DecodeMifidFieldsGroups(orderQualifiersExtension.rest) IN IF ~mifidFieldsGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                |-> msgSeqNum.value,
         firmId                   |-> firmId.value,
         sendingTimeOptional      |-> sendingTimeOptional.value,
         oegInFromMember          |-> oegInFromMember.value,
         oegOutTimeToMe           |-> oegOutTimeToMe.value,
         bookIn                   |-> bookIn.value,
         bookOutTimeOptional      |-> bookOutTimeOptional.value,
         oegInFromMeOptional      |-> oegInFromMeOptional.value,
         oegOutToMemberOptional   |-> oegOutToMemberOptional.value,
         clientOrderIdOptional    |-> clientOrderIdOptional.value,
         origClientOrderId        |-> origClientOrderId.value,
         symbolIndex              |-> symbolIndex.value,
         emm                      |-> emm.value,
         sideOptional             |-> sideOptional.value,
         ackType                  |-> ackType.value,
         ackPhase                 |-> ackPhase.value,
         orderIdOptional          |-> orderIdOptional.value,
         orderPriority            |-> orderPriority.value,
         orderPxOptional          |-> orderPxOptional.value,
         orderQtyOptional         |-> orderQtyOptional.value,
         ackQualifiers            |-> ackQualifiers.value,
         orderTolerablePrice      |-> orderTolerablePrice.value,
         orderQualifiersExtension |-> orderQualifiersExtension.value,
         mifidFieldsGroups        |-> mifidFieldsGroups.value ], mifidFieldsGroups.rest)

ZeroAckMessage ==
    [ msgSeqNum                |-> [i \in 1 .. 4 |-> 0],
      firmId                   |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional      |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember          |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe           |-> [i \in 1 .. 8 |-> 0],
      bookIn                   |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional      |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional      |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional   |-> [i \in 1 .. 8 |-> 0],
      clientOrderIdOptional    |-> [i \in 1 .. 8 |-> 0],
      origClientOrderId        |-> [i \in 1 .. 8 |-> 0],
      symbolIndex              |-> [i \in 1 .. 4 |-> 0],
      emm                      |-> [i \in 1 .. 1 |-> 0],
      sideOptional             |-> [i \in 1 .. 1 |-> 0],
      ackType                  |-> [i \in 1 .. 1 |-> 0],
      ackPhase                 |-> [i \in 1 .. 1 |-> 0],
      orderIdOptional          |-> [i \in 1 .. 8 |-> 0],
      orderPriority            |-> [i \in 1 .. 8 |-> 0],
      orderPxOptional          |-> [i \in 1 .. 8 |-> 0],
      orderQtyOptional         |-> [i \in 1 .. 8 |-> 0],
      ackQualifiers            |-> [i \in 1 .. 1 |-> 0],
      orderTolerablePrice      |-> [i \in 1 .. 8 |-> 0],
      orderQualifiersExtension |-> [i \in 1 .. 2 |-> 0],
      mifidFieldsGroups        |-> ZeroMifidFieldsGroups ]

(* Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedAckMessage ==
    { ZeroAckMessage }
        \cup { [ZeroAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.clientOrderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.origClientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroAckMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroAckMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroAckMessage EXCEPT !.ackType = one] : one \in Sample(1) }
        \cup { [ZeroAckMessage EXCEPT !.ackPhase = one] : one \in Sample(1) }
        \cup { [ZeroAckMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.orderPriority = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.orderPxOptional = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.orderQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.ackQualifiers = one] : one \in Sample(1) }
        \cup { [ZeroAckMessage EXCEPT !.orderTolerablePrice = one] : one \in Sample(8) }
        \cup { [ZeroAckMessage EXCEPT !.orderQualifiersExtension = one] : one \in Sample(2) }
        \cup { [ZeroAckMessage EXCEPT !.mifidFieldsGroups = one] : one \in CheckedMifidFieldsGroups }

(***************************************************************************)
(* Fill Optional Field Group: 32 bytes                                     *)
(***************************************************************************)

FillOptionalFieldGroup ==
    [ counterpartFirmId      : Sample(8),
      otherLegLastPx         : Sample(8),
      packageId              : Sample(12),
      underlyingInstrumentId : Sample(4) ]

EncodeFillOptionalFieldGroup(message) ==
    message.counterpartFirmId
        \o message.otherLegLastPx
        \o message.packageId
        \o message.underlyingInstrumentId

DecodeFillOptionalFieldGroup(bytes) ==
    LET counterpartFirmId == ReadBytes(bytes, 8) IN IF ~counterpartFirmId.ok THEN Fail ELSE
    LET otherLegLastPx == ReadBytes(counterpartFirmId.rest, 8) IN IF ~otherLegLastPx.ok THEN Fail ELSE
    LET packageId == ReadBytes(otherLegLastPx.rest, 12) IN IF ~packageId.ok THEN Fail ELSE
    LET underlyingInstrumentId == ReadBytes(packageId.rest, 4) IN IF ~underlyingInstrumentId.ok THEN Fail ELSE
    Ok([ counterpartFirmId      |-> counterpartFirmId.value,
         otherLegLastPx         |-> otherLegLastPx.value,
         packageId              |-> packageId.value,
         underlyingInstrumentId |-> underlyingInstrumentId.value ], underlyingInstrumentId.rest)

ZeroFillOptionalFieldGroup ==
    [ counterpartFirmId      |-> [i \in 1 .. 8 |-> 0],
      otherLegLastPx         |-> [i \in 1 .. 8 |-> 0],
      packageId              |-> [i \in 1 .. 12 |-> 0],
      underlyingInstrumentId |-> [i \in 1 .. 4 |-> 0] ]

(* Fill Optional Field Group at zero, then each field in turn at the values it is checked at *)
CheckedFillOptionalFieldGroup ==
    { ZeroFillOptionalFieldGroup }
        \cup { [ZeroFillOptionalFieldGroup EXCEPT !.counterpartFirmId = one] : one \in Sample(8) }
        \cup { [ZeroFillOptionalFieldGroup EXCEPT !.otherLegLastPx = one] : one \in Sample(8) }
        \cup { [ZeroFillOptionalFieldGroup EXCEPT !.packageId = one] : one \in Sample(12) }
        \cup { [ZeroFillOptionalFieldGroup EXCEPT !.underlyingInstrumentId = one] : one \in Sample(4) }

(* A run of Fill Optional Field Group, written one after another *)
RECURSIVE EncodeFillOptionalFieldGroupList(_)
EncodeFillOptionalFieldGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillOptionalFieldGroup(Head(messages)) \o EncodeFillOptionalFieldGroupList(Tail(messages))

(* As many Fill Optional Field Group as the field that counts them says *)
RECURSIVE ReadFillOptionalFieldGroupList(_, _)
ReadFillOptionalFieldGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillOptionalFieldGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillOptionalFieldGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fill Optional Field Group of each kind, for the lists that carry them *)
OneFillOptionalFieldGroup == { ZeroFillOptionalFieldGroup }

(***************************************************************************)
(* Fill Optional Field Groups                                              *)
(***************************************************************************)

FillOptionalFieldGroups ==
    [ blockLengthShort       : Sample(1),
      fillOptionalFieldGroup : SampleLists(OneFillOptionalFieldGroup) ]

EncodeFillOptionalFieldGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.fillOptionalFieldGroup), 1)
        \o EncodeFillOptionalFieldGroupList(message.fillOptionalFieldGroup)

DecodeFillOptionalFieldGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillOptionalFieldGroup == ReadFillOptionalFieldGroupList(numInGroup.rest, numInGroup.value) IN IF ~fillOptionalFieldGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort       |-> blockLengthShort.value,
         fillOptionalFieldGroup |-> fillOptionalFieldGroup.value ], fillOptionalFieldGroup.rest)

ZeroFillOptionalFieldGroups ==
    [ blockLengthShort       |-> [i \in 1 .. 1 |-> 0],
      fillOptionalFieldGroup |-> << >> ]

(* Fill Optional Field Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillOptionalFieldGroups ==
    { ZeroFillOptionalFieldGroups }
        \cup { [ZeroFillOptionalFieldGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroFillOptionalFieldGroups EXCEPT !.fillOptionalFieldGroup = one] : one \in SampleLists(OneFillOptionalFieldGroup) }

(***************************************************************************)
(* Fill Strategy Field Group: 41 bytes                                     *)
(***************************************************************************)

FillStrategyFieldGroup ==
    [ legLastPx             : Sample(8),
      legLastQty            : Sample(8),
      legInstrumentId       : Sample(4),
      legSideOptional       : Sample(1),
      executionIdOptional   : Sample(4),
      tradeUniqueIdentifier : Sample(16) ]

EncodeFillStrategyFieldGroup(message) ==
    message.legLastPx
        \o message.legLastQty
        \o message.legInstrumentId
        \o message.legSideOptional
        \o message.executionIdOptional
        \o message.tradeUniqueIdentifier

DecodeFillStrategyFieldGroup(bytes) ==
    LET legLastPx == ReadBytes(bytes, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legLastPx.rest, 8) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legInstrumentId == ReadBytes(legLastQty.rest, 4) IN IF ~legInstrumentId.ok THEN Fail ELSE
    LET legSideOptional == ReadBytes(legInstrumentId.rest, 1) IN IF ~legSideOptional.ok THEN Fail ELSE
    LET executionIdOptional == ReadBytes(legSideOptional.rest, 4) IN IF ~executionIdOptional.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(executionIdOptional.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    Ok([ legLastPx             |-> legLastPx.value,
         legLastQty            |-> legLastQty.value,
         legInstrumentId       |-> legInstrumentId.value,
         legSideOptional       |-> legSideOptional.value,
         executionIdOptional   |-> executionIdOptional.value,
         tradeUniqueIdentifier |-> tradeUniqueIdentifier.value ], tradeUniqueIdentifier.rest)

ZeroFillStrategyFieldGroup ==
    [ legLastPx             |-> [i \in 1 .. 8 |-> 0],
      legLastQty            |-> [i \in 1 .. 8 |-> 0],
      legInstrumentId       |-> [i \in 1 .. 4 |-> 0],
      legSideOptional       |-> [i \in 1 .. 1 |-> 0],
      executionIdOptional   |-> [i \in 1 .. 4 |-> 0],
      tradeUniqueIdentifier |-> [i \in 1 .. 16 |-> 0] ]

(* Fill Strategy Field Group at zero, then each field in turn at the values it is checked at *)
CheckedFillStrategyFieldGroup ==
    { ZeroFillStrategyFieldGroup }
        \cup { [ZeroFillStrategyFieldGroup EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroFillStrategyFieldGroup EXCEPT !.legLastQty = one] : one \in Sample(8) }
        \cup { [ZeroFillStrategyFieldGroup EXCEPT !.legInstrumentId = one] : one \in Sample(4) }
        \cup { [ZeroFillStrategyFieldGroup EXCEPT !.legSideOptional = one] : one \in Sample(1) }
        \cup { [ZeroFillStrategyFieldGroup EXCEPT !.executionIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroFillStrategyFieldGroup EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }

(* A run of Fill Strategy Field Group, written one after another *)
RECURSIVE EncodeFillStrategyFieldGroupList(_)
EncodeFillStrategyFieldGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillStrategyFieldGroup(Head(messages)) \o EncodeFillStrategyFieldGroupList(Tail(messages))

(* As many Fill Strategy Field Group as the field that counts them says *)
RECURSIVE ReadFillStrategyFieldGroupList(_, _)
ReadFillStrategyFieldGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillStrategyFieldGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillStrategyFieldGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fill Strategy Field Group of each kind, for the lists that carry them *)
OneFillStrategyFieldGroup == { ZeroFillStrategyFieldGroup }

(***************************************************************************)
(* Fill Strategy Field Groups                                              *)
(***************************************************************************)

FillStrategyFieldGroups ==
    [ blockLengthShort       : Sample(1),
      fillStrategyFieldGroup : SampleLists(OneFillStrategyFieldGroup) ]

EncodeFillStrategyFieldGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.fillStrategyFieldGroup), 1)
        \o EncodeFillStrategyFieldGroupList(message.fillStrategyFieldGroup)

DecodeFillStrategyFieldGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillStrategyFieldGroup == ReadFillStrategyFieldGroupList(numInGroup.rest, numInGroup.value) IN IF ~fillStrategyFieldGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort       |-> blockLengthShort.value,
         fillStrategyFieldGroup |-> fillStrategyFieldGroup.value ], fillStrategyFieldGroup.rest)

ZeroFillStrategyFieldGroups ==
    [ blockLengthShort       |-> [i \in 1 .. 1 |-> 0],
      fillStrategyFieldGroup |-> << >> ]

(* Fill Strategy Field Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillStrategyFieldGroups ==
    { ZeroFillStrategyFieldGroups }
        \cup { [ZeroFillStrategyFieldGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroFillStrategyFieldGroups EXCEPT !.fillStrategyFieldGroup = one] : one \in SampleLists(OneFillStrategyFieldGroup) }

(***************************************************************************)
(* Mifid Fields Group: 9 bytes                                             *)
(***************************************************************************)

MifidFieldsGroup2 ==
    [ executionWithinFirmShortCodeOptional : Sample(4),
      clientIdentificationShortcode        : Sample(4),
      mifidIndicatorsOptional              : Sample(1) ]

EncodeMifidFieldsGroup2(message) ==
    message.executionWithinFirmShortCodeOptional
        \o message.clientIdentificationShortcode
        \o message.mifidIndicatorsOptional

DecodeMifidFieldsGroup2(bytes) ==
    LET executionWithinFirmShortCodeOptional == ReadBytes(bytes, 4) IN IF ~executionWithinFirmShortCodeOptional.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCodeOptional.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET mifidIndicatorsOptional == ReadBytes(clientIdentificationShortcode.rest, 1) IN IF ~mifidIndicatorsOptional.ok THEN Fail ELSE
    Ok([ executionWithinFirmShortCodeOptional |-> executionWithinFirmShortCodeOptional.value,
         clientIdentificationShortcode        |-> clientIdentificationShortcode.value,
         mifidIndicatorsOptional              |-> mifidIndicatorsOptional.value ], mifidIndicatorsOptional.rest)

ZeroMifidFieldsGroup2 ==
    [ executionWithinFirmShortCodeOptional |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode        |-> [i \in 1 .. 4 |-> 0],
      mifidIndicatorsOptional              |-> [i \in 1 .. 1 |-> 0] ]

(* Mifid Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroup2 ==
    { ZeroMifidFieldsGroup2 }
        \cup { [ZeroMifidFieldsGroup2 EXCEPT !.executionWithinFirmShortCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup2 EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup2 EXCEPT !.mifidIndicatorsOptional = one] : one \in Sample(1) }

(* A run of Mifid Fields Group, written one after another *)
RECURSIVE EncodeMifidFieldsGroup2List(_)
EncodeMifidFieldsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMifidFieldsGroup2(Head(messages)) \o EncodeMifidFieldsGroup2List(Tail(messages))

(* As many Mifid Fields Group as the field that counts them says *)
RECURSIVE ReadMifidFieldsGroup2List(_, _)
ReadMifidFieldsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMifidFieldsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMifidFieldsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mifid Fields Group of each kind, for the lists that carry them *)
OneMifidFieldsGroup2 == { ZeroMifidFieldsGroup2 }

(***************************************************************************)
(* Mifid Fields Groups                                                     *)
(***************************************************************************)

MifidFieldsGroups2 ==
    [ blockLengthShort : Sample(1),
      mifidFieldsGroup : SampleLists(OneMifidFieldsGroup2) ]

EncodeMifidFieldsGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mifidFieldsGroup), 1)
        \o EncodeMifidFieldsGroup2List(message.mifidFieldsGroup)

DecodeMifidFieldsGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mifidFieldsGroup == ReadMifidFieldsGroup2List(numInGroup.rest, numInGroup.value) IN IF ~mifidFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         mifidFieldsGroup |-> mifidFieldsGroup.value ], mifidFieldsGroup.rest)

ZeroMifidFieldsGroups2 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      mifidFieldsGroup |-> << >> ]

(* Mifid Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroups2 ==
    { ZeroMifidFieldsGroups2 }
        \cup { [ZeroMifidFieldsGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMifidFieldsGroups2 EXCEPT !.mifidFieldsGroup = one] : one \in SampleLists(OneMifidFieldsGroup2) }

(***************************************************************************)
(* Fill Derivatives Field Group: 17 bytes                                  *)
(***************************************************************************)

FillDerivativesFieldGroup ==
    [ evaluatedPrice       : Sample(8),
      messagePriceNotation : Sample(1),
      finalSymbolIndex     : Sample(4),
      finalExecutionId     : Sample(4) ]

EncodeFillDerivativesFieldGroup(message) ==
    message.evaluatedPrice
        \o message.messagePriceNotation
        \o message.finalSymbolIndex
        \o message.finalExecutionId

DecodeFillDerivativesFieldGroup(bytes) ==
    LET evaluatedPrice == ReadBytes(bytes, 8) IN IF ~evaluatedPrice.ok THEN Fail ELSE
    LET messagePriceNotation == ReadBytes(evaluatedPrice.rest, 1) IN IF ~messagePriceNotation.ok THEN Fail ELSE
    LET finalSymbolIndex == ReadBytes(messagePriceNotation.rest, 4) IN IF ~finalSymbolIndex.ok THEN Fail ELSE
    LET finalExecutionId == ReadBytes(finalSymbolIndex.rest, 4) IN IF ~finalExecutionId.ok THEN Fail ELSE
    Ok([ evaluatedPrice       |-> evaluatedPrice.value,
         messagePriceNotation |-> messagePriceNotation.value,
         finalSymbolIndex     |-> finalSymbolIndex.value,
         finalExecutionId     |-> finalExecutionId.value ], finalExecutionId.rest)

ZeroFillDerivativesFieldGroup ==
    [ evaluatedPrice       |-> [i \in 1 .. 8 |-> 0],
      messagePriceNotation |-> [i \in 1 .. 1 |-> 0],
      finalSymbolIndex     |-> [i \in 1 .. 4 |-> 0],
      finalExecutionId     |-> [i \in 1 .. 4 |-> 0] ]

(* Fill Derivatives Field Group at zero, then each field in turn at the values it is checked at *)
CheckedFillDerivativesFieldGroup ==
    { ZeroFillDerivativesFieldGroup }
        \cup { [ZeroFillDerivativesFieldGroup EXCEPT !.evaluatedPrice = one] : one \in Sample(8) }
        \cup { [ZeroFillDerivativesFieldGroup EXCEPT !.messagePriceNotation = one] : one \in Sample(1) }
        \cup { [ZeroFillDerivativesFieldGroup EXCEPT !.finalSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroFillDerivativesFieldGroup EXCEPT !.finalExecutionId = one] : one \in Sample(4) }

(* A run of Fill Derivatives Field Group, written one after another *)
RECURSIVE EncodeFillDerivativesFieldGroupList(_)
EncodeFillDerivativesFieldGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFillDerivativesFieldGroup(Head(messages)) \o EncodeFillDerivativesFieldGroupList(Tail(messages))

(* As many Fill Derivatives Field Group as the field that counts them says *)
RECURSIVE ReadFillDerivativesFieldGroupList(_, _)
ReadFillDerivativesFieldGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFillDerivativesFieldGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFillDerivativesFieldGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Fill Derivatives Field Group of each kind, for the lists that carry them *)
OneFillDerivativesFieldGroup == { ZeroFillDerivativesFieldGroup }

(***************************************************************************)
(* Fill Derivatives Field Groups                                           *)
(***************************************************************************)

FillDerivativesFieldGroups ==
    [ blockLengthShort          : Sample(1),
      fillDerivativesFieldGroup : SampleLists(OneFillDerivativesFieldGroup) ]

EncodeFillDerivativesFieldGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.fillDerivativesFieldGroup), 1)
        \o EncodeFillDerivativesFieldGroupList(message.fillDerivativesFieldGroup)

DecodeFillDerivativesFieldGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fillDerivativesFieldGroup == ReadFillDerivativesFieldGroupList(numInGroup.rest, numInGroup.value) IN IF ~fillDerivativesFieldGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort          |-> blockLengthShort.value,
         fillDerivativesFieldGroup |-> fillDerivativesFieldGroup.value ], fillDerivativesFieldGroup.rest)

ZeroFillDerivativesFieldGroups ==
    [ blockLengthShort          |-> [i \in 1 .. 1 |-> 0],
      fillDerivativesFieldGroup |-> << >> ]

(* Fill Derivatives Field Groups at zero, then each field in turn at the values it is checked at *)
CheckedFillDerivativesFieldGroups ==
    { ZeroFillDerivativesFieldGroups }
        \cup { [ZeroFillDerivativesFieldGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroFillDerivativesFieldGroups EXCEPT !.fillDerivativesFieldGroup = one] : one \in SampleLists(OneFillDerivativesFieldGroup) }

(***************************************************************************)
(* Fill Message                                                            *)
(***************************************************************************)

FillMessage ==
    [ msgSeqNum                  : Sample(4),
      firmId                     : Sample(8),
      tradeTime                  : Sample(8),
      bookOutTimeOptional        : Sample(8),
      oegInFromMeOptional        : Sample(8),
      oegOutToMemberOptional     : Sample(8),
      clientOrderIdOptional      : Sample(8),
      symbolIndex                : Sample(4),
      emm                        : Sample(1),
      side                       : Sample(1),
      tradeType                  : Sample(1),
      tradeQualifier             : Sample(1),
      orderId                    : Sample(8),
      lastTradedPx               : Sample(8),
      lastShares                 : Sample(8),
      leavesQty                  : Sample(8),
      executionId                : Sample(4),
      executionPhase             : Sample(1),
      lisTransactionId           : Sample(4),
      escbMembership             : Sample(1),
      tradeUniqueIdentifier      : Sample(16),
      fillOptionalFieldGroups    : FillOptionalFieldGroups,
      fillStrategyFieldGroups    : FillStrategyFieldGroups,
      mifidFieldsGroups          : MifidFieldsGroups2,
      fillDerivativesFieldGroups : FillDerivativesFieldGroups ]

EncodeFillMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.tradeTime
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.clientOrderIdOptional
        \o message.symbolIndex
        \o message.emm
        \o message.side
        \o message.tradeType
        \o message.tradeQualifier
        \o message.orderId
        \o message.lastTradedPx
        \o message.lastShares
        \o message.leavesQty
        \o message.executionId
        \o message.executionPhase
        \o message.lisTransactionId
        \o message.escbMembership
        \o message.tradeUniqueIdentifier
        \o EncodeFillOptionalFieldGroups(message.fillOptionalFieldGroups)
        \o EncodeFillStrategyFieldGroups(message.fillStrategyFieldGroups)
        \o EncodeMifidFieldsGroups2(message.mifidFieldsGroups)
        \o EncodeFillDerivativesFieldGroups(message.fillDerivativesFieldGroups)

DecodeFillMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(firmId.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(tradeTime.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET clientOrderIdOptional == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~clientOrderIdOptional.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderIdOptional.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET side == ReadBytes(emm.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET tradeType == ReadBytes(side.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET tradeQualifier == ReadBytes(tradeType.rest, 1) IN IF ~tradeQualifier.ok THEN Fail ELSE
    LET orderId == ReadBytes(tradeQualifier.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET lastTradedPx == ReadBytes(orderId.rest, 8) IN IF ~lastTradedPx.ok THEN Fail ELSE
    LET lastShares == ReadBytes(lastTradedPx.rest, 8) IN IF ~lastShares.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastShares.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET executionId == ReadBytes(leavesQty.rest, 4) IN IF ~executionId.ok THEN Fail ELSE
    LET executionPhase == ReadBytes(executionId.rest, 1) IN IF ~executionPhase.ok THEN Fail ELSE
    LET lisTransactionId == ReadBytes(executionPhase.rest, 4) IN IF ~lisTransactionId.ok THEN Fail ELSE
    LET escbMembership == ReadBytes(lisTransactionId.rest, 1) IN IF ~escbMembership.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(escbMembership.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    LET fillOptionalFieldGroups == DecodeFillOptionalFieldGroups(tradeUniqueIdentifier.rest) IN IF ~fillOptionalFieldGroups.ok THEN Fail ELSE
    LET fillStrategyFieldGroups == DecodeFillStrategyFieldGroups(fillOptionalFieldGroups.rest) IN IF ~fillStrategyFieldGroups.ok THEN Fail ELSE
    LET mifidFieldsGroups == DecodeMifidFieldsGroups2(fillStrategyFieldGroups.rest) IN IF ~mifidFieldsGroups.ok THEN Fail ELSE
    LET fillDerivativesFieldGroups == DecodeFillDerivativesFieldGroups(mifidFieldsGroups.rest) IN IF ~fillDerivativesFieldGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                  |-> msgSeqNum.value,
         firmId                     |-> firmId.value,
         tradeTime                  |-> tradeTime.value,
         bookOutTimeOptional        |-> bookOutTimeOptional.value,
         oegInFromMeOptional        |-> oegInFromMeOptional.value,
         oegOutToMemberOptional     |-> oegOutToMemberOptional.value,
         clientOrderIdOptional      |-> clientOrderIdOptional.value,
         symbolIndex                |-> symbolIndex.value,
         emm                        |-> emm.value,
         side                       |-> side.value,
         tradeType                  |-> tradeType.value,
         tradeQualifier             |-> tradeQualifier.value,
         orderId                    |-> orderId.value,
         lastTradedPx               |-> lastTradedPx.value,
         lastShares                 |-> lastShares.value,
         leavesQty                  |-> leavesQty.value,
         executionId                |-> executionId.value,
         executionPhase             |-> executionPhase.value,
         lisTransactionId           |-> lisTransactionId.value,
         escbMembership             |-> escbMembership.value,
         tradeUniqueIdentifier      |-> tradeUniqueIdentifier.value,
         fillOptionalFieldGroups    |-> fillOptionalFieldGroups.value,
         fillStrategyFieldGroups    |-> fillStrategyFieldGroups.value,
         mifidFieldsGroups          |-> mifidFieldsGroups.value,
         fillDerivativesFieldGroups |-> fillDerivativesFieldGroups.value ], fillDerivativesFieldGroups.rest)

ZeroFillMessage ==
    [ msgSeqNum                  |-> [i \in 1 .. 4 |-> 0],
      firmId                     |-> [i \in 1 .. 8 |-> 0],
      tradeTime                  |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional        |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional        |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional     |-> [i \in 1 .. 8 |-> 0],
      clientOrderIdOptional      |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                |-> [i \in 1 .. 4 |-> 0],
      emm                        |-> [i \in 1 .. 1 |-> 0],
      side                       |-> [i \in 1 .. 1 |-> 0],
      tradeType                  |-> [i \in 1 .. 1 |-> 0],
      tradeQualifier             |-> [i \in 1 .. 1 |-> 0],
      orderId                    |-> [i \in 1 .. 8 |-> 0],
      lastTradedPx               |-> [i \in 1 .. 8 |-> 0],
      lastShares                 |-> [i \in 1 .. 8 |-> 0],
      leavesQty                  |-> [i \in 1 .. 8 |-> 0],
      executionId                |-> [i \in 1 .. 4 |-> 0],
      executionPhase             |-> [i \in 1 .. 1 |-> 0],
      lisTransactionId           |-> [i \in 1 .. 4 |-> 0],
      escbMembership             |-> [i \in 1 .. 1 |-> 0],
      tradeUniqueIdentifier      |-> [i \in 1 .. 16 |-> 0],
      fillOptionalFieldGroups    |-> ZeroFillOptionalFieldGroups,
      fillStrategyFieldGroups    |-> ZeroFillStrategyFieldGroups,
      mifidFieldsGroups          |-> ZeroMifidFieldsGroups2,
      fillDerivativesFieldGroups |-> ZeroFillDerivativesFieldGroups ]

(* Fill Message at zero, then each field in turn at the values it is checked at *)
CheckedFillMessage ==
    { ZeroFillMessage }
        \cup { [ZeroFillMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroFillMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.clientOrderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroFillMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroFillMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroFillMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroFillMessage EXCEPT !.tradeQualifier = one] : one \in Sample(1) }
        \cup { [ZeroFillMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.lastTradedPx = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.lastShares = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroFillMessage EXCEPT !.executionId = one] : one \in Sample(4) }
        \cup { [ZeroFillMessage EXCEPT !.executionPhase = one] : one \in Sample(1) }
        \cup { [ZeroFillMessage EXCEPT !.lisTransactionId = one] : one \in Sample(4) }
        \cup { [ZeroFillMessage EXCEPT !.escbMembership = one] : one \in Sample(1) }
        \cup { [ZeroFillMessage EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }
        \cup { [ZeroFillMessage EXCEPT !.fillOptionalFieldGroups = one] : one \in CheckedFillOptionalFieldGroups }
        \cup { [ZeroFillMessage EXCEPT !.fillStrategyFieldGroups = one] : one \in CheckedFillStrategyFieldGroups }
        \cup { [ZeroFillMessage EXCEPT !.mifidFieldsGroups = one] : one \in CheckedMifidFieldsGroups2 }
        \cup { [ZeroFillMessage EXCEPT !.fillDerivativesFieldGroups = one] : one \in CheckedFillDerivativesFieldGroups }

(***************************************************************************)
(* Mifid Fields Group: 9 bytes                                             *)
(***************************************************************************)

MifidFieldsGroup3 ==
    [ executionWithinFirmShortCodeOptional : Sample(4),
      clientIdentificationShortcode        : Sample(4),
      mifidIndicatorsOptional              : Sample(1) ]

EncodeMifidFieldsGroup3(message) ==
    message.executionWithinFirmShortCodeOptional
        \o message.clientIdentificationShortcode
        \o message.mifidIndicatorsOptional

DecodeMifidFieldsGroup3(bytes) ==
    LET executionWithinFirmShortCodeOptional == ReadBytes(bytes, 4) IN IF ~executionWithinFirmShortCodeOptional.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCodeOptional.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET mifidIndicatorsOptional == ReadBytes(clientIdentificationShortcode.rest, 1) IN IF ~mifidIndicatorsOptional.ok THEN Fail ELSE
    Ok([ executionWithinFirmShortCodeOptional |-> executionWithinFirmShortCodeOptional.value,
         clientIdentificationShortcode        |-> clientIdentificationShortcode.value,
         mifidIndicatorsOptional              |-> mifidIndicatorsOptional.value ], mifidIndicatorsOptional.rest)

ZeroMifidFieldsGroup3 ==
    [ executionWithinFirmShortCodeOptional |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode        |-> [i \in 1 .. 4 |-> 0],
      mifidIndicatorsOptional              |-> [i \in 1 .. 1 |-> 0] ]

(* Mifid Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroup3 ==
    { ZeroMifidFieldsGroup3 }
        \cup { [ZeroMifidFieldsGroup3 EXCEPT !.executionWithinFirmShortCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup3 EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup3 EXCEPT !.mifidIndicatorsOptional = one] : one \in Sample(1) }

(* A run of Mifid Fields Group, written one after another *)
RECURSIVE EncodeMifidFieldsGroup3List(_)
EncodeMifidFieldsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMifidFieldsGroup3(Head(messages)) \o EncodeMifidFieldsGroup3List(Tail(messages))

(* As many Mifid Fields Group as the field that counts them says *)
RECURSIVE ReadMifidFieldsGroup3List(_, _)
ReadMifidFieldsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMifidFieldsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMifidFieldsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mifid Fields Group of each kind, for the lists that carry them *)
OneMifidFieldsGroup3 == { ZeroMifidFieldsGroup3 }

(***************************************************************************)
(* Mifid Fields Groups                                                     *)
(***************************************************************************)

MifidFieldsGroups3 ==
    [ blockLengthShort : Sample(1),
      mifidFieldsGroup : SampleLists(OneMifidFieldsGroup3) ]

EncodeMifidFieldsGroups3(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mifidFieldsGroup), 1)
        \o EncodeMifidFieldsGroup3List(message.mifidFieldsGroup)

DecodeMifidFieldsGroups3(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mifidFieldsGroup == ReadMifidFieldsGroup3List(numInGroup.rest, numInGroup.value) IN IF ~mifidFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         mifidFieldsGroup |-> mifidFieldsGroup.value ], mifidFieldsGroup.rest)

ZeroMifidFieldsGroups3 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      mifidFieldsGroup |-> << >> ]

(* Mifid Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroups3 ==
    { ZeroMifidFieldsGroups3 }
        \cup { [ZeroMifidFieldsGroups3 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMifidFieldsGroups3 EXCEPT !.mifidFieldsGroup = one] : one \in SampleLists(OneMifidFieldsGroup3) }

(***************************************************************************)
(* Kill Message                                                            *)
(***************************************************************************)

KillMessage ==
    [ msgSeqNum                : Sample(4),
      firmId                   : Sample(8),
      sendingTimeOptional      : Sample(8),
      oegInFromMember          : Sample(8),
      oegOutTimeToMe           : Sample(8),
      bookIn                   : Sample(8),
      bookOutTimeOptional      : Sample(8),
      oegInFromMeOptional      : Sample(8),
      oegOutToMemberOptional   : Sample(8),
      clientOrderIdOptional    : Sample(8),
      origClientOrderId        : Sample(8),
      orderId                  : Sample(8),
      symbolIndex              : Sample(4),
      emm                      : Sample(1),
      killReason               : Sample(2),
      ackQualifiersOptional    : Sample(1),
      orderQualifiersExtension : Sample(2),
      mifidFieldsGroups        : MifidFieldsGroups3 ]

EncodeKillMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookIn
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.clientOrderIdOptional
        \o message.origClientOrderId
        \o message.orderId
        \o message.symbolIndex
        \o message.emm
        \o message.killReason
        \o message.ackQualifiersOptional
        \o message.orderQualifiersExtension
        \o EncodeMifidFieldsGroups3(message.mifidFieldsGroups)

DecodeKillMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmId.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookIn == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET clientOrderIdOptional == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~clientOrderIdOptional.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(clientOrderIdOptional.rest, 8) IN IF ~origClientOrderId.ok THEN Fail ELSE
    LET orderId == ReadBytes(origClientOrderId.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(orderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET killReason == ReadBytes(emm.rest, 2) IN IF ~killReason.ok THEN Fail ELSE
    LET ackQualifiersOptional == ReadBytes(killReason.rest, 1) IN IF ~ackQualifiersOptional.ok THEN Fail ELSE
    LET orderQualifiersExtension == ReadBytes(ackQualifiersOptional.rest, 2) IN IF ~orderQualifiersExtension.ok THEN Fail ELSE
    LET mifidFieldsGroups == DecodeMifidFieldsGroups3(orderQualifiersExtension.rest) IN IF ~mifidFieldsGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                |-> msgSeqNum.value,
         firmId                   |-> firmId.value,
         sendingTimeOptional      |-> sendingTimeOptional.value,
         oegInFromMember          |-> oegInFromMember.value,
         oegOutTimeToMe           |-> oegOutTimeToMe.value,
         bookIn                   |-> bookIn.value,
         bookOutTimeOptional      |-> bookOutTimeOptional.value,
         oegInFromMeOptional      |-> oegInFromMeOptional.value,
         oegOutToMemberOptional   |-> oegOutToMemberOptional.value,
         clientOrderIdOptional    |-> clientOrderIdOptional.value,
         origClientOrderId        |-> origClientOrderId.value,
         orderId                  |-> orderId.value,
         symbolIndex              |-> symbolIndex.value,
         emm                      |-> emm.value,
         killReason               |-> killReason.value,
         ackQualifiersOptional    |-> ackQualifiersOptional.value,
         orderQualifiersExtension |-> orderQualifiersExtension.value,
         mifidFieldsGroups        |-> mifidFieldsGroups.value ], mifidFieldsGroups.rest)

ZeroKillMessage ==
    [ msgSeqNum                |-> [i \in 1 .. 4 |-> 0],
      firmId                   |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional      |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember          |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe           |-> [i \in 1 .. 8 |-> 0],
      bookIn                   |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional      |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional      |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional   |-> [i \in 1 .. 8 |-> 0],
      clientOrderIdOptional    |-> [i \in 1 .. 8 |-> 0],
      origClientOrderId        |-> [i \in 1 .. 8 |-> 0],
      orderId                  |-> [i \in 1 .. 8 |-> 0],
      symbolIndex              |-> [i \in 1 .. 4 |-> 0],
      emm                      |-> [i \in 1 .. 1 |-> 0],
      killReason               |-> [i \in 1 .. 2 |-> 0],
      ackQualifiersOptional    |-> [i \in 1 .. 1 |-> 0],
      orderQualifiersExtension |-> [i \in 1 .. 2 |-> 0],
      mifidFieldsGroups        |-> ZeroMifidFieldsGroups3 ]

(* Kill Message at zero, then each field in turn at the values it is checked at *)
CheckedKillMessage ==
    { ZeroKillMessage }
        \cup { [ZeroKillMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroKillMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.clientOrderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.origClientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroKillMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroKillMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroKillMessage EXCEPT !.killReason = one] : one \in Sample(2) }
        \cup { [ZeroKillMessage EXCEPT !.ackQualifiersOptional = one] : one \in Sample(1) }
        \cup { [ZeroKillMessage EXCEPT !.orderQualifiersExtension = one] : one \in Sample(2) }
        \cup { [ZeroKillMessage EXCEPT !.mifidFieldsGroups = one] : one \in CheckedMifidFieldsGroups3 }

(***************************************************************************)
(* Free Text Group: 18 bytes                                               *)
(***************************************************************************)

FreeTextGroup2 ==
    [ freeText : Sample(18) ]

EncodeFreeTextGroup2(message) ==
    message.freeText

DecodeFreeTextGroup2(bytes) ==
    LET freeText == ReadBytes(bytes, 18) IN IF ~freeText.ok THEN Fail ELSE
    Ok([ freeText |-> freeText.value ], freeText.rest)

ZeroFreeTextGroup2 ==
    [ freeText |-> [i \in 1 .. 18 |-> 0] ]

(* Free Text Group at zero, then each field in turn at the values it is checked at *)
CheckedFreeTextGroup2 ==
    { ZeroFreeTextGroup2 }
        \cup { [ZeroFreeTextGroup2 EXCEPT !.freeText = one] : one \in Sample(18) }

(* A run of Free Text Group, written one after another *)
RECURSIVE EncodeFreeTextGroup2List(_)
EncodeFreeTextGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFreeTextGroup2(Head(messages)) \o EncodeFreeTextGroup2List(Tail(messages))

(* As many Free Text Group as the field that counts them says *)
RECURSIVE ReadFreeTextGroup2List(_, _)
ReadFreeTextGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFreeTextGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFreeTextGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Free Text Group of each kind, for the lists that carry them *)
OneFreeTextGroup2 == { ZeroFreeTextGroup2 }

(***************************************************************************)
(* Free Text Groups                                                        *)
(***************************************************************************)

FreeTextGroups2 ==
    [ blockLengthShort : Sample(1),
      freeTextGroup    : SampleLists(OneFreeTextGroup2) ]

EncodeFreeTextGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.freeTextGroup), 1)
        \o EncodeFreeTextGroup2List(message.freeTextGroup)

DecodeFreeTextGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET freeTextGroup == ReadFreeTextGroup2List(numInGroup.rest, numInGroup.value) IN IF ~freeTextGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         freeTextGroup    |-> freeTextGroup.value ], freeTextGroup.rest)

ZeroFreeTextGroups2 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      freeTextGroup    |-> << >> ]

(* Free Text Groups at zero, then each field in turn at the values it is checked at *)
CheckedFreeTextGroups2 ==
    { ZeroFreeTextGroups2 }
        \cup { [ZeroFreeTextGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroFreeTextGroups2 EXCEPT !.freeTextGroup = one] : one \in SampleLists(OneFreeTextGroup2) }

(***************************************************************************)
(* Cancel Replace Optional Field Group: 34 bytes                           *)
(***************************************************************************)

CancelReplaceOptionalFieldGroup ==
    [ stopPx                   : Sample(8),
      pegOffset                : Sample(1),
      undisclosedPrice         : Sample(8),
      disclosedQty             : Sample(8),
      orderExpirationTime      : Sample(4),
      orderExpirationDate      : Sample(2),
      tradingSession           : Sample(1),
      stopTriggeredTimeInForce : Sample(1),
      undisclosedIcebergType   : Sample(1) ]

EncodeCancelReplaceOptionalFieldGroup(message) ==
    message.stopPx
        \o message.pegOffset
        \o message.undisclosedPrice
        \o message.disclosedQty
        \o message.orderExpirationTime
        \o message.orderExpirationDate
        \o message.tradingSession
        \o message.stopTriggeredTimeInForce
        \o message.undisclosedIcebergType

DecodeCancelReplaceOptionalFieldGroup(bytes) ==
    LET stopPx == ReadBytes(bytes, 8) IN IF ~stopPx.ok THEN Fail ELSE
    LET pegOffset == ReadBytes(stopPx.rest, 1) IN IF ~pegOffset.ok THEN Fail ELSE
    LET undisclosedPrice == ReadBytes(pegOffset.rest, 8) IN IF ~undisclosedPrice.ok THEN Fail ELSE
    LET disclosedQty == ReadBytes(undisclosedPrice.rest, 8) IN IF ~disclosedQty.ok THEN Fail ELSE
    LET orderExpirationTime == ReadBytes(disclosedQty.rest, 4) IN IF ~orderExpirationTime.ok THEN Fail ELSE
    LET orderExpirationDate == ReadBytes(orderExpirationTime.rest, 2) IN IF ~orderExpirationDate.ok THEN Fail ELSE
    LET tradingSession == ReadBytes(orderExpirationDate.rest, 1) IN IF ~tradingSession.ok THEN Fail ELSE
    LET stopTriggeredTimeInForce == ReadBytes(tradingSession.rest, 1) IN IF ~stopTriggeredTimeInForce.ok THEN Fail ELSE
    LET undisclosedIcebergType == ReadBytes(stopTriggeredTimeInForce.rest, 1) IN IF ~undisclosedIcebergType.ok THEN Fail ELSE
    Ok([ stopPx                   |-> stopPx.value,
         pegOffset                |-> pegOffset.value,
         undisclosedPrice         |-> undisclosedPrice.value,
         disclosedQty             |-> disclosedQty.value,
         orderExpirationTime      |-> orderExpirationTime.value,
         orderExpirationDate      |-> orderExpirationDate.value,
         tradingSession           |-> tradingSession.value,
         stopTriggeredTimeInForce |-> stopTriggeredTimeInForce.value,
         undisclosedIcebergType   |-> undisclosedIcebergType.value ], undisclosedIcebergType.rest)

ZeroCancelReplaceOptionalFieldGroup ==
    [ stopPx                   |-> [i \in 1 .. 8 |-> 0],
      pegOffset                |-> [i \in 1 .. 1 |-> 0],
      undisclosedPrice         |-> [i \in 1 .. 8 |-> 0],
      disclosedQty             |-> [i \in 1 .. 8 |-> 0],
      orderExpirationTime      |-> [i \in 1 .. 4 |-> 0],
      orderExpirationDate      |-> [i \in 1 .. 2 |-> 0],
      tradingSession           |-> [i \in 1 .. 1 |-> 0],
      stopTriggeredTimeInForce |-> [i \in 1 .. 1 |-> 0],
      undisclosedIcebergType   |-> [i \in 1 .. 1 |-> 0] ]

(* Cancel Replace Optional Field Group at zero, then each field in turn at the values it is checked at *)
CheckedCancelReplaceOptionalFieldGroup ==
    { ZeroCancelReplaceOptionalFieldGroup }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.pegOffset = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.undisclosedPrice = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.disclosedQty = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.orderExpirationTime = one] : one \in Sample(4) }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.orderExpirationDate = one] : one \in Sample(2) }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.tradingSession = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.stopTriggeredTimeInForce = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceOptionalFieldGroup EXCEPT !.undisclosedIcebergType = one] : one \in Sample(1) }

(* A run of Cancel Replace Optional Field Group, written one after another *)
RECURSIVE EncodeCancelReplaceOptionalFieldGroupList(_)
EncodeCancelReplaceOptionalFieldGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCancelReplaceOptionalFieldGroup(Head(messages)) \o EncodeCancelReplaceOptionalFieldGroupList(Tail(messages))

(* As many Cancel Replace Optional Field Group as the field that counts them says *)
RECURSIVE ReadCancelReplaceOptionalFieldGroupList(_, _)
ReadCancelReplaceOptionalFieldGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCancelReplaceOptionalFieldGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCancelReplaceOptionalFieldGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cancel Replace Optional Field Group of each kind, for the lists that carry them *)
OneCancelReplaceOptionalFieldGroup == { ZeroCancelReplaceOptionalFieldGroup }

(***************************************************************************)
(* Cancel Replace Optional Field Groups                                    *)
(***************************************************************************)

CancelReplaceOptionalFieldGroups ==
    [ blockLengthShort                : Sample(1),
      cancelReplaceOptionalFieldGroup : SampleLists(OneCancelReplaceOptionalFieldGroup) ]

EncodeCancelReplaceOptionalFieldGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.cancelReplaceOptionalFieldGroup), 1)
        \o EncodeCancelReplaceOptionalFieldGroupList(message.cancelReplaceOptionalFieldGroup)

DecodeCancelReplaceOptionalFieldGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET cancelReplaceOptionalFieldGroup == ReadCancelReplaceOptionalFieldGroupList(numInGroup.rest, numInGroup.value) IN IF ~cancelReplaceOptionalFieldGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                |-> blockLengthShort.value,
         cancelReplaceOptionalFieldGroup |-> cancelReplaceOptionalFieldGroup.value ], cancelReplaceOptionalFieldGroup.rest)

ZeroCancelReplaceOptionalFieldGroups ==
    [ blockLengthShort                |-> [i \in 1 .. 1 |-> 0],
      cancelReplaceOptionalFieldGroup |-> << >> ]

(* Cancel Replace Optional Field Groups at zero, then each field in turn at the values it is checked at *)
CheckedCancelReplaceOptionalFieldGroups ==
    { ZeroCancelReplaceOptionalFieldGroups }
        \cup { [ZeroCancelReplaceOptionalFieldGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceOptionalFieldGroups EXCEPT !.cancelReplaceOptionalFieldGroup = one] : one \in SampleLists(OneCancelReplaceOptionalFieldGroup) }

(***************************************************************************)
(* Cancel Replace Clearing Fields Group: 33 bytes                          *)
(***************************************************************************)

CancelReplaceClearingFieldsGroup ==
    [ clearingFirmId      : Sample(8),
      clientId            : Sample(8),
      accountNumber       : Sample(12),
      technicalOrigin     : Sample(1),
      openClose           : Sample(2),
      clearingInstruction : Sample(2) ]

EncodeCancelReplaceClearingFieldsGroup(message) ==
    message.clearingFirmId
        \o message.clientId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstruction

DecodeCancelReplaceClearingFieldsGroup(bytes) ==
    LET clearingFirmId == ReadBytes(bytes, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET clientId == ReadBytes(clearingFirmId.rest, 8) IN IF ~clientId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(clientId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(openClose.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    Ok([ clearingFirmId      |-> clearingFirmId.value,
         clientId            |-> clientId.value,
         accountNumber       |-> accountNumber.value,
         technicalOrigin     |-> technicalOrigin.value,
         openClose           |-> openClose.value,
         clearingInstruction |-> clearingInstruction.value ], clearingInstruction.rest)

ZeroCancelReplaceClearingFieldsGroup ==
    [ clearingFirmId      |-> [i \in 1 .. 8 |-> 0],
      clientId            |-> [i \in 1 .. 8 |-> 0],
      accountNumber       |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin     |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 2 |-> 0],
      clearingInstruction |-> [i \in 1 .. 2 |-> 0] ]

(* Cancel Replace Clearing Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedCancelReplaceClearingFieldsGroup ==
    { ZeroCancelReplaceClearingFieldsGroup }
        \cup { [ZeroCancelReplaceClearingFieldsGroup EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceClearingFieldsGroup EXCEPT !.clientId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceClearingFieldsGroup EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroCancelReplaceClearingFieldsGroup EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceClearingFieldsGroup EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroCancelReplaceClearingFieldsGroup EXCEPT !.clearingInstruction = one] : one \in Sample(2) }

(* A run of Cancel Replace Clearing Fields Group, written one after another *)
RECURSIVE EncodeCancelReplaceClearingFieldsGroupList(_)
EncodeCancelReplaceClearingFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCancelReplaceClearingFieldsGroup(Head(messages)) \o EncodeCancelReplaceClearingFieldsGroupList(Tail(messages))

(* As many Cancel Replace Clearing Fields Group as the field that counts them says *)
RECURSIVE ReadCancelReplaceClearingFieldsGroupList(_, _)
ReadCancelReplaceClearingFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCancelReplaceClearingFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCancelReplaceClearingFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cancel Replace Clearing Fields Group of each kind, for the lists that carry them *)
OneCancelReplaceClearingFieldsGroup == { ZeroCancelReplaceClearingFieldsGroup }

(***************************************************************************)
(* Cancel Replace Clearing Fields Groups                                   *)
(***************************************************************************)

CancelReplaceClearingFieldsGroups ==
    [ blockLengthShort                 : Sample(1),
      cancelReplaceClearingFieldsGroup : SampleLists(OneCancelReplaceClearingFieldsGroup) ]

EncodeCancelReplaceClearingFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.cancelReplaceClearingFieldsGroup), 1)
        \o EncodeCancelReplaceClearingFieldsGroupList(message.cancelReplaceClearingFieldsGroup)

DecodeCancelReplaceClearingFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET cancelReplaceClearingFieldsGroup == ReadCancelReplaceClearingFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~cancelReplaceClearingFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                 |-> blockLengthShort.value,
         cancelReplaceClearingFieldsGroup |-> cancelReplaceClearingFieldsGroup.value ], cancelReplaceClearingFieldsGroup.rest)

ZeroCancelReplaceClearingFieldsGroups ==
    [ blockLengthShort                 |-> [i \in 1 .. 1 |-> 0],
      cancelReplaceClearingFieldsGroup |-> << >> ]

(* Cancel Replace Clearing Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedCancelReplaceClearingFieldsGroups ==
    { ZeroCancelReplaceClearingFieldsGroups }
        \cup { [ZeroCancelReplaceClearingFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceClearingFieldsGroups EXCEPT !.cancelReplaceClearingFieldsGroup = one] : one \in SampleLists(OneCancelReplaceClearingFieldsGroup) }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups2 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups2(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups2(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups2 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups2 ==
    { ZeroNotUsedGroups2 }
        \cup { [ZeroNotUsedGroups2 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups2 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Other Not Used Groups: 2 bytes                                          *)
(***************************************************************************)

OtherNotUsedGroups2 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeOtherNotUsedGroups2(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeOtherNotUsedGroups2(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroOtherNotUsedGroups2 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Other Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtherNotUsedGroups2 ==
    { ZeroOtherNotUsedGroups2 }
        \cup { [ZeroOtherNotUsedGroups2 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroOtherNotUsedGroups2 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Additional Infos Group: 16 bytes                                        *)
(***************************************************************************)

AdditionalInfosGroup2 ==
    [ longClientId : Sample(16) ]

EncodeAdditionalInfosGroup2(message) ==
    message.longClientId

DecodeAdditionalInfosGroup2(bytes) ==
    LET longClientId == ReadBytes(bytes, 16) IN IF ~longClientId.ok THEN Fail ELSE
    Ok([ longClientId |-> longClientId.value ], longClientId.rest)

ZeroAdditionalInfosGroup2 ==
    [ longClientId |-> [i \in 1 .. 16 |-> 0] ]

(* Additional Infos Group at zero, then each field in turn at the values it is checked at *)
CheckedAdditionalInfosGroup2 ==
    { ZeroAdditionalInfosGroup2 }
        \cup { [ZeroAdditionalInfosGroup2 EXCEPT !.longClientId = one] : one \in Sample(16) }

(* A run of Additional Infos Group, written one after another *)
RECURSIVE EncodeAdditionalInfosGroup2List(_)
EncodeAdditionalInfosGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAdditionalInfosGroup2(Head(messages)) \o EncodeAdditionalInfosGroup2List(Tail(messages))

(* As many Additional Infos Group as the field that counts them says *)
RECURSIVE ReadAdditionalInfosGroup2List(_, _)
ReadAdditionalInfosGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAdditionalInfosGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAdditionalInfosGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Additional Infos Group of each kind, for the lists that carry them *)
OneAdditionalInfosGroup2 == { ZeroAdditionalInfosGroup2 }

(***************************************************************************)
(* Additional Infos Groups                                                 *)
(***************************************************************************)

AdditionalInfosGroups2 ==
    [ blockLengthShort     : Sample(1),
      additionalInfosGroup : SampleLists(OneAdditionalInfosGroup2) ]

EncodeAdditionalInfosGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.additionalInfosGroup), 1)
        \o EncodeAdditionalInfosGroup2List(message.additionalInfosGroup)

DecodeAdditionalInfosGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET additionalInfosGroup == ReadAdditionalInfosGroup2List(numInGroup.rest, numInGroup.value) IN IF ~additionalInfosGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort     |-> blockLengthShort.value,
         additionalInfosGroup |-> additionalInfosGroup.value ], additionalInfosGroup.rest)

ZeroAdditionalInfosGroups2 ==
    [ blockLengthShort     |-> [i \in 1 .. 1 |-> 0],
      additionalInfosGroup |-> << >> ]

(* Additional Infos Groups at zero, then each field in turn at the values it is checked at *)
CheckedAdditionalInfosGroups2 ==
    { ZeroAdditionalInfosGroups2 }
        \cup { [ZeroAdditionalInfosGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroAdditionalInfosGroups2 EXCEPT !.additionalInfosGroup = one] : one \in SampleLists(OneAdditionalInfosGroup2) }

(***************************************************************************)
(* Cancel Replace Message                                                  *)
(***************************************************************************)

CancelReplaceMessage ==
    [ clMsgSeqNum                       : Sample(4),
      firmId                            : Sample(8),
      sendingTime                       : Sample(8),
      executionWithinFirmShortCode      : Sample(4),
      clientIdentificationShortcode     : Sample(4),
      clientOrderId                     : Sample(8),
      orderIdOptional                   : Sample(8),
      origClientOrderId                 : Sample(8),
      orderPxOptional                   : Sample(8),
      orderQty                          : Sample(8),
      symbolIndex                       : Sample(4),
      emm                               : Sample(1),
      side                              : Sample(1),
      orderType                         : Sample(1),
      timeInForce                       : Sample(1),
      accountTypeOptional               : Sample(1),
      lpRoleOptional                    : Sample(1),
      executionInstruction              : Sample(1),
      darkExecutionInstruction          : Sample(1),
      mifidIndicators                   : Sample(1),
      stpid                             : Sample(2),
      freeTextGroups                    : FreeTextGroups2,
      cancelReplaceOptionalFieldGroups  : CancelReplaceOptionalFieldGroups,
      cancelReplaceClearingFieldsGroups : CancelReplaceClearingFieldsGroups,
      notUsedGroups                     : NotUsedGroups2,
      otherNotUsedGroups                : OtherNotUsedGroups2,
      additionalInfosGroups             : AdditionalInfosGroups2 ]

EncodeCancelReplaceMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.orderIdOptional
        \o message.origClientOrderId
        \o message.orderPxOptional
        \o message.orderQty
        \o message.symbolIndex
        \o message.emm
        \o message.side
        \o message.orderType
        \o message.timeInForce
        \o message.accountTypeOptional
        \o message.lpRoleOptional
        \o message.executionInstruction
        \o message.darkExecutionInstruction
        \o message.mifidIndicators
        \o message.stpid
        \o EncodeFreeTextGroups2(message.freeTextGroups)
        \o EncodeCancelReplaceOptionalFieldGroups(message.cancelReplaceOptionalFieldGroups)
        \o EncodeCancelReplaceClearingFieldsGroups(message.cancelReplaceClearingFieldsGroups)
        \o EncodeNotUsedGroups2(message.notUsedGroups)
        \o EncodeOtherNotUsedGroups2(message.otherNotUsedGroups)
        \o EncodeAdditionalInfosGroups2(message.additionalInfosGroups)

DecodeCancelReplaceMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(clientOrderId.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(orderIdOptional.rest, 8) IN IF ~origClientOrderId.ok THEN Fail ELSE
    LET orderPxOptional == ReadBytes(origClientOrderId.rest, 8) IN IF ~orderPxOptional.ok THEN Fail ELSE
    LET orderQty == ReadBytes(orderPxOptional.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(orderQty.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET side == ReadBytes(emm.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderType == ReadBytes(side.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET accountTypeOptional == ReadBytes(timeInForce.rest, 1) IN IF ~accountTypeOptional.ok THEN Fail ELSE
    LET lpRoleOptional == ReadBytes(accountTypeOptional.rest, 1) IN IF ~lpRoleOptional.ok THEN Fail ELSE
    LET executionInstruction == ReadBytes(lpRoleOptional.rest, 1) IN IF ~executionInstruction.ok THEN Fail ELSE
    LET darkExecutionInstruction == ReadBytes(executionInstruction.rest, 1) IN IF ~darkExecutionInstruction.ok THEN Fail ELSE
    LET mifidIndicators == ReadBytes(darkExecutionInstruction.rest, 1) IN IF ~mifidIndicators.ok THEN Fail ELSE
    LET stpid == ReadBytes(mifidIndicators.rest, 2) IN IF ~stpid.ok THEN Fail ELSE
    LET freeTextGroups == DecodeFreeTextGroups2(stpid.rest) IN IF ~freeTextGroups.ok THEN Fail ELSE
    LET cancelReplaceOptionalFieldGroups == DecodeCancelReplaceOptionalFieldGroups(freeTextGroups.rest) IN IF ~cancelReplaceOptionalFieldGroups.ok THEN Fail ELSE
    LET cancelReplaceClearingFieldsGroups == DecodeCancelReplaceClearingFieldsGroups(cancelReplaceOptionalFieldGroups.rest) IN IF ~cancelReplaceClearingFieldsGroups.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups2(cancelReplaceClearingFieldsGroups.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    LET otherNotUsedGroups == DecodeOtherNotUsedGroups2(notUsedGroups.rest) IN IF ~otherNotUsedGroups.ok THEN Fail ELSE
    LET additionalInfosGroups == DecodeAdditionalInfosGroups2(otherNotUsedGroups.rest) IN IF ~additionalInfosGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                       |-> clMsgSeqNum.value,
         firmId                            |-> firmId.value,
         sendingTime                       |-> sendingTime.value,
         executionWithinFirmShortCode      |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode     |-> clientIdentificationShortcode.value,
         clientOrderId                     |-> clientOrderId.value,
         orderIdOptional                   |-> orderIdOptional.value,
         origClientOrderId                 |-> origClientOrderId.value,
         orderPxOptional                   |-> orderPxOptional.value,
         orderQty                          |-> orderQty.value,
         symbolIndex                       |-> symbolIndex.value,
         emm                               |-> emm.value,
         side                              |-> side.value,
         orderType                         |-> orderType.value,
         timeInForce                       |-> timeInForce.value,
         accountTypeOptional               |-> accountTypeOptional.value,
         lpRoleOptional                    |-> lpRoleOptional.value,
         executionInstruction              |-> executionInstruction.value,
         darkExecutionInstruction          |-> darkExecutionInstruction.value,
         mifidIndicators                   |-> mifidIndicators.value,
         stpid                             |-> stpid.value,
         freeTextGroups                    |-> freeTextGroups.value,
         cancelReplaceOptionalFieldGroups  |-> cancelReplaceOptionalFieldGroups.value,
         cancelReplaceClearingFieldsGroups |-> cancelReplaceClearingFieldsGroups.value,
         notUsedGroups                     |-> notUsedGroups.value,
         otherNotUsedGroups                |-> otherNotUsedGroups.value,
         additionalInfosGroups             |-> additionalInfosGroups.value ], additionalInfosGroups.rest)

ZeroCancelReplaceMessage ==
    [ clMsgSeqNum                       |-> [i \in 1 .. 4 |-> 0],
      firmId                            |-> [i \in 1 .. 8 |-> 0],
      sendingTime                       |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode      |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode     |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                     |-> [i \in 1 .. 8 |-> 0],
      orderIdOptional                   |-> [i \in 1 .. 8 |-> 0],
      origClientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      orderPxOptional                   |-> [i \in 1 .. 8 |-> 0],
      orderQty                          |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                       |-> [i \in 1 .. 4 |-> 0],
      emm                               |-> [i \in 1 .. 1 |-> 0],
      side                              |-> [i \in 1 .. 1 |-> 0],
      orderType                         |-> [i \in 1 .. 1 |-> 0],
      timeInForce                       |-> [i \in 1 .. 1 |-> 0],
      accountTypeOptional               |-> [i \in 1 .. 1 |-> 0],
      lpRoleOptional                    |-> [i \in 1 .. 1 |-> 0],
      executionInstruction              |-> [i \in 1 .. 1 |-> 0],
      darkExecutionInstruction          |-> [i \in 1 .. 1 |-> 0],
      mifidIndicators                   |-> [i \in 1 .. 1 |-> 0],
      stpid                             |-> [i \in 1 .. 2 |-> 0],
      freeTextGroups                    |-> ZeroFreeTextGroups2,
      cancelReplaceOptionalFieldGroups  |-> ZeroCancelReplaceOptionalFieldGroups,
      cancelReplaceClearingFieldsGroups |-> ZeroCancelReplaceClearingFieldsGroups,
      notUsedGroups                     |-> ZeroNotUsedGroups2,
      otherNotUsedGroups                |-> ZeroOtherNotUsedGroups2,
      additionalInfosGroups             |-> ZeroAdditionalInfosGroups2 ]

(* Cancel Replace Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelReplaceMessage ==
    { ZeroCancelReplaceMessage }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.origClientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.orderPxOptional = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.accountTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.lpRoleOptional = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.executionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.darkExecutionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.mifidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.stpid = one] : one \in Sample(2) }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.freeTextGroups = one] : one \in CheckedFreeTextGroups2 }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.cancelReplaceOptionalFieldGroups = one] : one \in CheckedCancelReplaceOptionalFieldGroups }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.cancelReplaceClearingFieldsGroups = one] : one \in CheckedCancelReplaceClearingFieldsGroups }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups2 }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.otherNotUsedGroups = one] : one \in CheckedOtherNotUsedGroups2 }
        \cup { [ZeroCancelReplaceMessage EXCEPT !.additionalInfosGroups = one] : one \in CheckedAdditionalInfosGroups2 }

(***************************************************************************)
(* Collar Fields Group: 9 bytes                                            *)
(***************************************************************************)

CollarFieldsGroup ==
    [ collarRejType       : Sample(1),
      breachedCollarPrice : Sample(8) ]

EncodeCollarFieldsGroup(message) ==
    message.collarRejType
        \o message.breachedCollarPrice

DecodeCollarFieldsGroup(bytes) ==
    LET collarRejType == ReadBytes(bytes, 1) IN IF ~collarRejType.ok THEN Fail ELSE
    LET breachedCollarPrice == ReadBytes(collarRejType.rest, 8) IN IF ~breachedCollarPrice.ok THEN Fail ELSE
    Ok([ collarRejType       |-> collarRejType.value,
         breachedCollarPrice |-> breachedCollarPrice.value ], breachedCollarPrice.rest)

ZeroCollarFieldsGroup ==
    [ collarRejType       |-> [i \in 1 .. 1 |-> 0],
      breachedCollarPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Collar Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedCollarFieldsGroup ==
    { ZeroCollarFieldsGroup }
        \cup { [ZeroCollarFieldsGroup EXCEPT !.collarRejType = one] : one \in Sample(1) }
        \cup { [ZeroCollarFieldsGroup EXCEPT !.breachedCollarPrice = one] : one \in Sample(8) }

(* A run of Collar Fields Group, written one after another *)
RECURSIVE EncodeCollarFieldsGroupList(_)
EncodeCollarFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCollarFieldsGroup(Head(messages)) \o EncodeCollarFieldsGroupList(Tail(messages))

(* As many Collar Fields Group as the field that counts them says *)
RECURSIVE ReadCollarFieldsGroupList(_, _)
ReadCollarFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCollarFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCollarFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Collar Fields Group of each kind, for the lists that carry them *)
OneCollarFieldsGroup == { ZeroCollarFieldsGroup }

(***************************************************************************)
(* Collar Fields Groups                                                    *)
(***************************************************************************)

CollarFieldsGroups ==
    [ blockLengthShort  : Sample(1),
      collarFieldsGroup : SampleLists(OneCollarFieldsGroup) ]

EncodeCollarFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.collarFieldsGroup), 1)
        \o EncodeCollarFieldsGroupList(message.collarFieldsGroup)

DecodeCollarFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET collarFieldsGroup == ReadCollarFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~collarFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort  |-> blockLengthShort.value,
         collarFieldsGroup |-> collarFieldsGroup.value ], collarFieldsGroup.rest)

ZeroCollarFieldsGroups ==
    [ blockLengthShort  |-> [i \in 1 .. 1 |-> 0],
      collarFieldsGroup |-> << >> ]

(* Collar Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedCollarFieldsGroups ==
    { ZeroCollarFieldsGroups }
        \cup { [ZeroCollarFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroCollarFieldsGroups EXCEPT !.collarFieldsGroup = one] : one \in SampleLists(OneCollarFieldsGroup) }

(***************************************************************************)
(* Mifid Fields Group: 9 bytes                                             *)
(***************************************************************************)

MifidFieldsGroup4 ==
    [ executionWithinFirmShortCodeOptional : Sample(4),
      clientIdentificationShortcode        : Sample(4),
      mifidIndicatorsOptional              : Sample(1) ]

EncodeMifidFieldsGroup4(message) ==
    message.executionWithinFirmShortCodeOptional
        \o message.clientIdentificationShortcode
        \o message.mifidIndicatorsOptional

DecodeMifidFieldsGroup4(bytes) ==
    LET executionWithinFirmShortCodeOptional == ReadBytes(bytes, 4) IN IF ~executionWithinFirmShortCodeOptional.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCodeOptional.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET mifidIndicatorsOptional == ReadBytes(clientIdentificationShortcode.rest, 1) IN IF ~mifidIndicatorsOptional.ok THEN Fail ELSE
    Ok([ executionWithinFirmShortCodeOptional |-> executionWithinFirmShortCodeOptional.value,
         clientIdentificationShortcode        |-> clientIdentificationShortcode.value,
         mifidIndicatorsOptional              |-> mifidIndicatorsOptional.value ], mifidIndicatorsOptional.rest)

ZeroMifidFieldsGroup4 ==
    [ executionWithinFirmShortCodeOptional |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode        |-> [i \in 1 .. 4 |-> 0],
      mifidIndicatorsOptional              |-> [i \in 1 .. 1 |-> 0] ]

(* Mifid Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroup4 ==
    { ZeroMifidFieldsGroup4 }
        \cup { [ZeroMifidFieldsGroup4 EXCEPT !.executionWithinFirmShortCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup4 EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup4 EXCEPT !.mifidIndicatorsOptional = one] : one \in Sample(1) }

(* A run of Mifid Fields Group, written one after another *)
RECURSIVE EncodeMifidFieldsGroup4List(_)
EncodeMifidFieldsGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMifidFieldsGroup4(Head(messages)) \o EncodeMifidFieldsGroup4List(Tail(messages))

(* As many Mifid Fields Group as the field that counts them says *)
RECURSIVE ReadMifidFieldsGroup4List(_, _)
ReadMifidFieldsGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMifidFieldsGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMifidFieldsGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mifid Fields Group of each kind, for the lists that carry them *)
OneMifidFieldsGroup4 == { ZeroMifidFieldsGroup4 }

(***************************************************************************)
(* Mifid Fields Groups                                                     *)
(***************************************************************************)

MifidFieldsGroups4 ==
    [ blockLengthShort : Sample(1),
      mifidFieldsGroup : SampleLists(OneMifidFieldsGroup4) ]

EncodeMifidFieldsGroups4(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mifidFieldsGroup), 1)
        \o EncodeMifidFieldsGroup4List(message.mifidFieldsGroup)

DecodeMifidFieldsGroups4(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mifidFieldsGroup == ReadMifidFieldsGroup4List(numInGroup.rest, numInGroup.value) IN IF ~mifidFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         mifidFieldsGroup |-> mifidFieldsGroup.value ], mifidFieldsGroup.rest)

ZeroMifidFieldsGroups4 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      mifidFieldsGroup |-> << >> ]

(* Mifid Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroups4 ==
    { ZeroMifidFieldsGroups4 }
        \cup { [ZeroMifidFieldsGroups4 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMifidFieldsGroups4 EXCEPT !.mifidFieldsGroup = one] : one \in SampleLists(OneMifidFieldsGroup4) }

(***************************************************************************)
(* Reject Message                                                          *)
(***************************************************************************)

RejectMessage ==
    [ msgSeqNum              : Sample(4),
      firmIdOptional         : Sample(8),
      sendingTimeOptional    : Sample(8),
      oegInFromMember        : Sample(8),
      oegOutTimeToMe         : Sample(8),
      bookInOptional         : Sample(8),
      bookOutTimeOptional    : Sample(8),
      oegInFromMeOptional    : Sample(8),
      oegOutToMemberOptional : Sample(8),
      clientOrderIdOptional  : Sample(8),
      orderIdOptional        : Sample(8),
      symbolIndexOptional    : Sample(4),
      emmOptional            : Sample(1),
      rejectedMessage        : Sample(1),
      errorCode              : Sample(2),
      rejectedMessageId      : Sample(2),
      ackQualifiersOptional  : Sample(1),
      rejectionOrigin        : Sample(1),
      collarFieldsGroups     : CollarFieldsGroups,
      mifidFieldsGroups      : MifidFieldsGroups4 ]

EncodeRejectMessage(message) ==
    message.msgSeqNum
        \o message.firmIdOptional
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookInOptional
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.clientOrderIdOptional
        \o message.orderIdOptional
        \o message.symbolIndexOptional
        \o message.emmOptional
        \o message.rejectedMessage
        \o message.errorCode
        \o message.rejectedMessageId
        \o message.ackQualifiersOptional
        \o message.rejectionOrigin
        \o EncodeCollarFieldsGroups(message.collarFieldsGroups)
        \o EncodeMifidFieldsGroups4(message.mifidFieldsGroups)

DecodeRejectMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmIdOptional == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmIdOptional.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmIdOptional.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookInOptional == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookInOptional.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookInOptional.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET clientOrderIdOptional == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~clientOrderIdOptional.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(clientOrderIdOptional.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET symbolIndexOptional == ReadBytes(orderIdOptional.rest, 4) IN IF ~symbolIndexOptional.ok THEN Fail ELSE
    LET emmOptional == ReadBytes(symbolIndexOptional.rest, 1) IN IF ~emmOptional.ok THEN Fail ELSE
    LET rejectedMessage == ReadBytes(emmOptional.rest, 1) IN IF ~rejectedMessage.ok THEN Fail ELSE
    LET errorCode == ReadBytes(rejectedMessage.rest, 2) IN IF ~errorCode.ok THEN Fail ELSE
    LET rejectedMessageId == ReadBytes(errorCode.rest, 2) IN IF ~rejectedMessageId.ok THEN Fail ELSE
    LET ackQualifiersOptional == ReadBytes(rejectedMessageId.rest, 1) IN IF ~ackQualifiersOptional.ok THEN Fail ELSE
    LET rejectionOrigin == ReadBytes(ackQualifiersOptional.rest, 1) IN IF ~rejectionOrigin.ok THEN Fail ELSE
    LET collarFieldsGroups == DecodeCollarFieldsGroups(rejectionOrigin.rest) IN IF ~collarFieldsGroups.ok THEN Fail ELSE
    LET mifidFieldsGroups == DecodeMifidFieldsGroups4(collarFieldsGroups.rest) IN IF ~mifidFieldsGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         firmIdOptional         |-> firmIdOptional.value,
         sendingTimeOptional    |-> sendingTimeOptional.value,
         oegInFromMember        |-> oegInFromMember.value,
         oegOutTimeToMe         |-> oegOutTimeToMe.value,
         bookInOptional         |-> bookInOptional.value,
         bookOutTimeOptional    |-> bookOutTimeOptional.value,
         oegInFromMeOptional    |-> oegInFromMeOptional.value,
         oegOutToMemberOptional |-> oegOutToMemberOptional.value,
         clientOrderIdOptional  |-> clientOrderIdOptional.value,
         orderIdOptional        |-> orderIdOptional.value,
         symbolIndexOptional    |-> symbolIndexOptional.value,
         emmOptional            |-> emmOptional.value,
         rejectedMessage        |-> rejectedMessage.value,
         errorCode              |-> errorCode.value,
         rejectedMessageId      |-> rejectedMessageId.value,
         ackQualifiersOptional  |-> ackQualifiersOptional.value,
         rejectionOrigin        |-> rejectionOrigin.value,
         collarFieldsGroups     |-> collarFieldsGroups.value,
         mifidFieldsGroups      |-> mifidFieldsGroups.value ], mifidFieldsGroups.rest)

ZeroRejectMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      firmIdOptional         |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember        |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe         |-> [i \in 1 .. 8 |-> 0],
      bookInOptional         |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional |-> [i \in 1 .. 8 |-> 0],
      clientOrderIdOptional  |-> [i \in 1 .. 8 |-> 0],
      orderIdOptional        |-> [i \in 1 .. 8 |-> 0],
      symbolIndexOptional    |-> [i \in 1 .. 4 |-> 0],
      emmOptional            |-> [i \in 1 .. 1 |-> 0],
      rejectedMessage        |-> [i \in 1 .. 1 |-> 0],
      errorCode              |-> [i \in 1 .. 2 |-> 0],
      rejectedMessageId      |-> [i \in 1 .. 2 |-> 0],
      ackQualifiersOptional  |-> [i \in 1 .. 1 |-> 0],
      rejectionOrigin        |-> [i \in 1 .. 1 |-> 0],
      collarFieldsGroups     |-> ZeroCollarFieldsGroups,
      mifidFieldsGroups      |-> ZeroMifidFieldsGroups4 ]

(* Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedRejectMessage ==
    { ZeroRejectMessage }
        \cup { [ZeroRejectMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.firmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.bookInOptional = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.clientOrderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroRejectMessage EXCEPT !.symbolIndexOptional = one] : one \in Sample(4) }
        \cup { [ZeroRejectMessage EXCEPT !.emmOptional = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectedMessage = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.errorCode = one] : one \in Sample(2) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectedMessageId = one] : one \in Sample(2) }
        \cup { [ZeroRejectMessage EXCEPT !.ackQualifiersOptional = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.rejectionOrigin = one] : one \in Sample(1) }
        \cup { [ZeroRejectMessage EXCEPT !.collarFieldsGroups = one] : one \in CheckedCollarFieldsGroups }
        \cup { [ZeroRejectMessage EXCEPT !.mifidFieldsGroups = one] : one \in CheckedMifidFieldsGroups4 }

(***************************************************************************)
(* Mifid Short Codes Group: 12 bytes                                       *)
(***************************************************************************)

MifidShortCodesGroup2 ==
    [ investmentDecisionWFirmShortCode : Sample(4),
      nonExecutingBrokerShortCode      : Sample(4),
      clientIdentificationShortcode    : Sample(4) ]

EncodeMifidShortCodesGroup2(message) ==
    message.investmentDecisionWFirmShortCode
        \o message.nonExecutingBrokerShortCode
        \o message.clientIdentificationShortcode

DecodeMifidShortCodesGroup2(bytes) ==
    LET investmentDecisionWFirmShortCode == ReadBytes(bytes, 4) IN IF ~investmentDecisionWFirmShortCode.ok THEN Fail ELSE
    LET nonExecutingBrokerShortCode == ReadBytes(investmentDecisionWFirmShortCode.rest, 4) IN IF ~nonExecutingBrokerShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(nonExecutingBrokerShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    Ok([ investmentDecisionWFirmShortCode |-> investmentDecisionWFirmShortCode.value,
         nonExecutingBrokerShortCode      |-> nonExecutingBrokerShortCode.value,
         clientIdentificationShortcode    |-> clientIdentificationShortcode.value ], clientIdentificationShortcode.rest)

ZeroMifidShortCodesGroup2 ==
    [ investmentDecisionWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      nonExecutingBrokerShortCode      |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode    |-> [i \in 1 .. 4 |-> 0] ]

(* Mifid Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedMifidShortCodesGroup2 ==
    { ZeroMifidShortCodesGroup2 }
        \cup { [ZeroMifidShortCodesGroup2 EXCEPT !.investmentDecisionWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMifidShortCodesGroup2 EXCEPT !.nonExecutingBrokerShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMifidShortCodesGroup2 EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }

(* A run of Mifid Short Codes Group, written one after another *)
RECURSIVE EncodeMifidShortCodesGroup2List(_)
EncodeMifidShortCodesGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMifidShortCodesGroup2(Head(messages)) \o EncodeMifidShortCodesGroup2List(Tail(messages))

(* As many Mifid Short Codes Group as the field that counts them says *)
RECURSIVE ReadMifidShortCodesGroup2List(_, _)
ReadMifidShortCodesGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMifidShortCodesGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMifidShortCodesGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mifid Short Codes Group of each kind, for the lists that carry them *)
OneMifidShortCodesGroup2 == { ZeroMifidShortCodesGroup2 }

(***************************************************************************)
(* Mifid Short Codes Groups                                                *)
(***************************************************************************)

MifidShortCodesGroups2 ==
    [ blockLengthShort     : Sample(1),
      mifidShortCodesGroup : SampleLists(OneMifidShortCodesGroup2) ]

EncodeMifidShortCodesGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mifidShortCodesGroup), 1)
        \o EncodeMifidShortCodesGroup2List(message.mifidShortCodesGroup)

DecodeMifidShortCodesGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mifidShortCodesGroup == ReadMifidShortCodesGroup2List(numInGroup.rest, numInGroup.value) IN IF ~mifidShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort     |-> blockLengthShort.value,
         mifidShortCodesGroup |-> mifidShortCodesGroup.value ], mifidShortCodesGroup.rest)

ZeroMifidShortCodesGroups2 ==
    [ blockLengthShort     |-> [i \in 1 .. 1 |-> 0],
      mifidShortCodesGroup |-> << >> ]

(* Mifid Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedMifidShortCodesGroups2 ==
    { ZeroMifidShortCodesGroups2 }
        \cup { [ZeroMifidShortCodesGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMifidShortCodesGroups2 EXCEPT !.mifidShortCodesGroup = one] : one \in SampleLists(OneMifidShortCodesGroup2) }

(***************************************************************************)
(* Clearing Dataset Group: 51 bytes                                        *)
(***************************************************************************)

ClearingDatasetGroup ==
    [ clearingFirmId      : Sample(8),
      clientId            : Sample(8),
      accountNumber       : Sample(12),
      technicalOrigin     : Sample(1),
      openClose           : Sample(2),
      clearingInstruction : Sample(2),
      freeText            : Sample(18) ]

EncodeClearingDatasetGroup(message) ==
    message.clearingFirmId
        \o message.clientId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstruction
        \o message.freeText

DecodeClearingDatasetGroup(bytes) ==
    LET clearingFirmId == ReadBytes(bytes, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET clientId == ReadBytes(clearingFirmId.rest, 8) IN IF ~clientId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(clientId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(openClose.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET freeText == ReadBytes(clearingInstruction.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    Ok([ clearingFirmId      |-> clearingFirmId.value,
         clientId            |-> clientId.value,
         accountNumber       |-> accountNumber.value,
         technicalOrigin     |-> technicalOrigin.value,
         openClose           |-> openClose.value,
         clearingInstruction |-> clearingInstruction.value,
         freeText            |-> freeText.value ], freeText.rest)

ZeroClearingDatasetGroup ==
    [ clearingFirmId      |-> [i \in 1 .. 8 |-> 0],
      clientId            |-> [i \in 1 .. 8 |-> 0],
      accountNumber       |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin     |-> [i \in 1 .. 1 |-> 0],
      openClose           |-> [i \in 1 .. 2 |-> 0],
      clearingInstruction |-> [i \in 1 .. 2 |-> 0],
      freeText            |-> [i \in 1 .. 18 |-> 0] ]

(* Clearing Dataset Group at zero, then each field in turn at the values it is checked at *)
CheckedClearingDatasetGroup ==
    { ZeroClearingDatasetGroup }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.clientId = one] : one \in Sample(8) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.clearingInstruction = one] : one \in Sample(2) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.freeText = one] : one \in Sample(18) }

(* A run of Clearing Dataset Group, written one after another *)
RECURSIVE EncodeClearingDatasetGroupList(_)
EncodeClearingDatasetGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeClearingDatasetGroup(Head(messages)) \o EncodeClearingDatasetGroupList(Tail(messages))

(* As many Clearing Dataset Group as the field that counts them says *)
RECURSIVE ReadClearingDatasetGroupList(_, _)
ReadClearingDatasetGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeClearingDatasetGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadClearingDatasetGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Clearing Dataset Group of each kind, for the lists that carry them *)
OneClearingDatasetGroup == { ZeroClearingDatasetGroup }

(***************************************************************************)
(* Clearing Dataset Groups                                                 *)
(***************************************************************************)

ClearingDatasetGroups ==
    [ blockLengthShort     : Sample(1),
      clearingDatasetGroup : SampleLists(OneClearingDatasetGroup) ]

EncodeClearingDatasetGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.clearingDatasetGroup), 1)
        \o EncodeClearingDatasetGroupList(message.clearingDatasetGroup)

DecodeClearingDatasetGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET clearingDatasetGroup == ReadClearingDatasetGroupList(numInGroup.rest, numInGroup.value) IN IF ~clearingDatasetGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort     |-> blockLengthShort.value,
         clearingDatasetGroup |-> clearingDatasetGroup.value ], clearingDatasetGroup.rest)

ZeroClearingDatasetGroups ==
    [ blockLengthShort     |-> [i \in 1 .. 1 |-> 0],
      clearingDatasetGroup |-> << >> ]

(* Clearing Dataset Groups at zero, then each field in turn at the values it is checked at *)
CheckedClearingDatasetGroups ==
    { ZeroClearingDatasetGroups }
        \cup { [ZeroClearingDatasetGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroClearingDatasetGroups EXCEPT !.clearingDatasetGroup = one] : one \in SampleLists(OneClearingDatasetGroup) }

(***************************************************************************)
(* Quotes Rep Group: 37 bytes                                              *)
(***************************************************************************)

QuotesRepGroup ==
    [ bidSize     : Sample(8),
      bidPx       : Sample(8),
      offerSize   : Sample(8),
      offerPx     : Sample(8),
      symbolIndex : Sample(4),
      emm         : Sample(1) ]

EncodeQuotesRepGroup(message) ==
    message.bidSize
        \o message.bidPx
        \o message.offerSize
        \o message.offerPx
        \o message.symbolIndex
        \o message.emm

DecodeQuotesRepGroup(bytes) ==
    LET bidSize == ReadBytes(bytes, 8) IN IF ~bidSize.ok THEN Fail ELSE
    LET bidPx == ReadBytes(bidSize.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET offerSize == ReadBytes(bidPx.rest, 8) IN IF ~offerSize.ok THEN Fail ELSE
    LET offerPx == ReadBytes(offerSize.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(offerPx.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    Ok([ bidSize     |-> bidSize.value,
         bidPx       |-> bidPx.value,
         offerSize   |-> offerSize.value,
         offerPx     |-> offerPx.value,
         symbolIndex |-> symbolIndex.value,
         emm         |-> emm.value ], emm.rest)

ZeroQuotesRepGroup ==
    [ bidSize     |-> [i \in 1 .. 8 |-> 0],
      bidPx       |-> [i \in 1 .. 8 |-> 0],
      offerSize   |-> [i \in 1 .. 8 |-> 0],
      offerPx     |-> [i \in 1 .. 8 |-> 0],
      symbolIndex |-> [i \in 1 .. 4 |-> 0],
      emm         |-> [i \in 1 .. 1 |-> 0] ]

(* Quotes Rep Group at zero, then each field in turn at the values it is checked at *)
CheckedQuotesRepGroup ==
    { ZeroQuotesRepGroup }
        \cup { [ZeroQuotesRepGroup EXCEPT !.bidSize = one] : one \in Sample(8) }
        \cup { [ZeroQuotesRepGroup EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroQuotesRepGroup EXCEPT !.offerSize = one] : one \in Sample(8) }
        \cup { [ZeroQuotesRepGroup EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroQuotesRepGroup EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroQuotesRepGroup EXCEPT !.emm = one] : one \in Sample(1) }

(* A run of Quotes Rep Group, written one after another *)
RECURSIVE EncodeQuotesRepGroupList(_)
EncodeQuotesRepGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuotesRepGroup(Head(messages)) \o EncodeQuotesRepGroupList(Tail(messages))

(* As many Quotes Rep Group as the field that counts them says *)
RECURSIVE ReadQuotesRepGroupList(_, _)
ReadQuotesRepGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuotesRepGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuotesRepGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quotes Rep Group of each kind, for the lists that carry them *)
OneQuotesRepGroup == { ZeroQuotesRepGroup }

(***************************************************************************)
(* Quotes Rep Groups                                                       *)
(***************************************************************************)

QuotesRepGroups ==
    [ blockLengthShort : Sample(1),
      quotesRepGroup   : SampleLists(OneQuotesRepGroup) ]

EncodeQuotesRepGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.quotesRepGroup), 1)
        \o EncodeQuotesRepGroupList(message.quotesRepGroup)

DecodeQuotesRepGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quotesRepGroup == ReadQuotesRepGroupList(numInGroup.rest, numInGroup.value) IN IF ~quotesRepGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         quotesRepGroup   |-> quotesRepGroup.value ], quotesRepGroup.rest)

ZeroQuotesRepGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      quotesRepGroup   |-> << >> ]

(* Quotes Rep Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuotesRepGroups ==
    { ZeroQuotesRepGroups }
        \cup { [ZeroQuotesRepGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroQuotesRepGroups EXCEPT !.quotesRepGroup = one] : one \in SampleLists(OneQuotesRepGroup) }

(***************************************************************************)
(* Quotes Message                                                          *)
(***************************************************************************)

QuotesMessage ==
    [ clMsgSeqNum                  : Sample(4),
      firmId                       : Sample(8),
      sendingTime                  : Sample(8),
      clientOrderId                : Sample(8),
      executionWithinFirmShortCode : Sample(4),
      tradingCapacity              : Sample(1),
      accountType                  : Sample(1),
      lpRole                       : Sample(1),
      mifidIndicators              : Sample(1),
      rfeAnswer                    : Sample(1),
      executionInstructionOptional : Sample(1),
      stpid                        : Sample(2),
      mifidShortCodesGroups        : MifidShortCodesGroups2,
      clearingDatasetGroups        : ClearingDatasetGroups,
      quotesRepGroups              : QuotesRepGroups ]

EncodeQuotesMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.executionWithinFirmShortCode
        \o message.tradingCapacity
        \o message.accountType
        \o message.lpRole
        \o message.mifidIndicators
        \o message.rfeAnswer
        \o message.executionInstructionOptional
        \o message.stpid
        \o EncodeMifidShortCodesGroups2(message.mifidShortCodesGroups)
        \o EncodeClearingDatasetGroups(message.clearingDatasetGroups)
        \o EncodeQuotesRepGroups(message.quotesRepGroups)

DecodeQuotesMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(clientOrderId.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(executionWithinFirmShortCode.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET accountType == ReadBytes(tradingCapacity.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET lpRole == ReadBytes(accountType.rest, 1) IN IF ~lpRole.ok THEN Fail ELSE
    LET mifidIndicators == ReadBytes(lpRole.rest, 1) IN IF ~mifidIndicators.ok THEN Fail ELSE
    LET rfeAnswer == ReadBytes(mifidIndicators.rest, 1) IN IF ~rfeAnswer.ok THEN Fail ELSE
    LET executionInstructionOptional == ReadBytes(rfeAnswer.rest, 1) IN IF ~executionInstructionOptional.ok THEN Fail ELSE
    LET stpid == ReadBytes(executionInstructionOptional.rest, 2) IN IF ~stpid.ok THEN Fail ELSE
    LET mifidShortCodesGroups == DecodeMifidShortCodesGroups2(stpid.rest) IN IF ~mifidShortCodesGroups.ok THEN Fail ELSE
    LET clearingDatasetGroups == DecodeClearingDatasetGroups(mifidShortCodesGroups.rest) IN IF ~clearingDatasetGroups.ok THEN Fail ELSE
    LET quotesRepGroups == DecodeQuotesRepGroups(clearingDatasetGroups.rest) IN IF ~quotesRepGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                  |-> clMsgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTime                  |-> sendingTime.value,
         clientOrderId                |-> clientOrderId.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         tradingCapacity              |-> tradingCapacity.value,
         accountType                  |-> accountType.value,
         lpRole                       |-> lpRole.value,
         mifidIndicators              |-> mifidIndicators.value,
         rfeAnswer                    |-> rfeAnswer.value,
         executionInstructionOptional |-> executionInstructionOptional.value,
         stpid                        |-> stpid.value,
         mifidShortCodesGroups        |-> mifidShortCodesGroups.value,
         clearingDatasetGroups        |-> clearingDatasetGroups.value,
         quotesRepGroups              |-> quotesRepGroups.value ], quotesRepGroups.rest)

ZeroQuotesMessage ==
    [ clMsgSeqNum                  |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTime                  |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      tradingCapacity              |-> [i \in 1 .. 1 |-> 0],
      accountType                  |-> [i \in 1 .. 1 |-> 0],
      lpRole                       |-> [i \in 1 .. 1 |-> 0],
      mifidIndicators              |-> [i \in 1 .. 1 |-> 0],
      rfeAnswer                    |-> [i \in 1 .. 1 |-> 0],
      executionInstructionOptional |-> [i \in 1 .. 1 |-> 0],
      stpid                        |-> [i \in 1 .. 2 |-> 0],
      mifidShortCodesGroups        |-> ZeroMifidShortCodesGroups2,
      clearingDatasetGroups        |-> ZeroClearingDatasetGroups,
      quotesRepGroups              |-> ZeroQuotesRepGroups ]

(* Quotes Message at zero, then each field in turn at the values it is checked at *)
CheckedQuotesMessage ==
    { ZeroQuotesMessage }
        \cup { [ZeroQuotesMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroQuotesMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroQuotesMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroQuotesMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroQuotesMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroQuotesMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroQuotesMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroQuotesMessage EXCEPT !.lpRole = one] : one \in Sample(1) }
        \cup { [ZeroQuotesMessage EXCEPT !.mifidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroQuotesMessage EXCEPT !.rfeAnswer = one] : one \in Sample(1) }
        \cup { [ZeroQuotesMessage EXCEPT !.executionInstructionOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuotesMessage EXCEPT !.stpid = one] : one \in Sample(2) }
        \cup { [ZeroQuotesMessage EXCEPT !.mifidShortCodesGroups = one] : one \in CheckedMifidShortCodesGroups2 }
        \cup { [ZeroQuotesMessage EXCEPT !.clearingDatasetGroups = one] : one \in CheckedClearingDatasetGroups }
        \cup { [ZeroQuotesMessage EXCEPT !.quotesRepGroups = one] : one \in CheckedQuotesRepGroups }

(***************************************************************************)
(* Quote Acks Group: 27 bytes                                              *)
(***************************************************************************)

QuoteAcksGroup ==
    [ bidOrderId       : Sample(8),
      offerOrderId     : Sample(8),
      symbolIndex      : Sample(4),
      emm              : Sample(1),
      buyRevisionFlag  : Sample(1),
      sellRevisionFlag : Sample(1),
      bidErrorCode     : Sample(2),
      offerErrorCode   : Sample(2) ]

EncodeQuoteAcksGroup(message) ==
    message.bidOrderId
        \o message.offerOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.buyRevisionFlag
        \o message.sellRevisionFlag
        \o message.bidErrorCode
        \o message.offerErrorCode

DecodeQuoteAcksGroup(bytes) ==
    LET bidOrderId == ReadBytes(bytes, 8) IN IF ~bidOrderId.ok THEN Fail ELSE
    LET offerOrderId == ReadBytes(bidOrderId.rest, 8) IN IF ~offerOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(offerOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET buyRevisionFlag == ReadBytes(emm.rest, 1) IN IF ~buyRevisionFlag.ok THEN Fail ELSE
    LET sellRevisionFlag == ReadBytes(buyRevisionFlag.rest, 1) IN IF ~sellRevisionFlag.ok THEN Fail ELSE
    LET bidErrorCode == ReadBytes(sellRevisionFlag.rest, 2) IN IF ~bidErrorCode.ok THEN Fail ELSE
    LET offerErrorCode == ReadBytes(bidErrorCode.rest, 2) IN IF ~offerErrorCode.ok THEN Fail ELSE
    Ok([ bidOrderId       |-> bidOrderId.value,
         offerOrderId     |-> offerOrderId.value,
         symbolIndex      |-> symbolIndex.value,
         emm              |-> emm.value,
         buyRevisionFlag  |-> buyRevisionFlag.value,
         sellRevisionFlag |-> sellRevisionFlag.value,
         bidErrorCode     |-> bidErrorCode.value,
         offerErrorCode   |-> offerErrorCode.value ], offerErrorCode.rest)

ZeroQuoteAcksGroup ==
    [ bidOrderId       |-> [i \in 1 .. 8 |-> 0],
      offerOrderId     |-> [i \in 1 .. 8 |-> 0],
      symbolIndex      |-> [i \in 1 .. 4 |-> 0],
      emm              |-> [i \in 1 .. 1 |-> 0],
      buyRevisionFlag  |-> [i \in 1 .. 1 |-> 0],
      sellRevisionFlag |-> [i \in 1 .. 1 |-> 0],
      bidErrorCode     |-> [i \in 1 .. 2 |-> 0],
      offerErrorCode   |-> [i \in 1 .. 2 |-> 0] ]

(* Quote Acks Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteAcksGroup ==
    { ZeroQuoteAcksGroup }
        \cup { [ZeroQuoteAcksGroup EXCEPT !.bidOrderId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAcksGroup EXCEPT !.offerOrderId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAcksGroup EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAcksGroup EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAcksGroup EXCEPT !.buyRevisionFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAcksGroup EXCEPT !.sellRevisionFlag = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAcksGroup EXCEPT !.bidErrorCode = one] : one \in Sample(2) }
        \cup { [ZeroQuoteAcksGroup EXCEPT !.offerErrorCode = one] : one \in Sample(2) }

(* A run of Quote Acks Group, written one after another *)
RECURSIVE EncodeQuoteAcksGroupList(_)
EncodeQuoteAcksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteAcksGroup(Head(messages)) \o EncodeQuoteAcksGroupList(Tail(messages))

(* As many Quote Acks Group as the field that counts them says *)
RECURSIVE ReadQuoteAcksGroupList(_, _)
ReadQuoteAcksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteAcksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteAcksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Acks Group of each kind, for the lists that carry them *)
OneQuoteAcksGroup == { ZeroQuoteAcksGroup }

(***************************************************************************)
(* Quote Acks Groups                                                       *)
(***************************************************************************)

QuoteAcksGroups ==
    [ blockLengthShort : Sample(1),
      quoteAcksGroup   : SampleLists(OneQuoteAcksGroup) ]

EncodeQuoteAcksGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.quoteAcksGroup), 1)
        \o EncodeQuoteAcksGroupList(message.quoteAcksGroup)

DecodeQuoteAcksGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET quoteAcksGroup == ReadQuoteAcksGroupList(numInGroup.rest, numInGroup.value) IN IF ~quoteAcksGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         quoteAcksGroup   |-> quoteAcksGroup.value ], quoteAcksGroup.rest)

ZeroQuoteAcksGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      quoteAcksGroup   |-> << >> ]

(* Quote Acks Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteAcksGroups ==
    { ZeroQuoteAcksGroups }
        \cup { [ZeroQuoteAcksGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAcksGroups EXCEPT !.quoteAcksGroup = one] : one \in SampleLists(OneQuoteAcksGroup) }

(***************************************************************************)
(* Quote Ack Message                                                       *)
(***************************************************************************)

QuoteAckMessage ==
    [ msgSeqNum                            : Sample(4),
      firmId                               : Sample(8),
      sendingTimeOptional                  : Sample(8),
      oegInFromMember                      : Sample(8),
      oegOutTimeToMe                       : Sample(8),
      bookIn                               : Sample(8),
      bookOutTimeOptional                  : Sample(8),
      oegInFromMeOptional                  : Sample(8),
      oegOutToMemberOptional               : Sample(8),
      clientOrderId                        : Sample(8),
      accountType                          : Sample(1),
      lpRole                               : Sample(1),
      executionWithinFirmShortCodeOptional : Sample(4),
      ackQualifiersOptional                : Sample(1),
      quoteAcksGroups                      : QuoteAcksGroups ]

EncodeQuoteAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookIn
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.clientOrderId
        \o message.accountType
        \o message.lpRole
        \o message.executionWithinFirmShortCodeOptional
        \o message.ackQualifiersOptional
        \o EncodeQuoteAcksGroups(message.quoteAcksGroups)

DecodeQuoteAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmId.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookIn == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET accountType == ReadBytes(clientOrderId.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET lpRole == ReadBytes(accountType.rest, 1) IN IF ~lpRole.ok THEN Fail ELSE
    LET executionWithinFirmShortCodeOptional == ReadBytes(lpRole.rest, 4) IN IF ~executionWithinFirmShortCodeOptional.ok THEN Fail ELSE
    LET ackQualifiersOptional == ReadBytes(executionWithinFirmShortCodeOptional.rest, 1) IN IF ~ackQualifiersOptional.ok THEN Fail ELSE
    LET quoteAcksGroups == DecodeQuoteAcksGroups(ackQualifiersOptional.rest) IN IF ~quoteAcksGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                            |-> msgSeqNum.value,
         firmId                               |-> firmId.value,
         sendingTimeOptional                  |-> sendingTimeOptional.value,
         oegInFromMember                      |-> oegInFromMember.value,
         oegOutTimeToMe                       |-> oegOutTimeToMe.value,
         bookIn                               |-> bookIn.value,
         bookOutTimeOptional                  |-> bookOutTimeOptional.value,
         oegInFromMeOptional                  |-> oegInFromMeOptional.value,
         oegOutToMemberOptional               |-> oegOutToMemberOptional.value,
         clientOrderId                        |-> clientOrderId.value,
         accountType                          |-> accountType.value,
         lpRole                               |-> lpRole.value,
         executionWithinFirmShortCodeOptional |-> executionWithinFirmShortCodeOptional.value,
         ackQualifiersOptional                |-> ackQualifiersOptional.value,
         quoteAcksGroups                      |-> quoteAcksGroups.value ], quoteAcksGroups.rest)

ZeroQuoteAckMessage ==
    [ msgSeqNum                            |-> [i \in 1 .. 4 |-> 0],
      firmId                               |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional                  |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember                      |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe                       |-> [i \in 1 .. 8 |-> 0],
      bookIn                               |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional                  |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional                  |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional               |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                        |-> [i \in 1 .. 8 |-> 0],
      accountType                          |-> [i \in 1 .. 1 |-> 0],
      lpRole                               |-> [i \in 1 .. 1 |-> 0],
      executionWithinFirmShortCodeOptional |-> [i \in 1 .. 4 |-> 0],
      ackQualifiersOptional                |-> [i \in 1 .. 1 |-> 0],
      quoteAcksGroups                      |-> ZeroQuoteAcksGroups ]

(* Quote Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteAckMessage ==
    { ZeroQuoteAckMessage }
        \cup { [ZeroQuoteAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.lpRole = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.executionWithinFirmShortCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.ackQualifiersOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteAckMessage EXCEPT !.quoteAcksGroups = one] : one \in CheckedQuoteAcksGroups }

(***************************************************************************)
(* Free Text Group: 18 bytes                                               *)
(***************************************************************************)

FreeTextGroup3 ==
    [ freeText : Sample(18) ]

EncodeFreeTextGroup3(message) ==
    message.freeText

DecodeFreeTextGroup3(bytes) ==
    LET freeText == ReadBytes(bytes, 18) IN IF ~freeText.ok THEN Fail ELSE
    Ok([ freeText |-> freeText.value ], freeText.rest)

ZeroFreeTextGroup3 ==
    [ freeText |-> [i \in 1 .. 18 |-> 0] ]

(* Free Text Group at zero, then each field in turn at the values it is checked at *)
CheckedFreeTextGroup3 ==
    { ZeroFreeTextGroup3 }
        \cup { [ZeroFreeTextGroup3 EXCEPT !.freeText = one] : one \in Sample(18) }

(* A run of Free Text Group, written one after another *)
RECURSIVE EncodeFreeTextGroup3List(_)
EncodeFreeTextGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFreeTextGroup3(Head(messages)) \o EncodeFreeTextGroup3List(Tail(messages))

(* As many Free Text Group as the field that counts them says *)
RECURSIVE ReadFreeTextGroup3List(_, _)
ReadFreeTextGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFreeTextGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFreeTextGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Free Text Group of each kind, for the lists that carry them *)
OneFreeTextGroup3 == { ZeroFreeTextGroup3 }

(***************************************************************************)
(* Free Text Groups                                                        *)
(***************************************************************************)

FreeTextGroups3 ==
    [ blockLengthShort : Sample(1),
      freeTextGroup    : SampleLists(OneFreeTextGroup3) ]

EncodeFreeTextGroups3(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.freeTextGroup), 1)
        \o EncodeFreeTextGroup3List(message.freeTextGroup)

DecodeFreeTextGroups3(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET freeTextGroup == ReadFreeTextGroup3List(numInGroup.rest, numInGroup.value) IN IF ~freeTextGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         freeTextGroup    |-> freeTextGroup.value ], freeTextGroup.rest)

ZeroFreeTextGroups3 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      freeTextGroup    |-> << >> ]

(* Free Text Groups at zero, then each field in turn at the values it is checked at *)
CheckedFreeTextGroups3 ==
    { ZeroFreeTextGroups3 }
        \cup { [ZeroFreeTextGroups3 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroFreeTextGroups3 EXCEPT !.freeTextGroup = one] : one \in SampleLists(OneFreeTextGroup3) }

(***************************************************************************)
(* Rfq Optional Field Group: 11 bytes                                      *)
(***************************************************************************)

RfqOptionalFieldGroup ==
    [ limitMatchingPrice : Sample(8),
      minimumNumberOfLPs : Sample(1),
      expirationDelay    : Sample(2) ]

EncodeRfqOptionalFieldGroup(message) ==
    message.limitMatchingPrice
        \o message.minimumNumberOfLPs
        \o message.expirationDelay

DecodeRfqOptionalFieldGroup(bytes) ==
    LET limitMatchingPrice == ReadBytes(bytes, 8) IN IF ~limitMatchingPrice.ok THEN Fail ELSE
    LET minimumNumberOfLPs == ReadBytes(limitMatchingPrice.rest, 1) IN IF ~minimumNumberOfLPs.ok THEN Fail ELSE
    LET expirationDelay == ReadBytes(minimumNumberOfLPs.rest, 2) IN IF ~expirationDelay.ok THEN Fail ELSE
    Ok([ limitMatchingPrice |-> limitMatchingPrice.value,
         minimumNumberOfLPs |-> minimumNumberOfLPs.value,
         expirationDelay    |-> expirationDelay.value ], expirationDelay.rest)

ZeroRfqOptionalFieldGroup ==
    [ limitMatchingPrice |-> [i \in 1 .. 8 |-> 0],
      minimumNumberOfLPs |-> [i \in 1 .. 1 |-> 0],
      expirationDelay    |-> [i \in 1 .. 2 |-> 0] ]

(* Rfq Optional Field Group at zero, then each field in turn at the values it is checked at *)
CheckedRfqOptionalFieldGroup ==
    { ZeroRfqOptionalFieldGroup }
        \cup { [ZeroRfqOptionalFieldGroup EXCEPT !.limitMatchingPrice = one] : one \in Sample(8) }
        \cup { [ZeroRfqOptionalFieldGroup EXCEPT !.minimumNumberOfLPs = one] : one \in Sample(1) }
        \cup { [ZeroRfqOptionalFieldGroup EXCEPT !.expirationDelay = one] : one \in Sample(2) }

(* A run of Rfq Optional Field Group, written one after another *)
RECURSIVE EncodeRfqOptionalFieldGroupList(_)
EncodeRfqOptionalFieldGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRfqOptionalFieldGroup(Head(messages)) \o EncodeRfqOptionalFieldGroupList(Tail(messages))

(* As many Rfq Optional Field Group as the field that counts them says *)
RECURSIVE ReadRfqOptionalFieldGroupList(_, _)
ReadRfqOptionalFieldGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRfqOptionalFieldGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRfqOptionalFieldGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Rfq Optional Field Group of each kind, for the lists that carry them *)
OneRfqOptionalFieldGroup == { ZeroRfqOptionalFieldGroup }

(***************************************************************************)
(* Rfq Optional Field Groups                                               *)
(***************************************************************************)

RfqOptionalFieldGroups ==
    [ blockLengthShort      : Sample(1),
      rfqOptionalFieldGroup : SampleLists(OneRfqOptionalFieldGroup) ]

EncodeRfqOptionalFieldGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.rfqOptionalFieldGroup), 1)
        \o EncodeRfqOptionalFieldGroupList(message.rfqOptionalFieldGroup)

DecodeRfqOptionalFieldGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET rfqOptionalFieldGroup == ReadRfqOptionalFieldGroupList(numInGroup.rest, numInGroup.value) IN IF ~rfqOptionalFieldGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort      |-> blockLengthShort.value,
         rfqOptionalFieldGroup |-> rfqOptionalFieldGroup.value ], rfqOptionalFieldGroup.rest)

ZeroRfqOptionalFieldGroups ==
    [ blockLengthShort      |-> [i \in 1 .. 1 |-> 0],
      rfqOptionalFieldGroup |-> << >> ]

(* Rfq Optional Field Groups at zero, then each field in turn at the values it is checked at *)
CheckedRfqOptionalFieldGroups ==
    { ZeroRfqOptionalFieldGroups }
        \cup { [ZeroRfqOptionalFieldGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroRfqOptionalFieldGroups EXCEPT !.rfqOptionalFieldGroup = one] : one \in SampleLists(OneRfqOptionalFieldGroup) }

(***************************************************************************)
(* Quote Request Message                                                   *)
(***************************************************************************)

QuoteRequestMessage ==
    [ clMsgSeqNum                      : Sample(4),
      firmId                           : Sample(8),
      sendingTime                      : Sample(8),
      executionWithinFirmShortCode     : Sample(4),
      clientIdentificationShortcode    : Sample(4),
      clientOrderId                    : Sample(8),
      orderQty                         : Sample(8),
      symbolIndex                      : Sample(4),
      emm                              : Sample(1),
      sideOptional                     : Sample(1),
      firmIdPublication                : Sample(1),
      endClient                        : Sample(11),
      darkExecutionInstruction         : Sample(1),
      minOrderQty                      : Sample(8),
      accountTypeOptional              : Sample(1),
      tradingCapacityOptional          : Sample(1),
      mifidIndicatorsOptional          : Sample(1),
      investmentDecisionWFirmShortCode : Sample(4),
      nonExecutingBrokerShortCode      : Sample(4),
      clearingFirmId                   : Sample(8),
      clientId                         : Sample(8),
      accountNumber                    : Sample(12),
      technicalOrigin                  : Sample(1),
      openClose                        : Sample(2),
      clearingInstruction              : Sample(2),
      rfqType                          : Sample(1),
      freeTextGroups                   : FreeTextGroups3,
      rfqOptionalFieldGroups           : RfqOptionalFieldGroups ]

EncodeQuoteRequestMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.orderQty
        \o message.symbolIndex
        \o message.emm
        \o message.sideOptional
        \o message.firmIdPublication
        \o message.endClient
        \o message.darkExecutionInstruction
        \o message.minOrderQty
        \o message.accountTypeOptional
        \o message.tradingCapacityOptional
        \o message.mifidIndicatorsOptional
        \o message.investmentDecisionWFirmShortCode
        \o message.nonExecutingBrokerShortCode
        \o message.clearingFirmId
        \o message.clientId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstruction
        \o message.rfqType
        \o EncodeFreeTextGroups3(message.freeTextGroups)
        \o EncodeRfqOptionalFieldGroups(message.rfqOptionalFieldGroups)

DecodeQuoteRequestMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(clientOrderId.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(orderQty.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(emm.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET firmIdPublication == ReadBytes(sideOptional.rest, 1) IN IF ~firmIdPublication.ok THEN Fail ELSE
    LET endClient == ReadBytes(firmIdPublication.rest, 11) IN IF ~endClient.ok THEN Fail ELSE
    LET darkExecutionInstruction == ReadBytes(endClient.rest, 1) IN IF ~darkExecutionInstruction.ok THEN Fail ELSE
    LET minOrderQty == ReadBytes(darkExecutionInstruction.rest, 8) IN IF ~minOrderQty.ok THEN Fail ELSE
    LET accountTypeOptional == ReadBytes(minOrderQty.rest, 1) IN IF ~accountTypeOptional.ok THEN Fail ELSE
    LET tradingCapacityOptional == ReadBytes(accountTypeOptional.rest, 1) IN IF ~tradingCapacityOptional.ok THEN Fail ELSE
    LET mifidIndicatorsOptional == ReadBytes(tradingCapacityOptional.rest, 1) IN IF ~mifidIndicatorsOptional.ok THEN Fail ELSE
    LET investmentDecisionWFirmShortCode == ReadBytes(mifidIndicatorsOptional.rest, 4) IN IF ~investmentDecisionWFirmShortCode.ok THEN Fail ELSE
    LET nonExecutingBrokerShortCode == ReadBytes(investmentDecisionWFirmShortCode.rest, 4) IN IF ~nonExecutingBrokerShortCode.ok THEN Fail ELSE
    LET clearingFirmId == ReadBytes(nonExecutingBrokerShortCode.rest, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET clientId == ReadBytes(clearingFirmId.rest, 8) IN IF ~clientId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(clientId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(openClose.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET rfqType == ReadBytes(clearingInstruction.rest, 1) IN IF ~rfqType.ok THEN Fail ELSE
    LET freeTextGroups == DecodeFreeTextGroups3(rfqType.rest) IN IF ~freeTextGroups.ok THEN Fail ELSE
    LET rfqOptionalFieldGroups == DecodeRfqOptionalFieldGroups(freeTextGroups.rest) IN IF ~rfqOptionalFieldGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                      |-> clMsgSeqNum.value,
         firmId                           |-> firmId.value,
         sendingTime                      |-> sendingTime.value,
         executionWithinFirmShortCode     |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode    |-> clientIdentificationShortcode.value,
         clientOrderId                    |-> clientOrderId.value,
         orderQty                         |-> orderQty.value,
         symbolIndex                      |-> symbolIndex.value,
         emm                              |-> emm.value,
         sideOptional                     |-> sideOptional.value,
         firmIdPublication                |-> firmIdPublication.value,
         endClient                        |-> endClient.value,
         darkExecutionInstruction         |-> darkExecutionInstruction.value,
         minOrderQty                      |-> minOrderQty.value,
         accountTypeOptional              |-> accountTypeOptional.value,
         tradingCapacityOptional          |-> tradingCapacityOptional.value,
         mifidIndicatorsOptional          |-> mifidIndicatorsOptional.value,
         investmentDecisionWFirmShortCode |-> investmentDecisionWFirmShortCode.value,
         nonExecutingBrokerShortCode      |-> nonExecutingBrokerShortCode.value,
         clearingFirmId                   |-> clearingFirmId.value,
         clientId                         |-> clientId.value,
         accountNumber                    |-> accountNumber.value,
         technicalOrigin                  |-> technicalOrigin.value,
         openClose                        |-> openClose.value,
         clearingInstruction              |-> clearingInstruction.value,
         rfqType                          |-> rfqType.value,
         freeTextGroups                   |-> freeTextGroups.value,
         rfqOptionalFieldGroups           |-> rfqOptionalFieldGroups.value ], rfqOptionalFieldGroups.rest)

ZeroQuoteRequestMessage ==
    [ clMsgSeqNum                      |-> [i \in 1 .. 4 |-> 0],
      firmId                           |-> [i \in 1 .. 8 |-> 0],
      sendingTime                      |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode     |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode    |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                    |-> [i \in 1 .. 8 |-> 0],
      orderQty                         |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                      |-> [i \in 1 .. 4 |-> 0],
      emm                              |-> [i \in 1 .. 1 |-> 0],
      sideOptional                     |-> [i \in 1 .. 1 |-> 0],
      firmIdPublication                |-> [i \in 1 .. 1 |-> 0],
      endClient                        |-> [i \in 1 .. 11 |-> 0],
      darkExecutionInstruction         |-> [i \in 1 .. 1 |-> 0],
      minOrderQty                      |-> [i \in 1 .. 8 |-> 0],
      accountTypeOptional              |-> [i \in 1 .. 1 |-> 0],
      tradingCapacityOptional          |-> [i \in 1 .. 1 |-> 0],
      mifidIndicatorsOptional          |-> [i \in 1 .. 1 |-> 0],
      investmentDecisionWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      nonExecutingBrokerShortCode      |-> [i \in 1 .. 4 |-> 0],
      clearingFirmId                   |-> [i \in 1 .. 8 |-> 0],
      clientId                         |-> [i \in 1 .. 8 |-> 0],
      accountNumber                    |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin                  |-> [i \in 1 .. 1 |-> 0],
      openClose                        |-> [i \in 1 .. 2 |-> 0],
      clearingInstruction              |-> [i \in 1 .. 2 |-> 0],
      rfqType                          |-> [i \in 1 .. 1 |-> 0],
      freeTextGroups                   |-> ZeroFreeTextGroups3,
      rfqOptionalFieldGroups           |-> ZeroRfqOptionalFieldGroups ]

(* Quote Request Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestMessage ==
    { ZeroQuoteRequestMessage }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.firmIdPublication = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.endClient = one] : one \in Sample(11) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.darkExecutionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.minOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.accountTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.tradingCapacityOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.mifidIndicatorsOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.investmentDecisionWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.nonExecutingBrokerShortCode = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clientId = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.clearingInstruction = one] : one \in Sample(2) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.rfqType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.freeTextGroups = one] : one \in CheckedFreeTextGroups3 }
        \cup { [ZeroQuoteRequestMessage EXCEPT !.rfqOptionalFieldGroups = one] : one \in CheckedRfqOptionalFieldGroups }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups3 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups3(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups3(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups3 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups3 ==
    { ZeroNotUsedGroups3 }
        \cup { [ZeroNotUsedGroups3 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups3 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Other Not Used Groups: 2 bytes                                          *)
(***************************************************************************)

OtherNotUsedGroups3 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeOtherNotUsedGroups3(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeOtherNotUsedGroups3(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroOtherNotUsedGroups3 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Other Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtherNotUsedGroups3 ==
    { ZeroOtherNotUsedGroups3 }
        \cup { [ZeroOtherNotUsedGroups3 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroOtherNotUsedGroups3 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Cancel Request Message: 64 bytes                                        *)
(***************************************************************************)

CancelRequestMessage ==
    [ clMsgSeqNum                   : Sample(4),
      firmId                        : Sample(8),
      sendingTime                   : Sample(8),
      executionWithinFirmShortCode  : Sample(4),
      clientIdentificationShortcode : Sample(4),
      clientOrderId                 : Sample(8),
      orderIdOptional               : Sample(8),
      origClientOrderId             : Sample(8),
      symbolIndex                   : Sample(4),
      emm                           : Sample(1),
      side                          : Sample(1),
      orderType                     : Sample(1),
      orderCategory                 : Sample(1),
      notUsedGroups                 : NotUsedGroups3,
      otherNotUsedGroups            : OtherNotUsedGroups3 ]

EncodeCancelRequestMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.orderIdOptional
        \o message.origClientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.side
        \o message.orderType
        \o message.orderCategory
        \o EncodeNotUsedGroups3(message.notUsedGroups)
        \o EncodeOtherNotUsedGroups3(message.otherNotUsedGroups)

DecodeCancelRequestMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(clientOrderId.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(orderIdOptional.rest, 8) IN IF ~origClientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(origClientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET side == ReadBytes(emm.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderType == ReadBytes(side.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET orderCategory == ReadBytes(orderType.rest, 1) IN IF ~orderCategory.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups3(orderCategory.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    LET otherNotUsedGroups == DecodeOtherNotUsedGroups3(notUsedGroups.rest) IN IF ~otherNotUsedGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                   |-> clMsgSeqNum.value,
         firmId                        |-> firmId.value,
         sendingTime                   |-> sendingTime.value,
         executionWithinFirmShortCode  |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode |-> clientIdentificationShortcode.value,
         clientOrderId                 |-> clientOrderId.value,
         orderIdOptional               |-> orderIdOptional.value,
         origClientOrderId             |-> origClientOrderId.value,
         symbolIndex                   |-> symbolIndex.value,
         emm                           |-> emm.value,
         side                          |-> side.value,
         orderType                     |-> orderType.value,
         orderCategory                 |-> orderCategory.value,
         notUsedGroups                 |-> notUsedGroups.value,
         otherNotUsedGroups            |-> otherNotUsedGroups.value ], otherNotUsedGroups.rest)

ZeroCancelRequestMessage ==
    [ clMsgSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      firmId                        |-> [i \in 1 .. 8 |-> 0],
      sendingTime                   |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode  |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      orderIdOptional               |-> [i \in 1 .. 8 |-> 0],
      origClientOrderId             |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                   |-> [i \in 1 .. 4 |-> 0],
      emm                           |-> [i \in 1 .. 1 |-> 0],
      side                          |-> [i \in 1 .. 1 |-> 0],
      orderType                     |-> [i \in 1 .. 1 |-> 0],
      orderCategory                 |-> [i \in 1 .. 1 |-> 0],
      notUsedGroups                 |-> ZeroNotUsedGroups3,
      otherNotUsedGroups            |-> ZeroOtherNotUsedGroups3 ]

(* Cancel Request Message at zero, then each field in turn at the values it is checked at *)
CheckedCancelRequestMessage ==
    { ZeroCancelRequestMessage }
        \cup { [ZeroCancelRequestMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.origClientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.orderCategory = one] : one \in Sample(1) }
        \cup { [ZeroCancelRequestMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups3 }
        \cup { [ZeroCancelRequestMessage EXCEPT !.otherNotUsedGroups = one] : one \in CheckedOtherNotUsedGroups3 }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups4 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups4(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups4(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups4 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups4 ==
    { ZeroNotUsedGroups4 }
        \cup { [ZeroNotUsedGroups4 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups4 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Other Not Used Groups: 2 bytes                                          *)
(***************************************************************************)

OtherNotUsedGroups4 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeOtherNotUsedGroups4(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeOtherNotUsedGroups4(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroOtherNotUsedGroups4 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Other Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtherNotUsedGroups4 ==
    { ZeroOtherNotUsedGroups4 }
        \cup { [ZeroOtherNotUsedGroups4 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroOtherNotUsedGroups4 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Mass Cancel Message: 75 bytes                                           *)
(***************************************************************************)

MassCancelMessage ==
    [ clMsgSeqNum                        : Sample(4),
      firmId                             : Sample(8),
      sendingTime                        : Sample(8),
      executionWithinFirmShortCode       : Sample(4),
      clientIdentificationShortcode      : Sample(4),
      clientOrderId                      : Sample(8),
      symbolIndexOptional                : Sample(4),
      emmOptional                        : Sample(1),
      instrumentGroupCode                : Sample(2),
      sideOptional                       : Sample(1),
      logicalAccessIdOptional            : Sample(4),
      oePartitionIdOptional              : Sample(2),
      contractId                         : Sample(4),
      maturity                           : Sample(8),
      accountTypeOptional                : Sample(1),
      optionType                         : Sample(1),
      orderCategory                      : Sample(1),
      targetExecutionWithinFirmShortCode : Sample(4),
      behaviourInstruction               : Sample(2),
      notUsedGroups                      : NotUsedGroups4,
      otherNotUsedGroups                 : OtherNotUsedGroups4 ]

EncodeMassCancelMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.symbolIndexOptional
        \o message.emmOptional
        \o message.instrumentGroupCode
        \o message.sideOptional
        \o message.logicalAccessIdOptional
        \o message.oePartitionIdOptional
        \o message.contractId
        \o message.maturity
        \o message.accountTypeOptional
        \o message.optionType
        \o message.orderCategory
        \o message.targetExecutionWithinFirmShortCode
        \o message.behaviourInstruction
        \o EncodeNotUsedGroups4(message.notUsedGroups)
        \o EncodeOtherNotUsedGroups4(message.otherNotUsedGroups)

DecodeMassCancelMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndexOptional == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndexOptional.ok THEN Fail ELSE
    LET emmOptional == ReadBytes(symbolIndexOptional.rest, 1) IN IF ~emmOptional.ok THEN Fail ELSE
    LET instrumentGroupCode == ReadBytes(emmOptional.rest, 2) IN IF ~instrumentGroupCode.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(instrumentGroupCode.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET logicalAccessIdOptional == ReadBytes(sideOptional.rest, 4) IN IF ~logicalAccessIdOptional.ok THEN Fail ELSE
    LET oePartitionIdOptional == ReadBytes(logicalAccessIdOptional.rest, 2) IN IF ~oePartitionIdOptional.ok THEN Fail ELSE
    LET contractId == ReadBytes(oePartitionIdOptional.rest, 4) IN IF ~contractId.ok THEN Fail ELSE
    LET maturity == ReadBytes(contractId.rest, 8) IN IF ~maturity.ok THEN Fail ELSE
    LET accountTypeOptional == ReadBytes(maturity.rest, 1) IN IF ~accountTypeOptional.ok THEN Fail ELSE
    LET optionType == ReadBytes(accountTypeOptional.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET orderCategory == ReadBytes(optionType.rest, 1) IN IF ~orderCategory.ok THEN Fail ELSE
    LET targetExecutionWithinFirmShortCode == ReadBytes(orderCategory.rest, 4) IN IF ~targetExecutionWithinFirmShortCode.ok THEN Fail ELSE
    LET behaviourInstruction == ReadBytes(targetExecutionWithinFirmShortCode.rest, 2) IN IF ~behaviourInstruction.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups4(behaviourInstruction.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    LET otherNotUsedGroups == DecodeOtherNotUsedGroups4(notUsedGroups.rest) IN IF ~otherNotUsedGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                        |-> clMsgSeqNum.value,
         firmId                             |-> firmId.value,
         sendingTime                        |-> sendingTime.value,
         executionWithinFirmShortCode       |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode      |-> clientIdentificationShortcode.value,
         clientOrderId                      |-> clientOrderId.value,
         symbolIndexOptional                |-> symbolIndexOptional.value,
         emmOptional                        |-> emmOptional.value,
         instrumentGroupCode                |-> instrumentGroupCode.value,
         sideOptional                       |-> sideOptional.value,
         logicalAccessIdOptional            |-> logicalAccessIdOptional.value,
         oePartitionIdOptional              |-> oePartitionIdOptional.value,
         contractId                         |-> contractId.value,
         maturity                           |-> maturity.value,
         accountTypeOptional                |-> accountTypeOptional.value,
         optionType                         |-> optionType.value,
         orderCategory                      |-> orderCategory.value,
         targetExecutionWithinFirmShortCode |-> targetExecutionWithinFirmShortCode.value,
         behaviourInstruction               |-> behaviourInstruction.value,
         notUsedGroups                      |-> notUsedGroups.value,
         otherNotUsedGroups                 |-> otherNotUsedGroups.value ], otherNotUsedGroups.rest)

ZeroMassCancelMessage ==
    [ clMsgSeqNum                        |-> [i \in 1 .. 4 |-> 0],
      firmId                             |-> [i \in 1 .. 8 |-> 0],
      sendingTime                        |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode       |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode      |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                      |-> [i \in 1 .. 8 |-> 0],
      symbolIndexOptional                |-> [i \in 1 .. 4 |-> 0],
      emmOptional                        |-> [i \in 1 .. 1 |-> 0],
      instrumentGroupCode                |-> [i \in 1 .. 2 |-> 0],
      sideOptional                       |-> [i \in 1 .. 1 |-> 0],
      logicalAccessIdOptional            |-> [i \in 1 .. 4 |-> 0],
      oePartitionIdOptional              |-> [i \in 1 .. 2 |-> 0],
      contractId                         |-> [i \in 1 .. 4 |-> 0],
      maturity                           |-> [i \in 1 .. 8 |-> 0],
      accountTypeOptional                |-> [i \in 1 .. 1 |-> 0],
      optionType                         |-> [i \in 1 .. 1 |-> 0],
      orderCategory                      |-> [i \in 1 .. 1 |-> 0],
      targetExecutionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      behaviourInstruction               |-> [i \in 1 .. 2 |-> 0],
      notUsedGroups                      |-> ZeroNotUsedGroups4,
      otherNotUsedGroups                 |-> ZeroOtherNotUsedGroups4 ]

(* Mass Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelMessage ==
    { ZeroMassCancelMessage }
        \cup { [ZeroMassCancelMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelMessage EXCEPT !.symbolIndexOptional = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelMessage EXCEPT !.emmOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelMessage EXCEPT !.instrumentGroupCode = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelMessage EXCEPT !.logicalAccessIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelMessage EXCEPT !.oePartitionIdOptional = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelMessage EXCEPT !.contractId = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelMessage EXCEPT !.maturity = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelMessage EXCEPT !.accountTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelMessage EXCEPT !.orderCategory = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelMessage EXCEPT !.targetExecutionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelMessage EXCEPT !.behaviourInstruction = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups4 }
        \cup { [ZeroMassCancelMessage EXCEPT !.otherNotUsedGroups = one] : one \in CheckedOtherNotUsedGroups4 }

(***************************************************************************)
(* Mifid Fields Group: 9 bytes                                             *)
(***************************************************************************)

MifidFieldsGroup5 ==
    [ executionWithinFirmShortCodeOptional : Sample(4),
      clientIdentificationShortcode        : Sample(4),
      mifidIndicatorsOptional              : Sample(1) ]

EncodeMifidFieldsGroup5(message) ==
    message.executionWithinFirmShortCodeOptional
        \o message.clientIdentificationShortcode
        \o message.mifidIndicatorsOptional

DecodeMifidFieldsGroup5(bytes) ==
    LET executionWithinFirmShortCodeOptional == ReadBytes(bytes, 4) IN IF ~executionWithinFirmShortCodeOptional.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCodeOptional.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET mifidIndicatorsOptional == ReadBytes(clientIdentificationShortcode.rest, 1) IN IF ~mifidIndicatorsOptional.ok THEN Fail ELSE
    Ok([ executionWithinFirmShortCodeOptional |-> executionWithinFirmShortCodeOptional.value,
         clientIdentificationShortcode        |-> clientIdentificationShortcode.value,
         mifidIndicatorsOptional              |-> mifidIndicatorsOptional.value ], mifidIndicatorsOptional.rest)

ZeroMifidFieldsGroup5 ==
    [ executionWithinFirmShortCodeOptional |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode        |-> [i \in 1 .. 4 |-> 0],
      mifidIndicatorsOptional              |-> [i \in 1 .. 1 |-> 0] ]

(* Mifid Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroup5 ==
    { ZeroMifidFieldsGroup5 }
        \cup { [ZeroMifidFieldsGroup5 EXCEPT !.executionWithinFirmShortCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup5 EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroMifidFieldsGroup5 EXCEPT !.mifidIndicatorsOptional = one] : one \in Sample(1) }

(* A run of Mifid Fields Group, written one after another *)
RECURSIVE EncodeMifidFieldsGroup5List(_)
EncodeMifidFieldsGroup5List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMifidFieldsGroup5(Head(messages)) \o EncodeMifidFieldsGroup5List(Tail(messages))

(* As many Mifid Fields Group as the field that counts them says *)
RECURSIVE ReadMifidFieldsGroup5List(_, _)
ReadMifidFieldsGroup5List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMifidFieldsGroup5(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMifidFieldsGroup5List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mifid Fields Group of each kind, for the lists that carry them *)
OneMifidFieldsGroup5 == { ZeroMifidFieldsGroup5 }

(***************************************************************************)
(* Mifid Fields Groups                                                     *)
(***************************************************************************)

MifidFieldsGroups5 ==
    [ blockLengthShort : Sample(1),
      mifidFieldsGroup : SampleLists(OneMifidFieldsGroup5) ]

EncodeMifidFieldsGroups5(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mifidFieldsGroup), 1)
        \o EncodeMifidFieldsGroup5List(message.mifidFieldsGroup)

DecodeMifidFieldsGroups5(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mifidFieldsGroup == ReadMifidFieldsGroup5List(numInGroup.rest, numInGroup.value) IN IF ~mifidFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         mifidFieldsGroup |-> mifidFieldsGroup.value ], mifidFieldsGroup.rest)

ZeroMifidFieldsGroups5 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      mifidFieldsGroup |-> << >> ]

(* Mifid Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedMifidFieldsGroups5 ==
    { ZeroMifidFieldsGroups5 }
        \cup { [ZeroMifidFieldsGroups5 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMifidFieldsGroups5 EXCEPT !.mifidFieldsGroup = one] : one \in SampleLists(OneMifidFieldsGroup5) }

(***************************************************************************)
(* Mass Cancel Ack Message                                                 *)
(***************************************************************************)

MassCancelAckMessage ==
    [ msgSeqNum                          : Sample(4),
      firmId                             : Sample(8),
      sendingTimeOptional                : Sample(8),
      oegInFromMember                    : Sample(8),
      oegOutTimeToMe                     : Sample(8),
      bookIn                             : Sample(8),
      bookOutTime                        : Sample(8),
      oegInFromMe                        : Sample(8),
      oegOutToMember                     : Sample(8),
      clientOrderId                      : Sample(8),
      totalAffectedOrders                : Sample(4),
      symbolIndexOptional                : Sample(4),
      emmOptional                        : Sample(1),
      instrumentGroupCode                : Sample(2),
      sideOptional                       : Sample(1),
      logicalAccessIdOptional            : Sample(4),
      oePartitionIdOptional              : Sample(2),
      contractId                         : Sample(4),
      maturity                           : Sample(8),
      accountTypeOptional                : Sample(1),
      optionType                         : Sample(1),
      orderCategory                      : Sample(1),
      ackQualifiersOptional              : Sample(1),
      targetExecutionWithinFirmShortCode : Sample(4),
      behaviourInstruction               : Sample(2),
      mifidFieldsGroups                  : MifidFieldsGroups5 ]

EncodeMassCancelAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookIn
        \o message.bookOutTime
        \o message.oegInFromMe
        \o message.oegOutToMember
        \o message.clientOrderId
        \o message.totalAffectedOrders
        \o message.symbolIndexOptional
        \o message.emmOptional
        \o message.instrumentGroupCode
        \o message.sideOptional
        \o message.logicalAccessIdOptional
        \o message.oePartitionIdOptional
        \o message.contractId
        \o message.maturity
        \o message.accountTypeOptional
        \o message.optionType
        \o message.orderCategory
        \o message.ackQualifiersOptional
        \o message.targetExecutionWithinFirmShortCode
        \o message.behaviourInstruction
        \o EncodeMifidFieldsGroups5(message.mifidFieldsGroups)

DecodeMassCancelAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmId.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookIn == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET oegInFromMe == ReadBytes(bookOutTime.rest, 8) IN IF ~oegInFromMe.ok THEN Fail ELSE
    LET oegOutToMember == ReadBytes(oegInFromMe.rest, 8) IN IF ~oegOutToMember.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(oegOutToMember.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET totalAffectedOrders == ReadBytes(clientOrderId.rest, 4) IN IF ~totalAffectedOrders.ok THEN Fail ELSE
    LET symbolIndexOptional == ReadBytes(totalAffectedOrders.rest, 4) IN IF ~symbolIndexOptional.ok THEN Fail ELSE
    LET emmOptional == ReadBytes(symbolIndexOptional.rest, 1) IN IF ~emmOptional.ok THEN Fail ELSE
    LET instrumentGroupCode == ReadBytes(emmOptional.rest, 2) IN IF ~instrumentGroupCode.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(instrumentGroupCode.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET logicalAccessIdOptional == ReadBytes(sideOptional.rest, 4) IN IF ~logicalAccessIdOptional.ok THEN Fail ELSE
    LET oePartitionIdOptional == ReadBytes(logicalAccessIdOptional.rest, 2) IN IF ~oePartitionIdOptional.ok THEN Fail ELSE
    LET contractId == ReadBytes(oePartitionIdOptional.rest, 4) IN IF ~contractId.ok THEN Fail ELSE
    LET maturity == ReadBytes(contractId.rest, 8) IN IF ~maturity.ok THEN Fail ELSE
    LET accountTypeOptional == ReadBytes(maturity.rest, 1) IN IF ~accountTypeOptional.ok THEN Fail ELSE
    LET optionType == ReadBytes(accountTypeOptional.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET orderCategory == ReadBytes(optionType.rest, 1) IN IF ~orderCategory.ok THEN Fail ELSE
    LET ackQualifiersOptional == ReadBytes(orderCategory.rest, 1) IN IF ~ackQualifiersOptional.ok THEN Fail ELSE
    LET targetExecutionWithinFirmShortCode == ReadBytes(ackQualifiersOptional.rest, 4) IN IF ~targetExecutionWithinFirmShortCode.ok THEN Fail ELSE
    LET behaviourInstruction == ReadBytes(targetExecutionWithinFirmShortCode.rest, 2) IN IF ~behaviourInstruction.ok THEN Fail ELSE
    LET mifidFieldsGroups == DecodeMifidFieldsGroups5(behaviourInstruction.rest) IN IF ~mifidFieldsGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                          |-> msgSeqNum.value,
         firmId                             |-> firmId.value,
         sendingTimeOptional                |-> sendingTimeOptional.value,
         oegInFromMember                    |-> oegInFromMember.value,
         oegOutTimeToMe                     |-> oegOutTimeToMe.value,
         bookIn                             |-> bookIn.value,
         bookOutTime                        |-> bookOutTime.value,
         oegInFromMe                        |-> oegInFromMe.value,
         oegOutToMember                     |-> oegOutToMember.value,
         clientOrderId                      |-> clientOrderId.value,
         totalAffectedOrders                |-> totalAffectedOrders.value,
         symbolIndexOptional                |-> symbolIndexOptional.value,
         emmOptional                        |-> emmOptional.value,
         instrumentGroupCode                |-> instrumentGroupCode.value,
         sideOptional                       |-> sideOptional.value,
         logicalAccessIdOptional            |-> logicalAccessIdOptional.value,
         oePartitionIdOptional              |-> oePartitionIdOptional.value,
         contractId                         |-> contractId.value,
         maturity                           |-> maturity.value,
         accountTypeOptional                |-> accountTypeOptional.value,
         optionType                         |-> optionType.value,
         orderCategory                      |-> orderCategory.value,
         ackQualifiersOptional              |-> ackQualifiersOptional.value,
         targetExecutionWithinFirmShortCode |-> targetExecutionWithinFirmShortCode.value,
         behaviourInstruction               |-> behaviourInstruction.value,
         mifidFieldsGroups                  |-> mifidFieldsGroups.value ], mifidFieldsGroups.rest)

ZeroMassCancelAckMessage ==
    [ msgSeqNum                          |-> [i \in 1 .. 4 |-> 0],
      firmId                             |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional                |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember                    |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe                     |-> [i \in 1 .. 8 |-> 0],
      bookIn                             |-> [i \in 1 .. 8 |-> 0],
      bookOutTime                        |-> [i \in 1 .. 8 |-> 0],
      oegInFromMe                        |-> [i \in 1 .. 8 |-> 0],
      oegOutToMember                     |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                      |-> [i \in 1 .. 8 |-> 0],
      totalAffectedOrders                |-> [i \in 1 .. 4 |-> 0],
      symbolIndexOptional                |-> [i \in 1 .. 4 |-> 0],
      emmOptional                        |-> [i \in 1 .. 1 |-> 0],
      instrumentGroupCode                |-> [i \in 1 .. 2 |-> 0],
      sideOptional                       |-> [i \in 1 .. 1 |-> 0],
      logicalAccessIdOptional            |-> [i \in 1 .. 4 |-> 0],
      oePartitionIdOptional              |-> [i \in 1 .. 2 |-> 0],
      contractId                         |-> [i \in 1 .. 4 |-> 0],
      maturity                           |-> [i \in 1 .. 8 |-> 0],
      accountTypeOptional                |-> [i \in 1 .. 1 |-> 0],
      optionType                         |-> [i \in 1 .. 1 |-> 0],
      orderCategory                      |-> [i \in 1 .. 1 |-> 0],
      ackQualifiersOptional              |-> [i \in 1 .. 1 |-> 0],
      targetExecutionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      behaviourInstruction               |-> [i \in 1 .. 2 |-> 0],
      mifidFieldsGroups                  |-> ZeroMifidFieldsGroups5 ]

(* Mass Cancel Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedMassCancelAckMessage ==
    { ZeroMassCancelAckMessage }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.oegInFromMe = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.oegOutToMember = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.totalAffectedOrders = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.symbolIndexOptional = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.emmOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.instrumentGroupCode = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.logicalAccessIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.oePartitionIdOptional = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.contractId = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.maturity = one] : one \in Sample(8) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.accountTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.orderCategory = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.ackQualifiersOptional = one] : one \in Sample(1) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.targetExecutionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.behaviourInstruction = one] : one \in Sample(2) }
        \cup { [ZeroMassCancelAckMessage EXCEPT !.mifidFieldsGroups = one] : one \in CheckedMifidFieldsGroups5 }

(***************************************************************************)
(* Open Order Request Message: 58 bytes                                    *)
(***************************************************************************)

OpenOrderRequestMessage ==
    [ clMsgSeqNum                   : Sample(4),
      firmId                        : Sample(8),
      sendingTime                   : Sample(8),
      executionWithinFirmShortCode  : Sample(4),
      clientIdentificationShortcode : Sample(4),
      clientOrderId                 : Sample(8),
      orderIdOptional               : Sample(8),
      origClientOrderId             : Sample(8),
      symbolIndex                   : Sample(4),
      emm                           : Sample(1),
      orderCategory                 : Sample(1) ]

EncodeOpenOrderRequestMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.orderIdOptional
        \o message.origClientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.orderCategory

DecodeOpenOrderRequestMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(clientOrderId.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(orderIdOptional.rest, 8) IN IF ~origClientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(origClientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET orderCategory == ReadBytes(emm.rest, 1) IN IF ~orderCategory.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                   |-> clMsgSeqNum.value,
         firmId                        |-> firmId.value,
         sendingTime                   |-> sendingTime.value,
         executionWithinFirmShortCode  |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode |-> clientIdentificationShortcode.value,
         clientOrderId                 |-> clientOrderId.value,
         orderIdOptional               |-> orderIdOptional.value,
         origClientOrderId             |-> origClientOrderId.value,
         symbolIndex                   |-> symbolIndex.value,
         emm                           |-> emm.value,
         orderCategory                 |-> orderCategory.value ], orderCategory.rest)

ZeroOpenOrderRequestMessage ==
    [ clMsgSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      firmId                        |-> [i \in 1 .. 8 |-> 0],
      sendingTime                   |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode  |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      orderIdOptional               |-> [i \in 1 .. 8 |-> 0],
      origClientOrderId             |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                   |-> [i \in 1 .. 4 |-> 0],
      emm                           |-> [i \in 1 .. 1 |-> 0],
      orderCategory                 |-> [i \in 1 .. 1 |-> 0] ]

(* Open Order Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenOrderRequestMessage ==
    { ZeroOpenOrderRequestMessage }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.origClientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroOpenOrderRequestMessage EXCEPT !.orderCategory = one] : one \in Sample(1) }

(***************************************************************************)
(* Ownership Request Ack Message: 43 bytes                                 *)
(***************************************************************************)

OwnershipRequestAckMessage ==
    [ msgSeqNum               : Sample(4),
      firmId                  : Sample(8),
      clientOrderId           : Sample(8),
      orderIdOptional         : Sample(8),
      symbolIndex             : Sample(4),
      logicalAccessIdOptional : Sample(4),
      oePartitionIdOptional   : Sample(2),
      totalAffectedOrders     : Sample(4),
      orderCategory           : Sample(1) ]

EncodeOwnershipRequestAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.clientOrderId
        \o message.orderIdOptional
        \o message.symbolIndex
        \o message.logicalAccessIdOptional
        \o message.oePartitionIdOptional
        \o message.totalAffectedOrders
        \o message.orderCategory

DecodeOwnershipRequestAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(firmId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(clientOrderId.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(orderIdOptional.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET logicalAccessIdOptional == ReadBytes(symbolIndex.rest, 4) IN IF ~logicalAccessIdOptional.ok THEN Fail ELSE
    LET oePartitionIdOptional == ReadBytes(logicalAccessIdOptional.rest, 2) IN IF ~oePartitionIdOptional.ok THEN Fail ELSE
    LET totalAffectedOrders == ReadBytes(oePartitionIdOptional.rest, 4) IN IF ~totalAffectedOrders.ok THEN Fail ELSE
    LET orderCategory == ReadBytes(totalAffectedOrders.rest, 1) IN IF ~orderCategory.ok THEN Fail ELSE
    Ok([ msgSeqNum               |-> msgSeqNum.value,
         firmId                  |-> firmId.value,
         clientOrderId           |-> clientOrderId.value,
         orderIdOptional         |-> orderIdOptional.value,
         symbolIndex             |-> symbolIndex.value,
         logicalAccessIdOptional |-> logicalAccessIdOptional.value,
         oePartitionIdOptional   |-> oePartitionIdOptional.value,
         totalAffectedOrders     |-> totalAffectedOrders.value,
         orderCategory           |-> orderCategory.value ], orderCategory.rest)

ZeroOwnershipRequestAckMessage ==
    [ msgSeqNum               |-> [i \in 1 .. 4 |-> 0],
      firmId                  |-> [i \in 1 .. 8 |-> 0],
      clientOrderId           |-> [i \in 1 .. 8 |-> 0],
      orderIdOptional         |-> [i \in 1 .. 8 |-> 0],
      symbolIndex             |-> [i \in 1 .. 4 |-> 0],
      logicalAccessIdOptional |-> [i \in 1 .. 4 |-> 0],
      oePartitionIdOptional   |-> [i \in 1 .. 2 |-> 0],
      totalAffectedOrders     |-> [i \in 1 .. 4 |-> 0],
      orderCategory           |-> [i \in 1 .. 1 |-> 0] ]

(* Ownership Request Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedOwnershipRequestAckMessage ==
    { ZeroOwnershipRequestAckMessage }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.logicalAccessIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.oePartitionIdOptional = one] : one \in Sample(2) }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.totalAffectedOrders = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestAckMessage EXCEPT !.orderCategory = one] : one \in Sample(1) }

(***************************************************************************)
(* Ownership Request Message: 64 bytes                                     *)
(***************************************************************************)

OwnershipRequestMessage ==
    [ clMsgSeqNum                   : Sample(4),
      firmId                        : Sample(8),
      sendingTime                   : Sample(8),
      executionWithinFirmShortCode  : Sample(4),
      clientIdentificationShortcode : Sample(4),
      clientOrderId                 : Sample(8),
      orderIdOptional               : Sample(8),
      origClientOrderId             : Sample(8),
      symbolIndex                   : Sample(4),
      emm                           : Sample(1),
      logicalAccessIdOptional       : Sample(4),
      oePartitionIdOptional         : Sample(2),
      orderCategory                 : Sample(1) ]

EncodeOwnershipRequestMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.orderIdOptional
        \o message.origClientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.logicalAccessIdOptional
        \o message.oePartitionIdOptional
        \o message.orderCategory

DecodeOwnershipRequestMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(clientOrderId.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(orderIdOptional.rest, 8) IN IF ~origClientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(origClientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET logicalAccessIdOptional == ReadBytes(emm.rest, 4) IN IF ~logicalAccessIdOptional.ok THEN Fail ELSE
    LET oePartitionIdOptional == ReadBytes(logicalAccessIdOptional.rest, 2) IN IF ~oePartitionIdOptional.ok THEN Fail ELSE
    LET orderCategory == ReadBytes(oePartitionIdOptional.rest, 1) IN IF ~orderCategory.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                   |-> clMsgSeqNum.value,
         firmId                        |-> firmId.value,
         sendingTime                   |-> sendingTime.value,
         executionWithinFirmShortCode  |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode |-> clientIdentificationShortcode.value,
         clientOrderId                 |-> clientOrderId.value,
         orderIdOptional               |-> orderIdOptional.value,
         origClientOrderId             |-> origClientOrderId.value,
         symbolIndex                   |-> symbolIndex.value,
         emm                           |-> emm.value,
         logicalAccessIdOptional       |-> logicalAccessIdOptional.value,
         oePartitionIdOptional         |-> oePartitionIdOptional.value,
         orderCategory                 |-> orderCategory.value ], orderCategory.rest)

ZeroOwnershipRequestMessage ==
    [ clMsgSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      firmId                        |-> [i \in 1 .. 8 |-> 0],
      sendingTime                   |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode  |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      orderIdOptional               |-> [i \in 1 .. 8 |-> 0],
      origClientOrderId             |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                   |-> [i \in 1 .. 4 |-> 0],
      emm                           |-> [i \in 1 .. 1 |-> 0],
      logicalAccessIdOptional       |-> [i \in 1 .. 4 |-> 0],
      oePartitionIdOptional         |-> [i \in 1 .. 2 |-> 0],
      orderCategory                 |-> [i \in 1 .. 1 |-> 0] ]

(* Ownership Request Message at zero, then each field in turn at the values it is checked at *)
CheckedOwnershipRequestMessage ==
    { ZeroOwnershipRequestMessage }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.origClientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.logicalAccessIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.oePartitionIdOptional = one] : one \in Sample(2) }
        \cup { [ZeroOwnershipRequestMessage EXCEPT !.orderCategory = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Bust Notification Message: 113 bytes                              *)
(***************************************************************************)

TradeBustNotificationMessage ==
    [ msgSeqNum                   : Sample(4),
      firmId                      : Sample(8),
      bookIn                      : Sample(8),
      bookOutTimeOptional         : Sample(8),
      oegInFromMeOptional         : Sample(8),
      oegOutToMemberOptional      : Sample(8),
      symbolIndex                 : Sample(4),
      emm                         : Sample(1),
      executionId                 : Sample(4),
      lastTradedPx                : Sample(8),
      lastShares                  : Sample(8),
      lisTransactionId            : Sample(4),
      parentExecId                : Sample(4),
      parentSymbolIndex           : Sample(4),
      tradeUniqueIdentifier       : Sample(16),
      parentTradeUniqueIdentifier : Sample(16) ]

EncodeTradeBustNotificationMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.bookIn
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.symbolIndex
        \o message.emm
        \o message.executionId
        \o message.lastTradedPx
        \o message.lastShares
        \o message.lisTransactionId
        \o message.parentExecId
        \o message.parentSymbolIndex
        \o message.tradeUniqueIdentifier
        \o message.parentTradeUniqueIdentifier

DecodeTradeBustNotificationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET bookIn == ReadBytes(firmId.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(oegOutToMemberOptional.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET executionId == ReadBytes(emm.rest, 4) IN IF ~executionId.ok THEN Fail ELSE
    LET lastTradedPx == ReadBytes(executionId.rest, 8) IN IF ~lastTradedPx.ok THEN Fail ELSE
    LET lastShares == ReadBytes(lastTradedPx.rest, 8) IN IF ~lastShares.ok THEN Fail ELSE
    LET lisTransactionId == ReadBytes(lastShares.rest, 4) IN IF ~lisTransactionId.ok THEN Fail ELSE
    LET parentExecId == ReadBytes(lisTransactionId.rest, 4) IN IF ~parentExecId.ok THEN Fail ELSE
    LET parentSymbolIndex == ReadBytes(parentExecId.rest, 4) IN IF ~parentSymbolIndex.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(parentSymbolIndex.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    LET parentTradeUniqueIdentifier == ReadBytes(tradeUniqueIdentifier.rest, 16) IN IF ~parentTradeUniqueIdentifier.ok THEN Fail ELSE
    Ok([ msgSeqNum                   |-> msgSeqNum.value,
         firmId                      |-> firmId.value,
         bookIn                      |-> bookIn.value,
         bookOutTimeOptional         |-> bookOutTimeOptional.value,
         oegInFromMeOptional         |-> oegInFromMeOptional.value,
         oegOutToMemberOptional      |-> oegOutToMemberOptional.value,
         symbolIndex                 |-> symbolIndex.value,
         emm                         |-> emm.value,
         executionId                 |-> executionId.value,
         lastTradedPx                |-> lastTradedPx.value,
         lastShares                  |-> lastShares.value,
         lisTransactionId            |-> lisTransactionId.value,
         parentExecId                |-> parentExecId.value,
         parentSymbolIndex           |-> parentSymbolIndex.value,
         tradeUniqueIdentifier       |-> tradeUniqueIdentifier.value,
         parentTradeUniqueIdentifier |-> parentTradeUniqueIdentifier.value ], parentTradeUniqueIdentifier.rest)

ZeroTradeBustNotificationMessage ==
    [ msgSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      firmId                      |-> [i \in 1 .. 8 |-> 0],
      bookIn                      |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional         |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional         |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional      |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                 |-> [i \in 1 .. 4 |-> 0],
      emm                         |-> [i \in 1 .. 1 |-> 0],
      executionId                 |-> [i \in 1 .. 4 |-> 0],
      lastTradedPx                |-> [i \in 1 .. 8 |-> 0],
      lastShares                  |-> [i \in 1 .. 8 |-> 0],
      lisTransactionId            |-> [i \in 1 .. 4 |-> 0],
      parentExecId                |-> [i \in 1 .. 4 |-> 0],
      parentSymbolIndex           |-> [i \in 1 .. 4 |-> 0],
      tradeUniqueIdentifier       |-> [i \in 1 .. 16 |-> 0],
      parentTradeUniqueIdentifier |-> [i \in 1 .. 16 |-> 0] ]

(* Trade Bust Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeBustNotificationMessage ==
    { ZeroTradeBustNotificationMessage }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.executionId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.lastTradedPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.lastShares = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.lisTransactionId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.parentExecId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.parentSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.parentTradeUniqueIdentifier = one] : one \in Sample(16) }

(***************************************************************************)
(* Collar Breach Confirmation Message: 57 bytes                            *)
(***************************************************************************)

CollarBreachConfirmationMessage ==
    [ clMsgSeqNum                   : Sample(4),
      firmId                        : Sample(8),
      sendingTime                   : Sample(8),
      executionWithinFirmShortCode  : Sample(4),
      clientIdentificationShortcode : Sample(4),
      clientOrderId                 : Sample(8),
      symbolIndex                   : Sample(4),
      emm                           : Sample(1),
      orderIdOptional               : Sample(8),
      origClientOrderId             : Sample(8) ]

EncodeCollarBreachConfirmationMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.orderIdOptional
        \o message.origClientOrderId

DecodeCollarBreachConfirmationMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET orderIdOptional == ReadBytes(emm.rest, 8) IN IF ~orderIdOptional.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(orderIdOptional.rest, 8) IN IF ~origClientOrderId.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                   |-> clMsgSeqNum.value,
         firmId                        |-> firmId.value,
         sendingTime                   |-> sendingTime.value,
         executionWithinFirmShortCode  |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode |-> clientIdentificationShortcode.value,
         clientOrderId                 |-> clientOrderId.value,
         symbolIndex                   |-> symbolIndex.value,
         emm                           |-> emm.value,
         orderIdOptional               |-> orderIdOptional.value,
         origClientOrderId             |-> origClientOrderId.value ], origClientOrderId.rest)

ZeroCollarBreachConfirmationMessage ==
    [ clMsgSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      firmId                        |-> [i \in 1 .. 8 |-> 0],
      sendingTime                   |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode  |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                   |-> [i \in 1 .. 4 |-> 0],
      emm                           |-> [i \in 1 .. 1 |-> 0],
      orderIdOptional               |-> [i \in 1 .. 8 |-> 0],
      origClientOrderId             |-> [i \in 1 .. 8 |-> 0] ]

(* Collar Breach Confirmation Message at zero, then each field in turn at the values it is checked at *)
CheckedCollarBreachConfirmationMessage ==
    { ZeroCollarBreachConfirmationMessage }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.orderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroCollarBreachConfirmationMessage EXCEPT !.origClientOrderId = one] : one \in Sample(8) }

(***************************************************************************)
(* Price Input Message: 50 bytes                                           *)
(***************************************************************************)

PriceInputMessage ==
    [ clMsgSeqNum                   : Sample(4),
      firmId                        : Sample(8),
      sendingTime                   : Sample(8),
      executionWithinFirmShortCode  : Sample(4),
      clientIdentificationShortcode : Sample(4),
      clientOrderId                 : Sample(8),
      symbolIndex                   : Sample(4),
      emm                           : Sample(1),
      inputPriceType                : Sample(1),
      priceOptional                 : Sample(8) ]

EncodePriceInputMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.inputPriceType
        \o message.priceOptional

DecodePriceInputMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET inputPriceType == ReadBytes(emm.rest, 1) IN IF ~inputPriceType.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(inputPriceType.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                   |-> clMsgSeqNum.value,
         firmId                        |-> firmId.value,
         sendingTime                   |-> sendingTime.value,
         executionWithinFirmShortCode  |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode |-> clientIdentificationShortcode.value,
         clientOrderId                 |-> clientOrderId.value,
         symbolIndex                   |-> symbolIndex.value,
         emm                           |-> emm.value,
         inputPriceType                |-> inputPriceType.value,
         priceOptional                 |-> priceOptional.value ], priceOptional.rest)

ZeroPriceInputMessage ==
    [ clMsgSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      firmId                        |-> [i \in 1 .. 8 |-> 0],
      sendingTime                   |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode  |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                   |-> [i \in 1 .. 4 |-> 0],
      emm                           |-> [i \in 1 .. 1 |-> 0],
      inputPriceType                |-> [i \in 1 .. 1 |-> 0],
      priceOptional                 |-> [i \in 1 .. 8 |-> 0] ]

(* Price Input Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceInputMessage ==
    { ZeroPriceInputMessage }
        \cup { [ZeroPriceInputMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroPriceInputMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroPriceInputMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroPriceInputMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroPriceInputMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroPriceInputMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroPriceInputMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroPriceInputMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroPriceInputMessage EXCEPT !.inputPriceType = one] : one \in Sample(1) }
        \cup { [ZeroPriceInputMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }

(***************************************************************************)
(* Liquidity Provider Command Message: 42 bytes                            *)
(***************************************************************************)

LiquidityProviderCommandMessage ==
    [ clMsgSeqNum                   : Sample(4),
      firmId                        : Sample(8),
      sendingTime                   : Sample(8),
      executionWithinFirmShortCode  : Sample(4),
      clientIdentificationShortcode : Sample(4),
      clientOrderId                 : Sample(8),
      symbolIndex                   : Sample(4),
      emm                           : Sample(1),
      lpActionCode                  : Sample(1) ]

EncodeLiquidityProviderCommandMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.lpActionCode

DecodeLiquidityProviderCommandMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(sendingTime.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET lpActionCode == ReadBytes(emm.rest, 1) IN IF ~lpActionCode.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                   |-> clMsgSeqNum.value,
         firmId                        |-> firmId.value,
         sendingTime                   |-> sendingTime.value,
         executionWithinFirmShortCode  |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode |-> clientIdentificationShortcode.value,
         clientOrderId                 |-> clientOrderId.value,
         symbolIndex                   |-> symbolIndex.value,
         emm                           |-> emm.value,
         lpActionCode                  |-> lpActionCode.value ], lpActionCode.rest)

ZeroLiquidityProviderCommandMessage ==
    [ clMsgSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      firmId                        |-> [i \in 1 .. 8 |-> 0],
      sendingTime                   |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode  |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode |-> [i \in 1 .. 4 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                   |-> [i \in 1 .. 4 |-> 0],
      emm                           |-> [i \in 1 .. 1 |-> 0],
      lpActionCode                  |-> [i \in 1 .. 1 |-> 0] ]

(* Liquidity Provider Command Message at zero, then each field in turn at the values it is checked at *)
CheckedLiquidityProviderCommandMessage ==
    { ZeroLiquidityProviderCommandMessage }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroLiquidityProviderCommandMessage EXCEPT !.lpActionCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Ask For Quote Message: 18 bytes                                         *)
(***************************************************************************)

AskForQuoteMessage ==
    [ msgSeqNum   : Sample(4),
      firmId      : Sample(8),
      symbolIndex : Sample(4),
      emm         : Sample(1),
      afqReason   : Sample(1) ]

EncodeAskForQuoteMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.symbolIndex
        \o message.emm
        \o message.afqReason

DecodeAskForQuoteMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(firmId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET afqReason == ReadBytes(emm.rest, 1) IN IF ~afqReason.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         firmId      |-> firmId.value,
         symbolIndex |-> symbolIndex.value,
         emm         |-> emm.value,
         afqReason   |-> afqReason.value ], afqReason.rest)

ZeroAskForQuoteMessage ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      firmId      |-> [i \in 1 .. 8 |-> 0],
      symbolIndex |-> [i \in 1 .. 4 |-> 0],
      emm         |-> [i \in 1 .. 1 |-> 0],
      afqReason   |-> [i \in 1 .. 1 |-> 0] ]

(* Ask For Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedAskForQuoteMessage ==
    { ZeroAskForQuoteMessage }
        \cup { [ZeroAskForQuoteMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroAskForQuoteMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroAskForQuoteMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroAskForQuoteMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroAskForQuoteMessage EXCEPT !.afqReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Request For Execution Message: 17 bytes                                 *)
(***************************************************************************)

RequestForExecutionMessage ==
    [ msgSeqNum   : Sample(4),
      firmId      : Sample(8),
      symbolIndex : Sample(4),
      emm         : Sample(1) ]

EncodeRequestForExecutionMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.symbolIndex
        \o message.emm

DecodeRequestForExecutionMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(firmId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         firmId      |-> firmId.value,
         symbolIndex |-> symbolIndex.value,
         emm         |-> emm.value ], emm.rest)

ZeroRequestForExecutionMessage ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      firmId      |-> [i \in 1 .. 8 |-> 0],
      symbolIndex |-> [i \in 1 .. 4 |-> 0],
      emm         |-> [i \in 1 .. 1 |-> 0] ]

(* Request For Execution Message at zero, then each field in turn at the values it is checked at *)
CheckedRequestForExecutionMessage ==
    { ZeroRequestForExecutionMessage }
        \cup { [ZeroRequestForExecutionMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestForExecutionMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroRequestForExecutionMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroRequestForExecutionMessage EXCEPT !.emm = one] : one \in Sample(1) }

(***************************************************************************)
(* Rfq Notification Message: 96 bytes                                      *)
(***************************************************************************)

RfqNotificationMessage ==
    [ msgSeqNum                : Sample(4),
      firmId                   : Sample(8),
      bookIn                   : Sample(8),
      bookOutTimeOptional      : Sample(8),
      oegInFromMeOptional      : Sample(8),
      oegOutToMemberOptional   : Sample(8),
      quoteReqId               : Sample(8),
      orderQty                 : Sample(8),
      counterpartFirmId        : Sample(8),
      symbolIndex              : Sample(4),
      emm                      : Sample(1),
      rfqUpdateType            : Sample(1),
      sideOptional             : Sample(1),
      endClient                : Sample(11),
      darkExecutionInstruction : Sample(1),
      minOrderQty              : Sample(8),
      accountTypeOptional      : Sample(1) ]

EncodeRfqNotificationMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.bookIn
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.quoteReqId
        \o message.orderQty
        \o message.counterpartFirmId
        \o message.symbolIndex
        \o message.emm
        \o message.rfqUpdateType
        \o message.sideOptional
        \o message.endClient
        \o message.darkExecutionInstruction
        \o message.minOrderQty
        \o message.accountTypeOptional

DecodeRfqNotificationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET bookIn == ReadBytes(firmId.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(quoteReqId.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET counterpartFirmId == ReadBytes(orderQty.rest, 8) IN IF ~counterpartFirmId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(counterpartFirmId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET rfqUpdateType == ReadBytes(emm.rest, 1) IN IF ~rfqUpdateType.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(rfqUpdateType.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET endClient == ReadBytes(sideOptional.rest, 11) IN IF ~endClient.ok THEN Fail ELSE
    LET darkExecutionInstruction == ReadBytes(endClient.rest, 1) IN IF ~darkExecutionInstruction.ok THEN Fail ELSE
    LET minOrderQty == ReadBytes(darkExecutionInstruction.rest, 8) IN IF ~minOrderQty.ok THEN Fail ELSE
    LET accountTypeOptional == ReadBytes(minOrderQty.rest, 1) IN IF ~accountTypeOptional.ok THEN Fail ELSE
    Ok([ msgSeqNum                |-> msgSeqNum.value,
         firmId                   |-> firmId.value,
         bookIn                   |-> bookIn.value,
         bookOutTimeOptional      |-> bookOutTimeOptional.value,
         oegInFromMeOptional      |-> oegInFromMeOptional.value,
         oegOutToMemberOptional   |-> oegOutToMemberOptional.value,
         quoteReqId               |-> quoteReqId.value,
         orderQty                 |-> orderQty.value,
         counterpartFirmId        |-> counterpartFirmId.value,
         symbolIndex              |-> symbolIndex.value,
         emm                      |-> emm.value,
         rfqUpdateType            |-> rfqUpdateType.value,
         sideOptional             |-> sideOptional.value,
         endClient                |-> endClient.value,
         darkExecutionInstruction |-> darkExecutionInstruction.value,
         minOrderQty              |-> minOrderQty.value,
         accountTypeOptional      |-> accountTypeOptional.value ], accountTypeOptional.rest)

ZeroRfqNotificationMessage ==
    [ msgSeqNum                |-> [i \in 1 .. 4 |-> 0],
      firmId                   |-> [i \in 1 .. 8 |-> 0],
      bookIn                   |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional      |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional      |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional   |-> [i \in 1 .. 8 |-> 0],
      quoteReqId               |-> [i \in 1 .. 8 |-> 0],
      orderQty                 |-> [i \in 1 .. 8 |-> 0],
      counterpartFirmId        |-> [i \in 1 .. 8 |-> 0],
      symbolIndex              |-> [i \in 1 .. 4 |-> 0],
      emm                      |-> [i \in 1 .. 1 |-> 0],
      rfqUpdateType            |-> [i \in 1 .. 1 |-> 0],
      sideOptional             |-> [i \in 1 .. 1 |-> 0],
      endClient                |-> [i \in 1 .. 11 |-> 0],
      darkExecutionInstruction |-> [i \in 1 .. 1 |-> 0],
      minOrderQty              |-> [i \in 1 .. 8 |-> 0],
      accountTypeOptional      |-> [i \in 1 .. 1 |-> 0] ]

(* Rfq Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedRfqNotificationMessage ==
    { ZeroRfqNotificationMessage }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.quoteReqId = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.counterpartFirmId = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.rfqUpdateType = one] : one \in Sample(1) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.endClient = one] : one \in Sample(11) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.darkExecutionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.minOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroRfqNotificationMessage EXCEPT !.accountTypeOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Rfq Matching Status Message: 76 bytes                                   *)
(***************************************************************************)

RfqMatchingStatusMessage ==
    [ msgSeqNum              : Sample(4),
      firmId                 : Sample(8),
      bookIn                 : Sample(8),
      bookOutTimeOptional    : Sample(8),
      oegInFromMeOptional    : Sample(8),
      oegOutToMemberOptional : Sample(8),
      quoteReqId             : Sample(8),
      potentialMatchingPx    : Sample(8),
      potentialMatchingQty   : Sample(8),
      symbolIndex            : Sample(4),
      emm                    : Sample(1),
      side                   : Sample(1),
      numberOfLps            : Sample(1),
      recipientType          : Sample(1) ]

EncodeRfqMatchingStatusMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.bookIn
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.quoteReqId
        \o message.potentialMatchingPx
        \o message.potentialMatchingQty
        \o message.symbolIndex
        \o message.emm
        \o message.side
        \o message.numberOfLps
        \o message.recipientType

DecodeRfqMatchingStatusMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET bookIn == ReadBytes(firmId.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET potentialMatchingPx == ReadBytes(quoteReqId.rest, 8) IN IF ~potentialMatchingPx.ok THEN Fail ELSE
    LET potentialMatchingQty == ReadBytes(potentialMatchingPx.rest, 8) IN IF ~potentialMatchingQty.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(potentialMatchingQty.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET side == ReadBytes(emm.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET numberOfLps == ReadBytes(side.rest, 1) IN IF ~numberOfLps.ok THEN Fail ELSE
    LET recipientType == ReadBytes(numberOfLps.rest, 1) IN IF ~recipientType.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         firmId                 |-> firmId.value,
         bookIn                 |-> bookIn.value,
         bookOutTimeOptional    |-> bookOutTimeOptional.value,
         oegInFromMeOptional    |-> oegInFromMeOptional.value,
         oegOutToMemberOptional |-> oegOutToMemberOptional.value,
         quoteReqId             |-> quoteReqId.value,
         potentialMatchingPx    |-> potentialMatchingPx.value,
         potentialMatchingQty   |-> potentialMatchingQty.value,
         symbolIndex            |-> symbolIndex.value,
         emm                    |-> emm.value,
         side                   |-> side.value,
         numberOfLps            |-> numberOfLps.value,
         recipientType          |-> recipientType.value ], recipientType.rest)

ZeroRfqMatchingStatusMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      firmId                 |-> [i \in 1 .. 8 |-> 0],
      bookIn                 |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional |-> [i \in 1 .. 8 |-> 0],
      quoteReqId             |-> [i \in 1 .. 8 |-> 0],
      potentialMatchingPx    |-> [i \in 1 .. 8 |-> 0],
      potentialMatchingQty   |-> [i \in 1 .. 8 |-> 0],
      symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      emm                    |-> [i \in 1 .. 1 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      numberOfLps            |-> [i \in 1 .. 1 |-> 0],
      recipientType          |-> [i \in 1 .. 1 |-> 0] ]

(* Rfq Matching Status Message at zero, then each field in turn at the values it is checked at *)
CheckedRfqMatchingStatusMessage ==
    { ZeroRfqMatchingStatusMessage }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.quoteReqId = one] : one \in Sample(8) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.potentialMatchingPx = one] : one \in Sample(8) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.potentialMatchingQty = one] : one \in Sample(8) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.numberOfLps = one] : one \in Sample(1) }
        \cup { [ZeroRfqMatchingStatusMessage EXCEPT !.recipientType = one] : one \in Sample(1) }

(***************************************************************************)
(* Rfqlp Matching Status Message: 66 bytes                                 *)
(***************************************************************************)

RfqlpMatchingStatusMessage ==
    [ msgSeqNum              : Sample(4),
      firmId                 : Sample(8),
      bookIn                 : Sample(8),
      bookOutTimeOptional    : Sample(8),
      oegInFromMeOptional    : Sample(8),
      oegOutToMemberOptional : Sample(8),
      quoteReqId             : Sample(8),
      potentialMatchingQty   : Sample(8),
      symbolIndex            : Sample(4),
      emm                    : Sample(1),
      side                   : Sample(1) ]

EncodeRfqlpMatchingStatusMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.bookIn
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.quoteReqId
        \o message.potentialMatchingQty
        \o message.symbolIndex
        \o message.emm
        \o message.side

DecodeRfqlpMatchingStatusMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET bookIn == ReadBytes(firmId.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET potentialMatchingQty == ReadBytes(quoteReqId.rest, 8) IN IF ~potentialMatchingQty.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(potentialMatchingQty.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET side == ReadBytes(emm.rest, 1) IN IF ~side.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         firmId                 |-> firmId.value,
         bookIn                 |-> bookIn.value,
         bookOutTimeOptional    |-> bookOutTimeOptional.value,
         oegInFromMeOptional    |-> oegInFromMeOptional.value,
         oegOutToMemberOptional |-> oegOutToMemberOptional.value,
         quoteReqId             |-> quoteReqId.value,
         potentialMatchingQty   |-> potentialMatchingQty.value,
         symbolIndex            |-> symbolIndex.value,
         emm                    |-> emm.value,
         side                   |-> side.value ], side.rest)

ZeroRfqlpMatchingStatusMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      firmId                 |-> [i \in 1 .. 8 |-> 0],
      bookIn                 |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional |-> [i \in 1 .. 8 |-> 0],
      quoteReqId             |-> [i \in 1 .. 8 |-> 0],
      potentialMatchingQty   |-> [i \in 1 .. 8 |-> 0],
      symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      emm                    |-> [i \in 1 .. 1 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0] ]

(* Rfqlp Matching Status Message at zero, then each field in turn at the values it is checked at *)
CheckedRfqlpMatchingStatusMessage ==
    { ZeroRfqlpMatchingStatusMessage }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.quoteReqId = one] : one \in Sample(8) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.potentialMatchingQty = one] : one \in Sample(8) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroRfqlpMatchingStatusMessage EXCEPT !.side = one] : one \in Sample(1) }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups5 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups5(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups5(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups5 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups5 ==
    { ZeroNotUsedGroups5 }
        \cup { [ZeroNotUsedGroups5 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups5 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* User Notification Message: 61 bytes                                     *)
(***************************************************************************)

UserNotificationMessage ==
    [ msgSeqNum                            : Sample(4),
      firmId                               : Sample(8),
      executionWithinFirmShortCodeOptional : Sample(4),
      clientIdentificationShortcode        : Sample(4),
      familyId                             : Sample(8),
      symbolIndexOptional                  : Sample(4),
      userStatus                           : Sample(1),
      logicalAccessIdOptional              : Sample(4),
      orderSizeLimit                       : Sample(8),
      orderAmountLimit                     : Sample(8),
      exposureSide                         : Sample(1),
      marketCondition                      : Sample(1),
      emmOptional                          : Sample(1),
      marketPlace                          : Sample(3),
      notUsedGroups                        : NotUsedGroups5 ]

EncodeUserNotificationMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.executionWithinFirmShortCodeOptional
        \o message.clientIdentificationShortcode
        \o message.familyId
        \o message.symbolIndexOptional
        \o message.userStatus
        \o message.logicalAccessIdOptional
        \o message.orderSizeLimit
        \o message.orderAmountLimit
        \o message.exposureSide
        \o message.marketCondition
        \o message.emmOptional
        \o message.marketPlace
        \o EncodeNotUsedGroups5(message.notUsedGroups)

DecodeUserNotificationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET executionWithinFirmShortCodeOptional == ReadBytes(firmId.rest, 4) IN IF ~executionWithinFirmShortCodeOptional.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCodeOptional.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET familyId == ReadBytes(clientIdentificationShortcode.rest, 8) IN IF ~familyId.ok THEN Fail ELSE
    LET symbolIndexOptional == ReadBytes(familyId.rest, 4) IN IF ~symbolIndexOptional.ok THEN Fail ELSE
    LET userStatus == ReadBytes(symbolIndexOptional.rest, 1) IN IF ~userStatus.ok THEN Fail ELSE
    LET logicalAccessIdOptional == ReadBytes(userStatus.rest, 4) IN IF ~logicalAccessIdOptional.ok THEN Fail ELSE
    LET orderSizeLimit == ReadBytes(logicalAccessIdOptional.rest, 8) IN IF ~orderSizeLimit.ok THEN Fail ELSE
    LET orderAmountLimit == ReadBytes(orderSizeLimit.rest, 8) IN IF ~orderAmountLimit.ok THEN Fail ELSE
    LET exposureSide == ReadBytes(orderAmountLimit.rest, 1) IN IF ~exposureSide.ok THEN Fail ELSE
    LET marketCondition == ReadBytes(exposureSide.rest, 1) IN IF ~marketCondition.ok THEN Fail ELSE
    LET emmOptional == ReadBytes(marketCondition.rest, 1) IN IF ~emmOptional.ok THEN Fail ELSE
    LET marketPlace == ReadBytes(emmOptional.rest, 3) IN IF ~marketPlace.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups5(marketPlace.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                            |-> msgSeqNum.value,
         firmId                               |-> firmId.value,
         executionWithinFirmShortCodeOptional |-> executionWithinFirmShortCodeOptional.value,
         clientIdentificationShortcode        |-> clientIdentificationShortcode.value,
         familyId                             |-> familyId.value,
         symbolIndexOptional                  |-> symbolIndexOptional.value,
         userStatus                           |-> userStatus.value,
         logicalAccessIdOptional              |-> logicalAccessIdOptional.value,
         orderSizeLimit                       |-> orderSizeLimit.value,
         orderAmountLimit                     |-> orderAmountLimit.value,
         exposureSide                         |-> exposureSide.value,
         marketCondition                      |-> marketCondition.value,
         emmOptional                          |-> emmOptional.value,
         marketPlace                          |-> marketPlace.value,
         notUsedGroups                        |-> notUsedGroups.value ], notUsedGroups.rest)

ZeroUserNotificationMessage ==
    [ msgSeqNum                            |-> [i \in 1 .. 4 |-> 0],
      firmId                               |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCodeOptional |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode        |-> [i \in 1 .. 4 |-> 0],
      familyId                             |-> [i \in 1 .. 8 |-> 0],
      symbolIndexOptional                  |-> [i \in 1 .. 4 |-> 0],
      userStatus                           |-> [i \in 1 .. 1 |-> 0],
      logicalAccessIdOptional              |-> [i \in 1 .. 4 |-> 0],
      orderSizeLimit                       |-> [i \in 1 .. 8 |-> 0],
      orderAmountLimit                     |-> [i \in 1 .. 8 |-> 0],
      exposureSide                         |-> [i \in 1 .. 1 |-> 0],
      marketCondition                      |-> [i \in 1 .. 1 |-> 0],
      emmOptional                          |-> [i \in 1 .. 1 |-> 0],
      marketPlace                          |-> [i \in 1 .. 3 |-> 0],
      notUsedGroups                        |-> ZeroNotUsedGroups5 ]

(* User Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedUserNotificationMessage ==
    { ZeroUserNotificationMessage }
        \cup { [ZeroUserNotificationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.executionWithinFirmShortCodeOptional = one] : one \in Sample(4) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.familyId = one] : one \in Sample(8) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.symbolIndexOptional = one] : one \in Sample(4) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.userStatus = one] : one \in Sample(1) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.logicalAccessIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.orderSizeLimit = one] : one \in Sample(8) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.orderAmountLimit = one] : one \in Sample(8) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.exposureSide = one] : one \in Sample(1) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.marketCondition = one] : one \in Sample(1) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.emmOptional = one] : one \in Sample(1) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.marketPlace = one] : one \in Sample(3) }
        \cup { [ZeroUserNotificationMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups5 }

(***************************************************************************)
(* Mm Sign In Message: 102 bytes                                           *)
(***************************************************************************)

MmSignInMessage ==
    [ clMsgSeqNum                  : Sample(4),
      firmId                       : Sample(8),
      sendingTime                  : Sample(8),
      logicalAccessId              : Sample(4),
      oePartitionId                : Sample(2),
      clientOrderId                : Sample(8),
      symbolIndex                  : Sample(4),
      emm                          : Sample(1),
      executionWithinFirmShortCode : Sample(4),
      clearingFirmId               : Sample(8),
      accountNumber                : Sample(12),
      technicalOrigin              : Sample(1),
      openClose                    : Sample(2),
      clearingInstruction          : Sample(2),
      freeText                     : Sample(18),
      longClientId                 : Sample(16) ]

EncodeMmSignInMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.logicalAccessId
        \o message.oePartitionId
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.executionWithinFirmShortCode
        \o message.clearingFirmId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstruction
        \o message.freeText
        \o message.longClientId

DecodeMmSignInMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET logicalAccessId == ReadBytes(sendingTime.rest, 4) IN IF ~logicalAccessId.ok THEN Fail ELSE
    LET oePartitionId == ReadBytes(logicalAccessId.rest, 2) IN IF ~oePartitionId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(oePartitionId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(emm.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clearingFirmId == ReadBytes(executionWithinFirmShortCode.rest, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(clearingFirmId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(openClose.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET freeText == ReadBytes(clearingInstruction.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET longClientId == ReadBytes(freeText.rest, 16) IN IF ~longClientId.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                  |-> clMsgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTime                  |-> sendingTime.value,
         logicalAccessId              |-> logicalAccessId.value,
         oePartitionId                |-> oePartitionId.value,
         clientOrderId                |-> clientOrderId.value,
         symbolIndex                  |-> symbolIndex.value,
         emm                          |-> emm.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         clearingFirmId               |-> clearingFirmId.value,
         accountNumber                |-> accountNumber.value,
         technicalOrigin              |-> technicalOrigin.value,
         openClose                    |-> openClose.value,
         clearingInstruction          |-> clearingInstruction.value,
         freeText                     |-> freeText.value,
         longClientId                 |-> longClientId.value ], longClientId.rest)

ZeroMmSignInMessage ==
    [ clMsgSeqNum                  |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTime                  |-> [i \in 1 .. 8 |-> 0],
      logicalAccessId              |-> [i \in 1 .. 4 |-> 0],
      oePartitionId                |-> [i \in 1 .. 2 |-> 0],
      clientOrderId                |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                  |-> [i \in 1 .. 4 |-> 0],
      emm                          |-> [i \in 1 .. 1 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      clearingFirmId               |-> [i \in 1 .. 8 |-> 0],
      accountNumber                |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin              |-> [i \in 1 .. 1 |-> 0],
      openClose                    |-> [i \in 1 .. 2 |-> 0],
      clearingInstruction          |-> [i \in 1 .. 2 |-> 0],
      freeText                     |-> [i \in 1 .. 18 |-> 0],
      longClientId                 |-> [i \in 1 .. 16 |-> 0] ]

(* Mm Sign In Message at zero, then each field in turn at the values it is checked at *)
CheckedMmSignInMessage ==
    { ZeroMmSignInMessage }
        \cup { [ZeroMmSignInMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMmSignInMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInMessage EXCEPT !.logicalAccessId = one] : one \in Sample(4) }
        \cup { [ZeroMmSignInMessage EXCEPT !.oePartitionId = one] : one \in Sample(2) }
        \cup { [ZeroMmSignInMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroMmSignInMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroMmSignInMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMmSignInMessage EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInMessage EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroMmSignInMessage EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroMmSignInMessage EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroMmSignInMessage EXCEPT !.clearingInstruction = one] : one \in Sample(2) }
        \cup { [ZeroMmSignInMessage EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroMmSignInMessage EXCEPT !.longClientId = one] : one \in Sample(16) }

(***************************************************************************)
(* Mm Sign In Ack Message: 150 bytes                                       *)
(***************************************************************************)

MmSignInAckMessage ==
    [ msgSeqNum                    : Sample(4),
      firmId                       : Sample(8),
      sendingTimeOptional          : Sample(8),
      oegInFromMember              : Sample(8),
      oegOutTimeToMe               : Sample(8),
      bookIn                       : Sample(8),
      bookOutTimeOptional          : Sample(8),
      oegInFromMeOptional          : Sample(8),
      oegOutToMemberOptional       : Sample(8),
      logicalAccessId              : Sample(4),
      oePartitionId                : Sample(2),
      clientOrderId                : Sample(8),
      symbolIndex                  : Sample(4),
      emm                          : Sample(1),
      executionWithinFirmShortCode : Sample(4),
      clearingFirmId               : Sample(8),
      accountNumber                : Sample(12),
      technicalOrigin              : Sample(1),
      openClose                    : Sample(2),
      clearingInstruction          : Sample(2),
      freeText                     : Sample(18),
      longClientId                 : Sample(16) ]

EncodeMmSignInAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookIn
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.logicalAccessId
        \o message.oePartitionId
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.executionWithinFirmShortCode
        \o message.clearingFirmId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstruction
        \o message.freeText
        \o message.longClientId

DecodeMmSignInAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmId.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookIn == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET logicalAccessId == ReadBytes(oegOutToMemberOptional.rest, 4) IN IF ~logicalAccessId.ok THEN Fail ELSE
    LET oePartitionId == ReadBytes(logicalAccessId.rest, 2) IN IF ~oePartitionId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(oePartitionId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(emm.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clearingFirmId == ReadBytes(executionWithinFirmShortCode.rest, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(clearingFirmId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(openClose.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET freeText == ReadBytes(clearingInstruction.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET longClientId == ReadBytes(freeText.rest, 16) IN IF ~longClientId.ok THEN Fail ELSE
    Ok([ msgSeqNum                    |-> msgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTimeOptional          |-> sendingTimeOptional.value,
         oegInFromMember              |-> oegInFromMember.value,
         oegOutTimeToMe               |-> oegOutTimeToMe.value,
         bookIn                       |-> bookIn.value,
         bookOutTimeOptional          |-> bookOutTimeOptional.value,
         oegInFromMeOptional          |-> oegInFromMeOptional.value,
         oegOutToMemberOptional       |-> oegOutToMemberOptional.value,
         logicalAccessId              |-> logicalAccessId.value,
         oePartitionId                |-> oePartitionId.value,
         clientOrderId                |-> clientOrderId.value,
         symbolIndex                  |-> symbolIndex.value,
         emm                          |-> emm.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         clearingFirmId               |-> clearingFirmId.value,
         accountNumber                |-> accountNumber.value,
         technicalOrigin              |-> technicalOrigin.value,
         openClose                    |-> openClose.value,
         clearingInstruction          |-> clearingInstruction.value,
         freeText                     |-> freeText.value,
         longClientId                 |-> longClientId.value ], longClientId.rest)

ZeroMmSignInAckMessage ==
    [ msgSeqNum                    |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember              |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe               |-> [i \in 1 .. 8 |-> 0],
      bookIn                       |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional       |-> [i \in 1 .. 8 |-> 0],
      logicalAccessId              |-> [i \in 1 .. 4 |-> 0],
      oePartitionId                |-> [i \in 1 .. 2 |-> 0],
      clientOrderId                |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                  |-> [i \in 1 .. 4 |-> 0],
      emm                          |-> [i \in 1 .. 1 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      clearingFirmId               |-> [i \in 1 .. 8 |-> 0],
      accountNumber                |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin              |-> [i \in 1 .. 1 |-> 0],
      openClose                    |-> [i \in 1 .. 2 |-> 0],
      clearingInstruction          |-> [i \in 1 .. 2 |-> 0],
      freeText                     |-> [i \in 1 .. 18 |-> 0],
      longClientId                 |-> [i \in 1 .. 16 |-> 0] ]

(* Mm Sign In Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedMmSignInAckMessage ==
    { ZeroMmSignInAckMessage }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.logicalAccessId = one] : one \in Sample(4) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.oePartitionId = one] : one \in Sample(2) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.clearingInstruction = one] : one \in Sample(2) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroMmSignInAckMessage EXCEPT !.longClientId = one] : one \in Sample(16) }

(***************************************************************************)
(* Instrument Synchronization Group: 5 bytes                               *)
(***************************************************************************)

InstrumentSynchronizationGroup ==
    [ symbolIndex : Sample(4),
      emm         : Sample(1) ]

EncodeInstrumentSynchronizationGroup(message) ==
    message.symbolIndex
        \o message.emm

DecodeInstrumentSynchronizationGroup(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    Ok([ symbolIndex |-> symbolIndex.value,
         emm         |-> emm.value ], emm.rest)

ZeroInstrumentSynchronizationGroup ==
    [ symbolIndex |-> [i \in 1 .. 4 |-> 0],
      emm         |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument Synchronization Group at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentSynchronizationGroup ==
    { ZeroInstrumentSynchronizationGroup }
        \cup { [ZeroInstrumentSynchronizationGroup EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentSynchronizationGroup EXCEPT !.emm = one] : one \in Sample(1) }

(* A run of Instrument Synchronization Group, written one after another *)
RECURSIVE EncodeInstrumentSynchronizationGroupList(_)
EncodeInstrumentSynchronizationGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstrumentSynchronizationGroup(Head(messages)) \o EncodeInstrumentSynchronizationGroupList(Tail(messages))

(* As many Instrument Synchronization Group as the field that counts them says *)
RECURSIVE ReadInstrumentSynchronizationGroupList(_, _)
ReadInstrumentSynchronizationGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstrumentSynchronizationGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstrumentSynchronizationGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Instrument Synchronization Group of each kind, for the lists that carry them *)
OneInstrumentSynchronizationGroup == { ZeroInstrumentSynchronizationGroup }

(***************************************************************************)
(* Instrument Synchronization Groups                                       *)
(***************************************************************************)

InstrumentSynchronizationGroups ==
    [ blockLengthShort               : Sample(1),
      instrumentSynchronizationGroup : SampleLists(OneInstrumentSynchronizationGroup) ]

EncodeInstrumentSynchronizationGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.instrumentSynchronizationGroup), 1)
        \o EncodeInstrumentSynchronizationGroupList(message.instrumentSynchronizationGroup)

DecodeInstrumentSynchronizationGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instrumentSynchronizationGroup == ReadInstrumentSynchronizationGroupList(numInGroup.rest, numInGroup.value) IN IF ~instrumentSynchronizationGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort               |-> blockLengthShort.value,
         instrumentSynchronizationGroup |-> instrumentSynchronizationGroup.value ], instrumentSynchronizationGroup.rest)

ZeroInstrumentSynchronizationGroups ==
    [ blockLengthShort               |-> [i \in 1 .. 1 |-> 0],
      instrumentSynchronizationGroup |-> << >> ]

(* Instrument Synchronization Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentSynchronizationGroups ==
    { ZeroInstrumentSynchronizationGroups }
        \cup { [ZeroInstrumentSynchronizationGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentSynchronizationGroups EXCEPT !.instrumentSynchronizationGroup = one] : one \in SampleLists(OneInstrumentSynchronizationGroup) }

(***************************************************************************)
(* Instrument Synchronization List Message                                 *)
(***************************************************************************)

InstrumentSynchronizationListMessage ==
    [ msgSeqNum                       : Sample(4),
      oegOutToMemberOptional          : Sample(8),
      resynchronizationId             : Sample(2),
      instrumentSynchronizationGroups : InstrumentSynchronizationGroups ]

EncodeInstrumentSynchronizationListMessage(message) ==
    message.msgSeqNum
        \o message.oegOutToMemberOptional
        \o message.resynchronizationId
        \o EncodeInstrumentSynchronizationGroups(message.instrumentSynchronizationGroups)

DecodeInstrumentSynchronizationListMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(msgSeqNum.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET resynchronizationId == ReadBytes(oegOutToMemberOptional.rest, 2) IN IF ~resynchronizationId.ok THEN Fail ELSE
    LET instrumentSynchronizationGroups == DecodeInstrumentSynchronizationGroups(resynchronizationId.rest) IN IF ~instrumentSynchronizationGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                       |-> msgSeqNum.value,
         oegOutToMemberOptional          |-> oegOutToMemberOptional.value,
         resynchronizationId             |-> resynchronizationId.value,
         instrumentSynchronizationGroups |-> instrumentSynchronizationGroups.value ], instrumentSynchronizationGroups.rest)

ZeroInstrumentSynchronizationListMessage ==
    [ msgSeqNum                       |-> [i \in 1 .. 4 |-> 0],
      oegOutToMemberOptional          |-> [i \in 1 .. 8 |-> 0],
      resynchronizationId             |-> [i \in 1 .. 2 |-> 0],
      instrumentSynchronizationGroups |-> ZeroInstrumentSynchronizationGroups ]

(* Instrument Synchronization List Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentSynchronizationListMessage ==
    { ZeroInstrumentSynchronizationListMessage }
        \cup { [ZeroInstrumentSynchronizationListMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentSynchronizationListMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentSynchronizationListMessage EXCEPT !.resynchronizationId = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentSynchronizationListMessage EXCEPT !.instrumentSynchronizationGroups = one] : one \in CheckedInstrumentSynchronizationGroups }

(***************************************************************************)
(* Synchronization Time Message: 22 bytes                                  *)
(***************************************************************************)

SynchronizationTimeMessage ==
    [ msgSeqNum              : Sample(4),
      oegOutToMemberOptional : Sample(8),
      resynchronizationId    : Sample(2),
      lastBookInTime         : Sample(8) ]

EncodeSynchronizationTimeMessage(message) ==
    message.msgSeqNum
        \o message.oegOutToMemberOptional
        \o message.resynchronizationId
        \o message.lastBookInTime

DecodeSynchronizationTimeMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(msgSeqNum.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET resynchronizationId == ReadBytes(oegOutToMemberOptional.rest, 2) IN IF ~resynchronizationId.ok THEN Fail ELSE
    LET lastBookInTime == ReadBytes(resynchronizationId.rest, 8) IN IF ~lastBookInTime.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         oegOutToMemberOptional |-> oegOutToMemberOptional.value,
         resynchronizationId    |-> resynchronizationId.value,
         lastBookInTime         |-> lastBookInTime.value ], lastBookInTime.rest)

ZeroSynchronizationTimeMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      oegOutToMemberOptional |-> [i \in 1 .. 8 |-> 0],
      resynchronizationId    |-> [i \in 1 .. 2 |-> 0],
      lastBookInTime         |-> [i \in 1 .. 8 |-> 0] ]

(* Synchronization Time Message at zero, then each field in turn at the values it is checked at *)
CheckedSynchronizationTimeMessage ==
    { ZeroSynchronizationTimeMessage }
        \cup { [ZeroSynchronizationTimeMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroSynchronizationTimeMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroSynchronizationTimeMessage EXCEPT !.resynchronizationId = one] : one \in Sample(2) }
        \cup { [ZeroSynchronizationTimeMessage EXCEPT !.lastBookInTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Strategy Legs Group: 35 bytes                                           *)
(***************************************************************************)

StrategyLegsGroup ==
    [ legSymbolIndex     : Sample(4),
      legRatio           : Sample(4),
      legSecurityType    : Sample(1),
      legPutOrCall       : Sample(1),
      legPriceOptional   : Sample(8),
      legStrikePrice     : Sample(8),
      legLastTradingDate : Sample(8),
      legSide            : Sample(1) ]

EncodeStrategyLegsGroup(message) ==
    message.legSymbolIndex
        \o message.legRatio
        \o message.legSecurityType
        \o message.legPutOrCall
        \o message.legPriceOptional
        \o message.legStrikePrice
        \o message.legLastTradingDate
        \o message.legSide

DecodeStrategyLegsGroup(bytes) ==
    LET legSymbolIndex == ReadBytes(bytes, 4) IN IF ~legSymbolIndex.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legSymbolIndex.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legRatio.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legPutOrCall == ReadBytes(legSecurityType.rest, 1) IN IF ~legPutOrCall.ok THEN Fail ELSE
    LET legPriceOptional == ReadBytes(legPutOrCall.rest, 8) IN IF ~legPriceOptional.ok THEN Fail ELSE
    LET legStrikePrice == ReadBytes(legPriceOptional.rest, 8) IN IF ~legStrikePrice.ok THEN Fail ELSE
    LET legLastTradingDate == ReadBytes(legStrikePrice.rest, 8) IN IF ~legLastTradingDate.ok THEN Fail ELSE
    LET legSide == ReadBytes(legLastTradingDate.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    Ok([ legSymbolIndex     |-> legSymbolIndex.value,
         legRatio           |-> legRatio.value,
         legSecurityType    |-> legSecurityType.value,
         legPutOrCall       |-> legPutOrCall.value,
         legPriceOptional   |-> legPriceOptional.value,
         legStrikePrice     |-> legStrikePrice.value,
         legLastTradingDate |-> legLastTradingDate.value,
         legSide            |-> legSide.value ], legSide.rest)

ZeroStrategyLegsGroup ==
    [ legSymbolIndex     |-> [i \in 1 .. 4 |-> 0],
      legRatio           |-> [i \in 1 .. 4 |-> 0],
      legSecurityType    |-> [i \in 1 .. 1 |-> 0],
      legPutOrCall       |-> [i \in 1 .. 1 |-> 0],
      legPriceOptional   |-> [i \in 1 .. 8 |-> 0],
      legStrikePrice     |-> [i \in 1 .. 8 |-> 0],
      legLastTradingDate |-> [i \in 1 .. 8 |-> 0],
      legSide            |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedStrategyLegsGroup ==
    { ZeroStrategyLegsGroup }
        \cup { [ZeroStrategyLegsGroup EXCEPT !.legSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLegsGroup EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroStrategyLegsGroup EXCEPT !.legSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroStrategyLegsGroup EXCEPT !.legPutOrCall = one] : one \in Sample(1) }
        \cup { [ZeroStrategyLegsGroup EXCEPT !.legPriceOptional = one] : one \in Sample(8) }
        \cup { [ZeroStrategyLegsGroup EXCEPT !.legStrikePrice = one] : one \in Sample(8) }
        \cup { [ZeroStrategyLegsGroup EXCEPT !.legLastTradingDate = one] : one \in Sample(8) }
        \cup { [ZeroStrategyLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }

(* A run of Strategy Legs Group, written one after another *)
RECURSIVE EncodeStrategyLegsGroupList(_)
EncodeStrategyLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStrategyLegsGroup(Head(messages)) \o EncodeStrategyLegsGroupList(Tail(messages))

(* As many Strategy Legs Group as the field that counts them says *)
RECURSIVE ReadStrategyLegsGroupList(_, _)
ReadStrategyLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStrategyLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStrategyLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Strategy Legs Group of each kind, for the lists that carry them *)
OneStrategyLegsGroup == { ZeroStrategyLegsGroup }

(***************************************************************************)
(* Strategy Legs Groups                                                    *)
(***************************************************************************)

StrategyLegsGroups ==
    [ blockLengthShort  : Sample(1),
      strategyLegsGroup : SampleLists(OneStrategyLegsGroup) ]

EncodeStrategyLegsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.strategyLegsGroup), 1)
        \o EncodeStrategyLegsGroupList(message.strategyLegsGroup)

DecodeStrategyLegsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET strategyLegsGroup == ReadStrategyLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~strategyLegsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort  |-> blockLengthShort.value,
         strategyLegsGroup |-> strategyLegsGroup.value ], strategyLegsGroup.rest)

ZeroStrategyLegsGroups ==
    [ blockLengthShort  |-> [i \in 1 .. 1 |-> 0],
      strategyLegsGroup |-> << >> ]

(* Strategy Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedStrategyLegsGroups ==
    { ZeroStrategyLegsGroups }
        \cup { [ZeroStrategyLegsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroStrategyLegsGroups EXCEPT !.strategyLegsGroup = one] : one \in SampleLists(OneStrategyLegsGroup) }

(***************************************************************************)
(* Security Definition Request Message                                     *)
(***************************************************************************)

SecurityDefinitionRequestMessage ==
    [ clMsgSeqNum         : Sample(4),
      firmId              : Sample(8),
      sendingTime         : Sample(8),
      securityReqId       : Sample(8),
      contractSymbolIndex : Sample(4),
      strategyCode        : Sample(1),
      strategyLegsGroups  : StrategyLegsGroups ]

EncodeSecurityDefinitionRequestMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.securityReqId
        \o message.contractSymbolIndex
        \o message.strategyCode
        \o EncodeStrategyLegsGroups(message.strategyLegsGroups)

DecodeSecurityDefinitionRequestMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET securityReqId == ReadBytes(sendingTime.rest, 8) IN IF ~securityReqId.ok THEN Fail ELSE
    LET contractSymbolIndex == ReadBytes(securityReqId.rest, 4) IN IF ~contractSymbolIndex.ok THEN Fail ELSE
    LET strategyCode == ReadBytes(contractSymbolIndex.rest, 1) IN IF ~strategyCode.ok THEN Fail ELSE
    LET strategyLegsGroups == DecodeStrategyLegsGroups(strategyCode.rest) IN IF ~strategyLegsGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum         |-> clMsgSeqNum.value,
         firmId              |-> firmId.value,
         sendingTime         |-> sendingTime.value,
         securityReqId       |-> securityReqId.value,
         contractSymbolIndex |-> contractSymbolIndex.value,
         strategyCode        |-> strategyCode.value,
         strategyLegsGroups  |-> strategyLegsGroups.value ], strategyLegsGroups.rest)

ZeroSecurityDefinitionRequestMessage ==
    [ clMsgSeqNum         |-> [i \in 1 .. 4 |-> 0],
      firmId              |-> [i \in 1 .. 8 |-> 0],
      sendingTime         |-> [i \in 1 .. 8 |-> 0],
      securityReqId       |-> [i \in 1 .. 8 |-> 0],
      contractSymbolIndex |-> [i \in 1 .. 4 |-> 0],
      strategyCode        |-> [i \in 1 .. 1 |-> 0],
      strategyLegsGroups  |-> ZeroStrategyLegsGroups ]

(* Security Definition Request Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionRequestMessage ==
    { ZeroSecurityDefinitionRequestMessage }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.securityReqId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.contractSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.strategyCode = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionRequestMessage EXCEPT !.strategyLegsGroups = one] : one \in CheckedStrategyLegsGroups }

(***************************************************************************)
(* Security Definition Ack Message: 80 bytes                               *)
(***************************************************************************)

SecurityDefinitionAckMessage ==
    [ msgSeqNum              : Sample(4),
      firmId                 : Sample(8),
      sendingTimeOptional    : Sample(8),
      oegInFromMember        : Sample(8),
      oegOutTimeToMe         : Sample(8),
      bookInOptional         : Sample(8),
      bookOutTimeOptional    : Sample(8),
      oegInFromMeOptional    : Sample(8),
      oegOutToMemberOptional : Sample(8),
      securityReqId          : Sample(8),
      symbolIndex            : Sample(4) ]

EncodeSecurityDefinitionAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookInOptional
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.securityReqId
        \o message.symbolIndex

DecodeSecurityDefinitionAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmId.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookInOptional == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookInOptional.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookInOptional.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET securityReqId == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~securityReqId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(securityReqId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         firmId                 |-> firmId.value,
         sendingTimeOptional    |-> sendingTimeOptional.value,
         oegInFromMember        |-> oegInFromMember.value,
         oegOutTimeToMe         |-> oegOutTimeToMe.value,
         bookInOptional         |-> bookInOptional.value,
         bookOutTimeOptional    |-> bookOutTimeOptional.value,
         oegInFromMeOptional    |-> oegInFromMeOptional.value,
         oegOutToMemberOptional |-> oegOutToMemberOptional.value,
         securityReqId          |-> securityReqId.value,
         symbolIndex            |-> symbolIndex.value ], symbolIndex.rest)

ZeroSecurityDefinitionAckMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      firmId                 |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember        |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe         |-> [i \in 1 .. 8 |-> 0],
      bookInOptional         |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional |-> [i \in 1 .. 8 |-> 0],
      securityReqId          |-> [i \in 1 .. 8 |-> 0],
      symbolIndex            |-> [i \in 1 .. 4 |-> 0] ]

(* Security Definition Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionAckMessage ==
    { ZeroSecurityDefinitionAckMessage }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.bookInOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.securityReqId = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionAckMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }

(***************************************************************************)
(* Mmp Request Group: 10 bytes                                             *)
(***************************************************************************)

MmpRequestGroup ==
    [ protectionType      : Sample(1),
      protectionThreshold : Sample(8),
      breachAction        : Sample(1) ]

EncodeMmpRequestGroup(message) ==
    message.protectionType
        \o message.protectionThreshold
        \o message.breachAction

DecodeMmpRequestGroup(bytes) ==
    LET protectionType == ReadBytes(bytes, 1) IN IF ~protectionType.ok THEN Fail ELSE
    LET protectionThreshold == ReadBytes(protectionType.rest, 8) IN IF ~protectionThreshold.ok THEN Fail ELSE
    LET breachAction == ReadBytes(protectionThreshold.rest, 1) IN IF ~breachAction.ok THEN Fail ELSE
    Ok([ protectionType      |-> protectionType.value,
         protectionThreshold |-> protectionThreshold.value,
         breachAction        |-> breachAction.value ], breachAction.rest)

ZeroMmpRequestGroup ==
    [ protectionType      |-> [i \in 1 .. 1 |-> 0],
      protectionThreshold |-> [i \in 1 .. 8 |-> 0],
      breachAction        |-> [i \in 1 .. 1 |-> 0] ]

(* Mmp Request Group at zero, then each field in turn at the values it is checked at *)
CheckedMmpRequestGroup ==
    { ZeroMmpRequestGroup }
        \cup { [ZeroMmpRequestGroup EXCEPT !.protectionType = one] : one \in Sample(1) }
        \cup { [ZeroMmpRequestGroup EXCEPT !.protectionThreshold = one] : one \in Sample(8) }
        \cup { [ZeroMmpRequestGroup EXCEPT !.breachAction = one] : one \in Sample(1) }

(* A run of Mmp Request Group, written one after another *)
RECURSIVE EncodeMmpRequestGroupList(_)
EncodeMmpRequestGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMmpRequestGroup(Head(messages)) \o EncodeMmpRequestGroupList(Tail(messages))

(* As many Mmp Request Group as the field that counts them says *)
RECURSIVE ReadMmpRequestGroupList(_, _)
ReadMmpRequestGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMmpRequestGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMmpRequestGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mmp Request Group of each kind, for the lists that carry them *)
OneMmpRequestGroup == { ZeroMmpRequestGroup }

(***************************************************************************)
(* Mmp Request Groups                                                      *)
(***************************************************************************)

MmpRequestGroups ==
    [ blockLengthShort : Sample(1),
      mmpRequestGroup  : SampleLists(OneMmpRequestGroup) ]

EncodeMmpRequestGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mmpRequestGroup), 1)
        \o EncodeMmpRequestGroupList(message.mmpRequestGroup)

DecodeMmpRequestGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mmpRequestGroup == ReadMmpRequestGroupList(numInGroup.rest, numInGroup.value) IN IF ~mmpRequestGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         mmpRequestGroup  |-> mmpRequestGroup.value ], mmpRequestGroup.rest)

ZeroMmpRequestGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      mmpRequestGroup  |-> << >> ]

(* Mmp Request Groups at zero, then each field in turn at the values it is checked at *)
CheckedMmpRequestGroups ==
    { ZeroMmpRequestGroups }
        \cup { [ZeroMmpRequestGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMmpRequestGroups EXCEPT !.mmpRequestGroup = one] : one \in SampleLists(OneMmpRequestGroup) }

(***************************************************************************)
(* Mm Protection Request Message                                           *)
(***************************************************************************)

MmProtectionRequestMessage ==
    [ clMsgSeqNum                  : Sample(4),
      firmId                       : Sample(8),
      sendingTime                  : Sample(8),
      clientOrderId                : Sample(8),
      executionWithinFirmShortCode : Sample(4),
      symbolIndex                  : Sample(4),
      emm                          : Sample(1),
      requestType                  : Sample(1),
      mmpRequestGroups             : MmpRequestGroups ]

EncodeMmProtectionRequestMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.executionWithinFirmShortCode
        \o message.symbolIndex
        \o message.emm
        \o message.requestType
        \o EncodeMmpRequestGroups(message.mmpRequestGroups)

DecodeMmProtectionRequestMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(clientOrderId.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET requestType == ReadBytes(emm.rest, 1) IN IF ~requestType.ok THEN Fail ELSE
    LET mmpRequestGroups == DecodeMmpRequestGroups(requestType.rest) IN IF ~mmpRequestGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                  |-> clMsgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTime                  |-> sendingTime.value,
         clientOrderId                |-> clientOrderId.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         symbolIndex                  |-> symbolIndex.value,
         emm                          |-> emm.value,
         requestType                  |-> requestType.value,
         mmpRequestGroups             |-> mmpRequestGroups.value ], mmpRequestGroups.rest)

ZeroMmProtectionRequestMessage ==
    [ clMsgSeqNum                  |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTime                  |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      symbolIndex                  |-> [i \in 1 .. 4 |-> 0],
      emm                          |-> [i \in 1 .. 1 |-> 0],
      requestType                  |-> [i \in 1 .. 1 |-> 0],
      mmpRequestGroups             |-> ZeroMmpRequestGroups ]

(* Mm Protection Request Message at zero, then each field in turn at the values it is checked at *)
CheckedMmProtectionRequestMessage ==
    { ZeroMmProtectionRequestMessage }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.requestType = one] : one \in Sample(1) }
        \cup { [ZeroMmProtectionRequestMessage EXCEPT !.mmpRequestGroups = one] : one \in CheckedMmpRequestGroups }

(***************************************************************************)
(* Mmp Ack Group: 19 bytes                                                 *)
(***************************************************************************)

MmpAckGroup ==
    [ protectionTypeOptional : Sample(1),
      protectionThreshold    : Sample(8),
      breachAction           : Sample(1),
      currentMmpPosition     : Sample(8),
      breachStatus           : Sample(1) ]

EncodeMmpAckGroup(message) ==
    message.protectionTypeOptional
        \o message.protectionThreshold
        \o message.breachAction
        \o message.currentMmpPosition
        \o message.breachStatus

DecodeMmpAckGroup(bytes) ==
    LET protectionTypeOptional == ReadBytes(bytes, 1) IN IF ~protectionTypeOptional.ok THEN Fail ELSE
    LET protectionThreshold == ReadBytes(protectionTypeOptional.rest, 8) IN IF ~protectionThreshold.ok THEN Fail ELSE
    LET breachAction == ReadBytes(protectionThreshold.rest, 1) IN IF ~breachAction.ok THEN Fail ELSE
    LET currentMmpPosition == ReadBytes(breachAction.rest, 8) IN IF ~currentMmpPosition.ok THEN Fail ELSE
    LET breachStatus == ReadBytes(currentMmpPosition.rest, 1) IN IF ~breachStatus.ok THEN Fail ELSE
    Ok([ protectionTypeOptional |-> protectionTypeOptional.value,
         protectionThreshold    |-> protectionThreshold.value,
         breachAction           |-> breachAction.value,
         currentMmpPosition     |-> currentMmpPosition.value,
         breachStatus           |-> breachStatus.value ], breachStatus.rest)

ZeroMmpAckGroup ==
    [ protectionTypeOptional |-> [i \in 1 .. 1 |-> 0],
      protectionThreshold    |-> [i \in 1 .. 8 |-> 0],
      breachAction           |-> [i \in 1 .. 1 |-> 0],
      currentMmpPosition     |-> [i \in 1 .. 8 |-> 0],
      breachStatus           |-> [i \in 1 .. 1 |-> 0] ]

(* Mmp Ack Group at zero, then each field in turn at the values it is checked at *)
CheckedMmpAckGroup ==
    { ZeroMmpAckGroup }
        \cup { [ZeroMmpAckGroup EXCEPT !.protectionTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroMmpAckGroup EXCEPT !.protectionThreshold = one] : one \in Sample(8) }
        \cup { [ZeroMmpAckGroup EXCEPT !.breachAction = one] : one \in Sample(1) }
        \cup { [ZeroMmpAckGroup EXCEPT !.currentMmpPosition = one] : one \in Sample(8) }
        \cup { [ZeroMmpAckGroup EXCEPT !.breachStatus = one] : one \in Sample(1) }

(* A run of Mmp Ack Group, written one after another *)
RECURSIVE EncodeMmpAckGroupList(_)
EncodeMmpAckGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMmpAckGroup(Head(messages)) \o EncodeMmpAckGroupList(Tail(messages))

(* As many Mmp Ack Group as the field that counts them says *)
RECURSIVE ReadMmpAckGroupList(_, _)
ReadMmpAckGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMmpAckGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMmpAckGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mmp Ack Group of each kind, for the lists that carry them *)
OneMmpAckGroup == { ZeroMmpAckGroup }

(***************************************************************************)
(* Mmp Ack Groups                                                          *)
(***************************************************************************)

MmpAckGroups ==
    [ blockLengthShort : Sample(1),
      mmpAckGroup      : SampleLists(OneMmpAckGroup) ]

EncodeMmpAckGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mmpAckGroup), 1)
        \o EncodeMmpAckGroupList(message.mmpAckGroup)

DecodeMmpAckGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mmpAckGroup == ReadMmpAckGroupList(numInGroup.rest, numInGroup.value) IN IF ~mmpAckGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         mmpAckGroup      |-> mmpAckGroup.value ], mmpAckGroup.rest)

ZeroMmpAckGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      mmpAckGroup      |-> << >> ]

(* Mmp Ack Groups at zero, then each field in turn at the values it is checked at *)
CheckedMmpAckGroups ==
    { ZeroMmpAckGroups }
        \cup { [ZeroMmpAckGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMmpAckGroups EXCEPT !.mmpAckGroup = one] : one \in SampleLists(OneMmpAckGroup) }

(***************************************************************************)
(* Mm Protection Ack Message                                               *)
(***************************************************************************)

MmProtectionAckMessage ==
    [ msgSeqNum                    : Sample(4),
      firmId                       : Sample(8),
      sendingTimeOptional          : Sample(8),
      oegInFromMember              : Sample(8),
      oegOutTimeToMe               : Sample(8),
      bookInOptional               : Sample(8),
      bookOutTimeOptional          : Sample(8),
      oegInFromMeOptional          : Sample(8),
      oegOutToMemberOptional       : Sample(8),
      clientOrderIdOptional        : Sample(8),
      executionWithinFirmShortCode : Sample(4),
      symbolIndex                  : Sample(4),
      emm                          : Sample(1),
      mmpExecutionType             : Sample(1),
      mmpAckGroups                 : MmpAckGroups ]

EncodeMmProtectionAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookInOptional
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.clientOrderIdOptional
        \o message.executionWithinFirmShortCode
        \o message.symbolIndex
        \o message.emm
        \o message.mmpExecutionType
        \o EncodeMmpAckGroups(message.mmpAckGroups)

DecodeMmProtectionAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmId.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookInOptional == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookInOptional.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookInOptional.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET clientOrderIdOptional == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~clientOrderIdOptional.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(clientOrderIdOptional.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET mmpExecutionType == ReadBytes(emm.rest, 1) IN IF ~mmpExecutionType.ok THEN Fail ELSE
    LET mmpAckGroups == DecodeMmpAckGroups(mmpExecutionType.rest) IN IF ~mmpAckGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                    |-> msgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTimeOptional          |-> sendingTimeOptional.value,
         oegInFromMember              |-> oegInFromMember.value,
         oegOutTimeToMe               |-> oegOutTimeToMe.value,
         bookInOptional               |-> bookInOptional.value,
         bookOutTimeOptional          |-> bookOutTimeOptional.value,
         oegInFromMeOptional          |-> oegInFromMeOptional.value,
         oegOutToMemberOptional       |-> oegOutToMemberOptional.value,
         clientOrderIdOptional        |-> clientOrderIdOptional.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         symbolIndex                  |-> symbolIndex.value,
         emm                          |-> emm.value,
         mmpExecutionType             |-> mmpExecutionType.value,
         mmpAckGroups                 |-> mmpAckGroups.value ], mmpAckGroups.rest)

ZeroMmProtectionAckMessage ==
    [ msgSeqNum                    |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember              |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe               |-> [i \in 1 .. 8 |-> 0],
      bookInOptional               |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional       |-> [i \in 1 .. 8 |-> 0],
      clientOrderIdOptional        |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      symbolIndex                  |-> [i \in 1 .. 4 |-> 0],
      emm                          |-> [i \in 1 .. 1 |-> 0],
      mmpExecutionType             |-> [i \in 1 .. 1 |-> 0],
      mmpAckGroups                 |-> ZeroMmpAckGroups ]

(* Mm Protection Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedMmProtectionAckMessage ==
    { ZeroMmProtectionAckMessage }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.bookInOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.clientOrderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.mmpExecutionType = one] : one \in Sample(1) }
        \cup { [ZeroMmProtectionAckMessage EXCEPT !.mmpAckGroups = one] : one \in CheckedMmpAckGroups }

(***************************************************************************)
(* Wholesale Legs Group: 51 bytes                                          *)
(***************************************************************************)

WholesaleLegsGroup ==
    [ legSymbolIndex     : Sample(4),
      legPrice           : Sample(8),
      bidQuantity        : Sample(8),
      offerQuantity      : Sample(8),
      legSideOptional    : Sample(1),
      legStrikePrice     : Sample(8),
      legRatioOptional   : Sample(4),
      legPutOrCall       : Sample(1),
      legSecurityType    : Sample(1),
      legLastTradingDate : Sample(8) ]

EncodeWholesaleLegsGroup(message) ==
    message.legSymbolIndex
        \o message.legPrice
        \o message.bidQuantity
        \o message.offerQuantity
        \o message.legSideOptional
        \o message.legStrikePrice
        \o message.legRatioOptional
        \o message.legPutOrCall
        \o message.legSecurityType
        \o message.legLastTradingDate

DecodeWholesaleLegsGroup(bytes) ==
    LET legSymbolIndex == ReadBytes(bytes, 4) IN IF ~legSymbolIndex.ok THEN Fail ELSE
    LET legPrice == ReadBytes(legSymbolIndex.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET bidQuantity == ReadBytes(legPrice.rest, 8) IN IF ~bidQuantity.ok THEN Fail ELSE
    LET offerQuantity == ReadBytes(bidQuantity.rest, 8) IN IF ~offerQuantity.ok THEN Fail ELSE
    LET legSideOptional == ReadBytes(offerQuantity.rest, 1) IN IF ~legSideOptional.ok THEN Fail ELSE
    LET legStrikePrice == ReadBytes(legSideOptional.rest, 8) IN IF ~legStrikePrice.ok THEN Fail ELSE
    LET legRatioOptional == ReadBytes(legStrikePrice.rest, 4) IN IF ~legRatioOptional.ok THEN Fail ELSE
    LET legPutOrCall == ReadBytes(legRatioOptional.rest, 1) IN IF ~legPutOrCall.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legPutOrCall.rest, 1) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legLastTradingDate == ReadBytes(legSecurityType.rest, 8) IN IF ~legLastTradingDate.ok THEN Fail ELSE
    Ok([ legSymbolIndex     |-> legSymbolIndex.value,
         legPrice           |-> legPrice.value,
         bidQuantity        |-> bidQuantity.value,
         offerQuantity      |-> offerQuantity.value,
         legSideOptional    |-> legSideOptional.value,
         legStrikePrice     |-> legStrikePrice.value,
         legRatioOptional   |-> legRatioOptional.value,
         legPutOrCall       |-> legPutOrCall.value,
         legSecurityType    |-> legSecurityType.value,
         legLastTradingDate |-> legLastTradingDate.value ], legLastTradingDate.rest)

ZeroWholesaleLegsGroup ==
    [ legSymbolIndex     |-> [i \in 1 .. 4 |-> 0],
      legPrice           |-> [i \in 1 .. 8 |-> 0],
      bidQuantity        |-> [i \in 1 .. 8 |-> 0],
      offerQuantity      |-> [i \in 1 .. 8 |-> 0],
      legSideOptional    |-> [i \in 1 .. 1 |-> 0],
      legStrikePrice     |-> [i \in 1 .. 8 |-> 0],
      legRatioOptional   |-> [i \in 1 .. 4 |-> 0],
      legPutOrCall       |-> [i \in 1 .. 1 |-> 0],
      legSecurityType    |-> [i \in 1 .. 1 |-> 0],
      legLastTradingDate |-> [i \in 1 .. 8 |-> 0] ]

(* Wholesale Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleLegsGroup ==
    { ZeroWholesaleLegsGroup }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.legSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.bidQuantity = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.offerQuantity = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.legSideOptional = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.legStrikePrice = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.legRatioOptional = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.legPutOrCall = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.legSecurityType = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleLegsGroup EXCEPT !.legLastTradingDate = one] : one \in Sample(8) }

(* A run of Wholesale Legs Group, written one after another *)
RECURSIVE EncodeWholesaleLegsGroupList(_)
EncodeWholesaleLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeWholesaleLegsGroup(Head(messages)) \o EncodeWholesaleLegsGroupList(Tail(messages))

(* As many Wholesale Legs Group as the field that counts them says *)
RECURSIVE ReadWholesaleLegsGroupList(_, _)
ReadWholesaleLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeWholesaleLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadWholesaleLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Wholesale Legs Group of each kind, for the lists that carry them *)
OneWholesaleLegsGroup == { ZeroWholesaleLegsGroup }

(***************************************************************************)
(* Wholesale Legs Groups                                                   *)
(***************************************************************************)

WholesaleLegsGroups ==
    [ blockLengthShort   : Sample(1),
      wholesaleLegsGroup : SampleLists(OneWholesaleLegsGroup) ]

EncodeWholesaleLegsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.wholesaleLegsGroup), 1)
        \o EncodeWholesaleLegsGroupList(message.wholesaleLegsGroup)

DecodeWholesaleLegsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET wholesaleLegsGroup == ReadWholesaleLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~wholesaleLegsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort   |-> blockLengthShort.value,
         wholesaleLegsGroup |-> wholesaleLegsGroup.value ], wholesaleLegsGroup.rest)

ZeroWholesaleLegsGroups ==
    [ blockLengthShort   |-> [i \in 1 .. 1 |-> 0],
      wholesaleLegsGroup |-> << >> ]

(* Wholesale Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleLegsGroups ==
    { ZeroWholesaleLegsGroups }
        \cup { [ZeroWholesaleLegsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleLegsGroups EXCEPT !.wholesaleLegsGroup = one] : one \in SampleLists(OneWholesaleLegsGroup) }

(***************************************************************************)
(* Wholesale Client Group: 80 bytes                                        *)
(***************************************************************************)

WholesaleClientGroup ==
    [ symbolIndex                      : Sample(4),
      side                             : Sample(1),
      accountType                      : Sample(1),
      clearingFirmId                   : Sample(8),
      longClientId                     : Sample(16),
      accountNumber                    : Sample(12),
      technicalOrigin                  : Sample(1),
      openClose                        : Sample(2),
      clearingInstruction              : Sample(2),
      freeText                         : Sample(18),
      nonExecutingClientId             : Sample(2),
      investmentDecisionWFirmShortCode : Sample(4),
      nonExecutingBrokerShortCode      : Sample(4),
      clientIdentificationShortcode    : Sample(4),
      tradingCapacityOptional          : Sample(1) ]

EncodeWholesaleClientGroup(message) ==
    message.symbolIndex
        \o message.side
        \o message.accountType
        \o message.clearingFirmId
        \o message.longClientId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstruction
        \o message.freeText
        \o message.nonExecutingClientId
        \o message.investmentDecisionWFirmShortCode
        \o message.nonExecutingBrokerShortCode
        \o message.clientIdentificationShortcode
        \o message.tradingCapacityOptional

DecodeWholesaleClientGroup(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET side == ReadBytes(symbolIndex.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET accountType == ReadBytes(side.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET clearingFirmId == ReadBytes(accountType.rest, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET longClientId == ReadBytes(clearingFirmId.rest, 16) IN IF ~longClientId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(longClientId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(openClose.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET freeText == ReadBytes(clearingInstruction.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET nonExecutingClientId == ReadBytes(freeText.rest, 2) IN IF ~nonExecutingClientId.ok THEN Fail ELSE
    LET investmentDecisionWFirmShortCode == ReadBytes(nonExecutingClientId.rest, 4) IN IF ~investmentDecisionWFirmShortCode.ok THEN Fail ELSE
    LET nonExecutingBrokerShortCode == ReadBytes(investmentDecisionWFirmShortCode.rest, 4) IN IF ~nonExecutingBrokerShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(nonExecutingBrokerShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET tradingCapacityOptional == ReadBytes(clientIdentificationShortcode.rest, 1) IN IF ~tradingCapacityOptional.ok THEN Fail ELSE
    Ok([ symbolIndex                      |-> symbolIndex.value,
         side                             |-> side.value,
         accountType                      |-> accountType.value,
         clearingFirmId                   |-> clearingFirmId.value,
         longClientId                     |-> longClientId.value,
         accountNumber                    |-> accountNumber.value,
         technicalOrigin                  |-> technicalOrigin.value,
         openClose                        |-> openClose.value,
         clearingInstruction              |-> clearingInstruction.value,
         freeText                         |-> freeText.value,
         nonExecutingClientId             |-> nonExecutingClientId.value,
         investmentDecisionWFirmShortCode |-> investmentDecisionWFirmShortCode.value,
         nonExecutingBrokerShortCode      |-> nonExecutingBrokerShortCode.value,
         clientIdentificationShortcode    |-> clientIdentificationShortcode.value,
         tradingCapacityOptional          |-> tradingCapacityOptional.value ], tradingCapacityOptional.rest)

ZeroWholesaleClientGroup ==
    [ symbolIndex                      |-> [i \in 1 .. 4 |-> 0],
      side                             |-> [i \in 1 .. 1 |-> 0],
      accountType                      |-> [i \in 1 .. 1 |-> 0],
      clearingFirmId                   |-> [i \in 1 .. 8 |-> 0],
      longClientId                     |-> [i \in 1 .. 16 |-> 0],
      accountNumber                    |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin                  |-> [i \in 1 .. 1 |-> 0],
      openClose                        |-> [i \in 1 .. 2 |-> 0],
      clearingInstruction              |-> [i \in 1 .. 2 |-> 0],
      freeText                         |-> [i \in 1 .. 18 |-> 0],
      nonExecutingClientId             |-> [i \in 1 .. 2 |-> 0],
      investmentDecisionWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      nonExecutingBrokerShortCode      |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode    |-> [i \in 1 .. 4 |-> 0],
      tradingCapacityOptional          |-> [i \in 1 .. 1 |-> 0] ]

(* Wholesale Client Group at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleClientGroup ==
    { ZeroWholesaleClientGroup }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.longClientId = one] : one \in Sample(16) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.clearingInstruction = one] : one \in Sample(2) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.nonExecutingClientId = one] : one \in Sample(2) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.investmentDecisionWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.nonExecutingBrokerShortCode = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleClientGroup EXCEPT !.tradingCapacityOptional = one] : one \in Sample(1) }

(* A run of Wholesale Client Group, written one after another *)
RECURSIVE EncodeWholesaleClientGroupList(_)
EncodeWholesaleClientGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeWholesaleClientGroup(Head(messages)) \o EncodeWholesaleClientGroupList(Tail(messages))

(* As many Wholesale Client Group as the field that counts them says *)
RECURSIVE ReadWholesaleClientGroupList(_, _)
ReadWholesaleClientGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeWholesaleClientGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadWholesaleClientGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Wholesale Client Group of each kind, for the lists that carry them *)
OneWholesaleClientGroup == { ZeroWholesaleClientGroup }

(***************************************************************************)
(* Wholesale Client Groups                                                 *)
(***************************************************************************)

WholesaleClientGroups ==
    [ blockLengthShort     : Sample(1),
      wholesaleClientGroup : SampleLists(OneWholesaleClientGroup) ]

EncodeWholesaleClientGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.wholesaleClientGroup), 1)
        \o EncodeWholesaleClientGroupList(message.wholesaleClientGroup)

DecodeWholesaleClientGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET wholesaleClientGroup == ReadWholesaleClientGroupList(numInGroup.rest, numInGroup.value) IN IF ~wholesaleClientGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort     |-> blockLengthShort.value,
         wholesaleClientGroup |-> wholesaleClientGroup.value ], wholesaleClientGroup.rest)

ZeroWholesaleClientGroups ==
    [ blockLengthShort     |-> [i \in 1 .. 1 |-> 0],
      wholesaleClientGroup |-> << >> ]

(* Wholesale Client Groups at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleClientGroups ==
    { ZeroWholesaleClientGroups }
        \cup { [ZeroWholesaleClientGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleClientGroups EXCEPT !.wholesaleClientGroup = one] : one \in SampleLists(OneWholesaleClientGroup) }

(***************************************************************************)
(* New Wholesale Order Message                                             *)
(***************************************************************************)

NewWholesaleOrderMessage ==
    [ clMsgSeqNum                  : Sample(4),
      firmId                       : Sample(8),
      sendingTime                  : Sample(8),
      clientOrderId                : Sample(8),
      contractSymbolIndex          : Sample(4),
      wholesaleTradeType           : Sample(1),
      lisTransactionId             : Sample(4),
      strategyCodeOptional         : Sample(1),
      price                        : Sample(8),
      quantity                     : Sample(8),
      executionWithinFirmShortCode : Sample(4),
      mifidIndicators              : Sample(1),
      wholesaleSide                : Sample(1),
      escbMembership               : Sample(1),
      messagePriceNotation         : Sample(1),
      wholesaleLegsGroups          : WholesaleLegsGroups,
      wholesaleClientGroups        : WholesaleClientGroups ]

EncodeNewWholesaleOrderMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.contractSymbolIndex
        \o message.wholesaleTradeType
        \o message.lisTransactionId
        \o message.strategyCodeOptional
        \o message.price
        \o message.quantity
        \o message.executionWithinFirmShortCode
        \o message.mifidIndicators
        \o message.wholesaleSide
        \o message.escbMembership
        \o message.messagePriceNotation
        \o EncodeWholesaleLegsGroups(message.wholesaleLegsGroups)
        \o EncodeWholesaleClientGroups(message.wholesaleClientGroups)

DecodeNewWholesaleOrderMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET contractSymbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~contractSymbolIndex.ok THEN Fail ELSE
    LET wholesaleTradeType == ReadBytes(contractSymbolIndex.rest, 1) IN IF ~wholesaleTradeType.ok THEN Fail ELSE
    LET lisTransactionId == ReadBytes(wholesaleTradeType.rest, 4) IN IF ~lisTransactionId.ok THEN Fail ELSE
    LET strategyCodeOptional == ReadBytes(lisTransactionId.rest, 1) IN IF ~strategyCodeOptional.ok THEN Fail ELSE
    LET price == ReadBytes(strategyCodeOptional.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(quantity.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET mifidIndicators == ReadBytes(executionWithinFirmShortCode.rest, 1) IN IF ~mifidIndicators.ok THEN Fail ELSE
    LET wholesaleSide == ReadBytes(mifidIndicators.rest, 1) IN IF ~wholesaleSide.ok THEN Fail ELSE
    LET escbMembership == ReadBytes(wholesaleSide.rest, 1) IN IF ~escbMembership.ok THEN Fail ELSE
    LET messagePriceNotation == ReadBytes(escbMembership.rest, 1) IN IF ~messagePriceNotation.ok THEN Fail ELSE
    LET wholesaleLegsGroups == DecodeWholesaleLegsGroups(messagePriceNotation.rest) IN IF ~wholesaleLegsGroups.ok THEN Fail ELSE
    LET wholesaleClientGroups == DecodeWholesaleClientGroups(wholesaleLegsGroups.rest) IN IF ~wholesaleClientGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                  |-> clMsgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTime                  |-> sendingTime.value,
         clientOrderId                |-> clientOrderId.value,
         contractSymbolIndex          |-> contractSymbolIndex.value,
         wholesaleTradeType           |-> wholesaleTradeType.value,
         lisTransactionId             |-> lisTransactionId.value,
         strategyCodeOptional         |-> strategyCodeOptional.value,
         price                        |-> price.value,
         quantity                     |-> quantity.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         mifidIndicators              |-> mifidIndicators.value,
         wholesaleSide                |-> wholesaleSide.value,
         escbMembership               |-> escbMembership.value,
         messagePriceNotation         |-> messagePriceNotation.value,
         wholesaleLegsGroups          |-> wholesaleLegsGroups.value,
         wholesaleClientGroups        |-> wholesaleClientGroups.value ], wholesaleClientGroups.rest)

ZeroNewWholesaleOrderMessage ==
    [ clMsgSeqNum                  |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTime                  |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                |-> [i \in 1 .. 8 |-> 0],
      contractSymbolIndex          |-> [i \in 1 .. 4 |-> 0],
      wholesaleTradeType           |-> [i \in 1 .. 1 |-> 0],
      lisTransactionId             |-> [i \in 1 .. 4 |-> 0],
      strategyCodeOptional         |-> [i \in 1 .. 1 |-> 0],
      price                        |-> [i \in 1 .. 8 |-> 0],
      quantity                     |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      mifidIndicators              |-> [i \in 1 .. 1 |-> 0],
      wholesaleSide                |-> [i \in 1 .. 1 |-> 0],
      escbMembership               |-> [i \in 1 .. 1 |-> 0],
      messagePriceNotation         |-> [i \in 1 .. 1 |-> 0],
      wholesaleLegsGroups          |-> ZeroWholesaleLegsGroups,
      wholesaleClientGroups        |-> ZeroWholesaleClientGroups ]

(* New Wholesale Order Message at zero, then each field in turn at the values it is checked at *)
CheckedNewWholesaleOrderMessage ==
    { ZeroNewWholesaleOrderMessage }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.contractSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.wholesaleTradeType = one] : one \in Sample(1) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.lisTransactionId = one] : one \in Sample(4) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.strategyCodeOptional = one] : one \in Sample(1) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.mifidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.wholesaleSide = one] : one \in Sample(1) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.escbMembership = one] : one \in Sample(1) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.messagePriceNotation = one] : one \in Sample(1) }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.wholesaleLegsGroups = one] : one \in CheckedWholesaleLegsGroups }
        \cup { [ZeroNewWholesaleOrderMessage EXCEPT !.wholesaleClientGroups = one] : one \in CheckedWholesaleClientGroups }

(***************************************************************************)
(* Wholesale Ack Legs Group: 23 bytes                                      *)
(***************************************************************************)

WholesaleAckLegsGroup ==
    [ legSymbolIndex  : Sample(4),
      legBidOrderId   : Sample(8),
      legOfferOrderId : Sample(8),
      legSideOptional : Sample(1),
      legErrorCode    : Sample(2) ]

EncodeWholesaleAckLegsGroup(message) ==
    message.legSymbolIndex
        \o message.legBidOrderId
        \o message.legOfferOrderId
        \o message.legSideOptional
        \o message.legErrorCode

DecodeWholesaleAckLegsGroup(bytes) ==
    LET legSymbolIndex == ReadBytes(bytes, 4) IN IF ~legSymbolIndex.ok THEN Fail ELSE
    LET legBidOrderId == ReadBytes(legSymbolIndex.rest, 8) IN IF ~legBidOrderId.ok THEN Fail ELSE
    LET legOfferOrderId == ReadBytes(legBidOrderId.rest, 8) IN IF ~legOfferOrderId.ok THEN Fail ELSE
    LET legSideOptional == ReadBytes(legOfferOrderId.rest, 1) IN IF ~legSideOptional.ok THEN Fail ELSE
    LET legErrorCode == ReadBytes(legSideOptional.rest, 2) IN IF ~legErrorCode.ok THEN Fail ELSE
    Ok([ legSymbolIndex  |-> legSymbolIndex.value,
         legBidOrderId   |-> legBidOrderId.value,
         legOfferOrderId |-> legOfferOrderId.value,
         legSideOptional |-> legSideOptional.value,
         legErrorCode    |-> legErrorCode.value ], legErrorCode.rest)

ZeroWholesaleAckLegsGroup ==
    [ legSymbolIndex  |-> [i \in 1 .. 4 |-> 0],
      legBidOrderId   |-> [i \in 1 .. 8 |-> 0],
      legOfferOrderId |-> [i \in 1 .. 8 |-> 0],
      legSideOptional |-> [i \in 1 .. 1 |-> 0],
      legErrorCode    |-> [i \in 1 .. 2 |-> 0] ]

(* Wholesale Ack Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleAckLegsGroup ==
    { ZeroWholesaleAckLegsGroup }
        \cup { [ZeroWholesaleAckLegsGroup EXCEPT !.legSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleAckLegsGroup EXCEPT !.legBidOrderId = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleAckLegsGroup EXCEPT !.legOfferOrderId = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleAckLegsGroup EXCEPT !.legSideOptional = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleAckLegsGroup EXCEPT !.legErrorCode = one] : one \in Sample(2) }

(* A run of Wholesale Ack Legs Group, written one after another *)
RECURSIVE EncodeWholesaleAckLegsGroupList(_)
EncodeWholesaleAckLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeWholesaleAckLegsGroup(Head(messages)) \o EncodeWholesaleAckLegsGroupList(Tail(messages))

(* As many Wholesale Ack Legs Group as the field that counts them says *)
RECURSIVE ReadWholesaleAckLegsGroupList(_, _)
ReadWholesaleAckLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeWholesaleAckLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadWholesaleAckLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Wholesale Ack Legs Group of each kind, for the lists that carry them *)
OneWholesaleAckLegsGroup == { ZeroWholesaleAckLegsGroup }

(***************************************************************************)
(* Wholesale Ack Legs Groups                                               *)
(***************************************************************************)

WholesaleAckLegsGroups ==
    [ blockLengthShort      : Sample(1),
      wholesaleAckLegsGroup : SampleLists(OneWholesaleAckLegsGroup) ]

EncodeWholesaleAckLegsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.wholesaleAckLegsGroup), 1)
        \o EncodeWholesaleAckLegsGroupList(message.wholesaleAckLegsGroup)

DecodeWholesaleAckLegsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET wholesaleAckLegsGroup == ReadWholesaleAckLegsGroupList(numInGroup.rest, numInGroup.value) IN IF ~wholesaleAckLegsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort      |-> blockLengthShort.value,
         wholesaleAckLegsGroup |-> wholesaleAckLegsGroup.value ], wholesaleAckLegsGroup.rest)

ZeroWholesaleAckLegsGroups ==
    [ blockLengthShort      |-> [i \in 1 .. 1 |-> 0],
      wholesaleAckLegsGroup |-> << >> ]

(* Wholesale Ack Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleAckLegsGroups ==
    { ZeroWholesaleAckLegsGroups }
        \cup { [ZeroWholesaleAckLegsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleAckLegsGroups EXCEPT !.wholesaleAckLegsGroup = one] : one \in SampleLists(OneWholesaleAckLegsGroup) }

(***************************************************************************)
(* Wholesale Ack Clearing Group: 19 bytes                                  *)
(***************************************************************************)

WholesaleAckClearingGroup ==
    [ symbolIndex                      : Sample(4),
      side                             : Sample(1),
      investmentDecisionWFirmShortCode : Sample(4),
      nonExecutingBrokerShortCode      : Sample(4),
      clientIdentificationShortcode    : Sample(4),
      nonExecutingClientId             : Sample(2) ]

EncodeWholesaleAckClearingGroup(message) ==
    message.symbolIndex
        \o message.side
        \o message.investmentDecisionWFirmShortCode
        \o message.nonExecutingBrokerShortCode
        \o message.clientIdentificationShortcode
        \o message.nonExecutingClientId

DecodeWholesaleAckClearingGroup(bytes) ==
    LET symbolIndex == ReadBytes(bytes, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET side == ReadBytes(symbolIndex.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET investmentDecisionWFirmShortCode == ReadBytes(side.rest, 4) IN IF ~investmentDecisionWFirmShortCode.ok THEN Fail ELSE
    LET nonExecutingBrokerShortCode == ReadBytes(investmentDecisionWFirmShortCode.rest, 4) IN IF ~nonExecutingBrokerShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(nonExecutingBrokerShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET nonExecutingClientId == ReadBytes(clientIdentificationShortcode.rest, 2) IN IF ~nonExecutingClientId.ok THEN Fail ELSE
    Ok([ symbolIndex                      |-> symbolIndex.value,
         side                             |-> side.value,
         investmentDecisionWFirmShortCode |-> investmentDecisionWFirmShortCode.value,
         nonExecutingBrokerShortCode      |-> nonExecutingBrokerShortCode.value,
         clientIdentificationShortcode    |-> clientIdentificationShortcode.value,
         nonExecutingClientId             |-> nonExecutingClientId.value ], nonExecutingClientId.rest)

ZeroWholesaleAckClearingGroup ==
    [ symbolIndex                      |-> [i \in 1 .. 4 |-> 0],
      side                             |-> [i \in 1 .. 1 |-> 0],
      investmentDecisionWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      nonExecutingBrokerShortCode      |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode    |-> [i \in 1 .. 4 |-> 0],
      nonExecutingClientId             |-> [i \in 1 .. 2 |-> 0] ]

(* Wholesale Ack Clearing Group at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleAckClearingGroup ==
    { ZeroWholesaleAckClearingGroup }
        \cup { [ZeroWholesaleAckClearingGroup EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleAckClearingGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleAckClearingGroup EXCEPT !.investmentDecisionWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleAckClearingGroup EXCEPT !.nonExecutingBrokerShortCode = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleAckClearingGroup EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleAckClearingGroup EXCEPT !.nonExecutingClientId = one] : one \in Sample(2) }

(* A run of Wholesale Ack Clearing Group, written one after another *)
RECURSIVE EncodeWholesaleAckClearingGroupList(_)
EncodeWholesaleAckClearingGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeWholesaleAckClearingGroup(Head(messages)) \o EncodeWholesaleAckClearingGroupList(Tail(messages))

(* As many Wholesale Ack Clearing Group as the field that counts them says *)
RECURSIVE ReadWholesaleAckClearingGroupList(_, _)
ReadWholesaleAckClearingGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeWholesaleAckClearingGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadWholesaleAckClearingGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Wholesale Ack Clearing Group of each kind, for the lists that carry them *)
OneWholesaleAckClearingGroup == { ZeroWholesaleAckClearingGroup }

(***************************************************************************)
(* Wholesale Ack Clearing Groups                                           *)
(***************************************************************************)

WholesaleAckClearingGroups ==
    [ blockLengthShort          : Sample(1),
      wholesaleAckClearingGroup : SampleLists(OneWholesaleAckClearingGroup) ]

EncodeWholesaleAckClearingGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.wholesaleAckClearingGroup), 1)
        \o EncodeWholesaleAckClearingGroupList(message.wholesaleAckClearingGroup)

DecodeWholesaleAckClearingGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET wholesaleAckClearingGroup == ReadWholesaleAckClearingGroupList(numInGroup.rest, numInGroup.value) IN IF ~wholesaleAckClearingGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort          |-> blockLengthShort.value,
         wholesaleAckClearingGroup |-> wholesaleAckClearingGroup.value ], wholesaleAckClearingGroup.rest)

ZeroWholesaleAckClearingGroups ==
    [ blockLengthShort          |-> [i \in 1 .. 1 |-> 0],
      wholesaleAckClearingGroup |-> << >> ]

(* Wholesale Ack Clearing Groups at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleAckClearingGroups ==
    { ZeroWholesaleAckClearingGroups }
        \cup { [ZeroWholesaleAckClearingGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleAckClearingGroups EXCEPT !.wholesaleAckClearingGroup = one] : one \in SampleLists(OneWholesaleAckClearingGroup) }

(***************************************************************************)
(* Wholesale Order Ack Message                                             *)
(***************************************************************************)

WholesaleOrderAckMessage ==
    [ msgSeqNum                    : Sample(4),
      firmId                       : Sample(8),
      sendingTimeOptional          : Sample(8),
      oegInFromMember              : Sample(8),
      oegOutTimeToMe               : Sample(8),
      bookInOptional               : Sample(8),
      bookOutTimeOptional          : Sample(8),
      oegInFromMeOptional          : Sample(8),
      oegOutToMemberOptional       : Sample(8),
      clientOrderIdOptional        : Sample(8),
      contractSymbolIndex          : Sample(4),
      wholesaleTradeType           : Sample(1),
      lisTransactionId             : Sample(4),
      strategyCodeOptional         : Sample(1),
      priceOptional                : Sample(8),
      quantityOptional             : Sample(8),
      executionWithinFirmShortCode : Sample(4),
      mifidIndicators              : Sample(1),
      wholesaleSide                : Sample(1),
      escbMembership               : Sample(1),
      responseType                 : Sample(1),
      errorCode                    : Sample(2),
      ackQualifiers                : Sample(1),
      wholesaleAckLegsGroups       : WholesaleAckLegsGroups,
      wholesaleAckClearingGroups   : WholesaleAckClearingGroups ]

EncodeWholesaleOrderAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTimeOptional
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookInOptional
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.clientOrderIdOptional
        \o message.contractSymbolIndex
        \o message.wholesaleTradeType
        \o message.lisTransactionId
        \o message.strategyCodeOptional
        \o message.priceOptional
        \o message.quantityOptional
        \o message.executionWithinFirmShortCode
        \o message.mifidIndicators
        \o message.wholesaleSide
        \o message.escbMembership
        \o message.responseType
        \o message.errorCode
        \o message.ackQualifiers
        \o EncodeWholesaleAckLegsGroups(message.wholesaleAckLegsGroups)
        \o EncodeWholesaleAckClearingGroups(message.wholesaleAckClearingGroups)

DecodeWholesaleOrderAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTimeOptional == ReadBytes(firmId.rest, 8) IN IF ~sendingTimeOptional.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTimeOptional.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookInOptional == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookInOptional.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookInOptional.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET clientOrderIdOptional == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~clientOrderIdOptional.ok THEN Fail ELSE
    LET contractSymbolIndex == ReadBytes(clientOrderIdOptional.rest, 4) IN IF ~contractSymbolIndex.ok THEN Fail ELSE
    LET wholesaleTradeType == ReadBytes(contractSymbolIndex.rest, 1) IN IF ~wholesaleTradeType.ok THEN Fail ELSE
    LET lisTransactionId == ReadBytes(wholesaleTradeType.rest, 4) IN IF ~lisTransactionId.ok THEN Fail ELSE
    LET strategyCodeOptional == ReadBytes(lisTransactionId.rest, 1) IN IF ~strategyCodeOptional.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(strategyCodeOptional.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET quantityOptional == ReadBytes(priceOptional.rest, 8) IN IF ~quantityOptional.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(quantityOptional.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET mifidIndicators == ReadBytes(executionWithinFirmShortCode.rest, 1) IN IF ~mifidIndicators.ok THEN Fail ELSE
    LET wholesaleSide == ReadBytes(mifidIndicators.rest, 1) IN IF ~wholesaleSide.ok THEN Fail ELSE
    LET escbMembership == ReadBytes(wholesaleSide.rest, 1) IN IF ~escbMembership.ok THEN Fail ELSE
    LET responseType == ReadBytes(escbMembership.rest, 1) IN IF ~responseType.ok THEN Fail ELSE
    LET errorCode == ReadBytes(responseType.rest, 2) IN IF ~errorCode.ok THEN Fail ELSE
    LET ackQualifiers == ReadBytes(errorCode.rest, 1) IN IF ~ackQualifiers.ok THEN Fail ELSE
    LET wholesaleAckLegsGroups == DecodeWholesaleAckLegsGroups(ackQualifiers.rest) IN IF ~wholesaleAckLegsGroups.ok THEN Fail ELSE
    LET wholesaleAckClearingGroups == DecodeWholesaleAckClearingGroups(wholesaleAckLegsGroups.rest) IN IF ~wholesaleAckClearingGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                    |-> msgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTimeOptional          |-> sendingTimeOptional.value,
         oegInFromMember              |-> oegInFromMember.value,
         oegOutTimeToMe               |-> oegOutTimeToMe.value,
         bookInOptional               |-> bookInOptional.value,
         bookOutTimeOptional          |-> bookOutTimeOptional.value,
         oegInFromMeOptional          |-> oegInFromMeOptional.value,
         oegOutToMemberOptional       |-> oegOutToMemberOptional.value,
         clientOrderIdOptional        |-> clientOrderIdOptional.value,
         contractSymbolIndex          |-> contractSymbolIndex.value,
         wholesaleTradeType           |-> wholesaleTradeType.value,
         lisTransactionId             |-> lisTransactionId.value,
         strategyCodeOptional         |-> strategyCodeOptional.value,
         priceOptional                |-> priceOptional.value,
         quantityOptional             |-> quantityOptional.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         mifidIndicators              |-> mifidIndicators.value,
         wholesaleSide                |-> wholesaleSide.value,
         escbMembership               |-> escbMembership.value,
         responseType                 |-> responseType.value,
         errorCode                    |-> errorCode.value,
         ackQualifiers                |-> ackQualifiers.value,
         wholesaleAckLegsGroups       |-> wholesaleAckLegsGroups.value,
         wholesaleAckClearingGroups   |-> wholesaleAckClearingGroups.value ], wholesaleAckClearingGroups.rest)

ZeroWholesaleOrderAckMessage ==
    [ msgSeqNum                    |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTimeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember              |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe               |-> [i \in 1 .. 8 |-> 0],
      bookInOptional               |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional          |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional       |-> [i \in 1 .. 8 |-> 0],
      clientOrderIdOptional        |-> [i \in 1 .. 8 |-> 0],
      contractSymbolIndex          |-> [i \in 1 .. 4 |-> 0],
      wholesaleTradeType           |-> [i \in 1 .. 1 |-> 0],
      lisTransactionId             |-> [i \in 1 .. 4 |-> 0],
      strategyCodeOptional         |-> [i \in 1 .. 1 |-> 0],
      priceOptional                |-> [i \in 1 .. 8 |-> 0],
      quantityOptional             |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      mifidIndicators              |-> [i \in 1 .. 1 |-> 0],
      wholesaleSide                |-> [i \in 1 .. 1 |-> 0],
      escbMembership               |-> [i \in 1 .. 1 |-> 0],
      responseType                 |-> [i \in 1 .. 1 |-> 0],
      errorCode                    |-> [i \in 1 .. 2 |-> 0],
      ackQualifiers                |-> [i \in 1 .. 1 |-> 0],
      wholesaleAckLegsGroups       |-> ZeroWholesaleAckLegsGroups,
      wholesaleAckClearingGroups   |-> ZeroWholesaleAckClearingGroups ]

(* Wholesale Order Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedWholesaleOrderAckMessage ==
    { ZeroWholesaleOrderAckMessage }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.sendingTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.bookInOptional = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.clientOrderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.contractSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.wholesaleTradeType = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.lisTransactionId = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.strategyCodeOptional = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.quantityOptional = one] : one \in Sample(8) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.mifidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.wholesaleSide = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.escbMembership = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.responseType = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.errorCode = one] : one \in Sample(2) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.ackQualifiers = one] : one \in Sample(1) }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.wholesaleAckLegsGroups = one] : one \in CheckedWholesaleAckLegsGroups }
        \cup { [ZeroWholesaleOrderAckMessage EXCEPT !.wholesaleAckClearingGroups = one] : one \in CheckedWholesaleAckClearingGroups }

(***************************************************************************)
(* Request For Implied Execution Message: 50 bytes                         *)
(***************************************************************************)

RequestForImpliedExecutionMessage ==
    [ clMsgSeqNum                   : Sample(4),
      firmId                        : Sample(8),
      sendingTime                   : Sample(8),
      clientOrderId                 : Sample(8),
      symbolIndex                   : Sample(4),
      emm                           : Sample(1),
      orderId                       : Sample(8),
      executionWithinFirmShortCode  : Sample(4),
      clientIdentificationShortcode : Sample(4),
      mifidIndicators               : Sample(1) ]

EncodeRequestForImpliedExecutionMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.orderId
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.mifidIndicators

DecodeRequestForImpliedExecutionMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET orderId == ReadBytes(emm.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(orderId.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET mifidIndicators == ReadBytes(clientIdentificationShortcode.rest, 1) IN IF ~mifidIndicators.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                   |-> clMsgSeqNum.value,
         firmId                        |-> firmId.value,
         sendingTime                   |-> sendingTime.value,
         clientOrderId                 |-> clientOrderId.value,
         symbolIndex                   |-> symbolIndex.value,
         emm                           |-> emm.value,
         orderId                       |-> orderId.value,
         executionWithinFirmShortCode  |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode |-> clientIdentificationShortcode.value,
         mifidIndicators               |-> mifidIndicators.value ], mifidIndicators.rest)

ZeroRequestForImpliedExecutionMessage ==
    [ clMsgSeqNum                   |-> [i \in 1 .. 4 |-> 0],
      firmId                        |-> [i \in 1 .. 8 |-> 0],
      sendingTime                   |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                   |-> [i \in 1 .. 4 |-> 0],
      emm                           |-> [i \in 1 .. 1 |-> 0],
      orderId                       |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode  |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode |-> [i \in 1 .. 4 |-> 0],
      mifidIndicators               |-> [i \in 1 .. 1 |-> 0] ]

(* Request For Implied Execution Message at zero, then each field in turn at the values it is checked at *)
CheckedRequestForImpliedExecutionMessage ==
    { ZeroRequestForImpliedExecutionMessage }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroRequestForImpliedExecutionMessage EXCEPT !.mifidIndicators = one] : one \in Sample(1) }

(***************************************************************************)
(* Free Text Group: 18 bytes                                               *)
(***************************************************************************)

FreeTextGroup4 ==
    [ freeText : Sample(18) ]

EncodeFreeTextGroup4(message) ==
    message.freeText

DecodeFreeTextGroup4(bytes) ==
    LET freeText == ReadBytes(bytes, 18) IN IF ~freeText.ok THEN Fail ELSE
    Ok([ freeText |-> freeText.value ], freeText.rest)

ZeroFreeTextGroup4 ==
    [ freeText |-> [i \in 1 .. 18 |-> 0] ]

(* Free Text Group at zero, then each field in turn at the values it is checked at *)
CheckedFreeTextGroup4 ==
    { ZeroFreeTextGroup4 }
        \cup { [ZeroFreeTextGroup4 EXCEPT !.freeText = one] : one \in Sample(18) }

(* A run of Free Text Group, written one after another *)
RECURSIVE EncodeFreeTextGroup4List(_)
EncodeFreeTextGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFreeTextGroup4(Head(messages)) \o EncodeFreeTextGroup4List(Tail(messages))

(* As many Free Text Group as the field that counts them says *)
RECURSIVE ReadFreeTextGroup4List(_, _)
ReadFreeTextGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFreeTextGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFreeTextGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Free Text Group of each kind, for the lists that carry them *)
OneFreeTextGroup4 == { ZeroFreeTextGroup4 }

(***************************************************************************)
(* Free Text Groups                                                        *)
(***************************************************************************)

FreeTextGroups4 ==
    [ blockLengthShort : Sample(1),
      freeTextGroup    : SampleLists(OneFreeTextGroup4) ]

EncodeFreeTextGroups4(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.freeTextGroup), 1)
        \o EncodeFreeTextGroup4List(message.freeTextGroup)

DecodeFreeTextGroups4(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET freeTextGroup == ReadFreeTextGroup4List(numInGroup.rest, numInGroup.value) IN IF ~freeTextGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         freeTextGroup    |-> freeTextGroup.value ], freeTextGroup.rest)

ZeroFreeTextGroups4 ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      freeTextGroup    |-> << >> ]

(* Free Text Groups at zero, then each field in turn at the values it is checked at *)
CheckedFreeTextGroups4 ==
    { ZeroFreeTextGroups4 }
        \cup { [ZeroFreeTextGroups4 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroFreeTextGroups4 EXCEPT !.freeTextGroup = one] : one \in SampleLists(OneFreeTextGroup4) }

(***************************************************************************)
(* Mifid Short Codes Group: 12 bytes                                       *)
(***************************************************************************)

MifidShortCodesGroup3 ==
    [ investmentDecisionWFirmShortCode : Sample(4),
      nonExecutingBrokerShortCode      : Sample(4),
      clientIdentificationShortcode    : Sample(4) ]

EncodeMifidShortCodesGroup3(message) ==
    message.investmentDecisionWFirmShortCode
        \o message.nonExecutingBrokerShortCode
        \o message.clientIdentificationShortcode

DecodeMifidShortCodesGroup3(bytes) ==
    LET investmentDecisionWFirmShortCode == ReadBytes(bytes, 4) IN IF ~investmentDecisionWFirmShortCode.ok THEN Fail ELSE
    LET nonExecutingBrokerShortCode == ReadBytes(investmentDecisionWFirmShortCode.rest, 4) IN IF ~nonExecutingBrokerShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(nonExecutingBrokerShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    Ok([ investmentDecisionWFirmShortCode |-> investmentDecisionWFirmShortCode.value,
         nonExecutingBrokerShortCode      |-> nonExecutingBrokerShortCode.value,
         clientIdentificationShortcode    |-> clientIdentificationShortcode.value ], clientIdentificationShortcode.rest)

ZeroMifidShortCodesGroup3 ==
    [ investmentDecisionWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      nonExecutingBrokerShortCode      |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode    |-> [i \in 1 .. 4 |-> 0] ]

(* Mifid Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedMifidShortCodesGroup3 ==
    { ZeroMifidShortCodesGroup3 }
        \cup { [ZeroMifidShortCodesGroup3 EXCEPT !.investmentDecisionWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMifidShortCodesGroup3 EXCEPT !.nonExecutingBrokerShortCode = one] : one \in Sample(4) }
        \cup { [ZeroMifidShortCodesGroup3 EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }

(* A run of Mifid Short Codes Group, written one after another *)
RECURSIVE EncodeMifidShortCodesGroup3List(_)
EncodeMifidShortCodesGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMifidShortCodesGroup3(Head(messages)) \o EncodeMifidShortCodesGroup3List(Tail(messages))

(* As many Mifid Short Codes Group as the field that counts them says *)
RECURSIVE ReadMifidShortCodesGroup3List(_, _)
ReadMifidShortCodesGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMifidShortCodesGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMifidShortCodesGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Mifid Short Codes Group of each kind, for the lists that carry them *)
OneMifidShortCodesGroup3 == { ZeroMifidShortCodesGroup3 }

(***************************************************************************)
(* Mifid Short Codes Groups                                                *)
(***************************************************************************)

MifidShortCodesGroups3 ==
    [ blockLengthShort     : Sample(1),
      mifidShortCodesGroup : SampleLists(OneMifidShortCodesGroup3) ]

EncodeMifidShortCodesGroups3(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.mifidShortCodesGroup), 1)
        \o EncodeMifidShortCodesGroup3List(message.mifidShortCodesGroup)

DecodeMifidShortCodesGroups3(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET mifidShortCodesGroup == ReadMifidShortCodesGroup3List(numInGroup.rest, numInGroup.value) IN IF ~mifidShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort     |-> blockLengthShort.value,
         mifidShortCodesGroup |-> mifidShortCodesGroup.value ], mifidShortCodesGroup.rest)

ZeroMifidShortCodesGroups3 ==
    [ blockLengthShort     |-> [i \in 1 .. 1 |-> 0],
      mifidShortCodesGroup |-> << >> ]

(* Mifid Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedMifidShortCodesGroups3 ==
    { ZeroMifidShortCodesGroups3 }
        \cup { [ZeroMifidShortCodesGroups3 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMifidShortCodesGroups3 EXCEPT !.mifidShortCodesGroup = one] : one \in SampleLists(OneMifidShortCodesGroup3) }

(***************************************************************************)
(* Cross Clearing Fields Group: 43 bytes                                   *)
(***************************************************************************)

CrossClearingFieldsGroup ==
    [ clearingFirmId          : Sample(8),
      longClientId            : Sample(16),
      accountNumber           : Sample(12),
      technicalOrigin         : Sample(1),
      openClose               : Sample(2),
      clearingInstruction     : Sample(2),
      accountType             : Sample(1),
      tradingCapacityOptional : Sample(1) ]

EncodeCrossClearingFieldsGroup(message) ==
    message.clearingFirmId
        \o message.longClientId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstruction
        \o message.accountType
        \o message.tradingCapacityOptional

DecodeCrossClearingFieldsGroup(bytes) ==
    LET clearingFirmId == ReadBytes(bytes, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET longClientId == ReadBytes(clearingFirmId.rest, 16) IN IF ~longClientId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(longClientId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(openClose.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingInstruction.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET tradingCapacityOptional == ReadBytes(accountType.rest, 1) IN IF ~tradingCapacityOptional.ok THEN Fail ELSE
    Ok([ clearingFirmId          |-> clearingFirmId.value,
         longClientId            |-> longClientId.value,
         accountNumber           |-> accountNumber.value,
         technicalOrigin         |-> technicalOrigin.value,
         openClose               |-> openClose.value,
         clearingInstruction     |-> clearingInstruction.value,
         accountType             |-> accountType.value,
         tradingCapacityOptional |-> tradingCapacityOptional.value ], tradingCapacityOptional.rest)

ZeroCrossClearingFieldsGroup ==
    [ clearingFirmId          |-> [i \in 1 .. 8 |-> 0],
      longClientId            |-> [i \in 1 .. 16 |-> 0],
      accountNumber           |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin         |-> [i \in 1 .. 1 |-> 0],
      openClose               |-> [i \in 1 .. 2 |-> 0],
      clearingInstruction     |-> [i \in 1 .. 2 |-> 0],
      accountType             |-> [i \in 1 .. 1 |-> 0],
      tradingCapacityOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Cross Clearing Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedCrossClearingFieldsGroup ==
    { ZeroCrossClearingFieldsGroup }
        \cup { [ZeroCrossClearingFieldsGroup EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroCrossClearingFieldsGroup EXCEPT !.longClientId = one] : one \in Sample(16) }
        \cup { [ZeroCrossClearingFieldsGroup EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroCrossClearingFieldsGroup EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroCrossClearingFieldsGroup EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroCrossClearingFieldsGroup EXCEPT !.clearingInstruction = one] : one \in Sample(2) }
        \cup { [ZeroCrossClearingFieldsGroup EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroCrossClearingFieldsGroup EXCEPT !.tradingCapacityOptional = one] : one \in Sample(1) }

(* A run of Cross Clearing Fields Group, written one after another *)
RECURSIVE EncodeCrossClearingFieldsGroupList(_)
EncodeCrossClearingFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCrossClearingFieldsGroup(Head(messages)) \o EncodeCrossClearingFieldsGroupList(Tail(messages))

(* As many Cross Clearing Fields Group as the field that counts them says *)
RECURSIVE ReadCrossClearingFieldsGroupList(_, _)
ReadCrossClearingFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCrossClearingFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCrossClearingFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cross Clearing Fields Group of each kind, for the lists that carry them *)
OneCrossClearingFieldsGroup == { ZeroCrossClearingFieldsGroup }

(***************************************************************************)
(* Cross Clearing Fields Groups                                            *)
(***************************************************************************)

CrossClearingFieldsGroups ==
    [ blockLengthShort         : Sample(1),
      crossClearingFieldsGroup : SampleLists(OneCrossClearingFieldsGroup) ]

EncodeCrossClearingFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.crossClearingFieldsGroup), 1)
        \o EncodeCrossClearingFieldsGroupList(message.crossClearingFieldsGroup)

DecodeCrossClearingFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET crossClearingFieldsGroup == ReadCrossClearingFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~crossClearingFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort         |-> blockLengthShort.value,
         crossClearingFieldsGroup |-> crossClearingFieldsGroup.value ], crossClearingFieldsGroup.rest)

ZeroCrossClearingFieldsGroups ==
    [ blockLengthShort         |-> [i \in 1 .. 1 |-> 0],
      crossClearingFieldsGroup |-> << >> ]

(* Cross Clearing Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedCrossClearingFieldsGroups ==
    { ZeroCrossClearingFieldsGroups }
        \cup { [ZeroCrossClearingFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroCrossClearingFieldsGroups EXCEPT !.crossClearingFieldsGroup = one] : one \in SampleLists(OneCrossClearingFieldsGroup) }

(***************************************************************************)
(* Cross Strategy Fields Group: 20 bytes                                   *)
(***************************************************************************)

CrossStrategyFieldsGroup ==
    [ legLastPx       : Sample(8),
      legLastQty      : Sample(8),
      legInstrumentId : Sample(4) ]

EncodeCrossStrategyFieldsGroup(message) ==
    message.legLastPx
        \o message.legLastQty
        \o message.legInstrumentId

DecodeCrossStrategyFieldsGroup(bytes) ==
    LET legLastPx == ReadBytes(bytes, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legLastPx.rest, 8) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legInstrumentId == ReadBytes(legLastQty.rest, 4) IN IF ~legInstrumentId.ok THEN Fail ELSE
    Ok([ legLastPx       |-> legLastPx.value,
         legLastQty      |-> legLastQty.value,
         legInstrumentId |-> legInstrumentId.value ], legInstrumentId.rest)

ZeroCrossStrategyFieldsGroup ==
    [ legLastPx       |-> [i \in 1 .. 8 |-> 0],
      legLastQty      |-> [i \in 1 .. 8 |-> 0],
      legInstrumentId |-> [i \in 1 .. 4 |-> 0] ]

(* Cross Strategy Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedCrossStrategyFieldsGroup ==
    { ZeroCrossStrategyFieldsGroup }
        \cup { [ZeroCrossStrategyFieldsGroup EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroCrossStrategyFieldsGroup EXCEPT !.legLastQty = one] : one \in Sample(8) }
        \cup { [ZeroCrossStrategyFieldsGroup EXCEPT !.legInstrumentId = one] : one \in Sample(4) }

(* A run of Cross Strategy Fields Group, written one after another *)
RECURSIVE EncodeCrossStrategyFieldsGroupList(_)
EncodeCrossStrategyFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeCrossStrategyFieldsGroup(Head(messages)) \o EncodeCrossStrategyFieldsGroupList(Tail(messages))

(* As many Cross Strategy Fields Group as the field that counts them says *)
RECURSIVE ReadCrossStrategyFieldsGroupList(_, _)
ReadCrossStrategyFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeCrossStrategyFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadCrossStrategyFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Cross Strategy Fields Group of each kind, for the lists that carry them *)
OneCrossStrategyFieldsGroup == { ZeroCrossStrategyFieldsGroup }

(***************************************************************************)
(* Cross Strategy Fields Groups                                            *)
(***************************************************************************)

CrossStrategyFieldsGroups ==
    [ blockLengthShort         : Sample(1),
      crossStrategyFieldsGroup : SampleLists(OneCrossStrategyFieldsGroup) ]

EncodeCrossStrategyFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.crossStrategyFieldsGroup), 1)
        \o EncodeCrossStrategyFieldsGroupList(message.crossStrategyFieldsGroup)

DecodeCrossStrategyFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET crossStrategyFieldsGroup == ReadCrossStrategyFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~crossStrategyFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort         |-> blockLengthShort.value,
         crossStrategyFieldsGroup |-> crossStrategyFieldsGroup.value ], crossStrategyFieldsGroup.rest)

ZeroCrossStrategyFieldsGroups ==
    [ blockLengthShort         |-> [i \in 1 .. 1 |-> 0],
      crossStrategyFieldsGroup |-> << >> ]

(* Cross Strategy Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedCrossStrategyFieldsGroups ==
    { ZeroCrossStrategyFieldsGroups }
        \cup { [ZeroCrossStrategyFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroCrossStrategyFieldsGroups EXCEPT !.crossStrategyFieldsGroup = one] : one \in SampleLists(OneCrossStrategyFieldsGroup) }

(***************************************************************************)
(* Cross Order Message                                                     *)
(***************************************************************************)

CrossOrderMessage ==
    [ clMsgSeqNum                  : Sample(4),
      firmId                       : Sample(8),
      sendingTime                  : Sample(8),
      clientOrderId                : Sample(8),
      symbolIndex                  : Sample(4),
      emm                          : Sample(1),
      side                         : Sample(1),
      orderType                    : Sample(1),
      orderPx                      : Sample(8),
      orderQty                     : Sample(8),
      executionWithinFirmShortCode : Sample(4),
      mifidIndicators              : Sample(1),
      nonExecutingClientId         : Sample(2),
      orderActorType               : Sample(1),
      messagePriceNotation         : Sample(1),
      orderTolerablePrice          : Sample(8),
      freeTextGroups               : FreeTextGroups4,
      mifidShortCodesGroups        : MifidShortCodesGroups3,
      crossClearingFieldsGroups    : CrossClearingFieldsGroups,
      crossStrategyFieldsGroups    : CrossStrategyFieldsGroups ]

EncodeCrossOrderMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.side
        \o message.orderType
        \o message.orderPx
        \o message.orderQty
        \o message.executionWithinFirmShortCode
        \o message.mifidIndicators
        \o message.nonExecutingClientId
        \o message.orderActorType
        \o message.messagePriceNotation
        \o message.orderTolerablePrice
        \o EncodeFreeTextGroups4(message.freeTextGroups)
        \o EncodeMifidShortCodesGroups3(message.mifidShortCodesGroups)
        \o EncodeCrossClearingFieldsGroups(message.crossClearingFieldsGroups)
        \o EncodeCrossStrategyFieldsGroups(message.crossStrategyFieldsGroups)

DecodeCrossOrderMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET side == ReadBytes(emm.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET orderType == ReadBytes(side.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET orderPx == ReadBytes(orderType.rest, 8) IN IF ~orderPx.ok THEN Fail ELSE
    LET orderQty == ReadBytes(orderPx.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(orderQty.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET mifidIndicators == ReadBytes(executionWithinFirmShortCode.rest, 1) IN IF ~mifidIndicators.ok THEN Fail ELSE
    LET nonExecutingClientId == ReadBytes(mifidIndicators.rest, 2) IN IF ~nonExecutingClientId.ok THEN Fail ELSE
    LET orderActorType == ReadBytes(nonExecutingClientId.rest, 1) IN IF ~orderActorType.ok THEN Fail ELSE
    LET messagePriceNotation == ReadBytes(orderActorType.rest, 1) IN IF ~messagePriceNotation.ok THEN Fail ELSE
    LET orderTolerablePrice == ReadBytes(messagePriceNotation.rest, 8) IN IF ~orderTolerablePrice.ok THEN Fail ELSE
    LET freeTextGroups == DecodeFreeTextGroups4(orderTolerablePrice.rest) IN IF ~freeTextGroups.ok THEN Fail ELSE
    LET mifidShortCodesGroups == DecodeMifidShortCodesGroups3(freeTextGroups.rest) IN IF ~mifidShortCodesGroups.ok THEN Fail ELSE
    LET crossClearingFieldsGroups == DecodeCrossClearingFieldsGroups(mifidShortCodesGroups.rest) IN IF ~crossClearingFieldsGroups.ok THEN Fail ELSE
    LET crossStrategyFieldsGroups == DecodeCrossStrategyFieldsGroups(crossClearingFieldsGroups.rest) IN IF ~crossStrategyFieldsGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                  |-> clMsgSeqNum.value,
         firmId                       |-> firmId.value,
         sendingTime                  |-> sendingTime.value,
         clientOrderId                |-> clientOrderId.value,
         symbolIndex                  |-> symbolIndex.value,
         emm                          |-> emm.value,
         side                         |-> side.value,
         orderType                    |-> orderType.value,
         orderPx                      |-> orderPx.value,
         orderQty                     |-> orderQty.value,
         executionWithinFirmShortCode |-> executionWithinFirmShortCode.value,
         mifidIndicators              |-> mifidIndicators.value,
         nonExecutingClientId         |-> nonExecutingClientId.value,
         orderActorType               |-> orderActorType.value,
         messagePriceNotation         |-> messagePriceNotation.value,
         orderTolerablePrice          |-> orderTolerablePrice.value,
         freeTextGroups               |-> freeTextGroups.value,
         mifidShortCodesGroups        |-> mifidShortCodesGroups.value,
         crossClearingFieldsGroups    |-> crossClearingFieldsGroups.value,
         crossStrategyFieldsGroups    |-> crossStrategyFieldsGroups.value ], crossStrategyFieldsGroups.rest)

ZeroCrossOrderMessage ==
    [ clMsgSeqNum                  |-> [i \in 1 .. 4 |-> 0],
      firmId                       |-> [i \in 1 .. 8 |-> 0],
      sendingTime                  |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                  |-> [i \in 1 .. 4 |-> 0],
      emm                          |-> [i \in 1 .. 1 |-> 0],
      side                         |-> [i \in 1 .. 1 |-> 0],
      orderType                    |-> [i \in 1 .. 1 |-> 0],
      orderPx                      |-> [i \in 1 .. 8 |-> 0],
      orderQty                     |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      mifidIndicators              |-> [i \in 1 .. 1 |-> 0],
      nonExecutingClientId         |-> [i \in 1 .. 2 |-> 0],
      orderActorType               |-> [i \in 1 .. 1 |-> 0],
      messagePriceNotation         |-> [i \in 1 .. 1 |-> 0],
      orderTolerablePrice          |-> [i \in 1 .. 8 |-> 0],
      freeTextGroups               |-> ZeroFreeTextGroups4,
      mifidShortCodesGroups        |-> ZeroMifidShortCodesGroups3,
      crossClearingFieldsGroups    |-> ZeroCrossClearingFieldsGroups,
      crossStrategyFieldsGroups    |-> ZeroCrossStrategyFieldsGroups ]

(* Cross Order Message at zero, then each field in turn at the values it is checked at *)
CheckedCrossOrderMessage ==
    { ZeroCrossOrderMessage }
        \cup { [ZeroCrossOrderMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.orderPx = one] : one \in Sample(8) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.mifidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.nonExecutingClientId = one] : one \in Sample(2) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.orderActorType = one] : one \in Sample(1) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.messagePriceNotation = one] : one \in Sample(1) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.orderTolerablePrice = one] : one \in Sample(8) }
        \cup { [ZeroCrossOrderMessage EXCEPT !.freeTextGroups = one] : one \in CheckedFreeTextGroups4 }
        \cup { [ZeroCrossOrderMessage EXCEPT !.mifidShortCodesGroups = one] : one \in CheckedMifidShortCodesGroups3 }
        \cup { [ZeroCrossOrderMessage EXCEPT !.crossClearingFieldsGroups = one] : one \in CheckedCrossClearingFieldsGroups }
        \cup { [ZeroCrossOrderMessage EXCEPT !.crossStrategyFieldsGroups = one] : one \in CheckedCrossStrategyFieldsGroups }

(***************************************************************************)
(* Rfq Counterparts Group: 26 bytes                                        *)
(***************************************************************************)

RfqCounterpartsGroup ==
    [ orderOrigin                      : Sample(1),
      orderPrice                       : Sample(8),
      lastTradedQuantity               : Sample(8),
      darkExecutionInstructionOptional : Sample(1),
      minimumOrderQuantity             : Sample(8) ]

EncodeRfqCounterpartsGroup(message) ==
    message.orderOrigin
        \o message.orderPrice
        \o message.lastTradedQuantity
        \o message.darkExecutionInstructionOptional
        \o message.minimumOrderQuantity

DecodeRfqCounterpartsGroup(bytes) ==
    LET orderOrigin == ReadBytes(bytes, 1) IN IF ~orderOrigin.ok THEN Fail ELSE
    LET orderPrice == ReadBytes(orderOrigin.rest, 8) IN IF ~orderPrice.ok THEN Fail ELSE
    LET lastTradedQuantity == ReadBytes(orderPrice.rest, 8) IN IF ~lastTradedQuantity.ok THEN Fail ELSE
    LET darkExecutionInstructionOptional == ReadBytes(lastTradedQuantity.rest, 1) IN IF ~darkExecutionInstructionOptional.ok THEN Fail ELSE
    LET minimumOrderQuantity == ReadBytes(darkExecutionInstructionOptional.rest, 8) IN IF ~minimumOrderQuantity.ok THEN Fail ELSE
    Ok([ orderOrigin                      |-> orderOrigin.value,
         orderPrice                       |-> orderPrice.value,
         lastTradedQuantity               |-> lastTradedQuantity.value,
         darkExecutionInstructionOptional |-> darkExecutionInstructionOptional.value,
         minimumOrderQuantity             |-> minimumOrderQuantity.value ], minimumOrderQuantity.rest)

ZeroRfqCounterpartsGroup ==
    [ orderOrigin                      |-> [i \in 1 .. 1 |-> 0],
      orderPrice                       |-> [i \in 1 .. 8 |-> 0],
      lastTradedQuantity               |-> [i \in 1 .. 8 |-> 0],
      darkExecutionInstructionOptional |-> [i \in 1 .. 1 |-> 0],
      minimumOrderQuantity             |-> [i \in 1 .. 8 |-> 0] ]

(* Rfq Counterparts Group at zero, then each field in turn at the values it is checked at *)
CheckedRfqCounterpartsGroup ==
    { ZeroRfqCounterpartsGroup }
        \cup { [ZeroRfqCounterpartsGroup EXCEPT !.orderOrigin = one] : one \in Sample(1) }
        \cup { [ZeroRfqCounterpartsGroup EXCEPT !.orderPrice = one] : one \in Sample(8) }
        \cup { [ZeroRfqCounterpartsGroup EXCEPT !.lastTradedQuantity = one] : one \in Sample(8) }
        \cup { [ZeroRfqCounterpartsGroup EXCEPT !.darkExecutionInstructionOptional = one] : one \in Sample(1) }
        \cup { [ZeroRfqCounterpartsGroup EXCEPT !.minimumOrderQuantity = one] : one \in Sample(8) }

(* A run of Rfq Counterparts Group, written one after another *)
RECURSIVE EncodeRfqCounterpartsGroupList(_)
EncodeRfqCounterpartsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRfqCounterpartsGroup(Head(messages)) \o EncodeRfqCounterpartsGroupList(Tail(messages))

(* As many Rfq Counterparts Group as the field that counts them says *)
RECURSIVE ReadRfqCounterpartsGroupList(_, _)
ReadRfqCounterpartsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRfqCounterpartsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRfqCounterpartsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Rfq Counterparts Group of each kind, for the lists that carry them *)
OneRfqCounterpartsGroup == { ZeroRfqCounterpartsGroup }

(***************************************************************************)
(* Rfq Counterparts Groups                                                 *)
(***************************************************************************)

RfqCounterpartsGroups ==
    [ blockLengthShort     : Sample(1),
      rfqCounterpartsGroup : SampleLists(OneRfqCounterpartsGroup) ]

EncodeRfqCounterpartsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.rfqCounterpartsGroup), 1)
        \o EncodeRfqCounterpartsGroupList(message.rfqCounterpartsGroup)

DecodeRfqCounterpartsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET rfqCounterpartsGroup == ReadRfqCounterpartsGroupList(numInGroup.rest, numInGroup.value) IN IF ~rfqCounterpartsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort     |-> blockLengthShort.value,
         rfqCounterpartsGroup |-> rfqCounterpartsGroup.value ], rfqCounterpartsGroup.rest)

ZeroRfqCounterpartsGroups ==
    [ blockLengthShort     |-> [i \in 1 .. 1 |-> 0],
      rfqCounterpartsGroup |-> << >> ]

(* Rfq Counterparts Groups at zero, then each field in turn at the values it is checked at *)
CheckedRfqCounterpartsGroups ==
    { ZeroRfqCounterpartsGroups }
        \cup { [ZeroRfqCounterpartsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroRfqCounterpartsGroups EXCEPT !.rfqCounterpartsGroup = one] : one \in SampleLists(OneRfqCounterpartsGroup) }

(***************************************************************************)
(* Rfq Audit Message                                                       *)
(***************************************************************************)

RfqAuditMessage ==
    [ msgSeqNum             : Sample(4),
      firmId                : Sample(8),
      bookIn                : Sample(8),
      bookOutTime           : Sample(8),
      oegInFromMe           : Sample(8),
      oegOutToMember        : Sample(8),
      quoteReqId            : Sample(8),
      symbolIndex           : Sample(4),
      emm                   : Sample(1),
      rfqCounterpartsGroups : RfqCounterpartsGroups ]

EncodeRfqAuditMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.bookIn
        \o message.bookOutTime
        \o message.oegInFromMe
        \o message.oegOutToMember
        \o message.quoteReqId
        \o message.symbolIndex
        \o message.emm
        \o EncodeRfqCounterpartsGroups(message.rfqCounterpartsGroups)

DecodeRfqAuditMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET bookIn == ReadBytes(firmId.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET oegInFromMe == ReadBytes(bookOutTime.rest, 8) IN IF ~oegInFromMe.ok THEN Fail ELSE
    LET oegOutToMember == ReadBytes(oegInFromMe.rest, 8) IN IF ~oegOutToMember.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(oegOutToMember.rest, 8) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(quoteReqId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET rfqCounterpartsGroups == DecodeRfqCounterpartsGroups(emm.rest) IN IF ~rfqCounterpartsGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum             |-> msgSeqNum.value,
         firmId                |-> firmId.value,
         bookIn                |-> bookIn.value,
         bookOutTime           |-> bookOutTime.value,
         oegInFromMe           |-> oegInFromMe.value,
         oegOutToMember        |-> oegOutToMember.value,
         quoteReqId            |-> quoteReqId.value,
         symbolIndex           |-> symbolIndex.value,
         emm                   |-> emm.value,
         rfqCounterpartsGroups |-> rfqCounterpartsGroups.value ], rfqCounterpartsGroups.rest)

ZeroRfqAuditMessage ==
    [ msgSeqNum             |-> [i \in 1 .. 4 |-> 0],
      firmId                |-> [i \in 1 .. 8 |-> 0],
      bookIn                |-> [i \in 1 .. 8 |-> 0],
      bookOutTime           |-> [i \in 1 .. 8 |-> 0],
      oegInFromMe           |-> [i \in 1 .. 8 |-> 0],
      oegOutToMember        |-> [i \in 1 .. 8 |-> 0],
      quoteReqId            |-> [i \in 1 .. 8 |-> 0],
      symbolIndex           |-> [i \in 1 .. 4 |-> 0],
      emm                   |-> [i \in 1 .. 1 |-> 0],
      rfqCounterpartsGroups |-> ZeroRfqCounterpartsGroups ]

(* Rfq Audit Message at zero, then each field in turn at the values it is checked at *)
CheckedRfqAuditMessage ==
    { ZeroRfqAuditMessage }
        \cup { [ZeroRfqAuditMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.oegInFromMe = one] : one \in Sample(8) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.oegOutToMember = one] : one \in Sample(8) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.quoteReqId = one] : one \in Sample(8) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroRfqAuditMessage EXCEPT !.rfqCounterpartsGroups = one] : one \in CheckedRfqCounterpartsGroups }

(***************************************************************************)
(* Wave For Liquidity Message: 55 bytes                                    *)
(***************************************************************************)

WaveForLiquidityMessage ==
    [ clMsgSeqNum          : Sample(4),
      firmId               : Sample(8),
      sendingTime          : Sample(8),
      ioiId                : Sample(8),
      ioiTransactionType   : Sample(1),
      originalIoiid        : Sample(8),
      targetCounterparties : Sample(2),
      symbolIndex          : Sample(4),
      emm                  : Sample(1),
      ioiSide              : Sample(1),
      orderQuantity        : Sample(8),
      ioiQuantity          : Sample(1),
      ioiQualityIndication : Sample(1) ]

EncodeWaveForLiquidityMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.ioiId
        \o message.ioiTransactionType
        \o message.originalIoiid
        \o message.targetCounterparties
        \o message.symbolIndex
        \o message.emm
        \o message.ioiSide
        \o message.orderQuantity
        \o message.ioiQuantity
        \o message.ioiQualityIndication

DecodeWaveForLiquidityMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET ioiId == ReadBytes(sendingTime.rest, 8) IN IF ~ioiId.ok THEN Fail ELSE
    LET ioiTransactionType == ReadBytes(ioiId.rest, 1) IN IF ~ioiTransactionType.ok THEN Fail ELSE
    LET originalIoiid == ReadBytes(ioiTransactionType.rest, 8) IN IF ~originalIoiid.ok THEN Fail ELSE
    LET targetCounterparties == ReadBytes(originalIoiid.rest, 2) IN IF ~targetCounterparties.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(targetCounterparties.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET ioiSide == ReadBytes(emm.rest, 1) IN IF ~ioiSide.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(ioiSide.rest, 8) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET ioiQuantity == ReadBytes(orderQuantity.rest, 1) IN IF ~ioiQuantity.ok THEN Fail ELSE
    LET ioiQualityIndication == ReadBytes(ioiQuantity.rest, 1) IN IF ~ioiQualityIndication.ok THEN Fail ELSE
    Ok([ clMsgSeqNum          |-> clMsgSeqNum.value,
         firmId               |-> firmId.value,
         sendingTime          |-> sendingTime.value,
         ioiId                |-> ioiId.value,
         ioiTransactionType   |-> ioiTransactionType.value,
         originalIoiid        |-> originalIoiid.value,
         targetCounterparties |-> targetCounterparties.value,
         symbolIndex          |-> symbolIndex.value,
         emm                  |-> emm.value,
         ioiSide              |-> ioiSide.value,
         orderQuantity        |-> orderQuantity.value,
         ioiQuantity          |-> ioiQuantity.value,
         ioiQualityIndication |-> ioiQualityIndication.value ], ioiQualityIndication.rest)

ZeroWaveForLiquidityMessage ==
    [ clMsgSeqNum          |-> [i \in 1 .. 4 |-> 0],
      firmId               |-> [i \in 1 .. 8 |-> 0],
      sendingTime          |-> [i \in 1 .. 8 |-> 0],
      ioiId                |-> [i \in 1 .. 8 |-> 0],
      ioiTransactionType   |-> [i \in 1 .. 1 |-> 0],
      originalIoiid        |-> [i \in 1 .. 8 |-> 0],
      targetCounterparties |-> [i \in 1 .. 2 |-> 0],
      symbolIndex          |-> [i \in 1 .. 4 |-> 0],
      emm                  |-> [i \in 1 .. 1 |-> 0],
      ioiSide              |-> [i \in 1 .. 1 |-> 0],
      orderQuantity        |-> [i \in 1 .. 8 |-> 0],
      ioiQuantity          |-> [i \in 1 .. 1 |-> 0],
      ioiQualityIndication |-> [i \in 1 .. 1 |-> 0] ]

(* Wave For Liquidity Message at zero, then each field in turn at the values it is checked at *)
CheckedWaveForLiquidityMessage ==
    { ZeroWaveForLiquidityMessage }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.ioiId = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.ioiTransactionType = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.originalIoiid = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.targetCounterparties = one] : one \in Sample(2) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.ioiSide = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.orderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.ioiQuantity = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityMessage EXCEPT !.ioiQualityIndication = one] : one \in Sample(1) }

(***************************************************************************)
(* Wave For Liquidity Notification Message: 111 bytes                      *)
(***************************************************************************)

WaveForLiquidityNotificationMessage ==
    [ msgSeqNum              : Sample(4),
      firmId                 : Sample(8),
      sendingTime            : Sample(8),
      oegInFromMember        : Sample(8),
      oegOutTimeToMe         : Sample(8),
      bookInOptional         : Sample(8),
      bookOutTimeOptional    : Sample(8),
      oegInFromMeOptional    : Sample(8),
      oegOutToMemberOptional : Sample(8),
      ioiIdOptional          : Sample(8),
      exchangeIoiIdOptional  : Sample(8),
      ioiType                : Sample(1),
      originalIoiid          : Sample(8),
      symbolIndex            : Sample(4),
      emmOptional            : Sample(1),
      ioiSide                : Sample(1),
      orderQuantity          : Sample(8),
      ioiQuantity            : Sample(1),
      ioiQualityIndication   : Sample(1),
      errorCodeOptional      : Sample(2) ]

EncodeWaveForLiquidityNotificationMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.oegInFromMember
        \o message.oegOutTimeToMe
        \o message.bookInOptional
        \o message.bookOutTimeOptional
        \o message.oegInFromMeOptional
        \o message.oegOutToMemberOptional
        \o message.ioiIdOptional
        \o message.exchangeIoiIdOptional
        \o message.ioiType
        \o message.originalIoiid
        \o message.symbolIndex
        \o message.emmOptional
        \o message.ioiSide
        \o message.orderQuantity
        \o message.ioiQuantity
        \o message.ioiQualityIndication
        \o message.errorCodeOptional

DecodeWaveForLiquidityNotificationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET oegInFromMember == ReadBytes(sendingTime.rest, 8) IN IF ~oegInFromMember.ok THEN Fail ELSE
    LET oegOutTimeToMe == ReadBytes(oegInFromMember.rest, 8) IN IF ~oegOutTimeToMe.ok THEN Fail ELSE
    LET bookInOptional == ReadBytes(oegOutTimeToMe.rest, 8) IN IF ~bookInOptional.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookInOptional.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET oegInFromMeOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~oegInFromMeOptional.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(oegInFromMeOptional.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET ioiIdOptional == ReadBytes(oegOutToMemberOptional.rest, 8) IN IF ~ioiIdOptional.ok THEN Fail ELSE
    LET exchangeIoiIdOptional == ReadBytes(ioiIdOptional.rest, 8) IN IF ~exchangeIoiIdOptional.ok THEN Fail ELSE
    LET ioiType == ReadBytes(exchangeIoiIdOptional.rest, 1) IN IF ~ioiType.ok THEN Fail ELSE
    LET originalIoiid == ReadBytes(ioiType.rest, 8) IN IF ~originalIoiid.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(originalIoiid.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emmOptional == ReadBytes(symbolIndex.rest, 1) IN IF ~emmOptional.ok THEN Fail ELSE
    LET ioiSide == ReadBytes(emmOptional.rest, 1) IN IF ~ioiSide.ok THEN Fail ELSE
    LET orderQuantity == ReadBytes(ioiSide.rest, 8) IN IF ~orderQuantity.ok THEN Fail ELSE
    LET ioiQuantity == ReadBytes(orderQuantity.rest, 1) IN IF ~ioiQuantity.ok THEN Fail ELSE
    LET ioiQualityIndication == ReadBytes(ioiQuantity.rest, 1) IN IF ~ioiQualityIndication.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(ioiQualityIndication.rest, 2) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         firmId                 |-> firmId.value,
         sendingTime            |-> sendingTime.value,
         oegInFromMember        |-> oegInFromMember.value,
         oegOutTimeToMe         |-> oegOutTimeToMe.value,
         bookInOptional         |-> bookInOptional.value,
         bookOutTimeOptional    |-> bookOutTimeOptional.value,
         oegInFromMeOptional    |-> oegInFromMeOptional.value,
         oegOutToMemberOptional |-> oegOutToMemberOptional.value,
         ioiIdOptional          |-> ioiIdOptional.value,
         exchangeIoiIdOptional  |-> exchangeIoiIdOptional.value,
         ioiType                |-> ioiType.value,
         originalIoiid          |-> originalIoiid.value,
         symbolIndex            |-> symbolIndex.value,
         emmOptional            |-> emmOptional.value,
         ioiSide                |-> ioiSide.value,
         orderQuantity          |-> orderQuantity.value,
         ioiQuantity            |-> ioiQuantity.value,
         ioiQualityIndication   |-> ioiQualityIndication.value,
         errorCodeOptional      |-> errorCodeOptional.value ], errorCodeOptional.rest)

ZeroWaveForLiquidityNotificationMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      firmId                 |-> [i \in 1 .. 8 |-> 0],
      sendingTime            |-> [i \in 1 .. 8 |-> 0],
      oegInFromMember        |-> [i \in 1 .. 8 |-> 0],
      oegOutTimeToMe         |-> [i \in 1 .. 8 |-> 0],
      bookInOptional         |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegInFromMeOptional    |-> [i \in 1 .. 8 |-> 0],
      oegOutToMemberOptional |-> [i \in 1 .. 8 |-> 0],
      ioiIdOptional          |-> [i \in 1 .. 8 |-> 0],
      exchangeIoiIdOptional  |-> [i \in 1 .. 8 |-> 0],
      ioiType                |-> [i \in 1 .. 1 |-> 0],
      originalIoiid          |-> [i \in 1 .. 8 |-> 0],
      symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      emmOptional            |-> [i \in 1 .. 1 |-> 0],
      ioiSide                |-> [i \in 1 .. 1 |-> 0],
      orderQuantity          |-> [i \in 1 .. 8 |-> 0],
      ioiQuantity            |-> [i \in 1 .. 1 |-> 0],
      ioiQualityIndication   |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional      |-> [i \in 1 .. 2 |-> 0] ]

(* Wave For Liquidity Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedWaveForLiquidityNotificationMessage ==
    { ZeroWaveForLiquidityNotificationMessage }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.oegInFromMember = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.oegOutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.bookInOptional = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.oegInFromMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.ioiIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.exchangeIoiIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.ioiType = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.originalIoiid = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.emmOptional = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.ioiSide = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.orderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.ioiQuantity = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.ioiQualityIndication = one] : one \in Sample(1) }
        \cup { [ZeroWaveForLiquidityNotificationMessage EXCEPT !.errorCodeOptional = one] : one \in Sample(2) }

(***************************************************************************)
(* Clear Book Message: 17 bytes                                            *)
(***************************************************************************)

ClearBookMessage ==
    [ msgSeqNum              : Sample(4),
      oegOutToMemberOptional : Sample(8),
      symbolIndex            : Sample(4),
      emm                    : Sample(1) ]

EncodeClearBookMessage(message) ==
    message.msgSeqNum
        \o message.oegOutToMemberOptional
        \o message.symbolIndex
        \o message.emm

DecodeClearBookMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET oegOutToMemberOptional == ReadBytes(msgSeqNum.rest, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(oegOutToMemberOptional.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         oegOutToMemberOptional |-> oegOutToMemberOptional.value,
         symbolIndex            |-> symbolIndex.value,
         emm                    |-> emm.value ], emm.rest)

ZeroClearBookMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      oegOutToMemberOptional |-> [i \in 1 .. 8 |-> 0],
      symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      emm                    |-> [i \in 1 .. 1 |-> 0] ]

(* Clear Book Message at zero, then each field in turn at the values it is checked at *)
CheckedClearBookMessage ==
    { ZeroClearBookMessage }
        \cup { [ZeroClearBookMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroClearBookMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroClearBookMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroClearBookMessage EXCEPT !.emm = one] : one \in Sample(1) }

(***************************************************************************)
(* Logon Message: 19 bytes                                                 *)
(***************************************************************************)

LogonMessage ==
    [ logicalAccessId       : Sample(4),
      oePartitionId         : Sample(2),
      lastMsgSeqNumOptional : Sample(4),
      softwareProvider      : Sample(8),
      queueingIndicator     : Sample(1) ]

EncodeLogonMessage(message) ==
    message.logicalAccessId
        \o message.oePartitionId
        \o message.lastMsgSeqNumOptional
        \o message.softwareProvider
        \o message.queueingIndicator

DecodeLogonMessage(bytes) ==
    LET logicalAccessId == ReadBytes(bytes, 4) IN IF ~logicalAccessId.ok THEN Fail ELSE
    LET oePartitionId == ReadBytes(logicalAccessId.rest, 2) IN IF ~oePartitionId.ok THEN Fail ELSE
    LET lastMsgSeqNumOptional == ReadBytes(oePartitionId.rest, 4) IN IF ~lastMsgSeqNumOptional.ok THEN Fail ELSE
    LET softwareProvider == ReadBytes(lastMsgSeqNumOptional.rest, 8) IN IF ~softwareProvider.ok THEN Fail ELSE
    LET queueingIndicator == ReadBytes(softwareProvider.rest, 1) IN IF ~queueingIndicator.ok THEN Fail ELSE
    Ok([ logicalAccessId       |-> logicalAccessId.value,
         oePartitionId         |-> oePartitionId.value,
         lastMsgSeqNumOptional |-> lastMsgSeqNumOptional.value,
         softwareProvider      |-> softwareProvider.value,
         queueingIndicator     |-> queueingIndicator.value ], queueingIndicator.rest)

ZeroLogonMessage ==
    [ logicalAccessId       |-> [i \in 1 .. 4 |-> 0],
      oePartitionId         |-> [i \in 1 .. 2 |-> 0],
      lastMsgSeqNumOptional |-> [i \in 1 .. 4 |-> 0],
      softwareProvider      |-> [i \in 1 .. 8 |-> 0],
      queueingIndicator     |-> [i \in 1 .. 1 |-> 0] ]

(* Logon Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonMessage ==
    { ZeroLogonMessage }
        \cup { [ZeroLogonMessage EXCEPT !.logicalAccessId = one] : one \in Sample(4) }
        \cup { [ZeroLogonMessage EXCEPT !.oePartitionId = one] : one \in Sample(2) }
        \cup { [ZeroLogonMessage EXCEPT !.lastMsgSeqNumOptional = one] : one \in Sample(4) }
        \cup { [ZeroLogonMessage EXCEPT !.softwareProvider = one] : one \in Sample(8) }
        \cup { [ZeroLogonMessage EXCEPT !.queueingIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Logon Ack Message: 12 bytes                                             *)
(***************************************************************************)

LogonAckMessage ==
    [ exchangeId      : Sample(8),
      lastClMsgSeqNum : Sample(4) ]

EncodeLogonAckMessage(message) ==
    message.exchangeId
        \o message.lastClMsgSeqNum

DecodeLogonAckMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 8) IN IF ~exchangeId.ok THEN Fail ELSE
    LET lastClMsgSeqNum == ReadBytes(exchangeId.rest, 4) IN IF ~lastClMsgSeqNum.ok THEN Fail ELSE
    Ok([ exchangeId      |-> exchangeId.value,
         lastClMsgSeqNum |-> lastClMsgSeqNum.value ], lastClMsgSeqNum.rest)

ZeroLogonAckMessage ==
    [ exchangeId      |-> [i \in 1 .. 8 |-> 0],
      lastClMsgSeqNum |-> [i \in 1 .. 4 |-> 0] ]

(* Logon Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonAckMessage ==
    { ZeroLogonAckMessage }
        \cup { [ZeroLogonAckMessage EXCEPT !.exchangeId = one] : one \in Sample(8) }
        \cup { [ZeroLogonAckMessage EXCEPT !.lastClMsgSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Logon Reject Message: 17 bytes                                          *)
(***************************************************************************)

LogonRejectMessage ==
    [ exchangeId      : Sample(8),
      logonRejectCode : Sample(1),
      lastClMsgSeqNum : Sample(4),
      lastMsgSeqNum   : Sample(4) ]

EncodeLogonRejectMessage(message) ==
    message.exchangeId
        \o message.logonRejectCode
        \o message.lastClMsgSeqNum
        \o message.lastMsgSeqNum

DecodeLogonRejectMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 8) IN IF ~exchangeId.ok THEN Fail ELSE
    LET logonRejectCode == ReadBytes(exchangeId.rest, 1) IN IF ~logonRejectCode.ok THEN Fail ELSE
    LET lastClMsgSeqNum == ReadBytes(logonRejectCode.rest, 4) IN IF ~lastClMsgSeqNum.ok THEN Fail ELSE
    LET lastMsgSeqNum == ReadBytes(lastClMsgSeqNum.rest, 4) IN IF ~lastMsgSeqNum.ok THEN Fail ELSE
    Ok([ exchangeId      |-> exchangeId.value,
         logonRejectCode |-> logonRejectCode.value,
         lastClMsgSeqNum |-> lastClMsgSeqNum.value,
         lastMsgSeqNum   |-> lastMsgSeqNum.value ], lastMsgSeqNum.rest)

ZeroLogonRejectMessage ==
    [ exchangeId      |-> [i \in 1 .. 8 |-> 0],
      logonRejectCode |-> [i \in 1 .. 1 |-> 0],
      lastClMsgSeqNum |-> [i \in 1 .. 4 |-> 0],
      lastMsgSeqNum   |-> [i \in 1 .. 4 |-> 0] ]

(* Logon Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedLogonRejectMessage ==
    { ZeroLogonRejectMessage }
        \cup { [ZeroLogonRejectMessage EXCEPT !.exchangeId = one] : one \in Sample(8) }
        \cup { [ZeroLogonRejectMessage EXCEPT !.logonRejectCode = one] : one \in Sample(1) }
        \cup { [ZeroLogonRejectMessage EXCEPT !.lastClMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroLogonRejectMessage EXCEPT !.lastMsgSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Logout Message: 1 bytes                                                 *)
(***************************************************************************)

LogoutMessage ==
    [ logOutReasonCode : Sample(1) ]

EncodeLogoutMessage(message) ==
    message.logOutReasonCode

DecodeLogoutMessage(bytes) ==
    LET logOutReasonCode == ReadBytes(bytes, 1) IN IF ~logOutReasonCode.ok THEN Fail ELSE
    Ok([ logOutReasonCode |-> logOutReasonCode.value ], logOutReasonCode.rest)

ZeroLogoutMessage ==
    [ logOutReasonCode |-> [i \in 1 .. 1 |-> 0] ]

(* Logout Message at zero, then each field in turn at the values it is checked at *)
CheckedLogoutMessage ==
    { ZeroLogoutMessage }
        \cup { [ZeroLogoutMessage EXCEPT !.logOutReasonCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Technical Reject Message: 17 bytes                                      *)
(***************************************************************************)

TechnicalRejectMessage ==
    [ oegOutToMemberOptional              : Sample(8),
      rejectedClientMessageSequenceNumber : Sample(4),
      rejectedMessage                     : Sample(1),
      errorCode                           : Sample(2),
      rejectedMessageId                   : Sample(2) ]

EncodeTechnicalRejectMessage(message) ==
    message.oegOutToMemberOptional
        \o message.rejectedClientMessageSequenceNumber
        \o message.rejectedMessage
        \o message.errorCode
        \o message.rejectedMessageId

DecodeTechnicalRejectMessage(bytes) ==
    LET oegOutToMemberOptional == ReadBytes(bytes, 8) IN IF ~oegOutToMemberOptional.ok THEN Fail ELSE
    LET rejectedClientMessageSequenceNumber == ReadBytes(oegOutToMemberOptional.rest, 4) IN IF ~rejectedClientMessageSequenceNumber.ok THEN Fail ELSE
    LET rejectedMessage == ReadBytes(rejectedClientMessageSequenceNumber.rest, 1) IN IF ~rejectedMessage.ok THEN Fail ELSE
    LET errorCode == ReadBytes(rejectedMessage.rest, 2) IN IF ~errorCode.ok THEN Fail ELSE
    LET rejectedMessageId == ReadBytes(errorCode.rest, 2) IN IF ~rejectedMessageId.ok THEN Fail ELSE
    Ok([ oegOutToMemberOptional              |-> oegOutToMemberOptional.value,
         rejectedClientMessageSequenceNumber |-> rejectedClientMessageSequenceNumber.value,
         rejectedMessage                     |-> rejectedMessage.value,
         errorCode                           |-> errorCode.value,
         rejectedMessageId                   |-> rejectedMessageId.value ], rejectedMessageId.rest)

ZeroTechnicalRejectMessage ==
    [ oegOutToMemberOptional              |-> [i \in 1 .. 8 |-> 0],
      rejectedClientMessageSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      rejectedMessage                     |-> [i \in 1 .. 1 |-> 0],
      errorCode                           |-> [i \in 1 .. 2 |-> 0],
      rejectedMessageId                   |-> [i \in 1 .. 2 |-> 0] ]

(* Technical Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedTechnicalRejectMessage ==
    { ZeroTechnicalRejectMessage }
        \cup { [ZeroTechnicalRejectMessage EXCEPT !.oegOutToMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroTechnicalRejectMessage EXCEPT !.rejectedClientMessageSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTechnicalRejectMessage EXCEPT !.rejectedMessage = one] : one \in Sample(1) }
        \cup { [ZeroTechnicalRejectMessage EXCEPT !.errorCode = one] : one \in Sample(2) }
        \cup { [ZeroTechnicalRejectMessage EXCEPT !.rejectedMessageId = one] : one \in Sample(2) }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups6 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups6(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups6(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups6 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups6 ==
    { ZeroNotUsedGroups6 }
        \cup { [ZeroNotUsedGroups6 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups6 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Declaration Entry Message: 200 bytes                                    *)
(***************************************************************************)

DeclarationEntryMessage ==
    [ clMsgSeqNum                        : Sample(4),
      firmId                             : Sample(8),
      sendingTime                        : Sample(8),
      clientOrderId                      : Sample(8),
      operationType                      : Sample(1),
      symbolIndex                        : Sample(4),
      emm                                : Sample(1),
      enteringCounterparty               : Sample(8),
      side                               : Sample(1),
      quantityOptional                   : Sample(8),
      priceOptional                      : Sample(8),
      executionWithinFirmShortCode       : Sample(4),
      clientIdentificationShortcode      : Sample(4),
      miCofSecondaryListing              : Sample(4),
      centralisationDate                 : Sample(10),
      clearingFirmId                     : Sample(8),
      accountType                        : Sample(1),
      accountTypeCross                   : Sample(1),
      tradingCapacity                    : Sample(1),
      tradingCapacityCross               : Sample(1),
      settlementPeriod                   : Sample(1),
      settlementFlag                     : Sample(1),
      guaranteeFlag                      : Sample(1),
      mifidIndicators                    : Sample(1),
      transactionPriceType               : Sample(1),
      principalCode                      : Sample(8),
      principalCodeCross                 : Sample(8),
      startTimeVwap                      : Sample(4),
      endTimeVwap                        : Sample(4),
      grossTradeAmount                   : Sample(8),
      accountNumber                      : Sample(12),
      accountNumberCross                 : Sample(12),
      freeText                           : Sample(18),
      freeTextCross                      : Sample(18),
      investmentDecisionWFirmShortCode   : Sample(4),
      clientIdentificationShortCodeCross : Sample(4),
      notUsedGroups                      : NotUsedGroups6 ]

EncodeDeclarationEntryMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.operationType
        \o message.symbolIndex
        \o message.emm
        \o message.enteringCounterparty
        \o message.side
        \o message.quantityOptional
        \o message.priceOptional
        \o message.executionWithinFirmShortCode
        \o message.clientIdentificationShortcode
        \o message.miCofSecondaryListing
        \o message.centralisationDate
        \o message.clearingFirmId
        \o message.accountType
        \o message.accountTypeCross
        \o message.tradingCapacity
        \o message.tradingCapacityCross
        \o message.settlementPeriod
        \o message.settlementFlag
        \o message.guaranteeFlag
        \o message.mifidIndicators
        \o message.transactionPriceType
        \o message.principalCode
        \o message.principalCodeCross
        \o message.startTimeVwap
        \o message.endTimeVwap
        \o message.grossTradeAmount
        \o message.accountNumber
        \o message.accountNumberCross
        \o message.freeText
        \o message.freeTextCross
        \o message.investmentDecisionWFirmShortCode
        \o message.clientIdentificationShortCodeCross
        \o EncodeNotUsedGroups6(message.notUsedGroups)

DecodeDeclarationEntryMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET operationType == ReadBytes(clientOrderId.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(operationType.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET enteringCounterparty == ReadBytes(emm.rest, 8) IN IF ~enteringCounterparty.ok THEN Fail ELSE
    LET side == ReadBytes(enteringCounterparty.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET quantityOptional == ReadBytes(side.rest, 8) IN IF ~quantityOptional.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(quantityOptional.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET executionWithinFirmShortCode == ReadBytes(priceOptional.rest, 4) IN IF ~executionWithinFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortcode == ReadBytes(executionWithinFirmShortCode.rest, 4) IN IF ~clientIdentificationShortcode.ok THEN Fail ELSE
    LET miCofSecondaryListing == ReadBytes(clientIdentificationShortcode.rest, 4) IN IF ~miCofSecondaryListing.ok THEN Fail ELSE
    LET centralisationDate == ReadBytes(miCofSecondaryListing.rest, 10) IN IF ~centralisationDate.ok THEN Fail ELSE
    LET clearingFirmId == ReadBytes(centralisationDate.rest, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingFirmId.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET accountTypeCross == ReadBytes(accountType.rest, 1) IN IF ~accountTypeCross.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(accountTypeCross.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET tradingCapacityCross == ReadBytes(tradingCapacity.rest, 1) IN IF ~tradingCapacityCross.ok THEN Fail ELSE
    LET settlementPeriod == ReadBytes(tradingCapacityCross.rest, 1) IN IF ~settlementPeriod.ok THEN Fail ELSE
    LET settlementFlag == ReadBytes(settlementPeriod.rest, 1) IN IF ~settlementFlag.ok THEN Fail ELSE
    LET guaranteeFlag == ReadBytes(settlementFlag.rest, 1) IN IF ~guaranteeFlag.ok THEN Fail ELSE
    LET mifidIndicators == ReadBytes(guaranteeFlag.rest, 1) IN IF ~mifidIndicators.ok THEN Fail ELSE
    LET transactionPriceType == ReadBytes(mifidIndicators.rest, 1) IN IF ~transactionPriceType.ok THEN Fail ELSE
    LET principalCode == ReadBytes(transactionPriceType.rest, 8) IN IF ~principalCode.ok THEN Fail ELSE
    LET principalCodeCross == ReadBytes(principalCode.rest, 8) IN IF ~principalCodeCross.ok THEN Fail ELSE
    LET startTimeVwap == ReadBytes(principalCodeCross.rest, 4) IN IF ~startTimeVwap.ok THEN Fail ELSE
    LET endTimeVwap == ReadBytes(startTimeVwap.rest, 4) IN IF ~endTimeVwap.ok THEN Fail ELSE
    LET grossTradeAmount == ReadBytes(endTimeVwap.rest, 8) IN IF ~grossTradeAmount.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(grossTradeAmount.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET accountNumberCross == ReadBytes(accountNumber.rest, 12) IN IF ~accountNumberCross.ok THEN Fail ELSE
    LET freeText == ReadBytes(accountNumberCross.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET freeTextCross == ReadBytes(freeText.rest, 18) IN IF ~freeTextCross.ok THEN Fail ELSE
    LET investmentDecisionWFirmShortCode == ReadBytes(freeTextCross.rest, 4) IN IF ~investmentDecisionWFirmShortCode.ok THEN Fail ELSE
    LET clientIdentificationShortCodeCross == ReadBytes(investmentDecisionWFirmShortCode.rest, 4) IN IF ~clientIdentificationShortCodeCross.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups6(clientIdentificationShortCodeCross.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    Ok([ clMsgSeqNum                        |-> clMsgSeqNum.value,
         firmId                             |-> firmId.value,
         sendingTime                        |-> sendingTime.value,
         clientOrderId                      |-> clientOrderId.value,
         operationType                      |-> operationType.value,
         symbolIndex                        |-> symbolIndex.value,
         emm                                |-> emm.value,
         enteringCounterparty               |-> enteringCounterparty.value,
         side                               |-> side.value,
         quantityOptional                   |-> quantityOptional.value,
         priceOptional                      |-> priceOptional.value,
         executionWithinFirmShortCode       |-> executionWithinFirmShortCode.value,
         clientIdentificationShortcode      |-> clientIdentificationShortcode.value,
         miCofSecondaryListing              |-> miCofSecondaryListing.value,
         centralisationDate                 |-> centralisationDate.value,
         clearingFirmId                     |-> clearingFirmId.value,
         accountType                        |-> accountType.value,
         accountTypeCross                   |-> accountTypeCross.value,
         tradingCapacity                    |-> tradingCapacity.value,
         tradingCapacityCross               |-> tradingCapacityCross.value,
         settlementPeriod                   |-> settlementPeriod.value,
         settlementFlag                     |-> settlementFlag.value,
         guaranteeFlag                      |-> guaranteeFlag.value,
         mifidIndicators                    |-> mifidIndicators.value,
         transactionPriceType               |-> transactionPriceType.value,
         principalCode                      |-> principalCode.value,
         principalCodeCross                 |-> principalCodeCross.value,
         startTimeVwap                      |-> startTimeVwap.value,
         endTimeVwap                        |-> endTimeVwap.value,
         grossTradeAmount                   |-> grossTradeAmount.value,
         accountNumber                      |-> accountNumber.value,
         accountNumberCross                 |-> accountNumberCross.value,
         freeText                           |-> freeText.value,
         freeTextCross                      |-> freeTextCross.value,
         investmentDecisionWFirmShortCode   |-> investmentDecisionWFirmShortCode.value,
         clientIdentificationShortCodeCross |-> clientIdentificationShortCodeCross.value,
         notUsedGroups                      |-> notUsedGroups.value ], notUsedGroups.rest)

ZeroDeclarationEntryMessage ==
    [ clMsgSeqNum                        |-> [i \in 1 .. 4 |-> 0],
      firmId                             |-> [i \in 1 .. 8 |-> 0],
      sendingTime                        |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                      |-> [i \in 1 .. 8 |-> 0],
      operationType                      |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                        |-> [i \in 1 .. 4 |-> 0],
      emm                                |-> [i \in 1 .. 1 |-> 0],
      enteringCounterparty               |-> [i \in 1 .. 8 |-> 0],
      side                               |-> [i \in 1 .. 1 |-> 0],
      quantityOptional                   |-> [i \in 1 .. 8 |-> 0],
      priceOptional                      |-> [i \in 1 .. 8 |-> 0],
      executionWithinFirmShortCode       |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortcode      |-> [i \in 1 .. 4 |-> 0],
      miCofSecondaryListing              |-> [i \in 1 .. 4 |-> 0],
      centralisationDate                 |-> [i \in 1 .. 10 |-> 0],
      clearingFirmId                     |-> [i \in 1 .. 8 |-> 0],
      accountType                        |-> [i \in 1 .. 1 |-> 0],
      accountTypeCross                   |-> [i \in 1 .. 1 |-> 0],
      tradingCapacity                    |-> [i \in 1 .. 1 |-> 0],
      tradingCapacityCross               |-> [i \in 1 .. 1 |-> 0],
      settlementPeriod                   |-> [i \in 1 .. 1 |-> 0],
      settlementFlag                     |-> [i \in 1 .. 1 |-> 0],
      guaranteeFlag                      |-> [i \in 1 .. 1 |-> 0],
      mifidIndicators                    |-> [i \in 1 .. 1 |-> 0],
      transactionPriceType               |-> [i \in 1 .. 1 |-> 0],
      principalCode                      |-> [i \in 1 .. 8 |-> 0],
      principalCodeCross                 |-> [i \in 1 .. 8 |-> 0],
      startTimeVwap                      |-> [i \in 1 .. 4 |-> 0],
      endTimeVwap                        |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmount                   |-> [i \in 1 .. 8 |-> 0],
      accountNumber                      |-> [i \in 1 .. 12 |-> 0],
      accountNumberCross                 |-> [i \in 1 .. 12 |-> 0],
      freeText                           |-> [i \in 1 .. 18 |-> 0],
      freeTextCross                      |-> [i \in 1 .. 18 |-> 0],
      investmentDecisionWFirmShortCode   |-> [i \in 1 .. 4 |-> 0],
      clientIdentificationShortCodeCross |-> [i \in 1 .. 4 |-> 0],
      notUsedGroups                      |-> ZeroNotUsedGroups6 ]

(* Declaration Entry Message at zero, then each field in turn at the values it is checked at *)
CheckedDeclarationEntryMessage ==
    { ZeroDeclarationEntryMessage }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.enteringCounterparty = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.quantityOptional = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.executionWithinFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.clientIdentificationShortcode = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.miCofSecondaryListing = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.centralisationDate = one] : one \in Sample(10) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.accountTypeCross = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.tradingCapacityCross = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.settlementPeriod = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.settlementFlag = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.guaranteeFlag = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.mifidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.transactionPriceType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.principalCode = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.principalCodeCross = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.startTimeVwap = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.endTimeVwap = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.grossTradeAmount = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.accountNumberCross = one] : one \in Sample(12) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.freeTextCross = one] : one \in Sample(18) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.investmentDecisionWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.clientIdentificationShortCodeCross = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups6 }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups7 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups7(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups7(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups7 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups7 ==
    { ZeroNotUsedGroups7 }
        \cup { [ZeroNotUsedGroups7 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups7 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Declaration Entry Ack Message: 42 bytes                                 *)
(***************************************************************************)

DeclarationEntryAckMessage ==
    [ msgSeqNum             : Sample(4),
      firmId                : Sample(8),
      declarationIdOptional : Sample(8),
      clientOrderId         : Sample(8),
      symbolIndex           : Sample(4),
      emm                   : Sample(1),
      miCofSecondaryListing : Sample(4),
      operationType         : Sample(1),
      preMatchingType       : Sample(1),
      waiverIndicator       : Sample(1),
      notUsedGroups         : NotUsedGroups7 ]

EncodeDeclarationEntryAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.declarationIdOptional
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.miCofSecondaryListing
        \o message.operationType
        \o message.preMatchingType
        \o message.waiverIndicator
        \o EncodeNotUsedGroups7(message.notUsedGroups)

DecodeDeclarationEntryAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET declarationIdOptional == ReadBytes(firmId.rest, 8) IN IF ~declarationIdOptional.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(declarationIdOptional.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET miCofSecondaryListing == ReadBytes(emm.rest, 4) IN IF ~miCofSecondaryListing.ok THEN Fail ELSE
    LET operationType == ReadBytes(miCofSecondaryListing.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET preMatchingType == ReadBytes(operationType.rest, 1) IN IF ~preMatchingType.ok THEN Fail ELSE
    LET waiverIndicator == ReadBytes(preMatchingType.rest, 1) IN IF ~waiverIndicator.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups7(waiverIndicator.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum             |-> msgSeqNum.value,
         firmId                |-> firmId.value,
         declarationIdOptional |-> declarationIdOptional.value,
         clientOrderId         |-> clientOrderId.value,
         symbolIndex           |-> symbolIndex.value,
         emm                   |-> emm.value,
         miCofSecondaryListing |-> miCofSecondaryListing.value,
         operationType         |-> operationType.value,
         preMatchingType       |-> preMatchingType.value,
         waiverIndicator       |-> waiverIndicator.value,
         notUsedGroups         |-> notUsedGroups.value ], notUsedGroups.rest)

ZeroDeclarationEntryAckMessage ==
    [ msgSeqNum             |-> [i \in 1 .. 4 |-> 0],
      firmId                |-> [i \in 1 .. 8 |-> 0],
      declarationIdOptional |-> [i \in 1 .. 8 |-> 0],
      clientOrderId         |-> [i \in 1 .. 8 |-> 0],
      symbolIndex           |-> [i \in 1 .. 4 |-> 0],
      emm                   |-> [i \in 1 .. 1 |-> 0],
      miCofSecondaryListing |-> [i \in 1 .. 4 |-> 0],
      operationType         |-> [i \in 1 .. 1 |-> 0],
      preMatchingType       |-> [i \in 1 .. 1 |-> 0],
      waiverIndicator       |-> [i \in 1 .. 1 |-> 0],
      notUsedGroups         |-> ZeroNotUsedGroups7 ]

(* Declaration Entry Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedDeclarationEntryAckMessage ==
    { ZeroDeclarationEntryAckMessage }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.declarationIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.miCofSecondaryListing = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.preMatchingType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.waiverIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryAckMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups7 }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups8 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups8(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups8(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups8 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups8 ==
    { ZeroNotUsedGroups8 }
        \cup { [ZeroNotUsedGroups8 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups8 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Other Not Used Groups: 2 bytes                                          *)
(***************************************************************************)

OtherNotUsedGroups5 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeOtherNotUsedGroups5(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeOtherNotUsedGroups5(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroOtherNotUsedGroups5 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Other Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtherNotUsedGroups5 ==
    { ZeroOtherNotUsedGroups5 }
        \cup { [ZeroOtherNotUsedGroups5 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroOtherNotUsedGroups5 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Declaration Notice Message: 222 bytes                                   *)
(***************************************************************************)

DeclarationNoticeMessage ==
    [ msgSeqNum                : Sample(4),
      firmId                   : Sample(8),
      clientOrderIdOptional    : Sample(8),
      declarationId            : Sample(8),
      declarationStatus        : Sample(1),
      operationType            : Sample(1),
      symbolIndex              : Sample(4),
      emm                      : Sample(1),
      enteringCounterparty     : Sample(8),
      sideOptional             : Sample(1),
      quantityOptional         : Sample(8),
      priceOptional            : Sample(8),
      preMatchingType          : Sample(1),
      tradeTimeOptional        : Sample(8),
      miCofSecondaryListing    : Sample(4),
      centralisationDate       : Sample(10),
      clearingFirmId           : Sample(8),
      accountTypeOptional      : Sample(1),
      accountTypeCross         : Sample(1),
      tradingCapacityOptional  : Sample(1),
      tradingCapacityCross     : Sample(1),
      settlementFlagOptional   : Sample(1),
      settlementPeriodOptional : Sample(1),
      guaranteeFlagOptional    : Sample(1),
      transactionPriceType     : Sample(1),
      principalCode            : Sample(8),
      principalCodeCross       : Sample(8),
      startTimeVwap            : Sample(4),
      endTimeVwap              : Sample(4),
      grossTradeAmount         : Sample(8),
      accountNumber            : Sample(12),
      accountNumberCross       : Sample(12),
      freeText                 : Sample(18),
      freeTextCross            : Sample(18),
      waiverIndicator          : Sample(1),
      previousDayIndicator     : Sample(1),
      miscellaneousFeeAmount   : Sample(8),
      ccpid                    : Sample(1),
      tradeUniqueIdentifier    : Sample(16),
      notUsedGroups            : NotUsedGroups8,
      otherNotUsedGroups       : OtherNotUsedGroups5 ]

EncodeDeclarationNoticeMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.clientOrderIdOptional
        \o message.declarationId
        \o message.declarationStatus
        \o message.operationType
        \o message.symbolIndex
        \o message.emm
        \o message.enteringCounterparty
        \o message.sideOptional
        \o message.quantityOptional
        \o message.priceOptional
        \o message.preMatchingType
        \o message.tradeTimeOptional
        \o message.miCofSecondaryListing
        \o message.centralisationDate
        \o message.clearingFirmId
        \o message.accountTypeOptional
        \o message.accountTypeCross
        \o message.tradingCapacityOptional
        \o message.tradingCapacityCross
        \o message.settlementFlagOptional
        \o message.settlementPeriodOptional
        \o message.guaranteeFlagOptional
        \o message.transactionPriceType
        \o message.principalCode
        \o message.principalCodeCross
        \o message.startTimeVwap
        \o message.endTimeVwap
        \o message.grossTradeAmount
        \o message.accountNumber
        \o message.accountNumberCross
        \o message.freeText
        \o message.freeTextCross
        \o message.waiverIndicator
        \o message.previousDayIndicator
        \o message.miscellaneousFeeAmount
        \o message.ccpid
        \o message.tradeUniqueIdentifier
        \o EncodeNotUsedGroups8(message.notUsedGroups)
        \o EncodeOtherNotUsedGroups5(message.otherNotUsedGroups)

DecodeDeclarationNoticeMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET clientOrderIdOptional == ReadBytes(firmId.rest, 8) IN IF ~clientOrderIdOptional.ok THEN Fail ELSE
    LET declarationId == ReadBytes(clientOrderIdOptional.rest, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET declarationStatus == ReadBytes(declarationId.rest, 1) IN IF ~declarationStatus.ok THEN Fail ELSE
    LET operationType == ReadBytes(declarationStatus.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(operationType.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET enteringCounterparty == ReadBytes(emm.rest, 8) IN IF ~enteringCounterparty.ok THEN Fail ELSE
    LET sideOptional == ReadBytes(enteringCounterparty.rest, 1) IN IF ~sideOptional.ok THEN Fail ELSE
    LET quantityOptional == ReadBytes(sideOptional.rest, 8) IN IF ~quantityOptional.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(quantityOptional.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET preMatchingType == ReadBytes(priceOptional.rest, 1) IN IF ~preMatchingType.ok THEN Fail ELSE
    LET tradeTimeOptional == ReadBytes(preMatchingType.rest, 8) IN IF ~tradeTimeOptional.ok THEN Fail ELSE
    LET miCofSecondaryListing == ReadBytes(tradeTimeOptional.rest, 4) IN IF ~miCofSecondaryListing.ok THEN Fail ELSE
    LET centralisationDate == ReadBytes(miCofSecondaryListing.rest, 10) IN IF ~centralisationDate.ok THEN Fail ELSE
    LET clearingFirmId == ReadBytes(centralisationDate.rest, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET accountTypeOptional == ReadBytes(clearingFirmId.rest, 1) IN IF ~accountTypeOptional.ok THEN Fail ELSE
    LET accountTypeCross == ReadBytes(accountTypeOptional.rest, 1) IN IF ~accountTypeCross.ok THEN Fail ELSE
    LET tradingCapacityOptional == ReadBytes(accountTypeCross.rest, 1) IN IF ~tradingCapacityOptional.ok THEN Fail ELSE
    LET tradingCapacityCross == ReadBytes(tradingCapacityOptional.rest, 1) IN IF ~tradingCapacityCross.ok THEN Fail ELSE
    LET settlementFlagOptional == ReadBytes(tradingCapacityCross.rest, 1) IN IF ~settlementFlagOptional.ok THEN Fail ELSE
    LET settlementPeriodOptional == ReadBytes(settlementFlagOptional.rest, 1) IN IF ~settlementPeriodOptional.ok THEN Fail ELSE
    LET guaranteeFlagOptional == ReadBytes(settlementPeriodOptional.rest, 1) IN IF ~guaranteeFlagOptional.ok THEN Fail ELSE
    LET transactionPriceType == ReadBytes(guaranteeFlagOptional.rest, 1) IN IF ~transactionPriceType.ok THEN Fail ELSE
    LET principalCode == ReadBytes(transactionPriceType.rest, 8) IN IF ~principalCode.ok THEN Fail ELSE
    LET principalCodeCross == ReadBytes(principalCode.rest, 8) IN IF ~principalCodeCross.ok THEN Fail ELSE
    LET startTimeVwap == ReadBytes(principalCodeCross.rest, 4) IN IF ~startTimeVwap.ok THEN Fail ELSE
    LET endTimeVwap == ReadBytes(startTimeVwap.rest, 4) IN IF ~endTimeVwap.ok THEN Fail ELSE
    LET grossTradeAmount == ReadBytes(endTimeVwap.rest, 8) IN IF ~grossTradeAmount.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(grossTradeAmount.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET accountNumberCross == ReadBytes(accountNumber.rest, 12) IN IF ~accountNumberCross.ok THEN Fail ELSE
    LET freeText == ReadBytes(accountNumberCross.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET freeTextCross == ReadBytes(freeText.rest, 18) IN IF ~freeTextCross.ok THEN Fail ELSE
    LET waiverIndicator == ReadBytes(freeTextCross.rest, 1) IN IF ~waiverIndicator.ok THEN Fail ELSE
    LET previousDayIndicator == ReadBytes(waiverIndicator.rest, 1) IN IF ~previousDayIndicator.ok THEN Fail ELSE
    LET miscellaneousFeeAmount == ReadBytes(previousDayIndicator.rest, 8) IN IF ~miscellaneousFeeAmount.ok THEN Fail ELSE
    LET ccpid == ReadBytes(miscellaneousFeeAmount.rest, 1) IN IF ~ccpid.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(ccpid.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups8(tradeUniqueIdentifier.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    LET otherNotUsedGroups == DecodeOtherNotUsedGroups5(notUsedGroups.rest) IN IF ~otherNotUsedGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                |-> msgSeqNum.value,
         firmId                   |-> firmId.value,
         clientOrderIdOptional    |-> clientOrderIdOptional.value,
         declarationId            |-> declarationId.value,
         declarationStatus        |-> declarationStatus.value,
         operationType            |-> operationType.value,
         symbolIndex              |-> symbolIndex.value,
         emm                      |-> emm.value,
         enteringCounterparty     |-> enteringCounterparty.value,
         sideOptional             |-> sideOptional.value,
         quantityOptional         |-> quantityOptional.value,
         priceOptional            |-> priceOptional.value,
         preMatchingType          |-> preMatchingType.value,
         tradeTimeOptional        |-> tradeTimeOptional.value,
         miCofSecondaryListing    |-> miCofSecondaryListing.value,
         centralisationDate       |-> centralisationDate.value,
         clearingFirmId           |-> clearingFirmId.value,
         accountTypeOptional      |-> accountTypeOptional.value,
         accountTypeCross         |-> accountTypeCross.value,
         tradingCapacityOptional  |-> tradingCapacityOptional.value,
         tradingCapacityCross     |-> tradingCapacityCross.value,
         settlementFlagOptional   |-> settlementFlagOptional.value,
         settlementPeriodOptional |-> settlementPeriodOptional.value,
         guaranteeFlagOptional    |-> guaranteeFlagOptional.value,
         transactionPriceType     |-> transactionPriceType.value,
         principalCode            |-> principalCode.value,
         principalCodeCross       |-> principalCodeCross.value,
         startTimeVwap            |-> startTimeVwap.value,
         endTimeVwap              |-> endTimeVwap.value,
         grossTradeAmount         |-> grossTradeAmount.value,
         accountNumber            |-> accountNumber.value,
         accountNumberCross       |-> accountNumberCross.value,
         freeText                 |-> freeText.value,
         freeTextCross            |-> freeTextCross.value,
         waiverIndicator          |-> waiverIndicator.value,
         previousDayIndicator     |-> previousDayIndicator.value,
         miscellaneousFeeAmount   |-> miscellaneousFeeAmount.value,
         ccpid                    |-> ccpid.value,
         tradeUniqueIdentifier    |-> tradeUniqueIdentifier.value,
         notUsedGroups            |-> notUsedGroups.value,
         otherNotUsedGroups       |-> otherNotUsedGroups.value ], otherNotUsedGroups.rest)

ZeroDeclarationNoticeMessage ==
    [ msgSeqNum                |-> [i \in 1 .. 4 |-> 0],
      firmId                   |-> [i \in 1 .. 8 |-> 0],
      clientOrderIdOptional    |-> [i \in 1 .. 8 |-> 0],
      declarationId            |-> [i \in 1 .. 8 |-> 0],
      declarationStatus        |-> [i \in 1 .. 1 |-> 0],
      operationType            |-> [i \in 1 .. 1 |-> 0],
      symbolIndex              |-> [i \in 1 .. 4 |-> 0],
      emm                      |-> [i \in 1 .. 1 |-> 0],
      enteringCounterparty     |-> [i \in 1 .. 8 |-> 0],
      sideOptional             |-> [i \in 1 .. 1 |-> 0],
      quantityOptional         |-> [i \in 1 .. 8 |-> 0],
      priceOptional            |-> [i \in 1 .. 8 |-> 0],
      preMatchingType          |-> [i \in 1 .. 1 |-> 0],
      tradeTimeOptional        |-> [i \in 1 .. 8 |-> 0],
      miCofSecondaryListing    |-> [i \in 1 .. 4 |-> 0],
      centralisationDate       |-> [i \in 1 .. 10 |-> 0],
      clearingFirmId           |-> [i \in 1 .. 8 |-> 0],
      accountTypeOptional      |-> [i \in 1 .. 1 |-> 0],
      accountTypeCross         |-> [i \in 1 .. 1 |-> 0],
      tradingCapacityOptional  |-> [i \in 1 .. 1 |-> 0],
      tradingCapacityCross     |-> [i \in 1 .. 1 |-> 0],
      settlementFlagOptional   |-> [i \in 1 .. 1 |-> 0],
      settlementPeriodOptional |-> [i \in 1 .. 1 |-> 0],
      guaranteeFlagOptional    |-> [i \in 1 .. 1 |-> 0],
      transactionPriceType     |-> [i \in 1 .. 1 |-> 0],
      principalCode            |-> [i \in 1 .. 8 |-> 0],
      principalCodeCross       |-> [i \in 1 .. 8 |-> 0],
      startTimeVwap            |-> [i \in 1 .. 4 |-> 0],
      endTimeVwap              |-> [i \in 1 .. 4 |-> 0],
      grossTradeAmount         |-> [i \in 1 .. 8 |-> 0],
      accountNumber            |-> [i \in 1 .. 12 |-> 0],
      accountNumberCross       |-> [i \in 1 .. 12 |-> 0],
      freeText                 |-> [i \in 1 .. 18 |-> 0],
      freeTextCross            |-> [i \in 1 .. 18 |-> 0],
      waiverIndicator          |-> [i \in 1 .. 1 |-> 0],
      previousDayIndicator     |-> [i \in 1 .. 1 |-> 0],
      miscellaneousFeeAmount   |-> [i \in 1 .. 8 |-> 0],
      ccpid                    |-> [i \in 1 .. 1 |-> 0],
      tradeUniqueIdentifier    |-> [i \in 1 .. 16 |-> 0],
      notUsedGroups            |-> ZeroNotUsedGroups8,
      otherNotUsedGroups       |-> ZeroOtherNotUsedGroups5 ]

(* Declaration Notice Message at zero, then each field in turn at the values it is checked at *)
CheckedDeclarationNoticeMessage ==
    { ZeroDeclarationNoticeMessage }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.clientOrderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.declarationStatus = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.enteringCounterparty = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.sideOptional = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.quantityOptional = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.preMatchingType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.tradeTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.miCofSecondaryListing = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.centralisationDate = one] : one \in Sample(10) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.accountTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.accountTypeCross = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.tradingCapacityOptional = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.tradingCapacityCross = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.settlementFlagOptional = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.settlementPeriodOptional = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.guaranteeFlagOptional = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.transactionPriceType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.principalCode = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.principalCodeCross = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.startTimeVwap = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.endTimeVwap = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.grossTradeAmount = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.accountNumberCross = one] : one \in Sample(12) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.freeTextCross = one] : one \in Sample(18) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.waiverIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.previousDayIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.miscellaneousFeeAmount = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.ccpid = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups8 }
        \cup { [ZeroDeclarationNoticeMessage EXCEPT !.otherNotUsedGroups = one] : one \in CheckedOtherNotUsedGroups5 }

(***************************************************************************)
(* Declaration Cancel And Refusal Message: 58 bytes                        *)
(***************************************************************************)

DeclarationCancelAndRefusalMessage ==
    [ clMsgSeqNum           : Sample(4),
      firmId                : Sample(8),
      sendingTime           : Sample(8),
      clientOrderId         : Sample(8),
      symbolIndex           : Sample(4),
      emm                   : Sample(1),
      declarationId         : Sample(8),
      actionType            : Sample(1),
      tradeUniqueIdentifier : Sample(16) ]

EncodeDeclarationCancelAndRefusalMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.declarationId
        \o message.actionType
        \o message.tradeUniqueIdentifier

DecodeDeclarationCancelAndRefusalMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET declarationId == ReadBytes(emm.rest, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET actionType == ReadBytes(declarationId.rest, 1) IN IF ~actionType.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(actionType.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    Ok([ clMsgSeqNum           |-> clMsgSeqNum.value,
         firmId                |-> firmId.value,
         sendingTime           |-> sendingTime.value,
         clientOrderId         |-> clientOrderId.value,
         symbolIndex           |-> symbolIndex.value,
         emm                   |-> emm.value,
         declarationId         |-> declarationId.value,
         actionType            |-> actionType.value,
         tradeUniqueIdentifier |-> tradeUniqueIdentifier.value ], tradeUniqueIdentifier.rest)

ZeroDeclarationCancelAndRefusalMessage ==
    [ clMsgSeqNum           |-> [i \in 1 .. 4 |-> 0],
      firmId                |-> [i \in 1 .. 8 |-> 0],
      sendingTime           |-> [i \in 1 .. 8 |-> 0],
      clientOrderId         |-> [i \in 1 .. 8 |-> 0],
      symbolIndex           |-> [i \in 1 .. 4 |-> 0],
      emm                   |-> [i \in 1 .. 1 |-> 0],
      declarationId         |-> [i \in 1 .. 8 |-> 0],
      actionType            |-> [i \in 1 .. 1 |-> 0],
      tradeUniqueIdentifier |-> [i \in 1 .. 16 |-> 0] ]

(* Declaration Cancel And Refusal Message at zero, then each field in turn at the values it is checked at *)
CheckedDeclarationCancelAndRefusalMessage ==
    { ZeroDeclarationCancelAndRefusalMessage }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.actionType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationCancelAndRefusalMessage EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }

(***************************************************************************)
(* Fund Price Input Message: 42 bytes                                      *)
(***************************************************************************)

FundPriceInputMessage ==
    [ clMsgSeqNum     : Sample(4),
      firmId          : Sample(8),
      sendingTime     : Sample(8),
      clientOrderId   : Sample(8),
      symbolIndex     : Sample(4),
      emm             : Sample(1),
      price           : Sample(8),
      bypassIndicator : Sample(1) ]

EncodeFundPriceInputMessage(message) ==
    message.clMsgSeqNum
        \o message.firmId
        \o message.sendingTime
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.price
        \o message.bypassIndicator

DecodeFundPriceInputMessage(bytes) ==
    LET clMsgSeqNum == ReadBytes(bytes, 4) IN IF ~clMsgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(clMsgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(firmId.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(sendingTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET price == ReadBytes(emm.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET bypassIndicator == ReadBytes(price.rest, 1) IN IF ~bypassIndicator.ok THEN Fail ELSE
    Ok([ clMsgSeqNum     |-> clMsgSeqNum.value,
         firmId          |-> firmId.value,
         sendingTime     |-> sendingTime.value,
         clientOrderId   |-> clientOrderId.value,
         symbolIndex     |-> symbolIndex.value,
         emm             |-> emm.value,
         price           |-> price.value,
         bypassIndicator |-> bypassIndicator.value ], bypassIndicator.rest)

ZeroFundPriceInputMessage ==
    [ clMsgSeqNum     |-> [i \in 1 .. 4 |-> 0],
      firmId          |-> [i \in 1 .. 8 |-> 0],
      sendingTime     |-> [i \in 1 .. 8 |-> 0],
      clientOrderId   |-> [i \in 1 .. 8 |-> 0],
      symbolIndex     |-> [i \in 1 .. 4 |-> 0],
      emm             |-> [i \in 1 .. 1 |-> 0],
      price           |-> [i \in 1 .. 8 |-> 0],
      bypassIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Fund Price Input Message at zero, then each field in turn at the values it is checked at *)
CheckedFundPriceInputMessage ==
    { ZeroFundPriceInputMessage }
        \cup { [ZeroFundPriceInputMessage EXCEPT !.clMsgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroFundPriceInputMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroFundPriceInputMessage EXCEPT !.sendingTime = one] : one \in Sample(8) }
        \cup { [ZeroFundPriceInputMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroFundPriceInputMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroFundPriceInputMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroFundPriceInputMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroFundPriceInputMessage EXCEPT !.bypassIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Fund Price Input Ack Message: 34 bytes                                  *)
(***************************************************************************)

FundPriceInputAckMessage ==
    [ msgSeqNum       : Sample(4),
      firmId          : Sample(8),
      clientOrderId   : Sample(8),
      symbolIndex     : Sample(4),
      emm             : Sample(1),
      price           : Sample(8),
      bypassIndicator : Sample(1) ]

EncodeFundPriceInputAckMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emm
        \o message.price
        \o message.bypassIndicator

DecodeFundPriceInputAckMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(firmId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET price == ReadBytes(emm.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET bypassIndicator == ReadBytes(price.rest, 1) IN IF ~bypassIndicator.ok THEN Fail ELSE
    Ok([ msgSeqNum       |-> msgSeqNum.value,
         firmId          |-> firmId.value,
         clientOrderId   |-> clientOrderId.value,
         symbolIndex     |-> symbolIndex.value,
         emm             |-> emm.value,
         price           |-> price.value,
         bypassIndicator |-> bypassIndicator.value ], bypassIndicator.rest)

ZeroFundPriceInputAckMessage ==
    [ msgSeqNum       |-> [i \in 1 .. 4 |-> 0],
      firmId          |-> [i \in 1 .. 8 |-> 0],
      clientOrderId   |-> [i \in 1 .. 8 |-> 0],
      symbolIndex     |-> [i \in 1 .. 4 |-> 0],
      emm             |-> [i \in 1 .. 1 |-> 0],
      price           |-> [i \in 1 .. 8 |-> 0],
      bypassIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Fund Price Input Ack Message at zero, then each field in turn at the values it is checked at *)
CheckedFundPriceInputAckMessage ==
    { ZeroFundPriceInputAckMessage }
        \cup { [ZeroFundPriceInputAckMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroFundPriceInputAckMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroFundPriceInputAckMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroFundPriceInputAckMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroFundPriceInputAckMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroFundPriceInputAckMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroFundPriceInputAckMessage EXCEPT !.bypassIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Not Used Groups: 2 bytes                                                *)
(***************************************************************************)

NotUsedGroups9 ==
    [ blockLengthShort : 0 .. 255,
      numInGroup       : 0 .. 255 ]

EncodeNotUsedGroups9(message) ==
    EncodeUIntBE(message.blockLengthShort, 1)
        \o EncodeUIntBE(message.numInGroup, 1)

DecodeNotUsedGroups9(bytes) ==
    LET blockLengthShort == ReadUIntBE(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         numInGroup       |-> numInGroup.value ], numInGroup.rest)

ZeroNotUsedGroups9 ==
    [ blockLengthShort |-> 0,
      numInGroup       |-> 0 ]

(* Not Used Groups at zero, then each field in turn at the values it is checked at *)
CheckedNotUsedGroups9 ==
    { ZeroNotUsedGroups9 }
        \cup { [ZeroNotUsedGroups9 EXCEPT !.blockLengthShort = one] : one \in {0, 1, 255} }
        \cup { [ZeroNotUsedGroups9 EXCEPT !.numInGroup = one] : one \in {0, 1, 255} }

(***************************************************************************)
(* Declaration Entry Reject Message: 37 bytes                              *)
(***************************************************************************)

DeclarationEntryRejectMessage ==
    [ msgSeqNum             : Sample(4),
      firmId                : Sample(8),
      clientOrderId         : Sample(8),
      symbolIndex           : Sample(4),
      emmOptional           : Sample(1),
      miCofSecondaryListing : Sample(4),
      operationType         : Sample(1),
      errorCode             : Sample(2),
      rejectedMessage       : Sample(1),
      rejectedMessageId     : Sample(2),
      notUsedGroups         : NotUsedGroups9 ]

EncodeDeclarationEntryRejectMessage(message) ==
    message.msgSeqNum
        \o message.firmId
        \o message.clientOrderId
        \o message.symbolIndex
        \o message.emmOptional
        \o message.miCofSecondaryListing
        \o message.operationType
        \o message.errorCode
        \o message.rejectedMessage
        \o message.rejectedMessageId
        \o EncodeNotUsedGroups9(message.notUsedGroups)

DecodeDeclarationEntryRejectMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET firmId == ReadBytes(msgSeqNum.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(firmId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(clientOrderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emmOptional == ReadBytes(symbolIndex.rest, 1) IN IF ~emmOptional.ok THEN Fail ELSE
    LET miCofSecondaryListing == ReadBytes(emmOptional.rest, 4) IN IF ~miCofSecondaryListing.ok THEN Fail ELSE
    LET operationType == ReadBytes(miCofSecondaryListing.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET errorCode == ReadBytes(operationType.rest, 2) IN IF ~errorCode.ok THEN Fail ELSE
    LET rejectedMessage == ReadBytes(errorCode.rest, 1) IN IF ~rejectedMessage.ok THEN Fail ELSE
    LET rejectedMessageId == ReadBytes(rejectedMessage.rest, 2) IN IF ~rejectedMessageId.ok THEN Fail ELSE
    LET notUsedGroups == DecodeNotUsedGroups9(rejectedMessageId.rest) IN IF ~notUsedGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum             |-> msgSeqNum.value,
         firmId                |-> firmId.value,
         clientOrderId         |-> clientOrderId.value,
         symbolIndex           |-> symbolIndex.value,
         emmOptional           |-> emmOptional.value,
         miCofSecondaryListing |-> miCofSecondaryListing.value,
         operationType         |-> operationType.value,
         errorCode             |-> errorCode.value,
         rejectedMessage       |-> rejectedMessage.value,
         rejectedMessageId     |-> rejectedMessageId.value,
         notUsedGroups         |-> notUsedGroups.value ], notUsedGroups.rest)

ZeroDeclarationEntryRejectMessage ==
    [ msgSeqNum             |-> [i \in 1 .. 4 |-> 0],
      firmId                |-> [i \in 1 .. 8 |-> 0],
      clientOrderId         |-> [i \in 1 .. 8 |-> 0],
      symbolIndex           |-> [i \in 1 .. 4 |-> 0],
      emmOptional           |-> [i \in 1 .. 1 |-> 0],
      miCofSecondaryListing |-> [i \in 1 .. 4 |-> 0],
      operationType         |-> [i \in 1 .. 1 |-> 0],
      errorCode             |-> [i \in 1 .. 2 |-> 0],
      rejectedMessage       |-> [i \in 1 .. 1 |-> 0],
      rejectedMessageId     |-> [i \in 1 .. 2 |-> 0],
      notUsedGroups         |-> ZeroNotUsedGroups9 ]

(* Declaration Entry Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedDeclarationEntryRejectMessage ==
    { ZeroDeclarationEntryRejectMessage }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.emmOptional = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.miCofSecondaryListing = one] : one \in Sample(4) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.errorCode = one] : one \in Sample(2) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.rejectedMessage = one] : one \in Sample(1) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.rejectedMessageId = one] : one \in Sample(2) }
        \cup { [ZeroDeclarationEntryRejectMessage EXCEPT !.notUsedGroups = one] : one \in CheckedNotUsedGroups9 }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

NewOrderMessageCode == 1  \* 0x01
AckMessageCode == 3  \* 0x03
FillMessageCode == 4  \* 0x04
KillMessageCode == 5  \* 0x05
CancelReplaceMessageCode == 6  \* 0x06
RejectMessageCode == 7  \* 0x07
QuotesMessageCode == 8  \* 0x08
QuoteAckMessageCode == 9  \* 0x09
QuoteRequestMessageCode == 10  \* 0x0a
CancelRequestMessageCode == 12  \* 0x0c
MassCancelMessageCode == 13  \* 0x0d
MassCancelAckMessageCode == 14  \* 0x0e
OpenOrderRequestMessageCode == 15  \* 0x0f
OwnershipRequestAckMessageCode == 17  \* 0x11
OwnershipRequestMessageCode == 18  \* 0x12
TradeBustNotificationMessageCode == 19  \* 0x13
CollarBreachConfirmationMessageCode == 20  \* 0x14
PriceInputMessageCode == 28  \* 0x1c
LiquidityProviderCommandMessageCode == 32  \* 0x20
AskForQuoteMessageCode == 33  \* 0x21
RequestForExecutionMessageCode == 34  \* 0x22
RfqNotificationMessageCode == 35  \* 0x23
RfqMatchingStatusMessageCode == 36  \* 0x24
RfqlpMatchingStatusMessageCode == 37  \* 0x25
UserNotificationMessageCode == 39  \* 0x27
MmSignInMessageCode == 47  \* 0x2f
MmSignInAckMessageCode == 48  \* 0x30
InstrumentSynchronizationListMessageCode == 50  \* 0x32
SynchronizationTimeMessageCode == 51  \* 0x33
SecurityDefinitionRequestMessageCode == 60  \* 0x3c
SecurityDefinitionAckMessageCode == 61  \* 0x3d
MmProtectionRequestMessageCode == 62  \* 0x3e
MmProtectionAckMessageCode == 63  \* 0x3f
NewWholesaleOrderMessageCode == 64  \* 0x40
WholesaleOrderAckMessageCode == 65  \* 0x41
RequestForImpliedExecutionMessageCode == 66  \* 0x42
CrossOrderMessageCode == 67  \* 0x43
RfqAuditMessageCode == 72  \* 0x48
WaveForLiquidityMessageCode == 73  \* 0x49
WaveForLiquidityNotificationMessageCode == 74  \* 0x4a
ClearBookMessageCode == 75  \* 0x4b
LogonMessageCode == 100  \* 0x64
LogonAckMessageCode == 101  \* 0x65
LogonRejectMessageCode == 102  \* 0x66
LogoutMessageCode == 103  \* 0x67
HeartbeatMessageCode == 106  \* 0x6a
TestRequestMessageCode == 107  \* 0x6b
TechnicalRejectMessageCode == 108  \* 0x6c
DeclarationEntryMessageCode == 40  \* 0x28
DeclarationEntryAckMessageCode == 41  \* 0x29
DeclarationNoticeMessageCode == 42  \* 0x2a
DeclarationCancelAndRefusalMessageCode == 43  \* 0x2b
FundPriceInputMessageCode == 44  \* 0x2c
FundPriceInputAckMessageCode == 45  \* 0x2d
DeclarationEntryRejectMessageCode == 46  \* 0x2e

Payload ==
    [ tag : {NewOrderMessageCode}, body : NewOrderMessage ]
        \cup [ tag : {AckMessageCode}, body : AckMessage ]
        \cup [ tag : {FillMessageCode}, body : FillMessage ]
        \cup [ tag : {KillMessageCode}, body : KillMessage ]
        \cup [ tag : {CancelReplaceMessageCode}, body : CancelReplaceMessage ]
        \cup [ tag : {RejectMessageCode}, body : RejectMessage ]
        \cup [ tag : {QuotesMessageCode}, body : QuotesMessage ]
        \cup [ tag : {QuoteAckMessageCode}, body : QuoteAckMessage ]
        \cup [ tag : {QuoteRequestMessageCode}, body : QuoteRequestMessage ]
        \cup [ tag : {CancelRequestMessageCode}, body : CancelRequestMessage ]
        \cup [ tag : {MassCancelMessageCode}, body : MassCancelMessage ]
        \cup [ tag : {MassCancelAckMessageCode}, body : MassCancelAckMessage ]
        \cup [ tag : {OpenOrderRequestMessageCode}, body : OpenOrderRequestMessage ]
        \cup [ tag : {OwnershipRequestAckMessageCode}, body : OwnershipRequestAckMessage ]
        \cup [ tag : {OwnershipRequestMessageCode}, body : OwnershipRequestMessage ]
        \cup [ tag : {TradeBustNotificationMessageCode}, body : TradeBustNotificationMessage ]
        \cup [ tag : {CollarBreachConfirmationMessageCode}, body : CollarBreachConfirmationMessage ]
        \cup [ tag : {PriceInputMessageCode}, body : PriceInputMessage ]
        \cup [ tag : {LiquidityProviderCommandMessageCode}, body : LiquidityProviderCommandMessage ]
        \cup [ tag : {AskForQuoteMessageCode}, body : AskForQuoteMessage ]
        \cup [ tag : {RequestForExecutionMessageCode}, body : RequestForExecutionMessage ]
        \cup [ tag : {RfqNotificationMessageCode}, body : RfqNotificationMessage ]
        \cup [ tag : {RfqMatchingStatusMessageCode}, body : RfqMatchingStatusMessage ]
        \cup [ tag : {RfqlpMatchingStatusMessageCode}, body : RfqlpMatchingStatusMessage ]
        \cup [ tag : {UserNotificationMessageCode}, body : UserNotificationMessage ]
        \cup [ tag : {MmSignInMessageCode}, body : MmSignInMessage ]
        \cup [ tag : {MmSignInAckMessageCode}, body : MmSignInAckMessage ]
        \cup [ tag : {InstrumentSynchronizationListMessageCode}, body : InstrumentSynchronizationListMessage ]
        \cup [ tag : {SynchronizationTimeMessageCode}, body : SynchronizationTimeMessage ]
        \cup [ tag : {SecurityDefinitionRequestMessageCode}, body : SecurityDefinitionRequestMessage ]
        \cup [ tag : {SecurityDefinitionAckMessageCode}, body : SecurityDefinitionAckMessage ]
        \cup [ tag : {MmProtectionRequestMessageCode}, body : MmProtectionRequestMessage ]
        \cup [ tag : {MmProtectionAckMessageCode}, body : MmProtectionAckMessage ]
        \cup [ tag : {NewWholesaleOrderMessageCode}, body : NewWholesaleOrderMessage ]
        \cup [ tag : {WholesaleOrderAckMessageCode}, body : WholesaleOrderAckMessage ]
        \cup [ tag : {RequestForImpliedExecutionMessageCode}, body : RequestForImpliedExecutionMessage ]
        \cup [ tag : {CrossOrderMessageCode}, body : CrossOrderMessage ]
        \cup [ tag : {RfqAuditMessageCode}, body : RfqAuditMessage ]
        \cup [ tag : {WaveForLiquidityMessageCode}, body : WaveForLiquidityMessage ]
        \cup [ tag : {WaveForLiquidityNotificationMessageCode}, body : WaveForLiquidityNotificationMessage ]
        \cup [ tag : {ClearBookMessageCode}, body : ClearBookMessage ]
        \cup [ tag : {LogonMessageCode}, body : LogonMessage ]
        \cup [ tag : {LogonAckMessageCode}, body : LogonAckMessage ]
        \cup [ tag : {LogonRejectMessageCode}, body : LogonRejectMessage ]
        \cup [ tag : {LogoutMessageCode}, body : LogoutMessage ]
        \cup [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {TestRequestMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {TechnicalRejectMessageCode}, body : TechnicalRejectMessage ]
        \cup [ tag : {DeclarationEntryMessageCode}, body : DeclarationEntryMessage ]
        \cup [ tag : {DeclarationEntryAckMessageCode}, body : DeclarationEntryAckMessage ]
        \cup [ tag : {DeclarationNoticeMessageCode}, body : DeclarationNoticeMessage ]
        \cup [ tag : {DeclarationCancelAndRefusalMessageCode}, body : DeclarationCancelAndRefusalMessage ]
        \cup [ tag : {FundPriceInputMessageCode}, body : FundPriceInputMessage ]
        \cup [ tag : {FundPriceInputAckMessageCode}, body : FundPriceInputAckMessage ]
        \cup [ tag : {DeclarationEntryRejectMessageCode}, body : DeclarationEntryRejectMessage ]

EncodePayload(message) ==
    CASE message.tag = NewOrderMessageCode -> EncodeNewOrderMessage(message.body)
      [] message.tag = AckMessageCode -> EncodeAckMessage(message.body)
      [] message.tag = FillMessageCode -> EncodeFillMessage(message.body)
      [] message.tag = KillMessageCode -> EncodeKillMessage(message.body)
      [] message.tag = CancelReplaceMessageCode -> EncodeCancelReplaceMessage(message.body)
      [] message.tag = RejectMessageCode -> EncodeRejectMessage(message.body)
      [] message.tag = QuotesMessageCode -> EncodeQuotesMessage(message.body)
      [] message.tag = QuoteAckMessageCode -> EncodeQuoteAckMessage(message.body)
      [] message.tag = QuoteRequestMessageCode -> EncodeQuoteRequestMessage(message.body)
      [] message.tag = CancelRequestMessageCode -> EncodeCancelRequestMessage(message.body)
      [] message.tag = MassCancelMessageCode -> EncodeMassCancelMessage(message.body)
      [] message.tag = MassCancelAckMessageCode -> EncodeMassCancelAckMessage(message.body)
      [] message.tag = OpenOrderRequestMessageCode -> EncodeOpenOrderRequestMessage(message.body)
      [] message.tag = OwnershipRequestAckMessageCode -> EncodeOwnershipRequestAckMessage(message.body)
      [] message.tag = OwnershipRequestMessageCode -> EncodeOwnershipRequestMessage(message.body)
      [] message.tag = TradeBustNotificationMessageCode -> EncodeTradeBustNotificationMessage(message.body)
      [] message.tag = CollarBreachConfirmationMessageCode -> EncodeCollarBreachConfirmationMessage(message.body)
      [] message.tag = PriceInputMessageCode -> EncodePriceInputMessage(message.body)
      [] message.tag = LiquidityProviderCommandMessageCode -> EncodeLiquidityProviderCommandMessage(message.body)
      [] message.tag = AskForQuoteMessageCode -> EncodeAskForQuoteMessage(message.body)
      [] message.tag = RequestForExecutionMessageCode -> EncodeRequestForExecutionMessage(message.body)
      [] message.tag = RfqNotificationMessageCode -> EncodeRfqNotificationMessage(message.body)
      [] message.tag = RfqMatchingStatusMessageCode -> EncodeRfqMatchingStatusMessage(message.body)
      [] message.tag = RfqlpMatchingStatusMessageCode -> EncodeRfqlpMatchingStatusMessage(message.body)
      [] message.tag = UserNotificationMessageCode -> EncodeUserNotificationMessage(message.body)
      [] message.tag = MmSignInMessageCode -> EncodeMmSignInMessage(message.body)
      [] message.tag = MmSignInAckMessageCode -> EncodeMmSignInAckMessage(message.body)
      [] message.tag = InstrumentSynchronizationListMessageCode -> EncodeInstrumentSynchronizationListMessage(message.body)
      [] message.tag = SynchronizationTimeMessageCode -> EncodeSynchronizationTimeMessage(message.body)
      [] message.tag = SecurityDefinitionRequestMessageCode -> EncodeSecurityDefinitionRequestMessage(message.body)
      [] message.tag = SecurityDefinitionAckMessageCode -> EncodeSecurityDefinitionAckMessage(message.body)
      [] message.tag = MmProtectionRequestMessageCode -> EncodeMmProtectionRequestMessage(message.body)
      [] message.tag = MmProtectionAckMessageCode -> EncodeMmProtectionAckMessage(message.body)
      [] message.tag = NewWholesaleOrderMessageCode -> EncodeNewWholesaleOrderMessage(message.body)
      [] message.tag = WholesaleOrderAckMessageCode -> EncodeWholesaleOrderAckMessage(message.body)
      [] message.tag = RequestForImpliedExecutionMessageCode -> EncodeRequestForImpliedExecutionMessage(message.body)
      [] message.tag = CrossOrderMessageCode -> EncodeCrossOrderMessage(message.body)
      [] message.tag = RfqAuditMessageCode -> EncodeRfqAuditMessage(message.body)
      [] message.tag = WaveForLiquidityMessageCode -> EncodeWaveForLiquidityMessage(message.body)
      [] message.tag = WaveForLiquidityNotificationMessageCode -> EncodeWaveForLiquidityNotificationMessage(message.body)
      [] message.tag = ClearBookMessageCode -> EncodeClearBookMessage(message.body)
      [] message.tag = LogonMessageCode -> EncodeLogonMessage(message.body)
      [] message.tag = LogonAckMessageCode -> EncodeLogonAckMessage(message.body)
      [] message.tag = LogonRejectMessageCode -> EncodeLogonRejectMessage(message.body)
      [] message.tag = LogoutMessageCode -> EncodeLogoutMessage(message.body)
      [] message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = TestRequestMessageCode -> << >>
      [] message.tag = TechnicalRejectMessageCode -> EncodeTechnicalRejectMessage(message.body)
      [] message.tag = DeclarationEntryMessageCode -> EncodeDeclarationEntryMessage(message.body)
      [] message.tag = DeclarationEntryAckMessageCode -> EncodeDeclarationEntryAckMessage(message.body)
      [] message.tag = DeclarationNoticeMessageCode -> EncodeDeclarationNoticeMessage(message.body)
      [] message.tag = DeclarationCancelAndRefusalMessageCode -> EncodeDeclarationCancelAndRefusalMessage(message.body)
      [] message.tag = FundPriceInputMessageCode -> EncodeFundPriceInputMessage(message.body)
      [] message.tag = FundPriceInputAckMessageCode -> EncodeFundPriceInputAckMessage(message.body)
      [] message.tag = DeclarationEntryRejectMessageCode -> EncodeDeclarationEntryRejectMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = NewOrderMessageCode -> DecodeNewOrderMessage(bytes)
              [] tag = AckMessageCode -> DecodeAckMessage(bytes)
              [] tag = FillMessageCode -> DecodeFillMessage(bytes)
              [] tag = KillMessageCode -> DecodeKillMessage(bytes)
              [] tag = CancelReplaceMessageCode -> DecodeCancelReplaceMessage(bytes)
              [] tag = RejectMessageCode -> DecodeRejectMessage(bytes)
              [] tag = QuotesMessageCode -> DecodeQuotesMessage(bytes)
              [] tag = QuoteAckMessageCode -> DecodeQuoteAckMessage(bytes)
              [] tag = QuoteRequestMessageCode -> DecodeQuoteRequestMessage(bytes)
              [] tag = CancelRequestMessageCode -> DecodeCancelRequestMessage(bytes)
              [] tag = MassCancelMessageCode -> DecodeMassCancelMessage(bytes)
              [] tag = MassCancelAckMessageCode -> DecodeMassCancelAckMessage(bytes)
              [] tag = OpenOrderRequestMessageCode -> DecodeOpenOrderRequestMessage(bytes)
              [] tag = OwnershipRequestAckMessageCode -> DecodeOwnershipRequestAckMessage(bytes)
              [] tag = OwnershipRequestMessageCode -> DecodeOwnershipRequestMessage(bytes)
              [] tag = TradeBustNotificationMessageCode -> DecodeTradeBustNotificationMessage(bytes)
              [] tag = CollarBreachConfirmationMessageCode -> DecodeCollarBreachConfirmationMessage(bytes)
              [] tag = PriceInputMessageCode -> DecodePriceInputMessage(bytes)
              [] tag = LiquidityProviderCommandMessageCode -> DecodeLiquidityProviderCommandMessage(bytes)
              [] tag = AskForQuoteMessageCode -> DecodeAskForQuoteMessage(bytes)
              [] tag = RequestForExecutionMessageCode -> DecodeRequestForExecutionMessage(bytes)
              [] tag = RfqNotificationMessageCode -> DecodeRfqNotificationMessage(bytes)
              [] tag = RfqMatchingStatusMessageCode -> DecodeRfqMatchingStatusMessage(bytes)
              [] tag = RfqlpMatchingStatusMessageCode -> DecodeRfqlpMatchingStatusMessage(bytes)
              [] tag = UserNotificationMessageCode -> DecodeUserNotificationMessage(bytes)
              [] tag = MmSignInMessageCode -> DecodeMmSignInMessage(bytes)
              [] tag = MmSignInAckMessageCode -> DecodeMmSignInAckMessage(bytes)
              [] tag = InstrumentSynchronizationListMessageCode -> DecodeInstrumentSynchronizationListMessage(bytes)
              [] tag = SynchronizationTimeMessageCode -> DecodeSynchronizationTimeMessage(bytes)
              [] tag = SecurityDefinitionRequestMessageCode -> DecodeSecurityDefinitionRequestMessage(bytes)
              [] tag = SecurityDefinitionAckMessageCode -> DecodeSecurityDefinitionAckMessage(bytes)
              [] tag = MmProtectionRequestMessageCode -> DecodeMmProtectionRequestMessage(bytes)
              [] tag = MmProtectionAckMessageCode -> DecodeMmProtectionAckMessage(bytes)
              [] tag = NewWholesaleOrderMessageCode -> DecodeNewWholesaleOrderMessage(bytes)
              [] tag = WholesaleOrderAckMessageCode -> DecodeWholesaleOrderAckMessage(bytes)
              [] tag = RequestForImpliedExecutionMessageCode -> DecodeRequestForImpliedExecutionMessage(bytes)
              [] tag = CrossOrderMessageCode -> DecodeCrossOrderMessage(bytes)
              [] tag = RfqAuditMessageCode -> DecodeRfqAuditMessage(bytes)
              [] tag = WaveForLiquidityMessageCode -> DecodeWaveForLiquidityMessage(bytes)
              [] tag = WaveForLiquidityNotificationMessageCode -> DecodeWaveForLiquidityNotificationMessage(bytes)
              [] tag = ClearBookMessageCode -> DecodeClearBookMessage(bytes)
              [] tag = LogonMessageCode -> DecodeLogonMessage(bytes)
              [] tag = LogonAckMessageCode -> DecodeLogonAckMessage(bytes)
              [] tag = LogonRejectMessageCode -> DecodeLogonRejectMessage(bytes)
              [] tag = LogoutMessageCode -> DecodeLogoutMessage(bytes)
              [] tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = TestRequestMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = TechnicalRejectMessageCode -> DecodeTechnicalRejectMessage(bytes)
              [] tag = DeclarationEntryMessageCode -> DecodeDeclarationEntryMessage(bytes)
              [] tag = DeclarationEntryAckMessageCode -> DecodeDeclarationEntryAckMessage(bytes)
              [] tag = DeclarationNoticeMessageCode -> DecodeDeclarationNoticeMessage(bytes)
              [] tag = DeclarationCancelAndRefusalMessageCode -> DecodeDeclarationCancelAndRefusalMessage(bytes)
              [] tag = FundPriceInputMessageCode -> DecodeFundPriceInputMessage(bytes)
              [] tag = FundPriceInputAckMessageCode -> DecodeFundPriceInputAckMessage(bytes)
              [] tag = DeclarationEntryRejectMessageCode -> DecodeDeclarationEntryRejectMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> NewOrderMessageCode, body |-> ZeroNewOrderMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> NewOrderMessageCode, body |-> one] : one \in CheckedNewOrderMessage }
        \cup { [tag |-> AckMessageCode, body |-> one] : one \in CheckedAckMessage }
        \cup { [tag |-> FillMessageCode, body |-> one] : one \in CheckedFillMessage }
        \cup { [tag |-> KillMessageCode, body |-> one] : one \in CheckedKillMessage }
        \cup { [tag |-> CancelReplaceMessageCode, body |-> one] : one \in CheckedCancelReplaceMessage }
        \cup { [tag |-> RejectMessageCode, body |-> one] : one \in CheckedRejectMessage }
        \cup { [tag |-> QuotesMessageCode, body |-> one] : one \in CheckedQuotesMessage }
        \cup { [tag |-> QuoteAckMessageCode, body |-> one] : one \in CheckedQuoteAckMessage }
        \cup { [tag |-> QuoteRequestMessageCode, body |-> one] : one \in CheckedQuoteRequestMessage }
        \cup { [tag |-> CancelRequestMessageCode, body |-> one] : one \in CheckedCancelRequestMessage }
        \cup { [tag |-> MassCancelMessageCode, body |-> one] : one \in CheckedMassCancelMessage }
        \cup { [tag |-> MassCancelAckMessageCode, body |-> one] : one \in CheckedMassCancelAckMessage }
        \cup { [tag |-> OpenOrderRequestMessageCode, body |-> one] : one \in CheckedOpenOrderRequestMessage }
        \cup { [tag |-> OwnershipRequestAckMessageCode, body |-> one] : one \in CheckedOwnershipRequestAckMessage }
        \cup { [tag |-> OwnershipRequestMessageCode, body |-> one] : one \in CheckedOwnershipRequestMessage }
        \cup { [tag |-> TradeBustNotificationMessageCode, body |-> one] : one \in CheckedTradeBustNotificationMessage }
        \cup { [tag |-> CollarBreachConfirmationMessageCode, body |-> one] : one \in CheckedCollarBreachConfirmationMessage }
        \cup { [tag |-> PriceInputMessageCode, body |-> one] : one \in CheckedPriceInputMessage }
        \cup { [tag |-> LiquidityProviderCommandMessageCode, body |-> one] : one \in CheckedLiquidityProviderCommandMessage }
        \cup { [tag |-> AskForQuoteMessageCode, body |-> one] : one \in CheckedAskForQuoteMessage }
        \cup { [tag |-> RequestForExecutionMessageCode, body |-> one] : one \in CheckedRequestForExecutionMessage }
        \cup { [tag |-> RfqNotificationMessageCode, body |-> one] : one \in CheckedRfqNotificationMessage }
        \cup { [tag |-> RfqMatchingStatusMessageCode, body |-> one] : one \in CheckedRfqMatchingStatusMessage }
        \cup { [tag |-> RfqlpMatchingStatusMessageCode, body |-> one] : one \in CheckedRfqlpMatchingStatusMessage }
        \cup { [tag |-> UserNotificationMessageCode, body |-> one] : one \in CheckedUserNotificationMessage }
        \cup { [tag |-> MmSignInMessageCode, body |-> one] : one \in CheckedMmSignInMessage }
        \cup { [tag |-> MmSignInAckMessageCode, body |-> one] : one \in CheckedMmSignInAckMessage }
        \cup { [tag |-> InstrumentSynchronizationListMessageCode, body |-> one] : one \in CheckedInstrumentSynchronizationListMessage }
        \cup { [tag |-> SynchronizationTimeMessageCode, body |-> one] : one \in CheckedSynchronizationTimeMessage }
        \cup { [tag |-> SecurityDefinitionRequestMessageCode, body |-> one] : one \in CheckedSecurityDefinitionRequestMessage }
        \cup { [tag |-> SecurityDefinitionAckMessageCode, body |-> one] : one \in CheckedSecurityDefinitionAckMessage }
        \cup { [tag |-> MmProtectionRequestMessageCode, body |-> one] : one \in CheckedMmProtectionRequestMessage }
        \cup { [tag |-> MmProtectionAckMessageCode, body |-> one] : one \in CheckedMmProtectionAckMessage }
        \cup { [tag |-> NewWholesaleOrderMessageCode, body |-> one] : one \in CheckedNewWholesaleOrderMessage }
        \cup { [tag |-> WholesaleOrderAckMessageCode, body |-> one] : one \in CheckedWholesaleOrderAckMessage }
        \cup { [tag |-> RequestForImpliedExecutionMessageCode, body |-> one] : one \in CheckedRequestForImpliedExecutionMessage }
        \cup { [tag |-> CrossOrderMessageCode, body |-> one] : one \in CheckedCrossOrderMessage }
        \cup { [tag |-> RfqAuditMessageCode, body |-> one] : one \in CheckedRfqAuditMessage }
        \cup { [tag |-> WaveForLiquidityMessageCode, body |-> one] : one \in CheckedWaveForLiquidityMessage }
        \cup { [tag |-> WaveForLiquidityNotificationMessageCode, body |-> one] : one \in CheckedWaveForLiquidityNotificationMessage }
        \cup { [tag |-> ClearBookMessageCode, body |-> one] : one \in CheckedClearBookMessage }
        \cup { [tag |-> LogonMessageCode, body |-> one] : one \in CheckedLogonMessage }
        \cup { [tag |-> LogonAckMessageCode, body |-> one] : one \in CheckedLogonAckMessage }
        \cup { [tag |-> LogonRejectMessageCode, body |-> one] : one \in CheckedLogonRejectMessage }
        \cup { [tag |-> LogoutMessageCode, body |-> one] : one \in CheckedLogoutMessage }
        \cup { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> TestRequestMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> TechnicalRejectMessageCode, body |-> one] : one \in CheckedTechnicalRejectMessage }
        \cup { [tag |-> DeclarationEntryMessageCode, body |-> one] : one \in CheckedDeclarationEntryMessage }
        \cup { [tag |-> DeclarationEntryAckMessageCode, body |-> one] : one \in CheckedDeclarationEntryAckMessage }
        \cup { [tag |-> DeclarationNoticeMessageCode, body |-> one] : one \in CheckedDeclarationNoticeMessage }
        \cup { [tag |-> DeclarationCancelAndRefusalMessageCode, body |-> one] : one \in CheckedDeclarationCancelAndRefusalMessage }
        \cup { [tag |-> FundPriceInputMessageCode, body |-> one] : one \in CheckedFundPriceInputMessage }
        \cup { [tag |-> FundPriceInputAckMessageCode, body |-> one] : one \in CheckedFundPriceInputAckMessage }
        \cup { [tag |-> DeclarationEntryRejectMessageCode, body |-> one] : one \in CheckedDeclarationEntryRejectMessage }

(***************************************************************************)
(* Message, framed by Frame                                                *)
(***************************************************************************)

Message ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeMessageBody(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

(* Frame counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeMessageBody(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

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
    { [ZeroMessage EXCEPT !.payload = [tag |-> NewOrderMessageCode, body |-> ZeroNewOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AckMessageCode, body |-> ZeroAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FillMessageCode, body |-> ZeroFillMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> KillMessageCode, body |-> ZeroKillMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CancelReplaceMessageCode, body |-> ZeroCancelReplaceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> ZeroRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuotesMessageCode, body |-> ZeroQuotesMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteAckMessageCode, body |-> ZeroQuoteAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> QuoteRequestMessageCode, body |-> ZeroQuoteRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CancelRequestMessageCode, body |-> ZeroCancelRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MassCancelMessageCode, body |-> ZeroMassCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MassCancelAckMessageCode, body |-> ZeroMassCancelAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenOrderRequestMessageCode, body |-> ZeroOpenOrderRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OwnershipRequestAckMessageCode, body |-> ZeroOwnershipRequestAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OwnershipRequestMessageCode, body |-> ZeroOwnershipRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeBustNotificationMessageCode, body |-> ZeroTradeBustNotificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CollarBreachConfirmationMessageCode, body |-> ZeroCollarBreachConfirmationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PriceInputMessageCode, body |-> ZeroPriceInputMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LiquidityProviderCommandMessageCode, body |-> ZeroLiquidityProviderCommandMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AskForQuoteMessageCode, body |-> ZeroAskForQuoteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RequestForExecutionMessageCode, body |-> ZeroRequestForExecutionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RfqNotificationMessageCode, body |-> ZeroRfqNotificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RfqMatchingStatusMessageCode, body |-> ZeroRfqMatchingStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RfqlpMatchingStatusMessageCode, body |-> ZeroRfqlpMatchingStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> UserNotificationMessageCode, body |-> ZeroUserNotificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MmSignInMessageCode, body |-> ZeroMmSignInMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MmSignInAckMessageCode, body |-> ZeroMmSignInAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> InstrumentSynchronizationListMessageCode, body |-> ZeroInstrumentSynchronizationListMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SynchronizationTimeMessageCode, body |-> ZeroSynchronizationTimeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionRequestMessageCode, body |-> ZeroSecurityDefinitionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionAckMessageCode, body |-> ZeroSecurityDefinitionAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MmProtectionRequestMessageCode, body |-> ZeroMmProtectionRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MmProtectionAckMessageCode, body |-> ZeroMmProtectionAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NewWholesaleOrderMessageCode, body |-> ZeroNewWholesaleOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> WholesaleOrderAckMessageCode, body |-> ZeroWholesaleOrderAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RequestForImpliedExecutionMessageCode, body |-> ZeroRequestForImpliedExecutionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CrossOrderMessageCode, body |-> ZeroCrossOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RfqAuditMessageCode, body |-> ZeroRfqAuditMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> WaveForLiquidityMessageCode, body |-> ZeroWaveForLiquidityMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> WaveForLiquidityNotificationMessageCode, body |-> ZeroWaveForLiquidityNotificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ClearBookMessageCode, body |-> ZeroClearBookMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> ZeroLogonMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonAckMessageCode, body |-> ZeroLogonAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogonRejectMessageCode, body |-> ZeroLogonRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> ZeroLogoutMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TestRequestMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TechnicalRejectMessageCode, body |-> ZeroTechnicalRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeclarationEntryMessageCode, body |-> ZeroDeclarationEntryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeclarationEntryAckMessageCode, body |-> ZeroDeclarationEntryAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeclarationNoticeMessageCode, body |-> ZeroDeclarationNoticeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeclarationCancelAndRefusalMessageCode, body |-> ZeroDeclarationCancelAndRefusalMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FundPriceInputMessageCode, body |-> ZeroFundPriceInputMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FundPriceInputAckMessageCode, body |-> ZeroFundPriceInputAckMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DeclarationEntryRejectMessageCode, body |-> ZeroDeclarationEntryRejectMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ message : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET message == ReadMessageAll(bytes) IN IF ~message.ok THEN Fail ELSE
    Ok([ message |-> message.value ], message.rest)

ZeroPacket ==
    [ message |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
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

(* Every Free Text Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFreeTextGroup ==
    \A message \in CheckedFreeTextGroup :
        LET read == DecodeFreeTextGroup(EncodeFreeTextGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Free Text Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFreeTextGroups ==
    \A message \in CheckedFreeTextGroups :
        LET read == DecodeFreeTextGroups(EncodeFreeTextGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidShortCodesGroup ==
    \A message \in CheckedMifidShortCodesGroup :
        LET read == DecodeMifidShortCodesGroup(EncodeMifidShortCodesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidShortCodesGroups ==
    \A message \in CheckedMifidShortCodesGroups :
        LET read == DecodeMifidShortCodesGroups(EncodeMifidShortCodesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Optional Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderOptionalFieldsGroup ==
    \A message \in CheckedOrderOptionalFieldsGroup :
        LET read == DecodeOrderOptionalFieldsGroup(EncodeOrderOptionalFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Optional Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderOptionalFieldsGroups ==
    \A message \in CheckedOrderOptionalFieldsGroups :
        LET read == DecodeOrderOptionalFieldsGroups(EncodeOrderOptionalFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Clearing Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderClearingFieldsGroup ==
    \A message \in CheckedOrderClearingFieldsGroup :
        LET read == DecodeOrderClearingFieldsGroup(EncodeOrderClearingFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Clearing Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderClearingFieldsGroups ==
    \A message \in CheckedOrderClearingFieldsGroups :
        LET read == DecodeOrderClearingFieldsGroups(EncodeOrderClearingFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups ==
    \A message \in CheckedNotUsedGroups :
        LET read == DecodeNotUsedGroups(EncodeNotUsedGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Other Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtherNotUsedGroups ==
    \A message \in CheckedOtherNotUsedGroups :
        LET read == DecodeOtherNotUsedGroups(EncodeOtherNotUsedGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Additional Infos Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAdditionalInfosGroup ==
    \A message \in CheckedAdditionalInfosGroup :
        LET read == DecodeAdditionalInfosGroup(EncodeAdditionalInfosGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Additional Infos Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAdditionalInfosGroups ==
    \A message \in CheckedAdditionalInfosGroups :
        LET read == DecodeAdditionalInfosGroups(EncodeAdditionalInfosGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Optional Ids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionalIdsGroup ==
    \A message \in CheckedOptionalIdsGroup :
        LET read == DecodeOptionalIdsGroup(EncodeOptionalIdsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Optional Ids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionalIdsGroups ==
    \A message \in CheckedOptionalIdsGroups :
        LET read == DecodeOptionalIdsGroups(EncodeOptionalIdsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewOrderMessage ==
    \A message \in CheckedNewOrderMessage :
        LET read == DecodeNewOrderMessage(EncodeNewOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroup ==
    \A message \in CheckedMifidFieldsGroup :
        LET read == DecodeMifidFieldsGroup(EncodeMifidFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroups ==
    \A message \in CheckedMifidFieldsGroups :
        LET read == DecodeMifidFieldsGroups(EncodeMifidFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAckMessage ==
    \A message \in CheckedAckMessage :
        LET read == DecodeAckMessage(EncodeAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Optional Field Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillOptionalFieldGroup ==
    \A message \in CheckedFillOptionalFieldGroup :
        LET read == DecodeFillOptionalFieldGroup(EncodeFillOptionalFieldGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Optional Field Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillOptionalFieldGroups ==
    \A message \in CheckedFillOptionalFieldGroups :
        LET read == DecodeFillOptionalFieldGroups(EncodeFillOptionalFieldGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Strategy Field Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillStrategyFieldGroup ==
    \A message \in CheckedFillStrategyFieldGroup :
        LET read == DecodeFillStrategyFieldGroup(EncodeFillStrategyFieldGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Strategy Field Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillStrategyFieldGroups ==
    \A message \in CheckedFillStrategyFieldGroups :
        LET read == DecodeFillStrategyFieldGroups(EncodeFillStrategyFieldGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroup2 ==
    \A message \in CheckedMifidFieldsGroup2 :
        LET read == DecodeMifidFieldsGroup2(EncodeMifidFieldsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroups2 ==
    \A message \in CheckedMifidFieldsGroups2 :
        LET read == DecodeMifidFieldsGroups2(EncodeMifidFieldsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Derivatives Field Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFillDerivativesFieldGroup ==
    \A message \in CheckedFillDerivativesFieldGroup :
        LET read == DecodeFillDerivativesFieldGroup(EncodeFillDerivativesFieldGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Derivatives Field Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFillDerivativesFieldGroups ==
    \A message \in CheckedFillDerivativesFieldGroups :
        LET read == DecodeFillDerivativesFieldGroups(EncodeFillDerivativesFieldGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fill Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFillMessage ==
    \A message \in CheckedFillMessage :
        LET read == DecodeFillMessage(EncodeFillMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroup3 ==
    \A message \in CheckedMifidFieldsGroup3 :
        LET read == DecodeMifidFieldsGroup3(EncodeMifidFieldsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroups3 ==
    \A message \in CheckedMifidFieldsGroups3 :
        LET read == DecodeMifidFieldsGroups3(EncodeMifidFieldsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Kill Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKillMessage ==
    \A message \in CheckedKillMessage :
        LET read == DecodeKillMessage(EncodeKillMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Free Text Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFreeTextGroup2 ==
    \A message \in CheckedFreeTextGroup2 :
        LET read == DecodeFreeTextGroup2(EncodeFreeTextGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Free Text Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFreeTextGroups2 ==
    \A message \in CheckedFreeTextGroups2 :
        LET read == DecodeFreeTextGroups2(EncodeFreeTextGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Replace Optional Field Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelReplaceOptionalFieldGroup ==
    \A message \in CheckedCancelReplaceOptionalFieldGroup :
        LET read == DecodeCancelReplaceOptionalFieldGroup(EncodeCancelReplaceOptionalFieldGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Replace Optional Field Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelReplaceOptionalFieldGroups ==
    \A message \in CheckedCancelReplaceOptionalFieldGroups :
        LET read == DecodeCancelReplaceOptionalFieldGroups(EncodeCancelReplaceOptionalFieldGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Replace Clearing Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelReplaceClearingFieldsGroup ==
    \A message \in CheckedCancelReplaceClearingFieldsGroup :
        LET read == DecodeCancelReplaceClearingFieldsGroup(EncodeCancelReplaceClearingFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Replace Clearing Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelReplaceClearingFieldsGroups ==
    \A message \in CheckedCancelReplaceClearingFieldsGroups :
        LET read == DecodeCancelReplaceClearingFieldsGroups(EncodeCancelReplaceClearingFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups2 ==
    \A message \in CheckedNotUsedGroups2 :
        LET read == DecodeNotUsedGroups2(EncodeNotUsedGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Other Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtherNotUsedGroups2 ==
    \A message \in CheckedOtherNotUsedGroups2 :
        LET read == DecodeOtherNotUsedGroups2(EncodeOtherNotUsedGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Additional Infos Group decodes back to what was encoded, and leaves nothing over *)
RoundTripAdditionalInfosGroup2 ==
    \A message \in CheckedAdditionalInfosGroup2 :
        LET read == DecodeAdditionalInfosGroup2(EncodeAdditionalInfosGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Additional Infos Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripAdditionalInfosGroups2 ==
    \A message \in CheckedAdditionalInfosGroups2 :
        LET read == DecodeAdditionalInfosGroups2(EncodeAdditionalInfosGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Replace Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelReplaceMessage ==
    \A message \in CheckedCancelReplaceMessage :
        LET read == DecodeCancelReplaceMessage(EncodeCancelReplaceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Collar Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCollarFieldsGroup ==
    \A message \in CheckedCollarFieldsGroup :
        LET read == DecodeCollarFieldsGroup(EncodeCollarFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Collar Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCollarFieldsGroups ==
    \A message \in CheckedCollarFieldsGroups :
        LET read == DecodeCollarFieldsGroups(EncodeCollarFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroup4 ==
    \A message \in CheckedMifidFieldsGroup4 :
        LET read == DecodeMifidFieldsGroup4(EncodeMifidFieldsGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroups4 ==
    \A message \in CheckedMifidFieldsGroups4 :
        LET read == DecodeMifidFieldsGroups4(EncodeMifidFieldsGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRejectMessage ==
    \A message \in CheckedRejectMessage :
        LET read == DecodeRejectMessage(EncodeRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidShortCodesGroup2 ==
    \A message \in CheckedMifidShortCodesGroup2 :
        LET read == DecodeMifidShortCodesGroup2(EncodeMifidShortCodesGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidShortCodesGroups2 ==
    \A message \in CheckedMifidShortCodesGroups2 :
        LET read == DecodeMifidShortCodesGroups2(EncodeMifidShortCodesGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Dataset Group decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingDatasetGroup ==
    \A message \in CheckedClearingDatasetGroup :
        LET read == DecodeClearingDatasetGroup(EncodeClearingDatasetGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clearing Dataset Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripClearingDatasetGroups ==
    \A message \in CheckedClearingDatasetGroups :
        LET read == DecodeClearingDatasetGroups(EncodeClearingDatasetGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quotes Rep Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuotesRepGroup ==
    \A message \in CheckedQuotesRepGroup :
        LET read == DecodeQuotesRepGroup(EncodeQuotesRepGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quotes Rep Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuotesRepGroups ==
    \A message \in CheckedQuotesRepGroups :
        LET read == DecodeQuotesRepGroups(EncodeQuotesRepGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quotes Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuotesMessage ==
    \A message \in CheckedQuotesMessage :
        LET read == DecodeQuotesMessage(EncodeQuotesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Acks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteAcksGroup ==
    \A message \in CheckedQuoteAcksGroup :
        LET read == DecodeQuoteAcksGroup(EncodeQuoteAcksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Acks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteAcksGroups ==
    \A message \in CheckedQuoteAcksGroups :
        LET read == DecodeQuoteAcksGroups(EncodeQuoteAcksGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteAckMessage ==
    \A message \in CheckedQuoteAckMessage :
        LET read == DecodeQuoteAckMessage(EncodeQuoteAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Free Text Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFreeTextGroup3 ==
    \A message \in CheckedFreeTextGroup3 :
        LET read == DecodeFreeTextGroup3(EncodeFreeTextGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Free Text Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFreeTextGroups3 ==
    \A message \in CheckedFreeTextGroups3 :
        LET read == DecodeFreeTextGroups3(EncodeFreeTextGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Optional Field Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqOptionalFieldGroup ==
    \A message \in CheckedRfqOptionalFieldGroup :
        LET read == DecodeRfqOptionalFieldGroup(EncodeRfqOptionalFieldGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Optional Field Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqOptionalFieldGroups ==
    \A message \in CheckedRfqOptionalFieldGroups :
        LET read == DecodeRfqOptionalFieldGroups(EncodeRfqOptionalFieldGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestMessage ==
    \A message \in CheckedQuoteRequestMessage :
        LET read == DecodeQuoteRequestMessage(EncodeQuoteRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups3 ==
    \A message \in CheckedNotUsedGroups3 :
        LET read == DecodeNotUsedGroups3(EncodeNotUsedGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Other Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtherNotUsedGroups3 ==
    \A message \in CheckedOtherNotUsedGroups3 :
        LET read == DecodeOtherNotUsedGroups3(EncodeOtherNotUsedGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cancel Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCancelRequestMessage ==
    \A message \in CheckedCancelRequestMessage :
        LET read == DecodeCancelRequestMessage(EncodeCancelRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups4 ==
    \A message \in CheckedNotUsedGroups4 :
        LET read == DecodeNotUsedGroups4(EncodeNotUsedGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Other Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtherNotUsedGroups4 ==
    \A message \in CheckedOtherNotUsedGroups4 :
        LET read == DecodeOtherNotUsedGroups4(EncodeOtherNotUsedGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelMessage ==
    \A message \in CheckedMassCancelMessage :
        LET read == DecodeMassCancelMessage(EncodeMassCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroup5 ==
    \A message \in CheckedMifidFieldsGroup5 :
        LET read == DecodeMifidFieldsGroup5(EncodeMifidFieldsGroup5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidFieldsGroups5 ==
    \A message \in CheckedMifidFieldsGroups5 :
        LET read == DecodeMifidFieldsGroups5(EncodeMifidFieldsGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mass Cancel Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMassCancelAckMessage ==
    \A message \in CheckedMassCancelAckMessage :
        LET read == DecodeMassCancelAckMessage(EncodeMassCancelAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open Order Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenOrderRequestMessage ==
    \A message \in CheckedOpenOrderRequestMessage :
        LET read == DecodeOpenOrderRequestMessage(EncodeOpenOrderRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ownership Request Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnershipRequestAckMessage ==
    \A message \in CheckedOwnershipRequestAckMessage :
        LET read == DecodeOwnershipRequestAckMessage(EncodeOwnershipRequestAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ownership Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOwnershipRequestMessage ==
    \A message \in CheckedOwnershipRequestMessage :
        LET read == DecodeOwnershipRequestMessage(EncodeOwnershipRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Bust Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBustNotificationMessage ==
    \A message \in CheckedTradeBustNotificationMessage :
        LET read == DecodeTradeBustNotificationMessage(EncodeTradeBustNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Collar Breach Confirmation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCollarBreachConfirmationMessage ==
    \A message \in CheckedCollarBreachConfirmationMessage :
        LET read == DecodeCollarBreachConfirmationMessage(EncodeCollarBreachConfirmationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Input Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceInputMessage ==
    \A message \in CheckedPriceInputMessage :
        LET read == DecodePriceInputMessage(EncodePriceInputMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Liquidity Provider Command Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLiquidityProviderCommandMessage ==
    \A message \in CheckedLiquidityProviderCommandMessage :
        LET read == DecodeLiquidityProviderCommandMessage(EncodeLiquidityProviderCommandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask For Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAskForQuoteMessage ==
    \A message \in CheckedAskForQuoteMessage :
        LET read == DecodeAskForQuoteMessage(EncodeAskForQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request For Execution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestForExecutionMessage ==
    \A message \in CheckedRequestForExecutionMessage :
        LET read == DecodeRequestForExecutionMessage(EncodeRequestForExecutionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqNotificationMessage ==
    \A message \in CheckedRfqNotificationMessage :
        LET read == DecodeRfqNotificationMessage(EncodeRfqNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Matching Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqMatchingStatusMessage ==
    \A message \in CheckedRfqMatchingStatusMessage :
        LET read == DecodeRfqMatchingStatusMessage(EncodeRfqMatchingStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfqlp Matching Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqlpMatchingStatusMessage ==
    \A message \in CheckedRfqlpMatchingStatusMessage :
        LET read == DecodeRfqlpMatchingStatusMessage(EncodeRfqlpMatchingStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups5 ==
    \A message \in CheckedNotUsedGroups5 :
        LET read == DecodeNotUsedGroups5(EncodeNotUsedGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every User Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUserNotificationMessage ==
    \A message \in CheckedUserNotificationMessage :
        LET read == DecodeUserNotificationMessage(EncodeUserNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mm Sign In Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMmSignInMessage ==
    \A message \in CheckedMmSignInMessage :
        LET read == DecodeMmSignInMessage(EncodeMmSignInMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mm Sign In Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMmSignInAckMessage ==
    \A message \in CheckedMmSignInAckMessage :
        LET read == DecodeMmSignInAckMessage(EncodeMmSignInAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Synchronization Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentSynchronizationGroup ==
    \A message \in CheckedInstrumentSynchronizationGroup :
        LET read == DecodeInstrumentSynchronizationGroup(EncodeInstrumentSynchronizationGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Synchronization Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentSynchronizationGroups ==
    \A message \in CheckedInstrumentSynchronizationGroups :
        LET read == DecodeInstrumentSynchronizationGroups(EncodeInstrumentSynchronizationGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Synchronization List Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentSynchronizationListMessage ==
    \A message \in CheckedInstrumentSynchronizationListMessage :
        LET read == DecodeInstrumentSynchronizationListMessage(EncodeInstrumentSynchronizationListMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Synchronization Time Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSynchronizationTimeMessage ==
    \A message \in CheckedSynchronizationTimeMessage :
        LET read == DecodeSynchronizationTimeMessage(EncodeSynchronizationTimeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyLegsGroup ==
    \A message \in CheckedStrategyLegsGroup :
        LET read == DecodeStrategyLegsGroup(EncodeStrategyLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyLegsGroups ==
    \A message \in CheckedStrategyLegsGroups :
        LET read == DecodeStrategyLegsGroups(EncodeStrategyLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionRequestMessage ==
    \A message \in CheckedSecurityDefinitionRequestMessage :
        LET read == DecodeSecurityDefinitionRequestMessage(EncodeSecurityDefinitionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionAckMessage ==
    \A message \in CheckedSecurityDefinitionAckMessage :
        LET read == DecodeSecurityDefinitionAckMessage(EncodeSecurityDefinitionAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mmp Request Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMmpRequestGroup ==
    \A message \in CheckedMmpRequestGroup :
        LET read == DecodeMmpRequestGroup(EncodeMmpRequestGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mmp Request Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMmpRequestGroups ==
    \A message \in CheckedMmpRequestGroups :
        LET read == DecodeMmpRequestGroups(EncodeMmpRequestGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mm Protection Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMmProtectionRequestMessage ==
    \A message \in CheckedMmProtectionRequestMessage :
        LET read == DecodeMmProtectionRequestMessage(EncodeMmProtectionRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mmp Ack Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMmpAckGroup ==
    \A message \in CheckedMmpAckGroup :
        LET read == DecodeMmpAckGroup(EncodeMmpAckGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mmp Ack Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMmpAckGroups ==
    \A message \in CheckedMmpAckGroups :
        LET read == DecodeMmpAckGroups(EncodeMmpAckGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mm Protection Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMmProtectionAckMessage ==
    \A message \in CheckedMmProtectionAckMessage :
        LET read == DecodeMmProtectionAckMessage(EncodeMmProtectionAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleLegsGroup ==
    \A message \in CheckedWholesaleLegsGroup :
        LET read == DecodeWholesaleLegsGroup(EncodeWholesaleLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleLegsGroups ==
    \A message \in CheckedWholesaleLegsGroups :
        LET read == DecodeWholesaleLegsGroups(EncodeWholesaleLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Client Group decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleClientGroup ==
    \A message \in CheckedWholesaleClientGroup :
        LET read == DecodeWholesaleClientGroup(EncodeWholesaleClientGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Client Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleClientGroups ==
    \A message \in CheckedWholesaleClientGroups :
        LET read == DecodeWholesaleClientGroups(EncodeWholesaleClientGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every New Wholesale Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNewWholesaleOrderMessage ==
    \A message \in CheckedNewWholesaleOrderMessage :
        LET read == DecodeNewWholesaleOrderMessage(EncodeNewWholesaleOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Ack Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleAckLegsGroup ==
    \A message \in CheckedWholesaleAckLegsGroup :
        LET read == DecodeWholesaleAckLegsGroup(EncodeWholesaleAckLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Ack Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleAckLegsGroups ==
    \A message \in CheckedWholesaleAckLegsGroups :
        LET read == DecodeWholesaleAckLegsGroups(EncodeWholesaleAckLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Ack Clearing Group decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleAckClearingGroup ==
    \A message \in CheckedWholesaleAckClearingGroup :
        LET read == DecodeWholesaleAckClearingGroup(EncodeWholesaleAckClearingGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Ack Clearing Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleAckClearingGroups ==
    \A message \in CheckedWholesaleAckClearingGroups :
        LET read == DecodeWholesaleAckClearingGroups(EncodeWholesaleAckClearingGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wholesale Order Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripWholesaleOrderAckMessage ==
    \A message \in CheckedWholesaleOrderAckMessage :
        LET read == DecodeWholesaleOrderAckMessage(EncodeWholesaleOrderAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Request For Implied Execution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRequestForImpliedExecutionMessage ==
    \A message \in CheckedRequestForImpliedExecutionMessage :
        LET read == DecodeRequestForImpliedExecutionMessage(EncodeRequestForImpliedExecutionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Free Text Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFreeTextGroup4 ==
    \A message \in CheckedFreeTextGroup4 :
        LET read == DecodeFreeTextGroup4(EncodeFreeTextGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Free Text Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFreeTextGroups4 ==
    \A message \in CheckedFreeTextGroups4 :
        LET read == DecodeFreeTextGroups4(EncodeFreeTextGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidShortCodesGroup3 ==
    \A message \in CheckedMifidShortCodesGroup3 :
        LET read == DecodeMifidShortCodesGroup3(EncodeMifidShortCodesGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mifid Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMifidShortCodesGroups3 ==
    \A message \in CheckedMifidShortCodesGroups3 :
        LET read == DecodeMifidShortCodesGroups3(EncodeMifidShortCodesGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Clearing Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossClearingFieldsGroup ==
    \A message \in CheckedCrossClearingFieldsGroup :
        LET read == DecodeCrossClearingFieldsGroup(EncodeCrossClearingFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Clearing Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossClearingFieldsGroups ==
    \A message \in CheckedCrossClearingFieldsGroups :
        LET read == DecodeCrossClearingFieldsGroups(EncodeCrossClearingFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Strategy Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossStrategyFieldsGroup ==
    \A message \in CheckedCrossStrategyFieldsGroup :
        LET read == DecodeCrossStrategyFieldsGroup(EncodeCrossStrategyFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Strategy Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossStrategyFieldsGroups ==
    \A message \in CheckedCrossStrategyFieldsGroups :
        LET read == DecodeCrossStrategyFieldsGroups(EncodeCrossStrategyFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossOrderMessage ==
    \A message \in CheckedCrossOrderMessage :
        LET read == DecodeCrossOrderMessage(EncodeCrossOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Counterparts Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqCounterpartsGroup ==
    \A message \in CheckedRfqCounterpartsGroup :
        LET read == DecodeRfqCounterpartsGroup(EncodeRfqCounterpartsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Counterparts Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqCounterpartsGroups ==
    \A message \in CheckedRfqCounterpartsGroups :
        LET read == DecodeRfqCounterpartsGroups(EncodeRfqCounterpartsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Audit Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqAuditMessage ==
    \A message \in CheckedRfqAuditMessage :
        LET read == DecodeRfqAuditMessage(EncodeRfqAuditMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wave For Liquidity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripWaveForLiquidityMessage ==
    \A message \in CheckedWaveForLiquidityMessage :
        LET read == DecodeWaveForLiquidityMessage(EncodeWaveForLiquidityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wave For Liquidity Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripWaveForLiquidityNotificationMessage ==
    \A message \in CheckedWaveForLiquidityNotificationMessage :
        LET read == DecodeWaveForLiquidityNotificationMessage(EncodeWaveForLiquidityNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clear Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClearBookMessage ==
    \A message \in CheckedClearBookMessage :
        LET read == DecodeClearBookMessage(EncodeClearBookMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonMessage ==
    \A message \in CheckedLogonMessage :
        LET read == DecodeLogonMessage(EncodeLogonMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonAckMessage ==
    \A message \in CheckedLogonAckMessage :
        LET read == DecodeLogonAckMessage(EncodeLogonAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logon Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogonRejectMessage ==
    \A message \in CheckedLogonRejectMessage :
        LET read == DecodeLogonRejectMessage(EncodeLogonRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Logout Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLogoutMessage ==
    \A message \in CheckedLogoutMessage :
        LET read == DecodeLogoutMessage(EncodeLogoutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Technical Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTechnicalRejectMessage ==
    \A message \in CheckedTechnicalRejectMessage :
        LET read == DecodeTechnicalRejectMessage(EncodeTechnicalRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups6 ==
    \A message \in CheckedNotUsedGroups6 :
        LET read == DecodeNotUsedGroups6(EncodeNotUsedGroups6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Declaration Entry Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeclarationEntryMessage ==
    \A message \in CheckedDeclarationEntryMessage :
        LET read == DecodeDeclarationEntryMessage(EncodeDeclarationEntryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups7 ==
    \A message \in CheckedNotUsedGroups7 :
        LET read == DecodeNotUsedGroups7(EncodeNotUsedGroups7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Declaration Entry Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeclarationEntryAckMessage ==
    \A message \in CheckedDeclarationEntryAckMessage :
        LET read == DecodeDeclarationEntryAckMessage(EncodeDeclarationEntryAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups8 ==
    \A message \in CheckedNotUsedGroups8 :
        LET read == DecodeNotUsedGroups8(EncodeNotUsedGroups8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Other Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtherNotUsedGroups5 ==
    \A message \in CheckedOtherNotUsedGroups5 :
        LET read == DecodeOtherNotUsedGroups5(EncodeOtherNotUsedGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Declaration Notice Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeclarationNoticeMessage ==
    \A message \in CheckedDeclarationNoticeMessage :
        LET read == DecodeDeclarationNoticeMessage(EncodeDeclarationNoticeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Declaration Cancel And Refusal Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeclarationCancelAndRefusalMessage ==
    \A message \in CheckedDeclarationCancelAndRefusalMessage :
        LET read == DecodeDeclarationCancelAndRefusalMessage(EncodeDeclarationCancelAndRefusalMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fund Price Input Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFundPriceInputMessage ==
    \A message \in CheckedFundPriceInputMessage :
        LET read == DecodeFundPriceInputMessage(EncodeFundPriceInputMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fund Price Input Ack Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFundPriceInputAckMessage ==
    \A message \in CheckedFundPriceInputAckMessage :
        LET read == DecodeFundPriceInputAckMessage(EncodeFundPriceInputAckMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Not Used Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNotUsedGroups9 ==
    \A message \in CheckedNotUsedGroups9 :
        LET read == DecodeNotUsedGroups9(EncodeNotUsedGroups9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Declaration Entry Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDeclarationEntryRejectMessage ==
    \A message \in CheckedDeclarationEntryRejectMessage :
        LET read == DecodeDeclarationEntryRejectMessage(EncodeDeclarationEntryRejectMessage(message))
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

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Frame is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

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

(* Free Text Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFreeTextGroup ==
    << [ value |-> [ freeText |-> Placed(1, 18) ],
         sent  |-> Placed(1, 18) ] >>

(* Free Text Group writes every byte where the model places it, and reads it from there *)
LayoutFreeTextGroup ==
    \A at \in DOMAIN LaidFreeTextGroup :
        LET laid == LaidFreeTextGroup[at]
            read == DecodeFreeTextGroup(laid.sent)
        IN  /\ EncodeFreeTextGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Free Text Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFreeTextGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     freeTextGroup    |-> <<LaidFreeTextGroup[1].value, LaidFreeTextGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidFreeTextGroup[1].sent \o LaidFreeTextGroup[1].sent ] >>

(* Free Text Groups writes every byte where the model places it, and reads it from there *)
LayoutFreeTextGroups ==
    \A at \in DOMAIN LaidFreeTextGroups :
        LET laid == LaidFreeTextGroups[at]
            read == DecodeFreeTextGroups(laid.sent)
        IN  /\ EncodeFreeTextGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidShortCodesGroup ==
    << [ value |-> [ investmentDecisionWFirmShortCode |-> Placed(1, 4),
                     nonExecutingBrokerShortCode      |-> Placed(5, 4),
                     clientIdentificationShortcode    |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Mifid Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutMifidShortCodesGroup ==
    \A at \in DOMAIN LaidMifidShortCodesGroup :
        LET laid == LaidMifidShortCodesGroup[at]
            read == DecodeMifidShortCodesGroup(laid.sent)
        IN  /\ EncodeMifidShortCodesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidShortCodesGroups ==
    << [ value |-> [ blockLengthShort     |-> Placed(1, 1),
                     mifidShortCodesGroup |-> <<LaidMifidShortCodesGroup[1].value, LaidMifidShortCodesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMifidShortCodesGroup[1].sent \o LaidMifidShortCodesGroup[1].sent ] >>

(* Mifid Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutMifidShortCodesGroups ==
    \A at \in DOMAIN LaidMifidShortCodesGroups :
        LET laid == LaidMifidShortCodesGroups[at]
            read == DecodeMifidShortCodesGroups(laid.sent)
        IN  /\ EncodeMifidShortCodesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Optional Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderOptionalFieldsGroup ==
    << [ value |-> [ stopPx                   |-> Placed(1, 8),
                     undisclosedPrice         |-> Placed(9, 8),
                     disclosedQty             |-> Placed(17, 8),
                     minOrderQty              |-> Placed(25, 8),
                     quoteReqIdOptional       |-> Placed(33, 8),
                     orderExpirationTime      |-> Placed(41, 4),
                     orderExpirationDate      |-> Placed(45, 2),
                     pegOffset                |-> Placed(47, 1),
                     tradingSession           |-> Placed(48, 1),
                     undisclosedIcebergType   |-> Placed(49, 1),
                     stopTriggeredTimeInForce |-> Placed(50, 1) ],
         sent  |-> Placed(1, 50) ] >>

(* Order Optional Fields Group writes every byte where the model places it, and reads it from there *)
LayoutOrderOptionalFieldsGroup ==
    \A at \in DOMAIN LaidOrderOptionalFieldsGroup :
        LET laid == LaidOrderOptionalFieldsGroup[at]
            read == DecodeOrderOptionalFieldsGroup(laid.sent)
        IN  /\ EncodeOrderOptionalFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Optional Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderOptionalFieldsGroups ==
    << [ value |-> [ blockLengthShort         |-> Placed(1, 1),
                     orderOptionalFieldsGroup |-> <<LaidOrderOptionalFieldsGroup[1].value, LaidOrderOptionalFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidOrderOptionalFieldsGroup[1].sent \o LaidOrderOptionalFieldsGroup[1].sent ] >>

(* Order Optional Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutOrderOptionalFieldsGroups ==
    \A at \in DOMAIN LaidOrderOptionalFieldsGroups :
        LET laid == LaidOrderOptionalFieldsGroups[at]
            read == DecodeOrderOptionalFieldsGroups(laid.sent)
        IN  /\ EncodeOrderOptionalFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Clearing Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderClearingFieldsGroup ==
    << [ value |-> [ clearingFirmId       |-> Placed(1, 8),
                     clientId             |-> Placed(9, 8),
                     accountNumber        |-> Placed(17, 12),
                     technicalOrigin      |-> Placed(29, 1),
                     openClose            |-> Placed(30, 2),
                     clearingInstruction  |-> Placed(32, 2),
                     accountTypeCross     |-> Placed(34, 1),
                     tradingCapacityCross |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Order Clearing Fields Group writes every byte where the model places it, and reads it from there *)
LayoutOrderClearingFieldsGroup ==
    \A at \in DOMAIN LaidOrderClearingFieldsGroup :
        LET laid == LaidOrderClearingFieldsGroup[at]
            read == DecodeOrderClearingFieldsGroup(laid.sent)
        IN  /\ EncodeOrderClearingFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Clearing Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderClearingFieldsGroups ==
    << [ value |-> [ blockLengthShort         |-> Placed(1, 1),
                     orderClearingFieldsGroup |-> <<LaidOrderClearingFieldsGroup[1].value, LaidOrderClearingFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidOrderClearingFieldsGroup[1].sent \o LaidOrderClearingFieldsGroup[1].sent ] >>

(* Order Clearing Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutOrderClearingFieldsGroups ==
    \A at \in DOMAIN LaidOrderClearingFieldsGroups :
        LET laid == LaidOrderClearingFieldsGroups[at]
            read == DecodeOrderClearingFieldsGroups(laid.sent)
        IN  /\ EncodeOrderClearingFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups ==
    \A at \in DOMAIN LaidNotUsedGroups :
        LET laid == LaidNotUsedGroups[at]
            read == DecodeNotUsedGroups(laid.sent)
        IN  /\ EncodeNotUsedGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Other Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtherNotUsedGroups ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Other Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutOtherNotUsedGroups ==
    \A at \in DOMAIN LaidOtherNotUsedGroups :
        LET laid == LaidOtherNotUsedGroups[at]
            read == DecodeOtherNotUsedGroups(laid.sent)
        IN  /\ EncodeOtherNotUsedGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Additional Infos Group laid out: what each field holds, and the bytes the model sends it as *)
LaidAdditionalInfosGroup ==
    << [ value |-> [ longClientId |-> Placed(1, 16) ],
         sent  |-> Placed(1, 16) ] >>

(* Additional Infos Group writes every byte where the model places it, and reads it from there *)
LayoutAdditionalInfosGroup ==
    \A at \in DOMAIN LaidAdditionalInfosGroup :
        LET laid == LaidAdditionalInfosGroup[at]
            read == DecodeAdditionalInfosGroup(laid.sent)
        IN  /\ EncodeAdditionalInfosGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Additional Infos Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidAdditionalInfosGroups ==
    << [ value |-> [ blockLengthShort     |-> Placed(1, 1),
                     additionalInfosGroup |-> <<LaidAdditionalInfosGroup[1].value, LaidAdditionalInfosGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidAdditionalInfosGroup[1].sent \o LaidAdditionalInfosGroup[1].sent ] >>

(* Additional Infos Groups writes every byte where the model places it, and reads it from there *)
LayoutAdditionalInfosGroups ==
    \A at \in DOMAIN LaidAdditionalInfosGroups :
        LET laid == LaidAdditionalInfosGroups[at]
            read == DecodeAdditionalInfosGroups(laid.sent)
        IN  /\ EncodeAdditionalInfosGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Optional Ids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionalIdsGroup ==
    << [ value |-> [ lpid |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Optional Ids Group writes every byte where the model places it, and reads it from there *)
LayoutOptionalIdsGroup ==
    \A at \in DOMAIN LaidOptionalIdsGroup :
        LET laid == LaidOptionalIdsGroup[at]
            read == DecodeOptionalIdsGroup(laid.sent)
        IN  /\ EncodeOptionalIdsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Optional Ids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionalIdsGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     optionalIdsGroup |-> <<LaidOptionalIdsGroup[1].value, LaidOptionalIdsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidOptionalIdsGroup[1].sent \o LaidOptionalIdsGroup[1].sent ] >>

(* Optional Ids Groups writes every byte where the model places it, and reads it from there *)
LayoutOptionalIdsGroups ==
    \A at \in DOMAIN LaidOptionalIdsGroups :
        LET laid == LaidOptionalIdsGroups[at]
            read == DecodeOptionalIdsGroups(laid.sent)
        IN  /\ EncodeOptionalIdsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewOrderMessage ==
    << [ value |-> [ clMsgSeqNum                  |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTime                  |-> Placed(13, 8),
                     clientOrderId                |-> Placed(21, 8),
                     symbolIndex                  |-> Placed(29, 4),
                     emm                          |-> Placed(33, 1),
                     side                         |-> Placed(34, 1),
                     orderType                    |-> Placed(35, 1),
                     timeInForce                  |-> Placed(36, 1),
                     orderPxOptional              |-> Placed(37, 8),
                     orderQty                     |-> Placed(45, 8),
                     executionWithinFirmShortCode |-> Placed(53, 4),
                     tradingCapacity              |-> Placed(57, 1),
                     accountType                  |-> Placed(58, 1),
                     lpRoleOptional               |-> Placed(59, 1),
                     executionInstruction         |-> Placed(60, 1),
                     darkExecutionInstruction     |-> Placed(61, 1),
                     mifidIndicators              |-> Placed(62, 1),
                     stpid                        |-> Placed(63, 2),
                     nonExecutingClientId         |-> Placed(65, 2),
                     ioiIdOptional                |-> Placed(67, 8),
                     freeTextGroups               |-> LaidFreeTextGroups[1].value,
                     mifidShortCodesGroups        |-> LaidMifidShortCodesGroups[1].value,
                     orderOptionalFieldsGroups    |-> LaidOrderOptionalFieldsGroups[1].value,
                     orderClearingFieldsGroups    |-> LaidOrderClearingFieldsGroups[1].value,
                     notUsedGroups                |-> LaidNotUsedGroups[1].value,
                     otherNotUsedGroups           |-> LaidOtherNotUsedGroups[1].value,
                     additionalInfosGroups        |-> LaidAdditionalInfosGroups[1].value,
                     optionalIdsGroups            |-> LaidOptionalIdsGroups[1].value ],
         sent  |-> Placed(1, 74) \o LaidFreeTextGroups[1].sent \o LaidMifidShortCodesGroups[1].sent \o LaidOrderOptionalFieldsGroups[1].sent \o LaidOrderClearingFieldsGroups[1].sent \o LaidNotUsedGroups[1].sent \o LaidOtherNotUsedGroups[1].sent \o LaidAdditionalInfosGroups[1].sent \o LaidOptionalIdsGroups[1].sent ] >>

(* New Order Message writes every byte where the model places it, and reads it from there *)
LayoutNewOrderMessage ==
    \A at \in DOMAIN LaidNewOrderMessage :
        LET laid == LaidNewOrderMessage[at]
            read == DecodeNewOrderMessage(laid.sent)
        IN  /\ EncodeNewOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroup ==
    << [ value |-> [ executionWithinFirmShortCodeOptional |-> Placed(1, 4),
                     clientIdentificationShortcode        |-> Placed(5, 4),
                     mifidIndicatorsOptional              |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Mifid Fields Group writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroup ==
    \A at \in DOMAIN LaidMifidFieldsGroup :
        LET laid == LaidMifidFieldsGroup[at]
            read == DecodeMifidFieldsGroup(laid.sent)
        IN  /\ EncodeMifidFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     mifidFieldsGroup |-> <<LaidMifidFieldsGroup[1].value, LaidMifidFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMifidFieldsGroup[1].sent \o LaidMifidFieldsGroup[1].sent ] >>

(* Mifid Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroups ==
    \A at \in DOMAIN LaidMifidFieldsGroups :
        LET laid == LaidMifidFieldsGroups[at]
            read == DecodeMifidFieldsGroups(laid.sent)
        IN  /\ EncodeMifidFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAckMessage ==
    << [ value |-> [ msgSeqNum                |-> Placed(1, 4),
                     firmId                   |-> Placed(5, 8),
                     sendingTimeOptional      |-> Placed(13, 8),
                     oegInFromMember          |-> Placed(21, 8),
                     oegOutTimeToMe           |-> Placed(29, 8),
                     bookIn                   |-> Placed(37, 8),
                     bookOutTimeOptional      |-> Placed(45, 8),
                     oegInFromMeOptional      |-> Placed(53, 8),
                     oegOutToMemberOptional   |-> Placed(61, 8),
                     clientOrderIdOptional    |-> Placed(69, 8),
                     origClientOrderId        |-> Placed(77, 8),
                     symbolIndex              |-> Placed(85, 4),
                     emm                      |-> Placed(89, 1),
                     sideOptional             |-> Placed(90, 1),
                     ackType                  |-> Placed(91, 1),
                     ackPhase                 |-> Placed(92, 1),
                     orderIdOptional          |-> Placed(93, 8),
                     orderPriority            |-> Placed(101, 8),
                     orderPxOptional          |-> Placed(109, 8),
                     orderQtyOptional         |-> Placed(117, 8),
                     ackQualifiers            |-> Placed(125, 1),
                     orderTolerablePrice      |-> Placed(126, 8),
                     orderQualifiersExtension |-> Placed(134, 2),
                     mifidFieldsGroups        |-> LaidMifidFieldsGroups[1].value ],
         sent  |-> Placed(1, 135) \o LaidMifidFieldsGroups[1].sent ] >>

(* Ack Message writes every byte where the model places it, and reads it from there *)
LayoutAckMessage ==
    \A at \in DOMAIN LaidAckMessage :
        LET laid == LaidAckMessage[at]
            read == DecodeAckMessage(laid.sent)
        IN  /\ EncodeAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Optional Field Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillOptionalFieldGroup ==
    << [ value |-> [ counterpartFirmId      |-> Placed(1, 8),
                     otherLegLastPx         |-> Placed(9, 8),
                     packageId              |-> Placed(17, 12),
                     underlyingInstrumentId |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Fill Optional Field Group writes every byte where the model places it, and reads it from there *)
LayoutFillOptionalFieldGroup ==
    \A at \in DOMAIN LaidFillOptionalFieldGroup :
        LET laid == LaidFillOptionalFieldGroup[at]
            read == DecodeFillOptionalFieldGroup(laid.sent)
        IN  /\ EncodeFillOptionalFieldGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Optional Field Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillOptionalFieldGroups ==
    << [ value |-> [ blockLengthShort       |-> Placed(1, 1),
                     fillOptionalFieldGroup |-> <<LaidFillOptionalFieldGroup[1].value, LaidFillOptionalFieldGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidFillOptionalFieldGroup[1].sent \o LaidFillOptionalFieldGroup[1].sent ] >>

(* Fill Optional Field Groups writes every byte where the model places it, and reads it from there *)
LayoutFillOptionalFieldGroups ==
    \A at \in DOMAIN LaidFillOptionalFieldGroups :
        LET laid == LaidFillOptionalFieldGroups[at]
            read == DecodeFillOptionalFieldGroups(laid.sent)
        IN  /\ EncodeFillOptionalFieldGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Strategy Field Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillStrategyFieldGroup ==
    << [ value |-> [ legLastPx             |-> Placed(1, 8),
                     legLastQty            |-> Placed(9, 8),
                     legInstrumentId       |-> Placed(17, 4),
                     legSideOptional       |-> Placed(21, 1),
                     executionIdOptional   |-> Placed(22, 4),
                     tradeUniqueIdentifier |-> Placed(26, 16) ],
         sent  |-> Placed(1, 41) ] >>

(* Fill Strategy Field Group writes every byte where the model places it, and reads it from there *)
LayoutFillStrategyFieldGroup ==
    \A at \in DOMAIN LaidFillStrategyFieldGroup :
        LET laid == LaidFillStrategyFieldGroup[at]
            read == DecodeFillStrategyFieldGroup(laid.sent)
        IN  /\ EncodeFillStrategyFieldGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Strategy Field Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillStrategyFieldGroups ==
    << [ value |-> [ blockLengthShort       |-> Placed(1, 1),
                     fillStrategyFieldGroup |-> <<LaidFillStrategyFieldGroup[1].value, LaidFillStrategyFieldGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidFillStrategyFieldGroup[1].sent \o LaidFillStrategyFieldGroup[1].sent ] >>

(* Fill Strategy Field Groups writes every byte where the model places it, and reads it from there *)
LayoutFillStrategyFieldGroups ==
    \A at \in DOMAIN LaidFillStrategyFieldGroups :
        LET laid == LaidFillStrategyFieldGroups[at]
            read == DecodeFillStrategyFieldGroups(laid.sent)
        IN  /\ EncodeFillStrategyFieldGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroup2 ==
    << [ value |-> [ executionWithinFirmShortCodeOptional |-> Placed(1, 4),
                     clientIdentificationShortcode        |-> Placed(5, 4),
                     mifidIndicatorsOptional              |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Mifid Fields Group writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroup2 ==
    \A at \in DOMAIN LaidMifidFieldsGroup2 :
        LET laid == LaidMifidFieldsGroup2[at]
            read == DecodeMifidFieldsGroup2(laid.sent)
        IN  /\ EncodeMifidFieldsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroups2 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     mifidFieldsGroup |-> <<LaidMifidFieldsGroup2[1].value, LaidMifidFieldsGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMifidFieldsGroup2[1].sent \o LaidMifidFieldsGroup2[1].sent ] >>

(* Mifid Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroups2 ==
    \A at \in DOMAIN LaidMifidFieldsGroups2 :
        LET laid == LaidMifidFieldsGroups2[at]
            read == DecodeMifidFieldsGroups2(laid.sent)
        IN  /\ EncodeMifidFieldsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Derivatives Field Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFillDerivativesFieldGroup ==
    << [ value |-> [ evaluatedPrice       |-> Placed(1, 8),
                     messagePriceNotation |-> Placed(9, 1),
                     finalSymbolIndex     |-> Placed(10, 4),
                     finalExecutionId     |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Fill Derivatives Field Group writes every byte where the model places it, and reads it from there *)
LayoutFillDerivativesFieldGroup ==
    \A at \in DOMAIN LaidFillDerivativesFieldGroup :
        LET laid == LaidFillDerivativesFieldGroup[at]
            read == DecodeFillDerivativesFieldGroup(laid.sent)
        IN  /\ EncodeFillDerivativesFieldGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Derivatives Field Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFillDerivativesFieldGroups ==
    << [ value |-> [ blockLengthShort          |-> Placed(1, 1),
                     fillDerivativesFieldGroup |-> <<LaidFillDerivativesFieldGroup[1].value, LaidFillDerivativesFieldGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidFillDerivativesFieldGroup[1].sent \o LaidFillDerivativesFieldGroup[1].sent ] >>

(* Fill Derivatives Field Groups writes every byte where the model places it, and reads it from there *)
LayoutFillDerivativesFieldGroups ==
    \A at \in DOMAIN LaidFillDerivativesFieldGroups :
        LET laid == LaidFillDerivativesFieldGroups[at]
            read == DecodeFillDerivativesFieldGroups(laid.sent)
        IN  /\ EncodeFillDerivativesFieldGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fill Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFillMessage ==
    << [ value |-> [ msgSeqNum                  |-> Placed(1, 4),
                     firmId                     |-> Placed(5, 8),
                     tradeTime                  |-> Placed(13, 8),
                     bookOutTimeOptional        |-> Placed(21, 8),
                     oegInFromMeOptional        |-> Placed(29, 8),
                     oegOutToMemberOptional     |-> Placed(37, 8),
                     clientOrderIdOptional      |-> Placed(45, 8),
                     symbolIndex                |-> Placed(53, 4),
                     emm                        |-> Placed(57, 1),
                     side                       |-> Placed(58, 1),
                     tradeType                  |-> Placed(59, 1),
                     tradeQualifier             |-> Placed(60, 1),
                     orderId                    |-> Placed(61, 8),
                     lastTradedPx               |-> Placed(69, 8),
                     lastShares                 |-> Placed(77, 8),
                     leavesQty                  |-> Placed(85, 8),
                     executionId                |-> Placed(93, 4),
                     executionPhase             |-> Placed(97, 1),
                     lisTransactionId           |-> Placed(98, 4),
                     escbMembership             |-> Placed(102, 1),
                     tradeUniqueIdentifier      |-> Placed(103, 16),
                     fillOptionalFieldGroups    |-> LaidFillOptionalFieldGroups[1].value,
                     fillStrategyFieldGroups    |-> LaidFillStrategyFieldGroups[1].value,
                     mifidFieldsGroups          |-> LaidMifidFieldsGroups2[1].value,
                     fillDerivativesFieldGroups |-> LaidFillDerivativesFieldGroups[1].value ],
         sent  |-> Placed(1, 118) \o LaidFillOptionalFieldGroups[1].sent \o LaidFillStrategyFieldGroups[1].sent \o LaidMifidFieldsGroups2[1].sent \o LaidFillDerivativesFieldGroups[1].sent ] >>

(* Fill Message writes every byte where the model places it, and reads it from there *)
LayoutFillMessage ==
    \A at \in DOMAIN LaidFillMessage :
        LET laid == LaidFillMessage[at]
            read == DecodeFillMessage(laid.sent)
        IN  /\ EncodeFillMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroup3 ==
    << [ value |-> [ executionWithinFirmShortCodeOptional |-> Placed(1, 4),
                     clientIdentificationShortcode        |-> Placed(5, 4),
                     mifidIndicatorsOptional              |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Mifid Fields Group writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroup3 ==
    \A at \in DOMAIN LaidMifidFieldsGroup3 :
        LET laid == LaidMifidFieldsGroup3[at]
            read == DecodeMifidFieldsGroup3(laid.sent)
        IN  /\ EncodeMifidFieldsGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroups3 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     mifidFieldsGroup |-> <<LaidMifidFieldsGroup3[1].value, LaidMifidFieldsGroup3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMifidFieldsGroup3[1].sent \o LaidMifidFieldsGroup3[1].sent ] >>

(* Mifid Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroups3 ==
    \A at \in DOMAIN LaidMifidFieldsGroups3 :
        LET laid == LaidMifidFieldsGroups3[at]
            read == DecodeMifidFieldsGroups3(laid.sent)
        IN  /\ EncodeMifidFieldsGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Kill Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKillMessage ==
    << [ value |-> [ msgSeqNum                |-> Placed(1, 4),
                     firmId                   |-> Placed(5, 8),
                     sendingTimeOptional      |-> Placed(13, 8),
                     oegInFromMember          |-> Placed(21, 8),
                     oegOutTimeToMe           |-> Placed(29, 8),
                     bookIn                   |-> Placed(37, 8),
                     bookOutTimeOptional      |-> Placed(45, 8),
                     oegInFromMeOptional      |-> Placed(53, 8),
                     oegOutToMemberOptional   |-> Placed(61, 8),
                     clientOrderIdOptional    |-> Placed(69, 8),
                     origClientOrderId        |-> Placed(77, 8),
                     orderId                  |-> Placed(85, 8),
                     symbolIndex              |-> Placed(93, 4),
                     emm                      |-> Placed(97, 1),
                     killReason               |-> Placed(98, 2),
                     ackQualifiersOptional    |-> Placed(100, 1),
                     orderQualifiersExtension |-> Placed(101, 2),
                     mifidFieldsGroups        |-> LaidMifidFieldsGroups3[1].value ],
         sent  |-> Placed(1, 102) \o LaidMifidFieldsGroups3[1].sent ] >>

(* Kill Message writes every byte where the model places it, and reads it from there *)
LayoutKillMessage ==
    \A at \in DOMAIN LaidKillMessage :
        LET laid == LaidKillMessage[at]
            read == DecodeKillMessage(laid.sent)
        IN  /\ EncodeKillMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Free Text Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFreeTextGroup2 ==
    << [ value |-> [ freeText |-> Placed(1, 18) ],
         sent  |-> Placed(1, 18) ] >>

(* Free Text Group writes every byte where the model places it, and reads it from there *)
LayoutFreeTextGroup2 ==
    \A at \in DOMAIN LaidFreeTextGroup2 :
        LET laid == LaidFreeTextGroup2[at]
            read == DecodeFreeTextGroup2(laid.sent)
        IN  /\ EncodeFreeTextGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Free Text Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFreeTextGroups2 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     freeTextGroup    |-> <<LaidFreeTextGroup2[1].value, LaidFreeTextGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidFreeTextGroup2[1].sent \o LaidFreeTextGroup2[1].sent ] >>

(* Free Text Groups writes every byte where the model places it, and reads it from there *)
LayoutFreeTextGroups2 ==
    \A at \in DOMAIN LaidFreeTextGroups2 :
        LET laid == LaidFreeTextGroups2[at]
            read == DecodeFreeTextGroups2(laid.sent)
        IN  /\ EncodeFreeTextGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Replace Optional Field Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelReplaceOptionalFieldGroup ==
    << [ value |-> [ stopPx                   |-> Placed(1, 8),
                     pegOffset                |-> Placed(9, 1),
                     undisclosedPrice         |-> Placed(10, 8),
                     disclosedQty             |-> Placed(18, 8),
                     orderExpirationTime      |-> Placed(26, 4),
                     orderExpirationDate      |-> Placed(30, 2),
                     tradingSession           |-> Placed(32, 1),
                     stopTriggeredTimeInForce |-> Placed(33, 1),
                     undisclosedIcebergType   |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Cancel Replace Optional Field Group writes every byte where the model places it, and reads it from there *)
LayoutCancelReplaceOptionalFieldGroup ==
    \A at \in DOMAIN LaidCancelReplaceOptionalFieldGroup :
        LET laid == LaidCancelReplaceOptionalFieldGroup[at]
            read == DecodeCancelReplaceOptionalFieldGroup(laid.sent)
        IN  /\ EncodeCancelReplaceOptionalFieldGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Replace Optional Field Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelReplaceOptionalFieldGroups ==
    << [ value |-> [ blockLengthShort                |-> Placed(1, 1),
                     cancelReplaceOptionalFieldGroup |-> <<LaidCancelReplaceOptionalFieldGroup[1].value, LaidCancelReplaceOptionalFieldGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidCancelReplaceOptionalFieldGroup[1].sent \o LaidCancelReplaceOptionalFieldGroup[1].sent ] >>

(* Cancel Replace Optional Field Groups writes every byte where the model places it, and reads it from there *)
LayoutCancelReplaceOptionalFieldGroups ==
    \A at \in DOMAIN LaidCancelReplaceOptionalFieldGroups :
        LET laid == LaidCancelReplaceOptionalFieldGroups[at]
            read == DecodeCancelReplaceOptionalFieldGroups(laid.sent)
        IN  /\ EncodeCancelReplaceOptionalFieldGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Replace Clearing Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelReplaceClearingFieldsGroup ==
    << [ value |-> [ clearingFirmId      |-> Placed(1, 8),
                     clientId            |-> Placed(9, 8),
                     accountNumber       |-> Placed(17, 12),
                     technicalOrigin     |-> Placed(29, 1),
                     openClose           |-> Placed(30, 2),
                     clearingInstruction |-> Placed(32, 2) ],
         sent  |-> Placed(1, 33) ] >>

(* Cancel Replace Clearing Fields Group writes every byte where the model places it, and reads it from there *)
LayoutCancelReplaceClearingFieldsGroup ==
    \A at \in DOMAIN LaidCancelReplaceClearingFieldsGroup :
        LET laid == LaidCancelReplaceClearingFieldsGroup[at]
            read == DecodeCancelReplaceClearingFieldsGroup(laid.sent)
        IN  /\ EncodeCancelReplaceClearingFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Replace Clearing Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelReplaceClearingFieldsGroups ==
    << [ value |-> [ blockLengthShort                 |-> Placed(1, 1),
                     cancelReplaceClearingFieldsGroup |-> <<LaidCancelReplaceClearingFieldsGroup[1].value, LaidCancelReplaceClearingFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidCancelReplaceClearingFieldsGroup[1].sent \o LaidCancelReplaceClearingFieldsGroup[1].sent ] >>

(* Cancel Replace Clearing Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutCancelReplaceClearingFieldsGroups ==
    \A at \in DOMAIN LaidCancelReplaceClearingFieldsGroups :
        LET laid == LaidCancelReplaceClearingFieldsGroups[at]
            read == DecodeCancelReplaceClearingFieldsGroups(laid.sent)
        IN  /\ EncodeCancelReplaceClearingFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups2 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups2 ==
    \A at \in DOMAIN LaidNotUsedGroups2 :
        LET laid == LaidNotUsedGroups2[at]
            read == DecodeNotUsedGroups2(laid.sent)
        IN  /\ EncodeNotUsedGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Other Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtherNotUsedGroups2 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Other Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutOtherNotUsedGroups2 ==
    \A at \in DOMAIN LaidOtherNotUsedGroups2 :
        LET laid == LaidOtherNotUsedGroups2[at]
            read == DecodeOtherNotUsedGroups2(laid.sent)
        IN  /\ EncodeOtherNotUsedGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Additional Infos Group laid out: what each field holds, and the bytes the model sends it as *)
LaidAdditionalInfosGroup2 ==
    << [ value |-> [ longClientId |-> Placed(1, 16) ],
         sent  |-> Placed(1, 16) ] >>

(* Additional Infos Group writes every byte where the model places it, and reads it from there *)
LayoutAdditionalInfosGroup2 ==
    \A at \in DOMAIN LaidAdditionalInfosGroup2 :
        LET laid == LaidAdditionalInfosGroup2[at]
            read == DecodeAdditionalInfosGroup2(laid.sent)
        IN  /\ EncodeAdditionalInfosGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Additional Infos Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidAdditionalInfosGroups2 ==
    << [ value |-> [ blockLengthShort     |-> Placed(1, 1),
                     additionalInfosGroup |-> <<LaidAdditionalInfosGroup2[1].value, LaidAdditionalInfosGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidAdditionalInfosGroup2[1].sent \o LaidAdditionalInfosGroup2[1].sent ] >>

(* Additional Infos Groups writes every byte where the model places it, and reads it from there *)
LayoutAdditionalInfosGroups2 ==
    \A at \in DOMAIN LaidAdditionalInfosGroups2 :
        LET laid == LaidAdditionalInfosGroups2[at]
            read == DecodeAdditionalInfosGroups2(laid.sent)
        IN  /\ EncodeAdditionalInfosGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Replace Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelReplaceMessage ==
    << [ value |-> [ clMsgSeqNum                       |-> Placed(1, 4),
                     firmId                            |-> Placed(5, 8),
                     sendingTime                       |-> Placed(13, 8),
                     executionWithinFirmShortCode      |-> Placed(21, 4),
                     clientIdentificationShortcode     |-> Placed(25, 4),
                     clientOrderId                     |-> Placed(29, 8),
                     orderIdOptional                   |-> Placed(37, 8),
                     origClientOrderId                 |-> Placed(45, 8),
                     orderPxOptional                   |-> Placed(53, 8),
                     orderQty                          |-> Placed(61, 8),
                     symbolIndex                       |-> Placed(69, 4),
                     emm                               |-> Placed(73, 1),
                     side                              |-> Placed(74, 1),
                     orderType                         |-> Placed(75, 1),
                     timeInForce                       |-> Placed(76, 1),
                     accountTypeOptional               |-> Placed(77, 1),
                     lpRoleOptional                    |-> Placed(78, 1),
                     executionInstruction              |-> Placed(79, 1),
                     darkExecutionInstruction          |-> Placed(80, 1),
                     mifidIndicators                   |-> Placed(81, 1),
                     stpid                             |-> Placed(82, 2),
                     freeTextGroups                    |-> LaidFreeTextGroups2[1].value,
                     cancelReplaceOptionalFieldGroups  |-> LaidCancelReplaceOptionalFieldGroups[1].value,
                     cancelReplaceClearingFieldsGroups |-> LaidCancelReplaceClearingFieldsGroups[1].value,
                     notUsedGroups                     |-> LaidNotUsedGroups2[1].value,
                     otherNotUsedGroups                |-> LaidOtherNotUsedGroups2[1].value,
                     additionalInfosGroups             |-> LaidAdditionalInfosGroups2[1].value ],
         sent  |-> Placed(1, 83) \o LaidFreeTextGroups2[1].sent \o LaidCancelReplaceOptionalFieldGroups[1].sent \o LaidCancelReplaceClearingFieldsGroups[1].sent \o LaidNotUsedGroups2[1].sent \o LaidOtherNotUsedGroups2[1].sent \o LaidAdditionalInfosGroups2[1].sent ] >>

(* Cancel Replace Message writes every byte where the model places it, and reads it from there *)
LayoutCancelReplaceMessage ==
    \A at \in DOMAIN LaidCancelReplaceMessage :
        LET laid == LaidCancelReplaceMessage[at]
            read == DecodeCancelReplaceMessage(laid.sent)
        IN  /\ EncodeCancelReplaceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Collar Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCollarFieldsGroup ==
    << [ value |-> [ collarRejType       |-> Placed(1, 1),
                     breachedCollarPrice |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Collar Fields Group writes every byte where the model places it, and reads it from there *)
LayoutCollarFieldsGroup ==
    \A at \in DOMAIN LaidCollarFieldsGroup :
        LET laid == LaidCollarFieldsGroup[at]
            read == DecodeCollarFieldsGroup(laid.sent)
        IN  /\ EncodeCollarFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Collar Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCollarFieldsGroups ==
    << [ value |-> [ blockLengthShort  |-> Placed(1, 1),
                     collarFieldsGroup |-> <<LaidCollarFieldsGroup[1].value, LaidCollarFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidCollarFieldsGroup[1].sent \o LaidCollarFieldsGroup[1].sent ] >>

(* Collar Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutCollarFieldsGroups ==
    \A at \in DOMAIN LaidCollarFieldsGroups :
        LET laid == LaidCollarFieldsGroups[at]
            read == DecodeCollarFieldsGroups(laid.sent)
        IN  /\ EncodeCollarFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroup4 ==
    << [ value |-> [ executionWithinFirmShortCodeOptional |-> Placed(1, 4),
                     clientIdentificationShortcode        |-> Placed(5, 4),
                     mifidIndicatorsOptional              |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Mifid Fields Group writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroup4 ==
    \A at \in DOMAIN LaidMifidFieldsGroup4 :
        LET laid == LaidMifidFieldsGroup4[at]
            read == DecodeMifidFieldsGroup4(laid.sent)
        IN  /\ EncodeMifidFieldsGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroups4 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     mifidFieldsGroup |-> <<LaidMifidFieldsGroup4[1].value, LaidMifidFieldsGroup4[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMifidFieldsGroup4[1].sent \o LaidMifidFieldsGroup4[1].sent ] >>

(* Mifid Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroups4 ==
    \A at \in DOMAIN LaidMifidFieldsGroups4 :
        LET laid == LaidMifidFieldsGroups4[at]
            read == DecodeMifidFieldsGroups4(laid.sent)
        IN  /\ EncodeMifidFieldsGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRejectMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     firmIdOptional         |-> Placed(5, 8),
                     sendingTimeOptional    |-> Placed(13, 8),
                     oegInFromMember        |-> Placed(21, 8),
                     oegOutTimeToMe         |-> Placed(29, 8),
                     bookInOptional         |-> Placed(37, 8),
                     bookOutTimeOptional    |-> Placed(45, 8),
                     oegInFromMeOptional    |-> Placed(53, 8),
                     oegOutToMemberOptional |-> Placed(61, 8),
                     clientOrderIdOptional  |-> Placed(69, 8),
                     orderIdOptional        |-> Placed(77, 8),
                     symbolIndexOptional    |-> Placed(85, 4),
                     emmOptional            |-> Placed(89, 1),
                     rejectedMessage        |-> Placed(90, 1),
                     errorCode              |-> Placed(91, 2),
                     rejectedMessageId      |-> Placed(93, 2),
                     ackQualifiersOptional  |-> Placed(95, 1),
                     rejectionOrigin        |-> Placed(96, 1),
                     collarFieldsGroups     |-> LaidCollarFieldsGroups[1].value,
                     mifidFieldsGroups      |-> LaidMifidFieldsGroups4[1].value ],
         sent  |-> Placed(1, 96) \o LaidCollarFieldsGroups[1].sent \o LaidMifidFieldsGroups4[1].sent ] >>

(* Reject Message writes every byte where the model places it, and reads it from there *)
LayoutRejectMessage ==
    \A at \in DOMAIN LaidRejectMessage :
        LET laid == LaidRejectMessage[at]
            read == DecodeRejectMessage(laid.sent)
        IN  /\ EncodeRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidShortCodesGroup2 ==
    << [ value |-> [ investmentDecisionWFirmShortCode |-> Placed(1, 4),
                     nonExecutingBrokerShortCode      |-> Placed(5, 4),
                     clientIdentificationShortcode    |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Mifid Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutMifidShortCodesGroup2 ==
    \A at \in DOMAIN LaidMifidShortCodesGroup2 :
        LET laid == LaidMifidShortCodesGroup2[at]
            read == DecodeMifidShortCodesGroup2(laid.sent)
        IN  /\ EncodeMifidShortCodesGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidShortCodesGroups2 ==
    << [ value |-> [ blockLengthShort     |-> Placed(1, 1),
                     mifidShortCodesGroup |-> <<LaidMifidShortCodesGroup2[1].value, LaidMifidShortCodesGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMifidShortCodesGroup2[1].sent \o LaidMifidShortCodesGroup2[1].sent ] >>

(* Mifid Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutMifidShortCodesGroups2 ==
    \A at \in DOMAIN LaidMifidShortCodesGroups2 :
        LET laid == LaidMifidShortCodesGroups2[at]
            read == DecodeMifidShortCodesGroups2(laid.sent)
        IN  /\ EncodeMifidShortCodesGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Dataset Group laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingDatasetGroup ==
    << [ value |-> [ clearingFirmId      |-> Placed(1, 8),
                     clientId            |-> Placed(9, 8),
                     accountNumber       |-> Placed(17, 12),
                     technicalOrigin     |-> Placed(29, 1),
                     openClose           |-> Placed(30, 2),
                     clearingInstruction |-> Placed(32, 2),
                     freeText            |-> Placed(34, 18) ],
         sent  |-> Placed(1, 51) ] >>

(* Clearing Dataset Group writes every byte where the model places it, and reads it from there *)
LayoutClearingDatasetGroup ==
    \A at \in DOMAIN LaidClearingDatasetGroup :
        LET laid == LaidClearingDatasetGroup[at]
            read == DecodeClearingDatasetGroup(laid.sent)
        IN  /\ EncodeClearingDatasetGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Dataset Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingDatasetGroups ==
    << [ value |-> [ blockLengthShort     |-> Placed(1, 1),
                     clearingDatasetGroup |-> <<LaidClearingDatasetGroup[1].value, LaidClearingDatasetGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidClearingDatasetGroup[1].sent \o LaidClearingDatasetGroup[1].sent ] >>

(* Clearing Dataset Groups writes every byte where the model places it, and reads it from there *)
LayoutClearingDatasetGroups ==
    \A at \in DOMAIN LaidClearingDatasetGroups :
        LET laid == LaidClearingDatasetGroups[at]
            read == DecodeClearingDatasetGroups(laid.sent)
        IN  /\ EncodeClearingDatasetGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quotes Rep Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuotesRepGroup ==
    << [ value |-> [ bidSize     |-> Placed(1, 8),
                     bidPx       |-> Placed(9, 8),
                     offerSize   |-> Placed(17, 8),
                     offerPx     |-> Placed(25, 8),
                     symbolIndex |-> Placed(33, 4),
                     emm         |-> Placed(37, 1) ],
         sent  |-> Placed(1, 37) ] >>

(* Quotes Rep Group writes every byte where the model places it, and reads it from there *)
LayoutQuotesRepGroup ==
    \A at \in DOMAIN LaidQuotesRepGroup :
        LET laid == LaidQuotesRepGroup[at]
            read == DecodeQuotesRepGroup(laid.sent)
        IN  /\ EncodeQuotesRepGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quotes Rep Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuotesRepGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     quotesRepGroup   |-> <<LaidQuotesRepGroup[1].value, LaidQuotesRepGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidQuotesRepGroup[1].sent \o LaidQuotesRepGroup[1].sent ] >>

(* Quotes Rep Groups writes every byte where the model places it, and reads it from there *)
LayoutQuotesRepGroups ==
    \A at \in DOMAIN LaidQuotesRepGroups :
        LET laid == LaidQuotesRepGroups[at]
            read == DecodeQuotesRepGroups(laid.sent)
        IN  /\ EncodeQuotesRepGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quotes Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuotesMessage ==
    << [ value |-> [ clMsgSeqNum                  |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTime                  |-> Placed(13, 8),
                     clientOrderId                |-> Placed(21, 8),
                     executionWithinFirmShortCode |-> Placed(29, 4),
                     tradingCapacity              |-> Placed(33, 1),
                     accountType                  |-> Placed(34, 1),
                     lpRole                       |-> Placed(35, 1),
                     mifidIndicators              |-> Placed(36, 1),
                     rfeAnswer                    |-> Placed(37, 1),
                     executionInstructionOptional |-> Placed(38, 1),
                     stpid                        |-> Placed(39, 2),
                     mifidShortCodesGroups        |-> LaidMifidShortCodesGroups2[1].value,
                     clearingDatasetGroups        |-> LaidClearingDatasetGroups[1].value,
                     quotesRepGroups              |-> LaidQuotesRepGroups[1].value ],
         sent  |-> Placed(1, 40) \o LaidMifidShortCodesGroups2[1].sent \o LaidClearingDatasetGroups[1].sent \o LaidQuotesRepGroups[1].sent ] >>

(* Quotes Message writes every byte where the model places it, and reads it from there *)
LayoutQuotesMessage ==
    \A at \in DOMAIN LaidQuotesMessage :
        LET laid == LaidQuotesMessage[at]
            read == DecodeQuotesMessage(laid.sent)
        IN  /\ EncodeQuotesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Acks Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteAcksGroup ==
    << [ value |-> [ bidOrderId       |-> Placed(1, 8),
                     offerOrderId     |-> Placed(9, 8),
                     symbolIndex      |-> Placed(17, 4),
                     emm              |-> Placed(21, 1),
                     buyRevisionFlag  |-> Placed(22, 1),
                     sellRevisionFlag |-> Placed(23, 1),
                     bidErrorCode     |-> Placed(24, 2),
                     offerErrorCode   |-> Placed(26, 2) ],
         sent  |-> Placed(1, 27) ] >>

(* Quote Acks Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteAcksGroup ==
    \A at \in DOMAIN LaidQuoteAcksGroup :
        LET laid == LaidQuoteAcksGroup[at]
            read == DecodeQuoteAcksGroup(laid.sent)
        IN  /\ EncodeQuoteAcksGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Acks Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteAcksGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     quoteAcksGroup   |-> <<LaidQuoteAcksGroup[1].value, LaidQuoteAcksGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidQuoteAcksGroup[1].sent \o LaidQuoteAcksGroup[1].sent ] >>

(* Quote Acks Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteAcksGroups ==
    \A at \in DOMAIN LaidQuoteAcksGroups :
        LET laid == LaidQuoteAcksGroups[at]
            read == DecodeQuoteAcksGroups(laid.sent)
        IN  /\ EncodeQuoteAcksGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteAckMessage ==
    << [ value |-> [ msgSeqNum                            |-> Placed(1, 4),
                     firmId                               |-> Placed(5, 8),
                     sendingTimeOptional                  |-> Placed(13, 8),
                     oegInFromMember                      |-> Placed(21, 8),
                     oegOutTimeToMe                       |-> Placed(29, 8),
                     bookIn                               |-> Placed(37, 8),
                     bookOutTimeOptional                  |-> Placed(45, 8),
                     oegInFromMeOptional                  |-> Placed(53, 8),
                     oegOutToMemberOptional               |-> Placed(61, 8),
                     clientOrderId                        |-> Placed(69, 8),
                     accountType                          |-> Placed(77, 1),
                     lpRole                               |-> Placed(78, 1),
                     executionWithinFirmShortCodeOptional |-> Placed(79, 4),
                     ackQualifiersOptional                |-> Placed(83, 1),
                     quoteAcksGroups                      |-> LaidQuoteAcksGroups[1].value ],
         sent  |-> Placed(1, 83) \o LaidQuoteAcksGroups[1].sent ] >>

(* Quote Ack Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteAckMessage ==
    \A at \in DOMAIN LaidQuoteAckMessage :
        LET laid == LaidQuoteAckMessage[at]
            read == DecodeQuoteAckMessage(laid.sent)
        IN  /\ EncodeQuoteAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Free Text Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFreeTextGroup3 ==
    << [ value |-> [ freeText |-> Placed(1, 18) ],
         sent  |-> Placed(1, 18) ] >>

(* Free Text Group writes every byte where the model places it, and reads it from there *)
LayoutFreeTextGroup3 ==
    \A at \in DOMAIN LaidFreeTextGroup3 :
        LET laid == LaidFreeTextGroup3[at]
            read == DecodeFreeTextGroup3(laid.sent)
        IN  /\ EncodeFreeTextGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Free Text Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFreeTextGroups3 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     freeTextGroup    |-> <<LaidFreeTextGroup3[1].value, LaidFreeTextGroup3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidFreeTextGroup3[1].sent \o LaidFreeTextGroup3[1].sent ] >>

(* Free Text Groups writes every byte where the model places it, and reads it from there *)
LayoutFreeTextGroups3 ==
    \A at \in DOMAIN LaidFreeTextGroups3 :
        LET laid == LaidFreeTextGroups3[at]
            read == DecodeFreeTextGroups3(laid.sent)
        IN  /\ EncodeFreeTextGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Optional Field Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqOptionalFieldGroup ==
    << [ value |-> [ limitMatchingPrice |-> Placed(1, 8),
                     minimumNumberOfLPs |-> Placed(9, 1),
                     expirationDelay    |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Rfq Optional Field Group writes every byte where the model places it, and reads it from there *)
LayoutRfqOptionalFieldGroup ==
    \A at \in DOMAIN LaidRfqOptionalFieldGroup :
        LET laid == LaidRfqOptionalFieldGroup[at]
            read == DecodeRfqOptionalFieldGroup(laid.sent)
        IN  /\ EncodeRfqOptionalFieldGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Optional Field Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqOptionalFieldGroups ==
    << [ value |-> [ blockLengthShort      |-> Placed(1, 1),
                     rfqOptionalFieldGroup |-> <<LaidRfqOptionalFieldGroup[1].value, LaidRfqOptionalFieldGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidRfqOptionalFieldGroup[1].sent \o LaidRfqOptionalFieldGroup[1].sent ] >>

(* Rfq Optional Field Groups writes every byte where the model places it, and reads it from there *)
LayoutRfqOptionalFieldGroups ==
    \A at \in DOMAIN LaidRfqOptionalFieldGroups :
        LET laid == LaidRfqOptionalFieldGroups[at]
            read == DecodeRfqOptionalFieldGroups(laid.sent)
        IN  /\ EncodeRfqOptionalFieldGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestMessage ==
    << [ value |-> [ clMsgSeqNum                      |-> Placed(1, 4),
                     firmId                           |-> Placed(5, 8),
                     sendingTime                      |-> Placed(13, 8),
                     executionWithinFirmShortCode     |-> Placed(21, 4),
                     clientIdentificationShortcode    |-> Placed(25, 4),
                     clientOrderId                    |-> Placed(29, 8),
                     orderQty                         |-> Placed(37, 8),
                     symbolIndex                      |-> Placed(45, 4),
                     emm                              |-> Placed(49, 1),
                     sideOptional                     |-> Placed(50, 1),
                     firmIdPublication                |-> Placed(51, 1),
                     endClient                        |-> Placed(52, 11),
                     darkExecutionInstruction         |-> Placed(63, 1),
                     minOrderQty                      |-> Placed(64, 8),
                     accountTypeOptional              |-> Placed(72, 1),
                     tradingCapacityOptional          |-> Placed(73, 1),
                     mifidIndicatorsOptional          |-> Placed(74, 1),
                     investmentDecisionWFirmShortCode |-> Placed(75, 4),
                     nonExecutingBrokerShortCode      |-> Placed(79, 4),
                     clearingFirmId                   |-> Placed(83, 8),
                     clientId                         |-> Placed(91, 8),
                     accountNumber                    |-> Placed(99, 12),
                     technicalOrigin                  |-> Placed(111, 1),
                     openClose                        |-> Placed(112, 2),
                     clearingInstruction              |-> Placed(114, 2),
                     rfqType                          |-> Placed(116, 1),
                     freeTextGroups                   |-> LaidFreeTextGroups3[1].value,
                     rfqOptionalFieldGroups           |-> LaidRfqOptionalFieldGroups[1].value ],
         sent  |-> Placed(1, 116) \o LaidFreeTextGroups3[1].sent \o LaidRfqOptionalFieldGroups[1].sent ] >>

(* Quote Request Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestMessage ==
    \A at \in DOMAIN LaidQuoteRequestMessage :
        LET laid == LaidQuoteRequestMessage[at]
            read == DecodeQuoteRequestMessage(laid.sent)
        IN  /\ EncodeQuoteRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups3 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups3 ==
    \A at \in DOMAIN LaidNotUsedGroups3 :
        LET laid == LaidNotUsedGroups3[at]
            read == DecodeNotUsedGroups3(laid.sent)
        IN  /\ EncodeNotUsedGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Other Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtherNotUsedGroups3 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Other Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutOtherNotUsedGroups3 ==
    \A at \in DOMAIN LaidOtherNotUsedGroups3 :
        LET laid == LaidOtherNotUsedGroups3[at]
            read == DecodeOtherNotUsedGroups3(laid.sent)
        IN  /\ EncodeOtherNotUsedGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cancel Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCancelRequestMessage ==
    << [ value |-> [ clMsgSeqNum                   |-> Placed(1, 4),
                     firmId                        |-> Placed(5, 8),
                     sendingTime                   |-> Placed(13, 8),
                     executionWithinFirmShortCode  |-> Placed(21, 4),
                     clientIdentificationShortcode |-> Placed(25, 4),
                     clientOrderId                 |-> Placed(29, 8),
                     orderIdOptional               |-> Placed(37, 8),
                     origClientOrderId             |-> Placed(45, 8),
                     symbolIndex                   |-> Placed(53, 4),
                     emm                           |-> Placed(57, 1),
                     side                          |-> Placed(58, 1),
                     orderType                     |-> Placed(59, 1),
                     orderCategory                 |-> Placed(60, 1),
                     notUsedGroups                 |-> LaidNotUsedGroups3[1].value,
                     otherNotUsedGroups            |-> LaidOtherNotUsedGroups3[1].value ],
         sent  |-> Placed(1, 60) \o LaidNotUsedGroups3[1].sent \o LaidOtherNotUsedGroups3[1].sent ] >>

(* Cancel Request Message writes every byte where the model places it, and reads it from there *)
LayoutCancelRequestMessage ==
    \A at \in DOMAIN LaidCancelRequestMessage :
        LET laid == LaidCancelRequestMessage[at]
            read == DecodeCancelRequestMessage(laid.sent)
        IN  /\ EncodeCancelRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups4 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups4 ==
    \A at \in DOMAIN LaidNotUsedGroups4 :
        LET laid == LaidNotUsedGroups4[at]
            read == DecodeNotUsedGroups4(laid.sent)
        IN  /\ EncodeNotUsedGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Other Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtherNotUsedGroups4 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Other Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutOtherNotUsedGroups4 ==
    \A at \in DOMAIN LaidOtherNotUsedGroups4 :
        LET laid == LaidOtherNotUsedGroups4[at]
            read == DecodeOtherNotUsedGroups4(laid.sent)
        IN  /\ EncodeOtherNotUsedGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelMessage ==
    << [ value |-> [ clMsgSeqNum                        |-> Placed(1, 4),
                     firmId                             |-> Placed(5, 8),
                     sendingTime                        |-> Placed(13, 8),
                     executionWithinFirmShortCode       |-> Placed(21, 4),
                     clientIdentificationShortcode      |-> Placed(25, 4),
                     clientOrderId                      |-> Placed(29, 8),
                     symbolIndexOptional                |-> Placed(37, 4),
                     emmOptional                        |-> Placed(41, 1),
                     instrumentGroupCode                |-> Placed(42, 2),
                     sideOptional                       |-> Placed(44, 1),
                     logicalAccessIdOptional            |-> Placed(45, 4),
                     oePartitionIdOptional              |-> Placed(49, 2),
                     contractId                         |-> Placed(51, 4),
                     maturity                           |-> Placed(55, 8),
                     accountTypeOptional                |-> Placed(63, 1),
                     optionType                         |-> Placed(64, 1),
                     orderCategory                      |-> Placed(65, 1),
                     targetExecutionWithinFirmShortCode |-> Placed(66, 4),
                     behaviourInstruction               |-> Placed(70, 2),
                     notUsedGroups                      |-> LaidNotUsedGroups4[1].value,
                     otherNotUsedGroups                 |-> LaidOtherNotUsedGroups4[1].value ],
         sent  |-> Placed(1, 71) \o LaidNotUsedGroups4[1].sent \o LaidOtherNotUsedGroups4[1].sent ] >>

(* Mass Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelMessage ==
    \A at \in DOMAIN LaidMassCancelMessage :
        LET laid == LaidMassCancelMessage[at]
            read == DecodeMassCancelMessage(laid.sent)
        IN  /\ EncodeMassCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroup5 ==
    << [ value |-> [ executionWithinFirmShortCodeOptional |-> Placed(1, 4),
                     clientIdentificationShortcode        |-> Placed(5, 4),
                     mifidIndicatorsOptional              |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Mifid Fields Group writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroup5 ==
    \A at \in DOMAIN LaidMifidFieldsGroup5 :
        LET laid == LaidMifidFieldsGroup5[at]
            read == DecodeMifidFieldsGroup5(laid.sent)
        IN  /\ EncodeMifidFieldsGroup5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidFieldsGroups5 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     mifidFieldsGroup |-> <<LaidMifidFieldsGroup5[1].value, LaidMifidFieldsGroup5[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMifidFieldsGroup5[1].sent \o LaidMifidFieldsGroup5[1].sent ] >>

(* Mifid Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutMifidFieldsGroups5 ==
    \A at \in DOMAIN LaidMifidFieldsGroups5 :
        LET laid == LaidMifidFieldsGroups5[at]
            read == DecodeMifidFieldsGroups5(laid.sent)
        IN  /\ EncodeMifidFieldsGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mass Cancel Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMassCancelAckMessage ==
    << [ value |-> [ msgSeqNum                          |-> Placed(1, 4),
                     firmId                             |-> Placed(5, 8),
                     sendingTimeOptional                |-> Placed(13, 8),
                     oegInFromMember                    |-> Placed(21, 8),
                     oegOutTimeToMe                     |-> Placed(29, 8),
                     bookIn                             |-> Placed(37, 8),
                     bookOutTime                        |-> Placed(45, 8),
                     oegInFromMe                        |-> Placed(53, 8),
                     oegOutToMember                     |-> Placed(61, 8),
                     clientOrderId                      |-> Placed(69, 8),
                     totalAffectedOrders                |-> Placed(77, 4),
                     symbolIndexOptional                |-> Placed(81, 4),
                     emmOptional                        |-> Placed(85, 1),
                     instrumentGroupCode                |-> Placed(86, 2),
                     sideOptional                       |-> Placed(88, 1),
                     logicalAccessIdOptional            |-> Placed(89, 4),
                     oePartitionIdOptional              |-> Placed(93, 2),
                     contractId                         |-> Placed(95, 4),
                     maturity                           |-> Placed(99, 8),
                     accountTypeOptional                |-> Placed(107, 1),
                     optionType                         |-> Placed(108, 1),
                     orderCategory                      |-> Placed(109, 1),
                     ackQualifiersOptional              |-> Placed(110, 1),
                     targetExecutionWithinFirmShortCode |-> Placed(111, 4),
                     behaviourInstruction               |-> Placed(115, 2),
                     mifidFieldsGroups                  |-> LaidMifidFieldsGroups5[1].value ],
         sent  |-> Placed(1, 116) \o LaidMifidFieldsGroups5[1].sent ] >>

(* Mass Cancel Ack Message writes every byte where the model places it, and reads it from there *)
LayoutMassCancelAckMessage ==
    \A at \in DOMAIN LaidMassCancelAckMessage :
        LET laid == LaidMassCancelAckMessage[at]
            read == DecodeMassCancelAckMessage(laid.sent)
        IN  /\ EncodeMassCancelAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Order Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenOrderRequestMessage ==
    << [ value |-> [ clMsgSeqNum                   |-> Placed(1, 4),
                     firmId                        |-> Placed(5, 8),
                     sendingTime                   |-> Placed(13, 8),
                     executionWithinFirmShortCode  |-> Placed(21, 4),
                     clientIdentificationShortcode |-> Placed(25, 4),
                     clientOrderId                 |-> Placed(29, 8),
                     orderIdOptional               |-> Placed(37, 8),
                     origClientOrderId             |-> Placed(45, 8),
                     symbolIndex                   |-> Placed(53, 4),
                     emm                           |-> Placed(57, 1),
                     orderCategory                 |-> Placed(58, 1) ],
         sent  |-> Placed(1, 58) ] >>

(* Open Order Request Message writes every byte where the model places it, and reads it from there *)
LayoutOpenOrderRequestMessage ==
    \A at \in DOMAIN LaidOpenOrderRequestMessage :
        LET laid == LaidOpenOrderRequestMessage[at]
            read == DecodeOpenOrderRequestMessage(laid.sent)
        IN  /\ EncodeOpenOrderRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ownership Request Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnershipRequestAckMessage ==
    << [ value |-> [ msgSeqNum               |-> Placed(1, 4),
                     firmId                  |-> Placed(5, 8),
                     clientOrderId           |-> Placed(13, 8),
                     orderIdOptional         |-> Placed(21, 8),
                     symbolIndex             |-> Placed(29, 4),
                     logicalAccessIdOptional |-> Placed(33, 4),
                     oePartitionIdOptional   |-> Placed(37, 2),
                     totalAffectedOrders     |-> Placed(39, 4),
                     orderCategory           |-> Placed(43, 1) ],
         sent  |-> Placed(1, 43) ] >>

(* Ownership Request Ack Message writes every byte where the model places it, and reads it from there *)
LayoutOwnershipRequestAckMessage ==
    \A at \in DOMAIN LaidOwnershipRequestAckMessage :
        LET laid == LaidOwnershipRequestAckMessage[at]
            read == DecodeOwnershipRequestAckMessage(laid.sent)
        IN  /\ EncodeOwnershipRequestAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ownership Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOwnershipRequestMessage ==
    << [ value |-> [ clMsgSeqNum                   |-> Placed(1, 4),
                     firmId                        |-> Placed(5, 8),
                     sendingTime                   |-> Placed(13, 8),
                     executionWithinFirmShortCode  |-> Placed(21, 4),
                     clientIdentificationShortcode |-> Placed(25, 4),
                     clientOrderId                 |-> Placed(29, 8),
                     orderIdOptional               |-> Placed(37, 8),
                     origClientOrderId             |-> Placed(45, 8),
                     symbolIndex                   |-> Placed(53, 4),
                     emm                           |-> Placed(57, 1),
                     logicalAccessIdOptional       |-> Placed(58, 4),
                     oePartitionIdOptional         |-> Placed(62, 2),
                     orderCategory                 |-> Placed(64, 1) ],
         sent  |-> Placed(1, 64) ] >>

(* Ownership Request Message writes every byte where the model places it, and reads it from there *)
LayoutOwnershipRequestMessage ==
    \A at \in DOMAIN LaidOwnershipRequestMessage :
        LET laid == LaidOwnershipRequestMessage[at]
            read == DecodeOwnershipRequestMessage(laid.sent)
        IN  /\ EncodeOwnershipRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Bust Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBustNotificationMessage ==
    << [ value |-> [ msgSeqNum                   |-> Placed(1, 4),
                     firmId                      |-> Placed(5, 8),
                     bookIn                      |-> Placed(13, 8),
                     bookOutTimeOptional         |-> Placed(21, 8),
                     oegInFromMeOptional         |-> Placed(29, 8),
                     oegOutToMemberOptional      |-> Placed(37, 8),
                     symbolIndex                 |-> Placed(45, 4),
                     emm                         |-> Placed(49, 1),
                     executionId                 |-> Placed(50, 4),
                     lastTradedPx                |-> Placed(54, 8),
                     lastShares                  |-> Placed(62, 8),
                     lisTransactionId            |-> Placed(70, 4),
                     parentExecId                |-> Placed(74, 4),
                     parentSymbolIndex           |-> Placed(78, 4),
                     tradeUniqueIdentifier       |-> Placed(82, 16),
                     parentTradeUniqueIdentifier |-> Placed(98, 16) ],
         sent  |-> Placed(1, 113) ] >>

(* Trade Bust Notification Message writes every byte where the model places it, and reads it from there *)
LayoutTradeBustNotificationMessage ==
    \A at \in DOMAIN LaidTradeBustNotificationMessage :
        LET laid == LaidTradeBustNotificationMessage[at]
            read == DecodeTradeBustNotificationMessage(laid.sent)
        IN  /\ EncodeTradeBustNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Collar Breach Confirmation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCollarBreachConfirmationMessage ==
    << [ value |-> [ clMsgSeqNum                   |-> Placed(1, 4),
                     firmId                        |-> Placed(5, 8),
                     sendingTime                   |-> Placed(13, 8),
                     executionWithinFirmShortCode  |-> Placed(21, 4),
                     clientIdentificationShortcode |-> Placed(25, 4),
                     clientOrderId                 |-> Placed(29, 8),
                     symbolIndex                   |-> Placed(37, 4),
                     emm                           |-> Placed(41, 1),
                     orderIdOptional               |-> Placed(42, 8),
                     origClientOrderId             |-> Placed(50, 8) ],
         sent  |-> Placed(1, 57) ] >>

(* Collar Breach Confirmation Message writes every byte where the model places it, and reads it from there *)
LayoutCollarBreachConfirmationMessage ==
    \A at \in DOMAIN LaidCollarBreachConfirmationMessage :
        LET laid == LaidCollarBreachConfirmationMessage[at]
            read == DecodeCollarBreachConfirmationMessage(laid.sent)
        IN  /\ EncodeCollarBreachConfirmationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Input Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceInputMessage ==
    << [ value |-> [ clMsgSeqNum                   |-> Placed(1, 4),
                     firmId                        |-> Placed(5, 8),
                     sendingTime                   |-> Placed(13, 8),
                     executionWithinFirmShortCode  |-> Placed(21, 4),
                     clientIdentificationShortcode |-> Placed(25, 4),
                     clientOrderId                 |-> Placed(29, 8),
                     symbolIndex                   |-> Placed(37, 4),
                     emm                           |-> Placed(41, 1),
                     inputPriceType                |-> Placed(42, 1),
                     priceOptional                 |-> Placed(43, 8) ],
         sent  |-> Placed(1, 50) ] >>

(* Price Input Message writes every byte where the model places it, and reads it from there *)
LayoutPriceInputMessage ==
    \A at \in DOMAIN LaidPriceInputMessage :
        LET laid == LaidPriceInputMessage[at]
            read == DecodePriceInputMessage(laid.sent)
        IN  /\ EncodePriceInputMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Liquidity Provider Command Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLiquidityProviderCommandMessage ==
    << [ value |-> [ clMsgSeqNum                   |-> Placed(1, 4),
                     firmId                        |-> Placed(5, 8),
                     sendingTime                   |-> Placed(13, 8),
                     executionWithinFirmShortCode  |-> Placed(21, 4),
                     clientIdentificationShortcode |-> Placed(25, 4),
                     clientOrderId                 |-> Placed(29, 8),
                     symbolIndex                   |-> Placed(37, 4),
                     emm                           |-> Placed(41, 1),
                     lpActionCode                  |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Liquidity Provider Command Message writes every byte where the model places it, and reads it from there *)
LayoutLiquidityProviderCommandMessage ==
    \A at \in DOMAIN LaidLiquidityProviderCommandMessage :
        LET laid == LaidLiquidityProviderCommandMessage[at]
            read == DecodeLiquidityProviderCommandMessage(laid.sent)
        IN  /\ EncodeLiquidityProviderCommandMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask For Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAskForQuoteMessage ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     firmId      |-> Placed(5, 8),
                     symbolIndex |-> Placed(13, 4),
                     emm         |-> Placed(17, 1),
                     afqReason   |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Ask For Quote Message writes every byte where the model places it, and reads it from there *)
LayoutAskForQuoteMessage ==
    \A at \in DOMAIN LaidAskForQuoteMessage :
        LET laid == LaidAskForQuoteMessage[at]
            read == DecodeAskForQuoteMessage(laid.sent)
        IN  /\ EncodeAskForQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request For Execution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestForExecutionMessage ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     firmId      |-> Placed(5, 8),
                     symbolIndex |-> Placed(13, 4),
                     emm         |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Request For Execution Message writes every byte where the model places it, and reads it from there *)
LayoutRequestForExecutionMessage ==
    \A at \in DOMAIN LaidRequestForExecutionMessage :
        LET laid == LaidRequestForExecutionMessage[at]
            read == DecodeRequestForExecutionMessage(laid.sent)
        IN  /\ EncodeRequestForExecutionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqNotificationMessage ==
    << [ value |-> [ msgSeqNum                |-> Placed(1, 4),
                     firmId                   |-> Placed(5, 8),
                     bookIn                   |-> Placed(13, 8),
                     bookOutTimeOptional      |-> Placed(21, 8),
                     oegInFromMeOptional      |-> Placed(29, 8),
                     oegOutToMemberOptional   |-> Placed(37, 8),
                     quoteReqId               |-> Placed(45, 8),
                     orderQty                 |-> Placed(53, 8),
                     counterpartFirmId        |-> Placed(61, 8),
                     symbolIndex              |-> Placed(69, 4),
                     emm                      |-> Placed(73, 1),
                     rfqUpdateType            |-> Placed(74, 1),
                     sideOptional             |-> Placed(75, 1),
                     endClient                |-> Placed(76, 11),
                     darkExecutionInstruction |-> Placed(87, 1),
                     minOrderQty              |-> Placed(88, 8),
                     accountTypeOptional      |-> Placed(96, 1) ],
         sent  |-> Placed(1, 96) ] >>

(* Rfq Notification Message writes every byte where the model places it, and reads it from there *)
LayoutRfqNotificationMessage ==
    \A at \in DOMAIN LaidRfqNotificationMessage :
        LET laid == LaidRfqNotificationMessage[at]
            read == DecodeRfqNotificationMessage(laid.sent)
        IN  /\ EncodeRfqNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Matching Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqMatchingStatusMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     firmId                 |-> Placed(5, 8),
                     bookIn                 |-> Placed(13, 8),
                     bookOutTimeOptional    |-> Placed(21, 8),
                     oegInFromMeOptional    |-> Placed(29, 8),
                     oegOutToMemberOptional |-> Placed(37, 8),
                     quoteReqId             |-> Placed(45, 8),
                     potentialMatchingPx    |-> Placed(53, 8),
                     potentialMatchingQty   |-> Placed(61, 8),
                     symbolIndex            |-> Placed(69, 4),
                     emm                    |-> Placed(73, 1),
                     side                   |-> Placed(74, 1),
                     numberOfLps            |-> Placed(75, 1),
                     recipientType          |-> Placed(76, 1) ],
         sent  |-> Placed(1, 76) ] >>

(* Rfq Matching Status Message writes every byte where the model places it, and reads it from there *)
LayoutRfqMatchingStatusMessage ==
    \A at \in DOMAIN LaidRfqMatchingStatusMessage :
        LET laid == LaidRfqMatchingStatusMessage[at]
            read == DecodeRfqMatchingStatusMessage(laid.sent)
        IN  /\ EncodeRfqMatchingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfqlp Matching Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqlpMatchingStatusMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     firmId                 |-> Placed(5, 8),
                     bookIn                 |-> Placed(13, 8),
                     bookOutTimeOptional    |-> Placed(21, 8),
                     oegInFromMeOptional    |-> Placed(29, 8),
                     oegOutToMemberOptional |-> Placed(37, 8),
                     quoteReqId             |-> Placed(45, 8),
                     potentialMatchingQty   |-> Placed(53, 8),
                     symbolIndex            |-> Placed(61, 4),
                     emm                    |-> Placed(65, 1),
                     side                   |-> Placed(66, 1) ],
         sent  |-> Placed(1, 66) ] >>

(* Rfqlp Matching Status Message writes every byte where the model places it, and reads it from there *)
LayoutRfqlpMatchingStatusMessage ==
    \A at \in DOMAIN LaidRfqlpMatchingStatusMessage :
        LET laid == LaidRfqlpMatchingStatusMessage[at]
            read == DecodeRfqlpMatchingStatusMessage(laid.sent)
        IN  /\ EncodeRfqlpMatchingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups5 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups5 ==
    \A at \in DOMAIN LaidNotUsedGroups5 :
        LET laid == LaidNotUsedGroups5[at]
            read == DecodeNotUsedGroups5(laid.sent)
        IN  /\ EncodeNotUsedGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* User Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUserNotificationMessage ==
    << [ value |-> [ msgSeqNum                            |-> Placed(1, 4),
                     firmId                               |-> Placed(5, 8),
                     executionWithinFirmShortCodeOptional |-> Placed(13, 4),
                     clientIdentificationShortcode        |-> Placed(17, 4),
                     familyId                             |-> Placed(21, 8),
                     symbolIndexOptional                  |-> Placed(29, 4),
                     userStatus                           |-> Placed(33, 1),
                     logicalAccessIdOptional              |-> Placed(34, 4),
                     orderSizeLimit                       |-> Placed(38, 8),
                     orderAmountLimit                     |-> Placed(46, 8),
                     exposureSide                         |-> Placed(54, 1),
                     marketCondition                      |-> Placed(55, 1),
                     emmOptional                          |-> Placed(56, 1),
                     marketPlace                          |-> Placed(57, 3),
                     notUsedGroups                        |-> LaidNotUsedGroups5[1].value ],
         sent  |-> Placed(1, 59) \o LaidNotUsedGroups5[1].sent ] >>

(* User Notification Message writes every byte where the model places it, and reads it from there *)
LayoutUserNotificationMessage ==
    \A at \in DOMAIN LaidUserNotificationMessage :
        LET laid == LaidUserNotificationMessage[at]
            read == DecodeUserNotificationMessage(laid.sent)
        IN  /\ EncodeUserNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mm Sign In Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMmSignInMessage ==
    << [ value |-> [ clMsgSeqNum                  |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTime                  |-> Placed(13, 8),
                     logicalAccessId              |-> Placed(21, 4),
                     oePartitionId                |-> Placed(25, 2),
                     clientOrderId                |-> Placed(27, 8),
                     symbolIndex                  |-> Placed(35, 4),
                     emm                          |-> Placed(39, 1),
                     executionWithinFirmShortCode |-> Placed(40, 4),
                     clearingFirmId               |-> Placed(44, 8),
                     accountNumber                |-> Placed(52, 12),
                     technicalOrigin              |-> Placed(64, 1),
                     openClose                    |-> Placed(65, 2),
                     clearingInstruction          |-> Placed(67, 2),
                     freeText                     |-> Placed(69, 18),
                     longClientId                 |-> Placed(87, 16) ],
         sent  |-> Placed(1, 102) ] >>

(* Mm Sign In Message writes every byte where the model places it, and reads it from there *)
LayoutMmSignInMessage ==
    \A at \in DOMAIN LaidMmSignInMessage :
        LET laid == LaidMmSignInMessage[at]
            read == DecodeMmSignInMessage(laid.sent)
        IN  /\ EncodeMmSignInMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mm Sign In Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMmSignInAckMessage ==
    << [ value |-> [ msgSeqNum                    |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTimeOptional          |-> Placed(13, 8),
                     oegInFromMember              |-> Placed(21, 8),
                     oegOutTimeToMe               |-> Placed(29, 8),
                     bookIn                       |-> Placed(37, 8),
                     bookOutTimeOptional          |-> Placed(45, 8),
                     oegInFromMeOptional          |-> Placed(53, 8),
                     oegOutToMemberOptional       |-> Placed(61, 8),
                     logicalAccessId              |-> Placed(69, 4),
                     oePartitionId                |-> Placed(73, 2),
                     clientOrderId                |-> Placed(75, 8),
                     symbolIndex                  |-> Placed(83, 4),
                     emm                          |-> Placed(87, 1),
                     executionWithinFirmShortCode |-> Placed(88, 4),
                     clearingFirmId               |-> Placed(92, 8),
                     accountNumber                |-> Placed(100, 12),
                     technicalOrigin              |-> Placed(112, 1),
                     openClose                    |-> Placed(113, 2),
                     clearingInstruction          |-> Placed(115, 2),
                     freeText                     |-> Placed(117, 18),
                     longClientId                 |-> Placed(135, 16) ],
         sent  |-> Placed(1, 150) ] >>

(* Mm Sign In Ack Message writes every byte where the model places it, and reads it from there *)
LayoutMmSignInAckMessage ==
    \A at \in DOMAIN LaidMmSignInAckMessage :
        LET laid == LaidMmSignInAckMessage[at]
            read == DecodeMmSignInAckMessage(laid.sent)
        IN  /\ EncodeMmSignInAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Synchronization Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentSynchronizationGroup ==
    << [ value |-> [ symbolIndex |-> Placed(1, 4),
                     emm         |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Instrument Synchronization Group writes every byte where the model places it, and reads it from there *)
LayoutInstrumentSynchronizationGroup ==
    \A at \in DOMAIN LaidInstrumentSynchronizationGroup :
        LET laid == LaidInstrumentSynchronizationGroup[at]
            read == DecodeInstrumentSynchronizationGroup(laid.sent)
        IN  /\ EncodeInstrumentSynchronizationGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Synchronization Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentSynchronizationGroups ==
    << [ value |-> [ blockLengthShort               |-> Placed(1, 1),
                     instrumentSynchronizationGroup |-> <<LaidInstrumentSynchronizationGroup[1].value, LaidInstrumentSynchronizationGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidInstrumentSynchronizationGroup[1].sent \o LaidInstrumentSynchronizationGroup[1].sent ] >>

(* Instrument Synchronization Groups writes every byte where the model places it, and reads it from there *)
LayoutInstrumentSynchronizationGroups ==
    \A at \in DOMAIN LaidInstrumentSynchronizationGroups :
        LET laid == LaidInstrumentSynchronizationGroups[at]
            read == DecodeInstrumentSynchronizationGroups(laid.sent)
        IN  /\ EncodeInstrumentSynchronizationGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Synchronization List Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentSynchronizationListMessage ==
    << [ value |-> [ msgSeqNum                       |-> Placed(1, 4),
                     oegOutToMemberOptional          |-> Placed(5, 8),
                     resynchronizationId             |-> Placed(13, 2),
                     instrumentSynchronizationGroups |-> LaidInstrumentSynchronizationGroups[1].value ],
         sent  |-> Placed(1, 14) \o LaidInstrumentSynchronizationGroups[1].sent ] >>

(* Instrument Synchronization List Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentSynchronizationListMessage ==
    \A at \in DOMAIN LaidInstrumentSynchronizationListMessage :
        LET laid == LaidInstrumentSynchronizationListMessage[at]
            read == DecodeInstrumentSynchronizationListMessage(laid.sent)
        IN  /\ EncodeInstrumentSynchronizationListMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Synchronization Time Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSynchronizationTimeMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     oegOutToMemberOptional |-> Placed(5, 8),
                     resynchronizationId    |-> Placed(13, 2),
                     lastBookInTime         |-> Placed(15, 8) ],
         sent  |-> Placed(1, 22) ] >>

(* Synchronization Time Message writes every byte where the model places it, and reads it from there *)
LayoutSynchronizationTimeMessage ==
    \A at \in DOMAIN LaidSynchronizationTimeMessage :
        LET laid == LaidSynchronizationTimeMessage[at]
            read == DecodeSynchronizationTimeMessage(laid.sent)
        IN  /\ EncodeSynchronizationTimeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyLegsGroup ==
    << [ value |-> [ legSymbolIndex     |-> Placed(1, 4),
                     legRatio           |-> Placed(5, 4),
                     legSecurityType    |-> Placed(9, 1),
                     legPutOrCall       |-> Placed(10, 1),
                     legPriceOptional   |-> Placed(11, 8),
                     legStrikePrice     |-> Placed(19, 8),
                     legLastTradingDate |-> Placed(27, 8),
                     legSide            |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Strategy Legs Group writes every byte where the model places it, and reads it from there *)
LayoutStrategyLegsGroup ==
    \A at \in DOMAIN LaidStrategyLegsGroup :
        LET laid == LaidStrategyLegsGroup[at]
            read == DecodeStrategyLegsGroup(laid.sent)
        IN  /\ EncodeStrategyLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyLegsGroups ==
    << [ value |-> [ blockLengthShort  |-> Placed(1, 1),
                     strategyLegsGroup |-> <<LaidStrategyLegsGroup[1].value, LaidStrategyLegsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidStrategyLegsGroup[1].sent \o LaidStrategyLegsGroup[1].sent ] >>

(* Strategy Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutStrategyLegsGroups ==
    \A at \in DOMAIN LaidStrategyLegsGroups :
        LET laid == LaidStrategyLegsGroups[at]
            read == DecodeStrategyLegsGroups(laid.sent)
        IN  /\ EncodeStrategyLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionRequestMessage ==
    << [ value |-> [ clMsgSeqNum         |-> Placed(1, 4),
                     firmId              |-> Placed(5, 8),
                     sendingTime         |-> Placed(13, 8),
                     securityReqId       |-> Placed(21, 8),
                     contractSymbolIndex |-> Placed(29, 4),
                     strategyCode        |-> Placed(33, 1),
                     strategyLegsGroups  |-> LaidStrategyLegsGroups[1].value ],
         sent  |-> Placed(1, 33) \o LaidStrategyLegsGroups[1].sent ] >>

(* Security Definition Request Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionRequestMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionRequestMessage :
        LET laid == LaidSecurityDefinitionRequestMessage[at]
            read == DecodeSecurityDefinitionRequestMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionAckMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     firmId                 |-> Placed(5, 8),
                     sendingTimeOptional    |-> Placed(13, 8),
                     oegInFromMember        |-> Placed(21, 8),
                     oegOutTimeToMe         |-> Placed(29, 8),
                     bookInOptional         |-> Placed(37, 8),
                     bookOutTimeOptional    |-> Placed(45, 8),
                     oegInFromMeOptional    |-> Placed(53, 8),
                     oegOutToMemberOptional |-> Placed(61, 8),
                     securityReqId          |-> Placed(69, 8),
                     symbolIndex            |-> Placed(77, 4) ],
         sent  |-> Placed(1, 80) ] >>

(* Security Definition Ack Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionAckMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionAckMessage :
        LET laid == LaidSecurityDefinitionAckMessage[at]
            read == DecodeSecurityDefinitionAckMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mmp Request Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMmpRequestGroup ==
    << [ value |-> [ protectionType      |-> Placed(1, 1),
                     protectionThreshold |-> Placed(2, 8),
                     breachAction        |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Mmp Request Group writes every byte where the model places it, and reads it from there *)
LayoutMmpRequestGroup ==
    \A at \in DOMAIN LaidMmpRequestGroup :
        LET laid == LaidMmpRequestGroup[at]
            read == DecodeMmpRequestGroup(laid.sent)
        IN  /\ EncodeMmpRequestGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mmp Request Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMmpRequestGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     mmpRequestGroup  |-> <<LaidMmpRequestGroup[1].value, LaidMmpRequestGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMmpRequestGroup[1].sent \o LaidMmpRequestGroup[1].sent ] >>

(* Mmp Request Groups writes every byte where the model places it, and reads it from there *)
LayoutMmpRequestGroups ==
    \A at \in DOMAIN LaidMmpRequestGroups :
        LET laid == LaidMmpRequestGroups[at]
            read == DecodeMmpRequestGroups(laid.sent)
        IN  /\ EncodeMmpRequestGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mm Protection Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMmProtectionRequestMessage ==
    << [ value |-> [ clMsgSeqNum                  |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTime                  |-> Placed(13, 8),
                     clientOrderId                |-> Placed(21, 8),
                     executionWithinFirmShortCode |-> Placed(29, 4),
                     symbolIndex                  |-> Placed(33, 4),
                     emm                          |-> Placed(37, 1),
                     requestType                  |-> Placed(38, 1),
                     mmpRequestGroups             |-> LaidMmpRequestGroups[1].value ],
         sent  |-> Placed(1, 38) \o LaidMmpRequestGroups[1].sent ] >>

(* Mm Protection Request Message writes every byte where the model places it, and reads it from there *)
LayoutMmProtectionRequestMessage ==
    \A at \in DOMAIN LaidMmProtectionRequestMessage :
        LET laid == LaidMmProtectionRequestMessage[at]
            read == DecodeMmProtectionRequestMessage(laid.sent)
        IN  /\ EncodeMmProtectionRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mmp Ack Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMmpAckGroup ==
    << [ value |-> [ protectionTypeOptional |-> Placed(1, 1),
                     protectionThreshold    |-> Placed(2, 8),
                     breachAction           |-> Placed(10, 1),
                     currentMmpPosition     |-> Placed(11, 8),
                     breachStatus           |-> Placed(19, 1) ],
         sent  |-> Placed(1, 19) ] >>

(* Mmp Ack Group writes every byte where the model places it, and reads it from there *)
LayoutMmpAckGroup ==
    \A at \in DOMAIN LaidMmpAckGroup :
        LET laid == LaidMmpAckGroup[at]
            read == DecodeMmpAckGroup(laid.sent)
        IN  /\ EncodeMmpAckGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mmp Ack Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMmpAckGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     mmpAckGroup      |-> <<LaidMmpAckGroup[1].value, LaidMmpAckGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMmpAckGroup[1].sent \o LaidMmpAckGroup[1].sent ] >>

(* Mmp Ack Groups writes every byte where the model places it, and reads it from there *)
LayoutMmpAckGroups ==
    \A at \in DOMAIN LaidMmpAckGroups :
        LET laid == LaidMmpAckGroups[at]
            read == DecodeMmpAckGroups(laid.sent)
        IN  /\ EncodeMmpAckGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mm Protection Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMmProtectionAckMessage ==
    << [ value |-> [ msgSeqNum                    |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTimeOptional          |-> Placed(13, 8),
                     oegInFromMember              |-> Placed(21, 8),
                     oegOutTimeToMe               |-> Placed(29, 8),
                     bookInOptional               |-> Placed(37, 8),
                     bookOutTimeOptional          |-> Placed(45, 8),
                     oegInFromMeOptional          |-> Placed(53, 8),
                     oegOutToMemberOptional       |-> Placed(61, 8),
                     clientOrderIdOptional        |-> Placed(69, 8),
                     executionWithinFirmShortCode |-> Placed(77, 4),
                     symbolIndex                  |-> Placed(81, 4),
                     emm                          |-> Placed(85, 1),
                     mmpExecutionType             |-> Placed(86, 1),
                     mmpAckGroups                 |-> LaidMmpAckGroups[1].value ],
         sent  |-> Placed(1, 86) \o LaidMmpAckGroups[1].sent ] >>

(* Mm Protection Ack Message writes every byte where the model places it, and reads it from there *)
LayoutMmProtectionAckMessage ==
    \A at \in DOMAIN LaidMmProtectionAckMessage :
        LET laid == LaidMmProtectionAckMessage[at]
            read == DecodeMmProtectionAckMessage(laid.sent)
        IN  /\ EncodeMmProtectionAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleLegsGroup ==
    << [ value |-> [ legSymbolIndex     |-> Placed(1, 4),
                     legPrice           |-> Placed(5, 8),
                     bidQuantity        |-> Placed(13, 8),
                     offerQuantity      |-> Placed(21, 8),
                     legSideOptional    |-> Placed(29, 1),
                     legStrikePrice     |-> Placed(30, 8),
                     legRatioOptional   |-> Placed(38, 4),
                     legPutOrCall       |-> Placed(42, 1),
                     legSecurityType    |-> Placed(43, 1),
                     legLastTradingDate |-> Placed(44, 8) ],
         sent  |-> Placed(1, 51) ] >>

(* Wholesale Legs Group writes every byte where the model places it, and reads it from there *)
LayoutWholesaleLegsGroup ==
    \A at \in DOMAIN LaidWholesaleLegsGroup :
        LET laid == LaidWholesaleLegsGroup[at]
            read == DecodeWholesaleLegsGroup(laid.sent)
        IN  /\ EncodeWholesaleLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleLegsGroups ==
    << [ value |-> [ blockLengthShort   |-> Placed(1, 1),
                     wholesaleLegsGroup |-> <<LaidWholesaleLegsGroup[1].value, LaidWholesaleLegsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidWholesaleLegsGroup[1].sent \o LaidWholesaleLegsGroup[1].sent ] >>

(* Wholesale Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutWholesaleLegsGroups ==
    \A at \in DOMAIN LaidWholesaleLegsGroups :
        LET laid == LaidWholesaleLegsGroups[at]
            read == DecodeWholesaleLegsGroups(laid.sent)
        IN  /\ EncodeWholesaleLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Client Group laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleClientGroup ==
    << [ value |-> [ symbolIndex                      |-> Placed(1, 4),
                     side                             |-> Placed(5, 1),
                     accountType                      |-> Placed(6, 1),
                     clearingFirmId                   |-> Placed(7, 8),
                     longClientId                     |-> Placed(15, 16),
                     accountNumber                    |-> Placed(31, 12),
                     technicalOrigin                  |-> Placed(43, 1),
                     openClose                        |-> Placed(44, 2),
                     clearingInstruction              |-> Placed(46, 2),
                     freeText                         |-> Placed(48, 18),
                     nonExecutingClientId             |-> Placed(66, 2),
                     investmentDecisionWFirmShortCode |-> Placed(68, 4),
                     nonExecutingBrokerShortCode      |-> Placed(72, 4),
                     clientIdentificationShortcode    |-> Placed(76, 4),
                     tradingCapacityOptional          |-> Placed(80, 1) ],
         sent  |-> Placed(1, 80) ] >>

(* Wholesale Client Group writes every byte where the model places it, and reads it from there *)
LayoutWholesaleClientGroup ==
    \A at \in DOMAIN LaidWholesaleClientGroup :
        LET laid == LaidWholesaleClientGroup[at]
            read == DecodeWholesaleClientGroup(laid.sent)
        IN  /\ EncodeWholesaleClientGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Client Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleClientGroups ==
    << [ value |-> [ blockLengthShort     |-> Placed(1, 1),
                     wholesaleClientGroup |-> <<LaidWholesaleClientGroup[1].value, LaidWholesaleClientGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidWholesaleClientGroup[1].sent \o LaidWholesaleClientGroup[1].sent ] >>

(* Wholesale Client Groups writes every byte where the model places it, and reads it from there *)
LayoutWholesaleClientGroups ==
    \A at \in DOMAIN LaidWholesaleClientGroups :
        LET laid == LaidWholesaleClientGroups[at]
            read == DecodeWholesaleClientGroups(laid.sent)
        IN  /\ EncodeWholesaleClientGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* New Wholesale Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNewWholesaleOrderMessage ==
    << [ value |-> [ clMsgSeqNum                  |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTime                  |-> Placed(13, 8),
                     clientOrderId                |-> Placed(21, 8),
                     contractSymbolIndex          |-> Placed(29, 4),
                     wholesaleTradeType           |-> Placed(33, 1),
                     lisTransactionId             |-> Placed(34, 4),
                     strategyCodeOptional         |-> Placed(38, 1),
                     price                        |-> Placed(39, 8),
                     quantity                     |-> Placed(47, 8),
                     executionWithinFirmShortCode |-> Placed(55, 4),
                     mifidIndicators              |-> Placed(59, 1),
                     wholesaleSide                |-> Placed(60, 1),
                     escbMembership               |-> Placed(61, 1),
                     messagePriceNotation         |-> Placed(62, 1),
                     wholesaleLegsGroups          |-> LaidWholesaleLegsGroups[1].value,
                     wholesaleClientGroups        |-> LaidWholesaleClientGroups[1].value ],
         sent  |-> Placed(1, 62) \o LaidWholesaleLegsGroups[1].sent \o LaidWholesaleClientGroups[1].sent ] >>

(* New Wholesale Order Message writes every byte where the model places it, and reads it from there *)
LayoutNewWholesaleOrderMessage ==
    \A at \in DOMAIN LaidNewWholesaleOrderMessage :
        LET laid == LaidNewWholesaleOrderMessage[at]
            read == DecodeNewWholesaleOrderMessage(laid.sent)
        IN  /\ EncodeNewWholesaleOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Ack Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleAckLegsGroup ==
    << [ value |-> [ legSymbolIndex  |-> Placed(1, 4),
                     legBidOrderId   |-> Placed(5, 8),
                     legOfferOrderId |-> Placed(13, 8),
                     legSideOptional |-> Placed(21, 1),
                     legErrorCode    |-> Placed(22, 2) ],
         sent  |-> Placed(1, 23) ] >>

(* Wholesale Ack Legs Group writes every byte where the model places it, and reads it from there *)
LayoutWholesaleAckLegsGroup ==
    \A at \in DOMAIN LaidWholesaleAckLegsGroup :
        LET laid == LaidWholesaleAckLegsGroup[at]
            read == DecodeWholesaleAckLegsGroup(laid.sent)
        IN  /\ EncodeWholesaleAckLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Ack Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleAckLegsGroups ==
    << [ value |-> [ blockLengthShort      |-> Placed(1, 1),
                     wholesaleAckLegsGroup |-> <<LaidWholesaleAckLegsGroup[1].value, LaidWholesaleAckLegsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidWholesaleAckLegsGroup[1].sent \o LaidWholesaleAckLegsGroup[1].sent ] >>

(* Wholesale Ack Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutWholesaleAckLegsGroups ==
    \A at \in DOMAIN LaidWholesaleAckLegsGroups :
        LET laid == LaidWholesaleAckLegsGroups[at]
            read == DecodeWholesaleAckLegsGroups(laid.sent)
        IN  /\ EncodeWholesaleAckLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Ack Clearing Group laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleAckClearingGroup ==
    << [ value |-> [ symbolIndex                      |-> Placed(1, 4),
                     side                             |-> Placed(5, 1),
                     investmentDecisionWFirmShortCode |-> Placed(6, 4),
                     nonExecutingBrokerShortCode      |-> Placed(10, 4),
                     clientIdentificationShortcode    |-> Placed(14, 4),
                     nonExecutingClientId             |-> Placed(18, 2) ],
         sent  |-> Placed(1, 19) ] >>

(* Wholesale Ack Clearing Group writes every byte where the model places it, and reads it from there *)
LayoutWholesaleAckClearingGroup ==
    \A at \in DOMAIN LaidWholesaleAckClearingGroup :
        LET laid == LaidWholesaleAckClearingGroup[at]
            read == DecodeWholesaleAckClearingGroup(laid.sent)
        IN  /\ EncodeWholesaleAckClearingGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Ack Clearing Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleAckClearingGroups ==
    << [ value |-> [ blockLengthShort          |-> Placed(1, 1),
                     wholesaleAckClearingGroup |-> <<LaidWholesaleAckClearingGroup[1].value, LaidWholesaleAckClearingGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidWholesaleAckClearingGroup[1].sent \o LaidWholesaleAckClearingGroup[1].sent ] >>

(* Wholesale Ack Clearing Groups writes every byte where the model places it, and reads it from there *)
LayoutWholesaleAckClearingGroups ==
    \A at \in DOMAIN LaidWholesaleAckClearingGroups :
        LET laid == LaidWholesaleAckClearingGroups[at]
            read == DecodeWholesaleAckClearingGroups(laid.sent)
        IN  /\ EncodeWholesaleAckClearingGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wholesale Order Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidWholesaleOrderAckMessage ==
    << [ value |-> [ msgSeqNum                    |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTimeOptional          |-> Placed(13, 8),
                     oegInFromMember              |-> Placed(21, 8),
                     oegOutTimeToMe               |-> Placed(29, 8),
                     bookInOptional               |-> Placed(37, 8),
                     bookOutTimeOptional          |-> Placed(45, 8),
                     oegInFromMeOptional          |-> Placed(53, 8),
                     oegOutToMemberOptional       |-> Placed(61, 8),
                     clientOrderIdOptional        |-> Placed(69, 8),
                     contractSymbolIndex          |-> Placed(77, 4),
                     wholesaleTradeType           |-> Placed(81, 1),
                     lisTransactionId             |-> Placed(82, 4),
                     strategyCodeOptional         |-> Placed(86, 1),
                     priceOptional                |-> Placed(87, 8),
                     quantityOptional             |-> Placed(95, 8),
                     executionWithinFirmShortCode |-> Placed(103, 4),
                     mifidIndicators              |-> Placed(107, 1),
                     wholesaleSide                |-> Placed(108, 1),
                     escbMembership               |-> Placed(109, 1),
                     responseType                 |-> Placed(110, 1),
                     errorCode                    |-> Placed(111, 2),
                     ackQualifiers                |-> Placed(113, 1),
                     wholesaleAckLegsGroups       |-> LaidWholesaleAckLegsGroups[1].value,
                     wholesaleAckClearingGroups   |-> LaidWholesaleAckClearingGroups[1].value ],
         sent  |-> Placed(1, 113) \o LaidWholesaleAckLegsGroups[1].sent \o LaidWholesaleAckClearingGroups[1].sent ] >>

(* Wholesale Order Ack Message writes every byte where the model places it, and reads it from there *)
LayoutWholesaleOrderAckMessage ==
    \A at \in DOMAIN LaidWholesaleOrderAckMessage :
        LET laid == LaidWholesaleOrderAckMessage[at]
            read == DecodeWholesaleOrderAckMessage(laid.sent)
        IN  /\ EncodeWholesaleOrderAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Request For Implied Execution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRequestForImpliedExecutionMessage ==
    << [ value |-> [ clMsgSeqNum                   |-> Placed(1, 4),
                     firmId                        |-> Placed(5, 8),
                     sendingTime                   |-> Placed(13, 8),
                     clientOrderId                 |-> Placed(21, 8),
                     symbolIndex                   |-> Placed(29, 4),
                     emm                           |-> Placed(33, 1),
                     orderId                       |-> Placed(34, 8),
                     executionWithinFirmShortCode  |-> Placed(42, 4),
                     clientIdentificationShortcode |-> Placed(46, 4),
                     mifidIndicators               |-> Placed(50, 1) ],
         sent  |-> Placed(1, 50) ] >>

(* Request For Implied Execution Message writes every byte where the model places it, and reads it from there *)
LayoutRequestForImpliedExecutionMessage ==
    \A at \in DOMAIN LaidRequestForImpliedExecutionMessage :
        LET laid == LaidRequestForImpliedExecutionMessage[at]
            read == DecodeRequestForImpliedExecutionMessage(laid.sent)
        IN  /\ EncodeRequestForImpliedExecutionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Free Text Group laid out: what each field holds, and the bytes the model sends it as *)
LaidFreeTextGroup4 ==
    << [ value |-> [ freeText |-> Placed(1, 18) ],
         sent  |-> Placed(1, 18) ] >>

(* Free Text Group writes every byte where the model places it, and reads it from there *)
LayoutFreeTextGroup4 ==
    \A at \in DOMAIN LaidFreeTextGroup4 :
        LET laid == LaidFreeTextGroup4[at]
            read == DecodeFreeTextGroup4(laid.sent)
        IN  /\ EncodeFreeTextGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Free Text Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidFreeTextGroups4 ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     freeTextGroup    |-> <<LaidFreeTextGroup4[1].value, LaidFreeTextGroup4[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidFreeTextGroup4[1].sent \o LaidFreeTextGroup4[1].sent ] >>

(* Free Text Groups writes every byte where the model places it, and reads it from there *)
LayoutFreeTextGroups4 ==
    \A at \in DOMAIN LaidFreeTextGroups4 :
        LET laid == LaidFreeTextGroups4[at]
            read == DecodeFreeTextGroups4(laid.sent)
        IN  /\ EncodeFreeTextGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidShortCodesGroup3 ==
    << [ value |-> [ investmentDecisionWFirmShortCode |-> Placed(1, 4),
                     nonExecutingBrokerShortCode      |-> Placed(5, 4),
                     clientIdentificationShortcode    |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Mifid Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutMifidShortCodesGroup3 ==
    \A at \in DOMAIN LaidMifidShortCodesGroup3 :
        LET laid == LaidMifidShortCodesGroup3[at]
            read == DecodeMifidShortCodesGroup3(laid.sent)
        IN  /\ EncodeMifidShortCodesGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mifid Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMifidShortCodesGroups3 ==
    << [ value |-> [ blockLengthShort     |-> Placed(1, 1),
                     mifidShortCodesGroup |-> <<LaidMifidShortCodesGroup3[1].value, LaidMifidShortCodesGroup3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMifidShortCodesGroup3[1].sent \o LaidMifidShortCodesGroup3[1].sent ] >>

(* Mifid Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutMifidShortCodesGroups3 ==
    \A at \in DOMAIN LaidMifidShortCodesGroups3 :
        LET laid == LaidMifidShortCodesGroups3[at]
            read == DecodeMifidShortCodesGroups3(laid.sent)
        IN  /\ EncodeMifidShortCodesGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Clearing Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossClearingFieldsGroup ==
    << [ value |-> [ clearingFirmId          |-> Placed(1, 8),
                     longClientId            |-> Placed(9, 16),
                     accountNumber           |-> Placed(25, 12),
                     technicalOrigin         |-> Placed(37, 1),
                     openClose               |-> Placed(38, 2),
                     clearingInstruction     |-> Placed(40, 2),
                     accountType             |-> Placed(42, 1),
                     tradingCapacityOptional |-> Placed(43, 1) ],
         sent  |-> Placed(1, 43) ] >>

(* Cross Clearing Fields Group writes every byte where the model places it, and reads it from there *)
LayoutCrossClearingFieldsGroup ==
    \A at \in DOMAIN LaidCrossClearingFieldsGroup :
        LET laid == LaidCrossClearingFieldsGroup[at]
            read == DecodeCrossClearingFieldsGroup(laid.sent)
        IN  /\ EncodeCrossClearingFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Clearing Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossClearingFieldsGroups ==
    << [ value |-> [ blockLengthShort         |-> Placed(1, 1),
                     crossClearingFieldsGroup |-> <<LaidCrossClearingFieldsGroup[1].value, LaidCrossClearingFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidCrossClearingFieldsGroup[1].sent \o LaidCrossClearingFieldsGroup[1].sent ] >>

(* Cross Clearing Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutCrossClearingFieldsGroups ==
    \A at \in DOMAIN LaidCrossClearingFieldsGroups :
        LET laid == LaidCrossClearingFieldsGroups[at]
            read == DecodeCrossClearingFieldsGroups(laid.sent)
        IN  /\ EncodeCrossClearingFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Strategy Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossStrategyFieldsGroup ==
    << [ value |-> [ legLastPx       |-> Placed(1, 8),
                     legLastQty      |-> Placed(9, 8),
                     legInstrumentId |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Cross Strategy Fields Group writes every byte where the model places it, and reads it from there *)
LayoutCrossStrategyFieldsGroup ==
    \A at \in DOMAIN LaidCrossStrategyFieldsGroup :
        LET laid == LaidCrossStrategyFieldsGroup[at]
            read == DecodeCrossStrategyFieldsGroup(laid.sent)
        IN  /\ EncodeCrossStrategyFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Strategy Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossStrategyFieldsGroups ==
    << [ value |-> [ blockLengthShort         |-> Placed(1, 1),
                     crossStrategyFieldsGroup |-> <<LaidCrossStrategyFieldsGroup[1].value, LaidCrossStrategyFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidCrossStrategyFieldsGroup[1].sent \o LaidCrossStrategyFieldsGroup[1].sent ] >>

(* Cross Strategy Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutCrossStrategyFieldsGroups ==
    \A at \in DOMAIN LaidCrossStrategyFieldsGroups :
        LET laid == LaidCrossStrategyFieldsGroups[at]
            read == DecodeCrossStrategyFieldsGroups(laid.sent)
        IN  /\ EncodeCrossStrategyFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossOrderMessage ==
    << [ value |-> [ clMsgSeqNum                  |-> Placed(1, 4),
                     firmId                       |-> Placed(5, 8),
                     sendingTime                  |-> Placed(13, 8),
                     clientOrderId                |-> Placed(21, 8),
                     symbolIndex                  |-> Placed(29, 4),
                     emm                          |-> Placed(33, 1),
                     side                         |-> Placed(34, 1),
                     orderType                    |-> Placed(35, 1),
                     orderPx                      |-> Placed(36, 8),
                     orderQty                     |-> Placed(44, 8),
                     executionWithinFirmShortCode |-> Placed(52, 4),
                     mifidIndicators              |-> Placed(56, 1),
                     nonExecutingClientId         |-> Placed(57, 2),
                     orderActorType               |-> Placed(59, 1),
                     messagePriceNotation         |-> Placed(60, 1),
                     orderTolerablePrice          |-> Placed(61, 8),
                     freeTextGroups               |-> LaidFreeTextGroups4[1].value,
                     mifidShortCodesGroups        |-> LaidMifidShortCodesGroups3[1].value,
                     crossClearingFieldsGroups    |-> LaidCrossClearingFieldsGroups[1].value,
                     crossStrategyFieldsGroups    |-> LaidCrossStrategyFieldsGroups[1].value ],
         sent  |-> Placed(1, 68) \o LaidFreeTextGroups4[1].sent \o LaidMifidShortCodesGroups3[1].sent \o LaidCrossClearingFieldsGroups[1].sent \o LaidCrossStrategyFieldsGroups[1].sent ] >>

(* Cross Order Message writes every byte where the model places it, and reads it from there *)
LayoutCrossOrderMessage ==
    \A at \in DOMAIN LaidCrossOrderMessage :
        LET laid == LaidCrossOrderMessage[at]
            read == DecodeCrossOrderMessage(laid.sent)
        IN  /\ EncodeCrossOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Counterparts Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqCounterpartsGroup ==
    << [ value |-> [ orderOrigin                      |-> Placed(1, 1),
                     orderPrice                       |-> Placed(2, 8),
                     lastTradedQuantity               |-> Placed(10, 8),
                     darkExecutionInstructionOptional |-> Placed(18, 1),
                     minimumOrderQuantity             |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Rfq Counterparts Group writes every byte where the model places it, and reads it from there *)
LayoutRfqCounterpartsGroup ==
    \A at \in DOMAIN LaidRfqCounterpartsGroup :
        LET laid == LaidRfqCounterpartsGroup[at]
            read == DecodeRfqCounterpartsGroup(laid.sent)
        IN  /\ EncodeRfqCounterpartsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Counterparts Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqCounterpartsGroups ==
    << [ value |-> [ blockLengthShort     |-> Placed(1, 1),
                     rfqCounterpartsGroup |-> <<LaidRfqCounterpartsGroup[1].value, LaidRfqCounterpartsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidRfqCounterpartsGroup[1].sent \o LaidRfqCounterpartsGroup[1].sent ] >>

(* Rfq Counterparts Groups writes every byte where the model places it, and reads it from there *)
LayoutRfqCounterpartsGroups ==
    \A at \in DOMAIN LaidRfqCounterpartsGroups :
        LET laid == LaidRfqCounterpartsGroups[at]
            read == DecodeRfqCounterpartsGroups(laid.sent)
        IN  /\ EncodeRfqCounterpartsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Audit Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqAuditMessage ==
    << [ value |-> [ msgSeqNum             |-> Placed(1, 4),
                     firmId                |-> Placed(5, 8),
                     bookIn                |-> Placed(13, 8),
                     bookOutTime           |-> Placed(21, 8),
                     oegInFromMe           |-> Placed(29, 8),
                     oegOutToMember        |-> Placed(37, 8),
                     quoteReqId            |-> Placed(45, 8),
                     symbolIndex           |-> Placed(53, 4),
                     emm                   |-> Placed(57, 1),
                     rfqCounterpartsGroups |-> LaidRfqCounterpartsGroups[1].value ],
         sent  |-> Placed(1, 57) \o LaidRfqCounterpartsGroups[1].sent ] >>

(* Rfq Audit Message writes every byte where the model places it, and reads it from there *)
LayoutRfqAuditMessage ==
    \A at \in DOMAIN LaidRfqAuditMessage :
        LET laid == LaidRfqAuditMessage[at]
            read == DecodeRfqAuditMessage(laid.sent)
        IN  /\ EncodeRfqAuditMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wave For Liquidity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidWaveForLiquidityMessage ==
    << [ value |-> [ clMsgSeqNum          |-> Placed(1, 4),
                     firmId               |-> Placed(5, 8),
                     sendingTime          |-> Placed(13, 8),
                     ioiId                |-> Placed(21, 8),
                     ioiTransactionType   |-> Placed(29, 1),
                     originalIoiid        |-> Placed(30, 8),
                     targetCounterparties |-> Placed(38, 2),
                     symbolIndex          |-> Placed(40, 4),
                     emm                  |-> Placed(44, 1),
                     ioiSide              |-> Placed(45, 1),
                     orderQuantity        |-> Placed(46, 8),
                     ioiQuantity          |-> Placed(54, 1),
                     ioiQualityIndication |-> Placed(55, 1) ],
         sent  |-> Placed(1, 55) ] >>

(* Wave For Liquidity Message writes every byte where the model places it, and reads it from there *)
LayoutWaveForLiquidityMessage ==
    \A at \in DOMAIN LaidWaveForLiquidityMessage :
        LET laid == LaidWaveForLiquidityMessage[at]
            read == DecodeWaveForLiquidityMessage(laid.sent)
        IN  /\ EncodeWaveForLiquidityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wave For Liquidity Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidWaveForLiquidityNotificationMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     firmId                 |-> Placed(5, 8),
                     sendingTime            |-> Placed(13, 8),
                     oegInFromMember        |-> Placed(21, 8),
                     oegOutTimeToMe         |-> Placed(29, 8),
                     bookInOptional         |-> Placed(37, 8),
                     bookOutTimeOptional    |-> Placed(45, 8),
                     oegInFromMeOptional    |-> Placed(53, 8),
                     oegOutToMemberOptional |-> Placed(61, 8),
                     ioiIdOptional          |-> Placed(69, 8),
                     exchangeIoiIdOptional  |-> Placed(77, 8),
                     ioiType                |-> Placed(85, 1),
                     originalIoiid          |-> Placed(86, 8),
                     symbolIndex            |-> Placed(94, 4),
                     emmOptional            |-> Placed(98, 1),
                     ioiSide                |-> Placed(99, 1),
                     orderQuantity          |-> Placed(100, 8),
                     ioiQuantity            |-> Placed(108, 1),
                     ioiQualityIndication   |-> Placed(109, 1),
                     errorCodeOptional      |-> Placed(110, 2) ],
         sent  |-> Placed(1, 111) ] >>

(* Wave For Liquidity Notification Message writes every byte where the model places it, and reads it from there *)
LayoutWaveForLiquidityNotificationMessage ==
    \A at \in DOMAIN LaidWaveForLiquidityNotificationMessage :
        LET laid == LaidWaveForLiquidityNotificationMessage[at]
            read == DecodeWaveForLiquidityNotificationMessage(laid.sent)
        IN  /\ EncodeWaveForLiquidityNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clear Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClearBookMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     oegOutToMemberOptional |-> Placed(5, 8),
                     symbolIndex            |-> Placed(13, 4),
                     emm                    |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Clear Book Message writes every byte where the model places it, and reads it from there *)
LayoutClearBookMessage ==
    \A at \in DOMAIN LaidClearBookMessage :
        LET laid == LaidClearBookMessage[at]
            read == DecodeClearBookMessage(laid.sent)
        IN  /\ EncodeClearBookMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonMessage ==
    << [ value |-> [ logicalAccessId       |-> Placed(1, 4),
                     oePartitionId         |-> Placed(5, 2),
                     lastMsgSeqNumOptional |-> Placed(7, 4),
                     softwareProvider      |-> Placed(11, 8),
                     queueingIndicator     |-> Placed(19, 1) ],
         sent  |-> Placed(1, 19) ] >>

(* Logon Message writes every byte where the model places it, and reads it from there *)
LayoutLogonMessage ==
    \A at \in DOMAIN LaidLogonMessage :
        LET laid == LaidLogonMessage[at]
            read == DecodeLogonMessage(laid.sent)
        IN  /\ EncodeLogonMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonAckMessage ==
    << [ value |-> [ exchangeId      |-> Placed(1, 8),
                     lastClMsgSeqNum |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Logon Ack Message writes every byte where the model places it, and reads it from there *)
LayoutLogonAckMessage ==
    \A at \in DOMAIN LaidLogonAckMessage :
        LET laid == LaidLogonAckMessage[at]
            read == DecodeLogonAckMessage(laid.sent)
        IN  /\ EncodeLogonAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logon Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogonRejectMessage ==
    << [ value |-> [ exchangeId      |-> Placed(1, 8),
                     logonRejectCode |-> Placed(9, 1),
                     lastClMsgSeqNum |-> Placed(10, 4),
                     lastMsgSeqNum   |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Logon Reject Message writes every byte where the model places it, and reads it from there *)
LayoutLogonRejectMessage ==
    \A at \in DOMAIN LaidLogonRejectMessage :
        LET laid == LaidLogonRejectMessage[at]
            read == DecodeLogonRejectMessage(laid.sent)
        IN  /\ EncodeLogonRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Logout Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLogoutMessage ==
    << [ value |-> [ logOutReasonCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Logout Message writes every byte where the model places it, and reads it from there *)
LayoutLogoutMessage ==
    \A at \in DOMAIN LaidLogoutMessage :
        LET laid == LaidLogoutMessage[at]
            read == DecodeLogoutMessage(laid.sent)
        IN  /\ EncodeLogoutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Technical Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTechnicalRejectMessage ==
    << [ value |-> [ oegOutToMemberOptional              |-> Placed(1, 8),
                     rejectedClientMessageSequenceNumber |-> Placed(9, 4),
                     rejectedMessage                     |-> Placed(13, 1),
                     errorCode                           |-> Placed(14, 2),
                     rejectedMessageId                   |-> Placed(16, 2) ],
         sent  |-> Placed(1, 17) ] >>

(* Technical Reject Message writes every byte where the model places it, and reads it from there *)
LayoutTechnicalRejectMessage ==
    \A at \in DOMAIN LaidTechnicalRejectMessage :
        LET laid == LaidTechnicalRejectMessage[at]
            read == DecodeTechnicalRejectMessage(laid.sent)
        IN  /\ EncodeTechnicalRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups6 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups6 ==
    \A at \in DOMAIN LaidNotUsedGroups6 :
        LET laid == LaidNotUsedGroups6[at]
            read == DecodeNotUsedGroups6(laid.sent)
        IN  /\ EncodeNotUsedGroups6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Declaration Entry Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeclarationEntryMessage ==
    << [ value |-> [ clMsgSeqNum                        |-> Placed(1, 4),
                     firmId                             |-> Placed(5, 8),
                     sendingTime                        |-> Placed(13, 8),
                     clientOrderId                      |-> Placed(21, 8),
                     operationType                      |-> Placed(29, 1),
                     symbolIndex                        |-> Placed(30, 4),
                     emm                                |-> Placed(34, 1),
                     enteringCounterparty               |-> Placed(35, 8),
                     side                               |-> Placed(43, 1),
                     quantityOptional                   |-> Placed(44, 8),
                     priceOptional                      |-> Placed(52, 8),
                     executionWithinFirmShortCode       |-> Placed(60, 4),
                     clientIdentificationShortcode      |-> Placed(64, 4),
                     miCofSecondaryListing              |-> Placed(68, 4),
                     centralisationDate                 |-> Placed(72, 10),
                     clearingFirmId                     |-> Placed(82, 8),
                     accountType                        |-> Placed(90, 1),
                     accountTypeCross                   |-> Placed(91, 1),
                     tradingCapacity                    |-> Placed(92, 1),
                     tradingCapacityCross               |-> Placed(93, 1),
                     settlementPeriod                   |-> Placed(94, 1),
                     settlementFlag                     |-> Placed(95, 1),
                     guaranteeFlag                      |-> Placed(96, 1),
                     mifidIndicators                    |-> Placed(97, 1),
                     transactionPriceType               |-> Placed(98, 1),
                     principalCode                      |-> Placed(99, 8),
                     principalCodeCross                 |-> Placed(107, 8),
                     startTimeVwap                      |-> Placed(115, 4),
                     endTimeVwap                        |-> Placed(119, 4),
                     grossTradeAmount                   |-> Placed(123, 8),
                     accountNumber                      |-> Placed(131, 12),
                     accountNumberCross                 |-> Placed(143, 12),
                     freeText                           |-> Placed(155, 18),
                     freeTextCross                      |-> Placed(173, 18),
                     investmentDecisionWFirmShortCode   |-> Placed(191, 4),
                     clientIdentificationShortCodeCross |-> Placed(195, 4),
                     notUsedGroups                      |-> LaidNotUsedGroups6[1].value ],
         sent  |-> Placed(1, 198) \o LaidNotUsedGroups6[1].sent ] >>

(* Declaration Entry Message writes every byte where the model places it, and reads it from there *)
LayoutDeclarationEntryMessage ==
    \A at \in DOMAIN LaidDeclarationEntryMessage :
        LET laid == LaidDeclarationEntryMessage[at]
            read == DecodeDeclarationEntryMessage(laid.sent)
        IN  /\ EncodeDeclarationEntryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups7 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups7 ==
    \A at \in DOMAIN LaidNotUsedGroups7 :
        LET laid == LaidNotUsedGroups7[at]
            read == DecodeNotUsedGroups7(laid.sent)
        IN  /\ EncodeNotUsedGroups7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Declaration Entry Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeclarationEntryAckMessage ==
    << [ value |-> [ msgSeqNum             |-> Placed(1, 4),
                     firmId                |-> Placed(5, 8),
                     declarationIdOptional |-> Placed(13, 8),
                     clientOrderId         |-> Placed(21, 8),
                     symbolIndex           |-> Placed(29, 4),
                     emm                   |-> Placed(33, 1),
                     miCofSecondaryListing |-> Placed(34, 4),
                     operationType         |-> Placed(38, 1),
                     preMatchingType       |-> Placed(39, 1),
                     waiverIndicator       |-> Placed(40, 1),
                     notUsedGroups         |-> LaidNotUsedGroups7[1].value ],
         sent  |-> Placed(1, 40) \o LaidNotUsedGroups7[1].sent ] >>

(* Declaration Entry Ack Message writes every byte where the model places it, and reads it from there *)
LayoutDeclarationEntryAckMessage ==
    \A at \in DOMAIN LaidDeclarationEntryAckMessage :
        LET laid == LaidDeclarationEntryAckMessage[at]
            read == DecodeDeclarationEntryAckMessage(laid.sent)
        IN  /\ EncodeDeclarationEntryAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups8 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups8 ==
    \A at \in DOMAIN LaidNotUsedGroups8 :
        LET laid == LaidNotUsedGroups8[at]
            read == DecodeNotUsedGroups8(laid.sent)
        IN  /\ EncodeNotUsedGroups8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Other Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtherNotUsedGroups5 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Other Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutOtherNotUsedGroups5 ==
    \A at \in DOMAIN LaidOtherNotUsedGroups5 :
        LET laid == LaidOtherNotUsedGroups5[at]
            read == DecodeOtherNotUsedGroups5(laid.sent)
        IN  /\ EncodeOtherNotUsedGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Declaration Notice Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeclarationNoticeMessage ==
    << [ value |-> [ msgSeqNum                |-> Placed(1, 4),
                     firmId                   |-> Placed(5, 8),
                     clientOrderIdOptional    |-> Placed(13, 8),
                     declarationId            |-> Placed(21, 8),
                     declarationStatus        |-> Placed(29, 1),
                     operationType            |-> Placed(30, 1),
                     symbolIndex              |-> Placed(31, 4),
                     emm                      |-> Placed(35, 1),
                     enteringCounterparty     |-> Placed(36, 8),
                     sideOptional             |-> Placed(44, 1),
                     quantityOptional         |-> Placed(45, 8),
                     priceOptional            |-> Placed(53, 8),
                     preMatchingType          |-> Placed(61, 1),
                     tradeTimeOptional        |-> Placed(62, 8),
                     miCofSecondaryListing    |-> Placed(70, 4),
                     centralisationDate       |-> Placed(74, 10),
                     clearingFirmId           |-> Placed(84, 8),
                     accountTypeOptional      |-> Placed(92, 1),
                     accountTypeCross         |-> Placed(93, 1),
                     tradingCapacityOptional  |-> Placed(94, 1),
                     tradingCapacityCross     |-> Placed(95, 1),
                     settlementFlagOptional   |-> Placed(96, 1),
                     settlementPeriodOptional |-> Placed(97, 1),
                     guaranteeFlagOptional    |-> Placed(98, 1),
                     transactionPriceType     |-> Placed(99, 1),
                     principalCode            |-> Placed(100, 8),
                     principalCodeCross       |-> Placed(108, 8),
                     startTimeVwap            |-> Placed(116, 4),
                     endTimeVwap              |-> Placed(120, 4),
                     grossTradeAmount         |-> Placed(124, 8),
                     accountNumber            |-> Placed(132, 12),
                     accountNumberCross       |-> Placed(144, 12),
                     freeText                 |-> Placed(156, 18),
                     freeTextCross            |-> Placed(174, 18),
                     waiverIndicator          |-> Placed(192, 1),
                     previousDayIndicator     |-> Placed(193, 1),
                     miscellaneousFeeAmount   |-> Placed(194, 8),
                     ccpid                    |-> Placed(202, 1),
                     tradeUniqueIdentifier    |-> Placed(203, 16),
                     notUsedGroups            |-> LaidNotUsedGroups8[1].value,
                     otherNotUsedGroups       |-> LaidOtherNotUsedGroups5[1].value ],
         sent  |-> Placed(1, 218) \o LaidNotUsedGroups8[1].sent \o LaidOtherNotUsedGroups5[1].sent ] >>

(* Declaration Notice Message writes every byte where the model places it, and reads it from there *)
LayoutDeclarationNoticeMessage ==
    \A at \in DOMAIN LaidDeclarationNoticeMessage :
        LET laid == LaidDeclarationNoticeMessage[at]
            read == DecodeDeclarationNoticeMessage(laid.sent)
        IN  /\ EncodeDeclarationNoticeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Declaration Cancel And Refusal Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeclarationCancelAndRefusalMessage ==
    << [ value |-> [ clMsgSeqNum           |-> Placed(1, 4),
                     firmId                |-> Placed(5, 8),
                     sendingTime           |-> Placed(13, 8),
                     clientOrderId         |-> Placed(21, 8),
                     symbolIndex           |-> Placed(29, 4),
                     emm                   |-> Placed(33, 1),
                     declarationId         |-> Placed(34, 8),
                     actionType            |-> Placed(42, 1),
                     tradeUniqueIdentifier |-> Placed(43, 16) ],
         sent  |-> Placed(1, 58) ] >>

(* Declaration Cancel And Refusal Message writes every byte where the model places it, and reads it from there *)
LayoutDeclarationCancelAndRefusalMessage ==
    \A at \in DOMAIN LaidDeclarationCancelAndRefusalMessage :
        LET laid == LaidDeclarationCancelAndRefusalMessage[at]
            read == DecodeDeclarationCancelAndRefusalMessage(laid.sent)
        IN  /\ EncodeDeclarationCancelAndRefusalMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fund Price Input Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFundPriceInputMessage ==
    << [ value |-> [ clMsgSeqNum     |-> Placed(1, 4),
                     firmId          |-> Placed(5, 8),
                     sendingTime     |-> Placed(13, 8),
                     clientOrderId   |-> Placed(21, 8),
                     symbolIndex     |-> Placed(29, 4),
                     emm             |-> Placed(33, 1),
                     price           |-> Placed(34, 8),
                     bypassIndicator |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Fund Price Input Message writes every byte where the model places it, and reads it from there *)
LayoutFundPriceInputMessage ==
    \A at \in DOMAIN LaidFundPriceInputMessage :
        LET laid == LaidFundPriceInputMessage[at]
            read == DecodeFundPriceInputMessage(laid.sent)
        IN  /\ EncodeFundPriceInputMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fund Price Input Ack Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFundPriceInputAckMessage ==
    << [ value |-> [ msgSeqNum       |-> Placed(1, 4),
                     firmId          |-> Placed(5, 8),
                     clientOrderId   |-> Placed(13, 8),
                     symbolIndex     |-> Placed(21, 4),
                     emm             |-> Placed(25, 1),
                     price           |-> Placed(26, 8),
                     bypassIndicator |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Fund Price Input Ack Message writes every byte where the model places it, and reads it from there *)
LayoutFundPriceInputAckMessage ==
    \A at \in DOMAIN LaidFundPriceInputAckMessage :
        LET laid == LaidFundPriceInputAckMessage[at]
            read == DecodeFundPriceInputAckMessage(laid.sent)
        IN  /\ EncodeFundPriceInputAckMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Not Used Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNotUsedGroups9 ==
    << [ value |-> [ blockLengthShort |-> 1,
                     numInGroup       |-> 2 ],
         sent  |-> <<1, 2>> ] >>

(* Not Used Groups writes every byte where the model places it, and reads it from there *)
LayoutNotUsedGroups9 ==
    \A at \in DOMAIN LaidNotUsedGroups9 :
        LET laid == LaidNotUsedGroups9[at]
            read == DecodeNotUsedGroups9(laid.sent)
        IN  /\ EncodeNotUsedGroups9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Declaration Entry Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDeclarationEntryRejectMessage ==
    << [ value |-> [ msgSeqNum             |-> Placed(1, 4),
                     firmId                |-> Placed(5, 8),
                     clientOrderId         |-> Placed(13, 8),
                     symbolIndex           |-> Placed(21, 4),
                     emmOptional           |-> Placed(25, 1),
                     miCofSecondaryListing |-> Placed(26, 4),
                     operationType         |-> Placed(30, 1),
                     errorCode             |-> Placed(31, 2),
                     rejectedMessage       |-> Placed(33, 1),
                     rejectedMessageId     |-> Placed(34, 2),
                     notUsedGroups         |-> LaidNotUsedGroups9[1].value ],
         sent  |-> Placed(1, 35) \o LaidNotUsedGroups9[1].sent ] >>

(* Declaration Entry Reject Message writes every byte where the model places it, and reads it from there *)
LayoutDeclarationEntryRejectMessage ==
    \A at \in DOMAIN LaidDeclarationEntryRejectMessage :
        LET laid == LaidDeclarationEntryRejectMessage[at]
            read == DecodeDeclarationEntryRejectMessage(laid.sent)
        IN  /\ EncodeDeclarationEntryRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ blockLength |-> Placed(3, 2),
              schemaId    |-> Placed(7, 2),
              version     |-> Placed(9, 2),
              payload     |-> [tag |-> NewOrderMessageCode, body |-> LaidNewOrderMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<114, 1>> \o Placed(3, 2) \o <<1, 0>> \o Placed(7, 4) \o LaidNewOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AckMessageCode, body |-> LaidAckMessage[1].value]],
         sent  |-> <<165, 0>> \o Placed(3, 2) \o <<3, 0>> \o Placed(7, 4) \o LaidAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> FillMessageCode, body |-> LaidFillMessage[1].value]],
         sent  |-> <<78, 1>> \o Placed(3, 2) \o <<4, 0>> \o Placed(7, 4) \o LaidFillMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> KillMessageCode, body |-> LaidKillMessage[1].value]],
         sent  |-> <<132, 0>> \o Placed(3, 2) \o <<5, 0>> \o Placed(7, 4) \o LaidKillMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelReplaceMessageCode, body |-> LaidCancelReplaceMessage[1].value]],
         sent  |-> <<51, 1>> \o Placed(3, 2) \o <<6, 0>> \o Placed(7, 4) \o LaidCancelReplaceMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RejectMessageCode, body |-> LaidRejectMessage[1].value]],
         sent  |-> <<146, 0>> \o Placed(3, 2) \o <<7, 0>> \o Placed(7, 4) \o LaidRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuotesMessageCode, body |-> LaidQuotesMessage[1].value]],
         sent  |-> <<0, 1>> \o Placed(3, 2) \o <<8, 0>> \o Placed(7, 4) \o LaidQuotesMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteAckMessageCode, body |-> LaidQuoteAckMessage[1].value]],
         sent  |-> <<149, 0>> \o Placed(3, 2) \o <<9, 0>> \o Placed(7, 4) \o LaidQuoteAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteRequestMessageCode, body |-> LaidQuoteRequestMessage[1].value]],
         sent  |-> <<188, 0>> \o Placed(3, 2) \o <<10, 0>> \o Placed(7, 4) \o LaidQuoteRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CancelRequestMessageCode, body |-> LaidCancelRequestMessage[1].value]],
         sent  |-> <<74, 0>> \o Placed(3, 2) \o <<12, 0>> \o Placed(7, 4) \o LaidCancelRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassCancelMessageCode, body |-> LaidMassCancelMessage[1].value]],
         sent  |-> <<85, 0>> \o Placed(3, 2) \o <<13, 0>> \o Placed(7, 4) \o LaidMassCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MassCancelAckMessageCode, body |-> LaidMassCancelAckMessage[1].value]],
         sent  |-> <<146, 0>> \o Placed(3, 2) \o <<14, 0>> \o Placed(7, 4) \o LaidMassCancelAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OpenOrderRequestMessageCode, body |-> LaidOpenOrderRequestMessage[1].value]],
         sent  |-> <<68, 0>> \o Placed(3, 2) \o <<15, 0>> \o Placed(7, 4) \o LaidOpenOrderRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OwnershipRequestAckMessageCode, body |-> LaidOwnershipRequestAckMessage[1].value]],
         sent  |-> <<53, 0>> \o Placed(3, 2) \o <<17, 0>> \o Placed(7, 4) \o LaidOwnershipRequestAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OwnershipRequestMessageCode, body |-> LaidOwnershipRequestMessage[1].value]],
         sent  |-> <<74, 0>> \o Placed(3, 2) \o <<18, 0>> \o Placed(7, 4) \o LaidOwnershipRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeBustNotificationMessageCode, body |-> LaidTradeBustNotificationMessage[1].value]],
         sent  |-> <<123, 0>> \o Placed(3, 2) \o <<19, 0>> \o Placed(7, 4) \o LaidTradeBustNotificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CollarBreachConfirmationMessageCode, body |-> LaidCollarBreachConfirmationMessage[1].value]],
         sent  |-> <<67, 0>> \o Placed(3, 2) \o <<20, 0>> \o Placed(7, 4) \o LaidCollarBreachConfirmationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> PriceInputMessageCode, body |-> LaidPriceInputMessage[1].value]],
         sent  |-> <<60, 0>> \o Placed(3, 2) \o <<28, 0>> \o Placed(7, 4) \o LaidPriceInputMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LiquidityProviderCommandMessageCode, body |-> LaidLiquidityProviderCommandMessage[1].value]],
         sent  |-> <<52, 0>> \o Placed(3, 2) \o <<32, 0>> \o Placed(7, 4) \o LaidLiquidityProviderCommandMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AskForQuoteMessageCode, body |-> LaidAskForQuoteMessage[1].value]],
         sent  |-> <<28, 0>> \o Placed(3, 2) \o <<33, 0>> \o Placed(7, 4) \o LaidAskForQuoteMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RequestForExecutionMessageCode, body |-> LaidRequestForExecutionMessage[1].value]],
         sent  |-> <<27, 0>> \o Placed(3, 2) \o <<34, 0>> \o Placed(7, 4) \o LaidRequestForExecutionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RfqNotificationMessageCode, body |-> LaidRfqNotificationMessage[1].value]],
         sent  |-> <<106, 0>> \o Placed(3, 2) \o <<35, 0>> \o Placed(7, 4) \o LaidRfqNotificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RfqMatchingStatusMessageCode, body |-> LaidRfqMatchingStatusMessage[1].value]],
         sent  |-> <<86, 0>> \o Placed(3, 2) \o <<36, 0>> \o Placed(7, 4) \o LaidRfqMatchingStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RfqlpMatchingStatusMessageCode, body |-> LaidRfqlpMatchingStatusMessage[1].value]],
         sent  |-> <<76, 0>> \o Placed(3, 2) \o <<37, 0>> \o Placed(7, 4) \o LaidRfqlpMatchingStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> UserNotificationMessageCode, body |-> LaidUserNotificationMessage[1].value]],
         sent  |-> <<71, 0>> \o Placed(3, 2) \o <<39, 0>> \o Placed(7, 4) \o LaidUserNotificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MmSignInMessageCode, body |-> LaidMmSignInMessage[1].value]],
         sent  |-> <<112, 0>> \o Placed(3, 2) \o <<47, 0>> \o Placed(7, 4) \o LaidMmSignInMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MmSignInAckMessageCode, body |-> LaidMmSignInAckMessage[1].value]],
         sent  |-> <<160, 0>> \o Placed(3, 2) \o <<48, 0>> \o Placed(7, 4) \o LaidMmSignInAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> InstrumentSynchronizationListMessageCode, body |-> LaidInstrumentSynchronizationListMessage[1].value]],
         sent  |-> <<36, 0>> \o Placed(3, 2) \o <<50, 0>> \o Placed(7, 4) \o LaidInstrumentSynchronizationListMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SynchronizationTimeMessageCode, body |-> LaidSynchronizationTimeMessage[1].value]],
         sent  |-> <<32, 0>> \o Placed(3, 2) \o <<51, 0>> \o Placed(7, 4) \o LaidSynchronizationTimeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionRequestMessageCode, body |-> LaidSecurityDefinitionRequestMessage[1].value]],
         sent  |-> <<115, 0>> \o Placed(3, 2) \o <<60, 0>> \o Placed(7, 4) \o LaidSecurityDefinitionRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionAckMessageCode, body |-> LaidSecurityDefinitionAckMessage[1].value]],
         sent  |-> <<90, 0>> \o Placed(3, 2) \o <<61, 0>> \o Placed(7, 4) \o LaidSecurityDefinitionAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MmProtectionRequestMessageCode, body |-> LaidMmProtectionRequestMessage[1].value]],
         sent  |-> <<70, 0>> \o Placed(3, 2) \o <<62, 0>> \o Placed(7, 4) \o LaidMmProtectionRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MmProtectionAckMessageCode, body |-> LaidMmProtectionAckMessage[1].value]],
         sent  |-> <<136, 0>> \o Placed(3, 2) \o <<63, 0>> \o Placed(7, 4) \o LaidMmProtectionAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NewWholesaleOrderMessageCode, body |-> LaidNewWholesaleOrderMessage[1].value]],
         sent  |-> <<82, 1>> \o Placed(3, 2) \o <<64, 0>> \o Placed(7, 4) \o LaidNewWholesaleOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> WholesaleOrderAckMessageCode, body |-> LaidWholesaleOrderAckMessage[1].value]],
         sent  |-> <<211, 0>> \o Placed(3, 2) \o <<65, 0>> \o Placed(7, 4) \o LaidWholesaleOrderAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RequestForImpliedExecutionMessageCode, body |-> LaidRequestForImpliedExecutionMessage[1].value]],
         sent  |-> <<60, 0>> \o Placed(3, 2) \o <<66, 0>> \o Placed(7, 4) \o LaidRequestForImpliedExecutionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CrossOrderMessageCode, body |-> LaidCrossOrderMessage[1].value]],
         sent  |-> <<16, 1>> \o Placed(3, 2) \o <<67, 0>> \o Placed(7, 4) \o LaidCrossOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RfqAuditMessageCode, body |-> LaidRfqAuditMessage[1].value]],
         sent  |-> <<121, 0>> \o Placed(3, 2) \o <<72, 0>> \o Placed(7, 4) \o LaidRfqAuditMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> WaveForLiquidityMessageCode, body |-> LaidWaveForLiquidityMessage[1].value]],
         sent  |-> <<65, 0>> \o Placed(3, 2) \o <<73, 0>> \o Placed(7, 4) \o LaidWaveForLiquidityMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> WaveForLiquidityNotificationMessageCode, body |-> LaidWaveForLiquidityNotificationMessage[1].value]],
         sent  |-> <<121, 0>> \o Placed(3, 2) \o <<74, 0>> \o Placed(7, 4) \o LaidWaveForLiquidityNotificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> ClearBookMessageCode, body |-> LaidClearBookMessage[1].value]],
         sent  |-> <<27, 0>> \o Placed(3, 2) \o <<75, 0>> \o Placed(7, 4) \o LaidClearBookMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonMessageCode, body |-> LaidLogonMessage[1].value]],
         sent  |-> <<29, 0>> \o Placed(3, 2) \o <<100, 0>> \o Placed(7, 4) \o LaidLogonMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonAckMessageCode, body |-> LaidLogonAckMessage[1].value]],
         sent  |-> <<22, 0>> \o Placed(3, 2) \o <<101, 0>> \o Placed(7, 4) \o LaidLogonAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogonRejectMessageCode, body |-> LaidLogonRejectMessage[1].value]],
         sent  |-> <<27, 0>> \o Placed(3, 2) \o <<102, 0>> \o Placed(7, 4) \o LaidLogonRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LogoutMessageCode, body |-> LaidLogoutMessage[1].value]],
         sent  |-> <<11, 0>> \o Placed(3, 2) \o <<103, 0>> \o Placed(7, 4) \o LaidLogoutMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<10, 0>> \o Placed(3, 2) \o <<106, 0>> \o Placed(7, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TestRequestMessageCode, body |-> [empty |-> 0]]],
         sent  |-> <<10, 0>> \o Placed(3, 2) \o <<107, 0>> \o Placed(7, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TechnicalRejectMessageCode, body |-> LaidTechnicalRejectMessage[1].value]],
         sent  |-> <<27, 0>> \o Placed(3, 2) \o <<108, 0>> \o Placed(7, 4) \o LaidTechnicalRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DeclarationEntryMessageCode, body |-> LaidDeclarationEntryMessage[1].value]],
         sent  |-> <<210, 0>> \o Placed(3, 2) \o <<40, 0>> \o Placed(7, 4) \o LaidDeclarationEntryMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DeclarationEntryAckMessageCode, body |-> LaidDeclarationEntryAckMessage[1].value]],
         sent  |-> <<52, 0>> \o Placed(3, 2) \o <<41, 0>> \o Placed(7, 4) \o LaidDeclarationEntryAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DeclarationNoticeMessageCode, body |-> LaidDeclarationNoticeMessage[1].value]],
         sent  |-> <<232, 0>> \o Placed(3, 2) \o <<42, 0>> \o Placed(7, 4) \o LaidDeclarationNoticeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DeclarationCancelAndRefusalMessageCode, body |-> LaidDeclarationCancelAndRefusalMessage[1].value]],
         sent  |-> <<68, 0>> \o Placed(3, 2) \o <<43, 0>> \o Placed(7, 4) \o LaidDeclarationCancelAndRefusalMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> FundPriceInputMessageCode, body |-> LaidFundPriceInputMessage[1].value]],
         sent  |-> <<52, 0>> \o Placed(3, 2) \o <<44, 0>> \o Placed(7, 4) \o LaidFundPriceInputMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> FundPriceInputAckMessageCode, body |-> LaidFundPriceInputAckMessage[1].value]],
         sent  |-> <<44, 0>> \o Placed(3, 2) \o <<45, 0>> \o Placed(7, 4) \o LaidFundPriceInputAckMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DeclarationEntryRejectMessageCode, body |-> LaidDeclarationEntryRejectMessage[1].value]],
         sent  |-> <<47, 0>> \o Placed(3, 2) \o <<46, 0>> \o Placed(7, 4) \o LaidDeclarationEntryRejectMessage[1].sent ] >>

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
    << [ value |-> [ message |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

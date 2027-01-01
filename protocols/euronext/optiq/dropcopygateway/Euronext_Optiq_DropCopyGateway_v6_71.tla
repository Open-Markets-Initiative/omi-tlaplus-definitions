--------------- MODULE Euronext_Optiq_DropCopyGateway_v6_71 ----------------
(***************************************************************************)
(* Euronext Drop Copy Gateway v6.71                                        *)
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
(* Dc Market Status Change Message: 79 bytes                               *)
(***************************************************************************)

DcMarketStatusChangeMessage ==
    [ msgSeqNum                       : Sample(4),
      produceTime                     : Sample(8),
      consumeTime                     : Sample(8),
      emm                             : Sample(1),
      eventId                         : Sample(8),
      phaseId                         : Sample(1),
      tradingGroupState               : Sample(1),
      instrumentState                 : Sample(1),
      changeType                      : Sample(1),
      symbolIndex                     : Sample(4),
      eventTime                       : Sample(8),
      bookState                       : Sample(1),
      statusReason                    : Sample(1),
      phaseQualifier                  : Sample(2),
      tradingPeriod                   : Sample(1),
      tradingSide                     : Sample(1),
      priceLimits                     : Sample(1),
      quoteSpreadMultiplier           : Sample(1),
      orderEntryQualifier             : Sample(1),
      session                         : Sample(1),
      scheduledEvent                  : Sample(1),
      scheduledEventTime              : Sample(8),
      tradingGroupOrderEntryQualifier : Sample(1),
      instrumentOrderEntryQualifier   : Sample(1),
      phaseTime                       : Sample(8),
      contractSymbolIndex             : Sample(4),
      priceLimitStyle                 : Sample(1) ]

EncodeDcMarketStatusChangeMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.emm
        \o message.eventId
        \o message.phaseId
        \o message.tradingGroupState
        \o message.instrumentState
        \o message.changeType
        \o message.symbolIndex
        \o message.eventTime
        \o message.bookState
        \o message.statusReason
        \o message.phaseQualifier
        \o message.tradingPeriod
        \o message.tradingSide
        \o message.priceLimits
        \o message.quoteSpreadMultiplier
        \o message.orderEntryQualifier
        \o message.session
        \o message.scheduledEvent
        \o message.scheduledEventTime
        \o message.tradingGroupOrderEntryQualifier
        \o message.instrumentOrderEntryQualifier
        \o message.phaseTime
        \o message.contractSymbolIndex
        \o message.priceLimitStyle

DecodeDcMarketStatusChangeMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET emm == ReadBytes(consumeTime.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventId == ReadBytes(emm.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET phaseId == ReadBytes(eventId.rest, 1) IN IF ~phaseId.ok THEN Fail ELSE
    LET tradingGroupState == ReadBytes(phaseId.rest, 1) IN IF ~tradingGroupState.ok THEN Fail ELSE
    LET instrumentState == ReadBytes(tradingGroupState.rest, 1) IN IF ~instrumentState.ok THEN Fail ELSE
    LET changeType == ReadBytes(instrumentState.rest, 1) IN IF ~changeType.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(changeType.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET eventTime == ReadBytes(symbolIndex.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET bookState == ReadBytes(eventTime.rest, 1) IN IF ~bookState.ok THEN Fail ELSE
    LET statusReason == ReadBytes(bookState.rest, 1) IN IF ~statusReason.ok THEN Fail ELSE
    LET phaseQualifier == ReadBytes(statusReason.rest, 2) IN IF ~phaseQualifier.ok THEN Fail ELSE
    LET tradingPeriod == ReadBytes(phaseQualifier.rest, 1) IN IF ~tradingPeriod.ok THEN Fail ELSE
    LET tradingSide == ReadBytes(tradingPeriod.rest, 1) IN IF ~tradingSide.ok THEN Fail ELSE
    LET priceLimits == ReadBytes(tradingSide.rest, 1) IN IF ~priceLimits.ok THEN Fail ELSE
    LET quoteSpreadMultiplier == ReadBytes(priceLimits.rest, 1) IN IF ~quoteSpreadMultiplier.ok THEN Fail ELSE
    LET orderEntryQualifier == ReadBytes(quoteSpreadMultiplier.rest, 1) IN IF ~orderEntryQualifier.ok THEN Fail ELSE
    LET session == ReadBytes(orderEntryQualifier.rest, 1) IN IF ~session.ok THEN Fail ELSE
    LET scheduledEvent == ReadBytes(session.rest, 1) IN IF ~scheduledEvent.ok THEN Fail ELSE
    LET scheduledEventTime == ReadBytes(scheduledEvent.rest, 8) IN IF ~scheduledEventTime.ok THEN Fail ELSE
    LET tradingGroupOrderEntryQualifier == ReadBytes(scheduledEventTime.rest, 1) IN IF ~tradingGroupOrderEntryQualifier.ok THEN Fail ELSE
    LET instrumentOrderEntryQualifier == ReadBytes(tradingGroupOrderEntryQualifier.rest, 1) IN IF ~instrumentOrderEntryQualifier.ok THEN Fail ELSE
    LET phaseTime == ReadBytes(instrumentOrderEntryQualifier.rest, 8) IN IF ~phaseTime.ok THEN Fail ELSE
    LET contractSymbolIndex == ReadBytes(phaseTime.rest, 4) IN IF ~contractSymbolIndex.ok THEN Fail ELSE
    LET priceLimitStyle == ReadBytes(contractSymbolIndex.rest, 1) IN IF ~priceLimitStyle.ok THEN Fail ELSE
    Ok([ msgSeqNum                       |-> msgSeqNum.value,
         produceTime                     |-> produceTime.value,
         consumeTime                     |-> consumeTime.value,
         emm                             |-> emm.value,
         eventId                         |-> eventId.value,
         phaseId                         |-> phaseId.value,
         tradingGroupState               |-> tradingGroupState.value,
         instrumentState                 |-> instrumentState.value,
         changeType                      |-> changeType.value,
         symbolIndex                     |-> symbolIndex.value,
         eventTime                       |-> eventTime.value,
         bookState                       |-> bookState.value,
         statusReason                    |-> statusReason.value,
         phaseQualifier                  |-> phaseQualifier.value,
         tradingPeriod                   |-> tradingPeriod.value,
         tradingSide                     |-> tradingSide.value,
         priceLimits                     |-> priceLimits.value,
         quoteSpreadMultiplier           |-> quoteSpreadMultiplier.value,
         orderEntryQualifier             |-> orderEntryQualifier.value,
         session                         |-> session.value,
         scheduledEvent                  |-> scheduledEvent.value,
         scheduledEventTime              |-> scheduledEventTime.value,
         tradingGroupOrderEntryQualifier |-> tradingGroupOrderEntryQualifier.value,
         instrumentOrderEntryQualifier   |-> instrumentOrderEntryQualifier.value,
         phaseTime                       |-> phaseTime.value,
         contractSymbolIndex             |-> contractSymbolIndex.value,
         priceLimitStyle                 |-> priceLimitStyle.value ], priceLimitStyle.rest)

ZeroDcMarketStatusChangeMessage ==
    [ msgSeqNum                       |-> [i \in 1 .. 4 |-> 0],
      produceTime                     |-> [i \in 1 .. 8 |-> 0],
      consumeTime                     |-> [i \in 1 .. 8 |-> 0],
      emm                             |-> [i \in 1 .. 1 |-> 0],
      eventId                         |-> [i \in 1 .. 8 |-> 0],
      phaseId                         |-> [i \in 1 .. 1 |-> 0],
      tradingGroupState               |-> [i \in 1 .. 1 |-> 0],
      instrumentState                 |-> [i \in 1 .. 1 |-> 0],
      changeType                      |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                     |-> [i \in 1 .. 4 |-> 0],
      eventTime                       |-> [i \in 1 .. 8 |-> 0],
      bookState                       |-> [i \in 1 .. 1 |-> 0],
      statusReason                    |-> [i \in 1 .. 1 |-> 0],
      phaseQualifier                  |-> [i \in 1 .. 2 |-> 0],
      tradingPeriod                   |-> [i \in 1 .. 1 |-> 0],
      tradingSide                     |-> [i \in 1 .. 1 |-> 0],
      priceLimits                     |-> [i \in 1 .. 1 |-> 0],
      quoteSpreadMultiplier           |-> [i \in 1 .. 1 |-> 0],
      orderEntryQualifier             |-> [i \in 1 .. 1 |-> 0],
      session                         |-> [i \in 1 .. 1 |-> 0],
      scheduledEvent                  |-> [i \in 1 .. 1 |-> 0],
      scheduledEventTime              |-> [i \in 1 .. 8 |-> 0],
      tradingGroupOrderEntryQualifier |-> [i \in 1 .. 1 |-> 0],
      instrumentOrderEntryQualifier   |-> [i \in 1 .. 1 |-> 0],
      phaseTime                       |-> [i \in 1 .. 8 |-> 0],
      contractSymbolIndex             |-> [i \in 1 .. 4 |-> 0],
      priceLimitStyle                 |-> [i \in 1 .. 1 |-> 0] ]

(* Dc Market Status Change Message at zero, then each field in turn at the values it is checked at *)
CheckedDcMarketStatusChangeMessage ==
    { ZeroDcMarketStatusChangeMessage }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.phaseId = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.tradingGroupState = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.instrumentState = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.changeType = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.bookState = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.statusReason = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.phaseQualifier = one] : one \in Sample(2) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.tradingPeriod = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.tradingSide = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.priceLimits = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.quoteSpreadMultiplier = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.orderEntryQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.session = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.scheduledEvent = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.scheduledEventTime = one] : one \in Sample(8) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.tradingGroupOrderEntryQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.instrumentOrderEntryQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.phaseTime = one] : one \in Sample(8) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.contractSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcMarketStatusChangeMessage EXCEPT !.priceLimitStyle = one] : one \in Sample(1) }

(***************************************************************************)
(* Dc Price Update Message: 67 bytes                                       *)
(***************************************************************************)

DcPriceUpdateMessage ==
    [ msgSeqNum        : Sample(4),
      produceTime      : Sample(8),
      consumeTime      : Sample(8),
      emm              : Sample(1),
      eventId          : Sample(8),
      eventTime        : Sample(8),
      priceType        : Sample(1),
      symbolIndex      : Sample(4),
      priceOptional    : Sample(8),
      quantityOptional : Sample(8),
      imbalanceQty     : Sample(8),
      imbalanceQtySide : Sample(1) ]

EncodeDcPriceUpdateMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.emm
        \o message.eventId
        \o message.eventTime
        \o message.priceType
        \o message.symbolIndex
        \o message.priceOptional
        \o message.quantityOptional
        \o message.imbalanceQty
        \o message.imbalanceQtySide

DecodeDcPriceUpdateMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET emm == ReadBytes(consumeTime.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventId == ReadBytes(emm.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventId.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET priceType == ReadBytes(eventTime.rest, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(priceType.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(symbolIndex.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET quantityOptional == ReadBytes(priceOptional.rest, 8) IN IF ~quantityOptional.ok THEN Fail ELSE
    LET imbalanceQty == ReadBytes(quantityOptional.rest, 8) IN IF ~imbalanceQty.ok THEN Fail ELSE
    LET imbalanceQtySide == ReadBytes(imbalanceQty.rest, 1) IN IF ~imbalanceQtySide.ok THEN Fail ELSE
    Ok([ msgSeqNum        |-> msgSeqNum.value,
         produceTime      |-> produceTime.value,
         consumeTime      |-> consumeTime.value,
         emm              |-> emm.value,
         eventId          |-> eventId.value,
         eventTime        |-> eventTime.value,
         priceType        |-> priceType.value,
         symbolIndex      |-> symbolIndex.value,
         priceOptional    |-> priceOptional.value,
         quantityOptional |-> quantityOptional.value,
         imbalanceQty     |-> imbalanceQty.value,
         imbalanceQtySide |-> imbalanceQtySide.value ], imbalanceQtySide.rest)

ZeroDcPriceUpdateMessage ==
    [ msgSeqNum        |-> [i \in 1 .. 4 |-> 0],
      produceTime      |-> [i \in 1 .. 8 |-> 0],
      consumeTime      |-> [i \in 1 .. 8 |-> 0],
      emm              |-> [i \in 1 .. 1 |-> 0],
      eventId          |-> [i \in 1 .. 8 |-> 0],
      eventTime        |-> [i \in 1 .. 8 |-> 0],
      priceType        |-> [i \in 1 .. 1 |-> 0],
      symbolIndex      |-> [i \in 1 .. 4 |-> 0],
      priceOptional    |-> [i \in 1 .. 8 |-> 0],
      quantityOptional |-> [i \in 1 .. 8 |-> 0],
      imbalanceQty     |-> [i \in 1 .. 8 |-> 0],
      imbalanceQtySide |-> [i \in 1 .. 1 |-> 0] ]

(* Dc Price Update Message at zero, then each field in turn at the values it is checked at *)
CheckedDcPriceUpdateMessage ==
    { ZeroDcPriceUpdateMessage }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.quantityOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.imbalanceQty = one] : one \in Sample(8) }
        \cup { [ZeroDcPriceUpdateMessage EXCEPT !.imbalanceQtySide = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Order Free Text Section Group: 18 bytes                            *)
(***************************************************************************)

LongOrderFreeTextSectionGroup ==
    [ freeText : Sample(18) ]

EncodeLongOrderFreeTextSectionGroup(message) ==
    message.freeText

DecodeLongOrderFreeTextSectionGroup(bytes) ==
    LET freeText == ReadBytes(bytes, 18) IN IF ~freeText.ok THEN Fail ELSE
    Ok([ freeText |-> freeText.value ], freeText.rest)

ZeroLongOrderFreeTextSectionGroup ==
    [ freeText |-> [i \in 1 .. 18 |-> 0] ]

(* Long Order Free Text Section Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderFreeTextSectionGroup ==
    { ZeroLongOrderFreeTextSectionGroup }
        \cup { [ZeroLongOrderFreeTextSectionGroup EXCEPT !.freeText = one] : one \in Sample(18) }

(* A run of Long Order Free Text Section Group, written one after another *)
RECURSIVE EncodeLongOrderFreeTextSectionGroupList(_)
EncodeLongOrderFreeTextSectionGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderFreeTextSectionGroup(Head(messages)) \o EncodeLongOrderFreeTextSectionGroupList(Tail(messages))

(* As many Long Order Free Text Section Group as the field that counts them says *)
RECURSIVE ReadLongOrderFreeTextSectionGroupList(_, _)
ReadLongOrderFreeTextSectionGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderFreeTextSectionGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderFreeTextSectionGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Free Text Section Group of each kind, for the lists that carry them *)
OneLongOrderFreeTextSectionGroup == { ZeroLongOrderFreeTextSectionGroup }

(***************************************************************************)
(* Long Order Free Text Section Groups                                     *)
(***************************************************************************)

LongOrderFreeTextSectionGroups ==
    [ blockLengthShort              : Sample(1),
      longOrderFreeTextSectionGroup : SampleLists(OneLongOrderFreeTextSectionGroup) ]

EncodeLongOrderFreeTextSectionGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderFreeTextSectionGroup), 1)
        \o EncodeLongOrderFreeTextSectionGroupList(message.longOrderFreeTextSectionGroup)

DecodeLongOrderFreeTextSectionGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderFreeTextSectionGroup == ReadLongOrderFreeTextSectionGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderFreeTextSectionGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort              |-> blockLengthShort.value,
         longOrderFreeTextSectionGroup |-> longOrderFreeTextSectionGroup.value ], longOrderFreeTextSectionGroup.rest)

ZeroLongOrderFreeTextSectionGroups ==
    [ blockLengthShort              |-> [i \in 1 .. 1 |-> 0],
      longOrderFreeTextSectionGroup |-> << >> ]

(* Long Order Free Text Section Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderFreeTextSectionGroups ==
    { ZeroLongOrderFreeTextSectionGroups }
        \cup { [ZeroLongOrderFreeTextSectionGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderFreeTextSectionGroups EXCEPT !.longOrderFreeTextSectionGroup = one] : one \in SampleLists(OneLongOrderFreeTextSectionGroup) }

(***************************************************************************)
(* Long Order Optional Fields Group: 34 bytes                              *)
(***************************************************************************)

LongOrderOptionalFieldsGroup ==
    [ stopPx                   : Sample(8),
      pegOffset                : Sample(1),
      undisclosedPrice         : Sample(8),
      disclosedQty             : Sample(8),
      orderExpirationTime      : Sample(4),
      orderExpirationDate      : Sample(2),
      tradingSession           : Sample(1),
      stopTriggeredTimeInForce : Sample(1),
      undisclosedIcebergType   : Sample(1) ]

EncodeLongOrderOptionalFieldsGroup(message) ==
    message.stopPx
        \o message.pegOffset
        \o message.undisclosedPrice
        \o message.disclosedQty
        \o message.orderExpirationTime
        \o message.orderExpirationDate
        \o message.tradingSession
        \o message.stopTriggeredTimeInForce
        \o message.undisclosedIcebergType

DecodeLongOrderOptionalFieldsGroup(bytes) ==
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

ZeroLongOrderOptionalFieldsGroup ==
    [ stopPx                   |-> [i \in 1 .. 8 |-> 0],
      pegOffset                |-> [i \in 1 .. 1 |-> 0],
      undisclosedPrice         |-> [i \in 1 .. 8 |-> 0],
      disclosedQty             |-> [i \in 1 .. 8 |-> 0],
      orderExpirationTime      |-> [i \in 1 .. 4 |-> 0],
      orderExpirationDate      |-> [i \in 1 .. 2 |-> 0],
      tradingSession           |-> [i \in 1 .. 1 |-> 0],
      stopTriggeredTimeInForce |-> [i \in 1 .. 1 |-> 0],
      undisclosedIcebergType   |-> [i \in 1 .. 1 |-> 0] ]

(* Long Order Optional Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderOptionalFieldsGroup ==
    { ZeroLongOrderOptionalFieldsGroup }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.stopPx = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.pegOffset = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.undisclosedPrice = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.disclosedQty = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.orderExpirationTime = one] : one \in Sample(4) }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.orderExpirationDate = one] : one \in Sample(2) }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.tradingSession = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.stopTriggeredTimeInForce = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderOptionalFieldsGroup EXCEPT !.undisclosedIcebergType = one] : one \in Sample(1) }

(* A run of Long Order Optional Fields Group, written one after another *)
RECURSIVE EncodeLongOrderOptionalFieldsGroupList(_)
EncodeLongOrderOptionalFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderOptionalFieldsGroup(Head(messages)) \o EncodeLongOrderOptionalFieldsGroupList(Tail(messages))

(* As many Long Order Optional Fields Group as the field that counts them says *)
RECURSIVE ReadLongOrderOptionalFieldsGroupList(_, _)
ReadLongOrderOptionalFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderOptionalFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderOptionalFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Optional Fields Group of each kind, for the lists that carry them *)
OneLongOrderOptionalFieldsGroup == { ZeroLongOrderOptionalFieldsGroup }

(***************************************************************************)
(* Long Order Optional Fields Groups                                       *)
(***************************************************************************)

LongOrderOptionalFieldsGroups ==
    [ blockLengthShort             : Sample(1),
      longOrderOptionalFieldsGroup : SampleLists(OneLongOrderOptionalFieldsGroup) ]

EncodeLongOrderOptionalFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderOptionalFieldsGroup), 1)
        \o EncodeLongOrderOptionalFieldsGroupList(message.longOrderOptionalFieldsGroup)

DecodeLongOrderOptionalFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderOptionalFieldsGroup == ReadLongOrderOptionalFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderOptionalFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort             |-> blockLengthShort.value,
         longOrderOptionalFieldsGroup |-> longOrderOptionalFieldsGroup.value ], longOrderOptionalFieldsGroup.rest)

ZeroLongOrderOptionalFieldsGroups ==
    [ blockLengthShort             |-> [i \in 1 .. 1 |-> 0],
      longOrderOptionalFieldsGroup |-> << >> ]

(* Long Order Optional Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderOptionalFieldsGroups ==
    { ZeroLongOrderOptionalFieldsGroups }
        \cup { [ZeroLongOrderOptionalFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderOptionalFieldsGroups EXCEPT !.longOrderOptionalFieldsGroup = one] : one \in SampleLists(OneLongOrderOptionalFieldsGroup) }

(***************************************************************************)
(* Long Order Clearing Fields Group: 33 bytes                              *)
(***************************************************************************)

LongOrderClearingFieldsGroup ==
    [ clearingFirmIdOptional      : Sample(8),
      clientId                    : Sample(8),
      accountNumber               : Sample(12),
      technicalOrigin             : Sample(1),
      openClose                   : Sample(2),
      clearingInstructionOptional : Sample(2) ]

EncodeLongOrderClearingFieldsGroup(message) ==
    message.clearingFirmIdOptional
        \o message.clientId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstructionOptional

DecodeLongOrderClearingFieldsGroup(bytes) ==
    LET clearingFirmIdOptional == ReadBytes(bytes, 8) IN IF ~clearingFirmIdOptional.ok THEN Fail ELSE
    LET clientId == ReadBytes(clearingFirmIdOptional.rest, 8) IN IF ~clientId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(clientId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstructionOptional == ReadBytes(openClose.rest, 2) IN IF ~clearingInstructionOptional.ok THEN Fail ELSE
    Ok([ clearingFirmIdOptional      |-> clearingFirmIdOptional.value,
         clientId                    |-> clientId.value,
         accountNumber               |-> accountNumber.value,
         technicalOrigin             |-> technicalOrigin.value,
         openClose                   |-> openClose.value,
         clearingInstructionOptional |-> clearingInstructionOptional.value ], clearingInstructionOptional.rest)

ZeroLongOrderClearingFieldsGroup ==
    [ clearingFirmIdOptional      |-> [i \in 1 .. 8 |-> 0],
      clientId                    |-> [i \in 1 .. 8 |-> 0],
      accountNumber               |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin             |-> [i \in 1 .. 1 |-> 0],
      openClose                   |-> [i \in 1 .. 2 |-> 0],
      clearingInstructionOptional |-> [i \in 1 .. 2 |-> 0] ]

(* Long Order Clearing Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderClearingFieldsGroup ==
    { ZeroLongOrderClearingFieldsGroup }
        \cup { [ZeroLongOrderClearingFieldsGroup EXCEPT !.clearingFirmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderClearingFieldsGroup EXCEPT !.clientId = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderClearingFieldsGroup EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroLongOrderClearingFieldsGroup EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderClearingFieldsGroup EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroLongOrderClearingFieldsGroup EXCEPT !.clearingInstructionOptional = one] : one \in Sample(2) }

(* A run of Long Order Clearing Fields Group, written one after another *)
RECURSIVE EncodeLongOrderClearingFieldsGroupList(_)
EncodeLongOrderClearingFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderClearingFieldsGroup(Head(messages)) \o EncodeLongOrderClearingFieldsGroupList(Tail(messages))

(* As many Long Order Clearing Fields Group as the field that counts them says *)
RECURSIVE ReadLongOrderClearingFieldsGroupList(_, _)
ReadLongOrderClearingFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderClearingFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderClearingFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Clearing Fields Group of each kind, for the lists that carry them *)
OneLongOrderClearingFieldsGroup == { ZeroLongOrderClearingFieldsGroup }

(***************************************************************************)
(* Long Order Clearing Fields Groups                                       *)
(***************************************************************************)

LongOrderClearingFieldsGroups ==
    [ blockLengthShort             : Sample(1),
      longOrderClearingFieldsGroup : SampleLists(OneLongOrderClearingFieldsGroup) ]

EncodeLongOrderClearingFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderClearingFieldsGroup), 1)
        \o EncodeLongOrderClearingFieldsGroupList(message.longOrderClearingFieldsGroup)

DecodeLongOrderClearingFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderClearingFieldsGroup == ReadLongOrderClearingFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderClearingFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort             |-> blockLengthShort.value,
         longOrderClearingFieldsGroup |-> longOrderClearingFieldsGroup.value ], longOrderClearingFieldsGroup.rest)

ZeroLongOrderClearingFieldsGroups ==
    [ blockLengthShort             |-> [i \in 1 .. 1 |-> 0],
      longOrderClearingFieldsGroup |-> << >> ]

(* Long Order Clearing Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderClearingFieldsGroups ==
    { ZeroLongOrderClearingFieldsGroups }
        \cup { [ZeroLongOrderClearingFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderClearingFieldsGroups EXCEPT !.longOrderClearingFieldsGroup = one] : one \in SampleLists(OneLongOrderClearingFieldsGroup) }

(***************************************************************************)
(* Long Order Non Modifiable Opt Fields Group: 10 bytes                    *)
(***************************************************************************)

LongOrderNonModifiableOptFieldsGroup ==
    [ tradingCapacityOptional : Sample(1),
      minimumOrderQuantity    : Sample(8),
      accountTypeCross        : Sample(1) ]

EncodeLongOrderNonModifiableOptFieldsGroup(message) ==
    message.tradingCapacityOptional
        \o message.minimumOrderQuantity
        \o message.accountTypeCross

DecodeLongOrderNonModifiableOptFieldsGroup(bytes) ==
    LET tradingCapacityOptional == ReadBytes(bytes, 1) IN IF ~tradingCapacityOptional.ok THEN Fail ELSE
    LET minimumOrderQuantity == ReadBytes(tradingCapacityOptional.rest, 8) IN IF ~minimumOrderQuantity.ok THEN Fail ELSE
    LET accountTypeCross == ReadBytes(minimumOrderQuantity.rest, 1) IN IF ~accountTypeCross.ok THEN Fail ELSE
    Ok([ tradingCapacityOptional |-> tradingCapacityOptional.value,
         minimumOrderQuantity    |-> minimumOrderQuantity.value,
         accountTypeCross        |-> accountTypeCross.value ], accountTypeCross.rest)

ZeroLongOrderNonModifiableOptFieldsGroup ==
    [ tradingCapacityOptional |-> [i \in 1 .. 1 |-> 0],
      minimumOrderQuantity    |-> [i \in 1 .. 8 |-> 0],
      accountTypeCross        |-> [i \in 1 .. 1 |-> 0] ]

(* Long Order Non Modifiable Opt Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderNonModifiableOptFieldsGroup ==
    { ZeroLongOrderNonModifiableOptFieldsGroup }
        \cup { [ZeroLongOrderNonModifiableOptFieldsGroup EXCEPT !.tradingCapacityOptional = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderNonModifiableOptFieldsGroup EXCEPT !.minimumOrderQuantity = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderNonModifiableOptFieldsGroup EXCEPT !.accountTypeCross = one] : one \in Sample(1) }

(* A run of Long Order Non Modifiable Opt Fields Group, written one after another *)
RECURSIVE EncodeLongOrderNonModifiableOptFieldsGroupList(_)
EncodeLongOrderNonModifiableOptFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderNonModifiableOptFieldsGroup(Head(messages)) \o EncodeLongOrderNonModifiableOptFieldsGroupList(Tail(messages))

(* As many Long Order Non Modifiable Opt Fields Group as the field that counts them says *)
RECURSIVE ReadLongOrderNonModifiableOptFieldsGroupList(_, _)
ReadLongOrderNonModifiableOptFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderNonModifiableOptFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderNonModifiableOptFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Non Modifiable Opt Fields Group of each kind, for the lists that carry them *)
OneLongOrderNonModifiableOptFieldsGroup == { ZeroLongOrderNonModifiableOptFieldsGroup }

(***************************************************************************)
(* Long Order Non Modifiable Opt Fields Groups                             *)
(***************************************************************************)

LongOrderNonModifiableOptFieldsGroups ==
    [ blockLengthShort                     : Sample(1),
      longOrderNonModifiableOptFieldsGroup : SampleLists(OneLongOrderNonModifiableOptFieldsGroup) ]

EncodeLongOrderNonModifiableOptFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderNonModifiableOptFieldsGroup), 1)
        \o EncodeLongOrderNonModifiableOptFieldsGroupList(message.longOrderNonModifiableOptFieldsGroup)

DecodeLongOrderNonModifiableOptFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderNonModifiableOptFieldsGroup == ReadLongOrderNonModifiableOptFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderNonModifiableOptFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                     |-> blockLengthShort.value,
         longOrderNonModifiableOptFieldsGroup |-> longOrderNonModifiableOptFieldsGroup.value ], longOrderNonModifiableOptFieldsGroup.rest)

ZeroLongOrderNonModifiableOptFieldsGroups ==
    [ blockLengthShort                     |-> [i \in 1 .. 1 |-> 0],
      longOrderNonModifiableOptFieldsGroup |-> << >> ]

(* Long Order Non Modifiable Opt Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderNonModifiableOptFieldsGroups ==
    { ZeroLongOrderNonModifiableOptFieldsGroups }
        \cup { [ZeroLongOrderNonModifiableOptFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderNonModifiableOptFieldsGroups EXCEPT !.longOrderNonModifiableOptFieldsGroup = one] : one \in SampleLists(OneLongOrderNonModifiableOptFieldsGroup) }

(***************************************************************************)
(* Non Modifiable Short Codes Group: 16 bytes                              *)
(***************************************************************************)

NonModifiableShortCodesGroup ==
    [ originalClientIdShortCode         : Sample(4),
      originalExecWFirmShortCode        : Sample(4),
      originalInvestDecisWFirmShortCode : Sample(4),
      originalNonExecBrokerShortCode    : Sample(4) ]

EncodeNonModifiableShortCodesGroup(message) ==
    message.originalClientIdShortCode
        \o message.originalExecWFirmShortCode
        \o message.originalInvestDecisWFirmShortCode
        \o message.originalNonExecBrokerShortCode

DecodeNonModifiableShortCodesGroup(bytes) ==
    LET originalClientIdShortCode == ReadBytes(bytes, 4) IN IF ~originalClientIdShortCode.ok THEN Fail ELSE
    LET originalExecWFirmShortCode == ReadBytes(originalClientIdShortCode.rest, 4) IN IF ~originalExecWFirmShortCode.ok THEN Fail ELSE
    LET originalInvestDecisWFirmShortCode == ReadBytes(originalExecWFirmShortCode.rest, 4) IN IF ~originalInvestDecisWFirmShortCode.ok THEN Fail ELSE
    LET originalNonExecBrokerShortCode == ReadBytes(originalInvestDecisWFirmShortCode.rest, 4) IN IF ~originalNonExecBrokerShortCode.ok THEN Fail ELSE
    Ok([ originalClientIdShortCode         |-> originalClientIdShortCode.value,
         originalExecWFirmShortCode        |-> originalExecWFirmShortCode.value,
         originalInvestDecisWFirmShortCode |-> originalInvestDecisWFirmShortCode.value,
         originalNonExecBrokerShortCode    |-> originalNonExecBrokerShortCode.value ], originalNonExecBrokerShortCode.rest)

ZeroNonModifiableShortCodesGroup ==
    [ originalClientIdShortCode         |-> [i \in 1 .. 4 |-> 0],
      originalExecWFirmShortCode        |-> [i \in 1 .. 4 |-> 0],
      originalInvestDecisWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      originalNonExecBrokerShortCode    |-> [i \in 1 .. 4 |-> 0] ]

(* Non Modifiable Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedNonModifiableShortCodesGroup ==
    { ZeroNonModifiableShortCodesGroup }
        \cup { [ZeroNonModifiableShortCodesGroup EXCEPT !.originalClientIdShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup EXCEPT !.originalExecWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup EXCEPT !.originalInvestDecisWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup EXCEPT !.originalNonExecBrokerShortCode = one] : one \in Sample(4) }

(* A run of Non Modifiable Short Codes Group, written one after another *)
RECURSIVE EncodeNonModifiableShortCodesGroupList(_)
EncodeNonModifiableShortCodesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNonModifiableShortCodesGroup(Head(messages)) \o EncodeNonModifiableShortCodesGroupList(Tail(messages))

(* As many Non Modifiable Short Codes Group as the field that counts them says *)
RECURSIVE ReadNonModifiableShortCodesGroupList(_, _)
ReadNonModifiableShortCodesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNonModifiableShortCodesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNonModifiableShortCodesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Non Modifiable Short Codes Group of each kind, for the lists that carry them *)
OneNonModifiableShortCodesGroup == { ZeroNonModifiableShortCodesGroup }

(***************************************************************************)
(* Non Modifiable Short Codes Groups                                       *)
(***************************************************************************)

NonModifiableShortCodesGroups ==
    [ blockLengthShort             : Sample(1),
      nonModifiableShortCodesGroup : SampleLists(OneNonModifiableShortCodesGroup) ]

EncodeNonModifiableShortCodesGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.nonModifiableShortCodesGroup), 1)
        \o EncodeNonModifiableShortCodesGroupList(message.nonModifiableShortCodesGroup)

DecodeNonModifiableShortCodesGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET nonModifiableShortCodesGroup == ReadNonModifiableShortCodesGroupList(numInGroup.rest, numInGroup.value) IN IF ~nonModifiableShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort             |-> blockLengthShort.value,
         nonModifiableShortCodesGroup |-> nonModifiableShortCodesGroup.value ], nonModifiableShortCodesGroup.rest)

ZeroNonModifiableShortCodesGroups ==
    [ blockLengthShort             |-> [i \in 1 .. 1 |-> 0],
      nonModifiableShortCodesGroup |-> << >> ]

(* Non Modifiable Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedNonModifiableShortCodesGroups ==
    { ZeroNonModifiableShortCodesGroups }
        \cup { [ZeroNonModifiableShortCodesGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroNonModifiableShortCodesGroups EXCEPT !.nonModifiableShortCodesGroup = one] : one \in SampleLists(OneNonModifiableShortCodesGroup) }

(***************************************************************************)
(* Modifiable Short Codes Group: 8 bytes                                   *)
(***************************************************************************)

ModifiableShortCodesGroup ==
    [ eventClientIdShortCode  : Sample(4),
      eventExecWFirmShortCode : Sample(4) ]

EncodeModifiableShortCodesGroup(message) ==
    message.eventClientIdShortCode
        \o message.eventExecWFirmShortCode

DecodeModifiableShortCodesGroup(bytes) ==
    LET eventClientIdShortCode == ReadBytes(bytes, 4) IN IF ~eventClientIdShortCode.ok THEN Fail ELSE
    LET eventExecWFirmShortCode == ReadBytes(eventClientIdShortCode.rest, 4) IN IF ~eventExecWFirmShortCode.ok THEN Fail ELSE
    Ok([ eventClientIdShortCode  |-> eventClientIdShortCode.value,
         eventExecWFirmShortCode |-> eventExecWFirmShortCode.value ], eventExecWFirmShortCode.rest)

ZeroModifiableShortCodesGroup ==
    [ eventClientIdShortCode  |-> [i \in 1 .. 4 |-> 0],
      eventExecWFirmShortCode |-> [i \in 1 .. 4 |-> 0] ]

(* Modifiable Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedModifiableShortCodesGroup ==
    { ZeroModifiableShortCodesGroup }
        \cup { [ZeroModifiableShortCodesGroup EXCEPT !.eventClientIdShortCode = one] : one \in Sample(4) }
        \cup { [ZeroModifiableShortCodesGroup EXCEPT !.eventExecWFirmShortCode = one] : one \in Sample(4) }

(* A run of Modifiable Short Codes Group, written one after another *)
RECURSIVE EncodeModifiableShortCodesGroupList(_)
EncodeModifiableShortCodesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeModifiableShortCodesGroup(Head(messages)) \o EncodeModifiableShortCodesGroupList(Tail(messages))

(* As many Modifiable Short Codes Group as the field that counts them says *)
RECURSIVE ReadModifiableShortCodesGroupList(_, _)
ReadModifiableShortCodesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeModifiableShortCodesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadModifiableShortCodesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Modifiable Short Codes Group of each kind, for the lists that carry them *)
OneModifiableShortCodesGroup == { ZeroModifiableShortCodesGroup }

(***************************************************************************)
(* Modifiable Short Codes Groups                                           *)
(***************************************************************************)

ModifiableShortCodesGroups ==
    [ blockLengthShort          : Sample(1),
      modifiableShortCodesGroup : SampleLists(OneModifiableShortCodesGroup) ]

EncodeModifiableShortCodesGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.modifiableShortCodesGroup), 1)
        \o EncodeModifiableShortCodesGroupList(message.modifiableShortCodesGroup)

DecodeModifiableShortCodesGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET modifiableShortCodesGroup == ReadModifiableShortCodesGroupList(numInGroup.rest, numInGroup.value) IN IF ~modifiableShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort          |-> blockLengthShort.value,
         modifiableShortCodesGroup |-> modifiableShortCodesGroup.value ], modifiableShortCodesGroup.rest)

ZeroModifiableShortCodesGroups ==
    [ blockLengthShort          |-> [i \in 1 .. 1 |-> 0],
      modifiableShortCodesGroup |-> << >> ]

(* Modifiable Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedModifiableShortCodesGroups ==
    { ZeroModifiableShortCodesGroups }
        \cup { [ZeroModifiableShortCodesGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroModifiableShortCodesGroups EXCEPT !.modifiableShortCodesGroup = one] : one \in SampleLists(OneModifiableShortCodesGroup) }

(***************************************************************************)
(* Long Order Commercial Fields Group: 41 bytes                            *)
(***************************************************************************)

LongOrderCommercialFieldsGroup ==
    [ marketPhaseFlag   : Sample(1),
      marginTradingFlag : Sample(1),
      accessFlag        : Sample(1),
      traderId          : Sample(16),
      senderLocationId  : Sample(11),
      deskId            : Sample(11) ]

EncodeLongOrderCommercialFieldsGroup(message) ==
    message.marketPhaseFlag
        \o message.marginTradingFlag
        \o message.accessFlag
        \o message.traderId
        \o message.senderLocationId
        \o message.deskId

DecodeLongOrderCommercialFieldsGroup(bytes) ==
    LET marketPhaseFlag == ReadBytes(bytes, 1) IN IF ~marketPhaseFlag.ok THEN Fail ELSE
    LET marginTradingFlag == ReadBytes(marketPhaseFlag.rest, 1) IN IF ~marginTradingFlag.ok THEN Fail ELSE
    LET accessFlag == ReadBytes(marginTradingFlag.rest, 1) IN IF ~accessFlag.ok THEN Fail ELSE
    LET traderId == ReadBytes(accessFlag.rest, 16) IN IF ~traderId.ok THEN Fail ELSE
    LET senderLocationId == ReadBytes(traderId.rest, 11) IN IF ~senderLocationId.ok THEN Fail ELSE
    LET deskId == ReadBytes(senderLocationId.rest, 11) IN IF ~deskId.ok THEN Fail ELSE
    Ok([ marketPhaseFlag   |-> marketPhaseFlag.value,
         marginTradingFlag |-> marginTradingFlag.value,
         accessFlag        |-> accessFlag.value,
         traderId          |-> traderId.value,
         senderLocationId  |-> senderLocationId.value,
         deskId            |-> deskId.value ], deskId.rest)

ZeroLongOrderCommercialFieldsGroup ==
    [ marketPhaseFlag   |-> [i \in 1 .. 1 |-> 0],
      marginTradingFlag |-> [i \in 1 .. 1 |-> 0],
      accessFlag        |-> [i \in 1 .. 1 |-> 0],
      traderId          |-> [i \in 1 .. 16 |-> 0],
      senderLocationId  |-> [i \in 1 .. 11 |-> 0],
      deskId            |-> [i \in 1 .. 11 |-> 0] ]

(* Long Order Commercial Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderCommercialFieldsGroup ==
    { ZeroLongOrderCommercialFieldsGroup }
        \cup { [ZeroLongOrderCommercialFieldsGroup EXCEPT !.marketPhaseFlag = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderCommercialFieldsGroup EXCEPT !.marginTradingFlag = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderCommercialFieldsGroup EXCEPT !.accessFlag = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderCommercialFieldsGroup EXCEPT !.traderId = one] : one \in Sample(16) }
        \cup { [ZeroLongOrderCommercialFieldsGroup EXCEPT !.senderLocationId = one] : one \in Sample(11) }
        \cup { [ZeroLongOrderCommercialFieldsGroup EXCEPT !.deskId = one] : one \in Sample(11) }

(* A run of Long Order Commercial Fields Group, written one after another *)
RECURSIVE EncodeLongOrderCommercialFieldsGroupList(_)
EncodeLongOrderCommercialFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderCommercialFieldsGroup(Head(messages)) \o EncodeLongOrderCommercialFieldsGroupList(Tail(messages))

(* As many Long Order Commercial Fields Group as the field that counts them says *)
RECURSIVE ReadLongOrderCommercialFieldsGroupList(_, _)
ReadLongOrderCommercialFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderCommercialFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderCommercialFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Commercial Fields Group of each kind, for the lists that carry them *)
OneLongOrderCommercialFieldsGroup == { ZeroLongOrderCommercialFieldsGroup }

(***************************************************************************)
(* Long Order Commercial Fields Groups                                     *)
(***************************************************************************)

LongOrderCommercialFieldsGroups ==
    [ blockLengthShort               : Sample(1),
      longOrderCommercialFieldsGroup : SampleLists(OneLongOrderCommercialFieldsGroup) ]

EncodeLongOrderCommercialFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderCommercialFieldsGroup), 1)
        \o EncodeLongOrderCommercialFieldsGroupList(message.longOrderCommercialFieldsGroup)

DecodeLongOrderCommercialFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderCommercialFieldsGroup == ReadLongOrderCommercialFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderCommercialFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort               |-> blockLengthShort.value,
         longOrderCommercialFieldsGroup |-> longOrderCommercialFieldsGroup.value ], longOrderCommercialFieldsGroup.rest)

ZeroLongOrderCommercialFieldsGroups ==
    [ blockLengthShort               |-> [i \in 1 .. 1 |-> 0],
      longOrderCommercialFieldsGroup |-> << >> ]

(* Long Order Commercial Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderCommercialFieldsGroups ==
    { ZeroLongOrderCommercialFieldsGroups }
        \cup { [ZeroLongOrderCommercialFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderCommercialFieldsGroups EXCEPT !.longOrderCommercialFieldsGroup = one] : one \in SampleLists(OneLongOrderCommercialFieldsGroup) }

(***************************************************************************)
(* Long Order Modifiable Commercial Investor Field Group: 16 bytes         *)
(***************************************************************************)

LongOrderModifiableCommercialInvestorFieldGroup ==
    [ eventInvestorId : Sample(16) ]

EncodeLongOrderModifiableCommercialInvestorFieldGroup(message) ==
    message.eventInvestorId

DecodeLongOrderModifiableCommercialInvestorFieldGroup(bytes) ==
    LET eventInvestorId == ReadBytes(bytes, 16) IN IF ~eventInvestorId.ok THEN Fail ELSE
    Ok([ eventInvestorId |-> eventInvestorId.value ], eventInvestorId.rest)

ZeroLongOrderModifiableCommercialInvestorFieldGroup ==
    [ eventInvestorId |-> [i \in 1 .. 16 |-> 0] ]

(* Long Order Modifiable Commercial Investor Field Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderModifiableCommercialInvestorFieldGroup ==
    { ZeroLongOrderModifiableCommercialInvestorFieldGroup }
        \cup { [ZeroLongOrderModifiableCommercialInvestorFieldGroup EXCEPT !.eventInvestorId = one] : one \in Sample(16) }

(* A run of Long Order Modifiable Commercial Investor Field Group, written one after another *)
RECURSIVE EncodeLongOrderModifiableCommercialInvestorFieldGroupList(_)
EncodeLongOrderModifiableCommercialInvestorFieldGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderModifiableCommercialInvestorFieldGroup(Head(messages)) \o EncodeLongOrderModifiableCommercialInvestorFieldGroupList(Tail(messages))

(* As many Long Order Modifiable Commercial Investor Field Group as the field that counts them says *)
RECURSIVE ReadLongOrderModifiableCommercialInvestorFieldGroupList(_, _)
ReadLongOrderModifiableCommercialInvestorFieldGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderModifiableCommercialInvestorFieldGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderModifiableCommercialInvestorFieldGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Modifiable Commercial Investor Field Group of each kind, for the lists that carry them *)
OneLongOrderModifiableCommercialInvestorFieldGroup == { ZeroLongOrderModifiableCommercialInvestorFieldGroup }

(***************************************************************************)
(* Long Order Modifiable Commercial Investor Field Groups                  *)
(***************************************************************************)

LongOrderModifiableCommercialInvestorFieldGroups ==
    [ blockLengthShort                                : Sample(1),
      longOrderModifiableCommercialInvestorFieldGroup : SampleLists(OneLongOrderModifiableCommercialInvestorFieldGroup) ]

EncodeLongOrderModifiableCommercialInvestorFieldGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderModifiableCommercialInvestorFieldGroup), 1)
        \o EncodeLongOrderModifiableCommercialInvestorFieldGroupList(message.longOrderModifiableCommercialInvestorFieldGroup)

DecodeLongOrderModifiableCommercialInvestorFieldGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderModifiableCommercialInvestorFieldGroup == ReadLongOrderModifiableCommercialInvestorFieldGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderModifiableCommercialInvestorFieldGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                                |-> blockLengthShort.value,
         longOrderModifiableCommercialInvestorFieldGroup |-> longOrderModifiableCommercialInvestorFieldGroup.value ], longOrderModifiableCommercialInvestorFieldGroup.rest)

ZeroLongOrderModifiableCommercialInvestorFieldGroups ==
    [ blockLengthShort                                |-> [i \in 1 .. 1 |-> 0],
      longOrderModifiableCommercialInvestorFieldGroup |-> << >> ]

(* Long Order Modifiable Commercial Investor Field Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderModifiableCommercialInvestorFieldGroups ==
    { ZeroLongOrderModifiableCommercialInvestorFieldGroups }
        \cup { [ZeroLongOrderModifiableCommercialInvestorFieldGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderModifiableCommercialInvestorFieldGroups EXCEPT !.longOrderModifiableCommercialInvestorFieldGroup = one] : one \in SampleLists(OneLongOrderModifiableCommercialInvestorFieldGroup) }

(***************************************************************************)
(* Long Order Non Modifiable Commercial Investor Field Group: 16 bytes     *)
(***************************************************************************)

LongOrderNonModifiableCommercialInvestorFieldGroup ==
    [ originalInvestorId : Sample(16) ]

EncodeLongOrderNonModifiableCommercialInvestorFieldGroup(message) ==
    message.originalInvestorId

DecodeLongOrderNonModifiableCommercialInvestorFieldGroup(bytes) ==
    LET originalInvestorId == ReadBytes(bytes, 16) IN IF ~originalInvestorId.ok THEN Fail ELSE
    Ok([ originalInvestorId |-> originalInvestorId.value ], originalInvestorId.rest)

ZeroLongOrderNonModifiableCommercialInvestorFieldGroup ==
    [ originalInvestorId |-> [i \in 1 .. 16 |-> 0] ]

(* Long Order Non Modifiable Commercial Investor Field Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderNonModifiableCommercialInvestorFieldGroup ==
    { ZeroLongOrderNonModifiableCommercialInvestorFieldGroup }
        \cup { [ZeroLongOrderNonModifiableCommercialInvestorFieldGroup EXCEPT !.originalInvestorId = one] : one \in Sample(16) }

(* A run of Long Order Non Modifiable Commercial Investor Field Group, written one after another *)
RECURSIVE EncodeLongOrderNonModifiableCommercialInvestorFieldGroupList(_)
EncodeLongOrderNonModifiableCommercialInvestorFieldGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderNonModifiableCommercialInvestorFieldGroup(Head(messages)) \o EncodeLongOrderNonModifiableCommercialInvestorFieldGroupList(Tail(messages))

(* As many Long Order Non Modifiable Commercial Investor Field Group as the field that counts them says *)
RECURSIVE ReadLongOrderNonModifiableCommercialInvestorFieldGroupList(_, _)
ReadLongOrderNonModifiableCommercialInvestorFieldGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderNonModifiableCommercialInvestorFieldGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderNonModifiableCommercialInvestorFieldGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Non Modifiable Commercial Investor Field Group of each kind, for the lists that carry them *)
OneLongOrderNonModifiableCommercialInvestorFieldGroup == { ZeroLongOrderNonModifiableCommercialInvestorFieldGroup }

(***************************************************************************)
(* Long Order Non Modifiable Commercial Investor Field Groups              *)
(***************************************************************************)

LongOrderNonModifiableCommercialInvestorFieldGroups ==
    [ blockLengthShort                                   : Sample(1),
      longOrderNonModifiableCommercialInvestorFieldGroup : SampleLists(OneLongOrderNonModifiableCommercialInvestorFieldGroup) ]

EncodeLongOrderNonModifiableCommercialInvestorFieldGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderNonModifiableCommercialInvestorFieldGroup), 1)
        \o EncodeLongOrderNonModifiableCommercialInvestorFieldGroupList(message.longOrderNonModifiableCommercialInvestorFieldGroup)

DecodeLongOrderNonModifiableCommercialInvestorFieldGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderNonModifiableCommercialInvestorFieldGroup == ReadLongOrderNonModifiableCommercialInvestorFieldGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderNonModifiableCommercialInvestorFieldGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                                   |-> blockLengthShort.value,
         longOrderNonModifiableCommercialInvestorFieldGroup |-> longOrderNonModifiableCommercialInvestorFieldGroup.value ], longOrderNonModifiableCommercialInvestorFieldGroup.rest)

ZeroLongOrderNonModifiableCommercialInvestorFieldGroups ==
    [ blockLengthShort                                   |-> [i \in 1 .. 1 |-> 0],
      longOrderNonModifiableCommercialInvestorFieldGroup |-> << >> ]

(* Long Order Non Modifiable Commercial Investor Field Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderNonModifiableCommercialInvestorFieldGroups ==
    { ZeroLongOrderNonModifiableCommercialInvestorFieldGroups }
        \cup { [ZeroLongOrderNonModifiableCommercialInvestorFieldGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderNonModifiableCommercialInvestorFieldGroups EXCEPT !.longOrderNonModifiableCommercialInvestorFieldGroup = one] : one \in SampleLists(OneLongOrderNonModifiableCommercialInvestorFieldGroup) }

(***************************************************************************)
(* Long Order Extended Clearing Account Group: 16 bytes                    *)
(***************************************************************************)

LongOrderExtendedClearingAccountGroup ==
    [ clearingAccount : Sample(16) ]

EncodeLongOrderExtendedClearingAccountGroup(message) ==
    message.clearingAccount

DecodeLongOrderExtendedClearingAccountGroup(bytes) ==
    LET clearingAccount == ReadBytes(bytes, 16) IN IF ~clearingAccount.ok THEN Fail ELSE
    Ok([ clearingAccount |-> clearingAccount.value ], clearingAccount.rest)

ZeroLongOrderExtendedClearingAccountGroup ==
    [ clearingAccount |-> [i \in 1 .. 16 |-> 0] ]

(* Long Order Extended Clearing Account Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderExtendedClearingAccountGroup ==
    { ZeroLongOrderExtendedClearingAccountGroup }
        \cup { [ZeroLongOrderExtendedClearingAccountGroup EXCEPT !.clearingAccount = one] : one \in Sample(16) }

(* A run of Long Order Extended Clearing Account Group, written one after another *)
RECURSIVE EncodeLongOrderExtendedClearingAccountGroupList(_)
EncodeLongOrderExtendedClearingAccountGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderExtendedClearingAccountGroup(Head(messages)) \o EncodeLongOrderExtendedClearingAccountGroupList(Tail(messages))

(* As many Long Order Extended Clearing Account Group as the field that counts them says *)
RECURSIVE ReadLongOrderExtendedClearingAccountGroupList(_, _)
ReadLongOrderExtendedClearingAccountGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderExtendedClearingAccountGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderExtendedClearingAccountGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Extended Clearing Account Group of each kind, for the lists that carry them *)
OneLongOrderExtendedClearingAccountGroup == { ZeroLongOrderExtendedClearingAccountGroup }

(***************************************************************************)
(* Long Order Extended Clearing Account Groups                             *)
(***************************************************************************)

LongOrderExtendedClearingAccountGroups ==
    [ blockLengthShort                      : Sample(1),
      longOrderExtendedClearingAccountGroup : SampleLists(OneLongOrderExtendedClearingAccountGroup) ]

EncodeLongOrderExtendedClearingAccountGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderExtendedClearingAccountGroup), 1)
        \o EncodeLongOrderExtendedClearingAccountGroupList(message.longOrderExtendedClearingAccountGroup)

DecodeLongOrderExtendedClearingAccountGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderExtendedClearingAccountGroup == ReadLongOrderExtendedClearingAccountGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderExtendedClearingAccountGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                      |-> blockLengthShort.value,
         longOrderExtendedClearingAccountGroup |-> longOrderExtendedClearingAccountGroup.value ], longOrderExtendedClearingAccountGroup.rest)

ZeroLongOrderExtendedClearingAccountGroups ==
    [ blockLengthShort                      |-> [i \in 1 .. 1 |-> 0],
      longOrderExtendedClearingAccountGroup |-> << >> ]

(* Long Order Extended Clearing Account Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderExtendedClearingAccountGroups ==
    { ZeroLongOrderExtendedClearingAccountGroups }
        \cup { [ZeroLongOrderExtendedClearingAccountGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderExtendedClearingAccountGroups EXCEPT !.longOrderExtendedClearingAccountGroup = one] : one \in SampleLists(OneLongOrderExtendedClearingAccountGroup) }

(***************************************************************************)
(* Long Order Strategy Fields Group: 41 bytes                              *)
(***************************************************************************)

LongOrderStrategyFieldsGroup ==
    [ legLastPx             : Sample(8),
      legLastQty            : Sample(8),
      legInstrumentId       : Sample(4),
      legSide               : Sample(1),
      executionIdOptional   : Sample(4),
      tradeUniqueIdentifier : Sample(16) ]

EncodeLongOrderStrategyFieldsGroup(message) ==
    message.legLastPx
        \o message.legLastQty
        \o message.legInstrumentId
        \o message.legSide
        \o message.executionIdOptional
        \o message.tradeUniqueIdentifier

DecodeLongOrderStrategyFieldsGroup(bytes) ==
    LET legLastPx == ReadBytes(bytes, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legLastPx.rest, 8) IN IF ~legLastQty.ok THEN Fail ELSE
    LET legInstrumentId == ReadBytes(legLastQty.rest, 4) IN IF ~legInstrumentId.ok THEN Fail ELSE
    LET legSide == ReadBytes(legInstrumentId.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET executionIdOptional == ReadBytes(legSide.rest, 4) IN IF ~executionIdOptional.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(executionIdOptional.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    Ok([ legLastPx             |-> legLastPx.value,
         legLastQty            |-> legLastQty.value,
         legInstrumentId       |-> legInstrumentId.value,
         legSide               |-> legSide.value,
         executionIdOptional   |-> executionIdOptional.value,
         tradeUniqueIdentifier |-> tradeUniqueIdentifier.value ], tradeUniqueIdentifier.rest)

ZeroLongOrderStrategyFieldsGroup ==
    [ legLastPx             |-> [i \in 1 .. 8 |-> 0],
      legLastQty            |-> [i \in 1 .. 8 |-> 0],
      legInstrumentId       |-> [i \in 1 .. 4 |-> 0],
      legSide               |-> [i \in 1 .. 1 |-> 0],
      executionIdOptional   |-> [i \in 1 .. 4 |-> 0],
      tradeUniqueIdentifier |-> [i \in 1 .. 16 |-> 0] ]

(* Long Order Strategy Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderStrategyFieldsGroup ==
    { ZeroLongOrderStrategyFieldsGroup }
        \cup { [ZeroLongOrderStrategyFieldsGroup EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderStrategyFieldsGroup EXCEPT !.legLastQty = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderStrategyFieldsGroup EXCEPT !.legInstrumentId = one] : one \in Sample(4) }
        \cup { [ZeroLongOrderStrategyFieldsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderStrategyFieldsGroup EXCEPT !.executionIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroLongOrderStrategyFieldsGroup EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }

(* A run of Long Order Strategy Fields Group, written one after another *)
RECURSIVE EncodeLongOrderStrategyFieldsGroupList(_)
EncodeLongOrderStrategyFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderStrategyFieldsGroup(Head(messages)) \o EncodeLongOrderStrategyFieldsGroupList(Tail(messages))

(* As many Long Order Strategy Fields Group as the field that counts them says *)
RECURSIVE ReadLongOrderStrategyFieldsGroupList(_, _)
ReadLongOrderStrategyFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderStrategyFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderStrategyFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Strategy Fields Group of each kind, for the lists that carry them *)
OneLongOrderStrategyFieldsGroup == { ZeroLongOrderStrategyFieldsGroup }

(***************************************************************************)
(* Long Order Strategy Fields Groups                                       *)
(***************************************************************************)

LongOrderStrategyFieldsGroups ==
    [ blockLengthShort             : Sample(1),
      longOrderStrategyFieldsGroup : SampleLists(OneLongOrderStrategyFieldsGroup) ]

EncodeLongOrderStrategyFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderStrategyFieldsGroup), 1)
        \o EncodeLongOrderStrategyFieldsGroupList(message.longOrderStrategyFieldsGroup)

DecodeLongOrderStrategyFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderStrategyFieldsGroup == ReadLongOrderStrategyFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderStrategyFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort             |-> blockLengthShort.value,
         longOrderStrategyFieldsGroup |-> longOrderStrategyFieldsGroup.value ], longOrderStrategyFieldsGroup.rest)

ZeroLongOrderStrategyFieldsGroups ==
    [ blockLengthShort             |-> [i \in 1 .. 1 |-> 0],
      longOrderStrategyFieldsGroup |-> << >> ]

(* Long Order Strategy Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderStrategyFieldsGroups ==
    { ZeroLongOrderStrategyFieldsGroups }
        \cup { [ZeroLongOrderStrategyFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderStrategyFieldsGroups EXCEPT !.longOrderStrategyFieldsGroup = one] : one \in SampleLists(OneLongOrderStrategyFieldsGroup) }

(***************************************************************************)
(* Long Order Optional Fields Derivatives Group: 17 bytes                  *)
(***************************************************************************)

LongOrderOptionalFieldsDerivativesGroup ==
    [ evaluatedPrice       : Sample(8),
      messagePriceNotation : Sample(1),
      finalSymbolIndex     : Sample(4),
      finalExecutionId     : Sample(4) ]

EncodeLongOrderOptionalFieldsDerivativesGroup(message) ==
    message.evaluatedPrice
        \o message.messagePriceNotation
        \o message.finalSymbolIndex
        \o message.finalExecutionId

DecodeLongOrderOptionalFieldsDerivativesGroup(bytes) ==
    LET evaluatedPrice == ReadBytes(bytes, 8) IN IF ~evaluatedPrice.ok THEN Fail ELSE
    LET messagePriceNotation == ReadBytes(evaluatedPrice.rest, 1) IN IF ~messagePriceNotation.ok THEN Fail ELSE
    LET finalSymbolIndex == ReadBytes(messagePriceNotation.rest, 4) IN IF ~finalSymbolIndex.ok THEN Fail ELSE
    LET finalExecutionId == ReadBytes(finalSymbolIndex.rest, 4) IN IF ~finalExecutionId.ok THEN Fail ELSE
    Ok([ evaluatedPrice       |-> evaluatedPrice.value,
         messagePriceNotation |-> messagePriceNotation.value,
         finalSymbolIndex     |-> finalSymbolIndex.value,
         finalExecutionId     |-> finalExecutionId.value ], finalExecutionId.rest)

ZeroLongOrderOptionalFieldsDerivativesGroup ==
    [ evaluatedPrice       |-> [i \in 1 .. 8 |-> 0],
      messagePriceNotation |-> [i \in 1 .. 1 |-> 0],
      finalSymbolIndex     |-> [i \in 1 .. 4 |-> 0],
      finalExecutionId     |-> [i \in 1 .. 4 |-> 0] ]

(* Long Order Optional Fields Derivatives Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderOptionalFieldsDerivativesGroup ==
    { ZeroLongOrderOptionalFieldsDerivativesGroup }
        \cup { [ZeroLongOrderOptionalFieldsDerivativesGroup EXCEPT !.evaluatedPrice = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderOptionalFieldsDerivativesGroup EXCEPT !.messagePriceNotation = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderOptionalFieldsDerivativesGroup EXCEPT !.finalSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroLongOrderOptionalFieldsDerivativesGroup EXCEPT !.finalExecutionId = one] : one \in Sample(4) }

(* A run of Long Order Optional Fields Derivatives Group, written one after another *)
RECURSIVE EncodeLongOrderOptionalFieldsDerivativesGroupList(_)
EncodeLongOrderOptionalFieldsDerivativesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderOptionalFieldsDerivativesGroup(Head(messages)) \o EncodeLongOrderOptionalFieldsDerivativesGroupList(Tail(messages))

(* As many Long Order Optional Fields Derivatives Group as the field that counts them says *)
RECURSIVE ReadLongOrderOptionalFieldsDerivativesGroupList(_, _)
ReadLongOrderOptionalFieldsDerivativesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderOptionalFieldsDerivativesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderOptionalFieldsDerivativesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Optional Fields Derivatives Group of each kind, for the lists that carry them *)
OneLongOrderOptionalFieldsDerivativesGroup == { ZeroLongOrderOptionalFieldsDerivativesGroup }

(***************************************************************************)
(* Long Order Optional Fields Derivatives Groups                           *)
(***************************************************************************)

LongOrderOptionalFieldsDerivativesGroups ==
    [ blockLengthShort                        : Sample(1),
      longOrderOptionalFieldsDerivativesGroup : SampleLists(OneLongOrderOptionalFieldsDerivativesGroup) ]

EncodeLongOrderOptionalFieldsDerivativesGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderOptionalFieldsDerivativesGroup), 1)
        \o EncodeLongOrderOptionalFieldsDerivativesGroupList(message.longOrderOptionalFieldsDerivativesGroup)

DecodeLongOrderOptionalFieldsDerivativesGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderOptionalFieldsDerivativesGroup == ReadLongOrderOptionalFieldsDerivativesGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderOptionalFieldsDerivativesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                        |-> blockLengthShort.value,
         longOrderOptionalFieldsDerivativesGroup |-> longOrderOptionalFieldsDerivativesGroup.value ], longOrderOptionalFieldsDerivativesGroup.rest)

ZeroLongOrderOptionalFieldsDerivativesGroups ==
    [ blockLengthShort                        |-> [i \in 1 .. 1 |-> 0],
      longOrderOptionalFieldsDerivativesGroup |-> << >> ]

(* Long Order Optional Fields Derivatives Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderOptionalFieldsDerivativesGroups ==
    { ZeroLongOrderOptionalFieldsDerivativesGroups }
        \cup { [ZeroLongOrderOptionalFieldsDerivativesGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderOptionalFieldsDerivativesGroups EXCEPT !.longOrderOptionalFieldsDerivativesGroup = one] : one \in SampleLists(OneLongOrderOptionalFieldsDerivativesGroup) }

(***************************************************************************)
(* Long Order Additional Infos Group: 16 bytes                             *)
(***************************************************************************)

LongOrderAdditionalInfosGroup ==
    [ longClientId : Sample(16) ]

EncodeLongOrderAdditionalInfosGroup(message) ==
    message.longClientId

DecodeLongOrderAdditionalInfosGroup(bytes) ==
    LET longClientId == ReadBytes(bytes, 16) IN IF ~longClientId.ok THEN Fail ELSE
    Ok([ longClientId |-> longClientId.value ], longClientId.rest)

ZeroLongOrderAdditionalInfosGroup ==
    [ longClientId |-> [i \in 1 .. 16 |-> 0] ]

(* Long Order Additional Infos Group at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderAdditionalInfosGroup ==
    { ZeroLongOrderAdditionalInfosGroup }
        \cup { [ZeroLongOrderAdditionalInfosGroup EXCEPT !.longClientId = one] : one \in Sample(16) }

(* A run of Long Order Additional Infos Group, written one after another *)
RECURSIVE EncodeLongOrderAdditionalInfosGroupList(_)
EncodeLongOrderAdditionalInfosGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongOrderAdditionalInfosGroup(Head(messages)) \o EncodeLongOrderAdditionalInfosGroupList(Tail(messages))

(* As many Long Order Additional Infos Group as the field that counts them says *)
RECURSIVE ReadLongOrderAdditionalInfosGroupList(_, _)
ReadLongOrderAdditionalInfosGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongOrderAdditionalInfosGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongOrderAdditionalInfosGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Order Additional Infos Group of each kind, for the lists that carry them *)
OneLongOrderAdditionalInfosGroup == { ZeroLongOrderAdditionalInfosGroup }

(***************************************************************************)
(* Long Order Additional Infos Groups                                      *)
(***************************************************************************)

LongOrderAdditionalInfosGroups ==
    [ blockLengthShort              : Sample(1),
      longOrderAdditionalInfosGroup : SampleLists(OneLongOrderAdditionalInfosGroup) ]

EncodeLongOrderAdditionalInfosGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.longOrderAdditionalInfosGroup), 1)
        \o EncodeLongOrderAdditionalInfosGroupList(message.longOrderAdditionalInfosGroup)

DecodeLongOrderAdditionalInfosGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET longOrderAdditionalInfosGroup == ReadLongOrderAdditionalInfosGroupList(numInGroup.rest, numInGroup.value) IN IF ~longOrderAdditionalInfosGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort              |-> blockLengthShort.value,
         longOrderAdditionalInfosGroup |-> longOrderAdditionalInfosGroup.value ], longOrderAdditionalInfosGroup.rest)

ZeroLongOrderAdditionalInfosGroups ==
    [ blockLengthShort              |-> [i \in 1 .. 1 |-> 0],
      longOrderAdditionalInfosGroup |-> << >> ]

(* Long Order Additional Infos Groups at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderAdditionalInfosGroups ==
    { ZeroLongOrderAdditionalInfosGroups }
        \cup { [ZeroLongOrderAdditionalInfosGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderAdditionalInfosGroups EXCEPT !.longOrderAdditionalInfosGroup = one] : one \in SampleLists(OneLongOrderAdditionalInfosGroup) }

(***************************************************************************)
(* Short Codes Details Non Modifiable Group: 3 bytes                       *)
(***************************************************************************)

ShortCodesDetailsNonModifiableGroup ==
    [ originalShortCodeType  : Sample(1),
      shortCodeRole          : Sample(1),
      shortCodeRoleQualifier : Sample(1) ]

EncodeShortCodesDetailsNonModifiableGroup(message) ==
    message.originalShortCodeType
        \o message.shortCodeRole
        \o message.shortCodeRoleQualifier

DecodeShortCodesDetailsNonModifiableGroup(bytes) ==
    LET originalShortCodeType == ReadBytes(bytes, 1) IN IF ~originalShortCodeType.ok THEN Fail ELSE
    LET shortCodeRole == ReadBytes(originalShortCodeType.rest, 1) IN IF ~shortCodeRole.ok THEN Fail ELSE
    LET shortCodeRoleQualifier == ReadBytes(shortCodeRole.rest, 1) IN IF ~shortCodeRoleQualifier.ok THEN Fail ELSE
    Ok([ originalShortCodeType  |-> originalShortCodeType.value,
         shortCodeRole          |-> shortCodeRole.value,
         shortCodeRoleQualifier |-> shortCodeRoleQualifier.value ], shortCodeRoleQualifier.rest)

ZeroShortCodesDetailsNonModifiableGroup ==
    [ originalShortCodeType  |-> [i \in 1 .. 1 |-> 0],
      shortCodeRole          |-> [i \in 1 .. 1 |-> 0],
      shortCodeRoleQualifier |-> [i \in 1 .. 1 |-> 0] ]

(* Short Codes Details Non Modifiable Group at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsNonModifiableGroup ==
    { ZeroShortCodesDetailsNonModifiableGroup }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup EXCEPT !.originalShortCodeType = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup EXCEPT !.shortCodeRole = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup EXCEPT !.shortCodeRoleQualifier = one] : one \in Sample(1) }

(* A run of Short Codes Details Non Modifiable Group, written one after another *)
RECURSIVE EncodeShortCodesDetailsNonModifiableGroupList(_)
EncodeShortCodesDetailsNonModifiableGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortCodesDetailsNonModifiableGroup(Head(messages)) \o EncodeShortCodesDetailsNonModifiableGroupList(Tail(messages))

(* As many Short Codes Details Non Modifiable Group as the field that counts them says *)
RECURSIVE ReadShortCodesDetailsNonModifiableGroupList(_, _)
ReadShortCodesDetailsNonModifiableGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortCodesDetailsNonModifiableGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortCodesDetailsNonModifiableGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Codes Details Non Modifiable Group of each kind, for the lists that carry them *)
OneShortCodesDetailsNonModifiableGroup == { ZeroShortCodesDetailsNonModifiableGroup }

(***************************************************************************)
(* Short Codes Details Non Modifiable Groups                               *)
(***************************************************************************)

ShortCodesDetailsNonModifiableGroups ==
    [ blockLengthShort                    : Sample(1),
      shortCodesDetailsNonModifiableGroup : SampleLists(OneShortCodesDetailsNonModifiableGroup) ]

EncodeShortCodesDetailsNonModifiableGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.shortCodesDetailsNonModifiableGroup), 1)
        \o EncodeShortCodesDetailsNonModifiableGroupList(message.shortCodesDetailsNonModifiableGroup)

DecodeShortCodesDetailsNonModifiableGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET shortCodesDetailsNonModifiableGroup == ReadShortCodesDetailsNonModifiableGroupList(numInGroup.rest, numInGroup.value) IN IF ~shortCodesDetailsNonModifiableGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                    |-> blockLengthShort.value,
         shortCodesDetailsNonModifiableGroup |-> shortCodesDetailsNonModifiableGroup.value ], shortCodesDetailsNonModifiableGroup.rest)

ZeroShortCodesDetailsNonModifiableGroups ==
    [ blockLengthShort                    |-> [i \in 1 .. 1 |-> 0],
      shortCodesDetailsNonModifiableGroup |-> << >> ]

(* Short Codes Details Non Modifiable Groups at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsNonModifiableGroups ==
    { ZeroShortCodesDetailsNonModifiableGroups }
        \cup { [ZeroShortCodesDetailsNonModifiableGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroups EXCEPT !.shortCodesDetailsNonModifiableGroup = one] : one \in SampleLists(OneShortCodesDetailsNonModifiableGroup) }

(***************************************************************************)
(* Short Codes Details Modifiable Group: 3 bytes                           *)
(***************************************************************************)

ShortCodesDetailsModifiableGroup ==
    [ eventShortCodeType     : Sample(1),
      shortCodeRole          : Sample(1),
      shortCodeRoleQualifier : Sample(1) ]

EncodeShortCodesDetailsModifiableGroup(message) ==
    message.eventShortCodeType
        \o message.shortCodeRole
        \o message.shortCodeRoleQualifier

DecodeShortCodesDetailsModifiableGroup(bytes) ==
    LET eventShortCodeType == ReadBytes(bytes, 1) IN IF ~eventShortCodeType.ok THEN Fail ELSE
    LET shortCodeRole == ReadBytes(eventShortCodeType.rest, 1) IN IF ~shortCodeRole.ok THEN Fail ELSE
    LET shortCodeRoleQualifier == ReadBytes(shortCodeRole.rest, 1) IN IF ~shortCodeRoleQualifier.ok THEN Fail ELSE
    Ok([ eventShortCodeType     |-> eventShortCodeType.value,
         shortCodeRole          |-> shortCodeRole.value,
         shortCodeRoleQualifier |-> shortCodeRoleQualifier.value ], shortCodeRoleQualifier.rest)

ZeroShortCodesDetailsModifiableGroup ==
    [ eventShortCodeType     |-> [i \in 1 .. 1 |-> 0],
      shortCodeRole          |-> [i \in 1 .. 1 |-> 0],
      shortCodeRoleQualifier |-> [i \in 1 .. 1 |-> 0] ]

(* Short Codes Details Modifiable Group at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsModifiableGroup ==
    { ZeroShortCodesDetailsModifiableGroup }
        \cup { [ZeroShortCodesDetailsModifiableGroup EXCEPT !.eventShortCodeType = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroup EXCEPT !.shortCodeRole = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroup EXCEPT !.shortCodeRoleQualifier = one] : one \in Sample(1) }

(* A run of Short Codes Details Modifiable Group, written one after another *)
RECURSIVE EncodeShortCodesDetailsModifiableGroupList(_)
EncodeShortCodesDetailsModifiableGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortCodesDetailsModifiableGroup(Head(messages)) \o EncodeShortCodesDetailsModifiableGroupList(Tail(messages))

(* As many Short Codes Details Modifiable Group as the field that counts them says *)
RECURSIVE ReadShortCodesDetailsModifiableGroupList(_, _)
ReadShortCodesDetailsModifiableGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortCodesDetailsModifiableGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortCodesDetailsModifiableGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Codes Details Modifiable Group of each kind, for the lists that carry them *)
OneShortCodesDetailsModifiableGroup == { ZeroShortCodesDetailsModifiableGroup }

(***************************************************************************)
(* Short Codes Details Modifiable Groups                                   *)
(***************************************************************************)

ShortCodesDetailsModifiableGroups ==
    [ blockLengthShort                 : Sample(1),
      shortCodesDetailsModifiableGroup : SampleLists(OneShortCodesDetailsModifiableGroup) ]

EncodeShortCodesDetailsModifiableGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.shortCodesDetailsModifiableGroup), 1)
        \o EncodeShortCodesDetailsModifiableGroupList(message.shortCodesDetailsModifiableGroup)

DecodeShortCodesDetailsModifiableGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET shortCodesDetailsModifiableGroup == ReadShortCodesDetailsModifiableGroupList(numInGroup.rest, numInGroup.value) IN IF ~shortCodesDetailsModifiableGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                 |-> blockLengthShort.value,
         shortCodesDetailsModifiableGroup |-> shortCodesDetailsModifiableGroup.value ], shortCodesDetailsModifiableGroup.rest)

ZeroShortCodesDetailsModifiableGroups ==
    [ blockLengthShort                 |-> [i \in 1 .. 1 |-> 0],
      shortCodesDetailsModifiableGroup |-> << >> ]

(* Short Codes Details Modifiable Groups at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsModifiableGroups ==
    { ZeroShortCodesDetailsModifiableGroups }
        \cup { [ZeroShortCodesDetailsModifiableGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroups EXCEPT !.shortCodesDetailsModifiableGroup = one] : one \in SampleLists(OneShortCodesDetailsModifiableGroup) }

(***************************************************************************)
(* Long Order Message                                                      *)
(***************************************************************************)

LongOrderMessage ==
    [ msgSeqNum                                           : Sample(4),
      produceTime                                         : Sample(8),
      consumeTime                                         : Sample(8),
      orderEventType                                      : Sample(1),
      accountTypeInternal                                 : Sample(1),
      ackPhase                                            : Sample(1),
      ackQualifiers                                       : Sample(1),
      ackType                                             : Sample(1),
      bookInOptional                                      : Sample(8),
      bookOutTimeOptional                                 : Sample(8),
      clientOrderIdOptional                               : Sample(8),
      darkExecutionInstruction                            : Sample(1),
      emm                                                 : Sample(1),
      eventId                                             : Sample(8),
      executionInstruction                                : Sample(1),
      firmId                                              : Sample(8),
      indicativeAuctionPrice                              : Sample(8),
      indicativeAuctionVolume                             : Sample(8),
      oeSessionId                                         : Sample(8),
      lpRoleOptional                                      : Sample(1),
      miFidIndicators                                     : Sample(1),
      oeginFromMemberOptional                             : Sample(8),
      oegoutTimeToMeOptional                              : Sample(8),
      orderId                                             : Sample(8),
      orderPriority                                       : Sample(8),
      orderPx                                             : Sample(8),
      orderQty                                            : Sample(8),
      orderSide                                           : Sample(1),
      orderType                                           : Sample(1),
      origClientOrderId                                   : Sample(8),
      stpid                                               : Sample(2),
      symbolIndex                                         : Sample(4),
      timeInForce                                         : Sample(1),
      displayedQty                                        : Sample(8),
      crossOrderIndicator                                 : Sample(1),
      counterpartFirmId                                   : Sample(8),
      executionIdOptional                                 : Sample(4),
      executionPhaseOptional                              : Sample(1),
      lastSharesOptional                                  : Sample(8),
      lastTradedPxOptional                                : Sample(8),
      leavesQty                                           : Sample(8),
      tradeQualifierOptional                              : Sample(1),
      tradeTime                                           : Sample(8),
      tradeType                                           : Sample(1),
      killReason                                          : Sample(2),
      breachedCollarPrice                                 : Sample(8),
      collarRejType                                       : Sample(1),
      rejectedMessage                                     : Sample(1),
      errorCodeOptional                                   : Sample(2),
      stopQueuePriority                                   : Sample(8),
      counterpartyReasonType                              : Sample(1),
      quoteIndicator                                      : Sample(1),
      lisTransactionId                                    : Sample(4),
      wholesaleTradeType                                  : Sample(1),
      escbMembership                                      : Sample(1),
      tradeUniqueIdentifier                               : Sample(16),
      orderTolerablePrice                                 : Sample(8),
      orderSweepReason                                    : Sample(1),
      orderQualifiersExtension                            : Sample(2),
      rejectionOrigin                                     : Sample(1),
      longOrderFreeTextSectionGroups                      : LongOrderFreeTextSectionGroups,
      longOrderOptionalFieldsGroups                       : LongOrderOptionalFieldsGroups,
      longOrderClearingFieldsGroups                       : LongOrderClearingFieldsGroups,
      longOrderNonModifiableOptFieldsGroups               : LongOrderNonModifiableOptFieldsGroups,
      nonModifiableShortCodesGroups                       : NonModifiableShortCodesGroups,
      modifiableShortCodesGroups                          : ModifiableShortCodesGroups,
      longOrderCommercialFieldsGroups                     : LongOrderCommercialFieldsGroups,
      longOrderModifiableCommercialInvestorFieldGroups    : LongOrderModifiableCommercialInvestorFieldGroups,
      longOrderNonModifiableCommercialInvestorFieldGroups : LongOrderNonModifiableCommercialInvestorFieldGroups,
      longOrderExtendedClearingAccountGroups              : LongOrderExtendedClearingAccountGroups,
      longOrderStrategyFieldsGroups                       : LongOrderStrategyFieldsGroups,
      longOrderOptionalFieldsDerivativesGroups            : LongOrderOptionalFieldsDerivativesGroups,
      longOrderAdditionalInfosGroups                      : LongOrderAdditionalInfosGroups,
      shortCodesDetailsNonModifiableGroups                : ShortCodesDetailsNonModifiableGroups,
      shortCodesDetailsModifiableGroups                   : ShortCodesDetailsModifiableGroups ]

EncodeLongOrderMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.orderEventType
        \o message.accountTypeInternal
        \o message.ackPhase
        \o message.ackQualifiers
        \o message.ackType
        \o message.bookInOptional
        \o message.bookOutTimeOptional
        \o message.clientOrderIdOptional
        \o message.darkExecutionInstruction
        \o message.emm
        \o message.eventId
        \o message.executionInstruction
        \o message.firmId
        \o message.indicativeAuctionPrice
        \o message.indicativeAuctionVolume
        \o message.oeSessionId
        \o message.lpRoleOptional
        \o message.miFidIndicators
        \o message.oeginFromMemberOptional
        \o message.oegoutTimeToMeOptional
        \o message.orderId
        \o message.orderPriority
        \o message.orderPx
        \o message.orderQty
        \o message.orderSide
        \o message.orderType
        \o message.origClientOrderId
        \o message.stpid
        \o message.symbolIndex
        \o message.timeInForce
        \o message.displayedQty
        \o message.crossOrderIndicator
        \o message.counterpartFirmId
        \o message.executionIdOptional
        \o message.executionPhaseOptional
        \o message.lastSharesOptional
        \o message.lastTradedPxOptional
        \o message.leavesQty
        \o message.tradeQualifierOptional
        \o message.tradeTime
        \o message.tradeType
        \o message.killReason
        \o message.breachedCollarPrice
        \o message.collarRejType
        \o message.rejectedMessage
        \o message.errorCodeOptional
        \o message.stopQueuePriority
        \o message.counterpartyReasonType
        \o message.quoteIndicator
        \o message.lisTransactionId
        \o message.wholesaleTradeType
        \o message.escbMembership
        \o message.tradeUniqueIdentifier
        \o message.orderTolerablePrice
        \o message.orderSweepReason
        \o message.orderQualifiersExtension
        \o message.rejectionOrigin
        \o EncodeLongOrderFreeTextSectionGroups(message.longOrderFreeTextSectionGroups)
        \o EncodeLongOrderOptionalFieldsGroups(message.longOrderOptionalFieldsGroups)
        \o EncodeLongOrderClearingFieldsGroups(message.longOrderClearingFieldsGroups)
        \o EncodeLongOrderNonModifiableOptFieldsGroups(message.longOrderNonModifiableOptFieldsGroups)
        \o EncodeNonModifiableShortCodesGroups(message.nonModifiableShortCodesGroups)
        \o EncodeModifiableShortCodesGroups(message.modifiableShortCodesGroups)
        \o EncodeLongOrderCommercialFieldsGroups(message.longOrderCommercialFieldsGroups)
        \o EncodeLongOrderModifiableCommercialInvestorFieldGroups(message.longOrderModifiableCommercialInvestorFieldGroups)
        \o EncodeLongOrderNonModifiableCommercialInvestorFieldGroups(message.longOrderNonModifiableCommercialInvestorFieldGroups)
        \o EncodeLongOrderExtendedClearingAccountGroups(message.longOrderExtendedClearingAccountGroups)
        \o EncodeLongOrderStrategyFieldsGroups(message.longOrderStrategyFieldsGroups)
        \o EncodeLongOrderOptionalFieldsDerivativesGroups(message.longOrderOptionalFieldsDerivativesGroups)
        \o EncodeLongOrderAdditionalInfosGroups(message.longOrderAdditionalInfosGroups)
        \o EncodeShortCodesDetailsNonModifiableGroups(message.shortCodesDetailsNonModifiableGroups)
        \o EncodeShortCodesDetailsModifiableGroups(message.shortCodesDetailsModifiableGroups)

DecodeLongOrderMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET orderEventType == ReadBytes(consumeTime.rest, 1) IN IF ~orderEventType.ok THEN Fail ELSE
    LET accountTypeInternal == ReadBytes(orderEventType.rest, 1) IN IF ~accountTypeInternal.ok THEN Fail ELSE
    LET ackPhase == ReadBytes(accountTypeInternal.rest, 1) IN IF ~ackPhase.ok THEN Fail ELSE
    LET ackQualifiers == ReadBytes(ackPhase.rest, 1) IN IF ~ackQualifiers.ok THEN Fail ELSE
    LET ackType == ReadBytes(ackQualifiers.rest, 1) IN IF ~ackType.ok THEN Fail ELSE
    LET bookInOptional == ReadBytes(ackType.rest, 8) IN IF ~bookInOptional.ok THEN Fail ELSE
    LET bookOutTimeOptional == ReadBytes(bookInOptional.rest, 8) IN IF ~bookOutTimeOptional.ok THEN Fail ELSE
    LET clientOrderIdOptional == ReadBytes(bookOutTimeOptional.rest, 8) IN IF ~clientOrderIdOptional.ok THEN Fail ELSE
    LET darkExecutionInstruction == ReadBytes(clientOrderIdOptional.rest, 1) IN IF ~darkExecutionInstruction.ok THEN Fail ELSE
    LET emm == ReadBytes(darkExecutionInstruction.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventId == ReadBytes(emm.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET executionInstruction == ReadBytes(eventId.rest, 1) IN IF ~executionInstruction.ok THEN Fail ELSE
    LET firmId == ReadBytes(executionInstruction.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET indicativeAuctionPrice == ReadBytes(firmId.rest, 8) IN IF ~indicativeAuctionPrice.ok THEN Fail ELSE
    LET indicativeAuctionVolume == ReadBytes(indicativeAuctionPrice.rest, 8) IN IF ~indicativeAuctionVolume.ok THEN Fail ELSE
    LET oeSessionId == ReadBytes(indicativeAuctionVolume.rest, 8) IN IF ~oeSessionId.ok THEN Fail ELSE
    LET lpRoleOptional == ReadBytes(oeSessionId.rest, 1) IN IF ~lpRoleOptional.ok THEN Fail ELSE
    LET miFidIndicators == ReadBytes(lpRoleOptional.rest, 1) IN IF ~miFidIndicators.ok THEN Fail ELSE
    LET oeginFromMemberOptional == ReadBytes(miFidIndicators.rest, 8) IN IF ~oeginFromMemberOptional.ok THEN Fail ELSE
    LET oegoutTimeToMeOptional == ReadBytes(oeginFromMemberOptional.rest, 8) IN IF ~oegoutTimeToMeOptional.ok THEN Fail ELSE
    LET orderId == ReadBytes(oegoutTimeToMeOptional.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderPriority == ReadBytes(orderId.rest, 8) IN IF ~orderPriority.ok THEN Fail ELSE
    LET orderPx == ReadBytes(orderPriority.rest, 8) IN IF ~orderPx.ok THEN Fail ELSE
    LET orderQty == ReadBytes(orderPx.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET orderSide == ReadBytes(orderQty.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderType == ReadBytes(orderSide.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET origClientOrderId == ReadBytes(orderType.rest, 8) IN IF ~origClientOrderId.ok THEN Fail ELSE
    LET stpid == ReadBytes(origClientOrderId.rest, 2) IN IF ~stpid.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(stpid.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(symbolIndex.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET displayedQty == ReadBytes(timeInForce.rest, 8) IN IF ~displayedQty.ok THEN Fail ELSE
    LET crossOrderIndicator == ReadBytes(displayedQty.rest, 1) IN IF ~crossOrderIndicator.ok THEN Fail ELSE
    LET counterpartFirmId == ReadBytes(crossOrderIndicator.rest, 8) IN IF ~counterpartFirmId.ok THEN Fail ELSE
    LET executionIdOptional == ReadBytes(counterpartFirmId.rest, 4) IN IF ~executionIdOptional.ok THEN Fail ELSE
    LET executionPhaseOptional == ReadBytes(executionIdOptional.rest, 1) IN IF ~executionPhaseOptional.ok THEN Fail ELSE
    LET lastSharesOptional == ReadBytes(executionPhaseOptional.rest, 8) IN IF ~lastSharesOptional.ok THEN Fail ELSE
    LET lastTradedPxOptional == ReadBytes(lastSharesOptional.rest, 8) IN IF ~lastTradedPxOptional.ok THEN Fail ELSE
    LET leavesQty == ReadBytes(lastTradedPxOptional.rest, 8) IN IF ~leavesQty.ok THEN Fail ELSE
    LET tradeQualifierOptional == ReadBytes(leavesQty.rest, 1) IN IF ~tradeQualifierOptional.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(tradeQualifierOptional.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    LET tradeType == ReadBytes(tradeTime.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET killReason == ReadBytes(tradeType.rest, 2) IN IF ~killReason.ok THEN Fail ELSE
    LET breachedCollarPrice == ReadBytes(killReason.rest, 8) IN IF ~breachedCollarPrice.ok THEN Fail ELSE
    LET collarRejType == ReadBytes(breachedCollarPrice.rest, 1) IN IF ~collarRejType.ok THEN Fail ELSE
    LET rejectedMessage == ReadBytes(collarRejType.rest, 1) IN IF ~rejectedMessage.ok THEN Fail ELSE
    LET errorCodeOptional == ReadBytes(rejectedMessage.rest, 2) IN IF ~errorCodeOptional.ok THEN Fail ELSE
    LET stopQueuePriority == ReadBytes(errorCodeOptional.rest, 8) IN IF ~stopQueuePriority.ok THEN Fail ELSE
    LET counterpartyReasonType == ReadBytes(stopQueuePriority.rest, 1) IN IF ~counterpartyReasonType.ok THEN Fail ELSE
    LET quoteIndicator == ReadBytes(counterpartyReasonType.rest, 1) IN IF ~quoteIndicator.ok THEN Fail ELSE
    LET lisTransactionId == ReadBytes(quoteIndicator.rest, 4) IN IF ~lisTransactionId.ok THEN Fail ELSE
    LET wholesaleTradeType == ReadBytes(lisTransactionId.rest, 1) IN IF ~wholesaleTradeType.ok THEN Fail ELSE
    LET escbMembership == ReadBytes(wholesaleTradeType.rest, 1) IN IF ~escbMembership.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(escbMembership.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    LET orderTolerablePrice == ReadBytes(tradeUniqueIdentifier.rest, 8) IN IF ~orderTolerablePrice.ok THEN Fail ELSE
    LET orderSweepReason == ReadBytes(orderTolerablePrice.rest, 1) IN IF ~orderSweepReason.ok THEN Fail ELSE
    LET orderQualifiersExtension == ReadBytes(orderSweepReason.rest, 2) IN IF ~orderQualifiersExtension.ok THEN Fail ELSE
    LET rejectionOrigin == ReadBytes(orderQualifiersExtension.rest, 1) IN IF ~rejectionOrigin.ok THEN Fail ELSE
    LET longOrderFreeTextSectionGroups == DecodeLongOrderFreeTextSectionGroups(rejectionOrigin.rest) IN IF ~longOrderFreeTextSectionGroups.ok THEN Fail ELSE
    LET longOrderOptionalFieldsGroups == DecodeLongOrderOptionalFieldsGroups(longOrderFreeTextSectionGroups.rest) IN IF ~longOrderOptionalFieldsGroups.ok THEN Fail ELSE
    LET longOrderClearingFieldsGroups == DecodeLongOrderClearingFieldsGroups(longOrderOptionalFieldsGroups.rest) IN IF ~longOrderClearingFieldsGroups.ok THEN Fail ELSE
    LET longOrderNonModifiableOptFieldsGroups == DecodeLongOrderNonModifiableOptFieldsGroups(longOrderClearingFieldsGroups.rest) IN IF ~longOrderNonModifiableOptFieldsGroups.ok THEN Fail ELSE
    LET nonModifiableShortCodesGroups == DecodeNonModifiableShortCodesGroups(longOrderNonModifiableOptFieldsGroups.rest) IN IF ~nonModifiableShortCodesGroups.ok THEN Fail ELSE
    LET modifiableShortCodesGroups == DecodeModifiableShortCodesGroups(nonModifiableShortCodesGroups.rest) IN IF ~modifiableShortCodesGroups.ok THEN Fail ELSE
    LET longOrderCommercialFieldsGroups == DecodeLongOrderCommercialFieldsGroups(modifiableShortCodesGroups.rest) IN IF ~longOrderCommercialFieldsGroups.ok THEN Fail ELSE
    LET longOrderModifiableCommercialInvestorFieldGroups == DecodeLongOrderModifiableCommercialInvestorFieldGroups(longOrderCommercialFieldsGroups.rest) IN IF ~longOrderModifiableCommercialInvestorFieldGroups.ok THEN Fail ELSE
    LET longOrderNonModifiableCommercialInvestorFieldGroups == DecodeLongOrderNonModifiableCommercialInvestorFieldGroups(longOrderModifiableCommercialInvestorFieldGroups.rest) IN IF ~longOrderNonModifiableCommercialInvestorFieldGroups.ok THEN Fail ELSE
    LET longOrderExtendedClearingAccountGroups == DecodeLongOrderExtendedClearingAccountGroups(longOrderNonModifiableCommercialInvestorFieldGroups.rest) IN IF ~longOrderExtendedClearingAccountGroups.ok THEN Fail ELSE
    LET longOrderStrategyFieldsGroups == DecodeLongOrderStrategyFieldsGroups(longOrderExtendedClearingAccountGroups.rest) IN IF ~longOrderStrategyFieldsGroups.ok THEN Fail ELSE
    LET longOrderOptionalFieldsDerivativesGroups == DecodeLongOrderOptionalFieldsDerivativesGroups(longOrderStrategyFieldsGroups.rest) IN IF ~longOrderOptionalFieldsDerivativesGroups.ok THEN Fail ELSE
    LET longOrderAdditionalInfosGroups == DecodeLongOrderAdditionalInfosGroups(longOrderOptionalFieldsDerivativesGroups.rest) IN IF ~longOrderAdditionalInfosGroups.ok THEN Fail ELSE
    LET shortCodesDetailsNonModifiableGroups == DecodeShortCodesDetailsNonModifiableGroups(longOrderAdditionalInfosGroups.rest) IN IF ~shortCodesDetailsNonModifiableGroups.ok THEN Fail ELSE
    LET shortCodesDetailsModifiableGroups == DecodeShortCodesDetailsModifiableGroups(shortCodesDetailsNonModifiableGroups.rest) IN IF ~shortCodesDetailsModifiableGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                                           |-> msgSeqNum.value,
         produceTime                                         |-> produceTime.value,
         consumeTime                                         |-> consumeTime.value,
         orderEventType                                      |-> orderEventType.value,
         accountTypeInternal                                 |-> accountTypeInternal.value,
         ackPhase                                            |-> ackPhase.value,
         ackQualifiers                                       |-> ackQualifiers.value,
         ackType                                             |-> ackType.value,
         bookInOptional                                      |-> bookInOptional.value,
         bookOutTimeOptional                                 |-> bookOutTimeOptional.value,
         clientOrderIdOptional                               |-> clientOrderIdOptional.value,
         darkExecutionInstruction                            |-> darkExecutionInstruction.value,
         emm                                                 |-> emm.value,
         eventId                                             |-> eventId.value,
         executionInstruction                                |-> executionInstruction.value,
         firmId                                              |-> firmId.value,
         indicativeAuctionPrice                              |-> indicativeAuctionPrice.value,
         indicativeAuctionVolume                             |-> indicativeAuctionVolume.value,
         oeSessionId                                         |-> oeSessionId.value,
         lpRoleOptional                                      |-> lpRoleOptional.value,
         miFidIndicators                                     |-> miFidIndicators.value,
         oeginFromMemberOptional                             |-> oeginFromMemberOptional.value,
         oegoutTimeToMeOptional                              |-> oegoutTimeToMeOptional.value,
         orderId                                             |-> orderId.value,
         orderPriority                                       |-> orderPriority.value,
         orderPx                                             |-> orderPx.value,
         orderQty                                            |-> orderQty.value,
         orderSide                                           |-> orderSide.value,
         orderType                                           |-> orderType.value,
         origClientOrderId                                   |-> origClientOrderId.value,
         stpid                                               |-> stpid.value,
         symbolIndex                                         |-> symbolIndex.value,
         timeInForce                                         |-> timeInForce.value,
         displayedQty                                        |-> displayedQty.value,
         crossOrderIndicator                                 |-> crossOrderIndicator.value,
         counterpartFirmId                                   |-> counterpartFirmId.value,
         executionIdOptional                                 |-> executionIdOptional.value,
         executionPhaseOptional                              |-> executionPhaseOptional.value,
         lastSharesOptional                                  |-> lastSharesOptional.value,
         lastTradedPxOptional                                |-> lastTradedPxOptional.value,
         leavesQty                                           |-> leavesQty.value,
         tradeQualifierOptional                              |-> tradeQualifierOptional.value,
         tradeTime                                           |-> tradeTime.value,
         tradeType                                           |-> tradeType.value,
         killReason                                          |-> killReason.value,
         breachedCollarPrice                                 |-> breachedCollarPrice.value,
         collarRejType                                       |-> collarRejType.value,
         rejectedMessage                                     |-> rejectedMessage.value,
         errorCodeOptional                                   |-> errorCodeOptional.value,
         stopQueuePriority                                   |-> stopQueuePriority.value,
         counterpartyReasonType                              |-> counterpartyReasonType.value,
         quoteIndicator                                      |-> quoteIndicator.value,
         lisTransactionId                                    |-> lisTransactionId.value,
         wholesaleTradeType                                  |-> wholesaleTradeType.value,
         escbMembership                                      |-> escbMembership.value,
         tradeUniqueIdentifier                               |-> tradeUniqueIdentifier.value,
         orderTolerablePrice                                 |-> orderTolerablePrice.value,
         orderSweepReason                                    |-> orderSweepReason.value,
         orderQualifiersExtension                            |-> orderQualifiersExtension.value,
         rejectionOrigin                                     |-> rejectionOrigin.value,
         longOrderFreeTextSectionGroups                      |-> longOrderFreeTextSectionGroups.value,
         longOrderOptionalFieldsGroups                       |-> longOrderOptionalFieldsGroups.value,
         longOrderClearingFieldsGroups                       |-> longOrderClearingFieldsGroups.value,
         longOrderNonModifiableOptFieldsGroups               |-> longOrderNonModifiableOptFieldsGroups.value,
         nonModifiableShortCodesGroups                       |-> nonModifiableShortCodesGroups.value,
         modifiableShortCodesGroups                          |-> modifiableShortCodesGroups.value,
         longOrderCommercialFieldsGroups                     |-> longOrderCommercialFieldsGroups.value,
         longOrderModifiableCommercialInvestorFieldGroups    |-> longOrderModifiableCommercialInvestorFieldGroups.value,
         longOrderNonModifiableCommercialInvestorFieldGroups |-> longOrderNonModifiableCommercialInvestorFieldGroups.value,
         longOrderExtendedClearingAccountGroups              |-> longOrderExtendedClearingAccountGroups.value,
         longOrderStrategyFieldsGroups                       |-> longOrderStrategyFieldsGroups.value,
         longOrderOptionalFieldsDerivativesGroups            |-> longOrderOptionalFieldsDerivativesGroups.value,
         longOrderAdditionalInfosGroups                      |-> longOrderAdditionalInfosGroups.value,
         shortCodesDetailsNonModifiableGroups                |-> shortCodesDetailsNonModifiableGroups.value,
         shortCodesDetailsModifiableGroups                   |-> shortCodesDetailsModifiableGroups.value ], shortCodesDetailsModifiableGroups.rest)

ZeroLongOrderMessage ==
    [ msgSeqNum                                           |-> [i \in 1 .. 4 |-> 0],
      produceTime                                         |-> [i \in 1 .. 8 |-> 0],
      consumeTime                                         |-> [i \in 1 .. 8 |-> 0],
      orderEventType                                      |-> [i \in 1 .. 1 |-> 0],
      accountTypeInternal                                 |-> [i \in 1 .. 1 |-> 0],
      ackPhase                                            |-> [i \in 1 .. 1 |-> 0],
      ackQualifiers                                       |-> [i \in 1 .. 1 |-> 0],
      ackType                                             |-> [i \in 1 .. 1 |-> 0],
      bookInOptional                                      |-> [i \in 1 .. 8 |-> 0],
      bookOutTimeOptional                                 |-> [i \in 1 .. 8 |-> 0],
      clientOrderIdOptional                               |-> [i \in 1 .. 8 |-> 0],
      darkExecutionInstruction                            |-> [i \in 1 .. 1 |-> 0],
      emm                                                 |-> [i \in 1 .. 1 |-> 0],
      eventId                                             |-> [i \in 1 .. 8 |-> 0],
      executionInstruction                                |-> [i \in 1 .. 1 |-> 0],
      firmId                                              |-> [i \in 1 .. 8 |-> 0],
      indicativeAuctionPrice                              |-> [i \in 1 .. 8 |-> 0],
      indicativeAuctionVolume                             |-> [i \in 1 .. 8 |-> 0],
      oeSessionId                                         |-> [i \in 1 .. 8 |-> 0],
      lpRoleOptional                                      |-> [i \in 1 .. 1 |-> 0],
      miFidIndicators                                     |-> [i \in 1 .. 1 |-> 0],
      oeginFromMemberOptional                             |-> [i \in 1 .. 8 |-> 0],
      oegoutTimeToMeOptional                              |-> [i \in 1 .. 8 |-> 0],
      orderId                                             |-> [i \in 1 .. 8 |-> 0],
      orderPriority                                       |-> [i \in 1 .. 8 |-> 0],
      orderPx                                             |-> [i \in 1 .. 8 |-> 0],
      orderQty                                            |-> [i \in 1 .. 8 |-> 0],
      orderSide                                           |-> [i \in 1 .. 1 |-> 0],
      orderType                                           |-> [i \in 1 .. 1 |-> 0],
      origClientOrderId                                   |-> [i \in 1 .. 8 |-> 0],
      stpid                                               |-> [i \in 1 .. 2 |-> 0],
      symbolIndex                                         |-> [i \in 1 .. 4 |-> 0],
      timeInForce                                         |-> [i \in 1 .. 1 |-> 0],
      displayedQty                                        |-> [i \in 1 .. 8 |-> 0],
      crossOrderIndicator                                 |-> [i \in 1 .. 1 |-> 0],
      counterpartFirmId                                   |-> [i \in 1 .. 8 |-> 0],
      executionIdOptional                                 |-> [i \in 1 .. 4 |-> 0],
      executionPhaseOptional                              |-> [i \in 1 .. 1 |-> 0],
      lastSharesOptional                                  |-> [i \in 1 .. 8 |-> 0],
      lastTradedPxOptional                                |-> [i \in 1 .. 8 |-> 0],
      leavesQty                                           |-> [i \in 1 .. 8 |-> 0],
      tradeQualifierOptional                              |-> [i \in 1 .. 1 |-> 0],
      tradeTime                                           |-> [i \in 1 .. 8 |-> 0],
      tradeType                                           |-> [i \in 1 .. 1 |-> 0],
      killReason                                          |-> [i \in 1 .. 2 |-> 0],
      breachedCollarPrice                                 |-> [i \in 1 .. 8 |-> 0],
      collarRejType                                       |-> [i \in 1 .. 1 |-> 0],
      rejectedMessage                                     |-> [i \in 1 .. 1 |-> 0],
      errorCodeOptional                                   |-> [i \in 1 .. 2 |-> 0],
      stopQueuePriority                                   |-> [i \in 1 .. 8 |-> 0],
      counterpartyReasonType                              |-> [i \in 1 .. 1 |-> 0],
      quoteIndicator                                      |-> [i \in 1 .. 1 |-> 0],
      lisTransactionId                                    |-> [i \in 1 .. 4 |-> 0],
      wholesaleTradeType                                  |-> [i \in 1 .. 1 |-> 0],
      escbMembership                                      |-> [i \in 1 .. 1 |-> 0],
      tradeUniqueIdentifier                               |-> [i \in 1 .. 16 |-> 0],
      orderTolerablePrice                                 |-> [i \in 1 .. 8 |-> 0],
      orderSweepReason                                    |-> [i \in 1 .. 1 |-> 0],
      orderQualifiersExtension                            |-> [i \in 1 .. 2 |-> 0],
      rejectionOrigin                                     |-> [i \in 1 .. 1 |-> 0],
      longOrderFreeTextSectionGroups                      |-> ZeroLongOrderFreeTextSectionGroups,
      longOrderOptionalFieldsGroups                       |-> ZeroLongOrderOptionalFieldsGroups,
      longOrderClearingFieldsGroups                       |-> ZeroLongOrderClearingFieldsGroups,
      longOrderNonModifiableOptFieldsGroups               |-> ZeroLongOrderNonModifiableOptFieldsGroups,
      nonModifiableShortCodesGroups                       |-> ZeroNonModifiableShortCodesGroups,
      modifiableShortCodesGroups                          |-> ZeroModifiableShortCodesGroups,
      longOrderCommercialFieldsGroups                     |-> ZeroLongOrderCommercialFieldsGroups,
      longOrderModifiableCommercialInvestorFieldGroups    |-> ZeroLongOrderModifiableCommercialInvestorFieldGroups,
      longOrderNonModifiableCommercialInvestorFieldGroups |-> ZeroLongOrderNonModifiableCommercialInvestorFieldGroups,
      longOrderExtendedClearingAccountGroups              |-> ZeroLongOrderExtendedClearingAccountGroups,
      longOrderStrategyFieldsGroups                       |-> ZeroLongOrderStrategyFieldsGroups,
      longOrderOptionalFieldsDerivativesGroups            |-> ZeroLongOrderOptionalFieldsDerivativesGroups,
      longOrderAdditionalInfosGroups                      |-> ZeroLongOrderAdditionalInfosGroups,
      shortCodesDetailsNonModifiableGroups                |-> ZeroShortCodesDetailsNonModifiableGroups,
      shortCodesDetailsModifiableGroups                   |-> ZeroShortCodesDetailsModifiableGroups ]

(* Long Order Message at zero, then each field in turn at the values it is checked at *)
CheckedLongOrderMessage ==
    { ZeroLongOrderMessage }
        \cup { [ZeroLongOrderMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroLongOrderMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderEventType = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.accountTypeInternal = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.ackPhase = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.ackQualifiers = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.ackType = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.bookInOptional = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.bookOutTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.clientOrderIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.darkExecutionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.executionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.indicativeAuctionPrice = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.indicativeAuctionVolume = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.oeSessionId = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.lpRoleOptional = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.miFidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.oeginFromMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.oegoutTimeToMeOptional = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderPriority = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderPx = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.origClientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.stpid = one] : one \in Sample(2) }
        \cup { [ZeroLongOrderMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroLongOrderMessage EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.displayedQty = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.crossOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.counterpartFirmId = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.executionIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroLongOrderMessage EXCEPT !.executionPhaseOptional = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.lastSharesOptional = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.lastTradedPxOptional = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.leavesQty = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.tradeQualifierOptional = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.killReason = one] : one \in Sample(2) }
        \cup { [ZeroLongOrderMessage EXCEPT !.breachedCollarPrice = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.collarRejType = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.rejectedMessage = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.errorCodeOptional = one] : one \in Sample(2) }
        \cup { [ZeroLongOrderMessage EXCEPT !.stopQueuePriority = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.counterpartyReasonType = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.quoteIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.lisTransactionId = one] : one \in Sample(4) }
        \cup { [ZeroLongOrderMessage EXCEPT !.wholesaleTradeType = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.escbMembership = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderTolerablePrice = one] : one \in Sample(8) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderSweepReason = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.orderQualifiersExtension = one] : one \in Sample(2) }
        \cup { [ZeroLongOrderMessage EXCEPT !.rejectionOrigin = one] : one \in Sample(1) }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderFreeTextSectionGroups = one] : one \in CheckedLongOrderFreeTextSectionGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderOptionalFieldsGroups = one] : one \in CheckedLongOrderOptionalFieldsGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderClearingFieldsGroups = one] : one \in CheckedLongOrderClearingFieldsGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderNonModifiableOptFieldsGroups = one] : one \in CheckedLongOrderNonModifiableOptFieldsGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.nonModifiableShortCodesGroups = one] : one \in CheckedNonModifiableShortCodesGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.modifiableShortCodesGroups = one] : one \in CheckedModifiableShortCodesGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderCommercialFieldsGroups = one] : one \in CheckedLongOrderCommercialFieldsGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderModifiableCommercialInvestorFieldGroups = one] : one \in CheckedLongOrderModifiableCommercialInvestorFieldGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderNonModifiableCommercialInvestorFieldGroups = one] : one \in CheckedLongOrderNonModifiableCommercialInvestorFieldGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderExtendedClearingAccountGroups = one] : one \in CheckedLongOrderExtendedClearingAccountGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderStrategyFieldsGroups = one] : one \in CheckedLongOrderStrategyFieldsGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderOptionalFieldsDerivativesGroups = one] : one \in CheckedLongOrderOptionalFieldsDerivativesGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.longOrderAdditionalInfosGroups = one] : one \in CheckedLongOrderAdditionalInfosGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.shortCodesDetailsNonModifiableGroups = one] : one \in CheckedShortCodesDetailsNonModifiableGroups }
        \cup { [ZeroLongOrderMessage EXCEPT !.shortCodesDetailsModifiableGroups = one] : one \in CheckedShortCodesDetailsModifiableGroups }

(***************************************************************************)
(* Modifiable Short Codes Group: 8 bytes                                   *)
(***************************************************************************)

ModifiableShortCodesGroup2 ==
    [ eventClientIdShortCode  : Sample(4),
      eventExecWFirmShortCode : Sample(4) ]

EncodeModifiableShortCodesGroup2(message) ==
    message.eventClientIdShortCode
        \o message.eventExecWFirmShortCode

DecodeModifiableShortCodesGroup2(bytes) ==
    LET eventClientIdShortCode == ReadBytes(bytes, 4) IN IF ~eventClientIdShortCode.ok THEN Fail ELSE
    LET eventExecWFirmShortCode == ReadBytes(eventClientIdShortCode.rest, 4) IN IF ~eventExecWFirmShortCode.ok THEN Fail ELSE
    Ok([ eventClientIdShortCode  |-> eventClientIdShortCode.value,
         eventExecWFirmShortCode |-> eventExecWFirmShortCode.value ], eventExecWFirmShortCode.rest)

ZeroModifiableShortCodesGroup2 ==
    [ eventClientIdShortCode  |-> [i \in 1 .. 4 |-> 0],
      eventExecWFirmShortCode |-> [i \in 1 .. 4 |-> 0] ]

(* Modifiable Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedModifiableShortCodesGroup2 ==
    { ZeroModifiableShortCodesGroup2 }
        \cup { [ZeroModifiableShortCodesGroup2 EXCEPT !.eventClientIdShortCode = one] : one \in Sample(4) }
        \cup { [ZeroModifiableShortCodesGroup2 EXCEPT !.eventExecWFirmShortCode = one] : one \in Sample(4) }

(* A run of Modifiable Short Codes Group, written one after another *)
RECURSIVE EncodeModifiableShortCodesGroup2List(_)
EncodeModifiableShortCodesGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeModifiableShortCodesGroup2(Head(messages)) \o EncodeModifiableShortCodesGroup2List(Tail(messages))

(* As many Modifiable Short Codes Group as the field that counts them says *)
RECURSIVE ReadModifiableShortCodesGroup2List(_, _)
ReadModifiableShortCodesGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeModifiableShortCodesGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadModifiableShortCodesGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Modifiable Short Codes Group of each kind, for the lists that carry them *)
OneModifiableShortCodesGroup2 == { ZeroModifiableShortCodesGroup2 }

(***************************************************************************)
(* Modifiable Short Codes Groups                                           *)
(***************************************************************************)

ModifiableShortCodesGroups2 ==
    [ blockLengthShort          : Sample(1),
      modifiableShortCodesGroup : SampleLists(OneModifiableShortCodesGroup2) ]

EncodeModifiableShortCodesGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.modifiableShortCodesGroup), 1)
        \o EncodeModifiableShortCodesGroup2List(message.modifiableShortCodesGroup)

DecodeModifiableShortCodesGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET modifiableShortCodesGroup == ReadModifiableShortCodesGroup2List(numInGroup.rest, numInGroup.value) IN IF ~modifiableShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort          |-> blockLengthShort.value,
         modifiableShortCodesGroup |-> modifiableShortCodesGroup.value ], modifiableShortCodesGroup.rest)

ZeroModifiableShortCodesGroups2 ==
    [ blockLengthShort          |-> [i \in 1 .. 1 |-> 0],
      modifiableShortCodesGroup |-> << >> ]

(* Modifiable Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedModifiableShortCodesGroups2 ==
    { ZeroModifiableShortCodesGroups2 }
        \cup { [ZeroModifiableShortCodesGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroModifiableShortCodesGroups2 EXCEPT !.modifiableShortCodesGroup = one] : one \in SampleLists(OneModifiableShortCodesGroup2) }

(***************************************************************************)
(* Short Codes Details Modifiable Group: 3 bytes                           *)
(***************************************************************************)

ShortCodesDetailsModifiableGroup2 ==
    [ eventShortCodeType     : Sample(1),
      shortCodeRole          : Sample(1),
      shortCodeRoleQualifier : Sample(1) ]

EncodeShortCodesDetailsModifiableGroup2(message) ==
    message.eventShortCodeType
        \o message.shortCodeRole
        \o message.shortCodeRoleQualifier

DecodeShortCodesDetailsModifiableGroup2(bytes) ==
    LET eventShortCodeType == ReadBytes(bytes, 1) IN IF ~eventShortCodeType.ok THEN Fail ELSE
    LET shortCodeRole == ReadBytes(eventShortCodeType.rest, 1) IN IF ~shortCodeRole.ok THEN Fail ELSE
    LET shortCodeRoleQualifier == ReadBytes(shortCodeRole.rest, 1) IN IF ~shortCodeRoleQualifier.ok THEN Fail ELSE
    Ok([ eventShortCodeType     |-> eventShortCodeType.value,
         shortCodeRole          |-> shortCodeRole.value,
         shortCodeRoleQualifier |-> shortCodeRoleQualifier.value ], shortCodeRoleQualifier.rest)

ZeroShortCodesDetailsModifiableGroup2 ==
    [ eventShortCodeType     |-> [i \in 1 .. 1 |-> 0],
      shortCodeRole          |-> [i \in 1 .. 1 |-> 0],
      shortCodeRoleQualifier |-> [i \in 1 .. 1 |-> 0] ]

(* Short Codes Details Modifiable Group at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsModifiableGroup2 ==
    { ZeroShortCodesDetailsModifiableGroup2 }
        \cup { [ZeroShortCodesDetailsModifiableGroup2 EXCEPT !.eventShortCodeType = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroup2 EXCEPT !.shortCodeRole = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroup2 EXCEPT !.shortCodeRoleQualifier = one] : one \in Sample(1) }

(* A run of Short Codes Details Modifiable Group, written one after another *)
RECURSIVE EncodeShortCodesDetailsModifiableGroup2List(_)
EncodeShortCodesDetailsModifiableGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortCodesDetailsModifiableGroup2(Head(messages)) \o EncodeShortCodesDetailsModifiableGroup2List(Tail(messages))

(* As many Short Codes Details Modifiable Group as the field that counts them says *)
RECURSIVE ReadShortCodesDetailsModifiableGroup2List(_, _)
ReadShortCodesDetailsModifiableGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortCodesDetailsModifiableGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortCodesDetailsModifiableGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Codes Details Modifiable Group of each kind, for the lists that carry them *)
OneShortCodesDetailsModifiableGroup2 == { ZeroShortCodesDetailsModifiableGroup2 }

(***************************************************************************)
(* Short Codes Details Modifiable Groups                                   *)
(***************************************************************************)

ShortCodesDetailsModifiableGroups2 ==
    [ blockLengthShort                 : Sample(1),
      shortCodesDetailsModifiableGroup : SampleLists(OneShortCodesDetailsModifiableGroup2) ]

EncodeShortCodesDetailsModifiableGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.shortCodesDetailsModifiableGroup), 1)
        \o EncodeShortCodesDetailsModifiableGroup2List(message.shortCodesDetailsModifiableGroup)

DecodeShortCodesDetailsModifiableGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET shortCodesDetailsModifiableGroup == ReadShortCodesDetailsModifiableGroup2List(numInGroup.rest, numInGroup.value) IN IF ~shortCodesDetailsModifiableGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                 |-> blockLengthShort.value,
         shortCodesDetailsModifiableGroup |-> shortCodesDetailsModifiableGroup.value ], shortCodesDetailsModifiableGroup.rest)

ZeroShortCodesDetailsModifiableGroups2 ==
    [ blockLengthShort                 |-> [i \in 1 .. 1 |-> 0],
      shortCodesDetailsModifiableGroup |-> << >> ]

(* Short Codes Details Modifiable Groups at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsModifiableGroups2 ==
    { ZeroShortCodesDetailsModifiableGroups2 }
        \cup { [ZeroShortCodesDetailsModifiableGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroups2 EXCEPT !.shortCodesDetailsModifiableGroup = one] : one \in SampleLists(OneShortCodesDetailsModifiableGroup2) }

(***************************************************************************)
(* Dc Short Order Reject Message                                           *)
(***************************************************************************)

DcShortOrderRejectMessage ==
    [ msgSeqNum                         : Sample(4),
      produceTime                       : Sample(8),
      consumeTime                       : Sample(8),
      orderEventType                    : Sample(1),
      bookIn                            : Sample(8),
      bookOutTime                       : Sample(8),
      clientOrderId                     : Sample(8),
      emm                               : Sample(1),
      eventId                           : Sample(8),
      firmId                            : Sample(8),
      oeginFromMemberOptional           : Sample(8),
      oegoutTimeToMe                    : Sample(8),
      orderId                           : Sample(8),
      symbolIndex                       : Sample(4),
      breachedCollarPrice               : Sample(8),
      collarRejType                     : Sample(1),
      rejectedMessage                   : Sample(1),
      errorCode                         : Sample(2),
      miFidIndicatorsOptional           : Sample(1),
      oeSessionIdOptional               : Sample(8),
      orderSideOptional                 : Sample(1),
      timeInForceOptional               : Sample(1),
      rejectionOrigin                   : Sample(1),
      modifiableShortCodesGroups        : ModifiableShortCodesGroups2,
      shortCodesDetailsModifiableGroups : ShortCodesDetailsModifiableGroups2 ]

EncodeDcShortOrderRejectMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.orderEventType
        \o message.bookIn
        \o message.bookOutTime
        \o message.clientOrderId
        \o message.emm
        \o message.eventId
        \o message.firmId
        \o message.oeginFromMemberOptional
        \o message.oegoutTimeToMe
        \o message.orderId
        \o message.symbolIndex
        \o message.breachedCollarPrice
        \o message.collarRejType
        \o message.rejectedMessage
        \o message.errorCode
        \o message.miFidIndicatorsOptional
        \o message.oeSessionIdOptional
        \o message.orderSideOptional
        \o message.timeInForceOptional
        \o message.rejectionOrigin
        \o EncodeModifiableShortCodesGroups2(message.modifiableShortCodesGroups)
        \o EncodeShortCodesDetailsModifiableGroups2(message.shortCodesDetailsModifiableGroups)

DecodeDcShortOrderRejectMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET orderEventType == ReadBytes(consumeTime.rest, 1) IN IF ~orderEventType.ok THEN Fail ELSE
    LET bookIn == ReadBytes(orderEventType.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(bookOutTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET emm == ReadBytes(clientOrderId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventId == ReadBytes(emm.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET firmId == ReadBytes(eventId.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oeginFromMemberOptional == ReadBytes(firmId.rest, 8) IN IF ~oeginFromMemberOptional.ok THEN Fail ELSE
    LET oegoutTimeToMe == ReadBytes(oeginFromMemberOptional.rest, 8) IN IF ~oegoutTimeToMe.ok THEN Fail ELSE
    LET orderId == ReadBytes(oegoutTimeToMe.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(orderId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET breachedCollarPrice == ReadBytes(symbolIndex.rest, 8) IN IF ~breachedCollarPrice.ok THEN Fail ELSE
    LET collarRejType == ReadBytes(breachedCollarPrice.rest, 1) IN IF ~collarRejType.ok THEN Fail ELSE
    LET rejectedMessage == ReadBytes(collarRejType.rest, 1) IN IF ~rejectedMessage.ok THEN Fail ELSE
    LET errorCode == ReadBytes(rejectedMessage.rest, 2) IN IF ~errorCode.ok THEN Fail ELSE
    LET miFidIndicatorsOptional == ReadBytes(errorCode.rest, 1) IN IF ~miFidIndicatorsOptional.ok THEN Fail ELSE
    LET oeSessionIdOptional == ReadBytes(miFidIndicatorsOptional.rest, 8) IN IF ~oeSessionIdOptional.ok THEN Fail ELSE
    LET orderSideOptional == ReadBytes(oeSessionIdOptional.rest, 1) IN IF ~orderSideOptional.ok THEN Fail ELSE
    LET timeInForceOptional == ReadBytes(orderSideOptional.rest, 1) IN IF ~timeInForceOptional.ok THEN Fail ELSE
    LET rejectionOrigin == ReadBytes(timeInForceOptional.rest, 1) IN IF ~rejectionOrigin.ok THEN Fail ELSE
    LET modifiableShortCodesGroups == DecodeModifiableShortCodesGroups2(rejectionOrigin.rest) IN IF ~modifiableShortCodesGroups.ok THEN Fail ELSE
    LET shortCodesDetailsModifiableGroups == DecodeShortCodesDetailsModifiableGroups2(modifiableShortCodesGroups.rest) IN IF ~shortCodesDetailsModifiableGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                         |-> msgSeqNum.value,
         produceTime                       |-> produceTime.value,
         consumeTime                       |-> consumeTime.value,
         orderEventType                    |-> orderEventType.value,
         bookIn                            |-> bookIn.value,
         bookOutTime                       |-> bookOutTime.value,
         clientOrderId                     |-> clientOrderId.value,
         emm                               |-> emm.value,
         eventId                           |-> eventId.value,
         firmId                            |-> firmId.value,
         oeginFromMemberOptional           |-> oeginFromMemberOptional.value,
         oegoutTimeToMe                    |-> oegoutTimeToMe.value,
         orderId                           |-> orderId.value,
         symbolIndex                       |-> symbolIndex.value,
         breachedCollarPrice               |-> breachedCollarPrice.value,
         collarRejType                     |-> collarRejType.value,
         rejectedMessage                   |-> rejectedMessage.value,
         errorCode                         |-> errorCode.value,
         miFidIndicatorsOptional           |-> miFidIndicatorsOptional.value,
         oeSessionIdOptional               |-> oeSessionIdOptional.value,
         orderSideOptional                 |-> orderSideOptional.value,
         timeInForceOptional               |-> timeInForceOptional.value,
         rejectionOrigin                   |-> rejectionOrigin.value,
         modifiableShortCodesGroups        |-> modifiableShortCodesGroups.value,
         shortCodesDetailsModifiableGroups |-> shortCodesDetailsModifiableGroups.value ], shortCodesDetailsModifiableGroups.rest)

ZeroDcShortOrderRejectMessage ==
    [ msgSeqNum                         |-> [i \in 1 .. 4 |-> 0],
      produceTime                       |-> [i \in 1 .. 8 |-> 0],
      consumeTime                       |-> [i \in 1 .. 8 |-> 0],
      orderEventType                    |-> [i \in 1 .. 1 |-> 0],
      bookIn                            |-> [i \in 1 .. 8 |-> 0],
      bookOutTime                       |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                     |-> [i \in 1 .. 8 |-> 0],
      emm                               |-> [i \in 1 .. 1 |-> 0],
      eventId                           |-> [i \in 1 .. 8 |-> 0],
      firmId                            |-> [i \in 1 .. 8 |-> 0],
      oeginFromMemberOptional           |-> [i \in 1 .. 8 |-> 0],
      oegoutTimeToMe                    |-> [i \in 1 .. 8 |-> 0],
      orderId                           |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                       |-> [i \in 1 .. 4 |-> 0],
      breachedCollarPrice               |-> [i \in 1 .. 8 |-> 0],
      collarRejType                     |-> [i \in 1 .. 1 |-> 0],
      rejectedMessage                   |-> [i \in 1 .. 1 |-> 0],
      errorCode                         |-> [i \in 1 .. 2 |-> 0],
      miFidIndicatorsOptional           |-> [i \in 1 .. 1 |-> 0],
      oeSessionIdOptional               |-> [i \in 1 .. 8 |-> 0],
      orderSideOptional                 |-> [i \in 1 .. 1 |-> 0],
      timeInForceOptional               |-> [i \in 1 .. 1 |-> 0],
      rejectionOrigin                   |-> [i \in 1 .. 1 |-> 0],
      modifiableShortCodesGroups        |-> ZeroModifiableShortCodesGroups2,
      shortCodesDetailsModifiableGroups |-> ZeroShortCodesDetailsModifiableGroups2 ]

(* Dc Short Order Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedDcShortOrderRejectMessage ==
    { ZeroDcShortOrderRejectMessage }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.orderEventType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.oeginFromMemberOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.oegoutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.breachedCollarPrice = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.collarRejType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.rejectedMessage = one] : one \in Sample(1) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.errorCode = one] : one \in Sample(2) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.miFidIndicatorsOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.oeSessionIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.orderSideOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.timeInForceOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.rejectionOrigin = one] : one \in Sample(1) }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.modifiableShortCodesGroups = one] : one \in CheckedModifiableShortCodesGroups2 }
        \cup { [ZeroDcShortOrderRejectMessage EXCEPT !.shortCodesDetailsModifiableGroups = one] : one \in CheckedShortCodesDetailsModifiableGroups2 }

(***************************************************************************)
(* Dc Short Trade Cancellation Message: 77 bytes                           *)
(***************************************************************************)

DcShortTradeCancellationMessage ==
    [ msgSeqNum             : Sample(4),
      produceTime           : Sample(8),
      consumeTime           : Sample(8),
      executionId           : Sample(4),
      emm                   : Sample(1),
      eventId               : Sample(8),
      symbolIndex           : Sample(4),
      bookIn                : Sample(8),
      lastTradedPx          : Sample(8),
      lastShares            : Sample(8),
      tradeUniqueIdentifier : Sample(16) ]

EncodeDcShortTradeCancellationMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.executionId
        \o message.emm
        \o message.eventId
        \o message.symbolIndex
        \o message.bookIn
        \o message.lastTradedPx
        \o message.lastShares
        \o message.tradeUniqueIdentifier

DecodeDcShortTradeCancellationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET executionId == ReadBytes(consumeTime.rest, 4) IN IF ~executionId.ok THEN Fail ELSE
    LET emm == ReadBytes(executionId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventId == ReadBytes(emm.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(eventId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET bookIn == ReadBytes(symbolIndex.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET lastTradedPx == ReadBytes(bookIn.rest, 8) IN IF ~lastTradedPx.ok THEN Fail ELSE
    LET lastShares == ReadBytes(lastTradedPx.rest, 8) IN IF ~lastShares.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(lastShares.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    Ok([ msgSeqNum             |-> msgSeqNum.value,
         produceTime           |-> produceTime.value,
         consumeTime           |-> consumeTime.value,
         executionId           |-> executionId.value,
         emm                   |-> emm.value,
         eventId               |-> eventId.value,
         symbolIndex           |-> symbolIndex.value,
         bookIn                |-> bookIn.value,
         lastTradedPx          |-> lastTradedPx.value,
         lastShares            |-> lastShares.value,
         tradeUniqueIdentifier |-> tradeUniqueIdentifier.value ], tradeUniqueIdentifier.rest)

ZeroDcShortTradeCancellationMessage ==
    [ msgSeqNum             |-> [i \in 1 .. 4 |-> 0],
      produceTime           |-> [i \in 1 .. 8 |-> 0],
      consumeTime           |-> [i \in 1 .. 8 |-> 0],
      executionId           |-> [i \in 1 .. 4 |-> 0],
      emm                   |-> [i \in 1 .. 1 |-> 0],
      eventId               |-> [i \in 1 .. 8 |-> 0],
      symbolIndex           |-> [i \in 1 .. 4 |-> 0],
      bookIn                |-> [i \in 1 .. 8 |-> 0],
      lastTradedPx          |-> [i \in 1 .. 8 |-> 0],
      lastShares            |-> [i \in 1 .. 8 |-> 0],
      tradeUniqueIdentifier |-> [i \in 1 .. 16 |-> 0] ]

(* Dc Short Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedDcShortTradeCancellationMessage ==
    { ZeroDcShortTradeCancellationMessage }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.executionId = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.lastTradedPx = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.lastShares = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeCancellationMessage EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }

(***************************************************************************)
(* Static Collars Rep Group: 9 bytes                                       *)
(***************************************************************************)

StaticCollarsRepGroup ==
    [ updateType : Sample(1),
      price      : Sample(8) ]

EncodeStaticCollarsRepGroup(message) ==
    message.updateType
        \o message.price

DecodeStaticCollarsRepGroup(bytes) ==
    LET updateType == ReadBytes(bytes, 1) IN IF ~updateType.ok THEN Fail ELSE
    LET price == ReadBytes(updateType.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ updateType |-> updateType.value,
         price      |-> price.value ], price.rest)

ZeroStaticCollarsRepGroup ==
    [ updateType |-> [i \in 1 .. 1 |-> 0],
      price      |-> [i \in 1 .. 8 |-> 0] ]

(* Static Collars Rep Group at zero, then each field in turn at the values it is checked at *)
CheckedStaticCollarsRepGroup ==
    { ZeroStaticCollarsRepGroup }
        \cup { [ZeroStaticCollarsRepGroup EXCEPT !.updateType = one] : one \in Sample(1) }
        \cup { [ZeroStaticCollarsRepGroup EXCEPT !.price = one] : one \in Sample(8) }

(* A run of Static Collars Rep Group, written one after another *)
RECURSIVE EncodeStaticCollarsRepGroupList(_)
EncodeStaticCollarsRepGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStaticCollarsRepGroup(Head(messages)) \o EncodeStaticCollarsRepGroupList(Tail(messages))

(* As many Static Collars Rep Group as the field that counts them says *)
RECURSIVE ReadStaticCollarsRepGroupList(_, _)
ReadStaticCollarsRepGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStaticCollarsRepGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStaticCollarsRepGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Static Collars Rep Group of each kind, for the lists that carry them *)
OneStaticCollarsRepGroup == { ZeroStaticCollarsRepGroup }

(***************************************************************************)
(* Static Collars Rep Groups                                               *)
(***************************************************************************)

StaticCollarsRepGroups ==
    [ blockLengthShort      : Sample(1),
      staticCollarsRepGroup : SampleLists(OneStaticCollarsRepGroup) ]

EncodeStaticCollarsRepGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.staticCollarsRepGroup), 1)
        \o EncodeStaticCollarsRepGroupList(message.staticCollarsRepGroup)

DecodeStaticCollarsRepGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET staticCollarsRepGroup == ReadStaticCollarsRepGroupList(numInGroup.rest, numInGroup.value) IN IF ~staticCollarsRepGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort      |-> blockLengthShort.value,
         staticCollarsRepGroup |-> staticCollarsRepGroup.value ], staticCollarsRepGroup.rest)

ZeroStaticCollarsRepGroups ==
    [ blockLengthShort      |-> [i \in 1 .. 1 |-> 0],
      staticCollarsRepGroup |-> << >> ]

(* Static Collars Rep Groups at zero, then each field in turn at the values it is checked at *)
CheckedStaticCollarsRepGroups ==
    { ZeroStaticCollarsRepGroups }
        \cup { [ZeroStaticCollarsRepGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroStaticCollarsRepGroups EXCEPT !.staticCollarsRepGroup = one] : one \in SampleLists(OneStaticCollarsRepGroup) }

(***************************************************************************)
(* Dc Static Collars Message                                               *)
(***************************************************************************)

DcStaticCollarsMessage ==
    [ msgSeqNum              : Sample(4),
      produceTime            : Sample(8),
      consumeTime            : Sample(8),
      symbolIndex            : Sample(4),
      emm                    : Sample(1),
      staticCollarsRepGroups : StaticCollarsRepGroups ]

EncodeDcStaticCollarsMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.symbolIndex
        \o message.emm
        \o EncodeStaticCollarsRepGroups(message.staticCollarsRepGroups)

DecodeDcStaticCollarsMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(consumeTime.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET staticCollarsRepGroups == DecodeStaticCollarsRepGroups(emm.rest) IN IF ~staticCollarsRepGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         produceTime            |-> produceTime.value,
         consumeTime            |-> consumeTime.value,
         symbolIndex            |-> symbolIndex.value,
         emm                    |-> emm.value,
         staticCollarsRepGroups |-> staticCollarsRepGroups.value ], staticCollarsRepGroups.rest)

ZeroDcStaticCollarsMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      produceTime            |-> [i \in 1 .. 8 |-> 0],
      consumeTime            |-> [i \in 1 .. 8 |-> 0],
      symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      emm                    |-> [i \in 1 .. 1 |-> 0],
      staticCollarsRepGroups |-> ZeroStaticCollarsRepGroups ]

(* Dc Static Collars Message at zero, then each field in turn at the values it is checked at *)
CheckedDcStaticCollarsMessage ==
    { ZeroDcStaticCollarsMessage }
        \cup { [ZeroDcStaticCollarsMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcStaticCollarsMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcStaticCollarsMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcStaticCollarsMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcStaticCollarsMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcStaticCollarsMessage EXCEPT !.staticCollarsRepGroups = one] : one \in CheckedStaticCollarsRepGroups }

(***************************************************************************)
(* Short Codes Details Non Modifiable Group: 3 bytes                       *)
(***************************************************************************)

ShortCodesDetailsNonModifiableGroup2 ==
    [ originalShortCodeType  : Sample(1),
      shortCodeRole          : Sample(1),
      shortCodeRoleQualifier : Sample(1) ]

EncodeShortCodesDetailsNonModifiableGroup2(message) ==
    message.originalShortCodeType
        \o message.shortCodeRole
        \o message.shortCodeRoleQualifier

DecodeShortCodesDetailsNonModifiableGroup2(bytes) ==
    LET originalShortCodeType == ReadBytes(bytes, 1) IN IF ~originalShortCodeType.ok THEN Fail ELSE
    LET shortCodeRole == ReadBytes(originalShortCodeType.rest, 1) IN IF ~shortCodeRole.ok THEN Fail ELSE
    LET shortCodeRoleQualifier == ReadBytes(shortCodeRole.rest, 1) IN IF ~shortCodeRoleQualifier.ok THEN Fail ELSE
    Ok([ originalShortCodeType  |-> originalShortCodeType.value,
         shortCodeRole          |-> shortCodeRole.value,
         shortCodeRoleQualifier |-> shortCodeRoleQualifier.value ], shortCodeRoleQualifier.rest)

ZeroShortCodesDetailsNonModifiableGroup2 ==
    [ originalShortCodeType  |-> [i \in 1 .. 1 |-> 0],
      shortCodeRole          |-> [i \in 1 .. 1 |-> 0],
      shortCodeRoleQualifier |-> [i \in 1 .. 1 |-> 0] ]

(* Short Codes Details Non Modifiable Group at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsNonModifiableGroup2 ==
    { ZeroShortCodesDetailsNonModifiableGroup2 }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup2 EXCEPT !.originalShortCodeType = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup2 EXCEPT !.shortCodeRole = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup2 EXCEPT !.shortCodeRoleQualifier = one] : one \in Sample(1) }

(* A run of Short Codes Details Non Modifiable Group, written one after another *)
RECURSIVE EncodeShortCodesDetailsNonModifiableGroup2List(_)
EncodeShortCodesDetailsNonModifiableGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortCodesDetailsNonModifiableGroup2(Head(messages)) \o EncodeShortCodesDetailsNonModifiableGroup2List(Tail(messages))

(* As many Short Codes Details Non Modifiable Group as the field that counts them says *)
RECURSIVE ReadShortCodesDetailsNonModifiableGroup2List(_, _)
ReadShortCodesDetailsNonModifiableGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortCodesDetailsNonModifiableGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortCodesDetailsNonModifiableGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Codes Details Non Modifiable Group of each kind, for the lists that carry them *)
OneShortCodesDetailsNonModifiableGroup2 == { ZeroShortCodesDetailsNonModifiableGroup2 }

(***************************************************************************)
(* Short Codes Details Non Modifiable Groups                               *)
(***************************************************************************)

ShortCodesDetailsNonModifiableGroups2 ==
    [ blockLengthShort                    : Sample(1),
      shortCodesDetailsNonModifiableGroup : SampleLists(OneShortCodesDetailsNonModifiableGroup2) ]

EncodeShortCodesDetailsNonModifiableGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.shortCodesDetailsNonModifiableGroup), 1)
        \o EncodeShortCodesDetailsNonModifiableGroup2List(message.shortCodesDetailsNonModifiableGroup)

DecodeShortCodesDetailsNonModifiableGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET shortCodesDetailsNonModifiableGroup == ReadShortCodesDetailsNonModifiableGroup2List(numInGroup.rest, numInGroup.value) IN IF ~shortCodesDetailsNonModifiableGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                    |-> blockLengthShort.value,
         shortCodesDetailsNonModifiableGroup |-> shortCodesDetailsNonModifiableGroup.value ], shortCodesDetailsNonModifiableGroup.rest)

ZeroShortCodesDetailsNonModifiableGroups2 ==
    [ blockLengthShort                    |-> [i \in 1 .. 1 |-> 0],
      shortCodesDetailsNonModifiableGroup |-> << >> ]

(* Short Codes Details Non Modifiable Groups at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsNonModifiableGroups2 ==
    { ZeroShortCodesDetailsNonModifiableGroups2 }
        \cup { [ZeroShortCodesDetailsNonModifiableGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroups2 EXCEPT !.shortCodesDetailsNonModifiableGroup = one] : one \in SampleLists(OneShortCodesDetailsNonModifiableGroup2) }

(***************************************************************************)
(* Short Codes Details Modifiable Group: 3 bytes                           *)
(***************************************************************************)

ShortCodesDetailsModifiableGroup3 ==
    [ eventShortCodeType     : Sample(1),
      shortCodeRole          : Sample(1),
      shortCodeRoleQualifier : Sample(1) ]

EncodeShortCodesDetailsModifiableGroup3(message) ==
    message.eventShortCodeType
        \o message.shortCodeRole
        \o message.shortCodeRoleQualifier

DecodeShortCodesDetailsModifiableGroup3(bytes) ==
    LET eventShortCodeType == ReadBytes(bytes, 1) IN IF ~eventShortCodeType.ok THEN Fail ELSE
    LET shortCodeRole == ReadBytes(eventShortCodeType.rest, 1) IN IF ~shortCodeRole.ok THEN Fail ELSE
    LET shortCodeRoleQualifier == ReadBytes(shortCodeRole.rest, 1) IN IF ~shortCodeRoleQualifier.ok THEN Fail ELSE
    Ok([ eventShortCodeType     |-> eventShortCodeType.value,
         shortCodeRole          |-> shortCodeRole.value,
         shortCodeRoleQualifier |-> shortCodeRoleQualifier.value ], shortCodeRoleQualifier.rest)

ZeroShortCodesDetailsModifiableGroup3 ==
    [ eventShortCodeType     |-> [i \in 1 .. 1 |-> 0],
      shortCodeRole          |-> [i \in 1 .. 1 |-> 0],
      shortCodeRoleQualifier |-> [i \in 1 .. 1 |-> 0] ]

(* Short Codes Details Modifiable Group at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsModifiableGroup3 ==
    { ZeroShortCodesDetailsModifiableGroup3 }
        \cup { [ZeroShortCodesDetailsModifiableGroup3 EXCEPT !.eventShortCodeType = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroup3 EXCEPT !.shortCodeRole = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroup3 EXCEPT !.shortCodeRoleQualifier = one] : one \in Sample(1) }

(* A run of Short Codes Details Modifiable Group, written one after another *)
RECURSIVE EncodeShortCodesDetailsModifiableGroup3List(_)
EncodeShortCodesDetailsModifiableGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortCodesDetailsModifiableGroup3(Head(messages)) \o EncodeShortCodesDetailsModifiableGroup3List(Tail(messages))

(* As many Short Codes Details Modifiable Group as the field that counts them says *)
RECURSIVE ReadShortCodesDetailsModifiableGroup3List(_, _)
ReadShortCodesDetailsModifiableGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortCodesDetailsModifiableGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortCodesDetailsModifiableGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Codes Details Modifiable Group of each kind, for the lists that carry them *)
OneShortCodesDetailsModifiableGroup3 == { ZeroShortCodesDetailsModifiableGroup3 }

(***************************************************************************)
(* Short Codes Details Modifiable Groups                                   *)
(***************************************************************************)

ShortCodesDetailsModifiableGroups3 ==
    [ blockLengthShort                 : Sample(1),
      shortCodesDetailsModifiableGroup : SampleLists(OneShortCodesDetailsModifiableGroup3) ]

EncodeShortCodesDetailsModifiableGroups3(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.shortCodesDetailsModifiableGroup), 1)
        \o EncodeShortCodesDetailsModifiableGroup3List(message.shortCodesDetailsModifiableGroup)

DecodeShortCodesDetailsModifiableGroups3(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET shortCodesDetailsModifiableGroup == ReadShortCodesDetailsModifiableGroup3List(numInGroup.rest, numInGroup.value) IN IF ~shortCodesDetailsModifiableGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                 |-> blockLengthShort.value,
         shortCodesDetailsModifiableGroup |-> shortCodesDetailsModifiableGroup.value ], shortCodesDetailsModifiableGroup.rest)

ZeroShortCodesDetailsModifiableGroups3 ==
    [ blockLengthShort                 |-> [i \in 1 .. 1 |-> 0],
      shortCodesDetailsModifiableGroup |-> << >> ]

(* Short Codes Details Modifiable Groups at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsModifiableGroups3 ==
    { ZeroShortCodesDetailsModifiableGroups3 }
        \cup { [ZeroShortCodesDetailsModifiableGroups3 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsModifiableGroups3 EXCEPT !.shortCodesDetailsModifiableGroup = one] : one \in SampleLists(OneShortCodesDetailsModifiableGroup3) }

(***************************************************************************)
(* Trade Bust Notification Message                                         *)
(***************************************************************************)

TradeBustNotificationMessage ==
    [ msgSeqNum                            : Sample(4),
      produceTime                          : Sample(8),
      consumeTime                          : Sample(8),
      firmId                               : Sample(8),
      oeSessionId                          : Sample(8),
      orderSide                            : Sample(1),
      bookOutTime                          : Sample(8),
      bookInTime                           : Sample(8),
      symbolIndex                          : Sample(4),
      emm                                  : Sample(1),
      executionId                          : Sample(4),
      lastShares                           : Sample(8),
      lastTradedPx                         : Sample(8),
      orderId                              : Sample(8),
      miFidIndicators                      : Sample(1),
      clearingFirmId                       : Sample(8),
      tradingCapacity                      : Sample(1),
      oeginFromMember                      : Sample(8),
      executionPhase                       : Sample(1),
      tradeQualifier                       : Sample(1),
      counterpartFirmId                    : Sample(8),
      orderType                            : Sample(1),
      timeInForceOptional                  : Sample(1),
      clearingInstructionOptional          : Sample(2),
      technicalOrigin                      : Sample(1),
      freeText                             : Sample(18),
      accountNumber                        : Sample(12),
      accountType                          : Sample(1),
      lpRoleOptional                       : Sample(1),
      openClose                            : Sample(2),
      originalInvestDecisWFirmShortCode    : Sample(4),
      originalNonExecBrokerShortCode       : Sample(4),
      eventClientIdShortCode               : Sample(4),
      eventExecWFirmShortCode              : Sample(4),
      originalClientIdShortCode            : Sample(4),
      originalExecWFirmShortCode           : Sample(4),
      clearingAccount                      : Sample(16),
      lisTransactionId                     : Sample(4),
      parentExecId                         : Sample(4),
      parentSymbolIndex                    : Sample(4),
      tradeUniqueIdentifier                : Sample(16),
      parentTradeUniqueIdentifier          : Sample(16),
      shortCodesDetailsNonModifiableGroups : ShortCodesDetailsNonModifiableGroups2,
      shortCodesDetailsModifiableGroups    : ShortCodesDetailsModifiableGroups3 ]

EncodeTradeBustNotificationMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.firmId
        \o message.oeSessionId
        \o message.orderSide
        \o message.bookOutTime
        \o message.bookInTime
        \o message.symbolIndex
        \o message.emm
        \o message.executionId
        \o message.lastShares
        \o message.lastTradedPx
        \o message.orderId
        \o message.miFidIndicators
        \o message.clearingFirmId
        \o message.tradingCapacity
        \o message.oeginFromMember
        \o message.executionPhase
        \o message.tradeQualifier
        \o message.counterpartFirmId
        \o message.orderType
        \o message.timeInForceOptional
        \o message.clearingInstructionOptional
        \o message.technicalOrigin
        \o message.freeText
        \o message.accountNumber
        \o message.accountType
        \o message.lpRoleOptional
        \o message.openClose
        \o message.originalInvestDecisWFirmShortCode
        \o message.originalNonExecBrokerShortCode
        \o message.eventClientIdShortCode
        \o message.eventExecWFirmShortCode
        \o message.originalClientIdShortCode
        \o message.originalExecWFirmShortCode
        \o message.clearingAccount
        \o message.lisTransactionId
        \o message.parentExecId
        \o message.parentSymbolIndex
        \o message.tradeUniqueIdentifier
        \o message.parentTradeUniqueIdentifier
        \o EncodeShortCodesDetailsNonModifiableGroups2(message.shortCodesDetailsNonModifiableGroups)
        \o EncodeShortCodesDetailsModifiableGroups3(message.shortCodesDetailsModifiableGroups)

DecodeTradeBustNotificationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET firmId == ReadBytes(consumeTime.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oeSessionId == ReadBytes(firmId.rest, 8) IN IF ~oeSessionId.ok THEN Fail ELSE
    LET orderSide == ReadBytes(oeSessionId.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(orderSide.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET bookInTime == ReadBytes(bookOutTime.rest, 8) IN IF ~bookInTime.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(bookInTime.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET executionId == ReadBytes(emm.rest, 4) IN IF ~executionId.ok THEN Fail ELSE
    LET lastShares == ReadBytes(executionId.rest, 8) IN IF ~lastShares.ok THEN Fail ELSE
    LET lastTradedPx == ReadBytes(lastShares.rest, 8) IN IF ~lastTradedPx.ok THEN Fail ELSE
    LET orderId == ReadBytes(lastTradedPx.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET miFidIndicators == ReadBytes(orderId.rest, 1) IN IF ~miFidIndicators.ok THEN Fail ELSE
    LET clearingFirmId == ReadBytes(miFidIndicators.rest, 8) IN IF ~clearingFirmId.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(clearingFirmId.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET oeginFromMember == ReadBytes(tradingCapacity.rest, 8) IN IF ~oeginFromMember.ok THEN Fail ELSE
    LET executionPhase == ReadBytes(oeginFromMember.rest, 1) IN IF ~executionPhase.ok THEN Fail ELSE
    LET tradeQualifier == ReadBytes(executionPhase.rest, 1) IN IF ~tradeQualifier.ok THEN Fail ELSE
    LET counterpartFirmId == ReadBytes(tradeQualifier.rest, 8) IN IF ~counterpartFirmId.ok THEN Fail ELSE
    LET orderType == ReadBytes(counterpartFirmId.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForceOptional == ReadBytes(orderType.rest, 1) IN IF ~timeInForceOptional.ok THEN Fail ELSE
    LET clearingInstructionOptional == ReadBytes(timeInForceOptional.rest, 2) IN IF ~clearingInstructionOptional.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(clearingInstructionOptional.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET freeText == ReadBytes(technicalOrigin.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(freeText.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET accountType == ReadBytes(accountNumber.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET lpRoleOptional == ReadBytes(accountType.rest, 1) IN IF ~lpRoleOptional.ok THEN Fail ELSE
    LET openClose == ReadBytes(lpRoleOptional.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET originalInvestDecisWFirmShortCode == ReadBytes(openClose.rest, 4) IN IF ~originalInvestDecisWFirmShortCode.ok THEN Fail ELSE
    LET originalNonExecBrokerShortCode == ReadBytes(originalInvestDecisWFirmShortCode.rest, 4) IN IF ~originalNonExecBrokerShortCode.ok THEN Fail ELSE
    LET eventClientIdShortCode == ReadBytes(originalNonExecBrokerShortCode.rest, 4) IN IF ~eventClientIdShortCode.ok THEN Fail ELSE
    LET eventExecWFirmShortCode == ReadBytes(eventClientIdShortCode.rest, 4) IN IF ~eventExecWFirmShortCode.ok THEN Fail ELSE
    LET originalClientIdShortCode == ReadBytes(eventExecWFirmShortCode.rest, 4) IN IF ~originalClientIdShortCode.ok THEN Fail ELSE
    LET originalExecWFirmShortCode == ReadBytes(originalClientIdShortCode.rest, 4) IN IF ~originalExecWFirmShortCode.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(originalExecWFirmShortCode.rest, 16) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET lisTransactionId == ReadBytes(clearingAccount.rest, 4) IN IF ~lisTransactionId.ok THEN Fail ELSE
    LET parentExecId == ReadBytes(lisTransactionId.rest, 4) IN IF ~parentExecId.ok THEN Fail ELSE
    LET parentSymbolIndex == ReadBytes(parentExecId.rest, 4) IN IF ~parentSymbolIndex.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(parentSymbolIndex.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    LET parentTradeUniqueIdentifier == ReadBytes(tradeUniqueIdentifier.rest, 16) IN IF ~parentTradeUniqueIdentifier.ok THEN Fail ELSE
    LET shortCodesDetailsNonModifiableGroups == DecodeShortCodesDetailsNonModifiableGroups2(parentTradeUniqueIdentifier.rest) IN IF ~shortCodesDetailsNonModifiableGroups.ok THEN Fail ELSE
    LET shortCodesDetailsModifiableGroups == DecodeShortCodesDetailsModifiableGroups3(shortCodesDetailsNonModifiableGroups.rest) IN IF ~shortCodesDetailsModifiableGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                            |-> msgSeqNum.value,
         produceTime                          |-> produceTime.value,
         consumeTime                          |-> consumeTime.value,
         firmId                               |-> firmId.value,
         oeSessionId                          |-> oeSessionId.value,
         orderSide                            |-> orderSide.value,
         bookOutTime                          |-> bookOutTime.value,
         bookInTime                           |-> bookInTime.value,
         symbolIndex                          |-> symbolIndex.value,
         emm                                  |-> emm.value,
         executionId                          |-> executionId.value,
         lastShares                           |-> lastShares.value,
         lastTradedPx                         |-> lastTradedPx.value,
         orderId                              |-> orderId.value,
         miFidIndicators                      |-> miFidIndicators.value,
         clearingFirmId                       |-> clearingFirmId.value,
         tradingCapacity                      |-> tradingCapacity.value,
         oeginFromMember                      |-> oeginFromMember.value,
         executionPhase                       |-> executionPhase.value,
         tradeQualifier                       |-> tradeQualifier.value,
         counterpartFirmId                    |-> counterpartFirmId.value,
         orderType                            |-> orderType.value,
         timeInForceOptional                  |-> timeInForceOptional.value,
         clearingInstructionOptional          |-> clearingInstructionOptional.value,
         technicalOrigin                      |-> technicalOrigin.value,
         freeText                             |-> freeText.value,
         accountNumber                        |-> accountNumber.value,
         accountType                          |-> accountType.value,
         lpRoleOptional                       |-> lpRoleOptional.value,
         openClose                            |-> openClose.value,
         originalInvestDecisWFirmShortCode    |-> originalInvestDecisWFirmShortCode.value,
         originalNonExecBrokerShortCode       |-> originalNonExecBrokerShortCode.value,
         eventClientIdShortCode               |-> eventClientIdShortCode.value,
         eventExecWFirmShortCode              |-> eventExecWFirmShortCode.value,
         originalClientIdShortCode            |-> originalClientIdShortCode.value,
         originalExecWFirmShortCode           |-> originalExecWFirmShortCode.value,
         clearingAccount                      |-> clearingAccount.value,
         lisTransactionId                     |-> lisTransactionId.value,
         parentExecId                         |-> parentExecId.value,
         parentSymbolIndex                    |-> parentSymbolIndex.value,
         tradeUniqueIdentifier                |-> tradeUniqueIdentifier.value,
         parentTradeUniqueIdentifier          |-> parentTradeUniqueIdentifier.value,
         shortCodesDetailsNonModifiableGroups |-> shortCodesDetailsNonModifiableGroups.value,
         shortCodesDetailsModifiableGroups    |-> shortCodesDetailsModifiableGroups.value ], shortCodesDetailsModifiableGroups.rest)

ZeroTradeBustNotificationMessage ==
    [ msgSeqNum                            |-> [i \in 1 .. 4 |-> 0],
      produceTime                          |-> [i \in 1 .. 8 |-> 0],
      consumeTime                          |-> [i \in 1 .. 8 |-> 0],
      firmId                               |-> [i \in 1 .. 8 |-> 0],
      oeSessionId                          |-> [i \in 1 .. 8 |-> 0],
      orderSide                            |-> [i \in 1 .. 1 |-> 0],
      bookOutTime                          |-> [i \in 1 .. 8 |-> 0],
      bookInTime                           |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                          |-> [i \in 1 .. 4 |-> 0],
      emm                                  |-> [i \in 1 .. 1 |-> 0],
      executionId                          |-> [i \in 1 .. 4 |-> 0],
      lastShares                           |-> [i \in 1 .. 8 |-> 0],
      lastTradedPx                         |-> [i \in 1 .. 8 |-> 0],
      orderId                              |-> [i \in 1 .. 8 |-> 0],
      miFidIndicators                      |-> [i \in 1 .. 1 |-> 0],
      clearingFirmId                       |-> [i \in 1 .. 8 |-> 0],
      tradingCapacity                      |-> [i \in 1 .. 1 |-> 0],
      oeginFromMember                      |-> [i \in 1 .. 8 |-> 0],
      executionPhase                       |-> [i \in 1 .. 1 |-> 0],
      tradeQualifier                       |-> [i \in 1 .. 1 |-> 0],
      counterpartFirmId                    |-> [i \in 1 .. 8 |-> 0],
      orderType                            |-> [i \in 1 .. 1 |-> 0],
      timeInForceOptional                  |-> [i \in 1 .. 1 |-> 0],
      clearingInstructionOptional          |-> [i \in 1 .. 2 |-> 0],
      technicalOrigin                      |-> [i \in 1 .. 1 |-> 0],
      freeText                             |-> [i \in 1 .. 18 |-> 0],
      accountNumber                        |-> [i \in 1 .. 12 |-> 0],
      accountType                          |-> [i \in 1 .. 1 |-> 0],
      lpRoleOptional                       |-> [i \in 1 .. 1 |-> 0],
      openClose                            |-> [i \in 1 .. 2 |-> 0],
      originalInvestDecisWFirmShortCode    |-> [i \in 1 .. 4 |-> 0],
      originalNonExecBrokerShortCode       |-> [i \in 1 .. 4 |-> 0],
      eventClientIdShortCode               |-> [i \in 1 .. 4 |-> 0],
      eventExecWFirmShortCode              |-> [i \in 1 .. 4 |-> 0],
      originalClientIdShortCode            |-> [i \in 1 .. 4 |-> 0],
      originalExecWFirmShortCode           |-> [i \in 1 .. 4 |-> 0],
      clearingAccount                      |-> [i \in 1 .. 16 |-> 0],
      lisTransactionId                     |-> [i \in 1 .. 4 |-> 0],
      parentExecId                         |-> [i \in 1 .. 4 |-> 0],
      parentSymbolIndex                    |-> [i \in 1 .. 4 |-> 0],
      tradeUniqueIdentifier                |-> [i \in 1 .. 16 |-> 0],
      parentTradeUniqueIdentifier          |-> [i \in 1 .. 16 |-> 0],
      shortCodesDetailsNonModifiableGroups |-> ZeroShortCodesDetailsNonModifiableGroups2,
      shortCodesDetailsModifiableGroups    |-> ZeroShortCodesDetailsModifiableGroups3 ]

(* Trade Bust Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeBustNotificationMessage ==
    { ZeroTradeBustNotificationMessage }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.oeSessionId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.bookInTime = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.executionId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.lastShares = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.lastTradedPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.miFidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.clearingFirmId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.oeginFromMember = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.executionPhase = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.tradeQualifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.counterpartFirmId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.timeInForceOptional = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.clearingInstructionOptional = one] : one \in Sample(2) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.lpRoleOptional = one] : one \in Sample(1) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.originalInvestDecisWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.originalNonExecBrokerShortCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.eventClientIdShortCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.eventExecWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.originalClientIdShortCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.originalExecWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.clearingAccount = one] : one \in Sample(16) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.lisTransactionId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.parentExecId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.parentSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.parentTradeUniqueIdentifier = one] : one \in Sample(16) }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.shortCodesDetailsNonModifiableGroups = one] : one \in CheckedShortCodesDetailsNonModifiableGroups2 }
        \cup { [ZeroTradeBustNotificationMessage EXCEPT !.shortCodesDetailsModifiableGroups = one] : one \in CheckedShortCodesDetailsModifiableGroups3 }

(***************************************************************************)
(* Bid Quote Rep Group: 68 bytes                                           *)
(***************************************************************************)

BidQuoteRepGroup ==
    [ bidSize           : Sample(8),
      bidPx             : Sample(8),
      bidQuotePriority  : Sample(8),
      bidOrderId        : Sample(8),
      buyRevisionFlag   : Sample(1),
      bidErrorCode      : Sample(2),
      bidOeSessionId    : Sample(8),
      rfeAnswerOptional : Sample(1),
      bidLeavesQuantity : Sample(8),
      bidPreviousSize   : Sample(8),
      bidPreviousPx     : Sample(8) ]

EncodeBidQuoteRepGroup(message) ==
    message.bidSize
        \o message.bidPx
        \o message.bidQuotePriority
        \o message.bidOrderId
        \o message.buyRevisionFlag
        \o message.bidErrorCode
        \o message.bidOeSessionId
        \o message.rfeAnswerOptional
        \o message.bidLeavesQuantity
        \o message.bidPreviousSize
        \o message.bidPreviousPx

DecodeBidQuoteRepGroup(bytes) ==
    LET bidSize == ReadBytes(bytes, 8) IN IF ~bidSize.ok THEN Fail ELSE
    LET bidPx == ReadBytes(bidSize.rest, 8) IN IF ~bidPx.ok THEN Fail ELSE
    LET bidQuotePriority == ReadBytes(bidPx.rest, 8) IN IF ~bidQuotePriority.ok THEN Fail ELSE
    LET bidOrderId == ReadBytes(bidQuotePriority.rest, 8) IN IF ~bidOrderId.ok THEN Fail ELSE
    LET buyRevisionFlag == ReadBytes(bidOrderId.rest, 1) IN IF ~buyRevisionFlag.ok THEN Fail ELSE
    LET bidErrorCode == ReadBytes(buyRevisionFlag.rest, 2) IN IF ~bidErrorCode.ok THEN Fail ELSE
    LET bidOeSessionId == ReadBytes(bidErrorCode.rest, 8) IN IF ~bidOeSessionId.ok THEN Fail ELSE
    LET rfeAnswerOptional == ReadBytes(bidOeSessionId.rest, 1) IN IF ~rfeAnswerOptional.ok THEN Fail ELSE
    LET bidLeavesQuantity == ReadBytes(rfeAnswerOptional.rest, 8) IN IF ~bidLeavesQuantity.ok THEN Fail ELSE
    LET bidPreviousSize == ReadBytes(bidLeavesQuantity.rest, 8) IN IF ~bidPreviousSize.ok THEN Fail ELSE
    LET bidPreviousPx == ReadBytes(bidPreviousSize.rest, 8) IN IF ~bidPreviousPx.ok THEN Fail ELSE
    Ok([ bidSize           |-> bidSize.value,
         bidPx             |-> bidPx.value,
         bidQuotePriority  |-> bidQuotePriority.value,
         bidOrderId        |-> bidOrderId.value,
         buyRevisionFlag   |-> buyRevisionFlag.value,
         bidErrorCode      |-> bidErrorCode.value,
         bidOeSessionId    |-> bidOeSessionId.value,
         rfeAnswerOptional |-> rfeAnswerOptional.value,
         bidLeavesQuantity |-> bidLeavesQuantity.value,
         bidPreviousSize   |-> bidPreviousSize.value,
         bidPreviousPx     |-> bidPreviousPx.value ], bidPreviousPx.rest)

ZeroBidQuoteRepGroup ==
    [ bidSize           |-> [i \in 1 .. 8 |-> 0],
      bidPx             |-> [i \in 1 .. 8 |-> 0],
      bidQuotePriority  |-> [i \in 1 .. 8 |-> 0],
      bidOrderId        |-> [i \in 1 .. 8 |-> 0],
      buyRevisionFlag   |-> [i \in 1 .. 1 |-> 0],
      bidErrorCode      |-> [i \in 1 .. 2 |-> 0],
      bidOeSessionId    |-> [i \in 1 .. 8 |-> 0],
      rfeAnswerOptional |-> [i \in 1 .. 1 |-> 0],
      bidLeavesQuantity |-> [i \in 1 .. 8 |-> 0],
      bidPreviousSize   |-> [i \in 1 .. 8 |-> 0],
      bidPreviousPx     |-> [i \in 1 .. 8 |-> 0] ]

(* Bid Quote Rep Group at zero, then each field in turn at the values it is checked at *)
CheckedBidQuoteRepGroup ==
    { ZeroBidQuoteRepGroup }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidSize = one] : one \in Sample(8) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidPx = one] : one \in Sample(8) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidQuotePriority = one] : one \in Sample(8) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidOrderId = one] : one \in Sample(8) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.buyRevisionFlag = one] : one \in Sample(1) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidErrorCode = one] : one \in Sample(2) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidOeSessionId = one] : one \in Sample(8) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.rfeAnswerOptional = one] : one \in Sample(1) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidLeavesQuantity = one] : one \in Sample(8) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidPreviousSize = one] : one \in Sample(8) }
        \cup { [ZeroBidQuoteRepGroup EXCEPT !.bidPreviousPx = one] : one \in Sample(8) }

(* A run of Bid Quote Rep Group, written one after another *)
RECURSIVE EncodeBidQuoteRepGroupList(_)
EncodeBidQuoteRepGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBidQuoteRepGroup(Head(messages)) \o EncodeBidQuoteRepGroupList(Tail(messages))

(* As many Bid Quote Rep Group as the field that counts them says *)
RECURSIVE ReadBidQuoteRepGroupList(_, _)
ReadBidQuoteRepGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBidQuoteRepGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBidQuoteRepGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bid Quote Rep Group of each kind, for the lists that carry them *)
OneBidQuoteRepGroup == { ZeroBidQuoteRepGroup }

(***************************************************************************)
(* Bid Quote Rep Groups                                                    *)
(***************************************************************************)

BidQuoteRepGroups ==
    [ blockLengthShort : Sample(1),
      bidQuoteRepGroup : SampleLists(OneBidQuoteRepGroup) ]

EncodeBidQuoteRepGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.bidQuoteRepGroup), 1)
        \o EncodeBidQuoteRepGroupList(message.bidQuoteRepGroup)

DecodeBidQuoteRepGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET bidQuoteRepGroup == ReadBidQuoteRepGroupList(numInGroup.rest, numInGroup.value) IN IF ~bidQuoteRepGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort |-> blockLengthShort.value,
         bidQuoteRepGroup |-> bidQuoteRepGroup.value ], bidQuoteRepGroup.rest)

ZeroBidQuoteRepGroups ==
    [ blockLengthShort |-> [i \in 1 .. 1 |-> 0],
      bidQuoteRepGroup |-> << >> ]

(* Bid Quote Rep Groups at zero, then each field in turn at the values it is checked at *)
CheckedBidQuoteRepGroups ==
    { ZeroBidQuoteRepGroups }
        \cup { [ZeroBidQuoteRepGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroBidQuoteRepGroups EXCEPT !.bidQuoteRepGroup = one] : one \in SampleLists(OneBidQuoteRepGroup) }

(***************************************************************************)
(* Offer Quote Rep Group: 68 bytes                                         *)
(***************************************************************************)

OfferQuoteRepGroup ==
    [ offerSize           : Sample(8),
      offerPx             : Sample(8),
      offerQuotePriority  : Sample(8),
      offerOrderId        : Sample(8),
      sellRevisionFlag    : Sample(1),
      offerErrorCode      : Sample(2),
      offerOeSessionId    : Sample(8),
      rfeAnswerOptional   : Sample(1),
      offerLeavesQuantity : Sample(8),
      offerPreviousSize   : Sample(8),
      offerPreviousPx     : Sample(8) ]

EncodeOfferQuoteRepGroup(message) ==
    message.offerSize
        \o message.offerPx
        \o message.offerQuotePriority
        \o message.offerOrderId
        \o message.sellRevisionFlag
        \o message.offerErrorCode
        \o message.offerOeSessionId
        \o message.rfeAnswerOptional
        \o message.offerLeavesQuantity
        \o message.offerPreviousSize
        \o message.offerPreviousPx

DecodeOfferQuoteRepGroup(bytes) ==
    LET offerSize == ReadBytes(bytes, 8) IN IF ~offerSize.ok THEN Fail ELSE
    LET offerPx == ReadBytes(offerSize.rest, 8) IN IF ~offerPx.ok THEN Fail ELSE
    LET offerQuotePriority == ReadBytes(offerPx.rest, 8) IN IF ~offerQuotePriority.ok THEN Fail ELSE
    LET offerOrderId == ReadBytes(offerQuotePriority.rest, 8) IN IF ~offerOrderId.ok THEN Fail ELSE
    LET sellRevisionFlag == ReadBytes(offerOrderId.rest, 1) IN IF ~sellRevisionFlag.ok THEN Fail ELSE
    LET offerErrorCode == ReadBytes(sellRevisionFlag.rest, 2) IN IF ~offerErrorCode.ok THEN Fail ELSE
    LET offerOeSessionId == ReadBytes(offerErrorCode.rest, 8) IN IF ~offerOeSessionId.ok THEN Fail ELSE
    LET rfeAnswerOptional == ReadBytes(offerOeSessionId.rest, 1) IN IF ~rfeAnswerOptional.ok THEN Fail ELSE
    LET offerLeavesQuantity == ReadBytes(rfeAnswerOptional.rest, 8) IN IF ~offerLeavesQuantity.ok THEN Fail ELSE
    LET offerPreviousSize == ReadBytes(offerLeavesQuantity.rest, 8) IN IF ~offerPreviousSize.ok THEN Fail ELSE
    LET offerPreviousPx == ReadBytes(offerPreviousSize.rest, 8) IN IF ~offerPreviousPx.ok THEN Fail ELSE
    Ok([ offerSize           |-> offerSize.value,
         offerPx             |-> offerPx.value,
         offerQuotePriority  |-> offerQuotePriority.value,
         offerOrderId        |-> offerOrderId.value,
         sellRevisionFlag    |-> sellRevisionFlag.value,
         offerErrorCode      |-> offerErrorCode.value,
         offerOeSessionId    |-> offerOeSessionId.value,
         rfeAnswerOptional   |-> rfeAnswerOptional.value,
         offerLeavesQuantity |-> offerLeavesQuantity.value,
         offerPreviousSize   |-> offerPreviousSize.value,
         offerPreviousPx     |-> offerPreviousPx.value ], offerPreviousPx.rest)

ZeroOfferQuoteRepGroup ==
    [ offerSize           |-> [i \in 1 .. 8 |-> 0],
      offerPx             |-> [i \in 1 .. 8 |-> 0],
      offerQuotePriority  |-> [i \in 1 .. 8 |-> 0],
      offerOrderId        |-> [i \in 1 .. 8 |-> 0],
      sellRevisionFlag    |-> [i \in 1 .. 1 |-> 0],
      offerErrorCode      |-> [i \in 1 .. 2 |-> 0],
      offerOeSessionId    |-> [i \in 1 .. 8 |-> 0],
      rfeAnswerOptional   |-> [i \in 1 .. 1 |-> 0],
      offerLeavesQuantity |-> [i \in 1 .. 8 |-> 0],
      offerPreviousSize   |-> [i \in 1 .. 8 |-> 0],
      offerPreviousPx     |-> [i \in 1 .. 8 |-> 0] ]

(* Offer Quote Rep Group at zero, then each field in turn at the values it is checked at *)
CheckedOfferQuoteRepGroup ==
    { ZeroOfferQuoteRepGroup }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerSize = one] : one \in Sample(8) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerPx = one] : one \in Sample(8) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerQuotePriority = one] : one \in Sample(8) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerOrderId = one] : one \in Sample(8) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.sellRevisionFlag = one] : one \in Sample(1) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerErrorCode = one] : one \in Sample(2) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerOeSessionId = one] : one \in Sample(8) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.rfeAnswerOptional = one] : one \in Sample(1) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerLeavesQuantity = one] : one \in Sample(8) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerPreviousSize = one] : one \in Sample(8) }
        \cup { [ZeroOfferQuoteRepGroup EXCEPT !.offerPreviousPx = one] : one \in Sample(8) }

(* A run of Offer Quote Rep Group, written one after another *)
RECURSIVE EncodeOfferQuoteRepGroupList(_)
EncodeOfferQuoteRepGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOfferQuoteRepGroup(Head(messages)) \o EncodeOfferQuoteRepGroupList(Tail(messages))

(* As many Offer Quote Rep Group as the field that counts them says *)
RECURSIVE ReadOfferQuoteRepGroupList(_, _)
ReadOfferQuoteRepGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOfferQuoteRepGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOfferQuoteRepGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Offer Quote Rep Group of each kind, for the lists that carry them *)
OneOfferQuoteRepGroup == { ZeroOfferQuoteRepGroup }

(***************************************************************************)
(* Offer Quote Rep Groups                                                  *)
(***************************************************************************)

OfferQuoteRepGroups ==
    [ blockLengthShort   : Sample(1),
      offerQuoteRepGroup : SampleLists(OneOfferQuoteRepGroup) ]

EncodeOfferQuoteRepGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.offerQuoteRepGroup), 1)
        \o EncodeOfferQuoteRepGroupList(message.offerQuoteRepGroup)

DecodeOfferQuoteRepGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET offerQuoteRepGroup == ReadOfferQuoteRepGroupList(numInGroup.rest, numInGroup.value) IN IF ~offerQuoteRepGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort   |-> blockLengthShort.value,
         offerQuoteRepGroup |-> offerQuoteRepGroup.value ], offerQuoteRepGroup.rest)

ZeroOfferQuoteRepGroups ==
    [ blockLengthShort   |-> [i \in 1 .. 1 |-> 0],
      offerQuoteRepGroup |-> << >> ]

(* Offer Quote Rep Groups at zero, then each field in turn at the values it is checked at *)
CheckedOfferQuoteRepGroups ==
    { ZeroOfferQuoteRepGroups }
        \cup { [ZeroOfferQuoteRepGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroOfferQuoteRepGroups EXCEPT !.offerQuoteRepGroup = one] : one \in SampleLists(OneOfferQuoteRepGroup) }

(***************************************************************************)
(* Clearing Dataset Group: 51 bytes                                        *)
(***************************************************************************)

ClearingDatasetGroup ==
    [ clearingFirmIdOptional      : Sample(8),
      clientId                    : Sample(8),
      accountNumber               : Sample(12),
      technicalOrigin             : Sample(1),
      openClose                   : Sample(2),
      clearingInstructionOptional : Sample(2),
      freeText                    : Sample(18) ]

EncodeClearingDatasetGroup(message) ==
    message.clearingFirmIdOptional
        \o message.clientId
        \o message.accountNumber
        \o message.technicalOrigin
        \o message.openClose
        \o message.clearingInstructionOptional
        \o message.freeText

DecodeClearingDatasetGroup(bytes) ==
    LET clearingFirmIdOptional == ReadBytes(bytes, 8) IN IF ~clearingFirmIdOptional.ok THEN Fail ELSE
    LET clientId == ReadBytes(clearingFirmIdOptional.rest, 8) IN IF ~clientId.ok THEN Fail ELSE
    LET accountNumber == ReadBytes(clientId.rest, 12) IN IF ~accountNumber.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(accountNumber.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clearingInstructionOptional == ReadBytes(openClose.rest, 2) IN IF ~clearingInstructionOptional.ok THEN Fail ELSE
    LET freeText == ReadBytes(clearingInstructionOptional.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    Ok([ clearingFirmIdOptional      |-> clearingFirmIdOptional.value,
         clientId                    |-> clientId.value,
         accountNumber               |-> accountNumber.value,
         technicalOrigin             |-> technicalOrigin.value,
         openClose                   |-> openClose.value,
         clearingInstructionOptional |-> clearingInstructionOptional.value,
         freeText                    |-> freeText.value ], freeText.rest)

ZeroClearingDatasetGroup ==
    [ clearingFirmIdOptional      |-> [i \in 1 .. 8 |-> 0],
      clientId                    |-> [i \in 1 .. 8 |-> 0],
      accountNumber               |-> [i \in 1 .. 12 |-> 0],
      technicalOrigin             |-> [i \in 1 .. 1 |-> 0],
      openClose                   |-> [i \in 1 .. 2 |-> 0],
      clearingInstructionOptional |-> [i \in 1 .. 2 |-> 0],
      freeText                    |-> [i \in 1 .. 18 |-> 0] ]

(* Clearing Dataset Group at zero, then each field in turn at the values it is checked at *)
CheckedClearingDatasetGroup ==
    { ZeroClearingDatasetGroup }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.clearingFirmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.clientId = one] : one \in Sample(8) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.accountNumber = one] : one \in Sample(12) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroClearingDatasetGroup EXCEPT !.clearingInstructionOptional = one] : one \in Sample(2) }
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
(* Non Modifiable Short Codes Group: 16 bytes                              *)
(***************************************************************************)

NonModifiableShortCodesGroup2 ==
    [ originalClientIdShortCode         : Sample(4),
      originalExecWFirmShortCode        : Sample(4),
      originalInvestDecisWFirmShortCode : Sample(4),
      originalNonExecBrokerShortCode    : Sample(4) ]

EncodeNonModifiableShortCodesGroup2(message) ==
    message.originalClientIdShortCode
        \o message.originalExecWFirmShortCode
        \o message.originalInvestDecisWFirmShortCode
        \o message.originalNonExecBrokerShortCode

DecodeNonModifiableShortCodesGroup2(bytes) ==
    LET originalClientIdShortCode == ReadBytes(bytes, 4) IN IF ~originalClientIdShortCode.ok THEN Fail ELSE
    LET originalExecWFirmShortCode == ReadBytes(originalClientIdShortCode.rest, 4) IN IF ~originalExecWFirmShortCode.ok THEN Fail ELSE
    LET originalInvestDecisWFirmShortCode == ReadBytes(originalExecWFirmShortCode.rest, 4) IN IF ~originalInvestDecisWFirmShortCode.ok THEN Fail ELSE
    LET originalNonExecBrokerShortCode == ReadBytes(originalInvestDecisWFirmShortCode.rest, 4) IN IF ~originalNonExecBrokerShortCode.ok THEN Fail ELSE
    Ok([ originalClientIdShortCode         |-> originalClientIdShortCode.value,
         originalExecWFirmShortCode        |-> originalExecWFirmShortCode.value,
         originalInvestDecisWFirmShortCode |-> originalInvestDecisWFirmShortCode.value,
         originalNonExecBrokerShortCode    |-> originalNonExecBrokerShortCode.value ], originalNonExecBrokerShortCode.rest)

ZeroNonModifiableShortCodesGroup2 ==
    [ originalClientIdShortCode         |-> [i \in 1 .. 4 |-> 0],
      originalExecWFirmShortCode        |-> [i \in 1 .. 4 |-> 0],
      originalInvestDecisWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      originalNonExecBrokerShortCode    |-> [i \in 1 .. 4 |-> 0] ]

(* Non Modifiable Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedNonModifiableShortCodesGroup2 ==
    { ZeroNonModifiableShortCodesGroup2 }
        \cup { [ZeroNonModifiableShortCodesGroup2 EXCEPT !.originalClientIdShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup2 EXCEPT !.originalExecWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup2 EXCEPT !.originalInvestDecisWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup2 EXCEPT !.originalNonExecBrokerShortCode = one] : one \in Sample(4) }

(* A run of Non Modifiable Short Codes Group, written one after another *)
RECURSIVE EncodeNonModifiableShortCodesGroup2List(_)
EncodeNonModifiableShortCodesGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNonModifiableShortCodesGroup2(Head(messages)) \o EncodeNonModifiableShortCodesGroup2List(Tail(messages))

(* As many Non Modifiable Short Codes Group as the field that counts them says *)
RECURSIVE ReadNonModifiableShortCodesGroup2List(_, _)
ReadNonModifiableShortCodesGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNonModifiableShortCodesGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNonModifiableShortCodesGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Non Modifiable Short Codes Group of each kind, for the lists that carry them *)
OneNonModifiableShortCodesGroup2 == { ZeroNonModifiableShortCodesGroup2 }

(***************************************************************************)
(* Non Modifiable Short Codes Groups                                       *)
(***************************************************************************)

NonModifiableShortCodesGroups2 ==
    [ blockLengthShort             : Sample(1),
      nonModifiableShortCodesGroup : SampleLists(OneNonModifiableShortCodesGroup2) ]

EncodeNonModifiableShortCodesGroups2(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.nonModifiableShortCodesGroup), 1)
        \o EncodeNonModifiableShortCodesGroup2List(message.nonModifiableShortCodesGroup)

DecodeNonModifiableShortCodesGroups2(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET nonModifiableShortCodesGroup == ReadNonModifiableShortCodesGroup2List(numInGroup.rest, numInGroup.value) IN IF ~nonModifiableShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort             |-> blockLengthShort.value,
         nonModifiableShortCodesGroup |-> nonModifiableShortCodesGroup.value ], nonModifiableShortCodesGroup.rest)

ZeroNonModifiableShortCodesGroups2 ==
    [ blockLengthShort             |-> [i \in 1 .. 1 |-> 0],
      nonModifiableShortCodesGroup |-> << >> ]

(* Non Modifiable Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedNonModifiableShortCodesGroups2 ==
    { ZeroNonModifiableShortCodesGroups2 }
        \cup { [ZeroNonModifiableShortCodesGroups2 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroNonModifiableShortCodesGroups2 EXCEPT !.nonModifiableShortCodesGroup = one] : one \in SampleLists(OneNonModifiableShortCodesGroup2) }

(***************************************************************************)
(* Modifiable Short Codes Group: 8 bytes                                   *)
(***************************************************************************)

ModifiableShortCodesGroup3 ==
    [ eventClientIdShortCode  : Sample(4),
      eventExecWFirmShortCode : Sample(4) ]

EncodeModifiableShortCodesGroup3(message) ==
    message.eventClientIdShortCode
        \o message.eventExecWFirmShortCode

DecodeModifiableShortCodesGroup3(bytes) ==
    LET eventClientIdShortCode == ReadBytes(bytes, 4) IN IF ~eventClientIdShortCode.ok THEN Fail ELSE
    LET eventExecWFirmShortCode == ReadBytes(eventClientIdShortCode.rest, 4) IN IF ~eventExecWFirmShortCode.ok THEN Fail ELSE
    Ok([ eventClientIdShortCode  |-> eventClientIdShortCode.value,
         eventExecWFirmShortCode |-> eventExecWFirmShortCode.value ], eventExecWFirmShortCode.rest)

ZeroModifiableShortCodesGroup3 ==
    [ eventClientIdShortCode  |-> [i \in 1 .. 4 |-> 0],
      eventExecWFirmShortCode |-> [i \in 1 .. 4 |-> 0] ]

(* Modifiable Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedModifiableShortCodesGroup3 ==
    { ZeroModifiableShortCodesGroup3 }
        \cup { [ZeroModifiableShortCodesGroup3 EXCEPT !.eventClientIdShortCode = one] : one \in Sample(4) }
        \cup { [ZeroModifiableShortCodesGroup3 EXCEPT !.eventExecWFirmShortCode = one] : one \in Sample(4) }

(* A run of Modifiable Short Codes Group, written one after another *)
RECURSIVE EncodeModifiableShortCodesGroup3List(_)
EncodeModifiableShortCodesGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeModifiableShortCodesGroup3(Head(messages)) \o EncodeModifiableShortCodesGroup3List(Tail(messages))

(* As many Modifiable Short Codes Group as the field that counts them says *)
RECURSIVE ReadModifiableShortCodesGroup3List(_, _)
ReadModifiableShortCodesGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeModifiableShortCodesGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadModifiableShortCodesGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Modifiable Short Codes Group of each kind, for the lists that carry them *)
OneModifiableShortCodesGroup3 == { ZeroModifiableShortCodesGroup3 }

(***************************************************************************)
(* Modifiable Short Codes Groups                                           *)
(***************************************************************************)

ModifiableShortCodesGroups3 ==
    [ blockLengthShort          : Sample(1),
      modifiableShortCodesGroup : SampleLists(OneModifiableShortCodesGroup3) ]

EncodeModifiableShortCodesGroups3(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.modifiableShortCodesGroup), 1)
        \o EncodeModifiableShortCodesGroup3List(message.modifiableShortCodesGroup)

DecodeModifiableShortCodesGroups3(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET modifiableShortCodesGroup == ReadModifiableShortCodesGroup3List(numInGroup.rest, numInGroup.value) IN IF ~modifiableShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort          |-> blockLengthShort.value,
         modifiableShortCodesGroup |-> modifiableShortCodesGroup.value ], modifiableShortCodesGroup.rest)

ZeroModifiableShortCodesGroups3 ==
    [ blockLengthShort          |-> [i \in 1 .. 1 |-> 0],
      modifiableShortCodesGroup |-> << >> ]

(* Modifiable Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedModifiableShortCodesGroups3 ==
    { ZeroModifiableShortCodesGroups3 }
        \cup { [ZeroModifiableShortCodesGroups3 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroModifiableShortCodesGroups3 EXCEPT !.modifiableShortCodesGroup = one] : one \in SampleLists(OneModifiableShortCodesGroup3) }

(***************************************************************************)
(* Dc Quote Message                                                        *)
(***************************************************************************)

DcQuoteMessage ==
    [ msgSeqNum                     : Sample(4),
      produceTime                   : Sample(8),
      consumeTime                   : Sample(8),
      bookIn                        : Sample(8),
      bookOutTime                   : Sample(8),
      symbolIndex                   : Sample(4),
      emm                           : Sample(1),
      eventId                       : Sample(8),
      clientOrderId                 : Sample(8),
      tradingCapacity               : Sample(1),
      accountType                   : Sample(1),
      lpRole                        : Sample(1),
      miFidIndicators               : Sample(1),
      rfeAnswer                     : Sample(1),
      firmId                        : Sample(8),
      executionInstructionOptional  : Sample(1),
      stpid                         : Sample(2),
      bidQuoteRepGroups             : BidQuoteRepGroups,
      offerQuoteRepGroups           : OfferQuoteRepGroups,
      clearingDatasetGroups         : ClearingDatasetGroups,
      nonModifiableShortCodesGroups : NonModifiableShortCodesGroups2,
      modifiableShortCodesGroups    : ModifiableShortCodesGroups3 ]

EncodeDcQuoteMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.bookIn
        \o message.bookOutTime
        \o message.symbolIndex
        \o message.emm
        \o message.eventId
        \o message.clientOrderId
        \o message.tradingCapacity
        \o message.accountType
        \o message.lpRole
        \o message.miFidIndicators
        \o message.rfeAnswer
        \o message.firmId
        \o message.executionInstructionOptional
        \o message.stpid
        \o EncodeBidQuoteRepGroups(message.bidQuoteRepGroups)
        \o EncodeOfferQuoteRepGroups(message.offerQuoteRepGroups)
        \o EncodeClearingDatasetGroups(message.clearingDatasetGroups)
        \o EncodeNonModifiableShortCodesGroups2(message.nonModifiableShortCodesGroups)
        \o EncodeModifiableShortCodesGroups3(message.modifiableShortCodesGroups)

DecodeDcQuoteMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET bookIn == ReadBytes(consumeTime.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(bookOutTime.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventId == ReadBytes(emm.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(eventId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET tradingCapacity == ReadBytes(clientOrderId.rest, 1) IN IF ~tradingCapacity.ok THEN Fail ELSE
    LET accountType == ReadBytes(tradingCapacity.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET lpRole == ReadBytes(accountType.rest, 1) IN IF ~lpRole.ok THEN Fail ELSE
    LET miFidIndicators == ReadBytes(lpRole.rest, 1) IN IF ~miFidIndicators.ok THEN Fail ELSE
    LET rfeAnswer == ReadBytes(miFidIndicators.rest, 1) IN IF ~rfeAnswer.ok THEN Fail ELSE
    LET firmId == ReadBytes(rfeAnswer.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET executionInstructionOptional == ReadBytes(firmId.rest, 1) IN IF ~executionInstructionOptional.ok THEN Fail ELSE
    LET stpid == ReadBytes(executionInstructionOptional.rest, 2) IN IF ~stpid.ok THEN Fail ELSE
    LET bidQuoteRepGroups == DecodeBidQuoteRepGroups(stpid.rest) IN IF ~bidQuoteRepGroups.ok THEN Fail ELSE
    LET offerQuoteRepGroups == DecodeOfferQuoteRepGroups(bidQuoteRepGroups.rest) IN IF ~offerQuoteRepGroups.ok THEN Fail ELSE
    LET clearingDatasetGroups == DecodeClearingDatasetGroups(offerQuoteRepGroups.rest) IN IF ~clearingDatasetGroups.ok THEN Fail ELSE
    LET nonModifiableShortCodesGroups == DecodeNonModifiableShortCodesGroups2(clearingDatasetGroups.rest) IN IF ~nonModifiableShortCodesGroups.ok THEN Fail ELSE
    LET modifiableShortCodesGroups == DecodeModifiableShortCodesGroups3(nonModifiableShortCodesGroups.rest) IN IF ~modifiableShortCodesGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                     |-> msgSeqNum.value,
         produceTime                   |-> produceTime.value,
         consumeTime                   |-> consumeTime.value,
         bookIn                        |-> bookIn.value,
         bookOutTime                   |-> bookOutTime.value,
         symbolIndex                   |-> symbolIndex.value,
         emm                           |-> emm.value,
         eventId                       |-> eventId.value,
         clientOrderId                 |-> clientOrderId.value,
         tradingCapacity               |-> tradingCapacity.value,
         accountType                   |-> accountType.value,
         lpRole                        |-> lpRole.value,
         miFidIndicators               |-> miFidIndicators.value,
         rfeAnswer                     |-> rfeAnswer.value,
         firmId                        |-> firmId.value,
         executionInstructionOptional  |-> executionInstructionOptional.value,
         stpid                         |-> stpid.value,
         bidQuoteRepGroups             |-> bidQuoteRepGroups.value,
         offerQuoteRepGroups           |-> offerQuoteRepGroups.value,
         clearingDatasetGroups         |-> clearingDatasetGroups.value,
         nonModifiableShortCodesGroups |-> nonModifiableShortCodesGroups.value,
         modifiableShortCodesGroups    |-> modifiableShortCodesGroups.value ], modifiableShortCodesGroups.rest)

ZeroDcQuoteMessage ==
    [ msgSeqNum                     |-> [i \in 1 .. 4 |-> 0],
      produceTime                   |-> [i \in 1 .. 8 |-> 0],
      consumeTime                   |-> [i \in 1 .. 8 |-> 0],
      bookIn                        |-> [i \in 1 .. 8 |-> 0],
      bookOutTime                   |-> [i \in 1 .. 8 |-> 0],
      symbolIndex                   |-> [i \in 1 .. 4 |-> 0],
      emm                           |-> [i \in 1 .. 1 |-> 0],
      eventId                       |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                 |-> [i \in 1 .. 8 |-> 0],
      tradingCapacity               |-> [i \in 1 .. 1 |-> 0],
      accountType                   |-> [i \in 1 .. 1 |-> 0],
      lpRole                        |-> [i \in 1 .. 1 |-> 0],
      miFidIndicators               |-> [i \in 1 .. 1 |-> 0],
      rfeAnswer                     |-> [i \in 1 .. 1 |-> 0],
      firmId                        |-> [i \in 1 .. 8 |-> 0],
      executionInstructionOptional  |-> [i \in 1 .. 1 |-> 0],
      stpid                         |-> [i \in 1 .. 2 |-> 0],
      bidQuoteRepGroups             |-> ZeroBidQuoteRepGroups,
      offerQuoteRepGroups           |-> ZeroOfferQuoteRepGroups,
      clearingDatasetGroups         |-> ZeroClearingDatasetGroups,
      nonModifiableShortCodesGroups |-> ZeroNonModifiableShortCodesGroups2,
      modifiableShortCodesGroups    |-> ZeroModifiableShortCodesGroups3 ]

(* Dc Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedDcQuoteMessage ==
    { ZeroDcQuoteMessage }
        \cup { [ZeroDcQuoteMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.tradingCapacity = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.lpRole = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.miFidIndicators = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.rfeAnswer = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.executionInstructionOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.stpid = one] : one \in Sample(2) }
        \cup { [ZeroDcQuoteMessage EXCEPT !.bidQuoteRepGroups = one] : one \in CheckedBidQuoteRepGroups }
        \cup { [ZeroDcQuoteMessage EXCEPT !.offerQuoteRepGroups = one] : one \in CheckedOfferQuoteRepGroups }
        \cup { [ZeroDcQuoteMessage EXCEPT !.clearingDatasetGroups = one] : one \in CheckedClearingDatasetGroups }
        \cup { [ZeroDcQuoteMessage EXCEPT !.nonModifiableShortCodesGroups = one] : one \in CheckedNonModifiableShortCodesGroups2 }
        \cup { [ZeroDcQuoteMessage EXCEPT !.modifiableShortCodesGroups = one] : one \in CheckedModifiableShortCodesGroups3 }

(***************************************************************************)
(* Dcafqrfe Message: 59 bytes                                              *)
(***************************************************************************)

DcafqrfeMessage ==
    [ msgSeqNum    : Sample(4),
      produceTime  : Sample(8),
      consumeTime  : Sample(8),
      afqReason    : Sample(1),
      bookOutTime  : Sample(8),
      emm          : Sample(1),
      eventId      : Sample(8),
      symbolIndex  : Sample(4),
      firmId       : Sample(8),
      afqIndicator : Sample(1),
      oeSessionId  : Sample(8) ]

EncodeDcafqrfeMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.afqReason
        \o message.bookOutTime
        \o message.emm
        \o message.eventId
        \o message.symbolIndex
        \o message.firmId
        \o message.afqIndicator
        \o message.oeSessionId

DecodeDcafqrfeMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET afqReason == ReadBytes(consumeTime.rest, 1) IN IF ~afqReason.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(afqReason.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET emm == ReadBytes(bookOutTime.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventId == ReadBytes(emm.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(eventId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET firmId == ReadBytes(symbolIndex.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET afqIndicator == ReadBytes(firmId.rest, 1) IN IF ~afqIndicator.ok THEN Fail ELSE
    LET oeSessionId == ReadBytes(afqIndicator.rest, 8) IN IF ~oeSessionId.ok THEN Fail ELSE
    Ok([ msgSeqNum    |-> msgSeqNum.value,
         produceTime  |-> produceTime.value,
         consumeTime  |-> consumeTime.value,
         afqReason    |-> afqReason.value,
         bookOutTime  |-> bookOutTime.value,
         emm          |-> emm.value,
         eventId      |-> eventId.value,
         symbolIndex  |-> symbolIndex.value,
         firmId       |-> firmId.value,
         afqIndicator |-> afqIndicator.value,
         oeSessionId  |-> oeSessionId.value ], oeSessionId.rest)

ZeroDcafqrfeMessage ==
    [ msgSeqNum    |-> [i \in 1 .. 4 |-> 0],
      produceTime  |-> [i \in 1 .. 8 |-> 0],
      consumeTime  |-> [i \in 1 .. 8 |-> 0],
      afqReason    |-> [i \in 1 .. 1 |-> 0],
      bookOutTime  |-> [i \in 1 .. 8 |-> 0],
      emm          |-> [i \in 1 .. 1 |-> 0],
      eventId      |-> [i \in 1 .. 8 |-> 0],
      symbolIndex  |-> [i \in 1 .. 4 |-> 0],
      firmId       |-> [i \in 1 .. 8 |-> 0],
      afqIndicator |-> [i \in 1 .. 1 |-> 0],
      oeSessionId  |-> [i \in 1 .. 8 |-> 0] ]

(* Dcafqrfe Message at zero, then each field in turn at the values it is checked at *)
CheckedDcafqrfeMessage ==
    { ZeroDcafqrfeMessage }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.afqReason = one] : one \in Sample(1) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.afqIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDcafqrfeMessage EXCEPT !.oeSessionId = one] : one \in Sample(8) }

(***************************************************************************)
(* Dc Declaration New Message: 221 bytes                                   *)
(***************************************************************************)

DcDeclarationNewMessage ==
    [ msgSeqNum              : Sample(4),
      produceTime            : Sample(8),
      consumeTime            : Sample(8),
      messageSendingTime     : Sample(8),
      bookIn                 : Sample(8),
      bookOutTime            : Sample(8),
      oeginFromMember        : Sample(8),
      oegoutTimeToMe         : Sample(8),
      eventId                : Sample(8),
      declarationEventType   : Sample(1),
      firmId                 : Sample(8),
      oeSessionId            : Sample(8),
      accountType            : Sample(1),
      clientOrderId          : Sample(8),
      emm                    : Sample(1),
      declarationId          : Sample(8),
      declarationStatus      : Sample(1),
      priceOptional          : Sample(8),
      quantityOptional       : Sample(8),
      side                   : Sample(1),
      symbolIndex            : Sample(4),
      operationType          : Sample(1),
      crossOrderIndicator    : Sample(1),
      enteringCounterparty   : Sample(8),
      traderId               : Sample(16),
      investorId             : Sample(16),
      freeText               : Sample(18),
      principalCode          : Sample(8),
      clearingFirmIdOptional : Sample(8),
      clearingAccount        : Sample(16),
      settlementPeriod       : Sample(1),
      settlementFlag         : Sample(1),
      guaranteeFlag          : Sample(1),
      transactionPriceType   : Sample(1) ]

EncodeDcDeclarationNewMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.messageSendingTime
        \o message.bookIn
        \o message.bookOutTime
        \o message.oeginFromMember
        \o message.oegoutTimeToMe
        \o message.eventId
        \o message.declarationEventType
        \o message.firmId
        \o message.oeSessionId
        \o message.accountType
        \o message.clientOrderId
        \o message.emm
        \o message.declarationId
        \o message.declarationStatus
        \o message.priceOptional
        \o message.quantityOptional
        \o message.side
        \o message.symbolIndex
        \o message.operationType
        \o message.crossOrderIndicator
        \o message.enteringCounterparty
        \o message.traderId
        \o message.investorId
        \o message.freeText
        \o message.principalCode
        \o message.clearingFirmIdOptional
        \o message.clearingAccount
        \o message.settlementPeriod
        \o message.settlementFlag
        \o message.guaranteeFlag
        \o message.transactionPriceType

DecodeDcDeclarationNewMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET messageSendingTime == ReadBytes(consumeTime.rest, 8) IN IF ~messageSendingTime.ok THEN Fail ELSE
    LET bookIn == ReadBytes(messageSendingTime.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET oeginFromMember == ReadBytes(bookOutTime.rest, 8) IN IF ~oeginFromMember.ok THEN Fail ELSE
    LET oegoutTimeToMe == ReadBytes(oeginFromMember.rest, 8) IN IF ~oegoutTimeToMe.ok THEN Fail ELSE
    LET eventId == ReadBytes(oegoutTimeToMe.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET declarationEventType == ReadBytes(eventId.rest, 1) IN IF ~declarationEventType.ok THEN Fail ELSE
    LET firmId == ReadBytes(declarationEventType.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oeSessionId == ReadBytes(firmId.rest, 8) IN IF ~oeSessionId.ok THEN Fail ELSE
    LET accountType == ReadBytes(oeSessionId.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(accountType.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET emm == ReadBytes(clientOrderId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET declarationId == ReadBytes(emm.rest, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET declarationStatus == ReadBytes(declarationId.rest, 1) IN IF ~declarationStatus.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(declarationStatus.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET quantityOptional == ReadBytes(priceOptional.rest, 8) IN IF ~quantityOptional.ok THEN Fail ELSE
    LET side == ReadBytes(quantityOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(side.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET operationType == ReadBytes(symbolIndex.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET crossOrderIndicator == ReadBytes(operationType.rest, 1) IN IF ~crossOrderIndicator.ok THEN Fail ELSE
    LET enteringCounterparty == ReadBytes(crossOrderIndicator.rest, 8) IN IF ~enteringCounterparty.ok THEN Fail ELSE
    LET traderId == ReadBytes(enteringCounterparty.rest, 16) IN IF ~traderId.ok THEN Fail ELSE
    LET investorId == ReadBytes(traderId.rest, 16) IN IF ~investorId.ok THEN Fail ELSE
    LET freeText == ReadBytes(investorId.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET principalCode == ReadBytes(freeText.rest, 8) IN IF ~principalCode.ok THEN Fail ELSE
    LET clearingFirmIdOptional == ReadBytes(principalCode.rest, 8) IN IF ~clearingFirmIdOptional.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirmIdOptional.rest, 16) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET settlementPeriod == ReadBytes(clearingAccount.rest, 1) IN IF ~settlementPeriod.ok THEN Fail ELSE
    LET settlementFlag == ReadBytes(settlementPeriod.rest, 1) IN IF ~settlementFlag.ok THEN Fail ELSE
    LET guaranteeFlag == ReadBytes(settlementFlag.rest, 1) IN IF ~guaranteeFlag.ok THEN Fail ELSE
    LET transactionPriceType == ReadBytes(guaranteeFlag.rest, 1) IN IF ~transactionPriceType.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         produceTime            |-> produceTime.value,
         consumeTime            |-> consumeTime.value,
         messageSendingTime     |-> messageSendingTime.value,
         bookIn                 |-> bookIn.value,
         bookOutTime            |-> bookOutTime.value,
         oeginFromMember        |-> oeginFromMember.value,
         oegoutTimeToMe         |-> oegoutTimeToMe.value,
         eventId                |-> eventId.value,
         declarationEventType   |-> declarationEventType.value,
         firmId                 |-> firmId.value,
         oeSessionId            |-> oeSessionId.value,
         accountType            |-> accountType.value,
         clientOrderId          |-> clientOrderId.value,
         emm                    |-> emm.value,
         declarationId          |-> declarationId.value,
         declarationStatus      |-> declarationStatus.value,
         priceOptional          |-> priceOptional.value,
         quantityOptional       |-> quantityOptional.value,
         side                   |-> side.value,
         symbolIndex            |-> symbolIndex.value,
         operationType          |-> operationType.value,
         crossOrderIndicator    |-> crossOrderIndicator.value,
         enteringCounterparty   |-> enteringCounterparty.value,
         traderId               |-> traderId.value,
         investorId             |-> investorId.value,
         freeText               |-> freeText.value,
         principalCode          |-> principalCode.value,
         clearingFirmIdOptional |-> clearingFirmIdOptional.value,
         clearingAccount        |-> clearingAccount.value,
         settlementPeriod       |-> settlementPeriod.value,
         settlementFlag         |-> settlementFlag.value,
         guaranteeFlag          |-> guaranteeFlag.value,
         transactionPriceType   |-> transactionPriceType.value ], transactionPriceType.rest)

ZeroDcDeclarationNewMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      produceTime            |-> [i \in 1 .. 8 |-> 0],
      consumeTime            |-> [i \in 1 .. 8 |-> 0],
      messageSendingTime     |-> [i \in 1 .. 8 |-> 0],
      bookIn                 |-> [i \in 1 .. 8 |-> 0],
      bookOutTime            |-> [i \in 1 .. 8 |-> 0],
      oeginFromMember        |-> [i \in 1 .. 8 |-> 0],
      oegoutTimeToMe         |-> [i \in 1 .. 8 |-> 0],
      eventId                |-> [i \in 1 .. 8 |-> 0],
      declarationEventType   |-> [i \in 1 .. 1 |-> 0],
      firmId                 |-> [i \in 1 .. 8 |-> 0],
      oeSessionId            |-> [i \in 1 .. 8 |-> 0],
      accountType            |-> [i \in 1 .. 1 |-> 0],
      clientOrderId          |-> [i \in 1 .. 8 |-> 0],
      emm                    |-> [i \in 1 .. 1 |-> 0],
      declarationId          |-> [i \in 1 .. 8 |-> 0],
      declarationStatus      |-> [i \in 1 .. 1 |-> 0],
      priceOptional          |-> [i \in 1 .. 8 |-> 0],
      quantityOptional       |-> [i \in 1 .. 8 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      operationType          |-> [i \in 1 .. 1 |-> 0],
      crossOrderIndicator    |-> [i \in 1 .. 1 |-> 0],
      enteringCounterparty   |-> [i \in 1 .. 8 |-> 0],
      traderId               |-> [i \in 1 .. 16 |-> 0],
      investorId             |-> [i \in 1 .. 16 |-> 0],
      freeText               |-> [i \in 1 .. 18 |-> 0],
      principalCode          |-> [i \in 1 .. 8 |-> 0],
      clearingFirmIdOptional |-> [i \in 1 .. 8 |-> 0],
      clearingAccount        |-> [i \in 1 .. 16 |-> 0],
      settlementPeriod       |-> [i \in 1 .. 1 |-> 0],
      settlementFlag         |-> [i \in 1 .. 1 |-> 0],
      guaranteeFlag          |-> [i \in 1 .. 1 |-> 0],
      transactionPriceType   |-> [i \in 1 .. 1 |-> 0] ]

(* Dc Declaration New Message at zero, then each field in turn at the values it is checked at *)
CheckedDcDeclarationNewMessage ==
    { ZeroDcDeclarationNewMessage }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.messageSendingTime = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.oeginFromMember = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.oegoutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.declarationEventType = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.oeSessionId = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.declarationStatus = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.quantityOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.crossOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.enteringCounterparty = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.traderId = one] : one \in Sample(16) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.investorId = one] : one \in Sample(16) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.principalCode = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.clearingFirmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.clearingAccount = one] : one \in Sample(16) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.settlementPeriod = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.settlementFlag = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.guaranteeFlag = one] : one \in Sample(1) }
        \cup { [ZeroDcDeclarationNewMessage EXCEPT !.transactionPriceType = one] : one \in Sample(1) }

(***************************************************************************)
(* Dc Short Declaration Reject Message: 102 bytes                          *)
(***************************************************************************)

DcShortDeclarationRejectMessage ==
    [ msgSeqNum            : Sample(4),
      produceTime          : Sample(8),
      consumeTime          : Sample(8),
      messageSendingTime   : Sample(8),
      bookIn               : Sample(8),
      bookOutTime          : Sample(8),
      oeginFromMember      : Sample(8),
      oegoutTimeToMe       : Sample(8),
      eventId              : Sample(8),
      declarationEventType : Sample(1),
      firmId               : Sample(8),
      clientOrderId        : Sample(8),
      emm                  : Sample(1),
      declarationId        : Sample(8),
      symbolIndex          : Sample(4),
      errorCode            : Sample(2),
      rejectedMessageId    : Sample(2) ]

EncodeDcShortDeclarationRejectMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.messageSendingTime
        \o message.bookIn
        \o message.bookOutTime
        \o message.oeginFromMember
        \o message.oegoutTimeToMe
        \o message.eventId
        \o message.declarationEventType
        \o message.firmId
        \o message.clientOrderId
        \o message.emm
        \o message.declarationId
        \o message.symbolIndex
        \o message.errorCode
        \o message.rejectedMessageId

DecodeDcShortDeclarationRejectMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET messageSendingTime == ReadBytes(consumeTime.rest, 8) IN IF ~messageSendingTime.ok THEN Fail ELSE
    LET bookIn == ReadBytes(messageSendingTime.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET oeginFromMember == ReadBytes(bookOutTime.rest, 8) IN IF ~oeginFromMember.ok THEN Fail ELSE
    LET oegoutTimeToMe == ReadBytes(oeginFromMember.rest, 8) IN IF ~oegoutTimeToMe.ok THEN Fail ELSE
    LET eventId == ReadBytes(oegoutTimeToMe.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET declarationEventType == ReadBytes(eventId.rest, 1) IN IF ~declarationEventType.ok THEN Fail ELSE
    LET firmId == ReadBytes(declarationEventType.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(firmId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET emm == ReadBytes(clientOrderId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET declarationId == ReadBytes(emm.rest, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(declarationId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET errorCode == ReadBytes(symbolIndex.rest, 2) IN IF ~errorCode.ok THEN Fail ELSE
    LET rejectedMessageId == ReadBytes(errorCode.rest, 2) IN IF ~rejectedMessageId.ok THEN Fail ELSE
    Ok([ msgSeqNum            |-> msgSeqNum.value,
         produceTime          |-> produceTime.value,
         consumeTime          |-> consumeTime.value,
         messageSendingTime   |-> messageSendingTime.value,
         bookIn               |-> bookIn.value,
         bookOutTime          |-> bookOutTime.value,
         oeginFromMember      |-> oeginFromMember.value,
         oegoutTimeToMe       |-> oegoutTimeToMe.value,
         eventId              |-> eventId.value,
         declarationEventType |-> declarationEventType.value,
         firmId               |-> firmId.value,
         clientOrderId        |-> clientOrderId.value,
         emm                  |-> emm.value,
         declarationId        |-> declarationId.value,
         symbolIndex          |-> symbolIndex.value,
         errorCode            |-> errorCode.value,
         rejectedMessageId    |-> rejectedMessageId.value ], rejectedMessageId.rest)

ZeroDcShortDeclarationRejectMessage ==
    [ msgSeqNum            |-> [i \in 1 .. 4 |-> 0],
      produceTime          |-> [i \in 1 .. 8 |-> 0],
      consumeTime          |-> [i \in 1 .. 8 |-> 0],
      messageSendingTime   |-> [i \in 1 .. 8 |-> 0],
      bookIn               |-> [i \in 1 .. 8 |-> 0],
      bookOutTime          |-> [i \in 1 .. 8 |-> 0],
      oeginFromMember      |-> [i \in 1 .. 8 |-> 0],
      oegoutTimeToMe       |-> [i \in 1 .. 8 |-> 0],
      eventId              |-> [i \in 1 .. 8 |-> 0],
      declarationEventType |-> [i \in 1 .. 1 |-> 0],
      firmId               |-> [i \in 1 .. 8 |-> 0],
      clientOrderId        |-> [i \in 1 .. 8 |-> 0],
      emm                  |-> [i \in 1 .. 1 |-> 0],
      declarationId        |-> [i \in 1 .. 8 |-> 0],
      symbolIndex          |-> [i \in 1 .. 4 |-> 0],
      errorCode            |-> [i \in 1 .. 2 |-> 0],
      rejectedMessageId    |-> [i \in 1 .. 2 |-> 0] ]

(* Dc Short Declaration Reject Message at zero, then each field in turn at the values it is checked at *)
CheckedDcShortDeclarationRejectMessage ==
    { ZeroDcShortDeclarationRejectMessage }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.messageSendingTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.oeginFromMember = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.oegoutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.declarationEventType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.errorCode = one] : one \in Sample(2) }
        \cup { [ZeroDcShortDeclarationRejectMessage EXCEPT !.rejectedMessageId = one] : one \in Sample(2) }

(***************************************************************************)
(* Dc Short Declaration Cancel Message: 107 bytes                          *)
(***************************************************************************)

DcShortDeclarationCancelMessage ==
    [ msgSeqNum             : Sample(4),
      produceTime           : Sample(8),
      consumeTime           : Sample(8),
      messageSendingTime    : Sample(8),
      bookIn                : Sample(8),
      bookOutTime           : Sample(8),
      oeginFromMember       : Sample(8),
      oegoutTimeToMe        : Sample(8),
      eventId               : Sample(8),
      declarationEventType  : Sample(1),
      firmId                : Sample(8),
      oeSessionId           : Sample(8),
      clientOrderId         : Sample(8),
      emm                   : Sample(1),
      declarationId         : Sample(8),
      symbolIndex           : Sample(4),
      declarationKillReason : Sample(1) ]

EncodeDcShortDeclarationCancelMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.messageSendingTime
        \o message.bookIn
        \o message.bookOutTime
        \o message.oeginFromMember
        \o message.oegoutTimeToMe
        \o message.eventId
        \o message.declarationEventType
        \o message.firmId
        \o message.oeSessionId
        \o message.clientOrderId
        \o message.emm
        \o message.declarationId
        \o message.symbolIndex
        \o message.declarationKillReason

DecodeDcShortDeclarationCancelMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET messageSendingTime == ReadBytes(consumeTime.rest, 8) IN IF ~messageSendingTime.ok THEN Fail ELSE
    LET bookIn == ReadBytes(messageSendingTime.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET oeginFromMember == ReadBytes(bookOutTime.rest, 8) IN IF ~oeginFromMember.ok THEN Fail ELSE
    LET oegoutTimeToMe == ReadBytes(oeginFromMember.rest, 8) IN IF ~oegoutTimeToMe.ok THEN Fail ELSE
    LET eventId == ReadBytes(oegoutTimeToMe.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET declarationEventType == ReadBytes(eventId.rest, 1) IN IF ~declarationEventType.ok THEN Fail ELSE
    LET firmId == ReadBytes(declarationEventType.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oeSessionId == ReadBytes(firmId.rest, 8) IN IF ~oeSessionId.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(oeSessionId.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET emm == ReadBytes(clientOrderId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET declarationId == ReadBytes(emm.rest, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(declarationId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET declarationKillReason == ReadBytes(symbolIndex.rest, 1) IN IF ~declarationKillReason.ok THEN Fail ELSE
    Ok([ msgSeqNum             |-> msgSeqNum.value,
         produceTime           |-> produceTime.value,
         consumeTime           |-> consumeTime.value,
         messageSendingTime    |-> messageSendingTime.value,
         bookIn                |-> bookIn.value,
         bookOutTime           |-> bookOutTime.value,
         oeginFromMember       |-> oeginFromMember.value,
         oegoutTimeToMe        |-> oegoutTimeToMe.value,
         eventId               |-> eventId.value,
         declarationEventType  |-> declarationEventType.value,
         firmId                |-> firmId.value,
         oeSessionId           |-> oeSessionId.value,
         clientOrderId         |-> clientOrderId.value,
         emm                   |-> emm.value,
         declarationId         |-> declarationId.value,
         symbolIndex           |-> symbolIndex.value,
         declarationKillReason |-> declarationKillReason.value ], declarationKillReason.rest)

ZeroDcShortDeclarationCancelMessage ==
    [ msgSeqNum             |-> [i \in 1 .. 4 |-> 0],
      produceTime           |-> [i \in 1 .. 8 |-> 0],
      consumeTime           |-> [i \in 1 .. 8 |-> 0],
      messageSendingTime    |-> [i \in 1 .. 8 |-> 0],
      bookIn                |-> [i \in 1 .. 8 |-> 0],
      bookOutTime           |-> [i \in 1 .. 8 |-> 0],
      oeginFromMember       |-> [i \in 1 .. 8 |-> 0],
      oegoutTimeToMe        |-> [i \in 1 .. 8 |-> 0],
      eventId               |-> [i \in 1 .. 8 |-> 0],
      declarationEventType  |-> [i \in 1 .. 1 |-> 0],
      firmId                |-> [i \in 1 .. 8 |-> 0],
      oeSessionId           |-> [i \in 1 .. 8 |-> 0],
      clientOrderId         |-> [i \in 1 .. 8 |-> 0],
      emm                   |-> [i \in 1 .. 1 |-> 0],
      declarationId         |-> [i \in 1 .. 8 |-> 0],
      symbolIndex           |-> [i \in 1 .. 4 |-> 0],
      declarationKillReason |-> [i \in 1 .. 1 |-> 0] ]

(* Dc Short Declaration Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedDcShortDeclarationCancelMessage ==
    { ZeroDcShortDeclarationCancelMessage }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.messageSendingTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.oeginFromMember = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.oegoutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.declarationEventType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.oeSessionId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcShortDeclarationCancelMessage EXCEPT !.declarationKillReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Short Trade Declarations Group: 139 bytes                               *)
(***************************************************************************)

ShortTradeDeclarationsGroup ==
    [ declarationId          : Sample(8),
      priceOptional          : Sample(8),
      quantityOptional       : Sample(8),
      operationType          : Sample(1),
      side                   : Sample(1),
      firmId                 : Sample(8),
      oePartitionId          : Sample(2),
      logicalAccessId        : Sample(4),
      bookIn                 : Sample(8),
      traderId               : Sample(16),
      investorId             : Sample(16),
      principalCode          : Sample(8),
      clearingFirmIdOptional : Sample(8),
      clearingAccount        : Sample(16),
      accountType            : Sample(1),
      clientOrderId          : Sample(8),
      freeText               : Sample(18) ]

EncodeShortTradeDeclarationsGroup(message) ==
    message.declarationId
        \o message.priceOptional
        \o message.quantityOptional
        \o message.operationType
        \o message.side
        \o message.firmId
        \o message.oePartitionId
        \o message.logicalAccessId
        \o message.bookIn
        \o message.traderId
        \o message.investorId
        \o message.principalCode
        \o message.clearingFirmIdOptional
        \o message.clearingAccount
        \o message.accountType
        \o message.clientOrderId
        \o message.freeText

DecodeShortTradeDeclarationsGroup(bytes) ==
    LET declarationId == ReadBytes(bytes, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(declarationId.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET quantityOptional == ReadBytes(priceOptional.rest, 8) IN IF ~quantityOptional.ok THEN Fail ELSE
    LET operationType == ReadBytes(quantityOptional.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET side == ReadBytes(operationType.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET firmId == ReadBytes(side.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oePartitionId == ReadBytes(firmId.rest, 2) IN IF ~oePartitionId.ok THEN Fail ELSE
    LET logicalAccessId == ReadBytes(oePartitionId.rest, 4) IN IF ~logicalAccessId.ok THEN Fail ELSE
    LET bookIn == ReadBytes(logicalAccessId.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET traderId == ReadBytes(bookIn.rest, 16) IN IF ~traderId.ok THEN Fail ELSE
    LET investorId == ReadBytes(traderId.rest, 16) IN IF ~investorId.ok THEN Fail ELSE
    LET principalCode == ReadBytes(investorId.rest, 8) IN IF ~principalCode.ok THEN Fail ELSE
    LET clearingFirmIdOptional == ReadBytes(principalCode.rest, 8) IN IF ~clearingFirmIdOptional.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirmIdOptional.rest, 16) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingAccount.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(accountType.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET freeText == ReadBytes(clientOrderId.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    Ok([ declarationId          |-> declarationId.value,
         priceOptional          |-> priceOptional.value,
         quantityOptional       |-> quantityOptional.value,
         operationType          |-> operationType.value,
         side                   |-> side.value,
         firmId                 |-> firmId.value,
         oePartitionId          |-> oePartitionId.value,
         logicalAccessId        |-> logicalAccessId.value,
         bookIn                 |-> bookIn.value,
         traderId               |-> traderId.value,
         investorId             |-> investorId.value,
         principalCode          |-> principalCode.value,
         clearingFirmIdOptional |-> clearingFirmIdOptional.value,
         clearingAccount        |-> clearingAccount.value,
         accountType            |-> accountType.value,
         clientOrderId          |-> clientOrderId.value,
         freeText               |-> freeText.value ], freeText.rest)

ZeroShortTradeDeclarationsGroup ==
    [ declarationId          |-> [i \in 1 .. 8 |-> 0],
      priceOptional          |-> [i \in 1 .. 8 |-> 0],
      quantityOptional       |-> [i \in 1 .. 8 |-> 0],
      operationType          |-> [i \in 1 .. 1 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      firmId                 |-> [i \in 1 .. 8 |-> 0],
      oePartitionId          |-> [i \in 1 .. 2 |-> 0],
      logicalAccessId        |-> [i \in 1 .. 4 |-> 0],
      bookIn                 |-> [i \in 1 .. 8 |-> 0],
      traderId               |-> [i \in 1 .. 16 |-> 0],
      investorId             |-> [i \in 1 .. 16 |-> 0],
      principalCode          |-> [i \in 1 .. 8 |-> 0],
      clearingFirmIdOptional |-> [i \in 1 .. 8 |-> 0],
      clearingAccount        |-> [i \in 1 .. 16 |-> 0],
      accountType            |-> [i \in 1 .. 1 |-> 0],
      clientOrderId          |-> [i \in 1 .. 8 |-> 0],
      freeText               |-> [i \in 1 .. 18 |-> 0] ]

(* Short Trade Declarations Group at zero, then each field in turn at the values it is checked at *)
CheckedShortTradeDeclarationsGroup ==
    { ZeroShortTradeDeclarationsGroup }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.quantityOptional = one] : one \in Sample(8) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.oePartitionId = one] : one \in Sample(2) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.logicalAccessId = one] : one \in Sample(4) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.traderId = one] : one \in Sample(16) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.investorId = one] : one \in Sample(16) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.principalCode = one] : one \in Sample(8) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.clearingFirmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.clearingAccount = one] : one \in Sample(16) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroShortTradeDeclarationsGroup EXCEPT !.freeText = one] : one \in Sample(18) }

(* A run of Short Trade Declarations Group, written one after another *)
RECURSIVE EncodeShortTradeDeclarationsGroupList(_)
EncodeShortTradeDeclarationsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortTradeDeclarationsGroup(Head(messages)) \o EncodeShortTradeDeclarationsGroupList(Tail(messages))

(* As many Short Trade Declarations Group as the field that counts them says *)
RECURSIVE ReadShortTradeDeclarationsGroupList(_, _)
ReadShortTradeDeclarationsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortTradeDeclarationsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortTradeDeclarationsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Trade Declarations Group of each kind, for the lists that carry them *)
OneShortTradeDeclarationsGroup == { ZeroShortTradeDeclarationsGroup }

(***************************************************************************)
(* Short Trade Declarations Groups                                         *)
(***************************************************************************)

ShortTradeDeclarationsGroups ==
    [ blockLengthShort            : Sample(1),
      shortTradeDeclarationsGroup : SampleLists(OneShortTradeDeclarationsGroup) ]

EncodeShortTradeDeclarationsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.shortTradeDeclarationsGroup), 1)
        \o EncodeShortTradeDeclarationsGroupList(message.shortTradeDeclarationsGroup)

DecodeShortTradeDeclarationsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET shortTradeDeclarationsGroup == ReadShortTradeDeclarationsGroupList(numInGroup.rest, numInGroup.value) IN IF ~shortTradeDeclarationsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort            |-> blockLengthShort.value,
         shortTradeDeclarationsGroup |-> shortTradeDeclarationsGroup.value ], shortTradeDeclarationsGroup.rest)

ZeroShortTradeDeclarationsGroups ==
    [ blockLengthShort            |-> [i \in 1 .. 1 |-> 0],
      shortTradeDeclarationsGroup |-> << >> ]

(* Short Trade Declarations Groups at zero, then each field in turn at the values it is checked at *)
CheckedShortTradeDeclarationsGroups ==
    { ZeroShortTradeDeclarationsGroups }
        \cup { [ZeroShortTradeDeclarationsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroShortTradeDeclarationsGroups EXCEPT !.shortTradeDeclarationsGroup = one] : one \in SampleLists(OneShortTradeDeclarationsGroup) }

(***************************************************************************)
(* Dc Short Trade Declaration Message                                      *)
(***************************************************************************)

DcShortTradeDeclarationMessage ==
    [ msgSeqNum                    : Sample(4),
      produceTime                  : Sample(8),
      consumeTime                  : Sample(8),
      eventId                      : Sample(8),
      emm                          : Sample(1),
      symbolIndex                  : Sample(4),
      executionId                  : Sample(4),
      crossOrderIndicator          : Sample(1),
      tradeTime                    : Sample(8),
      publicationTime              : Sample(8),
      sessionOptional              : Sample(1),
      tradeType                    : Sample(1),
      settlementPeriodOptional     : Sample(1),
      settlementFlagOptional       : Sample(1),
      guaranteeFlagOptional        : Sample(1),
      shortTradeDeclarationsGroups : ShortTradeDeclarationsGroups ]

EncodeDcShortTradeDeclarationMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.eventId
        \o message.emm
        \o message.symbolIndex
        \o message.executionId
        \o message.crossOrderIndicator
        \o message.tradeTime
        \o message.publicationTime
        \o message.sessionOptional
        \o message.tradeType
        \o message.settlementPeriodOptional
        \o message.settlementFlagOptional
        \o message.guaranteeFlagOptional
        \o EncodeShortTradeDeclarationsGroups(message.shortTradeDeclarationsGroups)

DecodeDcShortTradeDeclarationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET eventId == ReadBytes(consumeTime.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET emm == ReadBytes(eventId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(emm.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET executionId == ReadBytes(symbolIndex.rest, 4) IN IF ~executionId.ok THEN Fail ELSE
    LET crossOrderIndicator == ReadBytes(executionId.rest, 1) IN IF ~crossOrderIndicator.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(crossOrderIndicator.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    LET publicationTime == ReadBytes(tradeTime.rest, 8) IN IF ~publicationTime.ok THEN Fail ELSE
    LET sessionOptional == ReadBytes(publicationTime.rest, 1) IN IF ~sessionOptional.ok THEN Fail ELSE
    LET tradeType == ReadBytes(sessionOptional.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET settlementPeriodOptional == ReadBytes(tradeType.rest, 1) IN IF ~settlementPeriodOptional.ok THEN Fail ELSE
    LET settlementFlagOptional == ReadBytes(settlementPeriodOptional.rest, 1) IN IF ~settlementFlagOptional.ok THEN Fail ELSE
    LET guaranteeFlagOptional == ReadBytes(settlementFlagOptional.rest, 1) IN IF ~guaranteeFlagOptional.ok THEN Fail ELSE
    LET shortTradeDeclarationsGroups == DecodeShortTradeDeclarationsGroups(guaranteeFlagOptional.rest) IN IF ~shortTradeDeclarationsGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                    |-> msgSeqNum.value,
         produceTime                  |-> produceTime.value,
         consumeTime                  |-> consumeTime.value,
         eventId                      |-> eventId.value,
         emm                          |-> emm.value,
         symbolIndex                  |-> symbolIndex.value,
         executionId                  |-> executionId.value,
         crossOrderIndicator          |-> crossOrderIndicator.value,
         tradeTime                    |-> tradeTime.value,
         publicationTime              |-> publicationTime.value,
         sessionOptional              |-> sessionOptional.value,
         tradeType                    |-> tradeType.value,
         settlementPeriodOptional     |-> settlementPeriodOptional.value,
         settlementFlagOptional       |-> settlementFlagOptional.value,
         guaranteeFlagOptional        |-> guaranteeFlagOptional.value,
         shortTradeDeclarationsGroups |-> shortTradeDeclarationsGroups.value ], shortTradeDeclarationsGroups.rest)

ZeroDcShortTradeDeclarationMessage ==
    [ msgSeqNum                    |-> [i \in 1 .. 4 |-> 0],
      produceTime                  |-> [i \in 1 .. 8 |-> 0],
      consumeTime                  |-> [i \in 1 .. 8 |-> 0],
      eventId                      |-> [i \in 1 .. 8 |-> 0],
      emm                          |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                  |-> [i \in 1 .. 4 |-> 0],
      executionId                  |-> [i \in 1 .. 4 |-> 0],
      crossOrderIndicator          |-> [i \in 1 .. 1 |-> 0],
      tradeTime                    |-> [i \in 1 .. 8 |-> 0],
      publicationTime              |-> [i \in 1 .. 8 |-> 0],
      sessionOptional              |-> [i \in 1 .. 1 |-> 0],
      tradeType                    |-> [i \in 1 .. 1 |-> 0],
      settlementPeriodOptional     |-> [i \in 1 .. 1 |-> 0],
      settlementFlagOptional       |-> [i \in 1 .. 1 |-> 0],
      guaranteeFlagOptional        |-> [i \in 1 .. 1 |-> 0],
      shortTradeDeclarationsGroups |-> ZeroShortTradeDeclarationsGroups ]

(* Dc Short Trade Declaration Message at zero, then each field in turn at the values it is checked at *)
CheckedDcShortTradeDeclarationMessage ==
    { ZeroDcShortTradeDeclarationMessage }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.executionId = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.crossOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.publicationTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.sessionOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.settlementPeriodOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.settlementFlagOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.guaranteeFlagOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeDeclarationMessage EXCEPT !.shortTradeDeclarationsGroups = one] : one \in CheckedShortTradeDeclarationsGroups }

(***************************************************************************)
(* Dc Short Trade Declaration Cancellation Message: 61 bytes               *)
(***************************************************************************)

DcShortTradeDeclarationCancellationMessage ==
    [ msgSeqNum   : Sample(4),
      produceTime : Sample(8),
      consumeTime : Sample(8),
      bookIn      : Sample(8),
      eventId     : Sample(8),
      emm         : Sample(1),
      executionId : Sample(4),
      symbolIndex : Sample(4),
      price       : Sample(8),
      quantity    : Sample(8) ]

EncodeDcShortTradeDeclarationCancellationMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.bookIn
        \o message.eventId
        \o message.emm
        \o message.executionId
        \o message.symbolIndex
        \o message.price
        \o message.quantity

DecodeDcShortTradeDeclarationCancellationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET bookIn == ReadBytes(consumeTime.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET eventId == ReadBytes(bookIn.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET emm == ReadBytes(eventId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET executionId == ReadBytes(emm.rest, 4) IN IF ~executionId.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(executionId.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET price == ReadBytes(symbolIndex.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         produceTime |-> produceTime.value,
         consumeTime |-> consumeTime.value,
         bookIn      |-> bookIn.value,
         eventId     |-> eventId.value,
         emm         |-> emm.value,
         executionId |-> executionId.value,
         symbolIndex |-> symbolIndex.value,
         price       |-> price.value,
         quantity    |-> quantity.value ], quantity.rest)

ZeroDcShortTradeDeclarationCancellationMessage ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      produceTime |-> [i \in 1 .. 8 |-> 0],
      consumeTime |-> [i \in 1 .. 8 |-> 0],
      bookIn      |-> [i \in 1 .. 8 |-> 0],
      eventId     |-> [i \in 1 .. 8 |-> 0],
      emm         |-> [i \in 1 .. 1 |-> 0],
      executionId |-> [i \in 1 .. 4 |-> 0],
      symbolIndex |-> [i \in 1 .. 4 |-> 0],
      price       |-> [i \in 1 .. 8 |-> 0],
      quantity    |-> [i \in 1 .. 8 |-> 0] ]

(* Dc Short Trade Declaration Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedDcShortTradeDeclarationCancellationMessage ==
    { ZeroDcShortTradeDeclarationCancellationMessage }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.executionId = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroDcShortTradeDeclarationCancellationMessage EXCEPT !.quantity = one] : one \in Sample(8) }

(***************************************************************************)
(* Dc Trade Bust Declaration Message: 208 bytes                            *)
(***************************************************************************)

DcTradeBustDeclarationMessage ==
    [ msgSeqNum              : Sample(4),
      produceTime            : Sample(8),
      consumeTime            : Sample(8),
      messageSendingTime     : Sample(8),
      bookIn                 : Sample(8),
      bookOutTime            : Sample(8),
      oeginFromMember        : Sample(8),
      oegoutTimeToMe         : Sample(8),
      eventId                : Sample(8),
      declarationEventType   : Sample(1),
      firmId                 : Sample(8),
      oeSessionId            : Sample(8),
      accountType            : Sample(1),
      clientOrderId          : Sample(8),
      emm                    : Sample(1),
      declarationId          : Sample(8),
      declarationStatus      : Sample(1),
      priceOptional          : Sample(8),
      quantityOptional       : Sample(8),
      side                   : Sample(1),
      symbolIndex            : Sample(4),
      operationType          : Sample(1),
      enteringCounterparty   : Sample(8),
      traderId               : Sample(16),
      investorId             : Sample(16),
      freeText               : Sample(18),
      clearingFirmIdOptional : Sample(8),
      clearingAccount        : Sample(16) ]

EncodeDcTradeBustDeclarationMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.messageSendingTime
        \o message.bookIn
        \o message.bookOutTime
        \o message.oeginFromMember
        \o message.oegoutTimeToMe
        \o message.eventId
        \o message.declarationEventType
        \o message.firmId
        \o message.oeSessionId
        \o message.accountType
        \o message.clientOrderId
        \o message.emm
        \o message.declarationId
        \o message.declarationStatus
        \o message.priceOptional
        \o message.quantityOptional
        \o message.side
        \o message.symbolIndex
        \o message.operationType
        \o message.enteringCounterparty
        \o message.traderId
        \o message.investorId
        \o message.freeText
        \o message.clearingFirmIdOptional
        \o message.clearingAccount

DecodeDcTradeBustDeclarationMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET messageSendingTime == ReadBytes(consumeTime.rest, 8) IN IF ~messageSendingTime.ok THEN Fail ELSE
    LET bookIn == ReadBytes(messageSendingTime.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET oeginFromMember == ReadBytes(bookOutTime.rest, 8) IN IF ~oeginFromMember.ok THEN Fail ELSE
    LET oegoutTimeToMe == ReadBytes(oeginFromMember.rest, 8) IN IF ~oegoutTimeToMe.ok THEN Fail ELSE
    LET eventId == ReadBytes(oegoutTimeToMe.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET declarationEventType == ReadBytes(eventId.rest, 1) IN IF ~declarationEventType.ok THEN Fail ELSE
    LET firmId == ReadBytes(declarationEventType.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oeSessionId == ReadBytes(firmId.rest, 8) IN IF ~oeSessionId.ok THEN Fail ELSE
    LET accountType == ReadBytes(oeSessionId.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(accountType.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET emm == ReadBytes(clientOrderId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET declarationId == ReadBytes(emm.rest, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET declarationStatus == ReadBytes(declarationId.rest, 1) IN IF ~declarationStatus.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(declarationStatus.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET quantityOptional == ReadBytes(priceOptional.rest, 8) IN IF ~quantityOptional.ok THEN Fail ELSE
    LET side == ReadBytes(quantityOptional.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(side.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET operationType == ReadBytes(symbolIndex.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET enteringCounterparty == ReadBytes(operationType.rest, 8) IN IF ~enteringCounterparty.ok THEN Fail ELSE
    LET traderId == ReadBytes(enteringCounterparty.rest, 16) IN IF ~traderId.ok THEN Fail ELSE
    LET investorId == ReadBytes(traderId.rest, 16) IN IF ~investorId.ok THEN Fail ELSE
    LET freeText == ReadBytes(investorId.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET clearingFirmIdOptional == ReadBytes(freeText.rest, 8) IN IF ~clearingFirmIdOptional.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirmIdOptional.rest, 16) IN IF ~clearingAccount.ok THEN Fail ELSE
    Ok([ msgSeqNum              |-> msgSeqNum.value,
         produceTime            |-> produceTime.value,
         consumeTime            |-> consumeTime.value,
         messageSendingTime     |-> messageSendingTime.value,
         bookIn                 |-> bookIn.value,
         bookOutTime            |-> bookOutTime.value,
         oeginFromMember        |-> oeginFromMember.value,
         oegoutTimeToMe         |-> oegoutTimeToMe.value,
         eventId                |-> eventId.value,
         declarationEventType   |-> declarationEventType.value,
         firmId                 |-> firmId.value,
         oeSessionId            |-> oeSessionId.value,
         accountType            |-> accountType.value,
         clientOrderId          |-> clientOrderId.value,
         emm                    |-> emm.value,
         declarationId          |-> declarationId.value,
         declarationStatus      |-> declarationStatus.value,
         priceOptional          |-> priceOptional.value,
         quantityOptional       |-> quantityOptional.value,
         side                   |-> side.value,
         symbolIndex            |-> symbolIndex.value,
         operationType          |-> operationType.value,
         enteringCounterparty   |-> enteringCounterparty.value,
         traderId               |-> traderId.value,
         investorId             |-> investorId.value,
         freeText               |-> freeText.value,
         clearingFirmIdOptional |-> clearingFirmIdOptional.value,
         clearingAccount        |-> clearingAccount.value ], clearingAccount.rest)

ZeroDcTradeBustDeclarationMessage ==
    [ msgSeqNum              |-> [i \in 1 .. 4 |-> 0],
      produceTime            |-> [i \in 1 .. 8 |-> 0],
      consumeTime            |-> [i \in 1 .. 8 |-> 0],
      messageSendingTime     |-> [i \in 1 .. 8 |-> 0],
      bookIn                 |-> [i \in 1 .. 8 |-> 0],
      bookOutTime            |-> [i \in 1 .. 8 |-> 0],
      oeginFromMember        |-> [i \in 1 .. 8 |-> 0],
      oegoutTimeToMe         |-> [i \in 1 .. 8 |-> 0],
      eventId                |-> [i \in 1 .. 8 |-> 0],
      declarationEventType   |-> [i \in 1 .. 1 |-> 0],
      firmId                 |-> [i \in 1 .. 8 |-> 0],
      oeSessionId            |-> [i \in 1 .. 8 |-> 0],
      accountType            |-> [i \in 1 .. 1 |-> 0],
      clientOrderId          |-> [i \in 1 .. 8 |-> 0],
      emm                    |-> [i \in 1 .. 1 |-> 0],
      declarationId          |-> [i \in 1 .. 8 |-> 0],
      declarationStatus      |-> [i \in 1 .. 1 |-> 0],
      priceOptional          |-> [i \in 1 .. 8 |-> 0],
      quantityOptional       |-> [i \in 1 .. 8 |-> 0],
      side                   |-> [i \in 1 .. 1 |-> 0],
      symbolIndex            |-> [i \in 1 .. 4 |-> 0],
      operationType          |-> [i \in 1 .. 1 |-> 0],
      enteringCounterparty   |-> [i \in 1 .. 8 |-> 0],
      traderId               |-> [i \in 1 .. 16 |-> 0],
      investorId             |-> [i \in 1 .. 16 |-> 0],
      freeText               |-> [i \in 1 .. 18 |-> 0],
      clearingFirmIdOptional |-> [i \in 1 .. 8 |-> 0],
      clearingAccount        |-> [i \in 1 .. 16 |-> 0] ]

(* Dc Trade Bust Declaration Message at zero, then each field in turn at the values it is checked at *)
CheckedDcTradeBustDeclarationMessage ==
    { ZeroDcTradeBustDeclarationMessage }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.messageSendingTime = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.oeginFromMember = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.oegoutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.declarationEventType = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.oeSessionId = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.declarationStatus = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.quantityOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.enteringCounterparty = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.traderId = one] : one \in Sample(16) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.investorId = one] : one \in Sample(16) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.clearingFirmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeBustDeclarationMessage EXCEPT !.clearingAccount = one] : one \in Sample(16) }

(***************************************************************************)
(* Matched Orders Group: 140 bytes                                         *)
(***************************************************************************)

MatchedOrdersGroup ==
    [ orderId                     : Sample(8),
      orderSide                   : Sample(1),
      orderType                   : Sample(1),
      timeInForce                 : Sample(1),
      orderPx                     : Sample(8),
      clientId                    : Sample(8),
      technicalOrigin             : Sample(1),
      openClose                   : Sample(2),
      clientOrderId               : Sample(8),
      firmId                      : Sample(8),
      oePartitionIdOptional       : Sample(2),
      logicalAccessIdOptional     : Sample(4),
      bookInOptional              : Sample(8),
      tradeQualifierOptional      : Sample(1),
      accountTypeInternalOptional : Sample(1),
      lpRoleOptional              : Sample(1),
      clearingAccount             : Sample(16),
      freeText                    : Sample(18),
      clearingFirmIdOptional      : Sample(8),
      traderId                    : Sample(16),
      originalInvestorId          : Sample(16),
      crossOrderIndicatorOptional : Sample(1),
      clearingInstruction         : Sample(2) ]

EncodeMatchedOrdersGroup(message) ==
    message.orderId
        \o message.orderSide
        \o message.orderType
        \o message.timeInForce
        \o message.orderPx
        \o message.clientId
        \o message.technicalOrigin
        \o message.openClose
        \o message.clientOrderId
        \o message.firmId
        \o message.oePartitionIdOptional
        \o message.logicalAccessIdOptional
        \o message.bookInOptional
        \o message.tradeQualifierOptional
        \o message.accountTypeInternalOptional
        \o message.lpRoleOptional
        \o message.clearingAccount
        \o message.freeText
        \o message.clearingFirmIdOptional
        \o message.traderId
        \o message.originalInvestorId
        \o message.crossOrderIndicatorOptional
        \o message.clearingInstruction

DecodeMatchedOrdersGroup(bytes) ==
    LET orderId == ReadBytes(bytes, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderSide == ReadBytes(orderId.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    LET orderType == ReadBytes(orderSide.rest, 1) IN IF ~orderType.ok THEN Fail ELSE
    LET timeInForce == ReadBytes(orderType.rest, 1) IN IF ~timeInForce.ok THEN Fail ELSE
    LET orderPx == ReadBytes(timeInForce.rest, 8) IN IF ~orderPx.ok THEN Fail ELSE
    LET clientId == ReadBytes(orderPx.rest, 8) IN IF ~clientId.ok THEN Fail ELSE
    LET technicalOrigin == ReadBytes(clientId.rest, 1) IN IF ~technicalOrigin.ok THEN Fail ELSE
    LET openClose == ReadBytes(technicalOrigin.rest, 2) IN IF ~openClose.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(openClose.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET firmId == ReadBytes(clientOrderId.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oePartitionIdOptional == ReadBytes(firmId.rest, 2) IN IF ~oePartitionIdOptional.ok THEN Fail ELSE
    LET logicalAccessIdOptional == ReadBytes(oePartitionIdOptional.rest, 4) IN IF ~logicalAccessIdOptional.ok THEN Fail ELSE
    LET bookInOptional == ReadBytes(logicalAccessIdOptional.rest, 8) IN IF ~bookInOptional.ok THEN Fail ELSE
    LET tradeQualifierOptional == ReadBytes(bookInOptional.rest, 1) IN IF ~tradeQualifierOptional.ok THEN Fail ELSE
    LET accountTypeInternalOptional == ReadBytes(tradeQualifierOptional.rest, 1) IN IF ~accountTypeInternalOptional.ok THEN Fail ELSE
    LET lpRoleOptional == ReadBytes(accountTypeInternalOptional.rest, 1) IN IF ~lpRoleOptional.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(lpRoleOptional.rest, 16) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET freeText == ReadBytes(clearingAccount.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET clearingFirmIdOptional == ReadBytes(freeText.rest, 8) IN IF ~clearingFirmIdOptional.ok THEN Fail ELSE
    LET traderId == ReadBytes(clearingFirmIdOptional.rest, 16) IN IF ~traderId.ok THEN Fail ELSE
    LET originalInvestorId == ReadBytes(traderId.rest, 16) IN IF ~originalInvestorId.ok THEN Fail ELSE
    LET crossOrderIndicatorOptional == ReadBytes(originalInvestorId.rest, 1) IN IF ~crossOrderIndicatorOptional.ok THEN Fail ELSE
    LET clearingInstruction == ReadBytes(crossOrderIndicatorOptional.rest, 2) IN IF ~clearingInstruction.ok THEN Fail ELSE
    Ok([ orderId                     |-> orderId.value,
         orderSide                   |-> orderSide.value,
         orderType                   |-> orderType.value,
         timeInForce                 |-> timeInForce.value,
         orderPx                     |-> orderPx.value,
         clientId                    |-> clientId.value,
         technicalOrigin             |-> technicalOrigin.value,
         openClose                   |-> openClose.value,
         clientOrderId               |-> clientOrderId.value,
         firmId                      |-> firmId.value,
         oePartitionIdOptional       |-> oePartitionIdOptional.value,
         logicalAccessIdOptional     |-> logicalAccessIdOptional.value,
         bookInOptional              |-> bookInOptional.value,
         tradeQualifierOptional      |-> tradeQualifierOptional.value,
         accountTypeInternalOptional |-> accountTypeInternalOptional.value,
         lpRoleOptional              |-> lpRoleOptional.value,
         clearingAccount             |-> clearingAccount.value,
         freeText                    |-> freeText.value,
         clearingFirmIdOptional      |-> clearingFirmIdOptional.value,
         traderId                    |-> traderId.value,
         originalInvestorId          |-> originalInvestorId.value,
         crossOrderIndicatorOptional |-> crossOrderIndicatorOptional.value,
         clearingInstruction         |-> clearingInstruction.value ], clearingInstruction.rest)

ZeroMatchedOrdersGroup ==
    [ orderId                     |-> [i \in 1 .. 8 |-> 0],
      orderSide                   |-> [i \in 1 .. 1 |-> 0],
      orderType                   |-> [i \in 1 .. 1 |-> 0],
      timeInForce                 |-> [i \in 1 .. 1 |-> 0],
      orderPx                     |-> [i \in 1 .. 8 |-> 0],
      clientId                    |-> [i \in 1 .. 8 |-> 0],
      technicalOrigin             |-> [i \in 1 .. 1 |-> 0],
      openClose                   |-> [i \in 1 .. 2 |-> 0],
      clientOrderId               |-> [i \in 1 .. 8 |-> 0],
      firmId                      |-> [i \in 1 .. 8 |-> 0],
      oePartitionIdOptional       |-> [i \in 1 .. 2 |-> 0],
      logicalAccessIdOptional     |-> [i \in 1 .. 4 |-> 0],
      bookInOptional              |-> [i \in 1 .. 8 |-> 0],
      tradeQualifierOptional      |-> [i \in 1 .. 1 |-> 0],
      accountTypeInternalOptional |-> [i \in 1 .. 1 |-> 0],
      lpRoleOptional              |-> [i \in 1 .. 1 |-> 0],
      clearingAccount             |-> [i \in 1 .. 16 |-> 0],
      freeText                    |-> [i \in 1 .. 18 |-> 0],
      clearingFirmIdOptional      |-> [i \in 1 .. 8 |-> 0],
      traderId                    |-> [i \in 1 .. 16 |-> 0],
      originalInvestorId          |-> [i \in 1 .. 16 |-> 0],
      crossOrderIndicatorOptional |-> [i \in 1 .. 1 |-> 0],
      clearingInstruction         |-> [i \in 1 .. 2 |-> 0] ]

(* Matched Orders Group at zero, then each field in turn at the values it is checked at *)
CheckedMatchedOrdersGroup ==
    { ZeroMatchedOrdersGroup }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.orderSide = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.orderType = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.timeInForce = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.orderPx = one] : one \in Sample(8) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.clientId = one] : one \in Sample(8) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.technicalOrigin = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.openClose = one] : one \in Sample(2) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.oePartitionIdOptional = one] : one \in Sample(2) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.logicalAccessIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.bookInOptional = one] : one \in Sample(8) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.tradeQualifierOptional = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.accountTypeInternalOptional = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.lpRoleOptional = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.clearingAccount = one] : one \in Sample(16) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.clearingFirmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.traderId = one] : one \in Sample(16) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.originalInvestorId = one] : one \in Sample(16) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.crossOrderIndicatorOptional = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroup EXCEPT !.clearingInstruction = one] : one \in Sample(2) }

(* A run of Matched Orders Group, written one after another *)
RECURSIVE EncodeMatchedOrdersGroupList(_)
EncodeMatchedOrdersGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMatchedOrdersGroup(Head(messages)) \o EncodeMatchedOrdersGroupList(Tail(messages))

(* As many Matched Orders Group as the field that counts them says *)
RECURSIVE ReadMatchedOrdersGroupList(_, _)
ReadMatchedOrdersGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMatchedOrdersGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMatchedOrdersGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Matched Orders Group of each kind, for the lists that carry them *)
OneMatchedOrdersGroup == { ZeroMatchedOrdersGroup }

(***************************************************************************)
(* Matched Orders Groups                                                   *)
(***************************************************************************)

MatchedOrdersGroups ==
    [ blockLengthShort   : Sample(1),
      matchedOrdersGroup : SampleLists(OneMatchedOrdersGroup) ]

EncodeMatchedOrdersGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.matchedOrdersGroup), 1)
        \o EncodeMatchedOrdersGroupList(message.matchedOrdersGroup)

DecodeMatchedOrdersGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET matchedOrdersGroup == ReadMatchedOrdersGroupList(numInGroup.rest, numInGroup.value) IN IF ~matchedOrdersGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort   |-> blockLengthShort.value,
         matchedOrdersGroup |-> matchedOrdersGroup.value ], matchedOrdersGroup.rest)

ZeroMatchedOrdersGroups ==
    [ blockLengthShort   |-> [i \in 1 .. 1 |-> 0],
      matchedOrdersGroup |-> << >> ]

(* Matched Orders Groups at zero, then each field in turn at the values it is checked at *)
CheckedMatchedOrdersGroups ==
    { ZeroMatchedOrdersGroups }
        \cup { [ZeroMatchedOrdersGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMatchedOrdersGroups EXCEPT !.matchedOrdersGroup = one] : one \in SampleLists(OneMatchedOrdersGroup) }

(***************************************************************************)
(* Matched Declarations Group: 124 bytes                                   *)
(***************************************************************************)

MatchedDeclarationsGroup ==
    [ declarationId               : Sample(8),
      side                        : Sample(1),
      operationType               : Sample(1),
      firmId                      : Sample(8),
      oePartitionIdOptional       : Sample(2),
      logicalAccessIdOptional     : Sample(4),
      bookInOptional              : Sample(8),
      accountTypeOptional         : Sample(1),
      clientOrderId               : Sample(8),
      freeText                    : Sample(18),
      clearingFirmIdOptional      : Sample(8),
      clearingAccount             : Sample(16),
      principalCode               : Sample(8),
      crossOrderIndicatorOptional : Sample(1),
      traderId                    : Sample(16),
      investorId                  : Sample(16) ]

EncodeMatchedDeclarationsGroup(message) ==
    message.declarationId
        \o message.side
        \o message.operationType
        \o message.firmId
        \o message.oePartitionIdOptional
        \o message.logicalAccessIdOptional
        \o message.bookInOptional
        \o message.accountTypeOptional
        \o message.clientOrderId
        \o message.freeText
        \o message.clearingFirmIdOptional
        \o message.clearingAccount
        \o message.principalCode
        \o message.crossOrderIndicatorOptional
        \o message.traderId
        \o message.investorId

DecodeMatchedDeclarationsGroup(bytes) ==
    LET declarationId == ReadBytes(bytes, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET side == ReadBytes(declarationId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET operationType == ReadBytes(side.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET firmId == ReadBytes(operationType.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oePartitionIdOptional == ReadBytes(firmId.rest, 2) IN IF ~oePartitionIdOptional.ok THEN Fail ELSE
    LET logicalAccessIdOptional == ReadBytes(oePartitionIdOptional.rest, 4) IN IF ~logicalAccessIdOptional.ok THEN Fail ELSE
    LET bookInOptional == ReadBytes(logicalAccessIdOptional.rest, 8) IN IF ~bookInOptional.ok THEN Fail ELSE
    LET accountTypeOptional == ReadBytes(bookInOptional.rest, 1) IN IF ~accountTypeOptional.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(accountTypeOptional.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET freeText == ReadBytes(clientOrderId.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET clearingFirmIdOptional == ReadBytes(freeText.rest, 8) IN IF ~clearingFirmIdOptional.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirmIdOptional.rest, 16) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET principalCode == ReadBytes(clearingAccount.rest, 8) IN IF ~principalCode.ok THEN Fail ELSE
    LET crossOrderIndicatorOptional == ReadBytes(principalCode.rest, 1) IN IF ~crossOrderIndicatorOptional.ok THEN Fail ELSE
    LET traderId == ReadBytes(crossOrderIndicatorOptional.rest, 16) IN IF ~traderId.ok THEN Fail ELSE
    LET investorId == ReadBytes(traderId.rest, 16) IN IF ~investorId.ok THEN Fail ELSE
    Ok([ declarationId               |-> declarationId.value,
         side                        |-> side.value,
         operationType               |-> operationType.value,
         firmId                      |-> firmId.value,
         oePartitionIdOptional       |-> oePartitionIdOptional.value,
         logicalAccessIdOptional     |-> logicalAccessIdOptional.value,
         bookInOptional              |-> bookInOptional.value,
         accountTypeOptional         |-> accountTypeOptional.value,
         clientOrderId               |-> clientOrderId.value,
         freeText                    |-> freeText.value,
         clearingFirmIdOptional      |-> clearingFirmIdOptional.value,
         clearingAccount             |-> clearingAccount.value,
         principalCode               |-> principalCode.value,
         crossOrderIndicatorOptional |-> crossOrderIndicatorOptional.value,
         traderId                    |-> traderId.value,
         investorId                  |-> investorId.value ], investorId.rest)

ZeroMatchedDeclarationsGroup ==
    [ declarationId               |-> [i \in 1 .. 8 |-> 0],
      side                        |-> [i \in 1 .. 1 |-> 0],
      operationType               |-> [i \in 1 .. 1 |-> 0],
      firmId                      |-> [i \in 1 .. 8 |-> 0],
      oePartitionIdOptional       |-> [i \in 1 .. 2 |-> 0],
      logicalAccessIdOptional     |-> [i \in 1 .. 4 |-> 0],
      bookInOptional              |-> [i \in 1 .. 8 |-> 0],
      accountTypeOptional         |-> [i \in 1 .. 1 |-> 0],
      clientOrderId               |-> [i \in 1 .. 8 |-> 0],
      freeText                    |-> [i \in 1 .. 18 |-> 0],
      clearingFirmIdOptional      |-> [i \in 1 .. 8 |-> 0],
      clearingAccount             |-> [i \in 1 .. 16 |-> 0],
      principalCode               |-> [i \in 1 .. 8 |-> 0],
      crossOrderIndicatorOptional |-> [i \in 1 .. 1 |-> 0],
      traderId                    |-> [i \in 1 .. 16 |-> 0],
      investorId                  |-> [i \in 1 .. 16 |-> 0] ]

(* Matched Declarations Group at zero, then each field in turn at the values it is checked at *)
CheckedMatchedDeclarationsGroup ==
    { ZeroMatchedDeclarationsGroup }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.oePartitionIdOptional = one] : one \in Sample(2) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.logicalAccessIdOptional = one] : one \in Sample(4) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.bookInOptional = one] : one \in Sample(8) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.accountTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.clearingFirmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.clearingAccount = one] : one \in Sample(16) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.principalCode = one] : one \in Sample(8) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.crossOrderIndicatorOptional = one] : one \in Sample(1) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.traderId = one] : one \in Sample(16) }
        \cup { [ZeroMatchedDeclarationsGroup EXCEPT !.investorId = one] : one \in Sample(16) }

(* A run of Matched Declarations Group, written one after another *)
RECURSIVE EncodeMatchedDeclarationsGroupList(_)
EncodeMatchedDeclarationsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMatchedDeclarationsGroup(Head(messages)) \o EncodeMatchedDeclarationsGroupList(Tail(messages))

(* As many Matched Declarations Group as the field that counts them says *)
RECURSIVE ReadMatchedDeclarationsGroupList(_, _)
ReadMatchedDeclarationsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMatchedDeclarationsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMatchedDeclarationsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Matched Declarations Group of each kind, for the lists that carry them *)
OneMatchedDeclarationsGroup == { ZeroMatchedDeclarationsGroup }

(***************************************************************************)
(* Matched Declarations Groups                                             *)
(***************************************************************************)

MatchedDeclarationsGroups ==
    [ blockLengthShort         : Sample(1),
      matchedDeclarationsGroup : SampleLists(OneMatchedDeclarationsGroup) ]

EncodeMatchedDeclarationsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.matchedDeclarationsGroup), 1)
        \o EncodeMatchedDeclarationsGroupList(message.matchedDeclarationsGroup)

DecodeMatchedDeclarationsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET matchedDeclarationsGroup == ReadMatchedDeclarationsGroupList(numInGroup.rest, numInGroup.value) IN IF ~matchedDeclarationsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort         |-> blockLengthShort.value,
         matchedDeclarationsGroup |-> matchedDeclarationsGroup.value ], matchedDeclarationsGroup.rest)

ZeroMatchedDeclarationsGroups ==
    [ blockLengthShort         |-> [i \in 1 .. 1 |-> 0],
      matchedDeclarationsGroup |-> << >> ]

(* Matched Declarations Groups at zero, then each field in turn at the values it is checked at *)
CheckedMatchedDeclarationsGroups ==
    { ZeroMatchedDeclarationsGroups }
        \cup { [ZeroMatchedDeclarationsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroMatchedDeclarationsGroups EXCEPT !.matchedDeclarationsGroup = one] : one \in SampleLists(OneMatchedDeclarationsGroup) }

(***************************************************************************)
(* Dc Trade Message                                                        *)
(***************************************************************************)

DcTradeMessage ==
    [ msgSeqNum                 : Sample(4),
      produceTime               : Sample(8),
      consumeTime               : Sample(8),
      eventId                   : Sample(8),
      executionId               : Sample(4),
      quantity                  : Sample(8),
      priceOptional             : Sample(8),
      tradeTime                 : Sample(8),
      publicationTime           : Sample(8),
      sessionOptional           : Sample(1),
      execPhase                 : Sample(1),
      transparencyIndicator     : Sample(1),
      tradeQualifier            : Sample(1),
      settlementPeriodOptional  : Sample(1),
      settlementFlagOptional    : Sample(1),
      guaranteeFlagOptional     : Sample(1),
      counterpartyReasonType    : Sample(1),
      symbolIndex               : Sample(4),
      emm                       : Sample(1),
      tradeType                 : Sample(1),
      matchedOrdersGroups       : MatchedOrdersGroups,
      matchedDeclarationsGroups : MatchedDeclarationsGroups ]

EncodeDcTradeMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.eventId
        \o message.executionId
        \o message.quantity
        \o message.priceOptional
        \o message.tradeTime
        \o message.publicationTime
        \o message.sessionOptional
        \o message.execPhase
        \o message.transparencyIndicator
        \o message.tradeQualifier
        \o message.settlementPeriodOptional
        \o message.settlementFlagOptional
        \o message.guaranteeFlagOptional
        \o message.counterpartyReasonType
        \o message.symbolIndex
        \o message.emm
        \o message.tradeType
        \o EncodeMatchedOrdersGroups(message.matchedOrdersGroups)
        \o EncodeMatchedDeclarationsGroups(message.matchedDeclarationsGroups)

DecodeDcTradeMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET eventId == ReadBytes(consumeTime.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET executionId == ReadBytes(eventId.rest, 4) IN IF ~executionId.ok THEN Fail ELSE
    LET quantity == ReadBytes(executionId.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET priceOptional == ReadBytes(quantity.rest, 8) IN IF ~priceOptional.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(priceOptional.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    LET publicationTime == ReadBytes(tradeTime.rest, 8) IN IF ~publicationTime.ok THEN Fail ELSE
    LET sessionOptional == ReadBytes(publicationTime.rest, 1) IN IF ~sessionOptional.ok THEN Fail ELSE
    LET execPhase == ReadBytes(sessionOptional.rest, 1) IN IF ~execPhase.ok THEN Fail ELSE
    LET transparencyIndicator == ReadBytes(execPhase.rest, 1) IN IF ~transparencyIndicator.ok THEN Fail ELSE
    LET tradeQualifier == ReadBytes(transparencyIndicator.rest, 1) IN IF ~tradeQualifier.ok THEN Fail ELSE
    LET settlementPeriodOptional == ReadBytes(tradeQualifier.rest, 1) IN IF ~settlementPeriodOptional.ok THEN Fail ELSE
    LET settlementFlagOptional == ReadBytes(settlementPeriodOptional.rest, 1) IN IF ~settlementFlagOptional.ok THEN Fail ELSE
    LET guaranteeFlagOptional == ReadBytes(settlementFlagOptional.rest, 1) IN IF ~guaranteeFlagOptional.ok THEN Fail ELSE
    LET counterpartyReasonType == ReadBytes(guaranteeFlagOptional.rest, 1) IN IF ~counterpartyReasonType.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(counterpartyReasonType.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET tradeType == ReadBytes(emm.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET matchedOrdersGroups == DecodeMatchedOrdersGroups(tradeType.rest) IN IF ~matchedOrdersGroups.ok THEN Fail ELSE
    LET matchedDeclarationsGroups == DecodeMatchedDeclarationsGroups(matchedOrdersGroups.rest) IN IF ~matchedDeclarationsGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                 |-> msgSeqNum.value,
         produceTime               |-> produceTime.value,
         consumeTime               |-> consumeTime.value,
         eventId                   |-> eventId.value,
         executionId               |-> executionId.value,
         quantity                  |-> quantity.value,
         priceOptional             |-> priceOptional.value,
         tradeTime                 |-> tradeTime.value,
         publicationTime           |-> publicationTime.value,
         sessionOptional           |-> sessionOptional.value,
         execPhase                 |-> execPhase.value,
         transparencyIndicator     |-> transparencyIndicator.value,
         tradeQualifier            |-> tradeQualifier.value,
         settlementPeriodOptional  |-> settlementPeriodOptional.value,
         settlementFlagOptional    |-> settlementFlagOptional.value,
         guaranteeFlagOptional     |-> guaranteeFlagOptional.value,
         counterpartyReasonType    |-> counterpartyReasonType.value,
         symbolIndex               |-> symbolIndex.value,
         emm                       |-> emm.value,
         tradeType                 |-> tradeType.value,
         matchedOrdersGroups       |-> matchedOrdersGroups.value,
         matchedDeclarationsGroups |-> matchedDeclarationsGroups.value ], matchedDeclarationsGroups.rest)

ZeroDcTradeMessage ==
    [ msgSeqNum                 |-> [i \in 1 .. 4 |-> 0],
      produceTime               |-> [i \in 1 .. 8 |-> 0],
      consumeTime               |-> [i \in 1 .. 8 |-> 0],
      eventId                   |-> [i \in 1 .. 8 |-> 0],
      executionId               |-> [i \in 1 .. 4 |-> 0],
      quantity                  |-> [i \in 1 .. 8 |-> 0],
      priceOptional             |-> [i \in 1 .. 8 |-> 0],
      tradeTime                 |-> [i \in 1 .. 8 |-> 0],
      publicationTime           |-> [i \in 1 .. 8 |-> 0],
      sessionOptional           |-> [i \in 1 .. 1 |-> 0],
      execPhase                 |-> [i \in 1 .. 1 |-> 0],
      transparencyIndicator     |-> [i \in 1 .. 1 |-> 0],
      tradeQualifier            |-> [i \in 1 .. 1 |-> 0],
      settlementPeriodOptional  |-> [i \in 1 .. 1 |-> 0],
      settlementFlagOptional    |-> [i \in 1 .. 1 |-> 0],
      guaranteeFlagOptional     |-> [i \in 1 .. 1 |-> 0],
      counterpartyReasonType    |-> [i \in 1 .. 1 |-> 0],
      symbolIndex               |-> [i \in 1 .. 4 |-> 0],
      emm                       |-> [i \in 1 .. 1 |-> 0],
      tradeType                 |-> [i \in 1 .. 1 |-> 0],
      matchedOrdersGroups       |-> ZeroMatchedOrdersGroups,
      matchedDeclarationsGroups |-> ZeroMatchedDeclarationsGroups ]

(* Dc Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedDcTradeMessage ==
    { ZeroDcTradeMessage }
        \cup { [ZeroDcTradeMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcTradeMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeMessage EXCEPT !.executionId = one] : one \in Sample(4) }
        \cup { [ZeroDcTradeMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeMessage EXCEPT !.priceOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeMessage EXCEPT !.publicationTime = one] : one \in Sample(8) }
        \cup { [ZeroDcTradeMessage EXCEPT !.sessionOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.execPhase = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.transparencyIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.tradeQualifier = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.settlementPeriodOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.settlementFlagOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.guaranteeFlagOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.counterpartyReasonType = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcTradeMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroDcTradeMessage EXCEPT !.matchedOrdersGroups = one] : one \in CheckedMatchedOrdersGroups }
        \cup { [ZeroDcTradeMessage EXCEPT !.matchedDeclarationsGroups = one] : one \in CheckedMatchedDeclarationsGroups }

(***************************************************************************)
(* Dc Short Declaration Fill Message: 228 bytes                            *)
(***************************************************************************)

DcShortDeclarationFillMessage ==
    [ msgSeqNum                : Sample(4),
      produceTime              : Sample(8),
      consumeTime              : Sample(8),
      messageSendingTime       : Sample(8),
      bookIn                   : Sample(8),
      bookOutTime              : Sample(8),
      oeginFromMember          : Sample(8),
      oegoutTimeToMe           : Sample(8),
      operationType            : Sample(1),
      declarationEventType     : Sample(1),
      declarationStatus        : Sample(1),
      eventId                  : Sample(8),
      emm                      : Sample(1),
      symbolIndex              : Sample(4),
      declarationId            : Sample(8),
      price                    : Sample(8),
      quantity                 : Sample(8),
      side                     : Sample(1),
      crossOrderIndicator      : Sample(1),
      tradeTime                : Sample(8),
      enteringCounterparty     : Sample(8),
      sessionOptional          : Sample(1),
      tradeType                : Sample(1),
      firmId                   : Sample(8),
      oePartitionId            : Sample(2),
      logicalAccessId          : Sample(4),
      traderId                 : Sample(16),
      investorId               : Sample(16),
      principalCode            : Sample(8),
      clearingFirmIdOptional   : Sample(8),
      clearingAccount          : Sample(16),
      accountType              : Sample(1),
      clientOrderId            : Sample(8),
      freeText                 : Sample(18),
      settlementPeriodOptional : Sample(1),
      settlementFlagOptional   : Sample(1),
      guaranteeFlagOptional    : Sample(1) ]

EncodeDcShortDeclarationFillMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.messageSendingTime
        \o message.bookIn
        \o message.bookOutTime
        \o message.oeginFromMember
        \o message.oegoutTimeToMe
        \o message.operationType
        \o message.declarationEventType
        \o message.declarationStatus
        \o message.eventId
        \o message.emm
        \o message.symbolIndex
        \o message.declarationId
        \o message.price
        \o message.quantity
        \o message.side
        \o message.crossOrderIndicator
        \o message.tradeTime
        \o message.enteringCounterparty
        \o message.sessionOptional
        \o message.tradeType
        \o message.firmId
        \o message.oePartitionId
        \o message.logicalAccessId
        \o message.traderId
        \o message.investorId
        \o message.principalCode
        \o message.clearingFirmIdOptional
        \o message.clearingAccount
        \o message.accountType
        \o message.clientOrderId
        \o message.freeText
        \o message.settlementPeriodOptional
        \o message.settlementFlagOptional
        \o message.guaranteeFlagOptional

DecodeDcShortDeclarationFillMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET messageSendingTime == ReadBytes(consumeTime.rest, 8) IN IF ~messageSendingTime.ok THEN Fail ELSE
    LET bookIn == ReadBytes(messageSendingTime.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET oeginFromMember == ReadBytes(bookOutTime.rest, 8) IN IF ~oeginFromMember.ok THEN Fail ELSE
    LET oegoutTimeToMe == ReadBytes(oeginFromMember.rest, 8) IN IF ~oegoutTimeToMe.ok THEN Fail ELSE
    LET operationType == ReadBytes(oegoutTimeToMe.rest, 1) IN IF ~operationType.ok THEN Fail ELSE
    LET declarationEventType == ReadBytes(operationType.rest, 1) IN IF ~declarationEventType.ok THEN Fail ELSE
    LET declarationStatus == ReadBytes(declarationEventType.rest, 1) IN IF ~declarationStatus.ok THEN Fail ELSE
    LET eventId == ReadBytes(declarationStatus.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET emm == ReadBytes(eventId.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(emm.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET declarationId == ReadBytes(symbolIndex.rest, 8) IN IF ~declarationId.ok THEN Fail ELSE
    LET price == ReadBytes(declarationId.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET side == ReadBytes(quantity.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET crossOrderIndicator == ReadBytes(side.rest, 1) IN IF ~crossOrderIndicator.ok THEN Fail ELSE
    LET tradeTime == ReadBytes(crossOrderIndicator.rest, 8) IN IF ~tradeTime.ok THEN Fail ELSE
    LET enteringCounterparty == ReadBytes(tradeTime.rest, 8) IN IF ~enteringCounterparty.ok THEN Fail ELSE
    LET sessionOptional == ReadBytes(enteringCounterparty.rest, 1) IN IF ~sessionOptional.ok THEN Fail ELSE
    LET tradeType == ReadBytes(sessionOptional.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET firmId == ReadBytes(tradeType.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET oePartitionId == ReadBytes(firmId.rest, 2) IN IF ~oePartitionId.ok THEN Fail ELSE
    LET logicalAccessId == ReadBytes(oePartitionId.rest, 4) IN IF ~logicalAccessId.ok THEN Fail ELSE
    LET traderId == ReadBytes(logicalAccessId.rest, 16) IN IF ~traderId.ok THEN Fail ELSE
    LET investorId == ReadBytes(traderId.rest, 16) IN IF ~investorId.ok THEN Fail ELSE
    LET principalCode == ReadBytes(investorId.rest, 8) IN IF ~principalCode.ok THEN Fail ELSE
    LET clearingFirmIdOptional == ReadBytes(principalCode.rest, 8) IN IF ~clearingFirmIdOptional.ok THEN Fail ELSE
    LET clearingAccount == ReadBytes(clearingFirmIdOptional.rest, 16) IN IF ~clearingAccount.ok THEN Fail ELSE
    LET accountType == ReadBytes(clearingAccount.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(accountType.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET freeText == ReadBytes(clientOrderId.rest, 18) IN IF ~freeText.ok THEN Fail ELSE
    LET settlementPeriodOptional == ReadBytes(freeText.rest, 1) IN IF ~settlementPeriodOptional.ok THEN Fail ELSE
    LET settlementFlagOptional == ReadBytes(settlementPeriodOptional.rest, 1) IN IF ~settlementFlagOptional.ok THEN Fail ELSE
    LET guaranteeFlagOptional == ReadBytes(settlementFlagOptional.rest, 1) IN IF ~guaranteeFlagOptional.ok THEN Fail ELSE
    Ok([ msgSeqNum                |-> msgSeqNum.value,
         produceTime              |-> produceTime.value,
         consumeTime              |-> consumeTime.value,
         messageSendingTime       |-> messageSendingTime.value,
         bookIn                   |-> bookIn.value,
         bookOutTime              |-> bookOutTime.value,
         oeginFromMember          |-> oeginFromMember.value,
         oegoutTimeToMe           |-> oegoutTimeToMe.value,
         operationType            |-> operationType.value,
         declarationEventType     |-> declarationEventType.value,
         declarationStatus        |-> declarationStatus.value,
         eventId                  |-> eventId.value,
         emm                      |-> emm.value,
         symbolIndex              |-> symbolIndex.value,
         declarationId            |-> declarationId.value,
         price                    |-> price.value,
         quantity                 |-> quantity.value,
         side                     |-> side.value,
         crossOrderIndicator      |-> crossOrderIndicator.value,
         tradeTime                |-> tradeTime.value,
         enteringCounterparty     |-> enteringCounterparty.value,
         sessionOptional          |-> sessionOptional.value,
         tradeType                |-> tradeType.value,
         firmId                   |-> firmId.value,
         oePartitionId            |-> oePartitionId.value,
         logicalAccessId          |-> logicalAccessId.value,
         traderId                 |-> traderId.value,
         investorId               |-> investorId.value,
         principalCode            |-> principalCode.value,
         clearingFirmIdOptional   |-> clearingFirmIdOptional.value,
         clearingAccount          |-> clearingAccount.value,
         accountType              |-> accountType.value,
         clientOrderId            |-> clientOrderId.value,
         freeText                 |-> freeText.value,
         settlementPeriodOptional |-> settlementPeriodOptional.value,
         settlementFlagOptional   |-> settlementFlagOptional.value,
         guaranteeFlagOptional    |-> guaranteeFlagOptional.value ], guaranteeFlagOptional.rest)

ZeroDcShortDeclarationFillMessage ==
    [ msgSeqNum                |-> [i \in 1 .. 4 |-> 0],
      produceTime              |-> [i \in 1 .. 8 |-> 0],
      consumeTime              |-> [i \in 1 .. 8 |-> 0],
      messageSendingTime       |-> [i \in 1 .. 8 |-> 0],
      bookIn                   |-> [i \in 1 .. 8 |-> 0],
      bookOutTime              |-> [i \in 1 .. 8 |-> 0],
      oeginFromMember          |-> [i \in 1 .. 8 |-> 0],
      oegoutTimeToMe           |-> [i \in 1 .. 8 |-> 0],
      operationType            |-> [i \in 1 .. 1 |-> 0],
      declarationEventType     |-> [i \in 1 .. 1 |-> 0],
      declarationStatus        |-> [i \in 1 .. 1 |-> 0],
      eventId                  |-> [i \in 1 .. 8 |-> 0],
      emm                      |-> [i \in 1 .. 1 |-> 0],
      symbolIndex              |-> [i \in 1 .. 4 |-> 0],
      declarationId            |-> [i \in 1 .. 8 |-> 0],
      price                    |-> [i \in 1 .. 8 |-> 0],
      quantity                 |-> [i \in 1 .. 8 |-> 0],
      side                     |-> [i \in 1 .. 1 |-> 0],
      crossOrderIndicator      |-> [i \in 1 .. 1 |-> 0],
      tradeTime                |-> [i \in 1 .. 8 |-> 0],
      enteringCounterparty     |-> [i \in 1 .. 8 |-> 0],
      sessionOptional          |-> [i \in 1 .. 1 |-> 0],
      tradeType                |-> [i \in 1 .. 1 |-> 0],
      firmId                   |-> [i \in 1 .. 8 |-> 0],
      oePartitionId            |-> [i \in 1 .. 2 |-> 0],
      logicalAccessId          |-> [i \in 1 .. 4 |-> 0],
      traderId                 |-> [i \in 1 .. 16 |-> 0],
      investorId               |-> [i \in 1 .. 16 |-> 0],
      principalCode            |-> [i \in 1 .. 8 |-> 0],
      clearingFirmIdOptional   |-> [i \in 1 .. 8 |-> 0],
      clearingAccount          |-> [i \in 1 .. 16 |-> 0],
      accountType              |-> [i \in 1 .. 1 |-> 0],
      clientOrderId            |-> [i \in 1 .. 8 |-> 0],
      freeText                 |-> [i \in 1 .. 18 |-> 0],
      settlementPeriodOptional |-> [i \in 1 .. 1 |-> 0],
      settlementFlagOptional   |-> [i \in 1 .. 1 |-> 0],
      guaranteeFlagOptional    |-> [i \in 1 .. 1 |-> 0] ]

(* Dc Short Declaration Fill Message at zero, then each field in turn at the values it is checked at *)
CheckedDcShortDeclarationFillMessage ==
    { ZeroDcShortDeclarationFillMessage }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.messageSendingTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.oeginFromMember = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.oegoutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.operationType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.declarationEventType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.declarationStatus = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.declarationId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.crossOrderIndicator = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.tradeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.enteringCounterparty = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.sessionOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.oePartitionId = one] : one \in Sample(2) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.logicalAccessId = one] : one \in Sample(4) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.traderId = one] : one \in Sample(16) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.investorId = one] : one \in Sample(16) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.principalCode = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.clearingFirmIdOptional = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.clearingAccount = one] : one \in Sample(16) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.freeText = one] : one \in Sample(18) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.settlementPeriodOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.settlementFlagOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcShortDeclarationFillMessage EXCEPT !.guaranteeFlagOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Non Modifiable Short Codes Group: 16 bytes                              *)
(***************************************************************************)

NonModifiableShortCodesGroup3 ==
    [ originalClientIdShortCode         : Sample(4),
      originalExecWFirmShortCode        : Sample(4),
      originalInvestDecisWFirmShortCode : Sample(4),
      originalNonExecBrokerShortCode    : Sample(4) ]

EncodeNonModifiableShortCodesGroup3(message) ==
    message.originalClientIdShortCode
        \o message.originalExecWFirmShortCode
        \o message.originalInvestDecisWFirmShortCode
        \o message.originalNonExecBrokerShortCode

DecodeNonModifiableShortCodesGroup3(bytes) ==
    LET originalClientIdShortCode == ReadBytes(bytes, 4) IN IF ~originalClientIdShortCode.ok THEN Fail ELSE
    LET originalExecWFirmShortCode == ReadBytes(originalClientIdShortCode.rest, 4) IN IF ~originalExecWFirmShortCode.ok THEN Fail ELSE
    LET originalInvestDecisWFirmShortCode == ReadBytes(originalExecWFirmShortCode.rest, 4) IN IF ~originalInvestDecisWFirmShortCode.ok THEN Fail ELSE
    LET originalNonExecBrokerShortCode == ReadBytes(originalInvestDecisWFirmShortCode.rest, 4) IN IF ~originalNonExecBrokerShortCode.ok THEN Fail ELSE
    Ok([ originalClientIdShortCode         |-> originalClientIdShortCode.value,
         originalExecWFirmShortCode        |-> originalExecWFirmShortCode.value,
         originalInvestDecisWFirmShortCode |-> originalInvestDecisWFirmShortCode.value,
         originalNonExecBrokerShortCode    |-> originalNonExecBrokerShortCode.value ], originalNonExecBrokerShortCode.rest)

ZeroNonModifiableShortCodesGroup3 ==
    [ originalClientIdShortCode         |-> [i \in 1 .. 4 |-> 0],
      originalExecWFirmShortCode        |-> [i \in 1 .. 4 |-> 0],
      originalInvestDecisWFirmShortCode |-> [i \in 1 .. 4 |-> 0],
      originalNonExecBrokerShortCode    |-> [i \in 1 .. 4 |-> 0] ]

(* Non Modifiable Short Codes Group at zero, then each field in turn at the values it is checked at *)
CheckedNonModifiableShortCodesGroup3 ==
    { ZeroNonModifiableShortCodesGroup3 }
        \cup { [ZeroNonModifiableShortCodesGroup3 EXCEPT !.originalClientIdShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup3 EXCEPT !.originalExecWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup3 EXCEPT !.originalInvestDecisWFirmShortCode = one] : one \in Sample(4) }
        \cup { [ZeroNonModifiableShortCodesGroup3 EXCEPT !.originalNonExecBrokerShortCode = one] : one \in Sample(4) }

(* A run of Non Modifiable Short Codes Group, written one after another *)
RECURSIVE EncodeNonModifiableShortCodesGroup3List(_)
EncodeNonModifiableShortCodesGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNonModifiableShortCodesGroup3(Head(messages)) \o EncodeNonModifiableShortCodesGroup3List(Tail(messages))

(* As many Non Modifiable Short Codes Group as the field that counts them says *)
RECURSIVE ReadNonModifiableShortCodesGroup3List(_, _)
ReadNonModifiableShortCodesGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNonModifiableShortCodesGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNonModifiableShortCodesGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Non Modifiable Short Codes Group of each kind, for the lists that carry them *)
OneNonModifiableShortCodesGroup3 == { ZeroNonModifiableShortCodesGroup3 }

(***************************************************************************)
(* Non Modifiable Short Codes Groups                                       *)
(***************************************************************************)

NonModifiableShortCodesGroups3 ==
    [ blockLengthShort             : Sample(1),
      nonModifiableShortCodesGroup : SampleLists(OneNonModifiableShortCodesGroup3) ]

EncodeNonModifiableShortCodesGroups3(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.nonModifiableShortCodesGroup), 1)
        \o EncodeNonModifiableShortCodesGroup3List(message.nonModifiableShortCodesGroup)

DecodeNonModifiableShortCodesGroups3(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET nonModifiableShortCodesGroup == ReadNonModifiableShortCodesGroup3List(numInGroup.rest, numInGroup.value) IN IF ~nonModifiableShortCodesGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort             |-> blockLengthShort.value,
         nonModifiableShortCodesGroup |-> nonModifiableShortCodesGroup.value ], nonModifiableShortCodesGroup.rest)

ZeroNonModifiableShortCodesGroups3 ==
    [ blockLengthShort             |-> [i \in 1 .. 1 |-> 0],
      nonModifiableShortCodesGroup |-> << >> ]

(* Non Modifiable Short Codes Groups at zero, then each field in turn at the values it is checked at *)
CheckedNonModifiableShortCodesGroups3 ==
    { ZeroNonModifiableShortCodesGroups3 }
        \cup { [ZeroNonModifiableShortCodesGroups3 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroNonModifiableShortCodesGroups3 EXCEPT !.nonModifiableShortCodesGroup = one] : one \in SampleLists(OneNonModifiableShortCodesGroup3) }

(***************************************************************************)
(* Short Codes Details Non Modifiable Group: 3 bytes                       *)
(***************************************************************************)

ShortCodesDetailsNonModifiableGroup3 ==
    [ originalShortCodeType  : Sample(1),
      shortCodeRole          : Sample(1),
      shortCodeRoleQualifier : Sample(1) ]

EncodeShortCodesDetailsNonModifiableGroup3(message) ==
    message.originalShortCodeType
        \o message.shortCodeRole
        \o message.shortCodeRoleQualifier

DecodeShortCodesDetailsNonModifiableGroup3(bytes) ==
    LET originalShortCodeType == ReadBytes(bytes, 1) IN IF ~originalShortCodeType.ok THEN Fail ELSE
    LET shortCodeRole == ReadBytes(originalShortCodeType.rest, 1) IN IF ~shortCodeRole.ok THEN Fail ELSE
    LET shortCodeRoleQualifier == ReadBytes(shortCodeRole.rest, 1) IN IF ~shortCodeRoleQualifier.ok THEN Fail ELSE
    Ok([ originalShortCodeType  |-> originalShortCodeType.value,
         shortCodeRole          |-> shortCodeRole.value,
         shortCodeRoleQualifier |-> shortCodeRoleQualifier.value ], shortCodeRoleQualifier.rest)

ZeroShortCodesDetailsNonModifiableGroup3 ==
    [ originalShortCodeType  |-> [i \in 1 .. 1 |-> 0],
      shortCodeRole          |-> [i \in 1 .. 1 |-> 0],
      shortCodeRoleQualifier |-> [i \in 1 .. 1 |-> 0] ]

(* Short Codes Details Non Modifiable Group at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsNonModifiableGroup3 ==
    { ZeroShortCodesDetailsNonModifiableGroup3 }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup3 EXCEPT !.originalShortCodeType = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup3 EXCEPT !.shortCodeRole = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroup3 EXCEPT !.shortCodeRoleQualifier = one] : one \in Sample(1) }

(* A run of Short Codes Details Non Modifiable Group, written one after another *)
RECURSIVE EncodeShortCodesDetailsNonModifiableGroup3List(_)
EncodeShortCodesDetailsNonModifiableGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortCodesDetailsNonModifiableGroup3(Head(messages)) \o EncodeShortCodesDetailsNonModifiableGroup3List(Tail(messages))

(* As many Short Codes Details Non Modifiable Group as the field that counts them says *)
RECURSIVE ReadShortCodesDetailsNonModifiableGroup3List(_, _)
ReadShortCodesDetailsNonModifiableGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortCodesDetailsNonModifiableGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortCodesDetailsNonModifiableGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Codes Details Non Modifiable Group of each kind, for the lists that carry them *)
OneShortCodesDetailsNonModifiableGroup3 == { ZeroShortCodesDetailsNonModifiableGroup3 }

(***************************************************************************)
(* Short Codes Details Non Modifiable Groups                               *)
(***************************************************************************)

ShortCodesDetailsNonModifiableGroups3 ==
    [ blockLengthShort                    : Sample(1),
      shortCodesDetailsNonModifiableGroup : SampleLists(OneShortCodesDetailsNonModifiableGroup3) ]

EncodeShortCodesDetailsNonModifiableGroups3(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.shortCodesDetailsNonModifiableGroup), 1)
        \o EncodeShortCodesDetailsNonModifiableGroup3List(message.shortCodesDetailsNonModifiableGroup)

DecodeShortCodesDetailsNonModifiableGroups3(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET shortCodesDetailsNonModifiableGroup == ReadShortCodesDetailsNonModifiableGroup3List(numInGroup.rest, numInGroup.value) IN IF ~shortCodesDetailsNonModifiableGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort                    |-> blockLengthShort.value,
         shortCodesDetailsNonModifiableGroup |-> shortCodesDetailsNonModifiableGroup.value ], shortCodesDetailsNonModifiableGroup.rest)

ZeroShortCodesDetailsNonModifiableGroups3 ==
    [ blockLengthShort                    |-> [i \in 1 .. 1 |-> 0],
      shortCodesDetailsNonModifiableGroup |-> << >> ]

(* Short Codes Details Non Modifiable Groups at zero, then each field in turn at the values it is checked at *)
CheckedShortCodesDetailsNonModifiableGroups3 ==
    { ZeroShortCodesDetailsNonModifiableGroups3 }
        \cup { [ZeroShortCodesDetailsNonModifiableGroups3 EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroShortCodesDetailsNonModifiableGroups3 EXCEPT !.shortCodesDetailsNonModifiableGroup = one] : one \in SampleLists(OneShortCodesDetailsNonModifiableGroup3) }

(***************************************************************************)
(* Rfq Optional Fields Group: 11 bytes                                     *)
(***************************************************************************)

RfqOptionalFieldsGroup ==
    [ limitMatchingPrice : Sample(8),
      minimumNumberOfLPs : Sample(1),
      expirationDelay    : Sample(2) ]

EncodeRfqOptionalFieldsGroup(message) ==
    message.limitMatchingPrice
        \o message.minimumNumberOfLPs
        \o message.expirationDelay

DecodeRfqOptionalFieldsGroup(bytes) ==
    LET limitMatchingPrice == ReadBytes(bytes, 8) IN IF ~limitMatchingPrice.ok THEN Fail ELSE
    LET minimumNumberOfLPs == ReadBytes(limitMatchingPrice.rest, 1) IN IF ~minimumNumberOfLPs.ok THEN Fail ELSE
    LET expirationDelay == ReadBytes(minimumNumberOfLPs.rest, 2) IN IF ~expirationDelay.ok THEN Fail ELSE
    Ok([ limitMatchingPrice |-> limitMatchingPrice.value,
         minimumNumberOfLPs |-> minimumNumberOfLPs.value,
         expirationDelay    |-> expirationDelay.value ], expirationDelay.rest)

ZeroRfqOptionalFieldsGroup ==
    [ limitMatchingPrice |-> [i \in 1 .. 8 |-> 0],
      minimumNumberOfLPs |-> [i \in 1 .. 1 |-> 0],
      expirationDelay    |-> [i \in 1 .. 2 |-> 0] ]

(* Rfq Optional Fields Group at zero, then each field in turn at the values it is checked at *)
CheckedRfqOptionalFieldsGroup ==
    { ZeroRfqOptionalFieldsGroup }
        \cup { [ZeroRfqOptionalFieldsGroup EXCEPT !.limitMatchingPrice = one] : one \in Sample(8) }
        \cup { [ZeroRfqOptionalFieldsGroup EXCEPT !.minimumNumberOfLPs = one] : one \in Sample(1) }
        \cup { [ZeroRfqOptionalFieldsGroup EXCEPT !.expirationDelay = one] : one \in Sample(2) }

(* A run of Rfq Optional Fields Group, written one after another *)
RECURSIVE EncodeRfqOptionalFieldsGroupList(_)
EncodeRfqOptionalFieldsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeRfqOptionalFieldsGroup(Head(messages)) \o EncodeRfqOptionalFieldsGroupList(Tail(messages))

(* As many Rfq Optional Fields Group as the field that counts them says *)
RECURSIVE ReadRfqOptionalFieldsGroupList(_, _)
ReadRfqOptionalFieldsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeRfqOptionalFieldsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadRfqOptionalFieldsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Rfq Optional Fields Group of each kind, for the lists that carry them *)
OneRfqOptionalFieldsGroup == { ZeroRfqOptionalFieldsGroup }

(***************************************************************************)
(* Rfq Optional Fields Groups                                              *)
(***************************************************************************)

RfqOptionalFieldsGroups ==
    [ blockLengthShort       : Sample(1),
      rfqOptionalFieldsGroup : SampleLists(OneRfqOptionalFieldsGroup) ]

EncodeRfqOptionalFieldsGroups(message) ==
    message.blockLengthShort
        \o EncodeUIntBE(Len(message.rfqOptionalFieldsGroup), 1)
        \o EncodeRfqOptionalFieldsGroupList(message.rfqOptionalFieldsGroup)

DecodeRfqOptionalFieldsGroups(bytes) ==
    LET blockLengthShort == ReadBytes(bytes, 1) IN IF ~blockLengthShort.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthShort.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET rfqOptionalFieldsGroup == ReadRfqOptionalFieldsGroupList(numInGroup.rest, numInGroup.value) IN IF ~rfqOptionalFieldsGroup.ok THEN Fail ELSE
    Ok([ blockLengthShort       |-> blockLengthShort.value,
         rfqOptionalFieldsGroup |-> rfqOptionalFieldsGroup.value ], rfqOptionalFieldsGroup.rest)

ZeroRfqOptionalFieldsGroups ==
    [ blockLengthShort       |-> [i \in 1 .. 1 |-> 0],
      rfqOptionalFieldsGroup |-> << >> ]

(* Rfq Optional Fields Groups at zero, then each field in turn at the values it is checked at *)
CheckedRfqOptionalFieldsGroups ==
    { ZeroRfqOptionalFieldsGroups }
        \cup { [ZeroRfqOptionalFieldsGroups EXCEPT !.blockLengthShort = one] : one \in Sample(1) }
        \cup { [ZeroRfqOptionalFieldsGroups EXCEPT !.rfqOptionalFieldsGroup = one] : one \in SampleLists(OneRfqOptionalFieldsGroup) }

(***************************************************************************)
(* Dc Quote Request Message                                                *)
(***************************************************************************)

DcQuoteRequestMessage ==
    [ msgSeqNum                            : Sample(4),
      produceTime                          : Sample(8),
      consumeTime                          : Sample(8),
      eventId                              : Sample(8),
      bookIn                               : Sample(8),
      bookOutTime                          : Sample(8),
      clientOrderId                        : Sample(8),
      darkExecutionInstruction             : Sample(1),
      emm                                  : Sample(1),
      endClient                            : Sample(11),
      firmId                               : Sample(8),
      firmIdPublication                    : Sample(1),
      oeSessionId                          : Sample(8),
      oeginFromMember                      : Sample(8),
      oegoutTimeToMe                       : Sample(8),
      orderId                              : Sample(8),
      orderQty                             : Sample(8),
      orderSideOptional                    : Sample(1),
      rfqStatus                            : Sample(1),
      symbolIndex                          : Sample(4),
      minOrderQty                          : Sample(8),
      sequenceTime                         : Sample(8),
      rfqType                              : Sample(1),
      nonModifiableShortCodesGroups        : NonModifiableShortCodesGroups3,
      shortCodesDetailsNonModifiableGroups : ShortCodesDetailsNonModifiableGroups3,
      rfqOptionalFieldsGroups              : RfqOptionalFieldsGroups ]

EncodeDcQuoteRequestMessage(message) ==
    message.msgSeqNum
        \o message.produceTime
        \o message.consumeTime
        \o message.eventId
        \o message.bookIn
        \o message.bookOutTime
        \o message.clientOrderId
        \o message.darkExecutionInstruction
        \o message.emm
        \o message.endClient
        \o message.firmId
        \o message.firmIdPublication
        \o message.oeSessionId
        \o message.oeginFromMember
        \o message.oegoutTimeToMe
        \o message.orderId
        \o message.orderQty
        \o message.orderSideOptional
        \o message.rfqStatus
        \o message.symbolIndex
        \o message.minOrderQty
        \o message.sequenceTime
        \o message.rfqType
        \o EncodeNonModifiableShortCodesGroups3(message.nonModifiableShortCodesGroups)
        \o EncodeShortCodesDetailsNonModifiableGroups3(message.shortCodesDetailsNonModifiableGroups)
        \o EncodeRfqOptionalFieldsGroups(message.rfqOptionalFieldsGroups)

DecodeDcQuoteRequestMessage(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET produceTime == ReadBytes(msgSeqNum.rest, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET eventId == ReadBytes(consumeTime.rest, 8) IN IF ~eventId.ok THEN Fail ELSE
    LET bookIn == ReadBytes(eventId.rest, 8) IN IF ~bookIn.ok THEN Fail ELSE
    LET bookOutTime == ReadBytes(bookIn.rest, 8) IN IF ~bookOutTime.ok THEN Fail ELSE
    LET clientOrderId == ReadBytes(bookOutTime.rest, 8) IN IF ~clientOrderId.ok THEN Fail ELSE
    LET darkExecutionInstruction == ReadBytes(clientOrderId.rest, 1) IN IF ~darkExecutionInstruction.ok THEN Fail ELSE
    LET emm == ReadBytes(darkExecutionInstruction.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET endClient == ReadBytes(emm.rest, 11) IN IF ~endClient.ok THEN Fail ELSE
    LET firmId == ReadBytes(endClient.rest, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET firmIdPublication == ReadBytes(firmId.rest, 1) IN IF ~firmIdPublication.ok THEN Fail ELSE
    LET oeSessionId == ReadBytes(firmIdPublication.rest, 8) IN IF ~oeSessionId.ok THEN Fail ELSE
    LET oeginFromMember == ReadBytes(oeSessionId.rest, 8) IN IF ~oeginFromMember.ok THEN Fail ELSE
    LET oegoutTimeToMe == ReadBytes(oeginFromMember.rest, 8) IN IF ~oegoutTimeToMe.ok THEN Fail ELSE
    LET orderId == ReadBytes(oegoutTimeToMe.rest, 8) IN IF ~orderId.ok THEN Fail ELSE
    LET orderQty == ReadBytes(orderId.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET orderSideOptional == ReadBytes(orderQty.rest, 1) IN IF ~orderSideOptional.ok THEN Fail ELSE
    LET rfqStatus == ReadBytes(orderSideOptional.rest, 1) IN IF ~rfqStatus.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(rfqStatus.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET minOrderQty == ReadBytes(symbolIndex.rest, 8) IN IF ~minOrderQty.ok THEN Fail ELSE
    LET sequenceTime == ReadBytes(minOrderQty.rest, 8) IN IF ~sequenceTime.ok THEN Fail ELSE
    LET rfqType == ReadBytes(sequenceTime.rest, 1) IN IF ~rfqType.ok THEN Fail ELSE
    LET nonModifiableShortCodesGroups == DecodeNonModifiableShortCodesGroups3(rfqType.rest) IN IF ~nonModifiableShortCodesGroups.ok THEN Fail ELSE
    LET shortCodesDetailsNonModifiableGroups == DecodeShortCodesDetailsNonModifiableGroups3(nonModifiableShortCodesGroups.rest) IN IF ~shortCodesDetailsNonModifiableGroups.ok THEN Fail ELSE
    LET rfqOptionalFieldsGroups == DecodeRfqOptionalFieldsGroups(shortCodesDetailsNonModifiableGroups.rest) IN IF ~rfqOptionalFieldsGroups.ok THEN Fail ELSE
    Ok([ msgSeqNum                            |-> msgSeqNum.value,
         produceTime                          |-> produceTime.value,
         consumeTime                          |-> consumeTime.value,
         eventId                              |-> eventId.value,
         bookIn                               |-> bookIn.value,
         bookOutTime                          |-> bookOutTime.value,
         clientOrderId                        |-> clientOrderId.value,
         darkExecutionInstruction             |-> darkExecutionInstruction.value,
         emm                                  |-> emm.value,
         endClient                            |-> endClient.value,
         firmId                               |-> firmId.value,
         firmIdPublication                    |-> firmIdPublication.value,
         oeSessionId                          |-> oeSessionId.value,
         oeginFromMember                      |-> oeginFromMember.value,
         oegoutTimeToMe                       |-> oegoutTimeToMe.value,
         orderId                              |-> orderId.value,
         orderQty                             |-> orderQty.value,
         orderSideOptional                    |-> orderSideOptional.value,
         rfqStatus                            |-> rfqStatus.value,
         symbolIndex                          |-> symbolIndex.value,
         minOrderQty                          |-> minOrderQty.value,
         sequenceTime                         |-> sequenceTime.value,
         rfqType                              |-> rfqType.value,
         nonModifiableShortCodesGroups        |-> nonModifiableShortCodesGroups.value,
         shortCodesDetailsNonModifiableGroups |-> shortCodesDetailsNonModifiableGroups.value,
         rfqOptionalFieldsGroups              |-> rfqOptionalFieldsGroups.value ], rfqOptionalFieldsGroups.rest)

ZeroDcQuoteRequestMessage ==
    [ msgSeqNum                            |-> [i \in 1 .. 4 |-> 0],
      produceTime                          |-> [i \in 1 .. 8 |-> 0],
      consumeTime                          |-> [i \in 1 .. 8 |-> 0],
      eventId                              |-> [i \in 1 .. 8 |-> 0],
      bookIn                               |-> [i \in 1 .. 8 |-> 0],
      bookOutTime                          |-> [i \in 1 .. 8 |-> 0],
      clientOrderId                        |-> [i \in 1 .. 8 |-> 0],
      darkExecutionInstruction             |-> [i \in 1 .. 1 |-> 0],
      emm                                  |-> [i \in 1 .. 1 |-> 0],
      endClient                            |-> [i \in 1 .. 11 |-> 0],
      firmId                               |-> [i \in 1 .. 8 |-> 0],
      firmIdPublication                    |-> [i \in 1 .. 1 |-> 0],
      oeSessionId                          |-> [i \in 1 .. 8 |-> 0],
      oeginFromMember                      |-> [i \in 1 .. 8 |-> 0],
      oegoutTimeToMe                       |-> [i \in 1 .. 8 |-> 0],
      orderId                              |-> [i \in 1 .. 8 |-> 0],
      orderQty                             |-> [i \in 1 .. 8 |-> 0],
      orderSideOptional                    |-> [i \in 1 .. 1 |-> 0],
      rfqStatus                            |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                          |-> [i \in 1 .. 4 |-> 0],
      minOrderQty                          |-> [i \in 1 .. 8 |-> 0],
      sequenceTime                         |-> [i \in 1 .. 8 |-> 0],
      rfqType                              |-> [i \in 1 .. 1 |-> 0],
      nonModifiableShortCodesGroups        |-> ZeroNonModifiableShortCodesGroups3,
      shortCodesDetailsNonModifiableGroups |-> ZeroShortCodesDetailsNonModifiableGroups3,
      rfqOptionalFieldsGroups              |-> ZeroRfqOptionalFieldsGroups ]

(* Dc Quote Request Message at zero, then each field in turn at the values it is checked at *)
CheckedDcQuoteRequestMessage ==
    { ZeroDcQuoteRequestMessage }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.eventId = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.bookIn = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.bookOutTime = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.clientOrderId = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.darkExecutionInstruction = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.endClient = one] : one \in Sample(11) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.firmIdPublication = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.oeSessionId = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.oeginFromMember = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.oegoutTimeToMe = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.orderId = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.orderSideOptional = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.rfqStatus = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.minOrderQty = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.sequenceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.rfqType = one] : one \in Sample(1) }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.nonModifiableShortCodesGroups = one] : one \in CheckedNonModifiableShortCodesGroups3 }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.shortCodesDetailsNonModifiableGroups = one] : one \in CheckedShortCodesDetailsNonModifiableGroups3 }
        \cup { [ZeroDcQuoteRequestMessage EXCEPT !.rfqOptionalFieldsGroups = one] : one \in CheckedRfqOptionalFieldsGroups }

(***************************************************************************)
(* Dc Clear Book Message: 38 bytes                                         *)
(***************************************************************************)

DcClearBookMessage ==
    [ produceTime     : Sample(8),
      consumeTime     : Sample(8),
      sequenceTime    : Sample(8),
      bookInTime      : Sample(8),
      symbolIndex     : Sample(4),
      emm             : Sample(1),
      clearBookOrigin : Sample(1) ]

EncodeDcClearBookMessage(message) ==
    message.produceTime
        \o message.consumeTime
        \o message.sequenceTime
        \o message.bookInTime
        \o message.symbolIndex
        \o message.emm
        \o message.clearBookOrigin

DecodeDcClearBookMessage(bytes) ==
    LET produceTime == ReadBytes(bytes, 8) IN IF ~produceTime.ok THEN Fail ELSE
    LET consumeTime == ReadBytes(produceTime.rest, 8) IN IF ~consumeTime.ok THEN Fail ELSE
    LET sequenceTime == ReadBytes(consumeTime.rest, 8) IN IF ~sequenceTime.ok THEN Fail ELSE
    LET bookInTime == ReadBytes(sequenceTime.rest, 8) IN IF ~bookInTime.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(bookInTime.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET emm == ReadBytes(symbolIndex.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET clearBookOrigin == ReadBytes(emm.rest, 1) IN IF ~clearBookOrigin.ok THEN Fail ELSE
    Ok([ produceTime     |-> produceTime.value,
         consumeTime     |-> consumeTime.value,
         sequenceTime    |-> sequenceTime.value,
         bookInTime      |-> bookInTime.value,
         symbolIndex     |-> symbolIndex.value,
         emm             |-> emm.value,
         clearBookOrigin |-> clearBookOrigin.value ], clearBookOrigin.rest)

ZeroDcClearBookMessage ==
    [ produceTime     |-> [i \in 1 .. 8 |-> 0],
      consumeTime     |-> [i \in 1 .. 8 |-> 0],
      sequenceTime    |-> [i \in 1 .. 8 |-> 0],
      bookInTime      |-> [i \in 1 .. 8 |-> 0],
      symbolIndex     |-> [i \in 1 .. 4 |-> 0],
      emm             |-> [i \in 1 .. 1 |-> 0],
      clearBookOrigin |-> [i \in 1 .. 1 |-> 0] ]

(* Dc Clear Book Message at zero, then each field in turn at the values it is checked at *)
CheckedDcClearBookMessage ==
    { ZeroDcClearBookMessage }
        \cup { [ZeroDcClearBookMessage EXCEPT !.produceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcClearBookMessage EXCEPT !.consumeTime = one] : one \in Sample(8) }
        \cup { [ZeroDcClearBookMessage EXCEPT !.sequenceTime = one] : one \in Sample(8) }
        \cup { [ZeroDcClearBookMessage EXCEPT !.bookInTime = one] : one \in Sample(8) }
        \cup { [ZeroDcClearBookMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroDcClearBookMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroDcClearBookMessage EXCEPT !.clearBookOrigin = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

DcMarketStatusChangeMessageCode == 16001  \* 0x3e81
DcPriceUpdateMessageCode == 16003  \* 0x3e83
LongOrderMessageCode == 16006  \* 0x3e86
DcShortOrderRejectMessageCode == 16010  \* 0x3e8a
DcShortTradeCancellationMessageCode == 16016  \* 0x3e90
DcStaticCollarsMessageCode == 16018  \* 0x3e92
TradeBustNotificationMessageCode == 16021  \* 0x3e95
DcQuoteMessageCode == 16050  \* 0x3eb2
DcafqrfeMessageCode == 16051  \* 0x3eb3
DcDeclarationNewMessageCode == 16052  \* 0x3eb4
DcShortDeclarationRejectMessageCode == 16053  \* 0x3eb5
DcShortDeclarationCancelMessageCode == 16054  \* 0x3eb6
DcShortTradeDeclarationMessageCode == 16055  \* 0x3eb7
DcShortTradeDeclarationCancellationMessageCode == 16056  \* 0x3eb8
DcTradeBustDeclarationMessageCode == 16057  \* 0x3eb9
DcTradeMessageCode == 16058  \* 0x3eba
DcShortDeclarationFillMessageCode == 16059  \* 0x3ebb
DcQuoteRequestMessageCode == 16060  \* 0x3ebc
DcClearBookMessageCode == 16061  \* 0x3ebd

Payload ==
    [ tag : {DcMarketStatusChangeMessageCode}, body : DcMarketStatusChangeMessage ]
        \cup [ tag : {DcPriceUpdateMessageCode}, body : DcPriceUpdateMessage ]
        \cup [ tag : {LongOrderMessageCode}, body : LongOrderMessage ]
        \cup [ tag : {DcShortOrderRejectMessageCode}, body : DcShortOrderRejectMessage ]
        \cup [ tag : {DcShortTradeCancellationMessageCode}, body : DcShortTradeCancellationMessage ]
        \cup [ tag : {DcStaticCollarsMessageCode}, body : DcStaticCollarsMessage ]
        \cup [ tag : {TradeBustNotificationMessageCode}, body : TradeBustNotificationMessage ]
        \cup [ tag : {DcQuoteMessageCode}, body : DcQuoteMessage ]
        \cup [ tag : {DcafqrfeMessageCode}, body : DcafqrfeMessage ]
        \cup [ tag : {DcDeclarationNewMessageCode}, body : DcDeclarationNewMessage ]
        \cup [ tag : {DcShortDeclarationRejectMessageCode}, body : DcShortDeclarationRejectMessage ]
        \cup [ tag : {DcShortDeclarationCancelMessageCode}, body : DcShortDeclarationCancelMessage ]
        \cup [ tag : {DcShortTradeDeclarationMessageCode}, body : DcShortTradeDeclarationMessage ]
        \cup [ tag : {DcShortTradeDeclarationCancellationMessageCode}, body : DcShortTradeDeclarationCancellationMessage ]
        \cup [ tag : {DcTradeBustDeclarationMessageCode}, body : DcTradeBustDeclarationMessage ]
        \cup [ tag : {DcTradeMessageCode}, body : DcTradeMessage ]
        \cup [ tag : {DcShortDeclarationFillMessageCode}, body : DcShortDeclarationFillMessage ]
        \cup [ tag : {DcQuoteRequestMessageCode}, body : DcQuoteRequestMessage ]
        \cup [ tag : {DcClearBookMessageCode}, body : DcClearBookMessage ]

EncodePayload(message) ==
    CASE message.tag = DcMarketStatusChangeMessageCode -> EncodeDcMarketStatusChangeMessage(message.body)
      [] message.tag = DcPriceUpdateMessageCode -> EncodeDcPriceUpdateMessage(message.body)
      [] message.tag = LongOrderMessageCode -> EncodeLongOrderMessage(message.body)
      [] message.tag = DcShortOrderRejectMessageCode -> EncodeDcShortOrderRejectMessage(message.body)
      [] message.tag = DcShortTradeCancellationMessageCode -> EncodeDcShortTradeCancellationMessage(message.body)
      [] message.tag = DcStaticCollarsMessageCode -> EncodeDcStaticCollarsMessage(message.body)
      [] message.tag = TradeBustNotificationMessageCode -> EncodeTradeBustNotificationMessage(message.body)
      [] message.tag = DcQuoteMessageCode -> EncodeDcQuoteMessage(message.body)
      [] message.tag = DcafqrfeMessageCode -> EncodeDcafqrfeMessage(message.body)
      [] message.tag = DcDeclarationNewMessageCode -> EncodeDcDeclarationNewMessage(message.body)
      [] message.tag = DcShortDeclarationRejectMessageCode -> EncodeDcShortDeclarationRejectMessage(message.body)
      [] message.tag = DcShortDeclarationCancelMessageCode -> EncodeDcShortDeclarationCancelMessage(message.body)
      [] message.tag = DcShortTradeDeclarationMessageCode -> EncodeDcShortTradeDeclarationMessage(message.body)
      [] message.tag = DcShortTradeDeclarationCancellationMessageCode -> EncodeDcShortTradeDeclarationCancellationMessage(message.body)
      [] message.tag = DcTradeBustDeclarationMessageCode -> EncodeDcTradeBustDeclarationMessage(message.body)
      [] message.tag = DcTradeMessageCode -> EncodeDcTradeMessage(message.body)
      [] message.tag = DcShortDeclarationFillMessageCode -> EncodeDcShortDeclarationFillMessage(message.body)
      [] message.tag = DcQuoteRequestMessageCode -> EncodeDcQuoteRequestMessage(message.body)
      [] message.tag = DcClearBookMessageCode -> EncodeDcClearBookMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = DcMarketStatusChangeMessageCode -> DecodeDcMarketStatusChangeMessage(bytes)
              [] tag = DcPriceUpdateMessageCode -> DecodeDcPriceUpdateMessage(bytes)
              [] tag = LongOrderMessageCode -> DecodeLongOrderMessage(bytes)
              [] tag = DcShortOrderRejectMessageCode -> DecodeDcShortOrderRejectMessage(bytes)
              [] tag = DcShortTradeCancellationMessageCode -> DecodeDcShortTradeCancellationMessage(bytes)
              [] tag = DcStaticCollarsMessageCode -> DecodeDcStaticCollarsMessage(bytes)
              [] tag = TradeBustNotificationMessageCode -> DecodeTradeBustNotificationMessage(bytes)
              [] tag = DcQuoteMessageCode -> DecodeDcQuoteMessage(bytes)
              [] tag = DcafqrfeMessageCode -> DecodeDcafqrfeMessage(bytes)
              [] tag = DcDeclarationNewMessageCode -> DecodeDcDeclarationNewMessage(bytes)
              [] tag = DcShortDeclarationRejectMessageCode -> DecodeDcShortDeclarationRejectMessage(bytes)
              [] tag = DcShortDeclarationCancelMessageCode -> DecodeDcShortDeclarationCancelMessage(bytes)
              [] tag = DcShortTradeDeclarationMessageCode -> DecodeDcShortTradeDeclarationMessage(bytes)
              [] tag = DcShortTradeDeclarationCancellationMessageCode -> DecodeDcShortTradeDeclarationCancellationMessage(bytes)
              [] tag = DcTradeBustDeclarationMessageCode -> DecodeDcTradeBustDeclarationMessage(bytes)
              [] tag = DcTradeMessageCode -> DecodeDcTradeMessage(bytes)
              [] tag = DcShortDeclarationFillMessageCode -> DecodeDcShortDeclarationFillMessage(bytes)
              [] tag = DcQuoteRequestMessageCode -> DecodeDcQuoteRequestMessage(bytes)
              [] tag = DcClearBookMessageCode -> DecodeDcClearBookMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> DcMarketStatusChangeMessageCode, body |-> ZeroDcMarketStatusChangeMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> DcMarketStatusChangeMessageCode, body |-> one] : one \in CheckedDcMarketStatusChangeMessage }
        \cup { [tag |-> DcPriceUpdateMessageCode, body |-> one] : one \in CheckedDcPriceUpdateMessage }
        \cup { [tag |-> LongOrderMessageCode, body |-> one] : one \in CheckedLongOrderMessage }
        \cup { [tag |-> DcShortOrderRejectMessageCode, body |-> one] : one \in CheckedDcShortOrderRejectMessage }
        \cup { [tag |-> DcShortTradeCancellationMessageCode, body |-> one] : one \in CheckedDcShortTradeCancellationMessage }
        \cup { [tag |-> DcStaticCollarsMessageCode, body |-> one] : one \in CheckedDcStaticCollarsMessage }
        \cup { [tag |-> TradeBustNotificationMessageCode, body |-> one] : one \in CheckedTradeBustNotificationMessage }
        \cup { [tag |-> DcQuoteMessageCode, body |-> one] : one \in CheckedDcQuoteMessage }
        \cup { [tag |-> DcafqrfeMessageCode, body |-> one] : one \in CheckedDcafqrfeMessage }
        \cup { [tag |-> DcDeclarationNewMessageCode, body |-> one] : one \in CheckedDcDeclarationNewMessage }
        \cup { [tag |-> DcShortDeclarationRejectMessageCode, body |-> one] : one \in CheckedDcShortDeclarationRejectMessage }
        \cup { [tag |-> DcShortDeclarationCancelMessageCode, body |-> one] : one \in CheckedDcShortDeclarationCancelMessage }
        \cup { [tag |-> DcShortTradeDeclarationMessageCode, body |-> one] : one \in CheckedDcShortTradeDeclarationMessage }
        \cup { [tag |-> DcShortTradeDeclarationCancellationMessageCode, body |-> one] : one \in CheckedDcShortTradeDeclarationCancellationMessage }
        \cup { [tag |-> DcTradeBustDeclarationMessageCode, body |-> one] : one \in CheckedDcTradeBustDeclarationMessage }
        \cup { [tag |-> DcTradeMessageCode, body |-> one] : one \in CheckedDcTradeMessage }
        \cup { [tag |-> DcShortDeclarationFillMessageCode, body |-> one] : one \in CheckedDcShortDeclarationFillMessage }
        \cup { [tag |-> DcQuoteRequestMessageCode, body |-> one] : one \in CheckedDcQuoteRequestMessage }
        \cup { [tag |-> DcClearBookMessageCode, body |-> one] : one \in CheckedDcClearBookMessage }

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
    { [ZeroMessage EXCEPT !.payload = [tag |-> DcMarketStatusChangeMessageCode, body |-> ZeroDcMarketStatusChangeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcPriceUpdateMessageCode, body |-> ZeroDcPriceUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LongOrderMessageCode, body |-> ZeroLongOrderMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcShortOrderRejectMessageCode, body |-> ZeroDcShortOrderRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcShortTradeCancellationMessageCode, body |-> ZeroDcShortTradeCancellationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcStaticCollarsMessageCode, body |-> ZeroDcStaticCollarsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeBustNotificationMessageCode, body |-> ZeroTradeBustNotificationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcQuoteMessageCode, body |-> ZeroDcQuoteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcafqrfeMessageCode, body |-> ZeroDcafqrfeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcDeclarationNewMessageCode, body |-> ZeroDcDeclarationNewMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcShortDeclarationRejectMessageCode, body |-> ZeroDcShortDeclarationRejectMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcShortDeclarationCancelMessageCode, body |-> ZeroDcShortDeclarationCancelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcShortTradeDeclarationMessageCode, body |-> ZeroDcShortTradeDeclarationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcShortTradeDeclarationCancellationMessageCode, body |-> ZeroDcShortTradeDeclarationCancellationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcTradeBustDeclarationMessageCode, body |-> ZeroDcTradeBustDeclarationMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcTradeMessageCode, body |-> ZeroDcTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcShortDeclarationFillMessageCode, body |-> ZeroDcShortDeclarationFillMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcQuoteRequestMessageCode, body |-> ZeroDcQuoteRequestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> DcClearBookMessageCode, body |-> ZeroDcClearBookMessage]] }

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

(* Every Dc Market Status Change Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcMarketStatusChangeMessage ==
    \A message \in CheckedDcMarketStatusChangeMessage :
        LET read == DecodeDcMarketStatusChangeMessage(EncodeDcMarketStatusChangeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Price Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcPriceUpdateMessage ==
    \A message \in CheckedDcPriceUpdateMessage :
        LET read == DecodeDcPriceUpdateMessage(EncodeDcPriceUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Free Text Section Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderFreeTextSectionGroup ==
    \A message \in CheckedLongOrderFreeTextSectionGroup :
        LET read == DecodeLongOrderFreeTextSectionGroup(EncodeLongOrderFreeTextSectionGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Free Text Section Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderFreeTextSectionGroups ==
    \A message \in CheckedLongOrderFreeTextSectionGroups :
        LET read == DecodeLongOrderFreeTextSectionGroups(EncodeLongOrderFreeTextSectionGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Optional Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderOptionalFieldsGroup ==
    \A message \in CheckedLongOrderOptionalFieldsGroup :
        LET read == DecodeLongOrderOptionalFieldsGroup(EncodeLongOrderOptionalFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Optional Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderOptionalFieldsGroups ==
    \A message \in CheckedLongOrderOptionalFieldsGroups :
        LET read == DecodeLongOrderOptionalFieldsGroups(EncodeLongOrderOptionalFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Clearing Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderClearingFieldsGroup ==
    \A message \in CheckedLongOrderClearingFieldsGroup :
        LET read == DecodeLongOrderClearingFieldsGroup(EncodeLongOrderClearingFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Clearing Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderClearingFieldsGroups ==
    \A message \in CheckedLongOrderClearingFieldsGroups :
        LET read == DecodeLongOrderClearingFieldsGroups(EncodeLongOrderClearingFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Non Modifiable Opt Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderNonModifiableOptFieldsGroup ==
    \A message \in CheckedLongOrderNonModifiableOptFieldsGroup :
        LET read == DecodeLongOrderNonModifiableOptFieldsGroup(EncodeLongOrderNonModifiableOptFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Non Modifiable Opt Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderNonModifiableOptFieldsGroups ==
    \A message \in CheckedLongOrderNonModifiableOptFieldsGroups :
        LET read == DecodeLongOrderNonModifiableOptFieldsGroups(EncodeLongOrderNonModifiableOptFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Non Modifiable Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNonModifiableShortCodesGroup ==
    \A message \in CheckedNonModifiableShortCodesGroup :
        LET read == DecodeNonModifiableShortCodesGroup(EncodeNonModifiableShortCodesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Non Modifiable Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNonModifiableShortCodesGroups ==
    \A message \in CheckedNonModifiableShortCodesGroups :
        LET read == DecodeNonModifiableShortCodesGroups(EncodeNonModifiableShortCodesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modifiable Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripModifiableShortCodesGroup ==
    \A message \in CheckedModifiableShortCodesGroup :
        LET read == DecodeModifiableShortCodesGroup(EncodeModifiableShortCodesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modifiable Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripModifiableShortCodesGroups ==
    \A message \in CheckedModifiableShortCodesGroups :
        LET read == DecodeModifiableShortCodesGroups(EncodeModifiableShortCodesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Commercial Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderCommercialFieldsGroup ==
    \A message \in CheckedLongOrderCommercialFieldsGroup :
        LET read == DecodeLongOrderCommercialFieldsGroup(EncodeLongOrderCommercialFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Commercial Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderCommercialFieldsGroups ==
    \A message \in CheckedLongOrderCommercialFieldsGroups :
        LET read == DecodeLongOrderCommercialFieldsGroups(EncodeLongOrderCommercialFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Modifiable Commercial Investor Field Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderModifiableCommercialInvestorFieldGroup ==
    \A message \in CheckedLongOrderModifiableCommercialInvestorFieldGroup :
        LET read == DecodeLongOrderModifiableCommercialInvestorFieldGroup(EncodeLongOrderModifiableCommercialInvestorFieldGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Modifiable Commercial Investor Field Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderModifiableCommercialInvestorFieldGroups ==
    \A message \in CheckedLongOrderModifiableCommercialInvestorFieldGroups :
        LET read == DecodeLongOrderModifiableCommercialInvestorFieldGroups(EncodeLongOrderModifiableCommercialInvestorFieldGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Non Modifiable Commercial Investor Field Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderNonModifiableCommercialInvestorFieldGroup ==
    \A message \in CheckedLongOrderNonModifiableCommercialInvestorFieldGroup :
        LET read == DecodeLongOrderNonModifiableCommercialInvestorFieldGroup(EncodeLongOrderNonModifiableCommercialInvestorFieldGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Non Modifiable Commercial Investor Field Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderNonModifiableCommercialInvestorFieldGroups ==
    \A message \in CheckedLongOrderNonModifiableCommercialInvestorFieldGroups :
        LET read == DecodeLongOrderNonModifiableCommercialInvestorFieldGroups(EncodeLongOrderNonModifiableCommercialInvestorFieldGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Extended Clearing Account Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderExtendedClearingAccountGroup ==
    \A message \in CheckedLongOrderExtendedClearingAccountGroup :
        LET read == DecodeLongOrderExtendedClearingAccountGroup(EncodeLongOrderExtendedClearingAccountGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Extended Clearing Account Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderExtendedClearingAccountGroups ==
    \A message \in CheckedLongOrderExtendedClearingAccountGroups :
        LET read == DecodeLongOrderExtendedClearingAccountGroups(EncodeLongOrderExtendedClearingAccountGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Strategy Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderStrategyFieldsGroup ==
    \A message \in CheckedLongOrderStrategyFieldsGroup :
        LET read == DecodeLongOrderStrategyFieldsGroup(EncodeLongOrderStrategyFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Strategy Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderStrategyFieldsGroups ==
    \A message \in CheckedLongOrderStrategyFieldsGroups :
        LET read == DecodeLongOrderStrategyFieldsGroups(EncodeLongOrderStrategyFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Optional Fields Derivatives Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderOptionalFieldsDerivativesGroup ==
    \A message \in CheckedLongOrderOptionalFieldsDerivativesGroup :
        LET read == DecodeLongOrderOptionalFieldsDerivativesGroup(EncodeLongOrderOptionalFieldsDerivativesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Optional Fields Derivatives Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderOptionalFieldsDerivativesGroups ==
    \A message \in CheckedLongOrderOptionalFieldsDerivativesGroups :
        LET read == DecodeLongOrderOptionalFieldsDerivativesGroups(EncodeLongOrderOptionalFieldsDerivativesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Additional Infos Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderAdditionalInfosGroup ==
    \A message \in CheckedLongOrderAdditionalInfosGroup :
        LET read == DecodeLongOrderAdditionalInfosGroup(EncodeLongOrderAdditionalInfosGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Additional Infos Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderAdditionalInfosGroups ==
    \A message \in CheckedLongOrderAdditionalInfosGroups :
        LET read == DecodeLongOrderAdditionalInfosGroups(EncodeLongOrderAdditionalInfosGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Non Modifiable Group decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsNonModifiableGroup ==
    \A message \in CheckedShortCodesDetailsNonModifiableGroup :
        LET read == DecodeShortCodesDetailsNonModifiableGroup(EncodeShortCodesDetailsNonModifiableGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Non Modifiable Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsNonModifiableGroups ==
    \A message \in CheckedShortCodesDetailsNonModifiableGroups :
        LET read == DecodeShortCodesDetailsNonModifiableGroups(EncodeShortCodesDetailsNonModifiableGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Modifiable Group decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsModifiableGroup ==
    \A message \in CheckedShortCodesDetailsModifiableGroup :
        LET read == DecodeShortCodesDetailsModifiableGroup(EncodeShortCodesDetailsModifiableGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Modifiable Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsModifiableGroups ==
    \A message \in CheckedShortCodesDetailsModifiableGroups :
        LET read == DecodeShortCodesDetailsModifiableGroups(EncodeShortCodesDetailsModifiableGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongOrderMessage ==
    \A message \in CheckedLongOrderMessage :
        LET read == DecodeLongOrderMessage(EncodeLongOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modifiable Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripModifiableShortCodesGroup2 ==
    \A message \in CheckedModifiableShortCodesGroup2 :
        LET read == DecodeModifiableShortCodesGroup2(EncodeModifiableShortCodesGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modifiable Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripModifiableShortCodesGroups2 ==
    \A message \in CheckedModifiableShortCodesGroups2 :
        LET read == DecodeModifiableShortCodesGroups2(EncodeModifiableShortCodesGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Modifiable Group decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsModifiableGroup2 ==
    \A message \in CheckedShortCodesDetailsModifiableGroup2 :
        LET read == DecodeShortCodesDetailsModifiableGroup2(EncodeShortCodesDetailsModifiableGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Modifiable Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsModifiableGroups2 ==
    \A message \in CheckedShortCodesDetailsModifiableGroups2 :
        LET read == DecodeShortCodesDetailsModifiableGroups2(EncodeShortCodesDetailsModifiableGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Short Order Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcShortOrderRejectMessage ==
    \A message \in CheckedDcShortOrderRejectMessage :
        LET read == DecodeDcShortOrderRejectMessage(EncodeDcShortOrderRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Short Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcShortTradeCancellationMessage ==
    \A message \in CheckedDcShortTradeCancellationMessage :
        LET read == DecodeDcShortTradeCancellationMessage(EncodeDcShortTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Static Collars Rep Group decodes back to what was encoded, and leaves nothing over *)
RoundTripStaticCollarsRepGroup ==
    \A message \in CheckedStaticCollarsRepGroup :
        LET read == DecodeStaticCollarsRepGroup(EncodeStaticCollarsRepGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Static Collars Rep Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripStaticCollarsRepGroups ==
    \A message \in CheckedStaticCollarsRepGroups :
        LET read == DecodeStaticCollarsRepGroups(EncodeStaticCollarsRepGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Static Collars Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcStaticCollarsMessage ==
    \A message \in CheckedDcStaticCollarsMessage :
        LET read == DecodeDcStaticCollarsMessage(EncodeDcStaticCollarsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Non Modifiable Group decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsNonModifiableGroup2 ==
    \A message \in CheckedShortCodesDetailsNonModifiableGroup2 :
        LET read == DecodeShortCodesDetailsNonModifiableGroup2(EncodeShortCodesDetailsNonModifiableGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Non Modifiable Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsNonModifiableGroups2 ==
    \A message \in CheckedShortCodesDetailsNonModifiableGroups2 :
        LET read == DecodeShortCodesDetailsNonModifiableGroups2(EncodeShortCodesDetailsNonModifiableGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Modifiable Group decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsModifiableGroup3 ==
    \A message \in CheckedShortCodesDetailsModifiableGroup3 :
        LET read == DecodeShortCodesDetailsModifiableGroup3(EncodeShortCodesDetailsModifiableGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Modifiable Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsModifiableGroups3 ==
    \A message \in CheckedShortCodesDetailsModifiableGroups3 :
        LET read == DecodeShortCodesDetailsModifiableGroups3(EncodeShortCodesDetailsModifiableGroups3(message))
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

(* Every Bid Quote Rep Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuoteRepGroup ==
    \A message \in CheckedBidQuoteRepGroup :
        LET read == DecodeBidQuoteRepGroup(EncodeBidQuoteRepGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote Rep Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuoteRepGroups ==
    \A message \in CheckedBidQuoteRepGroups :
        LET read == DecodeBidQuoteRepGroups(EncodeBidQuoteRepGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Offer Quote Rep Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOfferQuoteRepGroup ==
    \A message \in CheckedOfferQuoteRepGroup :
        LET read == DecodeOfferQuoteRepGroup(EncodeOfferQuoteRepGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Offer Quote Rep Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOfferQuoteRepGroups ==
    \A message \in CheckedOfferQuoteRepGroups :
        LET read == DecodeOfferQuoteRepGroups(EncodeOfferQuoteRepGroups(message))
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

(* Every Non Modifiable Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNonModifiableShortCodesGroup2 ==
    \A message \in CheckedNonModifiableShortCodesGroup2 :
        LET read == DecodeNonModifiableShortCodesGroup2(EncodeNonModifiableShortCodesGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Non Modifiable Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNonModifiableShortCodesGroups2 ==
    \A message \in CheckedNonModifiableShortCodesGroups2 :
        LET read == DecodeNonModifiableShortCodesGroups2(EncodeNonModifiableShortCodesGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modifiable Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripModifiableShortCodesGroup3 ==
    \A message \in CheckedModifiableShortCodesGroup3 :
        LET read == DecodeModifiableShortCodesGroup3(EncodeModifiableShortCodesGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Modifiable Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripModifiableShortCodesGroups3 ==
    \A message \in CheckedModifiableShortCodesGroups3 :
        LET read == DecodeModifiableShortCodesGroups3(EncodeModifiableShortCodesGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcQuoteMessage ==
    \A message \in CheckedDcQuoteMessage :
        LET read == DecodeDcQuoteMessage(EncodeDcQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dcafqrfe Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcafqrfeMessage ==
    \A message \in CheckedDcafqrfeMessage :
        LET read == DecodeDcafqrfeMessage(EncodeDcafqrfeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Declaration New Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcDeclarationNewMessage ==
    \A message \in CheckedDcDeclarationNewMessage :
        LET read == DecodeDcDeclarationNewMessage(EncodeDcDeclarationNewMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Short Declaration Reject Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcShortDeclarationRejectMessage ==
    \A message \in CheckedDcShortDeclarationRejectMessage :
        LET read == DecodeDcShortDeclarationRejectMessage(EncodeDcShortDeclarationRejectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Short Declaration Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcShortDeclarationCancelMessage ==
    \A message \in CheckedDcShortDeclarationCancelMessage :
        LET read == DecodeDcShortDeclarationCancelMessage(EncodeDcShortDeclarationCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Trade Declarations Group decodes back to what was encoded, and leaves nothing over *)
RoundTripShortTradeDeclarationsGroup ==
    \A message \in CheckedShortTradeDeclarationsGroup :
        LET read == DecodeShortTradeDeclarationsGroup(EncodeShortTradeDeclarationsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Trade Declarations Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripShortTradeDeclarationsGroups ==
    \A message \in CheckedShortTradeDeclarationsGroups :
        LET read == DecodeShortTradeDeclarationsGroups(EncodeShortTradeDeclarationsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Short Trade Declaration Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcShortTradeDeclarationMessage ==
    \A message \in CheckedDcShortTradeDeclarationMessage :
        LET read == DecodeDcShortTradeDeclarationMessage(EncodeDcShortTradeDeclarationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Short Trade Declaration Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcShortTradeDeclarationCancellationMessage ==
    \A message \in CheckedDcShortTradeDeclarationCancellationMessage :
        LET read == DecodeDcShortTradeDeclarationCancellationMessage(EncodeDcShortTradeDeclarationCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Trade Bust Declaration Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcTradeBustDeclarationMessage ==
    \A message \in CheckedDcTradeBustDeclarationMessage :
        LET read == DecodeDcTradeBustDeclarationMessage(EncodeDcTradeBustDeclarationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Matched Orders Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMatchedOrdersGroup ==
    \A message \in CheckedMatchedOrdersGroup :
        LET read == DecodeMatchedOrdersGroup(EncodeMatchedOrdersGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Matched Orders Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMatchedOrdersGroups ==
    \A message \in CheckedMatchedOrdersGroups :
        LET read == DecodeMatchedOrdersGroups(EncodeMatchedOrdersGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Matched Declarations Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMatchedDeclarationsGroup ==
    \A message \in CheckedMatchedDeclarationsGroup :
        LET read == DecodeMatchedDeclarationsGroup(EncodeMatchedDeclarationsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Matched Declarations Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMatchedDeclarationsGroups ==
    \A message \in CheckedMatchedDeclarationsGroups :
        LET read == DecodeMatchedDeclarationsGroups(EncodeMatchedDeclarationsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcTradeMessage ==
    \A message \in CheckedDcTradeMessage :
        LET read == DecodeDcTradeMessage(EncodeDcTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Short Declaration Fill Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcShortDeclarationFillMessage ==
    \A message \in CheckedDcShortDeclarationFillMessage :
        LET read == DecodeDcShortDeclarationFillMessage(EncodeDcShortDeclarationFillMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Non Modifiable Short Codes Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNonModifiableShortCodesGroup3 ==
    \A message \in CheckedNonModifiableShortCodesGroup3 :
        LET read == DecodeNonModifiableShortCodesGroup3(EncodeNonModifiableShortCodesGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Non Modifiable Short Codes Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNonModifiableShortCodesGroups3 ==
    \A message \in CheckedNonModifiableShortCodesGroups3 :
        LET read == DecodeNonModifiableShortCodesGroups3(EncodeNonModifiableShortCodesGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Non Modifiable Group decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsNonModifiableGroup3 ==
    \A message \in CheckedShortCodesDetailsNonModifiableGroup3 :
        LET read == DecodeShortCodesDetailsNonModifiableGroup3(EncodeShortCodesDetailsNonModifiableGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Codes Details Non Modifiable Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripShortCodesDetailsNonModifiableGroups3 ==
    \A message \in CheckedShortCodesDetailsNonModifiableGroups3 :
        LET read == DecodeShortCodesDetailsNonModifiableGroups3(EncodeShortCodesDetailsNonModifiableGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Optional Fields Group decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqOptionalFieldsGroup ==
    \A message \in CheckedRfqOptionalFieldsGroup :
        LET read == DecodeRfqOptionalFieldsGroup(EncodeRfqOptionalFieldsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rfq Optional Fields Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripRfqOptionalFieldsGroups ==
    \A message \in CheckedRfqOptionalFieldsGroups :
        LET read == DecodeRfqOptionalFieldsGroups(EncodeRfqOptionalFieldsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Quote Request Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcQuoteRequestMessage ==
    \A message \in CheckedDcQuoteRequestMessage :
        LET read == DecodeDcQuoteRequestMessage(EncodeDcQuoteRequestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dc Clear Book Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDcClearBookMessage ==
    \A message \in CheckedDcClearBookMessage :
        LET read == DecodeDcClearBookMessage(EncodeDcClearBookMessage(message))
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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* Dc Market Status Change Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcMarketStatusChangeMessage ==
    << [ value |-> [ msgSeqNum                       |-> Placed(1, 4),
                     produceTime                     |-> Placed(5, 8),
                     consumeTime                     |-> Placed(13, 8),
                     emm                             |-> Placed(21, 1),
                     eventId                         |-> Placed(22, 8),
                     phaseId                         |-> Placed(30, 1),
                     tradingGroupState               |-> Placed(31, 1),
                     instrumentState                 |-> Placed(32, 1),
                     changeType                      |-> Placed(33, 1),
                     symbolIndex                     |-> Placed(34, 4),
                     eventTime                       |-> Placed(38, 8),
                     bookState                       |-> Placed(46, 1),
                     statusReason                    |-> Placed(47, 1),
                     phaseQualifier                  |-> Placed(48, 2),
                     tradingPeriod                   |-> Placed(50, 1),
                     tradingSide                     |-> Placed(51, 1),
                     priceLimits                     |-> Placed(52, 1),
                     quoteSpreadMultiplier           |-> Placed(53, 1),
                     orderEntryQualifier             |-> Placed(54, 1),
                     session                         |-> Placed(55, 1),
                     scheduledEvent                  |-> Placed(56, 1),
                     scheduledEventTime              |-> Placed(57, 8),
                     tradingGroupOrderEntryQualifier |-> Placed(65, 1),
                     instrumentOrderEntryQualifier   |-> Placed(66, 1),
                     phaseTime                       |-> Placed(67, 8),
                     contractSymbolIndex             |-> Placed(75, 4),
                     priceLimitStyle                 |-> Placed(79, 1) ],
         sent  |-> Placed(1, 79) ] >>

(* Dc Market Status Change Message writes every byte where the model places it, and reads it from there *)
LayoutDcMarketStatusChangeMessage ==
    \A at \in DOMAIN LaidDcMarketStatusChangeMessage :
        LET laid == LaidDcMarketStatusChangeMessage[at]
            read == DecodeDcMarketStatusChangeMessage(laid.sent)
        IN  /\ EncodeDcMarketStatusChangeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Price Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcPriceUpdateMessage ==
    << [ value |-> [ msgSeqNum        |-> Placed(1, 4),
                     produceTime      |-> Placed(5, 8),
                     consumeTime      |-> Placed(13, 8),
                     emm              |-> Placed(21, 1),
                     eventId          |-> Placed(22, 8),
                     eventTime        |-> Placed(30, 8),
                     priceType        |-> Placed(38, 1),
                     symbolIndex      |-> Placed(39, 4),
                     priceOptional    |-> Placed(43, 8),
                     quantityOptional |-> Placed(51, 8),
                     imbalanceQty     |-> Placed(59, 8),
                     imbalanceQtySide |-> Placed(67, 1) ],
         sent  |-> Placed(1, 67) ] >>

(* Dc Price Update Message writes every byte where the model places it, and reads it from there *)
LayoutDcPriceUpdateMessage ==
    \A at \in DOMAIN LaidDcPriceUpdateMessage :
        LET laid == LaidDcPriceUpdateMessage[at]
            read == DecodeDcPriceUpdateMessage(laid.sent)
        IN  /\ EncodeDcPriceUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Free Text Section Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderFreeTextSectionGroup ==
    << [ value |-> [ freeText |-> Placed(1, 18) ],
         sent  |-> Placed(1, 18) ] >>

(* Long Order Free Text Section Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderFreeTextSectionGroup ==
    \A at \in DOMAIN LaidLongOrderFreeTextSectionGroup :
        LET laid == LaidLongOrderFreeTextSectionGroup[at]
            read == DecodeLongOrderFreeTextSectionGroup(laid.sent)
        IN  /\ EncodeLongOrderFreeTextSectionGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Free Text Section Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderFreeTextSectionGroups ==
    << [ value |-> [ blockLengthShort              |-> Placed(1, 1),
                     longOrderFreeTextSectionGroup |-> <<LaidLongOrderFreeTextSectionGroup[1].value, LaidLongOrderFreeTextSectionGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderFreeTextSectionGroup[1].sent \o LaidLongOrderFreeTextSectionGroup[1].sent ] >>

(* Long Order Free Text Section Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderFreeTextSectionGroups ==
    \A at \in DOMAIN LaidLongOrderFreeTextSectionGroups :
        LET laid == LaidLongOrderFreeTextSectionGroups[at]
            read == DecodeLongOrderFreeTextSectionGroups(laid.sent)
        IN  /\ EncodeLongOrderFreeTextSectionGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Optional Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderOptionalFieldsGroup ==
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

(* Long Order Optional Fields Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderOptionalFieldsGroup ==
    \A at \in DOMAIN LaidLongOrderOptionalFieldsGroup :
        LET laid == LaidLongOrderOptionalFieldsGroup[at]
            read == DecodeLongOrderOptionalFieldsGroup(laid.sent)
        IN  /\ EncodeLongOrderOptionalFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Optional Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderOptionalFieldsGroups ==
    << [ value |-> [ blockLengthShort             |-> Placed(1, 1),
                     longOrderOptionalFieldsGroup |-> <<LaidLongOrderOptionalFieldsGroup[1].value, LaidLongOrderOptionalFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderOptionalFieldsGroup[1].sent \o LaidLongOrderOptionalFieldsGroup[1].sent ] >>

(* Long Order Optional Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderOptionalFieldsGroups ==
    \A at \in DOMAIN LaidLongOrderOptionalFieldsGroups :
        LET laid == LaidLongOrderOptionalFieldsGroups[at]
            read == DecodeLongOrderOptionalFieldsGroups(laid.sent)
        IN  /\ EncodeLongOrderOptionalFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Clearing Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderClearingFieldsGroup ==
    << [ value |-> [ clearingFirmIdOptional      |-> Placed(1, 8),
                     clientId                    |-> Placed(9, 8),
                     accountNumber               |-> Placed(17, 12),
                     technicalOrigin             |-> Placed(29, 1),
                     openClose                   |-> Placed(30, 2),
                     clearingInstructionOptional |-> Placed(32, 2) ],
         sent  |-> Placed(1, 33) ] >>

(* Long Order Clearing Fields Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderClearingFieldsGroup ==
    \A at \in DOMAIN LaidLongOrderClearingFieldsGroup :
        LET laid == LaidLongOrderClearingFieldsGroup[at]
            read == DecodeLongOrderClearingFieldsGroup(laid.sent)
        IN  /\ EncodeLongOrderClearingFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Clearing Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderClearingFieldsGroups ==
    << [ value |-> [ blockLengthShort             |-> Placed(1, 1),
                     longOrderClearingFieldsGroup |-> <<LaidLongOrderClearingFieldsGroup[1].value, LaidLongOrderClearingFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderClearingFieldsGroup[1].sent \o LaidLongOrderClearingFieldsGroup[1].sent ] >>

(* Long Order Clearing Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderClearingFieldsGroups ==
    \A at \in DOMAIN LaidLongOrderClearingFieldsGroups :
        LET laid == LaidLongOrderClearingFieldsGroups[at]
            read == DecodeLongOrderClearingFieldsGroups(laid.sent)
        IN  /\ EncodeLongOrderClearingFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Non Modifiable Opt Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderNonModifiableOptFieldsGroup ==
    << [ value |-> [ tradingCapacityOptional |-> Placed(1, 1),
                     minimumOrderQuantity    |-> Placed(2, 8),
                     accountTypeCross        |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Long Order Non Modifiable Opt Fields Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderNonModifiableOptFieldsGroup ==
    \A at \in DOMAIN LaidLongOrderNonModifiableOptFieldsGroup :
        LET laid == LaidLongOrderNonModifiableOptFieldsGroup[at]
            read == DecodeLongOrderNonModifiableOptFieldsGroup(laid.sent)
        IN  /\ EncodeLongOrderNonModifiableOptFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Non Modifiable Opt Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderNonModifiableOptFieldsGroups ==
    << [ value |-> [ blockLengthShort                     |-> Placed(1, 1),
                     longOrderNonModifiableOptFieldsGroup |-> <<LaidLongOrderNonModifiableOptFieldsGroup[1].value, LaidLongOrderNonModifiableOptFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderNonModifiableOptFieldsGroup[1].sent \o LaidLongOrderNonModifiableOptFieldsGroup[1].sent ] >>

(* Long Order Non Modifiable Opt Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderNonModifiableOptFieldsGroups ==
    \A at \in DOMAIN LaidLongOrderNonModifiableOptFieldsGroups :
        LET laid == LaidLongOrderNonModifiableOptFieldsGroups[at]
            read == DecodeLongOrderNonModifiableOptFieldsGroups(laid.sent)
        IN  /\ EncodeLongOrderNonModifiableOptFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Non Modifiable Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidNonModifiableShortCodesGroup ==
    << [ value |-> [ originalClientIdShortCode         |-> Placed(1, 4),
                     originalExecWFirmShortCode        |-> Placed(5, 4),
                     originalInvestDecisWFirmShortCode |-> Placed(9, 4),
                     originalNonExecBrokerShortCode    |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Non Modifiable Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutNonModifiableShortCodesGroup ==
    \A at \in DOMAIN LaidNonModifiableShortCodesGroup :
        LET laid == LaidNonModifiableShortCodesGroup[at]
            read == DecodeNonModifiableShortCodesGroup(laid.sent)
        IN  /\ EncodeNonModifiableShortCodesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Non Modifiable Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNonModifiableShortCodesGroups ==
    << [ value |-> [ blockLengthShort             |-> Placed(1, 1),
                     nonModifiableShortCodesGroup |-> <<LaidNonModifiableShortCodesGroup[1].value, LaidNonModifiableShortCodesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidNonModifiableShortCodesGroup[1].sent \o LaidNonModifiableShortCodesGroup[1].sent ] >>

(* Non Modifiable Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutNonModifiableShortCodesGroups ==
    \A at \in DOMAIN LaidNonModifiableShortCodesGroups :
        LET laid == LaidNonModifiableShortCodesGroups[at]
            read == DecodeNonModifiableShortCodesGroups(laid.sent)
        IN  /\ EncodeNonModifiableShortCodesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modifiable Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidModifiableShortCodesGroup ==
    << [ value |-> [ eventClientIdShortCode  |-> Placed(1, 4),
                     eventExecWFirmShortCode |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Modifiable Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutModifiableShortCodesGroup ==
    \A at \in DOMAIN LaidModifiableShortCodesGroup :
        LET laid == LaidModifiableShortCodesGroup[at]
            read == DecodeModifiableShortCodesGroup(laid.sent)
        IN  /\ EncodeModifiableShortCodesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modifiable Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidModifiableShortCodesGroups ==
    << [ value |-> [ blockLengthShort          |-> Placed(1, 1),
                     modifiableShortCodesGroup |-> <<LaidModifiableShortCodesGroup[1].value, LaidModifiableShortCodesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidModifiableShortCodesGroup[1].sent \o LaidModifiableShortCodesGroup[1].sent ] >>

(* Modifiable Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutModifiableShortCodesGroups ==
    \A at \in DOMAIN LaidModifiableShortCodesGroups :
        LET laid == LaidModifiableShortCodesGroups[at]
            read == DecodeModifiableShortCodesGroups(laid.sent)
        IN  /\ EncodeModifiableShortCodesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Commercial Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderCommercialFieldsGroup ==
    << [ value |-> [ marketPhaseFlag   |-> Placed(1, 1),
                     marginTradingFlag |-> Placed(2, 1),
                     accessFlag        |-> Placed(3, 1),
                     traderId          |-> Placed(4, 16),
                     senderLocationId  |-> Placed(20, 11),
                     deskId            |-> Placed(31, 11) ],
         sent  |-> Placed(1, 41) ] >>

(* Long Order Commercial Fields Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderCommercialFieldsGroup ==
    \A at \in DOMAIN LaidLongOrderCommercialFieldsGroup :
        LET laid == LaidLongOrderCommercialFieldsGroup[at]
            read == DecodeLongOrderCommercialFieldsGroup(laid.sent)
        IN  /\ EncodeLongOrderCommercialFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Commercial Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderCommercialFieldsGroups ==
    << [ value |-> [ blockLengthShort               |-> Placed(1, 1),
                     longOrderCommercialFieldsGroup |-> <<LaidLongOrderCommercialFieldsGroup[1].value, LaidLongOrderCommercialFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderCommercialFieldsGroup[1].sent \o LaidLongOrderCommercialFieldsGroup[1].sent ] >>

(* Long Order Commercial Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderCommercialFieldsGroups ==
    \A at \in DOMAIN LaidLongOrderCommercialFieldsGroups :
        LET laid == LaidLongOrderCommercialFieldsGroups[at]
            read == DecodeLongOrderCommercialFieldsGroups(laid.sent)
        IN  /\ EncodeLongOrderCommercialFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Modifiable Commercial Investor Field Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderModifiableCommercialInvestorFieldGroup ==
    << [ value |-> [ eventInvestorId |-> Placed(1, 16) ],
         sent  |-> Placed(1, 16) ] >>

(* Long Order Modifiable Commercial Investor Field Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderModifiableCommercialInvestorFieldGroup ==
    \A at \in DOMAIN LaidLongOrderModifiableCommercialInvestorFieldGroup :
        LET laid == LaidLongOrderModifiableCommercialInvestorFieldGroup[at]
            read == DecodeLongOrderModifiableCommercialInvestorFieldGroup(laid.sent)
        IN  /\ EncodeLongOrderModifiableCommercialInvestorFieldGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Modifiable Commercial Investor Field Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderModifiableCommercialInvestorFieldGroups ==
    << [ value |-> [ blockLengthShort                                |-> Placed(1, 1),
                     longOrderModifiableCommercialInvestorFieldGroup |-> <<LaidLongOrderModifiableCommercialInvestorFieldGroup[1].value, LaidLongOrderModifiableCommercialInvestorFieldGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderModifiableCommercialInvestorFieldGroup[1].sent \o LaidLongOrderModifiableCommercialInvestorFieldGroup[1].sent ] >>

(* Long Order Modifiable Commercial Investor Field Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderModifiableCommercialInvestorFieldGroups ==
    \A at \in DOMAIN LaidLongOrderModifiableCommercialInvestorFieldGroups :
        LET laid == LaidLongOrderModifiableCommercialInvestorFieldGroups[at]
            read == DecodeLongOrderModifiableCommercialInvestorFieldGroups(laid.sent)
        IN  /\ EncodeLongOrderModifiableCommercialInvestorFieldGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Non Modifiable Commercial Investor Field Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderNonModifiableCommercialInvestorFieldGroup ==
    << [ value |-> [ originalInvestorId |-> Placed(1, 16) ],
         sent  |-> Placed(1, 16) ] >>

(* Long Order Non Modifiable Commercial Investor Field Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderNonModifiableCommercialInvestorFieldGroup ==
    \A at \in DOMAIN LaidLongOrderNonModifiableCommercialInvestorFieldGroup :
        LET laid == LaidLongOrderNonModifiableCommercialInvestorFieldGroup[at]
            read == DecodeLongOrderNonModifiableCommercialInvestorFieldGroup(laid.sent)
        IN  /\ EncodeLongOrderNonModifiableCommercialInvestorFieldGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Non Modifiable Commercial Investor Field Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderNonModifiableCommercialInvestorFieldGroups ==
    << [ value |-> [ blockLengthShort                                   |-> Placed(1, 1),
                     longOrderNonModifiableCommercialInvestorFieldGroup |-> <<LaidLongOrderNonModifiableCommercialInvestorFieldGroup[1].value, LaidLongOrderNonModifiableCommercialInvestorFieldGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderNonModifiableCommercialInvestorFieldGroup[1].sent \o LaidLongOrderNonModifiableCommercialInvestorFieldGroup[1].sent ] >>

(* Long Order Non Modifiable Commercial Investor Field Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderNonModifiableCommercialInvestorFieldGroups ==
    \A at \in DOMAIN LaidLongOrderNonModifiableCommercialInvestorFieldGroups :
        LET laid == LaidLongOrderNonModifiableCommercialInvestorFieldGroups[at]
            read == DecodeLongOrderNonModifiableCommercialInvestorFieldGroups(laid.sent)
        IN  /\ EncodeLongOrderNonModifiableCommercialInvestorFieldGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Extended Clearing Account Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderExtendedClearingAccountGroup ==
    << [ value |-> [ clearingAccount |-> Placed(1, 16) ],
         sent  |-> Placed(1, 16) ] >>

(* Long Order Extended Clearing Account Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderExtendedClearingAccountGroup ==
    \A at \in DOMAIN LaidLongOrderExtendedClearingAccountGroup :
        LET laid == LaidLongOrderExtendedClearingAccountGroup[at]
            read == DecodeLongOrderExtendedClearingAccountGroup(laid.sent)
        IN  /\ EncodeLongOrderExtendedClearingAccountGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Extended Clearing Account Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderExtendedClearingAccountGroups ==
    << [ value |-> [ blockLengthShort                      |-> Placed(1, 1),
                     longOrderExtendedClearingAccountGroup |-> <<LaidLongOrderExtendedClearingAccountGroup[1].value, LaidLongOrderExtendedClearingAccountGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderExtendedClearingAccountGroup[1].sent \o LaidLongOrderExtendedClearingAccountGroup[1].sent ] >>

(* Long Order Extended Clearing Account Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderExtendedClearingAccountGroups ==
    \A at \in DOMAIN LaidLongOrderExtendedClearingAccountGroups :
        LET laid == LaidLongOrderExtendedClearingAccountGroups[at]
            read == DecodeLongOrderExtendedClearingAccountGroups(laid.sent)
        IN  /\ EncodeLongOrderExtendedClearingAccountGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Strategy Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderStrategyFieldsGroup ==
    << [ value |-> [ legLastPx             |-> Placed(1, 8),
                     legLastQty            |-> Placed(9, 8),
                     legInstrumentId       |-> Placed(17, 4),
                     legSide               |-> Placed(21, 1),
                     executionIdOptional   |-> Placed(22, 4),
                     tradeUniqueIdentifier |-> Placed(26, 16) ],
         sent  |-> Placed(1, 41) ] >>

(* Long Order Strategy Fields Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderStrategyFieldsGroup ==
    \A at \in DOMAIN LaidLongOrderStrategyFieldsGroup :
        LET laid == LaidLongOrderStrategyFieldsGroup[at]
            read == DecodeLongOrderStrategyFieldsGroup(laid.sent)
        IN  /\ EncodeLongOrderStrategyFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Strategy Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderStrategyFieldsGroups ==
    << [ value |-> [ blockLengthShort             |-> Placed(1, 1),
                     longOrderStrategyFieldsGroup |-> <<LaidLongOrderStrategyFieldsGroup[1].value, LaidLongOrderStrategyFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderStrategyFieldsGroup[1].sent \o LaidLongOrderStrategyFieldsGroup[1].sent ] >>

(* Long Order Strategy Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderStrategyFieldsGroups ==
    \A at \in DOMAIN LaidLongOrderStrategyFieldsGroups :
        LET laid == LaidLongOrderStrategyFieldsGroups[at]
            read == DecodeLongOrderStrategyFieldsGroups(laid.sent)
        IN  /\ EncodeLongOrderStrategyFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Optional Fields Derivatives Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderOptionalFieldsDerivativesGroup ==
    << [ value |-> [ evaluatedPrice       |-> Placed(1, 8),
                     messagePriceNotation |-> Placed(9, 1),
                     finalSymbolIndex     |-> Placed(10, 4),
                     finalExecutionId     |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Long Order Optional Fields Derivatives Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderOptionalFieldsDerivativesGroup ==
    \A at \in DOMAIN LaidLongOrderOptionalFieldsDerivativesGroup :
        LET laid == LaidLongOrderOptionalFieldsDerivativesGroup[at]
            read == DecodeLongOrderOptionalFieldsDerivativesGroup(laid.sent)
        IN  /\ EncodeLongOrderOptionalFieldsDerivativesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Optional Fields Derivatives Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderOptionalFieldsDerivativesGroups ==
    << [ value |-> [ blockLengthShort                        |-> Placed(1, 1),
                     longOrderOptionalFieldsDerivativesGroup |-> <<LaidLongOrderOptionalFieldsDerivativesGroup[1].value, LaidLongOrderOptionalFieldsDerivativesGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderOptionalFieldsDerivativesGroup[1].sent \o LaidLongOrderOptionalFieldsDerivativesGroup[1].sent ] >>

(* Long Order Optional Fields Derivatives Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderOptionalFieldsDerivativesGroups ==
    \A at \in DOMAIN LaidLongOrderOptionalFieldsDerivativesGroups :
        LET laid == LaidLongOrderOptionalFieldsDerivativesGroups[at]
            read == DecodeLongOrderOptionalFieldsDerivativesGroups(laid.sent)
        IN  /\ EncodeLongOrderOptionalFieldsDerivativesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Additional Infos Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderAdditionalInfosGroup ==
    << [ value |-> [ longClientId |-> Placed(1, 16) ],
         sent  |-> Placed(1, 16) ] >>

(* Long Order Additional Infos Group writes every byte where the model places it, and reads it from there *)
LayoutLongOrderAdditionalInfosGroup ==
    \A at \in DOMAIN LaidLongOrderAdditionalInfosGroup :
        LET laid == LaidLongOrderAdditionalInfosGroup[at]
            read == DecodeLongOrderAdditionalInfosGroup(laid.sent)
        IN  /\ EncodeLongOrderAdditionalInfosGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Additional Infos Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderAdditionalInfosGroups ==
    << [ value |-> [ blockLengthShort              |-> Placed(1, 1),
                     longOrderAdditionalInfosGroup |-> <<LaidLongOrderAdditionalInfosGroup[1].value, LaidLongOrderAdditionalInfosGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidLongOrderAdditionalInfosGroup[1].sent \o LaidLongOrderAdditionalInfosGroup[1].sent ] >>

(* Long Order Additional Infos Groups writes every byte where the model places it, and reads it from there *)
LayoutLongOrderAdditionalInfosGroups ==
    \A at \in DOMAIN LaidLongOrderAdditionalInfosGroups :
        LET laid == LaidLongOrderAdditionalInfosGroups[at]
            read == DecodeLongOrderAdditionalInfosGroups(laid.sent)
        IN  /\ EncodeLongOrderAdditionalInfosGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Non Modifiable Group laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsNonModifiableGroup ==
    << [ value |-> [ originalShortCodeType  |-> Placed(1, 1),
                     shortCodeRole          |-> Placed(2, 1),
                     shortCodeRoleQualifier |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* Short Codes Details Non Modifiable Group writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsNonModifiableGroup ==
    \A at \in DOMAIN LaidShortCodesDetailsNonModifiableGroup :
        LET laid == LaidShortCodesDetailsNonModifiableGroup[at]
            read == DecodeShortCodesDetailsNonModifiableGroup(laid.sent)
        IN  /\ EncodeShortCodesDetailsNonModifiableGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Non Modifiable Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsNonModifiableGroups ==
    << [ value |-> [ blockLengthShort                    |-> Placed(1, 1),
                     shortCodesDetailsNonModifiableGroup |-> <<LaidShortCodesDetailsNonModifiableGroup[1].value, LaidShortCodesDetailsNonModifiableGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidShortCodesDetailsNonModifiableGroup[1].sent \o LaidShortCodesDetailsNonModifiableGroup[1].sent ] >>

(* Short Codes Details Non Modifiable Groups writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsNonModifiableGroups ==
    \A at \in DOMAIN LaidShortCodesDetailsNonModifiableGroups :
        LET laid == LaidShortCodesDetailsNonModifiableGroups[at]
            read == DecodeShortCodesDetailsNonModifiableGroups(laid.sent)
        IN  /\ EncodeShortCodesDetailsNonModifiableGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Modifiable Group laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsModifiableGroup ==
    << [ value |-> [ eventShortCodeType     |-> Placed(1, 1),
                     shortCodeRole          |-> Placed(2, 1),
                     shortCodeRoleQualifier |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* Short Codes Details Modifiable Group writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsModifiableGroup ==
    \A at \in DOMAIN LaidShortCodesDetailsModifiableGroup :
        LET laid == LaidShortCodesDetailsModifiableGroup[at]
            read == DecodeShortCodesDetailsModifiableGroup(laid.sent)
        IN  /\ EncodeShortCodesDetailsModifiableGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Modifiable Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsModifiableGroups ==
    << [ value |-> [ blockLengthShort                 |-> Placed(1, 1),
                     shortCodesDetailsModifiableGroup |-> <<LaidShortCodesDetailsModifiableGroup[1].value, LaidShortCodesDetailsModifiableGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidShortCodesDetailsModifiableGroup[1].sent \o LaidShortCodesDetailsModifiableGroup[1].sent ] >>

(* Short Codes Details Modifiable Groups writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsModifiableGroups ==
    \A at \in DOMAIN LaidShortCodesDetailsModifiableGroups :
        LET laid == LaidShortCodesDetailsModifiableGroups[at]
            read == DecodeShortCodesDetailsModifiableGroups(laid.sent)
        IN  /\ EncodeShortCodesDetailsModifiableGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongOrderMessage ==
    LET first ==
            [ msgSeqNum                                           |-> Placed(1, 4),
              produceTime                                         |-> Placed(5, 8),
              consumeTime                                         |-> Placed(13, 8),
              orderEventType                                      |-> Placed(21, 1),
              accountTypeInternal                                 |-> Placed(22, 1),
              ackPhase                                            |-> Placed(23, 1),
              ackQualifiers                                       |-> Placed(24, 1),
              ackType                                             |-> Placed(25, 1),
              bookInOptional                                      |-> Placed(26, 8),
              bookOutTimeOptional                                 |-> Placed(34, 8),
              clientOrderIdOptional                               |-> Placed(42, 8),
              darkExecutionInstruction                            |-> Placed(50, 1),
              emm                                                 |-> Placed(51, 1),
              eventId                                             |-> Placed(52, 8),
              executionInstruction                                |-> Placed(60, 1),
              firmId                                              |-> Placed(61, 8),
              indicativeAuctionPrice                              |-> Placed(69, 8),
              indicativeAuctionVolume                             |-> Placed(77, 8),
              oeSessionId                                         |-> Placed(85, 8),
              lpRoleOptional                                      |-> Placed(93, 1),
              miFidIndicators                                     |-> Placed(94, 1),
              oeginFromMemberOptional                             |-> Placed(95, 8),
              oegoutTimeToMeOptional                              |-> Placed(103, 8),
              orderId                                             |-> Placed(111, 8),
              orderPriority                                       |-> Placed(119, 8),
              orderPx                                             |-> Placed(127, 8),
              orderQty                                            |-> Placed(135, 8),
              orderSide                                           |-> Placed(143, 1),
              orderType                                           |-> Placed(144, 1),
              origClientOrderId                                   |-> Placed(145, 8),
              stpid                                               |-> Placed(153, 2),
              symbolIndex                                         |-> Placed(155, 4),
              timeInForce                                         |-> Placed(159, 1),
              displayedQty                                        |-> Placed(160, 8),
              crossOrderIndicator                                 |-> Placed(168, 1),
              counterpartFirmId                                   |-> Placed(169, 8),
              executionIdOptional                                 |-> Placed(177, 4),
              executionPhaseOptional                              |-> Placed(181, 1),
              lastSharesOptional                                  |-> Placed(182, 8),
              lastTradedPxOptional                                |-> Placed(190, 8),
              leavesQty                                           |-> Placed(198, 8),
              tradeQualifierOptional                              |-> Placed(206, 1),
              tradeTime                                           |-> Placed(207, 8),
              tradeType                                           |-> Placed(215, 1),
              killReason                                          |-> Placed(216, 2),
              breachedCollarPrice                                 |-> Placed(218, 8),
              collarRejType                                       |-> Placed(226, 1),
              rejectedMessage                                     |-> Placed(227, 1),
              errorCodeOptional                                   |-> Placed(228, 2),
              stopQueuePriority                                   |-> Placed(230, 8),
              counterpartyReasonType                              |-> Placed(238, 1),
              quoteIndicator                                      |-> Placed(239, 1),
              lisTransactionId                                    |-> Placed(240, 4),
              wholesaleTradeType                                  |-> Placed(244, 1),
              escbMembership                                      |-> Placed(245, 1),
              tradeUniqueIdentifier                               |-> Placed(246, 16),
              orderTolerablePrice                                 |-> Placed(262, 8),
              orderSweepReason                                    |-> Placed(270, 1),
              orderQualifiersExtension                            |-> Placed(271, 2),
              rejectionOrigin                                     |-> Placed(273, 1),
              longOrderFreeTextSectionGroups                      |-> LaidLongOrderFreeTextSectionGroups[1].value,
              longOrderOptionalFieldsGroups                       |-> LaidLongOrderOptionalFieldsGroups[1].value,
              longOrderClearingFieldsGroups                       |-> LaidLongOrderClearingFieldsGroups[1].value,
              longOrderNonModifiableOptFieldsGroups               |-> LaidLongOrderNonModifiableOptFieldsGroups[1].value,
              nonModifiableShortCodesGroups                       |-> LaidNonModifiableShortCodesGroups[1].value,
              modifiableShortCodesGroups                          |-> LaidModifiableShortCodesGroups[1].value,
              longOrderCommercialFieldsGroups                     |-> LaidLongOrderCommercialFieldsGroups[1].value,
              longOrderModifiableCommercialInvestorFieldGroups    |-> LaidLongOrderModifiableCommercialInvestorFieldGroups[1].value,
              longOrderNonModifiableCommercialInvestorFieldGroups |-> LaidLongOrderNonModifiableCommercialInvestorFieldGroups[1].value,
              longOrderExtendedClearingAccountGroups              |-> LaidLongOrderExtendedClearingAccountGroups[1].value,
              longOrderStrategyFieldsGroups                       |-> LaidLongOrderStrategyFieldsGroups[1].value,
              longOrderOptionalFieldsDerivativesGroups            |-> LaidLongOrderOptionalFieldsDerivativesGroups[1].value,
              longOrderAdditionalInfosGroups                      |-> LaidLongOrderAdditionalInfosGroups[1].value,
              shortCodesDetailsNonModifiableGroups                |-> LaidShortCodesDetailsNonModifiableGroups[1].value,
              shortCodesDetailsModifiableGroups                   |-> LaidShortCodesDetailsModifiableGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 273) \o LaidLongOrderFreeTextSectionGroups[1].sent \o LaidLongOrderOptionalFieldsGroups[1].sent \o LaidLongOrderClearingFieldsGroups[1].sent \o LaidLongOrderNonModifiableOptFieldsGroups[1].sent \o LaidNonModifiableShortCodesGroups[1].sent \o LaidModifiableShortCodesGroups[1].sent \o LaidLongOrderCommercialFieldsGroups[1].sent \o LaidLongOrderModifiableCommercialInvestorFieldGroups[1].sent \o LaidLongOrderNonModifiableCommercialInvestorFieldGroups[1].sent \o LaidLongOrderExtendedClearingAccountGroups[1].sent \o LaidLongOrderStrategyFieldsGroups[1].sent \o LaidLongOrderOptionalFieldsDerivativesGroups[1].sent \o LaidLongOrderAdditionalInfosGroups[1].sent \o LaidShortCodesDetailsNonModifiableGroups[1].sent \o LaidShortCodesDetailsModifiableGroups[1].sent ],
       [ value |-> [first EXCEPT !.msgSeqNum = Paged(1, 4), !.produceTime = Paged(5, 8), !.consumeTime = Paged(13, 8), !.orderEventType = Paged(21, 1), !.accountTypeInternal = Paged(22, 1), !.ackPhase = Paged(23, 1), !.ackQualifiers = Paged(24, 1), !.ackType = Paged(25, 1), !.bookInOptional = Paged(26, 8), !.bookOutTimeOptional = Paged(34, 8), !.clientOrderIdOptional = Paged(42, 8), !.darkExecutionInstruction = Paged(50, 1), !.emm = Paged(51, 1), !.eventId = Paged(52, 8), !.executionInstruction = Paged(60, 1), !.firmId = Paged(61, 8), !.indicativeAuctionPrice = Paged(69, 8), !.indicativeAuctionVolume = Paged(77, 8), !.oeSessionId = Paged(85, 8), !.lpRoleOptional = Paged(93, 1), !.miFidIndicators = Paged(94, 1), !.oeginFromMemberOptional = Paged(95, 8), !.oegoutTimeToMeOptional = Paged(103, 8), !.orderId = Paged(111, 8), !.orderPriority = Paged(119, 8), !.orderPx = Paged(127, 8), !.orderQty = Paged(135, 8), !.orderSide = Paged(143, 1), !.orderType = Paged(144, 1), !.origClientOrderId = Paged(145, 8), !.stpid = Paged(153, 2), !.symbolIndex = Paged(155, 4), !.timeInForce = Paged(159, 1), !.displayedQty = Paged(160, 8), !.crossOrderIndicator = Paged(168, 1), !.counterpartFirmId = Paged(169, 8), !.executionIdOptional = Paged(177, 4), !.executionPhaseOptional = Paged(181, 1), !.lastSharesOptional = Paged(182, 8), !.lastTradedPxOptional = Paged(190, 8), !.leavesQty = Paged(198, 8), !.tradeQualifierOptional = Paged(206, 1), !.tradeTime = Paged(207, 8), !.tradeType = Paged(215, 1), !.killReason = Paged(216, 2), !.breachedCollarPrice = Paged(218, 8), !.collarRejType = Paged(226, 1), !.rejectedMessage = Paged(227, 1), !.errorCodeOptional = Paged(228, 2), !.stopQueuePriority = Paged(230, 8), !.counterpartyReasonType = Paged(238, 1), !.quoteIndicator = Paged(239, 1), !.lisTransactionId = Paged(240, 4), !.wholesaleTradeType = Paged(244, 1), !.escbMembership = Paged(245, 1), !.tradeUniqueIdentifier = Paged(246, 16), !.orderTolerablePrice = Paged(262, 8), !.orderSweepReason = Paged(270, 1), !.orderQualifiersExtension = Paged(271, 2), !.rejectionOrigin = Paged(273, 1)],
         sent  |-> Paged(1, 273) \o LaidLongOrderFreeTextSectionGroups[1].sent \o LaidLongOrderOptionalFieldsGroups[1].sent \o LaidLongOrderClearingFieldsGroups[1].sent \o LaidLongOrderNonModifiableOptFieldsGroups[1].sent \o LaidNonModifiableShortCodesGroups[1].sent \o LaidModifiableShortCodesGroups[1].sent \o LaidLongOrderCommercialFieldsGroups[1].sent \o LaidLongOrderModifiableCommercialInvestorFieldGroups[1].sent \o LaidLongOrderNonModifiableCommercialInvestorFieldGroups[1].sent \o LaidLongOrderExtendedClearingAccountGroups[1].sent \o LaidLongOrderStrategyFieldsGroups[1].sent \o LaidLongOrderOptionalFieldsDerivativesGroups[1].sent \o LaidLongOrderAdditionalInfosGroups[1].sent \o LaidShortCodesDetailsNonModifiableGroups[1].sent \o LaidShortCodesDetailsModifiableGroups[1].sent ] >>

(* Long Order Message writes every byte where the model places it, and reads it from there *)
LayoutLongOrderMessage ==
    \A at \in DOMAIN LaidLongOrderMessage :
        LET laid == LaidLongOrderMessage[at]
            read == DecodeLongOrderMessage(laid.sent)
        IN  /\ EncodeLongOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modifiable Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidModifiableShortCodesGroup2 ==
    << [ value |-> [ eventClientIdShortCode  |-> Placed(1, 4),
                     eventExecWFirmShortCode |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Modifiable Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutModifiableShortCodesGroup2 ==
    \A at \in DOMAIN LaidModifiableShortCodesGroup2 :
        LET laid == LaidModifiableShortCodesGroup2[at]
            read == DecodeModifiableShortCodesGroup2(laid.sent)
        IN  /\ EncodeModifiableShortCodesGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modifiable Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidModifiableShortCodesGroups2 ==
    << [ value |-> [ blockLengthShort          |-> Placed(1, 1),
                     modifiableShortCodesGroup |-> <<LaidModifiableShortCodesGroup2[1].value, LaidModifiableShortCodesGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidModifiableShortCodesGroup2[1].sent \o LaidModifiableShortCodesGroup2[1].sent ] >>

(* Modifiable Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutModifiableShortCodesGroups2 ==
    \A at \in DOMAIN LaidModifiableShortCodesGroups2 :
        LET laid == LaidModifiableShortCodesGroups2[at]
            read == DecodeModifiableShortCodesGroups2(laid.sent)
        IN  /\ EncodeModifiableShortCodesGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Modifiable Group laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsModifiableGroup2 ==
    << [ value |-> [ eventShortCodeType     |-> Placed(1, 1),
                     shortCodeRole          |-> Placed(2, 1),
                     shortCodeRoleQualifier |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* Short Codes Details Modifiable Group writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsModifiableGroup2 ==
    \A at \in DOMAIN LaidShortCodesDetailsModifiableGroup2 :
        LET laid == LaidShortCodesDetailsModifiableGroup2[at]
            read == DecodeShortCodesDetailsModifiableGroup2(laid.sent)
        IN  /\ EncodeShortCodesDetailsModifiableGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Modifiable Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsModifiableGroups2 ==
    << [ value |-> [ blockLengthShort                 |-> Placed(1, 1),
                     shortCodesDetailsModifiableGroup |-> <<LaidShortCodesDetailsModifiableGroup2[1].value, LaidShortCodesDetailsModifiableGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidShortCodesDetailsModifiableGroup2[1].sent \o LaidShortCodesDetailsModifiableGroup2[1].sent ] >>

(* Short Codes Details Modifiable Groups writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsModifiableGroups2 ==
    \A at \in DOMAIN LaidShortCodesDetailsModifiableGroups2 :
        LET laid == LaidShortCodesDetailsModifiableGroups2[at]
            read == DecodeShortCodesDetailsModifiableGroups2(laid.sent)
        IN  /\ EncodeShortCodesDetailsModifiableGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Short Order Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcShortOrderRejectMessage ==
    << [ value |-> [ msgSeqNum                         |-> Placed(1, 4),
                     produceTime                       |-> Placed(5, 8),
                     consumeTime                       |-> Placed(13, 8),
                     orderEventType                    |-> Placed(21, 1),
                     bookIn                            |-> Placed(22, 8),
                     bookOutTime                       |-> Placed(30, 8),
                     clientOrderId                     |-> Placed(38, 8),
                     emm                               |-> Placed(46, 1),
                     eventId                           |-> Placed(47, 8),
                     firmId                            |-> Placed(55, 8),
                     oeginFromMemberOptional           |-> Placed(63, 8),
                     oegoutTimeToMe                    |-> Placed(71, 8),
                     orderId                           |-> Placed(79, 8),
                     symbolIndex                       |-> Placed(87, 4),
                     breachedCollarPrice               |-> Placed(91, 8),
                     collarRejType                     |-> Placed(99, 1),
                     rejectedMessage                   |-> Placed(100, 1),
                     errorCode                         |-> Placed(101, 2),
                     miFidIndicatorsOptional           |-> Placed(103, 1),
                     oeSessionIdOptional               |-> Placed(104, 8),
                     orderSideOptional                 |-> Placed(112, 1),
                     timeInForceOptional               |-> Placed(113, 1),
                     rejectionOrigin                   |-> Placed(114, 1),
                     modifiableShortCodesGroups        |-> LaidModifiableShortCodesGroups2[1].value,
                     shortCodesDetailsModifiableGroups |-> LaidShortCodesDetailsModifiableGroups2[1].value ],
         sent  |-> Placed(1, 114) \o LaidModifiableShortCodesGroups2[1].sent \o LaidShortCodesDetailsModifiableGroups2[1].sent ] >>

(* Dc Short Order Reject Message writes every byte where the model places it, and reads it from there *)
LayoutDcShortOrderRejectMessage ==
    \A at \in DOMAIN LaidDcShortOrderRejectMessage :
        LET laid == LaidDcShortOrderRejectMessage[at]
            read == DecodeDcShortOrderRejectMessage(laid.sent)
        IN  /\ EncodeDcShortOrderRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Short Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcShortTradeCancellationMessage ==
    << [ value |-> [ msgSeqNum             |-> Placed(1, 4),
                     produceTime           |-> Placed(5, 8),
                     consumeTime           |-> Placed(13, 8),
                     executionId           |-> Placed(21, 4),
                     emm                   |-> Placed(25, 1),
                     eventId               |-> Placed(26, 8),
                     symbolIndex           |-> Placed(34, 4),
                     bookIn                |-> Placed(38, 8),
                     lastTradedPx          |-> Placed(46, 8),
                     lastShares            |-> Placed(54, 8),
                     tradeUniqueIdentifier |-> Placed(62, 16) ],
         sent  |-> Placed(1, 77) ] >>

(* Dc Short Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutDcShortTradeCancellationMessage ==
    \A at \in DOMAIN LaidDcShortTradeCancellationMessage :
        LET laid == LaidDcShortTradeCancellationMessage[at]
            read == DecodeDcShortTradeCancellationMessage(laid.sent)
        IN  /\ EncodeDcShortTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Static Collars Rep Group laid out: what each field holds, and the bytes the model sends it as *)
LaidStaticCollarsRepGroup ==
    << [ value |-> [ updateType |-> Placed(1, 1),
                     price      |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Static Collars Rep Group writes every byte where the model places it, and reads it from there *)
LayoutStaticCollarsRepGroup ==
    \A at \in DOMAIN LaidStaticCollarsRepGroup :
        LET laid == LaidStaticCollarsRepGroup[at]
            read == DecodeStaticCollarsRepGroup(laid.sent)
        IN  /\ EncodeStaticCollarsRepGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Static Collars Rep Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidStaticCollarsRepGroups ==
    << [ value |-> [ blockLengthShort      |-> Placed(1, 1),
                     staticCollarsRepGroup |-> <<LaidStaticCollarsRepGroup[1].value, LaidStaticCollarsRepGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidStaticCollarsRepGroup[1].sent \o LaidStaticCollarsRepGroup[1].sent ] >>

(* Static Collars Rep Groups writes every byte where the model places it, and reads it from there *)
LayoutStaticCollarsRepGroups ==
    \A at \in DOMAIN LaidStaticCollarsRepGroups :
        LET laid == LaidStaticCollarsRepGroups[at]
            read == DecodeStaticCollarsRepGroups(laid.sent)
        IN  /\ EncodeStaticCollarsRepGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Static Collars Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcStaticCollarsMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     produceTime            |-> Placed(5, 8),
                     consumeTime            |-> Placed(13, 8),
                     symbolIndex            |-> Placed(21, 4),
                     emm                    |-> Placed(25, 1),
                     staticCollarsRepGroups |-> LaidStaticCollarsRepGroups[1].value ],
         sent  |-> Placed(1, 25) \o LaidStaticCollarsRepGroups[1].sent ] >>

(* Dc Static Collars Message writes every byte where the model places it, and reads it from there *)
LayoutDcStaticCollarsMessage ==
    \A at \in DOMAIN LaidDcStaticCollarsMessage :
        LET laid == LaidDcStaticCollarsMessage[at]
            read == DecodeDcStaticCollarsMessage(laid.sent)
        IN  /\ EncodeDcStaticCollarsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Non Modifiable Group laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsNonModifiableGroup2 ==
    << [ value |-> [ originalShortCodeType  |-> Placed(1, 1),
                     shortCodeRole          |-> Placed(2, 1),
                     shortCodeRoleQualifier |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* Short Codes Details Non Modifiable Group writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsNonModifiableGroup2 ==
    \A at \in DOMAIN LaidShortCodesDetailsNonModifiableGroup2 :
        LET laid == LaidShortCodesDetailsNonModifiableGroup2[at]
            read == DecodeShortCodesDetailsNonModifiableGroup2(laid.sent)
        IN  /\ EncodeShortCodesDetailsNonModifiableGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Non Modifiable Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsNonModifiableGroups2 ==
    << [ value |-> [ blockLengthShort                    |-> Placed(1, 1),
                     shortCodesDetailsNonModifiableGroup |-> <<LaidShortCodesDetailsNonModifiableGroup2[1].value, LaidShortCodesDetailsNonModifiableGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidShortCodesDetailsNonModifiableGroup2[1].sent \o LaidShortCodesDetailsNonModifiableGroup2[1].sent ] >>

(* Short Codes Details Non Modifiable Groups writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsNonModifiableGroups2 ==
    \A at \in DOMAIN LaidShortCodesDetailsNonModifiableGroups2 :
        LET laid == LaidShortCodesDetailsNonModifiableGroups2[at]
            read == DecodeShortCodesDetailsNonModifiableGroups2(laid.sent)
        IN  /\ EncodeShortCodesDetailsNonModifiableGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Modifiable Group laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsModifiableGroup3 ==
    << [ value |-> [ eventShortCodeType     |-> Placed(1, 1),
                     shortCodeRole          |-> Placed(2, 1),
                     shortCodeRoleQualifier |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* Short Codes Details Modifiable Group writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsModifiableGroup3 ==
    \A at \in DOMAIN LaidShortCodesDetailsModifiableGroup3 :
        LET laid == LaidShortCodesDetailsModifiableGroup3[at]
            read == DecodeShortCodesDetailsModifiableGroup3(laid.sent)
        IN  /\ EncodeShortCodesDetailsModifiableGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Modifiable Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsModifiableGroups3 ==
    << [ value |-> [ blockLengthShort                 |-> Placed(1, 1),
                     shortCodesDetailsModifiableGroup |-> <<LaidShortCodesDetailsModifiableGroup3[1].value, LaidShortCodesDetailsModifiableGroup3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidShortCodesDetailsModifiableGroup3[1].sent \o LaidShortCodesDetailsModifiableGroup3[1].sent ] >>

(* Short Codes Details Modifiable Groups writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsModifiableGroups3 ==
    \A at \in DOMAIN LaidShortCodesDetailsModifiableGroups3 :
        LET laid == LaidShortCodesDetailsModifiableGroups3[at]
            read == DecodeShortCodesDetailsModifiableGroups3(laid.sent)
        IN  /\ EncodeShortCodesDetailsModifiableGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Bust Notification Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBustNotificationMessage ==
    << [ value |-> [ msgSeqNum                            |-> Placed(1, 4),
                     produceTime                          |-> Placed(5, 8),
                     consumeTime                          |-> Placed(13, 8),
                     firmId                               |-> Placed(21, 8),
                     oeSessionId                          |-> Placed(29, 8),
                     orderSide                            |-> Placed(37, 1),
                     bookOutTime                          |-> Placed(38, 8),
                     bookInTime                           |-> Placed(46, 8),
                     symbolIndex                          |-> Placed(54, 4),
                     emm                                  |-> Placed(58, 1),
                     executionId                          |-> Placed(59, 4),
                     lastShares                           |-> Placed(63, 8),
                     lastTradedPx                         |-> Placed(71, 8),
                     orderId                              |-> Placed(79, 8),
                     miFidIndicators                      |-> Placed(87, 1),
                     clearingFirmId                       |-> Placed(88, 8),
                     tradingCapacity                      |-> Placed(96, 1),
                     oeginFromMember                      |-> Placed(97, 8),
                     executionPhase                       |-> Placed(105, 1),
                     tradeQualifier                       |-> Placed(106, 1),
                     counterpartFirmId                    |-> Placed(107, 8),
                     orderType                            |-> Placed(115, 1),
                     timeInForceOptional                  |-> Placed(116, 1),
                     clearingInstructionOptional          |-> Placed(117, 2),
                     technicalOrigin                      |-> Placed(119, 1),
                     freeText                             |-> Placed(120, 18),
                     accountNumber                        |-> Placed(138, 12),
                     accountType                          |-> Placed(150, 1),
                     lpRoleOptional                       |-> Placed(151, 1),
                     openClose                            |-> Placed(152, 2),
                     originalInvestDecisWFirmShortCode    |-> Placed(154, 4),
                     originalNonExecBrokerShortCode       |-> Placed(158, 4),
                     eventClientIdShortCode               |-> Placed(162, 4),
                     eventExecWFirmShortCode              |-> Placed(166, 4),
                     originalClientIdShortCode            |-> Placed(170, 4),
                     originalExecWFirmShortCode           |-> Placed(174, 4),
                     clearingAccount                      |-> Placed(178, 16),
                     lisTransactionId                     |-> Placed(194, 4),
                     parentExecId                         |-> Placed(198, 4),
                     parentSymbolIndex                    |-> Placed(202, 4),
                     tradeUniqueIdentifier                |-> Placed(206, 16),
                     parentTradeUniqueIdentifier          |-> Placed(222, 16),
                     shortCodesDetailsNonModifiableGroups |-> LaidShortCodesDetailsNonModifiableGroups2[1].value,
                     shortCodesDetailsModifiableGroups    |-> LaidShortCodesDetailsModifiableGroups3[1].value ],
         sent  |-> Placed(1, 237) \o LaidShortCodesDetailsNonModifiableGroups2[1].sent \o LaidShortCodesDetailsModifiableGroups3[1].sent ] >>

(* Trade Bust Notification Message writes every byte where the model places it, and reads it from there *)
LayoutTradeBustNotificationMessage ==
    \A at \in DOMAIN LaidTradeBustNotificationMessage :
        LET laid == LaidTradeBustNotificationMessage[at]
            read == DecodeTradeBustNotificationMessage(laid.sent)
        IN  /\ EncodeTradeBustNotificationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote Rep Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuoteRepGroup ==
    << [ value |-> [ bidSize           |-> Placed(1, 8),
                     bidPx             |-> Placed(9, 8),
                     bidQuotePriority  |-> Placed(17, 8),
                     bidOrderId        |-> Placed(25, 8),
                     buyRevisionFlag   |-> Placed(33, 1),
                     bidErrorCode      |-> Placed(34, 2),
                     bidOeSessionId    |-> Placed(36, 8),
                     rfeAnswerOptional |-> Placed(44, 1),
                     bidLeavesQuantity |-> Placed(45, 8),
                     bidPreviousSize   |-> Placed(53, 8),
                     bidPreviousPx     |-> Placed(61, 8) ],
         sent  |-> Placed(1, 68) ] >>

(* Bid Quote Rep Group writes every byte where the model places it, and reads it from there *)
LayoutBidQuoteRepGroup ==
    \A at \in DOMAIN LaidBidQuoteRepGroup :
        LET laid == LaidBidQuoteRepGroup[at]
            read == DecodeBidQuoteRepGroup(laid.sent)
        IN  /\ EncodeBidQuoteRepGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote Rep Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuoteRepGroups ==
    << [ value |-> [ blockLengthShort |-> Placed(1, 1),
                     bidQuoteRepGroup |-> <<LaidBidQuoteRepGroup[1].value, LaidBidQuoteRepGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidBidQuoteRepGroup[1].sent \o LaidBidQuoteRepGroup[1].sent ] >>

(* Bid Quote Rep Groups writes every byte where the model places it, and reads it from there *)
LayoutBidQuoteRepGroups ==
    \A at \in DOMAIN LaidBidQuoteRepGroups :
        LET laid == LaidBidQuoteRepGroups[at]
            read == DecodeBidQuoteRepGroups(laid.sent)
        IN  /\ EncodeBidQuoteRepGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Offer Quote Rep Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOfferQuoteRepGroup ==
    << [ value |-> [ offerSize           |-> Placed(1, 8),
                     offerPx             |-> Placed(9, 8),
                     offerQuotePriority  |-> Placed(17, 8),
                     offerOrderId        |-> Placed(25, 8),
                     sellRevisionFlag    |-> Placed(33, 1),
                     offerErrorCode      |-> Placed(34, 2),
                     offerOeSessionId    |-> Placed(36, 8),
                     rfeAnswerOptional   |-> Placed(44, 1),
                     offerLeavesQuantity |-> Placed(45, 8),
                     offerPreviousSize   |-> Placed(53, 8),
                     offerPreviousPx     |-> Placed(61, 8) ],
         sent  |-> Placed(1, 68) ] >>

(* Offer Quote Rep Group writes every byte where the model places it, and reads it from there *)
LayoutOfferQuoteRepGroup ==
    \A at \in DOMAIN LaidOfferQuoteRepGroup :
        LET laid == LaidOfferQuoteRepGroup[at]
            read == DecodeOfferQuoteRepGroup(laid.sent)
        IN  /\ EncodeOfferQuoteRepGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Offer Quote Rep Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOfferQuoteRepGroups ==
    << [ value |-> [ blockLengthShort   |-> Placed(1, 1),
                     offerQuoteRepGroup |-> <<LaidOfferQuoteRepGroup[1].value, LaidOfferQuoteRepGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidOfferQuoteRepGroup[1].sent \o LaidOfferQuoteRepGroup[1].sent ] >>

(* Offer Quote Rep Groups writes every byte where the model places it, and reads it from there *)
LayoutOfferQuoteRepGroups ==
    \A at \in DOMAIN LaidOfferQuoteRepGroups :
        LET laid == LaidOfferQuoteRepGroups[at]
            read == DecodeOfferQuoteRepGroups(laid.sent)
        IN  /\ EncodeOfferQuoteRepGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clearing Dataset Group laid out: what each field holds, and the bytes the model sends it as *)
LaidClearingDatasetGroup ==
    << [ value |-> [ clearingFirmIdOptional      |-> Placed(1, 8),
                     clientId                    |-> Placed(9, 8),
                     accountNumber               |-> Placed(17, 12),
                     technicalOrigin             |-> Placed(29, 1),
                     openClose                   |-> Placed(30, 2),
                     clearingInstructionOptional |-> Placed(32, 2),
                     freeText                    |-> Placed(34, 18) ],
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

(* Non Modifiable Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidNonModifiableShortCodesGroup2 ==
    << [ value |-> [ originalClientIdShortCode         |-> Placed(1, 4),
                     originalExecWFirmShortCode        |-> Placed(5, 4),
                     originalInvestDecisWFirmShortCode |-> Placed(9, 4),
                     originalNonExecBrokerShortCode    |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Non Modifiable Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutNonModifiableShortCodesGroup2 ==
    \A at \in DOMAIN LaidNonModifiableShortCodesGroup2 :
        LET laid == LaidNonModifiableShortCodesGroup2[at]
            read == DecodeNonModifiableShortCodesGroup2(laid.sent)
        IN  /\ EncodeNonModifiableShortCodesGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Non Modifiable Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNonModifiableShortCodesGroups2 ==
    << [ value |-> [ blockLengthShort             |-> Placed(1, 1),
                     nonModifiableShortCodesGroup |-> <<LaidNonModifiableShortCodesGroup2[1].value, LaidNonModifiableShortCodesGroup2[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidNonModifiableShortCodesGroup2[1].sent \o LaidNonModifiableShortCodesGroup2[1].sent ] >>

(* Non Modifiable Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutNonModifiableShortCodesGroups2 ==
    \A at \in DOMAIN LaidNonModifiableShortCodesGroups2 :
        LET laid == LaidNonModifiableShortCodesGroups2[at]
            read == DecodeNonModifiableShortCodesGroups2(laid.sent)
        IN  /\ EncodeNonModifiableShortCodesGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modifiable Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidModifiableShortCodesGroup3 ==
    << [ value |-> [ eventClientIdShortCode  |-> Placed(1, 4),
                     eventExecWFirmShortCode |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Modifiable Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutModifiableShortCodesGroup3 ==
    \A at \in DOMAIN LaidModifiableShortCodesGroup3 :
        LET laid == LaidModifiableShortCodesGroup3[at]
            read == DecodeModifiableShortCodesGroup3(laid.sent)
        IN  /\ EncodeModifiableShortCodesGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Modifiable Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidModifiableShortCodesGroups3 ==
    << [ value |-> [ blockLengthShort          |-> Placed(1, 1),
                     modifiableShortCodesGroup |-> <<LaidModifiableShortCodesGroup3[1].value, LaidModifiableShortCodesGroup3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidModifiableShortCodesGroup3[1].sent \o LaidModifiableShortCodesGroup3[1].sent ] >>

(* Modifiable Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutModifiableShortCodesGroups3 ==
    \A at \in DOMAIN LaidModifiableShortCodesGroups3 :
        LET laid == LaidModifiableShortCodesGroups3[at]
            read == DecodeModifiableShortCodesGroups3(laid.sent)
        IN  /\ EncodeModifiableShortCodesGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcQuoteMessage ==
    << [ value |-> [ msgSeqNum                     |-> Placed(1, 4),
                     produceTime                   |-> Placed(5, 8),
                     consumeTime                   |-> Placed(13, 8),
                     bookIn                        |-> Placed(21, 8),
                     bookOutTime                   |-> Placed(29, 8),
                     symbolIndex                   |-> Placed(37, 4),
                     emm                           |-> Placed(41, 1),
                     eventId                       |-> Placed(42, 8),
                     clientOrderId                 |-> Placed(50, 8),
                     tradingCapacity               |-> Placed(58, 1),
                     accountType                   |-> Placed(59, 1),
                     lpRole                        |-> Placed(60, 1),
                     miFidIndicators               |-> Placed(61, 1),
                     rfeAnswer                     |-> Placed(62, 1),
                     firmId                        |-> Placed(63, 8),
                     executionInstructionOptional  |-> Placed(71, 1),
                     stpid                         |-> Placed(72, 2),
                     bidQuoteRepGroups             |-> LaidBidQuoteRepGroups[1].value,
                     offerQuoteRepGroups           |-> LaidOfferQuoteRepGroups[1].value,
                     clearingDatasetGroups         |-> LaidClearingDatasetGroups[1].value,
                     nonModifiableShortCodesGroups |-> LaidNonModifiableShortCodesGroups2[1].value,
                     modifiableShortCodesGroups    |-> LaidModifiableShortCodesGroups3[1].value ],
         sent  |-> Placed(1, 73) \o LaidBidQuoteRepGroups[1].sent \o LaidOfferQuoteRepGroups[1].sent \o LaidClearingDatasetGroups[1].sent \o LaidNonModifiableShortCodesGroups2[1].sent \o LaidModifiableShortCodesGroups3[1].sent ] >>

(* Dc Quote Message writes every byte where the model places it, and reads it from there *)
LayoutDcQuoteMessage ==
    \A at \in DOMAIN LaidDcQuoteMessage :
        LET laid == LaidDcQuoteMessage[at]
            read == DecodeDcQuoteMessage(laid.sent)
        IN  /\ EncodeDcQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dcafqrfe Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcafqrfeMessage ==
    << [ value |-> [ msgSeqNum    |-> Placed(1, 4),
                     produceTime  |-> Placed(5, 8),
                     consumeTime  |-> Placed(13, 8),
                     afqReason    |-> Placed(21, 1),
                     bookOutTime  |-> Placed(22, 8),
                     emm          |-> Placed(30, 1),
                     eventId      |-> Placed(31, 8),
                     symbolIndex  |-> Placed(39, 4),
                     firmId       |-> Placed(43, 8),
                     afqIndicator |-> Placed(51, 1),
                     oeSessionId  |-> Placed(52, 8) ],
         sent  |-> Placed(1, 59) ] >>

(* Dcafqrfe Message writes every byte where the model places it, and reads it from there *)
LayoutDcafqrfeMessage ==
    \A at \in DOMAIN LaidDcafqrfeMessage :
        LET laid == LaidDcafqrfeMessage[at]
            read == DecodeDcafqrfeMessage(laid.sent)
        IN  /\ EncodeDcafqrfeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Declaration New Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcDeclarationNewMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     produceTime            |-> Placed(5, 8),
                     consumeTime            |-> Placed(13, 8),
                     messageSendingTime     |-> Placed(21, 8),
                     bookIn                 |-> Placed(29, 8),
                     bookOutTime            |-> Placed(37, 8),
                     oeginFromMember        |-> Placed(45, 8),
                     oegoutTimeToMe         |-> Placed(53, 8),
                     eventId                |-> Placed(61, 8),
                     declarationEventType   |-> Placed(69, 1),
                     firmId                 |-> Placed(70, 8),
                     oeSessionId            |-> Placed(78, 8),
                     accountType            |-> Placed(86, 1),
                     clientOrderId          |-> Placed(87, 8),
                     emm                    |-> Placed(95, 1),
                     declarationId          |-> Placed(96, 8),
                     declarationStatus      |-> Placed(104, 1),
                     priceOptional          |-> Placed(105, 8),
                     quantityOptional       |-> Placed(113, 8),
                     side                   |-> Placed(121, 1),
                     symbolIndex            |-> Placed(122, 4),
                     operationType          |-> Placed(126, 1),
                     crossOrderIndicator    |-> Placed(127, 1),
                     enteringCounterparty   |-> Placed(128, 8),
                     traderId               |-> Placed(136, 16),
                     investorId             |-> Placed(152, 16),
                     freeText               |-> Placed(168, 18),
                     principalCode          |-> Placed(186, 8),
                     clearingFirmIdOptional |-> Placed(194, 8),
                     clearingAccount        |-> Placed(202, 16),
                     settlementPeriod       |-> Placed(218, 1),
                     settlementFlag         |-> Placed(219, 1),
                     guaranteeFlag          |-> Placed(220, 1),
                     transactionPriceType   |-> Placed(221, 1) ],
         sent  |-> Placed(1, 221) ] >>

(* Dc Declaration New Message writes every byte where the model places it, and reads it from there *)
LayoutDcDeclarationNewMessage ==
    \A at \in DOMAIN LaidDcDeclarationNewMessage :
        LET laid == LaidDcDeclarationNewMessage[at]
            read == DecodeDcDeclarationNewMessage(laid.sent)
        IN  /\ EncodeDcDeclarationNewMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Short Declaration Reject Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcShortDeclarationRejectMessage ==
    << [ value |-> [ msgSeqNum            |-> Placed(1, 4),
                     produceTime          |-> Placed(5, 8),
                     consumeTime          |-> Placed(13, 8),
                     messageSendingTime   |-> Placed(21, 8),
                     bookIn               |-> Placed(29, 8),
                     bookOutTime          |-> Placed(37, 8),
                     oeginFromMember      |-> Placed(45, 8),
                     oegoutTimeToMe       |-> Placed(53, 8),
                     eventId              |-> Placed(61, 8),
                     declarationEventType |-> Placed(69, 1),
                     firmId               |-> Placed(70, 8),
                     clientOrderId        |-> Placed(78, 8),
                     emm                  |-> Placed(86, 1),
                     declarationId        |-> Placed(87, 8),
                     symbolIndex          |-> Placed(95, 4),
                     errorCode            |-> Placed(99, 2),
                     rejectedMessageId    |-> Placed(101, 2) ],
         sent  |-> Placed(1, 102) ] >>

(* Dc Short Declaration Reject Message writes every byte where the model places it, and reads it from there *)
LayoutDcShortDeclarationRejectMessage ==
    \A at \in DOMAIN LaidDcShortDeclarationRejectMessage :
        LET laid == LaidDcShortDeclarationRejectMessage[at]
            read == DecodeDcShortDeclarationRejectMessage(laid.sent)
        IN  /\ EncodeDcShortDeclarationRejectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Short Declaration Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcShortDeclarationCancelMessage ==
    << [ value |-> [ msgSeqNum             |-> Placed(1, 4),
                     produceTime           |-> Placed(5, 8),
                     consumeTime           |-> Placed(13, 8),
                     messageSendingTime    |-> Placed(21, 8),
                     bookIn                |-> Placed(29, 8),
                     bookOutTime           |-> Placed(37, 8),
                     oeginFromMember       |-> Placed(45, 8),
                     oegoutTimeToMe        |-> Placed(53, 8),
                     eventId               |-> Placed(61, 8),
                     declarationEventType  |-> Placed(69, 1),
                     firmId                |-> Placed(70, 8),
                     oeSessionId           |-> Placed(78, 8),
                     clientOrderId         |-> Placed(86, 8),
                     emm                   |-> Placed(94, 1),
                     declarationId         |-> Placed(95, 8),
                     symbolIndex           |-> Placed(103, 4),
                     declarationKillReason |-> Placed(107, 1) ],
         sent  |-> Placed(1, 107) ] >>

(* Dc Short Declaration Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutDcShortDeclarationCancelMessage ==
    \A at \in DOMAIN LaidDcShortDeclarationCancelMessage :
        LET laid == LaidDcShortDeclarationCancelMessage[at]
            read == DecodeDcShortDeclarationCancelMessage(laid.sent)
        IN  /\ EncodeDcShortDeclarationCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Trade Declarations Group laid out: what each field holds, and the bytes the model sends it as *)
LaidShortTradeDeclarationsGroup ==
    << [ value |-> [ declarationId          |-> Placed(1, 8),
                     priceOptional          |-> Placed(9, 8),
                     quantityOptional       |-> Placed(17, 8),
                     operationType          |-> Placed(25, 1),
                     side                   |-> Placed(26, 1),
                     firmId                 |-> Placed(27, 8),
                     oePartitionId          |-> Placed(35, 2),
                     logicalAccessId        |-> Placed(37, 4),
                     bookIn                 |-> Placed(41, 8),
                     traderId               |-> Placed(49, 16),
                     investorId             |-> Placed(65, 16),
                     principalCode          |-> Placed(81, 8),
                     clearingFirmIdOptional |-> Placed(89, 8),
                     clearingAccount        |-> Placed(97, 16),
                     accountType            |-> Placed(113, 1),
                     clientOrderId          |-> Placed(114, 8),
                     freeText               |-> Placed(122, 18) ],
         sent  |-> Placed(1, 139) ] >>

(* Short Trade Declarations Group writes every byte where the model places it, and reads it from there *)
LayoutShortTradeDeclarationsGroup ==
    \A at \in DOMAIN LaidShortTradeDeclarationsGroup :
        LET laid == LaidShortTradeDeclarationsGroup[at]
            read == DecodeShortTradeDeclarationsGroup(laid.sent)
        IN  /\ EncodeShortTradeDeclarationsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Trade Declarations Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidShortTradeDeclarationsGroups ==
    << [ value |-> [ blockLengthShort            |-> Placed(1, 1),
                     shortTradeDeclarationsGroup |-> <<LaidShortTradeDeclarationsGroup[1].value, LaidShortTradeDeclarationsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidShortTradeDeclarationsGroup[1].sent \o LaidShortTradeDeclarationsGroup[1].sent ] >>

(* Short Trade Declarations Groups writes every byte where the model places it, and reads it from there *)
LayoutShortTradeDeclarationsGroups ==
    \A at \in DOMAIN LaidShortTradeDeclarationsGroups :
        LET laid == LaidShortTradeDeclarationsGroups[at]
            read == DecodeShortTradeDeclarationsGroups(laid.sent)
        IN  /\ EncodeShortTradeDeclarationsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Short Trade Declaration Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcShortTradeDeclarationMessage ==
    << [ value |-> [ msgSeqNum                    |-> Placed(1, 4),
                     produceTime                  |-> Placed(5, 8),
                     consumeTime                  |-> Placed(13, 8),
                     eventId                      |-> Placed(21, 8),
                     emm                          |-> Placed(29, 1),
                     symbolIndex                  |-> Placed(30, 4),
                     executionId                  |-> Placed(34, 4),
                     crossOrderIndicator          |-> Placed(38, 1),
                     tradeTime                    |-> Placed(39, 8),
                     publicationTime              |-> Placed(47, 8),
                     sessionOptional              |-> Placed(55, 1),
                     tradeType                    |-> Placed(56, 1),
                     settlementPeriodOptional     |-> Placed(57, 1),
                     settlementFlagOptional       |-> Placed(58, 1),
                     guaranteeFlagOptional        |-> Placed(59, 1),
                     shortTradeDeclarationsGroups |-> LaidShortTradeDeclarationsGroups[1].value ],
         sent  |-> Placed(1, 59) \o LaidShortTradeDeclarationsGroups[1].sent ] >>

(* Dc Short Trade Declaration Message writes every byte where the model places it, and reads it from there *)
LayoutDcShortTradeDeclarationMessage ==
    \A at \in DOMAIN LaidDcShortTradeDeclarationMessage :
        LET laid == LaidDcShortTradeDeclarationMessage[at]
            read == DecodeDcShortTradeDeclarationMessage(laid.sent)
        IN  /\ EncodeDcShortTradeDeclarationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Short Trade Declaration Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcShortTradeDeclarationCancellationMessage ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     produceTime |-> Placed(5, 8),
                     consumeTime |-> Placed(13, 8),
                     bookIn      |-> Placed(21, 8),
                     eventId     |-> Placed(29, 8),
                     emm         |-> Placed(37, 1),
                     executionId |-> Placed(38, 4),
                     symbolIndex |-> Placed(42, 4),
                     price       |-> Placed(46, 8),
                     quantity    |-> Placed(54, 8) ],
         sent  |-> Placed(1, 61) ] >>

(* Dc Short Trade Declaration Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutDcShortTradeDeclarationCancellationMessage ==
    \A at \in DOMAIN LaidDcShortTradeDeclarationCancellationMessage :
        LET laid == LaidDcShortTradeDeclarationCancellationMessage[at]
            read == DecodeDcShortTradeDeclarationCancellationMessage(laid.sent)
        IN  /\ EncodeDcShortTradeDeclarationCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Trade Bust Declaration Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcTradeBustDeclarationMessage ==
    << [ value |-> [ msgSeqNum              |-> Placed(1, 4),
                     produceTime            |-> Placed(5, 8),
                     consumeTime            |-> Placed(13, 8),
                     messageSendingTime     |-> Placed(21, 8),
                     bookIn                 |-> Placed(29, 8),
                     bookOutTime            |-> Placed(37, 8),
                     oeginFromMember        |-> Placed(45, 8),
                     oegoutTimeToMe         |-> Placed(53, 8),
                     eventId                |-> Placed(61, 8),
                     declarationEventType   |-> Placed(69, 1),
                     firmId                 |-> Placed(70, 8),
                     oeSessionId            |-> Placed(78, 8),
                     accountType            |-> Placed(86, 1),
                     clientOrderId          |-> Placed(87, 8),
                     emm                    |-> Placed(95, 1),
                     declarationId          |-> Placed(96, 8),
                     declarationStatus      |-> Placed(104, 1),
                     priceOptional          |-> Placed(105, 8),
                     quantityOptional       |-> Placed(113, 8),
                     side                   |-> Placed(121, 1),
                     symbolIndex            |-> Placed(122, 4),
                     operationType          |-> Placed(126, 1),
                     enteringCounterparty   |-> Placed(127, 8),
                     traderId               |-> Placed(135, 16),
                     investorId             |-> Placed(151, 16),
                     freeText               |-> Placed(167, 18),
                     clearingFirmIdOptional |-> Placed(185, 8),
                     clearingAccount        |-> Placed(193, 16) ],
         sent  |-> Placed(1, 208) ] >>

(* Dc Trade Bust Declaration Message writes every byte where the model places it, and reads it from there *)
LayoutDcTradeBustDeclarationMessage ==
    \A at \in DOMAIN LaidDcTradeBustDeclarationMessage :
        LET laid == LaidDcTradeBustDeclarationMessage[at]
            read == DecodeDcTradeBustDeclarationMessage(laid.sent)
        IN  /\ EncodeDcTradeBustDeclarationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Matched Orders Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMatchedOrdersGroup ==
    << [ value |-> [ orderId                     |-> Placed(1, 8),
                     orderSide                   |-> Placed(9, 1),
                     orderType                   |-> Placed(10, 1),
                     timeInForce                 |-> Placed(11, 1),
                     orderPx                     |-> Placed(12, 8),
                     clientId                    |-> Placed(20, 8),
                     technicalOrigin             |-> Placed(28, 1),
                     openClose                   |-> Placed(29, 2),
                     clientOrderId               |-> Placed(31, 8),
                     firmId                      |-> Placed(39, 8),
                     oePartitionIdOptional       |-> Placed(47, 2),
                     logicalAccessIdOptional     |-> Placed(49, 4),
                     bookInOptional              |-> Placed(53, 8),
                     tradeQualifierOptional      |-> Placed(61, 1),
                     accountTypeInternalOptional |-> Placed(62, 1),
                     lpRoleOptional              |-> Placed(63, 1),
                     clearingAccount             |-> Placed(64, 16),
                     freeText                    |-> Placed(80, 18),
                     clearingFirmIdOptional      |-> Placed(98, 8),
                     traderId                    |-> Placed(106, 16),
                     originalInvestorId          |-> Placed(122, 16),
                     crossOrderIndicatorOptional |-> Placed(138, 1),
                     clearingInstruction         |-> Placed(139, 2) ],
         sent  |-> Placed(1, 140) ] >>

(* Matched Orders Group writes every byte where the model places it, and reads it from there *)
LayoutMatchedOrdersGroup ==
    \A at \in DOMAIN LaidMatchedOrdersGroup :
        LET laid == LaidMatchedOrdersGroup[at]
            read == DecodeMatchedOrdersGroup(laid.sent)
        IN  /\ EncodeMatchedOrdersGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Matched Orders Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMatchedOrdersGroups ==
    << [ value |-> [ blockLengthShort   |-> Placed(1, 1),
                     matchedOrdersGroup |-> <<LaidMatchedOrdersGroup[1].value, LaidMatchedOrdersGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMatchedOrdersGroup[1].sent \o LaidMatchedOrdersGroup[1].sent ] >>

(* Matched Orders Groups writes every byte where the model places it, and reads it from there *)
LayoutMatchedOrdersGroups ==
    \A at \in DOMAIN LaidMatchedOrdersGroups :
        LET laid == LaidMatchedOrdersGroups[at]
            read == DecodeMatchedOrdersGroups(laid.sent)
        IN  /\ EncodeMatchedOrdersGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Matched Declarations Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMatchedDeclarationsGroup ==
    << [ value |-> [ declarationId               |-> Placed(1, 8),
                     side                        |-> Placed(9, 1),
                     operationType               |-> Placed(10, 1),
                     firmId                      |-> Placed(11, 8),
                     oePartitionIdOptional       |-> Placed(19, 2),
                     logicalAccessIdOptional     |-> Placed(21, 4),
                     bookInOptional              |-> Placed(25, 8),
                     accountTypeOptional         |-> Placed(33, 1),
                     clientOrderId               |-> Placed(34, 8),
                     freeText                    |-> Placed(42, 18),
                     clearingFirmIdOptional      |-> Placed(60, 8),
                     clearingAccount             |-> Placed(68, 16),
                     principalCode               |-> Placed(84, 8),
                     crossOrderIndicatorOptional |-> Placed(92, 1),
                     traderId                    |-> Placed(93, 16),
                     investorId                  |-> Placed(109, 16) ],
         sent  |-> Placed(1, 124) ] >>

(* Matched Declarations Group writes every byte where the model places it, and reads it from there *)
LayoutMatchedDeclarationsGroup ==
    \A at \in DOMAIN LaidMatchedDeclarationsGroup :
        LET laid == LaidMatchedDeclarationsGroup[at]
            read == DecodeMatchedDeclarationsGroup(laid.sent)
        IN  /\ EncodeMatchedDeclarationsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Matched Declarations Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidMatchedDeclarationsGroups ==
    << [ value |-> [ blockLengthShort         |-> Placed(1, 1),
                     matchedDeclarationsGroup |-> <<LaidMatchedDeclarationsGroup[1].value, LaidMatchedDeclarationsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidMatchedDeclarationsGroup[1].sent \o LaidMatchedDeclarationsGroup[1].sent ] >>

(* Matched Declarations Groups writes every byte where the model places it, and reads it from there *)
LayoutMatchedDeclarationsGroups ==
    \A at \in DOMAIN LaidMatchedDeclarationsGroups :
        LET laid == LaidMatchedDeclarationsGroups[at]
            read == DecodeMatchedDeclarationsGroups(laid.sent)
        IN  /\ EncodeMatchedDeclarationsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcTradeMessage ==
    << [ value |-> [ msgSeqNum                 |-> Placed(1, 4),
                     produceTime               |-> Placed(5, 8),
                     consumeTime               |-> Placed(13, 8),
                     eventId                   |-> Placed(21, 8),
                     executionId               |-> Placed(29, 4),
                     quantity                  |-> Placed(33, 8),
                     priceOptional             |-> Placed(41, 8),
                     tradeTime                 |-> Placed(49, 8),
                     publicationTime           |-> Placed(57, 8),
                     sessionOptional           |-> Placed(65, 1),
                     execPhase                 |-> Placed(66, 1),
                     transparencyIndicator     |-> Placed(67, 1),
                     tradeQualifier            |-> Placed(68, 1),
                     settlementPeriodOptional  |-> Placed(69, 1),
                     settlementFlagOptional    |-> Placed(70, 1),
                     guaranteeFlagOptional     |-> Placed(71, 1),
                     counterpartyReasonType    |-> Placed(72, 1),
                     symbolIndex               |-> Placed(73, 4),
                     emm                       |-> Placed(77, 1),
                     tradeType                 |-> Placed(78, 1),
                     matchedOrdersGroups       |-> LaidMatchedOrdersGroups[1].value,
                     matchedDeclarationsGroups |-> LaidMatchedDeclarationsGroups[1].value ],
         sent  |-> Placed(1, 78) \o LaidMatchedOrdersGroups[1].sent \o LaidMatchedDeclarationsGroups[1].sent ] >>

(* Dc Trade Message writes every byte where the model places it, and reads it from there *)
LayoutDcTradeMessage ==
    \A at \in DOMAIN LaidDcTradeMessage :
        LET laid == LaidDcTradeMessage[at]
            read == DecodeDcTradeMessage(laid.sent)
        IN  /\ EncodeDcTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Short Declaration Fill Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcShortDeclarationFillMessage ==
    << [ value |-> [ msgSeqNum                |-> Placed(1, 4),
                     produceTime              |-> Placed(5, 8),
                     consumeTime              |-> Placed(13, 8),
                     messageSendingTime       |-> Placed(21, 8),
                     bookIn                   |-> Placed(29, 8),
                     bookOutTime              |-> Placed(37, 8),
                     oeginFromMember          |-> Placed(45, 8),
                     oegoutTimeToMe           |-> Placed(53, 8),
                     operationType            |-> Placed(61, 1),
                     declarationEventType     |-> Placed(62, 1),
                     declarationStatus        |-> Placed(63, 1),
                     eventId                  |-> Placed(64, 8),
                     emm                      |-> Placed(72, 1),
                     symbolIndex              |-> Placed(73, 4),
                     declarationId            |-> Placed(77, 8),
                     price                    |-> Placed(85, 8),
                     quantity                 |-> Placed(93, 8),
                     side                     |-> Placed(101, 1),
                     crossOrderIndicator      |-> Placed(102, 1),
                     tradeTime                |-> Placed(103, 8),
                     enteringCounterparty     |-> Placed(111, 8),
                     sessionOptional          |-> Placed(119, 1),
                     tradeType                |-> Placed(120, 1),
                     firmId                   |-> Placed(121, 8),
                     oePartitionId            |-> Placed(129, 2),
                     logicalAccessId          |-> Placed(131, 4),
                     traderId                 |-> Placed(135, 16),
                     investorId               |-> Placed(151, 16),
                     principalCode            |-> Placed(167, 8),
                     clearingFirmIdOptional   |-> Placed(175, 8),
                     clearingAccount          |-> Placed(183, 16),
                     accountType              |-> Placed(199, 1),
                     clientOrderId            |-> Placed(200, 8),
                     freeText                 |-> Placed(208, 18),
                     settlementPeriodOptional |-> Placed(226, 1),
                     settlementFlagOptional   |-> Placed(227, 1),
                     guaranteeFlagOptional    |-> Placed(228, 1) ],
         sent  |-> Placed(1, 228) ] >>

(* Dc Short Declaration Fill Message writes every byte where the model places it, and reads it from there *)
LayoutDcShortDeclarationFillMessage ==
    \A at \in DOMAIN LaidDcShortDeclarationFillMessage :
        LET laid == LaidDcShortDeclarationFillMessage[at]
            read == DecodeDcShortDeclarationFillMessage(laid.sent)
        IN  /\ EncodeDcShortDeclarationFillMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Non Modifiable Short Codes Group laid out: what each field holds, and the bytes the model sends it as *)
LaidNonModifiableShortCodesGroup3 ==
    << [ value |-> [ originalClientIdShortCode         |-> Placed(1, 4),
                     originalExecWFirmShortCode        |-> Placed(5, 4),
                     originalInvestDecisWFirmShortCode |-> Placed(9, 4),
                     originalNonExecBrokerShortCode    |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Non Modifiable Short Codes Group writes every byte where the model places it, and reads it from there *)
LayoutNonModifiableShortCodesGroup3 ==
    \A at \in DOMAIN LaidNonModifiableShortCodesGroup3 :
        LET laid == LaidNonModifiableShortCodesGroup3[at]
            read == DecodeNonModifiableShortCodesGroup3(laid.sent)
        IN  /\ EncodeNonModifiableShortCodesGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Non Modifiable Short Codes Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNonModifiableShortCodesGroups3 ==
    << [ value |-> [ blockLengthShort             |-> Placed(1, 1),
                     nonModifiableShortCodesGroup |-> <<LaidNonModifiableShortCodesGroup3[1].value, LaidNonModifiableShortCodesGroup3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidNonModifiableShortCodesGroup3[1].sent \o LaidNonModifiableShortCodesGroup3[1].sent ] >>

(* Non Modifiable Short Codes Groups writes every byte where the model places it, and reads it from there *)
LayoutNonModifiableShortCodesGroups3 ==
    \A at \in DOMAIN LaidNonModifiableShortCodesGroups3 :
        LET laid == LaidNonModifiableShortCodesGroups3[at]
            read == DecodeNonModifiableShortCodesGroups3(laid.sent)
        IN  /\ EncodeNonModifiableShortCodesGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Non Modifiable Group laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsNonModifiableGroup3 ==
    << [ value |-> [ originalShortCodeType  |-> Placed(1, 1),
                     shortCodeRole          |-> Placed(2, 1),
                     shortCodeRoleQualifier |-> Placed(3, 1) ],
         sent  |-> Placed(1, 3) ] >>

(* Short Codes Details Non Modifiable Group writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsNonModifiableGroup3 ==
    \A at \in DOMAIN LaidShortCodesDetailsNonModifiableGroup3 :
        LET laid == LaidShortCodesDetailsNonModifiableGroup3[at]
            read == DecodeShortCodesDetailsNonModifiableGroup3(laid.sent)
        IN  /\ EncodeShortCodesDetailsNonModifiableGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Codes Details Non Modifiable Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidShortCodesDetailsNonModifiableGroups3 ==
    << [ value |-> [ blockLengthShort                    |-> Placed(1, 1),
                     shortCodesDetailsNonModifiableGroup |-> <<LaidShortCodesDetailsNonModifiableGroup3[1].value, LaidShortCodesDetailsNonModifiableGroup3[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidShortCodesDetailsNonModifiableGroup3[1].sent \o LaidShortCodesDetailsNonModifiableGroup3[1].sent ] >>

(* Short Codes Details Non Modifiable Groups writes every byte where the model places it, and reads it from there *)
LayoutShortCodesDetailsNonModifiableGroups3 ==
    \A at \in DOMAIN LaidShortCodesDetailsNonModifiableGroups3 :
        LET laid == LaidShortCodesDetailsNonModifiableGroups3[at]
            read == DecodeShortCodesDetailsNonModifiableGroups3(laid.sent)
        IN  /\ EncodeShortCodesDetailsNonModifiableGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Optional Fields Group laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqOptionalFieldsGroup ==
    << [ value |-> [ limitMatchingPrice |-> Placed(1, 8),
                     minimumNumberOfLPs |-> Placed(9, 1),
                     expirationDelay    |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Rfq Optional Fields Group writes every byte where the model places it, and reads it from there *)
LayoutRfqOptionalFieldsGroup ==
    \A at \in DOMAIN LaidRfqOptionalFieldsGroup :
        LET laid == LaidRfqOptionalFieldsGroup[at]
            read == DecodeRfqOptionalFieldsGroup(laid.sent)
        IN  /\ EncodeRfqOptionalFieldsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rfq Optional Fields Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidRfqOptionalFieldsGroups ==
    << [ value |-> [ blockLengthShort       |-> Placed(1, 1),
                     rfqOptionalFieldsGroup |-> <<LaidRfqOptionalFieldsGroup[1].value, LaidRfqOptionalFieldsGroup[1].value>> ],
         sent  |-> Placed(1, 1) \o <<2>> \o LaidRfqOptionalFieldsGroup[1].sent \o LaidRfqOptionalFieldsGroup[1].sent ] >>

(* Rfq Optional Fields Groups writes every byte where the model places it, and reads it from there *)
LayoutRfqOptionalFieldsGroups ==
    \A at \in DOMAIN LaidRfqOptionalFieldsGroups :
        LET laid == LaidRfqOptionalFieldsGroups[at]
            read == DecodeRfqOptionalFieldsGroups(laid.sent)
        IN  /\ EncodeRfqOptionalFieldsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Quote Request Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcQuoteRequestMessage ==
    << [ value |-> [ msgSeqNum                            |-> Placed(1, 4),
                     produceTime                          |-> Placed(5, 8),
                     consumeTime                          |-> Placed(13, 8),
                     eventId                              |-> Placed(21, 8),
                     bookIn                               |-> Placed(29, 8),
                     bookOutTime                          |-> Placed(37, 8),
                     clientOrderId                        |-> Placed(45, 8),
                     darkExecutionInstruction             |-> Placed(53, 1),
                     emm                                  |-> Placed(54, 1),
                     endClient                            |-> Placed(55, 11),
                     firmId                               |-> Placed(66, 8),
                     firmIdPublication                    |-> Placed(74, 1),
                     oeSessionId                          |-> Placed(75, 8),
                     oeginFromMember                      |-> Placed(83, 8),
                     oegoutTimeToMe                       |-> Placed(91, 8),
                     orderId                              |-> Placed(99, 8),
                     orderQty                             |-> Placed(107, 8),
                     orderSideOptional                    |-> Placed(115, 1),
                     rfqStatus                            |-> Placed(116, 1),
                     symbolIndex                          |-> Placed(117, 4),
                     minOrderQty                          |-> Placed(121, 8),
                     sequenceTime                         |-> Placed(129, 8),
                     rfqType                              |-> Placed(137, 1),
                     nonModifiableShortCodesGroups        |-> LaidNonModifiableShortCodesGroups3[1].value,
                     shortCodesDetailsNonModifiableGroups |-> LaidShortCodesDetailsNonModifiableGroups3[1].value,
                     rfqOptionalFieldsGroups              |-> LaidRfqOptionalFieldsGroups[1].value ],
         sent  |-> Placed(1, 137) \o LaidNonModifiableShortCodesGroups3[1].sent \o LaidShortCodesDetailsNonModifiableGroups3[1].sent \o LaidRfqOptionalFieldsGroups[1].sent ] >>

(* Dc Quote Request Message writes every byte where the model places it, and reads it from there *)
LayoutDcQuoteRequestMessage ==
    \A at \in DOMAIN LaidDcQuoteRequestMessage :
        LET laid == LaidDcQuoteRequestMessage[at]
            read == DecodeDcQuoteRequestMessage(laid.sent)
        IN  /\ EncodeDcQuoteRequestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dc Clear Book Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDcClearBookMessage ==
    << [ value |-> [ produceTime     |-> Placed(1, 8),
                     consumeTime     |-> Placed(9, 8),
                     sequenceTime    |-> Placed(17, 8),
                     bookInTime      |-> Placed(25, 8),
                     symbolIndex     |-> Placed(33, 4),
                     emm             |-> Placed(37, 1),
                     clearBookOrigin |-> Placed(38, 1) ],
         sent  |-> Placed(1, 38) ] >>

(* Dc Clear Book Message writes every byte where the model places it, and reads it from there *)
LayoutDcClearBookMessage ==
    \A at \in DOMAIN LaidDcClearBookMessage :
        LET laid == LaidDcClearBookMessage[at]
            read == DecodeDcClearBookMessage(laid.sent)
        IN  /\ EncodeDcClearBookMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ blockLength |-> Placed(3, 2),
              schemaId    |-> Placed(7, 2),
              version     |-> Placed(9, 2),
              payload     |-> [tag |-> DcMarketStatusChangeMessageCode, body |-> LaidDcMarketStatusChangeMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<89, 0>> \o Placed(3, 2) \o <<129, 62>> \o Placed(7, 4) \o LaidDcMarketStatusChangeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcPriceUpdateMessageCode, body |-> LaidDcPriceUpdateMessage[1].value]],
         sent  |-> <<77, 0>> \o Placed(3, 2) \o <<131, 62>> \o Placed(7, 4) \o LaidDcPriceUpdateMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LongOrderMessageCode, body |-> LaidLongOrderMessage[1].value]],
         sent  |-> <<121, 3>> \o Placed(3, 2) \o <<134, 62>> \o Placed(7, 4) \o LaidLongOrderMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcShortOrderRejectMessageCode, body |-> LaidDcShortOrderRejectMessage[1].value]],
         sent  |-> <<150, 0>> \o Placed(3, 2) \o <<138, 62>> \o Placed(7, 4) \o LaidDcShortOrderRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcShortTradeCancellationMessageCode, body |-> LaidDcShortTradeCancellationMessage[1].value]],
         sent  |-> <<87, 0>> \o Placed(3, 2) \o <<144, 62>> \o Placed(7, 4) \o LaidDcShortTradeCancellationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcStaticCollarsMessageCode, body |-> LaidDcStaticCollarsMessage[1].value]],
         sent  |-> <<55, 0>> \o Placed(3, 2) \o <<146, 62>> \o Placed(7, 4) \o LaidDcStaticCollarsMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeBustNotificationMessageCode, body |-> LaidTradeBustNotificationMessage[1].value]],
         sent  |-> <<7, 1>> \o Placed(3, 2) \o <<149, 62>> \o Placed(7, 4) \o LaidTradeBustNotificationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcQuoteMessageCode, body |-> LaidDcQuoteMessage[1].value]],
         sent  |-> <<3, 2>> \o Placed(3, 2) \o <<178, 62>> \o Placed(7, 4) \o LaidDcQuoteMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcafqrfeMessageCode, body |-> LaidDcafqrfeMessage[1].value]],
         sent  |-> <<69, 0>> \o Placed(3, 2) \o <<179, 62>> \o Placed(7, 4) \o LaidDcafqrfeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcDeclarationNewMessageCode, body |-> LaidDcDeclarationNewMessage[1].value]],
         sent  |-> <<231, 0>> \o Placed(3, 2) \o <<180, 62>> \o Placed(7, 4) \o LaidDcDeclarationNewMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcShortDeclarationRejectMessageCode, body |-> LaidDcShortDeclarationRejectMessage[1].value]],
         sent  |-> <<112, 0>> \o Placed(3, 2) \o <<181, 62>> \o Placed(7, 4) \o LaidDcShortDeclarationRejectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcShortDeclarationCancelMessageCode, body |-> LaidDcShortDeclarationCancelMessage[1].value]],
         sent  |-> <<117, 0>> \o Placed(3, 2) \o <<182, 62>> \o Placed(7, 4) \o LaidDcShortDeclarationCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcShortTradeDeclarationMessageCode, body |-> LaidDcShortTradeDeclarationMessage[1].value]],
         sent  |-> <<93, 1>> \o Placed(3, 2) \o <<183, 62>> \o Placed(7, 4) \o LaidDcShortTradeDeclarationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcShortTradeDeclarationCancellationMessageCode, body |-> LaidDcShortTradeDeclarationCancellationMessage[1].value]],
         sent  |-> <<71, 0>> \o Placed(3, 2) \o <<184, 62>> \o Placed(7, 4) \o LaidDcShortTradeDeclarationCancellationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcTradeBustDeclarationMessageCode, body |-> LaidDcTradeBustDeclarationMessage[1].value]],
         sent  |-> <<218, 0>> \o Placed(3, 2) \o <<185, 62>> \o Placed(7, 4) \o LaidDcTradeBustDeclarationMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcTradeMessageCode, body |-> LaidDcTradeMessage[1].value]],
         sent  |-> <<108, 2>> \o Placed(3, 2) \o <<186, 62>> \o Placed(7, 4) \o LaidDcTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcShortDeclarationFillMessageCode, body |-> LaidDcShortDeclarationFillMessage[1].value]],
         sent  |-> <<238, 0>> \o Placed(3, 2) \o <<187, 62>> \o Placed(7, 4) \o LaidDcShortDeclarationFillMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcQuoteRequestMessageCode, body |-> LaidDcQuoteRequestMessage[1].value]],
         sent  |-> <<213, 0>> \o Placed(3, 2) \o <<188, 62>> \o Placed(7, 4) \o LaidDcQuoteRequestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> DcClearBookMessageCode, body |-> LaidDcClearBookMessage[1].value]],
         sent  |-> <<48, 0>> \o Placed(3, 2) \o <<189, 62>> \o Placed(7, 4) \o LaidDcClearBookMessage[1].sent ] >>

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

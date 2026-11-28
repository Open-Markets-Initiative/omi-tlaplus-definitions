------------------ MODULE Euronext_Optiq_StreamPro_v6_67 -------------------
(***************************************************************************)
(* Euronext Stream Pro v6.67                                               *)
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
(*                                                                         *)
(* Note: a Compression of any value but 1 says nothing transformed Optiq   *)
(* Message, which is then read as it stands.                               *)
(*                                                                         *)
(* Note: Compression is one bit of Packet Flags, which is read as the      *)
(* number it is: the bit says whether Optiq Message was transformed, so it *)
(* is the choice's own, and the record keeps the rest of the bits. The     *)
(* byte is written from the two together, so every bit of it is stated     *)
(* once.                                                                   *)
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
(* Optiq Message                                                           *)
(***************************************************************************)

OptiqMessageLz4 ==
    [ transformed : SampleBytes ]

EncodeOptiqMessageLz4(message) ==
    message.transformed

DecodeOptiqMessageLz4(bytes) ==
    LET transformed == Ok(bytes, << >>) IN IF ~transformed.ok THEN Fail ELSE
    Ok([ transformed |-> transformed.value ], transformed.rest)

ZeroOptiqMessageLz4 ==
    [ transformed |-> << >> ]

(* Optiq Message at zero, then each field in turn at the values it is checked at *)
CheckedOptiqMessageLz4 ==
    { ZeroOptiqMessageLz4 }
        \cup { [ZeroOptiqMessageLz4 EXCEPT !.transformed = one] : one \in SampleBytes }

(***************************************************************************)
(* Start Of Day Message: 10 bytes                                          *)
(***************************************************************************)

StartOfDayMessage ==
    [ mdSeqNum          : Sample(8),
      sessionTradingDay : Sample(2) ]

EncodeStartOfDayMessage(message) ==
    message.mdSeqNum
        \o message.sessionTradingDay

DecodeStartOfDayMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET sessionTradingDay == ReadBytes(mdSeqNum.rest, 2) IN IF ~sessionTradingDay.ok THEN Fail ELSE
    Ok([ mdSeqNum          |-> mdSeqNum.value,
         sessionTradingDay |-> sessionTradingDay.value ], sessionTradingDay.rest)

ZeroStartOfDayMessage ==
    [ mdSeqNum          |-> [i \in 1 .. 8 |-> 0],
      sessionTradingDay |-> [i \in 1 .. 2 |-> 0] ]

(* Start Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfDayMessage ==
    { ZeroStartOfDayMessage }
        \cup { [ZeroStartOfDayMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.sessionTradingDay = one] : one \in Sample(2) }

(***************************************************************************)
(* End Of Day Message: 10 bytes                                            *)
(***************************************************************************)

EndOfDayMessage ==
    [ mdSeqNum          : Sample(8),
      sessionTradingDay : Sample(2) ]

EncodeEndOfDayMessage(message) ==
    message.mdSeqNum
        \o message.sessionTradingDay

DecodeEndOfDayMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET sessionTradingDay == ReadBytes(mdSeqNum.rest, 2) IN IF ~sessionTradingDay.ok THEN Fail ELSE
    Ok([ mdSeqNum          |-> mdSeqNum.value,
         sessionTradingDay |-> sessionTradingDay.value ], sessionTradingDay.rest)

ZeroEndOfDayMessage ==
    [ mdSeqNum          |-> [i \in 1 .. 8 |-> 0],
      sessionTradingDay |-> [i \in 1 .. 2 |-> 0] ]

(* End Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfDayMessage ==
    { ZeroEndOfDayMessage }
        \cup { [ZeroEndOfDayMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.sessionTradingDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Health Status Message: 16 bytes                                         *)
(***************************************************************************)

HealthStatusMessage ==
    [ mdSeqNum  : Sample(8),
      eventTime : Sample(8) ]

EncodeHealthStatusMessage(message) ==
    message.mdSeqNum
        \o message.eventTime

DecodeHealthStatusMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET eventTime == ReadBytes(mdSeqNum.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ mdSeqNum  |-> mdSeqNum.value,
         eventTime |-> eventTime.value ], eventTime.rest)

ZeroHealthStatusMessage ==
    [ mdSeqNum  |-> [i \in 1 .. 8 |-> 0],
      eventTime |-> [i \in 1 .. 8 |-> 0] ]

(* Health Status Message at zero, then each field in turn at the values it is checked at *)
CheckedHealthStatusMessage ==
    { ZeroHealthStatusMessage }
        \cup { [ZeroHealthStatusMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroHealthStatusMessage EXCEPT !.eventTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Technical Notification Message: 30 bytes                                *)
(***************************************************************************)

TechnicalNotificationMessage ==
    [ mdSeqNumOptional          : Sample(8),
      technicalNotificationType : Sample(1),
      rebroadcastIndicator      : Sample(1),
      retransmissionStartTime   : Sample(8),
      retransmissionEndTime     : Sample(8),
      symbolIndexOptional       : Sample(4) ]

EncodeTechnicalNotificationMessage(message) ==
    message.mdSeqNumOptional
        \o message.technicalNotificationType
        \o message.rebroadcastIndicator
        \o message.retransmissionStartTime
        \o message.retransmissionEndTime
        \o message.symbolIndexOptional

DecodeTechnicalNotificationMessage(bytes) ==
    LET mdSeqNumOptional == ReadBytes(bytes, 8) IN IF ~mdSeqNumOptional.ok THEN Fail ELSE
    LET technicalNotificationType == ReadBytes(mdSeqNumOptional.rest, 1) IN IF ~technicalNotificationType.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(technicalNotificationType.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET retransmissionStartTime == ReadBytes(rebroadcastIndicator.rest, 8) IN IF ~retransmissionStartTime.ok THEN Fail ELSE
    LET retransmissionEndTime == ReadBytes(retransmissionStartTime.rest, 8) IN IF ~retransmissionEndTime.ok THEN Fail ELSE
    LET symbolIndexOptional == ReadBytes(retransmissionEndTime.rest, 4) IN IF ~symbolIndexOptional.ok THEN Fail ELSE
    Ok([ mdSeqNumOptional          |-> mdSeqNumOptional.value,
         technicalNotificationType |-> technicalNotificationType.value,
         rebroadcastIndicator      |-> rebroadcastIndicator.value,
         retransmissionStartTime   |-> retransmissionStartTime.value,
         retransmissionEndTime     |-> retransmissionEndTime.value,
         symbolIndexOptional       |-> symbolIndexOptional.value ], symbolIndexOptional.rest)

ZeroTechnicalNotificationMessage ==
    [ mdSeqNumOptional          |-> [i \in 1 .. 8 |-> 0],
      technicalNotificationType |-> [i \in 1 .. 1 |-> 0],
      rebroadcastIndicator      |-> [i \in 1 .. 1 |-> 0],
      retransmissionStartTime   |-> [i \in 1 .. 8 |-> 0],
      retransmissionEndTime     |-> [i \in 1 .. 8 |-> 0],
      symbolIndexOptional       |-> [i \in 1 .. 4 |-> 0] ]

(* Technical Notification Message at zero, then each field in turn at the values it is checked at *)
CheckedTechnicalNotificationMessage ==
    { ZeroTechnicalNotificationMessage }
        \cup { [ZeroTechnicalNotificationMessage EXCEPT !.mdSeqNumOptional = one] : one \in Sample(8) }
        \cup { [ZeroTechnicalNotificationMessage EXCEPT !.technicalNotificationType = one] : one \in Sample(1) }
        \cup { [ZeroTechnicalNotificationMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTechnicalNotificationMessage EXCEPT !.retransmissionStartTime = one] : one \in Sample(8) }
        \cup { [ZeroTechnicalNotificationMessage EXCEPT !.retransmissionEndTime = one] : one \in Sample(8) }
        \cup { [ZeroTechnicalNotificationMessage EXCEPT !.symbolIndexOptional = one] : one \in Sample(4) }

(***************************************************************************)
(* Market Update Message Updates Group: 23 bytes                           *)
(***************************************************************************)

MarketUpdateMessageUpdatesGroup ==
    [ updateType     : Sample(1),
      symbolIndex    : Sample(4),
      numberOfOrders : Sample(2),
      price          : Sample(8),
      quantity       : Sample(8) ]

EncodeMarketUpdateMessageUpdatesGroup(message) ==
    message.updateType
        \o message.symbolIndex
        \o message.numberOfOrders
        \o message.price
        \o message.quantity

DecodeMarketUpdateMessageUpdatesGroup(bytes) ==
    LET updateType == ReadBytes(bytes, 1) IN IF ~updateType.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(updateType.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(symbolIndex.rest, 2) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET price == ReadBytes(numberOfOrders.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    Ok([ updateType     |-> updateType.value,
         symbolIndex    |-> symbolIndex.value,
         numberOfOrders |-> numberOfOrders.value,
         price          |-> price.value,
         quantity       |-> quantity.value ], quantity.rest)

ZeroMarketUpdateMessageUpdatesGroup ==
    [ updateType     |-> [i \in 1 .. 1 |-> 0],
      symbolIndex    |-> [i \in 1 .. 4 |-> 0],
      numberOfOrders |-> [i \in 1 .. 2 |-> 0],
      price          |-> [i \in 1 .. 8 |-> 0],
      quantity       |-> [i \in 1 .. 8 |-> 0] ]

(* Market Update Message Updates Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketUpdateMessageUpdatesGroup ==
    { ZeroMarketUpdateMessageUpdatesGroup }
        \cup { [ZeroMarketUpdateMessageUpdatesGroup EXCEPT !.updateType = one] : one \in Sample(1) }
        \cup { [ZeroMarketUpdateMessageUpdatesGroup EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroMarketUpdateMessageUpdatesGroup EXCEPT !.numberOfOrders = one] : one \in Sample(2) }
        \cup { [ZeroMarketUpdateMessageUpdatesGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroMarketUpdateMessageUpdatesGroup EXCEPT !.quantity = one] : one \in Sample(8) }

(* A run of Market Update Message Updates Group, written one after another *)
RECURSIVE EncodeMarketUpdateMessageUpdatesGroupList(_)
EncodeMarketUpdateMessageUpdatesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketUpdateMessageUpdatesGroup(Head(messages)) \o EncodeMarketUpdateMessageUpdatesGroupList(Tail(messages))

(* As many Market Update Message Updates Group as the field that counts them says *)
RECURSIVE ReadMarketUpdateMessageUpdatesGroupList(_, _)
ReadMarketUpdateMessageUpdatesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketUpdateMessageUpdatesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketUpdateMessageUpdatesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Update Message Updates Group of each kind, for the lists that carry them *)
OneMarketUpdateMessageUpdatesGroup == { ZeroMarketUpdateMessageUpdatesGroup }

(***************************************************************************)
(* Market Update Message Updates Groups                                    *)
(***************************************************************************)

MarketUpdateMessageUpdatesGroups ==
    [ blockLengthUint8                : Sample(1),
      marketUpdateMessageUpdatesGroup : SampleLists(OneMarketUpdateMessageUpdatesGroup) ]

EncodeMarketUpdateMessageUpdatesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.marketUpdateMessageUpdatesGroup), 1)
        \o EncodeMarketUpdateMessageUpdatesGroupList(message.marketUpdateMessageUpdatesGroup)

DecodeMarketUpdateMessageUpdatesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET marketUpdateMessageUpdatesGroup == ReadMarketUpdateMessageUpdatesGroupList(numInGroup.rest, numInGroup.value) IN IF ~marketUpdateMessageUpdatesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                |-> blockLengthUint8.value,
         marketUpdateMessageUpdatesGroup |-> marketUpdateMessageUpdatesGroup.value ], marketUpdateMessageUpdatesGroup.rest)

ZeroMarketUpdateMessageUpdatesGroups ==
    [ blockLengthUint8                |-> [i \in 1 .. 1 |-> 0],
      marketUpdateMessageUpdatesGroup |-> << >> ]

(* Market Update Message Updates Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketUpdateMessageUpdatesGroups ==
    { ZeroMarketUpdateMessageUpdatesGroups }
        \cup { [ZeroMarketUpdateMessageUpdatesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketUpdateMessageUpdatesGroups EXCEPT !.marketUpdateMessageUpdatesGroup = one] : one \in SampleLists(OneMarketUpdateMessageUpdatesGroup) }

(***************************************************************************)
(* Market Update Message                                                   *)
(***************************************************************************)

MarketUpdateMessage ==
    [ mdSeqNum                         : Sample(8),
      rebroadcastIndicator             : Sample(1),
      emm                              : Sample(1),
      eventTime                        : Sample(8),
      marketUpdateMessageUpdatesGroups : MarketUpdateMessageUpdatesGroups ]

EncodeMarketUpdateMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emm
        \o message.eventTime
        \o EncodeMarketUpdateMessageUpdatesGroups(message.marketUpdateMessageUpdatesGroups)

DecodeMarketUpdateMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emm == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventTime == ReadBytes(emm.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET marketUpdateMessageUpdatesGroups == DecodeMarketUpdateMessageUpdatesGroups(eventTime.rest) IN IF ~marketUpdateMessageUpdatesGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                         |-> mdSeqNum.value,
         rebroadcastIndicator             |-> rebroadcastIndicator.value,
         emm                              |-> emm.value,
         eventTime                        |-> eventTime.value,
         marketUpdateMessageUpdatesGroups |-> marketUpdateMessageUpdatesGroups.value ], marketUpdateMessageUpdatesGroups.rest)

ZeroMarketUpdateMessage ==
    [ mdSeqNum                         |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator             |-> [i \in 1 .. 1 |-> 0],
      emm                              |-> [i \in 1 .. 1 |-> 0],
      eventTime                        |-> [i \in 1 .. 8 |-> 0],
      marketUpdateMessageUpdatesGroups |-> ZeroMarketUpdateMessageUpdatesGroups ]

(* Market Update Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketUpdateMessage ==
    { ZeroMarketUpdateMessage }
        \cup { [ZeroMarketUpdateMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroMarketUpdateMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMarketUpdateMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroMarketUpdateMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketUpdateMessage EXCEPT !.marketUpdateMessageUpdatesGroups = one] : one \in CheckedMarketUpdateMessageUpdatesGroups }

(***************************************************************************)
(* Price Update Message Prices Group: 31 bytes                             *)
(***************************************************************************)

PriceUpdateMessagePricesGroup ==
    [ priceType        : Sample(1),
      symbolIndex      : Sample(4),
      price            : Sample(8),
      quantity         : Sample(8),
      imbalanceQty     : Sample(8),
      imbalanceQtySide : Sample(1),
      priceQualifier   : Sample(1) ]

EncodePriceUpdateMessagePricesGroup(message) ==
    message.priceType
        \o message.symbolIndex
        \o message.price
        \o message.quantity
        \o message.imbalanceQty
        \o message.imbalanceQtySide
        \o message.priceQualifier

DecodePriceUpdateMessagePricesGroup(bytes) ==
    LET priceType == ReadBytes(bytes, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(priceType.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET price == ReadBytes(symbolIndex.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET imbalanceQty == ReadBytes(quantity.rest, 8) IN IF ~imbalanceQty.ok THEN Fail ELSE
    LET imbalanceQtySide == ReadBytes(imbalanceQty.rest, 1) IN IF ~imbalanceQtySide.ok THEN Fail ELSE
    LET priceQualifier == ReadBytes(imbalanceQtySide.rest, 1) IN IF ~priceQualifier.ok THEN Fail ELSE
    Ok([ priceType        |-> priceType.value,
         symbolIndex      |-> symbolIndex.value,
         price            |-> price.value,
         quantity         |-> quantity.value,
         imbalanceQty     |-> imbalanceQty.value,
         imbalanceQtySide |-> imbalanceQtySide.value,
         priceQualifier   |-> priceQualifier.value ], priceQualifier.rest)

ZeroPriceUpdateMessagePricesGroup ==
    [ priceType        |-> [i \in 1 .. 1 |-> 0],
      symbolIndex      |-> [i \in 1 .. 4 |-> 0],
      price            |-> [i \in 1 .. 8 |-> 0],
      quantity         |-> [i \in 1 .. 8 |-> 0],
      imbalanceQty     |-> [i \in 1 .. 8 |-> 0],
      imbalanceQtySide |-> [i \in 1 .. 1 |-> 0],
      priceQualifier   |-> [i \in 1 .. 1 |-> 0] ]

(* Price Update Message Prices Group at zero, then each field in turn at the values it is checked at *)
CheckedPriceUpdateMessagePricesGroup ==
    { ZeroPriceUpdateMessagePricesGroup }
        \cup { [ZeroPriceUpdateMessagePricesGroup EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroPriceUpdateMessagePricesGroup EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroPriceUpdateMessagePricesGroup EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroPriceUpdateMessagePricesGroup EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroPriceUpdateMessagePricesGroup EXCEPT !.imbalanceQty = one] : one \in Sample(8) }
        \cup { [ZeroPriceUpdateMessagePricesGroup EXCEPT !.imbalanceQtySide = one] : one \in Sample(1) }
        \cup { [ZeroPriceUpdateMessagePricesGroup EXCEPT !.priceQualifier = one] : one \in Sample(1) }

(* A run of Price Update Message Prices Group, written one after another *)
RECURSIVE EncodePriceUpdateMessagePricesGroupList(_)
EncodePriceUpdateMessagePricesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePriceUpdateMessagePricesGroup(Head(messages)) \o EncodePriceUpdateMessagePricesGroupList(Tail(messages))

(* As many Price Update Message Prices Group as the field that counts them says *)
RECURSIVE ReadPriceUpdateMessagePricesGroupList(_, _)
ReadPriceUpdateMessagePricesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodePriceUpdateMessagePricesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPriceUpdateMessagePricesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Price Update Message Prices Group of each kind, for the lists that carry them *)
OnePriceUpdateMessagePricesGroup == { ZeroPriceUpdateMessagePricesGroup }

(***************************************************************************)
(* Price Update Message Prices Groups                                      *)
(***************************************************************************)

PriceUpdateMessagePricesGroups ==
    [ blockLengthUint8              : Sample(1),
      priceUpdateMessagePricesGroup : SampleLists(OnePriceUpdateMessagePricesGroup) ]

EncodePriceUpdateMessagePricesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.priceUpdateMessagePricesGroup), 1)
        \o EncodePriceUpdateMessagePricesGroupList(message.priceUpdateMessagePricesGroup)

DecodePriceUpdateMessagePricesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET priceUpdateMessagePricesGroup == ReadPriceUpdateMessagePricesGroupList(numInGroup.rest, numInGroup.value) IN IF ~priceUpdateMessagePricesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8              |-> blockLengthUint8.value,
         priceUpdateMessagePricesGroup |-> priceUpdateMessagePricesGroup.value ], priceUpdateMessagePricesGroup.rest)

ZeroPriceUpdateMessagePricesGroups ==
    [ blockLengthUint8              |-> [i \in 1 .. 1 |-> 0],
      priceUpdateMessagePricesGroup |-> << >> ]

(* Price Update Message Prices Groups at zero, then each field in turn at the values it is checked at *)
CheckedPriceUpdateMessagePricesGroups ==
    { ZeroPriceUpdateMessagePricesGroups }
        \cup { [ZeroPriceUpdateMessagePricesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroPriceUpdateMessagePricesGroups EXCEPT !.priceUpdateMessagePricesGroup = one] : one \in SampleLists(OnePriceUpdateMessagePricesGroup) }

(***************************************************************************)
(* Price Update Message                                                    *)
(***************************************************************************)

PriceUpdateMessage ==
    [ mdSeqNum                       : Sample(8),
      rebroadcastIndicator           : Sample(1),
      emm                            : Sample(1),
      eventTime                      : Sample(8),
      priceUpdateMessagePricesGroups : PriceUpdateMessagePricesGroups ]

EncodePriceUpdateMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emm
        \o message.eventTime
        \o EncodePriceUpdateMessagePricesGroups(message.priceUpdateMessagePricesGroups)

DecodePriceUpdateMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emm == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventTime == ReadBytes(emm.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET priceUpdateMessagePricesGroups == DecodePriceUpdateMessagePricesGroups(eventTime.rest) IN IF ~priceUpdateMessagePricesGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                       |-> mdSeqNum.value,
         rebroadcastIndicator           |-> rebroadcastIndicator.value,
         emm                            |-> emm.value,
         eventTime                      |-> eventTime.value,
         priceUpdateMessagePricesGroups |-> priceUpdateMessagePricesGroups.value ], priceUpdateMessagePricesGroups.rest)

ZeroPriceUpdateMessage ==
    [ mdSeqNum                       |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator           |-> [i \in 1 .. 1 |-> 0],
      emm                            |-> [i \in 1 .. 1 |-> 0],
      eventTime                      |-> [i \in 1 .. 8 |-> 0],
      priceUpdateMessagePricesGroups |-> ZeroPriceUpdateMessagePricesGroups ]

(* Price Update Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceUpdateMessage ==
    { ZeroPriceUpdateMessage }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroPriceUpdateMessage EXCEPT !.priceUpdateMessagePricesGroups = one] : one \in CheckedPriceUpdateMessagePricesGroups }

(***************************************************************************)
(* Full Trade Information Message Commercial Full Trade Info Group: 10     *)
(* bytes                                                                   *)
(***************************************************************************)

FullTradeInformationMessageCommercialFullTradeInfoGroup ==
    [ firmId      : Sample(8),
      accountType : Sample(1),
      orderSide   : Sample(1) ]

EncodeFullTradeInformationMessageCommercialFullTradeInfoGroup(message) ==
    message.firmId
        \o message.accountType
        \o message.orderSide

DecodeFullTradeInformationMessageCommercialFullTradeInfoGroup(bytes) ==
    LET firmId == ReadBytes(bytes, 8) IN IF ~firmId.ok THEN Fail ELSE
    LET accountType == ReadBytes(firmId.rest, 1) IN IF ~accountType.ok THEN Fail ELSE
    LET orderSide == ReadBytes(accountType.rest, 1) IN IF ~orderSide.ok THEN Fail ELSE
    Ok([ firmId      |-> firmId.value,
         accountType |-> accountType.value,
         orderSide   |-> orderSide.value ], orderSide.rest)

ZeroFullTradeInformationMessageCommercialFullTradeInfoGroup ==
    [ firmId      |-> [i \in 1 .. 8 |-> 0],
      accountType |-> [i \in 1 .. 1 |-> 0],
      orderSide   |-> [i \in 1 .. 1 |-> 0] ]

(* Full Trade Information Message Commercial Full Trade Info Group at zero, then each field in turn at the values it is checked at *)
CheckedFullTradeInformationMessageCommercialFullTradeInfoGroup ==
    { ZeroFullTradeInformationMessageCommercialFullTradeInfoGroup }
        \cup { [ZeroFullTradeInformationMessageCommercialFullTradeInfoGroup EXCEPT !.firmId = one] : one \in Sample(8) }
        \cup { [ZeroFullTradeInformationMessageCommercialFullTradeInfoGroup EXCEPT !.accountType = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessageCommercialFullTradeInfoGroup EXCEPT !.orderSide = one] : one \in Sample(1) }

(* A run of Full Trade Information Message Commercial Full Trade Info Group, written one after another *)
RECURSIVE EncodeFullTradeInformationMessageCommercialFullTradeInfoGroupList(_)
EncodeFullTradeInformationMessageCommercialFullTradeInfoGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFullTradeInformationMessageCommercialFullTradeInfoGroup(Head(messages)) \o EncodeFullTradeInformationMessageCommercialFullTradeInfoGroupList(Tail(messages))

(* As many Full Trade Information Message Commercial Full Trade Info Group as the field that counts them says *)
RECURSIVE ReadFullTradeInformationMessageCommercialFullTradeInfoGroupList(_, _)
ReadFullTradeInformationMessageCommercialFullTradeInfoGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFullTradeInformationMessageCommercialFullTradeInfoGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFullTradeInformationMessageCommercialFullTradeInfoGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Full Trade Information Message Commercial Full Trade Info Group of each kind, for the lists that carry them *)
OneFullTradeInformationMessageCommercialFullTradeInfoGroup == { ZeroFullTradeInformationMessageCommercialFullTradeInfoGroup }

(***************************************************************************)
(* Full Trade Information Message Commercial Full Trade Info Groups        *)
(***************************************************************************)

FullTradeInformationMessageCommercialFullTradeInfoGroups ==
    [ blockLengthUint8                                        : Sample(1),
      fullTradeInformationMessageCommercialFullTradeInfoGroup : SampleLists(OneFullTradeInformationMessageCommercialFullTradeInfoGroup) ]

EncodeFullTradeInformationMessageCommercialFullTradeInfoGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.fullTradeInformationMessageCommercialFullTradeInfoGroup), 1)
        \o EncodeFullTradeInformationMessageCommercialFullTradeInfoGroupList(message.fullTradeInformationMessageCommercialFullTradeInfoGroup)

DecodeFullTradeInformationMessageCommercialFullTradeInfoGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET fullTradeInformationMessageCommercialFullTradeInfoGroup == ReadFullTradeInformationMessageCommercialFullTradeInfoGroupList(numInGroup.rest, numInGroup.value) IN IF ~fullTradeInformationMessageCommercialFullTradeInfoGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                        |-> blockLengthUint8.value,
         fullTradeInformationMessageCommercialFullTradeInfoGroup |-> fullTradeInformationMessageCommercialFullTradeInfoGroup.value ], fullTradeInformationMessageCommercialFullTradeInfoGroup.rest)

ZeroFullTradeInformationMessageCommercialFullTradeInfoGroups ==
    [ blockLengthUint8                                        |-> [i \in 1 .. 1 |-> 0],
      fullTradeInformationMessageCommercialFullTradeInfoGroup |-> << >> ]

(* Full Trade Information Message Commercial Full Trade Info Groups at zero, then each field in turn at the values it is checked at *)
CheckedFullTradeInformationMessageCommercialFullTradeInfoGroups ==
    { ZeroFullTradeInformationMessageCommercialFullTradeInfoGroups }
        \cup { [ZeroFullTradeInformationMessageCommercialFullTradeInfoGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessageCommercialFullTradeInfoGroups EXCEPT !.fullTradeInformationMessageCommercialFullTradeInfoGroup = one] : one \in SampleLists(OneFullTradeInformationMessageCommercialFullTradeInfoGroup) }

(***************************************************************************)
(* Full Trade Information Message                                          *)
(***************************************************************************)

FullTradeInformationMessage ==
    [ mdSeqNum                                                 : Sample(8),
      rebroadcastIndicator                                     : Sample(1),
      emm                                                      : Sample(1),
      eventTime                                                : Sample(8),
      symbolIndexOptional                                      : Sample(4),
      tradingDateTime                                          : Sample(27),
      publicationDateTime                                      : Sample(27),
      tradeType                                                : Sample(1),
      mifidInstrumentIdType                                    : Sample(4),
      mifidInstrumentId                                        : Sample(12),
      mifidExecutionId                                         : Sample(52),
      mifidPrice                                               : Sample(20),
      mifidQuantity                                            : Sample(20),
      mifidPriceNotation                                       : Sample(4),
      mifidCurrency                                            : Sample(3),
      miFidQtyinMsrmtUnitNotation                              : Sample(25),
      mifidQuantityMeasurementUnit                             : Sample(20),
      miFidNotionalAmount                                      : Sample(20),
      notionalCurrency                                         : Sample(3),
      miFidClearingFlag                                        : Sample(5),
      mmtMarketMechanism                                       : Sample(1),
      mmtTradingMode                                           : Sample(1),
      mmtTransactionCategory                                   : Sample(4),
      mmtNegotiationIndicator                                  : Sample(4),
      mmtAgencyCrossTradeIndicator                             : Sample(4),
      mmtModificationIndicator                                 : Sample(4),
      mmtBenchmarkIndicator                                    : Sample(4),
      mmtSpecialDividendIndicator                              : Sample(4),
      mmtOffBookAutomatedIndicator                             : Sample(1),
      mmtContributiontoPrice                                   : Sample(4),
      mmtAlgorithmicIndicator                                  : Sample(4),
      mmtPublicationMode                                       : Sample(4),
      mmtPostTradeDeferral                                     : Sample(4),
      mmtDuplicativeIndicator                                  : Sample(4),
      tradeQualifier                                           : Sample(1),
      transactionType                                          : Sample(1),
      effectiveDateIndicator                                   : Sample(1),
      blockTradeCode                                           : Sample(1),
      tradeReference                                           : Sample(30),
      originalReportTimestamp                                  : Sample(8),
      transparencyIndicator                                    : Sample(1),
      currencyCoefficient                                      : Sample(4),
      priceMultiplier                                          : Sample(4),
      priceMultiplierDecimals                                  : Sample(1),
      venue                                                    : Sample(11),
      startTimeVwap                                            : Sample(4),
      endTimeVwap                                              : Sample(4),
      miFidEmissionAllowanceType                               : Sample(4),
      marketOfReferenceMic                                     : Sample(4),
      evaluatedPrice                                           : Sample(8),
      messagePriceNotation                                     : Sample(1),
      settlementDate                                           : Sample(2),
      repoSettlementDate                                       : Sample(2),
      tradeUniqueIdentifier                                    : Sample(16),
      missingPrice                                             : Sample(4),
      mmtPreTradeTransparencyWaiverRelatedtoSizeandScale       : Sample(4),
      mmtPortfolioTransactionIndicator                         : Sample(4),
      mmtContingentTransactionIndicator                        : Sample(4),
      mmtPublicationModeIlliquid                               : Sample(4),
      mmtPublicationModeSizeSpecific                           : Sample(4),
      venueofPublication                                       : Sample(4),
      postTradeDeferralFlags                                   : Sample(4),
      fullTradeInformationMessageCommercialFullTradeInfoGroups : FullTradeInformationMessageCommercialFullTradeInfoGroups ]

EncodeFullTradeInformationMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emm
        \o message.eventTime
        \o message.symbolIndexOptional
        \o message.tradingDateTime
        \o message.publicationDateTime
        \o message.tradeType
        \o message.mifidInstrumentIdType
        \o message.mifidInstrumentId
        \o message.mifidExecutionId
        \o message.mifidPrice
        \o message.mifidQuantity
        \o message.mifidPriceNotation
        \o message.mifidCurrency
        \o message.miFidQtyinMsrmtUnitNotation
        \o message.mifidQuantityMeasurementUnit
        \o message.miFidNotionalAmount
        \o message.notionalCurrency
        \o message.miFidClearingFlag
        \o message.mmtMarketMechanism
        \o message.mmtTradingMode
        \o message.mmtTransactionCategory
        \o message.mmtNegotiationIndicator
        \o message.mmtAgencyCrossTradeIndicator
        \o message.mmtModificationIndicator
        \o message.mmtBenchmarkIndicator
        \o message.mmtSpecialDividendIndicator
        \o message.mmtOffBookAutomatedIndicator
        \o message.mmtContributiontoPrice
        \o message.mmtAlgorithmicIndicator
        \o message.mmtPublicationMode
        \o message.mmtPostTradeDeferral
        \o message.mmtDuplicativeIndicator
        \o message.tradeQualifier
        \o message.transactionType
        \o message.effectiveDateIndicator
        \o message.blockTradeCode
        \o message.tradeReference
        \o message.originalReportTimestamp
        \o message.transparencyIndicator
        \o message.currencyCoefficient
        \o message.priceMultiplier
        \o message.priceMultiplierDecimals
        \o message.venue
        \o message.startTimeVwap
        \o message.endTimeVwap
        \o message.miFidEmissionAllowanceType
        \o message.marketOfReferenceMic
        \o message.evaluatedPrice
        \o message.messagePriceNotation
        \o message.settlementDate
        \o message.repoSettlementDate
        \o message.tradeUniqueIdentifier
        \o message.missingPrice
        \o message.mmtPreTradeTransparencyWaiverRelatedtoSizeandScale
        \o message.mmtPortfolioTransactionIndicator
        \o message.mmtContingentTransactionIndicator
        \o message.mmtPublicationModeIlliquid
        \o message.mmtPublicationModeSizeSpecific
        \o message.venueofPublication
        \o message.postTradeDeferralFlags
        \o EncodeFullTradeInformationMessageCommercialFullTradeInfoGroups(message.fullTradeInformationMessageCommercialFullTradeInfoGroups)

DecodeFullTradeInformationMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emm == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventTime == ReadBytes(emm.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET symbolIndexOptional == ReadBytes(eventTime.rest, 4) IN IF ~symbolIndexOptional.ok THEN Fail ELSE
    LET tradingDateTime == ReadBytes(symbolIndexOptional.rest, 27) IN IF ~tradingDateTime.ok THEN Fail ELSE
    LET publicationDateTime == ReadBytes(tradingDateTime.rest, 27) IN IF ~publicationDateTime.ok THEN Fail ELSE
    LET tradeType == ReadBytes(publicationDateTime.rest, 1) IN IF ~tradeType.ok THEN Fail ELSE
    LET mifidInstrumentIdType == ReadBytes(tradeType.rest, 4) IN IF ~mifidInstrumentIdType.ok THEN Fail ELSE
    LET mifidInstrumentId == ReadBytes(mifidInstrumentIdType.rest, 12) IN IF ~mifidInstrumentId.ok THEN Fail ELSE
    LET mifidExecutionId == ReadBytes(mifidInstrumentId.rest, 52) IN IF ~mifidExecutionId.ok THEN Fail ELSE
    LET mifidPrice == ReadBytes(mifidExecutionId.rest, 20) IN IF ~mifidPrice.ok THEN Fail ELSE
    LET mifidQuantity == ReadBytes(mifidPrice.rest, 20) IN IF ~mifidQuantity.ok THEN Fail ELSE
    LET mifidPriceNotation == ReadBytes(mifidQuantity.rest, 4) IN IF ~mifidPriceNotation.ok THEN Fail ELSE
    LET mifidCurrency == ReadBytes(mifidPriceNotation.rest, 3) IN IF ~mifidCurrency.ok THEN Fail ELSE
    LET miFidQtyinMsrmtUnitNotation == ReadBytes(mifidCurrency.rest, 25) IN IF ~miFidQtyinMsrmtUnitNotation.ok THEN Fail ELSE
    LET mifidQuantityMeasurementUnit == ReadBytes(miFidQtyinMsrmtUnitNotation.rest, 20) IN IF ~mifidQuantityMeasurementUnit.ok THEN Fail ELSE
    LET miFidNotionalAmount == ReadBytes(mifidQuantityMeasurementUnit.rest, 20) IN IF ~miFidNotionalAmount.ok THEN Fail ELSE
    LET notionalCurrency == ReadBytes(miFidNotionalAmount.rest, 3) IN IF ~notionalCurrency.ok THEN Fail ELSE
    LET miFidClearingFlag == ReadBytes(notionalCurrency.rest, 5) IN IF ~miFidClearingFlag.ok THEN Fail ELSE
    LET mmtMarketMechanism == ReadBytes(miFidClearingFlag.rest, 1) IN IF ~mmtMarketMechanism.ok THEN Fail ELSE
    LET mmtTradingMode == ReadBytes(mmtMarketMechanism.rest, 1) IN IF ~mmtTradingMode.ok THEN Fail ELSE
    LET mmtTransactionCategory == ReadBytes(mmtTradingMode.rest, 4) IN IF ~mmtTransactionCategory.ok THEN Fail ELSE
    LET mmtNegotiationIndicator == ReadBytes(mmtTransactionCategory.rest, 4) IN IF ~mmtNegotiationIndicator.ok THEN Fail ELSE
    LET mmtAgencyCrossTradeIndicator == ReadBytes(mmtNegotiationIndicator.rest, 4) IN IF ~mmtAgencyCrossTradeIndicator.ok THEN Fail ELSE
    LET mmtModificationIndicator == ReadBytes(mmtAgencyCrossTradeIndicator.rest, 4) IN IF ~mmtModificationIndicator.ok THEN Fail ELSE
    LET mmtBenchmarkIndicator == ReadBytes(mmtModificationIndicator.rest, 4) IN IF ~mmtBenchmarkIndicator.ok THEN Fail ELSE
    LET mmtSpecialDividendIndicator == ReadBytes(mmtBenchmarkIndicator.rest, 4) IN IF ~mmtSpecialDividendIndicator.ok THEN Fail ELSE
    LET mmtOffBookAutomatedIndicator == ReadBytes(mmtSpecialDividendIndicator.rest, 1) IN IF ~mmtOffBookAutomatedIndicator.ok THEN Fail ELSE
    LET mmtContributiontoPrice == ReadBytes(mmtOffBookAutomatedIndicator.rest, 4) IN IF ~mmtContributiontoPrice.ok THEN Fail ELSE
    LET mmtAlgorithmicIndicator == ReadBytes(mmtContributiontoPrice.rest, 4) IN IF ~mmtAlgorithmicIndicator.ok THEN Fail ELSE
    LET mmtPublicationMode == ReadBytes(mmtAlgorithmicIndicator.rest, 4) IN IF ~mmtPublicationMode.ok THEN Fail ELSE
    LET mmtPostTradeDeferral == ReadBytes(mmtPublicationMode.rest, 4) IN IF ~mmtPostTradeDeferral.ok THEN Fail ELSE
    LET mmtDuplicativeIndicator == ReadBytes(mmtPostTradeDeferral.rest, 4) IN IF ~mmtDuplicativeIndicator.ok THEN Fail ELSE
    LET tradeQualifier == ReadBytes(mmtDuplicativeIndicator.rest, 1) IN IF ~tradeQualifier.ok THEN Fail ELSE
    LET transactionType == ReadBytes(tradeQualifier.rest, 1) IN IF ~transactionType.ok THEN Fail ELSE
    LET effectiveDateIndicator == ReadBytes(transactionType.rest, 1) IN IF ~effectiveDateIndicator.ok THEN Fail ELSE
    LET blockTradeCode == ReadBytes(effectiveDateIndicator.rest, 1) IN IF ~blockTradeCode.ok THEN Fail ELSE
    LET tradeReference == ReadBytes(blockTradeCode.rest, 30) IN IF ~tradeReference.ok THEN Fail ELSE
    LET originalReportTimestamp == ReadBytes(tradeReference.rest, 8) IN IF ~originalReportTimestamp.ok THEN Fail ELSE
    LET transparencyIndicator == ReadBytes(originalReportTimestamp.rest, 1) IN IF ~transparencyIndicator.ok THEN Fail ELSE
    LET currencyCoefficient == ReadBytes(transparencyIndicator.rest, 4) IN IF ~currencyCoefficient.ok THEN Fail ELSE
    LET priceMultiplier == ReadBytes(currencyCoefficient.rest, 4) IN IF ~priceMultiplier.ok THEN Fail ELSE
    LET priceMultiplierDecimals == ReadBytes(priceMultiplier.rest, 1) IN IF ~priceMultiplierDecimals.ok THEN Fail ELSE
    LET venue == ReadBytes(priceMultiplierDecimals.rest, 11) IN IF ~venue.ok THEN Fail ELSE
    LET startTimeVwap == ReadBytes(venue.rest, 4) IN IF ~startTimeVwap.ok THEN Fail ELSE
    LET endTimeVwap == ReadBytes(startTimeVwap.rest, 4) IN IF ~endTimeVwap.ok THEN Fail ELSE
    LET miFidEmissionAllowanceType == ReadBytes(endTimeVwap.rest, 4) IN IF ~miFidEmissionAllowanceType.ok THEN Fail ELSE
    LET marketOfReferenceMic == ReadBytes(miFidEmissionAllowanceType.rest, 4) IN IF ~marketOfReferenceMic.ok THEN Fail ELSE
    LET evaluatedPrice == ReadBytes(marketOfReferenceMic.rest, 8) IN IF ~evaluatedPrice.ok THEN Fail ELSE
    LET messagePriceNotation == ReadBytes(evaluatedPrice.rest, 1) IN IF ~messagePriceNotation.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(messagePriceNotation.rest, 2) IN IF ~settlementDate.ok THEN Fail ELSE
    LET repoSettlementDate == ReadBytes(settlementDate.rest, 2) IN IF ~repoSettlementDate.ok THEN Fail ELSE
    LET tradeUniqueIdentifier == ReadBytes(repoSettlementDate.rest, 16) IN IF ~tradeUniqueIdentifier.ok THEN Fail ELSE
    LET missingPrice == ReadBytes(tradeUniqueIdentifier.rest, 4) IN IF ~missingPrice.ok THEN Fail ELSE
    LET mmtPreTradeTransparencyWaiverRelatedtoSizeandScale == ReadBytes(missingPrice.rest, 4) IN IF ~mmtPreTradeTransparencyWaiverRelatedtoSizeandScale.ok THEN Fail ELSE
    LET mmtPortfolioTransactionIndicator == ReadBytes(mmtPreTradeTransparencyWaiverRelatedtoSizeandScale.rest, 4) IN IF ~mmtPortfolioTransactionIndicator.ok THEN Fail ELSE
    LET mmtContingentTransactionIndicator == ReadBytes(mmtPortfolioTransactionIndicator.rest, 4) IN IF ~mmtContingentTransactionIndicator.ok THEN Fail ELSE
    LET mmtPublicationModeIlliquid == ReadBytes(mmtContingentTransactionIndicator.rest, 4) IN IF ~mmtPublicationModeIlliquid.ok THEN Fail ELSE
    LET mmtPublicationModeSizeSpecific == ReadBytes(mmtPublicationModeIlliquid.rest, 4) IN IF ~mmtPublicationModeSizeSpecific.ok THEN Fail ELSE
    LET venueofPublication == ReadBytes(mmtPublicationModeSizeSpecific.rest, 4) IN IF ~venueofPublication.ok THEN Fail ELSE
    LET postTradeDeferralFlags == ReadBytes(venueofPublication.rest, 4) IN IF ~postTradeDeferralFlags.ok THEN Fail ELSE
    LET fullTradeInformationMessageCommercialFullTradeInfoGroups == DecodeFullTradeInformationMessageCommercialFullTradeInfoGroups(postTradeDeferralFlags.rest) IN IF ~fullTradeInformationMessageCommercialFullTradeInfoGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                                                 |-> mdSeqNum.value,
         rebroadcastIndicator                                     |-> rebroadcastIndicator.value,
         emm                                                      |-> emm.value,
         eventTime                                                |-> eventTime.value,
         symbolIndexOptional                                      |-> symbolIndexOptional.value,
         tradingDateTime                                          |-> tradingDateTime.value,
         publicationDateTime                                      |-> publicationDateTime.value,
         tradeType                                                |-> tradeType.value,
         mifidInstrumentIdType                                    |-> mifidInstrumentIdType.value,
         mifidInstrumentId                                        |-> mifidInstrumentId.value,
         mifidExecutionId                                         |-> mifidExecutionId.value,
         mifidPrice                                               |-> mifidPrice.value,
         mifidQuantity                                            |-> mifidQuantity.value,
         mifidPriceNotation                                       |-> mifidPriceNotation.value,
         mifidCurrency                                            |-> mifidCurrency.value,
         miFidQtyinMsrmtUnitNotation                              |-> miFidQtyinMsrmtUnitNotation.value,
         mifidQuantityMeasurementUnit                             |-> mifidQuantityMeasurementUnit.value,
         miFidNotionalAmount                                      |-> miFidNotionalAmount.value,
         notionalCurrency                                         |-> notionalCurrency.value,
         miFidClearingFlag                                        |-> miFidClearingFlag.value,
         mmtMarketMechanism                                       |-> mmtMarketMechanism.value,
         mmtTradingMode                                           |-> mmtTradingMode.value,
         mmtTransactionCategory                                   |-> mmtTransactionCategory.value,
         mmtNegotiationIndicator                                  |-> mmtNegotiationIndicator.value,
         mmtAgencyCrossTradeIndicator                             |-> mmtAgencyCrossTradeIndicator.value,
         mmtModificationIndicator                                 |-> mmtModificationIndicator.value,
         mmtBenchmarkIndicator                                    |-> mmtBenchmarkIndicator.value,
         mmtSpecialDividendIndicator                              |-> mmtSpecialDividendIndicator.value,
         mmtOffBookAutomatedIndicator                             |-> mmtOffBookAutomatedIndicator.value,
         mmtContributiontoPrice                                   |-> mmtContributiontoPrice.value,
         mmtAlgorithmicIndicator                                  |-> mmtAlgorithmicIndicator.value,
         mmtPublicationMode                                       |-> mmtPublicationMode.value,
         mmtPostTradeDeferral                                     |-> mmtPostTradeDeferral.value,
         mmtDuplicativeIndicator                                  |-> mmtDuplicativeIndicator.value,
         tradeQualifier                                           |-> tradeQualifier.value,
         transactionType                                          |-> transactionType.value,
         effectiveDateIndicator                                   |-> effectiveDateIndicator.value,
         blockTradeCode                                           |-> blockTradeCode.value,
         tradeReference                                           |-> tradeReference.value,
         originalReportTimestamp                                  |-> originalReportTimestamp.value,
         transparencyIndicator                                    |-> transparencyIndicator.value,
         currencyCoefficient                                      |-> currencyCoefficient.value,
         priceMultiplier                                          |-> priceMultiplier.value,
         priceMultiplierDecimals                                  |-> priceMultiplierDecimals.value,
         venue                                                    |-> venue.value,
         startTimeVwap                                            |-> startTimeVwap.value,
         endTimeVwap                                              |-> endTimeVwap.value,
         miFidEmissionAllowanceType                               |-> miFidEmissionAllowanceType.value,
         marketOfReferenceMic                                     |-> marketOfReferenceMic.value,
         evaluatedPrice                                           |-> evaluatedPrice.value,
         messagePriceNotation                                     |-> messagePriceNotation.value,
         settlementDate                                           |-> settlementDate.value,
         repoSettlementDate                                       |-> repoSettlementDate.value,
         tradeUniqueIdentifier                                    |-> tradeUniqueIdentifier.value,
         missingPrice                                             |-> missingPrice.value,
         mmtPreTradeTransparencyWaiverRelatedtoSizeandScale       |-> mmtPreTradeTransparencyWaiverRelatedtoSizeandScale.value,
         mmtPortfolioTransactionIndicator                         |-> mmtPortfolioTransactionIndicator.value,
         mmtContingentTransactionIndicator                        |-> mmtContingentTransactionIndicator.value,
         mmtPublicationModeIlliquid                               |-> mmtPublicationModeIlliquid.value,
         mmtPublicationModeSizeSpecific                           |-> mmtPublicationModeSizeSpecific.value,
         venueofPublication                                       |-> venueofPublication.value,
         postTradeDeferralFlags                                   |-> postTradeDeferralFlags.value,
         fullTradeInformationMessageCommercialFullTradeInfoGroups |-> fullTradeInformationMessageCommercialFullTradeInfoGroups.value ], fullTradeInformationMessageCommercialFullTradeInfoGroups.rest)

ZeroFullTradeInformationMessage ==
    [ mdSeqNum                                                 |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator                                     |-> [i \in 1 .. 1 |-> 0],
      emm                                                      |-> [i \in 1 .. 1 |-> 0],
      eventTime                                                |-> [i \in 1 .. 8 |-> 0],
      symbolIndexOptional                                      |-> [i \in 1 .. 4 |-> 0],
      tradingDateTime                                          |-> [i \in 1 .. 27 |-> 0],
      publicationDateTime                                      |-> [i \in 1 .. 27 |-> 0],
      tradeType                                                |-> [i \in 1 .. 1 |-> 0],
      mifidInstrumentIdType                                    |-> [i \in 1 .. 4 |-> 0],
      mifidInstrumentId                                        |-> [i \in 1 .. 12 |-> 0],
      mifidExecutionId                                         |-> [i \in 1 .. 52 |-> 0],
      mifidPrice                                               |-> [i \in 1 .. 20 |-> 0],
      mifidQuantity                                            |-> [i \in 1 .. 20 |-> 0],
      mifidPriceNotation                                       |-> [i \in 1 .. 4 |-> 0],
      mifidCurrency                                            |-> [i \in 1 .. 3 |-> 0],
      miFidQtyinMsrmtUnitNotation                              |-> [i \in 1 .. 25 |-> 0],
      mifidQuantityMeasurementUnit                             |-> [i \in 1 .. 20 |-> 0],
      miFidNotionalAmount                                      |-> [i \in 1 .. 20 |-> 0],
      notionalCurrency                                         |-> [i \in 1 .. 3 |-> 0],
      miFidClearingFlag                                        |-> [i \in 1 .. 5 |-> 0],
      mmtMarketMechanism                                       |-> [i \in 1 .. 1 |-> 0],
      mmtTradingMode                                           |-> [i \in 1 .. 1 |-> 0],
      mmtTransactionCategory                                   |-> [i \in 1 .. 4 |-> 0],
      mmtNegotiationIndicator                                  |-> [i \in 1 .. 4 |-> 0],
      mmtAgencyCrossTradeIndicator                             |-> [i \in 1 .. 4 |-> 0],
      mmtModificationIndicator                                 |-> [i \in 1 .. 4 |-> 0],
      mmtBenchmarkIndicator                                    |-> [i \in 1 .. 4 |-> 0],
      mmtSpecialDividendIndicator                              |-> [i \in 1 .. 4 |-> 0],
      mmtOffBookAutomatedIndicator                             |-> [i \in 1 .. 1 |-> 0],
      mmtContributiontoPrice                                   |-> [i \in 1 .. 4 |-> 0],
      mmtAlgorithmicIndicator                                  |-> [i \in 1 .. 4 |-> 0],
      mmtPublicationMode                                       |-> [i \in 1 .. 4 |-> 0],
      mmtPostTradeDeferral                                     |-> [i \in 1 .. 4 |-> 0],
      mmtDuplicativeIndicator                                  |-> [i \in 1 .. 4 |-> 0],
      tradeQualifier                                           |-> [i \in 1 .. 1 |-> 0],
      transactionType                                          |-> [i \in 1 .. 1 |-> 0],
      effectiveDateIndicator                                   |-> [i \in 1 .. 1 |-> 0],
      blockTradeCode                                           |-> [i \in 1 .. 1 |-> 0],
      tradeReference                                           |-> [i \in 1 .. 30 |-> 0],
      originalReportTimestamp                                  |-> [i \in 1 .. 8 |-> 0],
      transparencyIndicator                                    |-> [i \in 1 .. 1 |-> 0],
      currencyCoefficient                                      |-> [i \in 1 .. 4 |-> 0],
      priceMultiplier                                          |-> [i \in 1 .. 4 |-> 0],
      priceMultiplierDecimals                                  |-> [i \in 1 .. 1 |-> 0],
      venue                                                    |-> [i \in 1 .. 11 |-> 0],
      startTimeVwap                                            |-> [i \in 1 .. 4 |-> 0],
      endTimeVwap                                              |-> [i \in 1 .. 4 |-> 0],
      miFidEmissionAllowanceType                               |-> [i \in 1 .. 4 |-> 0],
      marketOfReferenceMic                                     |-> [i \in 1 .. 4 |-> 0],
      evaluatedPrice                                           |-> [i \in 1 .. 8 |-> 0],
      messagePriceNotation                                     |-> [i \in 1 .. 1 |-> 0],
      settlementDate                                           |-> [i \in 1 .. 2 |-> 0],
      repoSettlementDate                                       |-> [i \in 1 .. 2 |-> 0],
      tradeUniqueIdentifier                                    |-> [i \in 1 .. 16 |-> 0],
      missingPrice                                             |-> [i \in 1 .. 4 |-> 0],
      mmtPreTradeTransparencyWaiverRelatedtoSizeandScale       |-> [i \in 1 .. 4 |-> 0],
      mmtPortfolioTransactionIndicator                         |-> [i \in 1 .. 4 |-> 0],
      mmtContingentTransactionIndicator                        |-> [i \in 1 .. 4 |-> 0],
      mmtPublicationModeIlliquid                               |-> [i \in 1 .. 4 |-> 0],
      mmtPublicationModeSizeSpecific                           |-> [i \in 1 .. 4 |-> 0],
      venueofPublication                                       |-> [i \in 1 .. 4 |-> 0],
      postTradeDeferralFlags                                   |-> [i \in 1 .. 4 |-> 0],
      fullTradeInformationMessageCommercialFullTradeInfoGroups |-> ZeroFullTradeInformationMessageCommercialFullTradeInfoGroups ]

(* Full Trade Information Message at zero, then each field in turn at the values it is checked at *)
CheckedFullTradeInformationMessage ==
    { ZeroFullTradeInformationMessage }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.symbolIndexOptional = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.tradingDateTime = one] : one \in Sample(27) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.publicationDateTime = one] : one \in Sample(27) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.tradeType = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mifidInstrumentIdType = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mifidInstrumentId = one] : one \in Sample(12) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mifidExecutionId = one] : one \in Sample(52) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mifidPrice = one] : one \in Sample(20) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mifidQuantity = one] : one \in Sample(20) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mifidPriceNotation = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mifidCurrency = one] : one \in Sample(3) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.miFidQtyinMsrmtUnitNotation = one] : one \in Sample(25) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mifidQuantityMeasurementUnit = one] : one \in Sample(20) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.miFidNotionalAmount = one] : one \in Sample(20) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.notionalCurrency = one] : one \in Sample(3) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.miFidClearingFlag = one] : one \in Sample(5) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtMarketMechanism = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtTradingMode = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtTransactionCategory = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtNegotiationIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtAgencyCrossTradeIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtModificationIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtBenchmarkIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtSpecialDividendIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtOffBookAutomatedIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtContributiontoPrice = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtAlgorithmicIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtPublicationMode = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtPostTradeDeferral = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtDuplicativeIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.tradeQualifier = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.transactionType = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.effectiveDateIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.blockTradeCode = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.tradeReference = one] : one \in Sample(30) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.originalReportTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.transparencyIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.currencyCoefficient = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.priceMultiplier = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.priceMultiplierDecimals = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.venue = one] : one \in Sample(11) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.startTimeVwap = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.endTimeVwap = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.miFidEmissionAllowanceType = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.marketOfReferenceMic = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.evaluatedPrice = one] : one \in Sample(8) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.messagePriceNotation = one] : one \in Sample(1) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.settlementDate = one] : one \in Sample(2) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.repoSettlementDate = one] : one \in Sample(2) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.tradeUniqueIdentifier = one] : one \in Sample(16) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.missingPrice = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtPreTradeTransparencyWaiverRelatedtoSizeandScale = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtPortfolioTransactionIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtContingentTransactionIndicator = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtPublicationModeIlliquid = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.mmtPublicationModeSizeSpecific = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.venueofPublication = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.postTradeDeferralFlags = one] : one \in Sample(4) }
        \cup { [ZeroFullTradeInformationMessage EXCEPT !.fullTradeInformationMessageCommercialFullTradeInfoGroups = one] : one \in CheckedFullTradeInformationMessageCommercialFullTradeInfoGroups }

(***************************************************************************)
(* Market Status Change Message Market States Group: 33 bytes              *)
(***************************************************************************)

MarketStatusChangeMessageMarketStatesGroup ==
    [ changeType            : Sample(1),
      symbolIndex           : Sample(4),
      eventTime             : Sample(8),
      bookState             : Sample(1),
      statusReason          : Sample(1),
      phaseQualifier        : Sample(2),
      tradingPeriodOptional : Sample(1),
      tradingSide           : Sample(1),
      priceLimits           : Sample(1),
      quoteSpreadMultiplier : Sample(1),
      orderEntryQualifier   : Sample(1),
      session               : Sample(1),
      scheduledEvent        : Sample(1),
      scheduledEventTime    : Sample(8),
      instrumentState       : Sample(1) ]

EncodeMarketStatusChangeMessageMarketStatesGroup(message) ==
    message.changeType
        \o message.symbolIndex
        \o message.eventTime
        \o message.bookState
        \o message.statusReason
        \o message.phaseQualifier
        \o message.tradingPeriodOptional
        \o message.tradingSide
        \o message.priceLimits
        \o message.quoteSpreadMultiplier
        \o message.orderEntryQualifier
        \o message.session
        \o message.scheduledEvent
        \o message.scheduledEventTime
        \o message.instrumentState

DecodeMarketStatusChangeMessageMarketStatesGroup(bytes) ==
    LET changeType == ReadBytes(bytes, 1) IN IF ~changeType.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(changeType.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET eventTime == ReadBytes(symbolIndex.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET bookState == ReadBytes(eventTime.rest, 1) IN IF ~bookState.ok THEN Fail ELSE
    LET statusReason == ReadBytes(bookState.rest, 1) IN IF ~statusReason.ok THEN Fail ELSE
    LET phaseQualifier == ReadBytes(statusReason.rest, 2) IN IF ~phaseQualifier.ok THEN Fail ELSE
    LET tradingPeriodOptional == ReadBytes(phaseQualifier.rest, 1) IN IF ~tradingPeriodOptional.ok THEN Fail ELSE
    LET tradingSide == ReadBytes(tradingPeriodOptional.rest, 1) IN IF ~tradingSide.ok THEN Fail ELSE
    LET priceLimits == ReadBytes(tradingSide.rest, 1) IN IF ~priceLimits.ok THEN Fail ELSE
    LET quoteSpreadMultiplier == ReadBytes(priceLimits.rest, 1) IN IF ~quoteSpreadMultiplier.ok THEN Fail ELSE
    LET orderEntryQualifier == ReadBytes(quoteSpreadMultiplier.rest, 1) IN IF ~orderEntryQualifier.ok THEN Fail ELSE
    LET session == ReadBytes(orderEntryQualifier.rest, 1) IN IF ~session.ok THEN Fail ELSE
    LET scheduledEvent == ReadBytes(session.rest, 1) IN IF ~scheduledEvent.ok THEN Fail ELSE
    LET scheduledEventTime == ReadBytes(scheduledEvent.rest, 8) IN IF ~scheduledEventTime.ok THEN Fail ELSE
    LET instrumentState == ReadBytes(scheduledEventTime.rest, 1) IN IF ~instrumentState.ok THEN Fail ELSE
    Ok([ changeType            |-> changeType.value,
         symbolIndex           |-> symbolIndex.value,
         eventTime             |-> eventTime.value,
         bookState             |-> bookState.value,
         statusReason          |-> statusReason.value,
         phaseQualifier        |-> phaseQualifier.value,
         tradingPeriodOptional |-> tradingPeriodOptional.value,
         tradingSide           |-> tradingSide.value,
         priceLimits           |-> priceLimits.value,
         quoteSpreadMultiplier |-> quoteSpreadMultiplier.value,
         orderEntryQualifier   |-> orderEntryQualifier.value,
         session               |-> session.value,
         scheduledEvent        |-> scheduledEvent.value,
         scheduledEventTime    |-> scheduledEventTime.value,
         instrumentState       |-> instrumentState.value ], instrumentState.rest)

ZeroMarketStatusChangeMessageMarketStatesGroup ==
    [ changeType            |-> [i \in 1 .. 1 |-> 0],
      symbolIndex           |-> [i \in 1 .. 4 |-> 0],
      eventTime             |-> [i \in 1 .. 8 |-> 0],
      bookState             |-> [i \in 1 .. 1 |-> 0],
      statusReason          |-> [i \in 1 .. 1 |-> 0],
      phaseQualifier        |-> [i \in 1 .. 2 |-> 0],
      tradingPeriodOptional |-> [i \in 1 .. 1 |-> 0],
      tradingSide           |-> [i \in 1 .. 1 |-> 0],
      priceLimits           |-> [i \in 1 .. 1 |-> 0],
      quoteSpreadMultiplier |-> [i \in 1 .. 1 |-> 0],
      orderEntryQualifier   |-> [i \in 1 .. 1 |-> 0],
      session               |-> [i \in 1 .. 1 |-> 0],
      scheduledEvent        |-> [i \in 1 .. 1 |-> 0],
      scheduledEventTime    |-> [i \in 1 .. 8 |-> 0],
      instrumentState       |-> [i \in 1 .. 1 |-> 0] ]

(* Market Status Change Message Market States Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketStatusChangeMessageMarketStatesGroup ==
    { ZeroMarketStatusChangeMessageMarketStatesGroup }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.changeType = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.bookState = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.statusReason = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.phaseQualifier = one] : one \in Sample(2) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.tradingPeriodOptional = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.tradingSide = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.priceLimits = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.quoteSpreadMultiplier = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.orderEntryQualifier = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.session = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.scheduledEvent = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.scheduledEventTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroup EXCEPT !.instrumentState = one] : one \in Sample(1) }

(* A run of Market Status Change Message Market States Group, written one after another *)
RECURSIVE EncodeMarketStatusChangeMessageMarketStatesGroupList(_)
EncodeMarketStatusChangeMessageMarketStatesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketStatusChangeMessageMarketStatesGroup(Head(messages)) \o EncodeMarketStatusChangeMessageMarketStatesGroupList(Tail(messages))

(* As many Market Status Change Message Market States Group as the field that counts them says *)
RECURSIVE ReadMarketStatusChangeMessageMarketStatesGroupList(_, _)
ReadMarketStatusChangeMessageMarketStatesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketStatusChangeMessageMarketStatesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketStatusChangeMessageMarketStatesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Status Change Message Market States Group of each kind, for the lists that carry them *)
OneMarketStatusChangeMessageMarketStatesGroup == { ZeroMarketStatusChangeMessageMarketStatesGroup }

(***************************************************************************)
(* Market Status Change Message Market States Groups                       *)
(***************************************************************************)

MarketStatusChangeMessageMarketStatesGroups ==
    [ blockLengthUint8                           : Sample(1),
      marketStatusChangeMessageMarketStatesGroup : SampleLists(OneMarketStatusChangeMessageMarketStatesGroup) ]

EncodeMarketStatusChangeMessageMarketStatesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.marketStatusChangeMessageMarketStatesGroup), 1)
        \o EncodeMarketStatusChangeMessageMarketStatesGroupList(message.marketStatusChangeMessageMarketStatesGroup)

DecodeMarketStatusChangeMessageMarketStatesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET marketStatusChangeMessageMarketStatesGroup == ReadMarketStatusChangeMessageMarketStatesGroupList(numInGroup.rest, numInGroup.value) IN IF ~marketStatusChangeMessageMarketStatesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                           |-> blockLengthUint8.value,
         marketStatusChangeMessageMarketStatesGroup |-> marketStatusChangeMessageMarketStatesGroup.value ], marketStatusChangeMessageMarketStatesGroup.rest)

ZeroMarketStatusChangeMessageMarketStatesGroups ==
    [ blockLengthUint8                           |-> [i \in 1 .. 1 |-> 0],
      marketStatusChangeMessageMarketStatesGroup |-> << >> ]

(* Market Status Change Message Market States Groups at zero, then each field in turn at the values it is checked at *)
CheckedMarketStatusChangeMessageMarketStatesGroups ==
    { ZeroMarketStatusChangeMessageMarketStatesGroups }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessageMarketStatesGroups EXCEPT !.marketStatusChangeMessageMarketStatesGroup = one] : one \in SampleLists(OneMarketStatusChangeMessageMarketStatesGroup) }

(***************************************************************************)
(* Market Status Change Message                                            *)
(***************************************************************************)

MarketStatusChangeMessage ==
    [ mdSeqNum                                    : Sample(8),
      rebroadcastIndicator                        : Sample(1),
      emm                                         : Sample(1),
      marketStatusChangeMessageMarketStatesGroups : MarketStatusChangeMessageMarketStatesGroups ]

EncodeMarketStatusChangeMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emm
        \o EncodeMarketStatusChangeMessageMarketStatesGroups(message.marketStatusChangeMessageMarketStatesGroups)

DecodeMarketStatusChangeMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emm == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET marketStatusChangeMessageMarketStatesGroups == DecodeMarketStatusChangeMessageMarketStatesGroups(emm.rest) IN IF ~marketStatusChangeMessageMarketStatesGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                                    |-> mdSeqNum.value,
         rebroadcastIndicator                        |-> rebroadcastIndicator.value,
         emm                                         |-> emm.value,
         marketStatusChangeMessageMarketStatesGroups |-> marketStatusChangeMessageMarketStatesGroups.value ], marketStatusChangeMessageMarketStatesGroups.rest)

ZeroMarketStatusChangeMessage ==
    [ mdSeqNum                                    |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator                        |-> [i \in 1 .. 1 |-> 0],
      emm                                         |-> [i \in 1 .. 1 |-> 0],
      marketStatusChangeMessageMarketStatesGroups |-> ZeroMarketStatusChangeMessageMarketStatesGroups ]

(* Market Status Change Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketStatusChangeMessage ==
    { ZeroMarketStatusChangeMessage }
        \cup { [ZeroMarketStatusChangeMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroMarketStatusChangeMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroMarketStatusChangeMessage EXCEPT !.marketStatusChangeMessageMarketStatesGroups = one] : one \in CheckedMarketStatusChangeMessageMarketStatesGroups }

(***************************************************************************)
(* Timetable Message Timetables Group: 15 bytes                            *)
(***************************************************************************)

TimetableMessageTimetablesGroup ==
    [ phaseTime           : Sample(8),
      phaseId             : Sample(1),
      phaseQualifier      : Sample(2),
      tradingPeriod       : Sample(1),
      orderEntryQualifier : Sample(1),
      session             : Sample(1),
      scheduledEvent      : Sample(1) ]

EncodeTimetableMessageTimetablesGroup(message) ==
    message.phaseTime
        \o message.phaseId
        \o message.phaseQualifier
        \o message.tradingPeriod
        \o message.orderEntryQualifier
        \o message.session
        \o message.scheduledEvent

DecodeTimetableMessageTimetablesGroup(bytes) ==
    LET phaseTime == ReadBytes(bytes, 8) IN IF ~phaseTime.ok THEN Fail ELSE
    LET phaseId == ReadBytes(phaseTime.rest, 1) IN IF ~phaseId.ok THEN Fail ELSE
    LET phaseQualifier == ReadBytes(phaseId.rest, 2) IN IF ~phaseQualifier.ok THEN Fail ELSE
    LET tradingPeriod == ReadBytes(phaseQualifier.rest, 1) IN IF ~tradingPeriod.ok THEN Fail ELSE
    LET orderEntryQualifier == ReadBytes(tradingPeriod.rest, 1) IN IF ~orderEntryQualifier.ok THEN Fail ELSE
    LET session == ReadBytes(orderEntryQualifier.rest, 1) IN IF ~session.ok THEN Fail ELSE
    LET scheduledEvent == ReadBytes(session.rest, 1) IN IF ~scheduledEvent.ok THEN Fail ELSE
    Ok([ phaseTime           |-> phaseTime.value,
         phaseId             |-> phaseId.value,
         phaseQualifier      |-> phaseQualifier.value,
         tradingPeriod       |-> tradingPeriod.value,
         orderEntryQualifier |-> orderEntryQualifier.value,
         session             |-> session.value,
         scheduledEvent      |-> scheduledEvent.value ], scheduledEvent.rest)

ZeroTimetableMessageTimetablesGroup ==
    [ phaseTime           |-> [i \in 1 .. 8 |-> 0],
      phaseId             |-> [i \in 1 .. 1 |-> 0],
      phaseQualifier      |-> [i \in 1 .. 2 |-> 0],
      tradingPeriod       |-> [i \in 1 .. 1 |-> 0],
      orderEntryQualifier |-> [i \in 1 .. 1 |-> 0],
      session             |-> [i \in 1 .. 1 |-> 0],
      scheduledEvent      |-> [i \in 1 .. 1 |-> 0] ]

(* Timetable Message Timetables Group at zero, then each field in turn at the values it is checked at *)
CheckedTimetableMessageTimetablesGroup ==
    { ZeroTimetableMessageTimetablesGroup }
        \cup { [ZeroTimetableMessageTimetablesGroup EXCEPT !.phaseTime = one] : one \in Sample(8) }
        \cup { [ZeroTimetableMessageTimetablesGroup EXCEPT !.phaseId = one] : one \in Sample(1) }
        \cup { [ZeroTimetableMessageTimetablesGroup EXCEPT !.phaseQualifier = one] : one \in Sample(2) }
        \cup { [ZeroTimetableMessageTimetablesGroup EXCEPT !.tradingPeriod = one] : one \in Sample(1) }
        \cup { [ZeroTimetableMessageTimetablesGroup EXCEPT !.orderEntryQualifier = one] : one \in Sample(1) }
        \cup { [ZeroTimetableMessageTimetablesGroup EXCEPT !.session = one] : one \in Sample(1) }
        \cup { [ZeroTimetableMessageTimetablesGroup EXCEPT !.scheduledEvent = one] : one \in Sample(1) }

(* A run of Timetable Message Timetables Group, written one after another *)
RECURSIVE EncodeTimetableMessageTimetablesGroupList(_)
EncodeTimetableMessageTimetablesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTimetableMessageTimetablesGroup(Head(messages)) \o EncodeTimetableMessageTimetablesGroupList(Tail(messages))

(* As many Timetable Message Timetables Group as the field that counts them says *)
RECURSIVE ReadTimetableMessageTimetablesGroupList(_, _)
ReadTimetableMessageTimetablesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTimetableMessageTimetablesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTimetableMessageTimetablesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Timetable Message Timetables Group of each kind, for the lists that carry them *)
OneTimetableMessageTimetablesGroup == { ZeroTimetableMessageTimetablesGroup }

(***************************************************************************)
(* Timetable Message Timetables Groups                                     *)
(***************************************************************************)

TimetableMessageTimetablesGroups ==
    [ blockLengthUint8                : Sample(1),
      timetableMessageTimetablesGroup : SampleLists(OneTimetableMessageTimetablesGroup) ]

EncodeTimetableMessageTimetablesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.timetableMessageTimetablesGroup), 1)
        \o EncodeTimetableMessageTimetablesGroupList(message.timetableMessageTimetablesGroup)

DecodeTimetableMessageTimetablesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET timetableMessageTimetablesGroup == ReadTimetableMessageTimetablesGroupList(numInGroup.rest, numInGroup.value) IN IF ~timetableMessageTimetablesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                |-> blockLengthUint8.value,
         timetableMessageTimetablesGroup |-> timetableMessageTimetablesGroup.value ], timetableMessageTimetablesGroup.rest)

ZeroTimetableMessageTimetablesGroups ==
    [ blockLengthUint8                |-> [i \in 1 .. 1 |-> 0],
      timetableMessageTimetablesGroup |-> << >> ]

(* Timetable Message Timetables Groups at zero, then each field in turn at the values it is checked at *)
CheckedTimetableMessageTimetablesGroups ==
    { ZeroTimetableMessageTimetablesGroups }
        \cup { [ZeroTimetableMessageTimetablesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroTimetableMessageTimetablesGroups EXCEPT !.timetableMessageTimetablesGroup = one] : one \in SampleLists(OneTimetableMessageTimetablesGroup) }

(***************************************************************************)
(* Timetable Message                                                       *)
(***************************************************************************)

TimetableMessage ==
    [ mdSeqNum                         : Sample(8),
      rebroadcastIndicator             : Sample(1),
      emmOptional                      : Sample(1),
      patternId                        : Sample(2),
      symbolIndexOptional              : Sample(4),
      timetableMessageTimetablesGroups : TimetableMessageTimetablesGroups ]

EncodeTimetableMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emmOptional
        \o message.patternId
        \o message.symbolIndexOptional
        \o EncodeTimetableMessageTimetablesGroups(message.timetableMessageTimetablesGroups)

DecodeTimetableMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emmOptional == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emmOptional.ok THEN Fail ELSE
    LET patternId == ReadBytes(emmOptional.rest, 2) IN IF ~patternId.ok THEN Fail ELSE
    LET symbolIndexOptional == ReadBytes(patternId.rest, 4) IN IF ~symbolIndexOptional.ok THEN Fail ELSE
    LET timetableMessageTimetablesGroups == DecodeTimetableMessageTimetablesGroups(symbolIndexOptional.rest) IN IF ~timetableMessageTimetablesGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                         |-> mdSeqNum.value,
         rebroadcastIndicator             |-> rebroadcastIndicator.value,
         emmOptional                      |-> emmOptional.value,
         patternId                        |-> patternId.value,
         symbolIndexOptional              |-> symbolIndexOptional.value,
         timetableMessageTimetablesGroups |-> timetableMessageTimetablesGroups.value ], timetableMessageTimetablesGroups.rest)

ZeroTimetableMessage ==
    [ mdSeqNum                         |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator             |-> [i \in 1 .. 1 |-> 0],
      emmOptional                      |-> [i \in 1 .. 1 |-> 0],
      patternId                        |-> [i \in 1 .. 2 |-> 0],
      symbolIndexOptional              |-> [i \in 1 .. 4 |-> 0],
      timetableMessageTimetablesGroups |-> ZeroTimetableMessageTimetablesGroups ]

(* Timetable Message at zero, then each field in turn at the values it is checked at *)
CheckedTimetableMessage ==
    { ZeroTimetableMessage }
        \cup { [ZeroTimetableMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroTimetableMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTimetableMessage EXCEPT !.emmOptional = one] : one \in Sample(1) }
        \cup { [ZeroTimetableMessage EXCEPT !.patternId = one] : one \in Sample(2) }
        \cup { [ZeroTimetableMessage EXCEPT !.symbolIndexOptional = one] : one \in Sample(4) }
        \cup { [ZeroTimetableMessage EXCEPT !.timetableMessageTimetablesGroups = one] : one \in CheckedTimetableMessageTimetablesGroups }

(***************************************************************************)
(* Standing Data Message Em M Pattern Rep Group: 16 bytes                  *)
(***************************************************************************)

StandingDataMessageEmMPatternRepGroup ==
    [ emm             : Sample(1),
      patternId       : Sample(2),
      tickSizeIndexId : Sample(2),
      marketModel     : Sample(1),
      lotSizeOptional : Sample(8),
      instUnitExp     : Sample(1),
      anonymous       : Sample(1) ]

EncodeStandingDataMessageEmMPatternRepGroup(message) ==
    message.emm
        \o message.patternId
        \o message.tickSizeIndexId
        \o message.marketModel
        \o message.lotSizeOptional
        \o message.instUnitExp
        \o message.anonymous

DecodeStandingDataMessageEmMPatternRepGroup(bytes) ==
    LET emm == ReadBytes(bytes, 1) IN IF ~emm.ok THEN Fail ELSE
    LET patternId == ReadBytes(emm.rest, 2) IN IF ~patternId.ok THEN Fail ELSE
    LET tickSizeIndexId == ReadBytes(patternId.rest, 2) IN IF ~tickSizeIndexId.ok THEN Fail ELSE
    LET marketModel == ReadBytes(tickSizeIndexId.rest, 1) IN IF ~marketModel.ok THEN Fail ELSE
    LET lotSizeOptional == ReadBytes(marketModel.rest, 8) IN IF ~lotSizeOptional.ok THEN Fail ELSE
    LET instUnitExp == ReadBytes(lotSizeOptional.rest, 1) IN IF ~instUnitExp.ok THEN Fail ELSE
    LET anonymous == ReadBytes(instUnitExp.rest, 1) IN IF ~anonymous.ok THEN Fail ELSE
    Ok([ emm             |-> emm.value,
         patternId       |-> patternId.value,
         tickSizeIndexId |-> tickSizeIndexId.value,
         marketModel     |-> marketModel.value,
         lotSizeOptional |-> lotSizeOptional.value,
         instUnitExp     |-> instUnitExp.value,
         anonymous       |-> anonymous.value ], anonymous.rest)

ZeroStandingDataMessageEmMPatternRepGroup ==
    [ emm             |-> [i \in 1 .. 1 |-> 0],
      patternId       |-> [i \in 1 .. 2 |-> 0],
      tickSizeIndexId |-> [i \in 1 .. 2 |-> 0],
      marketModel     |-> [i \in 1 .. 1 |-> 0],
      lotSizeOptional |-> [i \in 1 .. 8 |-> 0],
      instUnitExp     |-> [i \in 1 .. 1 |-> 0],
      anonymous       |-> [i \in 1 .. 1 |-> 0] ]

(* Standing Data Message Em M Pattern Rep Group at zero, then each field in turn at the values it is checked at *)
CheckedStandingDataMessageEmMPatternRepGroup ==
    { ZeroStandingDataMessageEmMPatternRepGroup }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroup EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroup EXCEPT !.patternId = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroup EXCEPT !.tickSizeIndexId = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroup EXCEPT !.marketModel = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroup EXCEPT !.lotSizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroup EXCEPT !.instUnitExp = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroup EXCEPT !.anonymous = one] : one \in Sample(1) }

(* A run of Standing Data Message Em M Pattern Rep Group, written one after another *)
RECURSIVE EncodeStandingDataMessageEmMPatternRepGroupList(_)
EncodeStandingDataMessageEmMPatternRepGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStandingDataMessageEmMPatternRepGroup(Head(messages)) \o EncodeStandingDataMessageEmMPatternRepGroupList(Tail(messages))

(* As many Standing Data Message Em M Pattern Rep Group as the field that counts them says *)
RECURSIVE ReadStandingDataMessageEmMPatternRepGroupList(_, _)
ReadStandingDataMessageEmMPatternRepGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStandingDataMessageEmMPatternRepGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStandingDataMessageEmMPatternRepGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Standing Data Message Em M Pattern Rep Group of each kind, for the lists that carry them *)
OneStandingDataMessageEmMPatternRepGroup == { ZeroStandingDataMessageEmMPatternRepGroup }

(***************************************************************************)
(* Standing Data Message Em M Pattern Rep Groups                           *)
(***************************************************************************)

StandingDataMessageEmMPatternRepGroups ==
    [ blockLengthUint8                      : Sample(1),
      standingDataMessageEmMPatternRepGroup : SampleLists(OneStandingDataMessageEmMPatternRepGroup) ]

EncodeStandingDataMessageEmMPatternRepGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.standingDataMessageEmMPatternRepGroup), 1)
        \o EncodeStandingDataMessageEmMPatternRepGroupList(message.standingDataMessageEmMPatternRepGroup)

DecodeStandingDataMessageEmMPatternRepGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET standingDataMessageEmMPatternRepGroup == ReadStandingDataMessageEmMPatternRepGroupList(numInGroup.rest, numInGroup.value) IN IF ~standingDataMessageEmMPatternRepGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                      |-> blockLengthUint8.value,
         standingDataMessageEmMPatternRepGroup |-> standingDataMessageEmMPatternRepGroup.value ], standingDataMessageEmMPatternRepGroup.rest)

ZeroStandingDataMessageEmMPatternRepGroups ==
    [ blockLengthUint8                      |-> [i \in 1 .. 1 |-> 0],
      standingDataMessageEmMPatternRepGroup |-> << >> ]

(* Standing Data Message Em M Pattern Rep Groups at zero, then each field in turn at the values it is checked at *)
CheckedStandingDataMessageEmMPatternRepGroups ==
    { ZeroStandingDataMessageEmMPatternRepGroups }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessageEmMPatternRepGroups EXCEPT !.standingDataMessageEmMPatternRepGroup = one] : one \in SampleLists(OneStandingDataMessageEmMPatternRepGroup) }

(***************************************************************************)
(* Standing Data Message                                                   *)
(***************************************************************************)

StandingDataMessage ==
    [ mdSeqNum                               : Sample(8),
      rebroadcastIndicator                   : Sample(1),
      symbolIndex                            : Sample(4),
      optiqSegment                           : Sample(1),
      partitionId                            : Sample(2),
      fullInstrumentName                     : Sample(102),
      instrumentName                         : Sample(18),
      instrumentTradingCode                  : Sample(15),
      instrumentGroupCode                    : Sample(2),
      isinCode                               : Sample(12),
      priceDecimals                          : Sample(1),
      quantityDecimals                       : Sample(1),
      amountDecimals                         : Sample(1),
      ratioDecimals                          : Sample(1),
      cfi                                    : Sample(6),
      instrumentEventDate                    : Sample(2),
      strikePrice                            : Sample(8),
      darkEligibility                        : Sample(1),
      darkLisThreshold                       : Sample(8),
      darkMinQuantity                        : Sample(4),
      dateOfLastTrade                        : Sample(2),
      depositaryList                         : Sample(20),
      mainDepositary                         : Sample(5),
      firstSettlementDate                    : Sample(2),
      guaranteeIndicator                     : Sample(1),
      icb                                    : Sample(16),
      issuingCountry                         : Sample(3),
      lastAdjustedClosingPrice               : Sample(8),
      lotSizeOptional                        : Sample(8),
      maturityDateOptional                   : Sample(8),
      maximumDecimalsInQuantity              : Sample(1),
      mic                                    : Sample(4),
      micList                                : Sample(20),
      countryOfExchangeOptional              : Sample(3),
      mnemonic                               : Sample(5),
      underlyingMic                          : Sample(4),
      underlyingIsinCode                     : Sample(12),
      tradingCurrencyOptional                : Sample(3),
      currencyCoefficient                    : Sample(4),
      tradingCurrencyIndicator               : Sample(1),
      strikeCurrencyIndicator                : Sample(1),
      numberInstrumentCirculating            : Sample(8),
      parValue                               : Sample(8),
      quantityNotation                       : Sample(3),
      instUnitExp                            : Sample(1),
      settlementDelay                        : Sample(2),
      strikeCurrency                         : Sample(3),
      taxCode                                : Sample(1),
      typeOfCorporateEvent                   : Sample(2),
      typeOfMarketAdmission                  : Sample(1),
      repoIndicator                          : Sample(1),
      issuePrice                             : Sample(8),
      nominalCurrency                        : Sample(3),
      issuePriceDecimals                     : Sample(1),
      strikePriceDecimals                    : Sample(1),
      liquidInstrumentIndicator              : Sample(1),
      marketOfReferenceMic                   : Sample(4),
      icbCode                                : Sample(8),
      thresholdLisPostTrade60mn              : Sample(8),
      thresholdLisPostTrade120mn             : Sample(8),
      thresholdLisPostTradeEod               : Sample(8),
      longMnemonic                           : Sample(6),
      maxOrderAmountCall                     : Sample(8),
      maxOrderAmountContinuous               : Sample(8),
      maxOrderQuantityCall                   : Sample(8),
      maxOrderQuantityContinuous             : Sample(8),
      poolFactor                             : Sample(4),
      standingDataMessageEmMPatternRepGroups : StandingDataMessageEmMPatternRepGroups ]

EncodeStandingDataMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.symbolIndex
        \o message.optiqSegment
        \o message.partitionId
        \o message.fullInstrumentName
        \o message.instrumentName
        \o message.instrumentTradingCode
        \o message.instrumentGroupCode
        \o message.isinCode
        \o message.priceDecimals
        \o message.quantityDecimals
        \o message.amountDecimals
        \o message.ratioDecimals
        \o message.cfi
        \o message.instrumentEventDate
        \o message.strikePrice
        \o message.darkEligibility
        \o message.darkLisThreshold
        \o message.darkMinQuantity
        \o message.dateOfLastTrade
        \o message.depositaryList
        \o message.mainDepositary
        \o message.firstSettlementDate
        \o message.guaranteeIndicator
        \o message.icb
        \o message.issuingCountry
        \o message.lastAdjustedClosingPrice
        \o message.lotSizeOptional
        \o message.maturityDateOptional
        \o message.maximumDecimalsInQuantity
        \o message.mic
        \o message.micList
        \o message.countryOfExchangeOptional
        \o message.mnemonic
        \o message.underlyingMic
        \o message.underlyingIsinCode
        \o message.tradingCurrencyOptional
        \o message.currencyCoefficient
        \o message.tradingCurrencyIndicator
        \o message.strikeCurrencyIndicator
        \o message.numberInstrumentCirculating
        \o message.parValue
        \o message.quantityNotation
        \o message.instUnitExp
        \o message.settlementDelay
        \o message.strikeCurrency
        \o message.taxCode
        \o message.typeOfCorporateEvent
        \o message.typeOfMarketAdmission
        \o message.repoIndicator
        \o message.issuePrice
        \o message.nominalCurrency
        \o message.issuePriceDecimals
        \o message.strikePriceDecimals
        \o message.liquidInstrumentIndicator
        \o message.marketOfReferenceMic
        \o message.icbCode
        \o message.thresholdLisPostTrade60mn
        \o message.thresholdLisPostTrade120mn
        \o message.thresholdLisPostTradeEod
        \o message.longMnemonic
        \o message.maxOrderAmountCall
        \o message.maxOrderAmountContinuous
        \o message.maxOrderQuantityCall
        \o message.maxOrderQuantityContinuous
        \o message.poolFactor
        \o EncodeStandingDataMessageEmMPatternRepGroups(message.standingDataMessageEmMPatternRepGroups)

DecodeStandingDataMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(rebroadcastIndicator.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET optiqSegment == ReadBytes(symbolIndex.rest, 1) IN IF ~optiqSegment.ok THEN Fail ELSE
    LET partitionId == ReadBytes(optiqSegment.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET fullInstrumentName == ReadBytes(partitionId.rest, 102) IN IF ~fullInstrumentName.ok THEN Fail ELSE
    LET instrumentName == ReadBytes(fullInstrumentName.rest, 18) IN IF ~instrumentName.ok THEN Fail ELSE
    LET instrumentTradingCode == ReadBytes(instrumentName.rest, 15) IN IF ~instrumentTradingCode.ok THEN Fail ELSE
    LET instrumentGroupCode == ReadBytes(instrumentTradingCode.rest, 2) IN IF ~instrumentGroupCode.ok THEN Fail ELSE
    LET isinCode == ReadBytes(instrumentGroupCode.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET priceDecimals == ReadBytes(isinCode.rest, 1) IN IF ~priceDecimals.ok THEN Fail ELSE
    LET quantityDecimals == ReadBytes(priceDecimals.rest, 1) IN IF ~quantityDecimals.ok THEN Fail ELSE
    LET amountDecimals == ReadBytes(quantityDecimals.rest, 1) IN IF ~amountDecimals.ok THEN Fail ELSE
    LET ratioDecimals == ReadBytes(amountDecimals.rest, 1) IN IF ~ratioDecimals.ok THEN Fail ELSE
    LET cfi == ReadBytes(ratioDecimals.rest, 6) IN IF ~cfi.ok THEN Fail ELSE
    LET instrumentEventDate == ReadBytes(cfi.rest, 2) IN IF ~instrumentEventDate.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(instrumentEventDate.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET darkEligibility == ReadBytes(strikePrice.rest, 1) IN IF ~darkEligibility.ok THEN Fail ELSE
    LET darkLisThreshold == ReadBytes(darkEligibility.rest, 8) IN IF ~darkLisThreshold.ok THEN Fail ELSE
    LET darkMinQuantity == ReadBytes(darkLisThreshold.rest, 4) IN IF ~darkMinQuantity.ok THEN Fail ELSE
    LET dateOfLastTrade == ReadBytes(darkMinQuantity.rest, 2) IN IF ~dateOfLastTrade.ok THEN Fail ELSE
    LET depositaryList == ReadBytes(dateOfLastTrade.rest, 20) IN IF ~depositaryList.ok THEN Fail ELSE
    LET mainDepositary == ReadBytes(depositaryList.rest, 5) IN IF ~mainDepositary.ok THEN Fail ELSE
    LET firstSettlementDate == ReadBytes(mainDepositary.rest, 2) IN IF ~firstSettlementDate.ok THEN Fail ELSE
    LET guaranteeIndicator == ReadBytes(firstSettlementDate.rest, 1) IN IF ~guaranteeIndicator.ok THEN Fail ELSE
    LET icb == ReadBytes(guaranteeIndicator.rest, 16) IN IF ~icb.ok THEN Fail ELSE
    LET issuingCountry == ReadBytes(icb.rest, 3) IN IF ~issuingCountry.ok THEN Fail ELSE
    LET lastAdjustedClosingPrice == ReadBytes(issuingCountry.rest, 8) IN IF ~lastAdjustedClosingPrice.ok THEN Fail ELSE
    LET lotSizeOptional == ReadBytes(lastAdjustedClosingPrice.rest, 8) IN IF ~lotSizeOptional.ok THEN Fail ELSE
    LET maturityDateOptional == ReadBytes(lotSizeOptional.rest, 8) IN IF ~maturityDateOptional.ok THEN Fail ELSE
    LET maximumDecimalsInQuantity == ReadBytes(maturityDateOptional.rest, 1) IN IF ~maximumDecimalsInQuantity.ok THEN Fail ELSE
    LET mic == ReadBytes(maximumDecimalsInQuantity.rest, 4) IN IF ~mic.ok THEN Fail ELSE
    LET micList == ReadBytes(mic.rest, 20) IN IF ~micList.ok THEN Fail ELSE
    LET countryOfExchangeOptional == ReadBytes(micList.rest, 3) IN IF ~countryOfExchangeOptional.ok THEN Fail ELSE
    LET mnemonic == ReadBytes(countryOfExchangeOptional.rest, 5) IN IF ~mnemonic.ok THEN Fail ELSE
    LET underlyingMic == ReadBytes(mnemonic.rest, 4) IN IF ~underlyingMic.ok THEN Fail ELSE
    LET underlyingIsinCode == ReadBytes(underlyingMic.rest, 12) IN IF ~underlyingIsinCode.ok THEN Fail ELSE
    LET tradingCurrencyOptional == ReadBytes(underlyingIsinCode.rest, 3) IN IF ~tradingCurrencyOptional.ok THEN Fail ELSE
    LET currencyCoefficient == ReadBytes(tradingCurrencyOptional.rest, 4) IN IF ~currencyCoefficient.ok THEN Fail ELSE
    LET tradingCurrencyIndicator == ReadBytes(currencyCoefficient.rest, 1) IN IF ~tradingCurrencyIndicator.ok THEN Fail ELSE
    LET strikeCurrencyIndicator == ReadBytes(tradingCurrencyIndicator.rest, 1) IN IF ~strikeCurrencyIndicator.ok THEN Fail ELSE
    LET numberInstrumentCirculating == ReadBytes(strikeCurrencyIndicator.rest, 8) IN IF ~numberInstrumentCirculating.ok THEN Fail ELSE
    LET parValue == ReadBytes(numberInstrumentCirculating.rest, 8) IN IF ~parValue.ok THEN Fail ELSE
    LET quantityNotation == ReadBytes(parValue.rest, 3) IN IF ~quantityNotation.ok THEN Fail ELSE
    LET instUnitExp == ReadBytes(quantityNotation.rest, 1) IN IF ~instUnitExp.ok THEN Fail ELSE
    LET settlementDelay == ReadBytes(instUnitExp.rest, 2) IN IF ~settlementDelay.ok THEN Fail ELSE
    LET strikeCurrency == ReadBytes(settlementDelay.rest, 3) IN IF ~strikeCurrency.ok THEN Fail ELSE
    LET taxCode == ReadBytes(strikeCurrency.rest, 1) IN IF ~taxCode.ok THEN Fail ELSE
    LET typeOfCorporateEvent == ReadBytes(taxCode.rest, 2) IN IF ~typeOfCorporateEvent.ok THEN Fail ELSE
    LET typeOfMarketAdmission == ReadBytes(typeOfCorporateEvent.rest, 1) IN IF ~typeOfMarketAdmission.ok THEN Fail ELSE
    LET repoIndicator == ReadBytes(typeOfMarketAdmission.rest, 1) IN IF ~repoIndicator.ok THEN Fail ELSE
    LET issuePrice == ReadBytes(repoIndicator.rest, 8) IN IF ~issuePrice.ok THEN Fail ELSE
    LET nominalCurrency == ReadBytes(issuePrice.rest, 3) IN IF ~nominalCurrency.ok THEN Fail ELSE
    LET issuePriceDecimals == ReadBytes(nominalCurrency.rest, 1) IN IF ~issuePriceDecimals.ok THEN Fail ELSE
    LET strikePriceDecimals == ReadBytes(issuePriceDecimals.rest, 1) IN IF ~strikePriceDecimals.ok THEN Fail ELSE
    LET liquidInstrumentIndicator == ReadBytes(strikePriceDecimals.rest, 1) IN IF ~liquidInstrumentIndicator.ok THEN Fail ELSE
    LET marketOfReferenceMic == ReadBytes(liquidInstrumentIndicator.rest, 4) IN IF ~marketOfReferenceMic.ok THEN Fail ELSE
    LET icbCode == ReadBytes(marketOfReferenceMic.rest, 8) IN IF ~icbCode.ok THEN Fail ELSE
    LET thresholdLisPostTrade60mn == ReadBytes(icbCode.rest, 8) IN IF ~thresholdLisPostTrade60mn.ok THEN Fail ELSE
    LET thresholdLisPostTrade120mn == ReadBytes(thresholdLisPostTrade60mn.rest, 8) IN IF ~thresholdLisPostTrade120mn.ok THEN Fail ELSE
    LET thresholdLisPostTradeEod == ReadBytes(thresholdLisPostTrade120mn.rest, 8) IN IF ~thresholdLisPostTradeEod.ok THEN Fail ELSE
    LET longMnemonic == ReadBytes(thresholdLisPostTradeEod.rest, 6) IN IF ~longMnemonic.ok THEN Fail ELSE
    LET maxOrderAmountCall == ReadBytes(longMnemonic.rest, 8) IN IF ~maxOrderAmountCall.ok THEN Fail ELSE
    LET maxOrderAmountContinuous == ReadBytes(maxOrderAmountCall.rest, 8) IN IF ~maxOrderAmountContinuous.ok THEN Fail ELSE
    LET maxOrderQuantityCall == ReadBytes(maxOrderAmountContinuous.rest, 8) IN IF ~maxOrderQuantityCall.ok THEN Fail ELSE
    LET maxOrderQuantityContinuous == ReadBytes(maxOrderQuantityCall.rest, 8) IN IF ~maxOrderQuantityContinuous.ok THEN Fail ELSE
    LET poolFactor == ReadBytes(maxOrderQuantityContinuous.rest, 4) IN IF ~poolFactor.ok THEN Fail ELSE
    LET standingDataMessageEmMPatternRepGroups == DecodeStandingDataMessageEmMPatternRepGroups(poolFactor.rest) IN IF ~standingDataMessageEmMPatternRepGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                               |-> mdSeqNum.value,
         rebroadcastIndicator                   |-> rebroadcastIndicator.value,
         symbolIndex                            |-> symbolIndex.value,
         optiqSegment                           |-> optiqSegment.value,
         partitionId                            |-> partitionId.value,
         fullInstrumentName                     |-> fullInstrumentName.value,
         instrumentName                         |-> instrumentName.value,
         instrumentTradingCode                  |-> instrumentTradingCode.value,
         instrumentGroupCode                    |-> instrumentGroupCode.value,
         isinCode                               |-> isinCode.value,
         priceDecimals                          |-> priceDecimals.value,
         quantityDecimals                       |-> quantityDecimals.value,
         amountDecimals                         |-> amountDecimals.value,
         ratioDecimals                          |-> ratioDecimals.value,
         cfi                                    |-> cfi.value,
         instrumentEventDate                    |-> instrumentEventDate.value,
         strikePrice                            |-> strikePrice.value,
         darkEligibility                        |-> darkEligibility.value,
         darkLisThreshold                       |-> darkLisThreshold.value,
         darkMinQuantity                        |-> darkMinQuantity.value,
         dateOfLastTrade                        |-> dateOfLastTrade.value,
         depositaryList                         |-> depositaryList.value,
         mainDepositary                         |-> mainDepositary.value,
         firstSettlementDate                    |-> firstSettlementDate.value,
         guaranteeIndicator                     |-> guaranteeIndicator.value,
         icb                                    |-> icb.value,
         issuingCountry                         |-> issuingCountry.value,
         lastAdjustedClosingPrice               |-> lastAdjustedClosingPrice.value,
         lotSizeOptional                        |-> lotSizeOptional.value,
         maturityDateOptional                   |-> maturityDateOptional.value,
         maximumDecimalsInQuantity              |-> maximumDecimalsInQuantity.value,
         mic                                    |-> mic.value,
         micList                                |-> micList.value,
         countryOfExchangeOptional              |-> countryOfExchangeOptional.value,
         mnemonic                               |-> mnemonic.value,
         underlyingMic                          |-> underlyingMic.value,
         underlyingIsinCode                     |-> underlyingIsinCode.value,
         tradingCurrencyOptional                |-> tradingCurrencyOptional.value,
         currencyCoefficient                    |-> currencyCoefficient.value,
         tradingCurrencyIndicator               |-> tradingCurrencyIndicator.value,
         strikeCurrencyIndicator                |-> strikeCurrencyIndicator.value,
         numberInstrumentCirculating            |-> numberInstrumentCirculating.value,
         parValue                               |-> parValue.value,
         quantityNotation                       |-> quantityNotation.value,
         instUnitExp                            |-> instUnitExp.value,
         settlementDelay                        |-> settlementDelay.value,
         strikeCurrency                         |-> strikeCurrency.value,
         taxCode                                |-> taxCode.value,
         typeOfCorporateEvent                   |-> typeOfCorporateEvent.value,
         typeOfMarketAdmission                  |-> typeOfMarketAdmission.value,
         repoIndicator                          |-> repoIndicator.value,
         issuePrice                             |-> issuePrice.value,
         nominalCurrency                        |-> nominalCurrency.value,
         issuePriceDecimals                     |-> issuePriceDecimals.value,
         strikePriceDecimals                    |-> strikePriceDecimals.value,
         liquidInstrumentIndicator              |-> liquidInstrumentIndicator.value,
         marketOfReferenceMic                   |-> marketOfReferenceMic.value,
         icbCode                                |-> icbCode.value,
         thresholdLisPostTrade60mn              |-> thresholdLisPostTrade60mn.value,
         thresholdLisPostTrade120mn             |-> thresholdLisPostTrade120mn.value,
         thresholdLisPostTradeEod               |-> thresholdLisPostTradeEod.value,
         longMnemonic                           |-> longMnemonic.value,
         maxOrderAmountCall                     |-> maxOrderAmountCall.value,
         maxOrderAmountContinuous               |-> maxOrderAmountContinuous.value,
         maxOrderQuantityCall                   |-> maxOrderQuantityCall.value,
         maxOrderQuantityContinuous             |-> maxOrderQuantityContinuous.value,
         poolFactor                             |-> poolFactor.value,
         standingDataMessageEmMPatternRepGroups |-> standingDataMessageEmMPatternRepGroups.value ], standingDataMessageEmMPatternRepGroups.rest)

ZeroStandingDataMessage ==
    [ mdSeqNum                               |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator                   |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                            |-> [i \in 1 .. 4 |-> 0],
      optiqSegment                           |-> [i \in 1 .. 1 |-> 0],
      partitionId                            |-> [i \in 1 .. 2 |-> 0],
      fullInstrumentName                     |-> [i \in 1 .. 102 |-> 0],
      instrumentName                         |-> [i \in 1 .. 18 |-> 0],
      instrumentTradingCode                  |-> [i \in 1 .. 15 |-> 0],
      instrumentGroupCode                    |-> [i \in 1 .. 2 |-> 0],
      isinCode                               |-> [i \in 1 .. 12 |-> 0],
      priceDecimals                          |-> [i \in 1 .. 1 |-> 0],
      quantityDecimals                       |-> [i \in 1 .. 1 |-> 0],
      amountDecimals                         |-> [i \in 1 .. 1 |-> 0],
      ratioDecimals                          |-> [i \in 1 .. 1 |-> 0],
      cfi                                    |-> [i \in 1 .. 6 |-> 0],
      instrumentEventDate                    |-> [i \in 1 .. 2 |-> 0],
      strikePrice                            |-> [i \in 1 .. 8 |-> 0],
      darkEligibility                        |-> [i \in 1 .. 1 |-> 0],
      darkLisThreshold                       |-> [i \in 1 .. 8 |-> 0],
      darkMinQuantity                        |-> [i \in 1 .. 4 |-> 0],
      dateOfLastTrade                        |-> [i \in 1 .. 2 |-> 0],
      depositaryList                         |-> [i \in 1 .. 20 |-> 0],
      mainDepositary                         |-> [i \in 1 .. 5 |-> 0],
      firstSettlementDate                    |-> [i \in 1 .. 2 |-> 0],
      guaranteeIndicator                     |-> [i \in 1 .. 1 |-> 0],
      icb                                    |-> [i \in 1 .. 16 |-> 0],
      issuingCountry                         |-> [i \in 1 .. 3 |-> 0],
      lastAdjustedClosingPrice               |-> [i \in 1 .. 8 |-> 0],
      lotSizeOptional                        |-> [i \in 1 .. 8 |-> 0],
      maturityDateOptional                   |-> [i \in 1 .. 8 |-> 0],
      maximumDecimalsInQuantity              |-> [i \in 1 .. 1 |-> 0],
      mic                                    |-> [i \in 1 .. 4 |-> 0],
      micList                                |-> [i \in 1 .. 20 |-> 0],
      countryOfExchangeOptional              |-> [i \in 1 .. 3 |-> 0],
      mnemonic                               |-> [i \in 1 .. 5 |-> 0],
      underlyingMic                          |-> [i \in 1 .. 4 |-> 0],
      underlyingIsinCode                     |-> [i \in 1 .. 12 |-> 0],
      tradingCurrencyOptional                |-> [i \in 1 .. 3 |-> 0],
      currencyCoefficient                    |-> [i \in 1 .. 4 |-> 0],
      tradingCurrencyIndicator               |-> [i \in 1 .. 1 |-> 0],
      strikeCurrencyIndicator                |-> [i \in 1 .. 1 |-> 0],
      numberInstrumentCirculating            |-> [i \in 1 .. 8 |-> 0],
      parValue                               |-> [i \in 1 .. 8 |-> 0],
      quantityNotation                       |-> [i \in 1 .. 3 |-> 0],
      instUnitExp                            |-> [i \in 1 .. 1 |-> 0],
      settlementDelay                        |-> [i \in 1 .. 2 |-> 0],
      strikeCurrency                         |-> [i \in 1 .. 3 |-> 0],
      taxCode                                |-> [i \in 1 .. 1 |-> 0],
      typeOfCorporateEvent                   |-> [i \in 1 .. 2 |-> 0],
      typeOfMarketAdmission                  |-> [i \in 1 .. 1 |-> 0],
      repoIndicator                          |-> [i \in 1 .. 1 |-> 0],
      issuePrice                             |-> [i \in 1 .. 8 |-> 0],
      nominalCurrency                        |-> [i \in 1 .. 3 |-> 0],
      issuePriceDecimals                     |-> [i \in 1 .. 1 |-> 0],
      strikePriceDecimals                    |-> [i \in 1 .. 1 |-> 0],
      liquidInstrumentIndicator              |-> [i \in 1 .. 1 |-> 0],
      marketOfReferenceMic                   |-> [i \in 1 .. 4 |-> 0],
      icbCode                                |-> [i \in 1 .. 8 |-> 0],
      thresholdLisPostTrade60mn              |-> [i \in 1 .. 8 |-> 0],
      thresholdLisPostTrade120mn             |-> [i \in 1 .. 8 |-> 0],
      thresholdLisPostTradeEod               |-> [i \in 1 .. 8 |-> 0],
      longMnemonic                           |-> [i \in 1 .. 6 |-> 0],
      maxOrderAmountCall                     |-> [i \in 1 .. 8 |-> 0],
      maxOrderAmountContinuous               |-> [i \in 1 .. 8 |-> 0],
      maxOrderQuantityCall                   |-> [i \in 1 .. 8 |-> 0],
      maxOrderQuantityContinuous             |-> [i \in 1 .. 8 |-> 0],
      poolFactor                             |-> [i \in 1 .. 4 |-> 0],
      standingDataMessageEmMPatternRepGroups |-> ZeroStandingDataMessageEmMPatternRepGroups ]

(* Standing Data Message at zero, then each field in turn at the values it is checked at *)
CheckedStandingDataMessage ==
    { ZeroStandingDataMessage }
        \cup { [ZeroStandingDataMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroStandingDataMessage EXCEPT !.optiqSegment = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessage EXCEPT !.fullInstrumentName = one] : one \in Sample(102) }
        \cup { [ZeroStandingDataMessage EXCEPT !.instrumentName = one] : one \in Sample(18) }
        \cup { [ZeroStandingDataMessage EXCEPT !.instrumentTradingCode = one] : one \in Sample(15) }
        \cup { [ZeroStandingDataMessage EXCEPT !.instrumentGroupCode = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroStandingDataMessage EXCEPT !.priceDecimals = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.quantityDecimals = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.amountDecimals = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.ratioDecimals = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.cfi = one] : one \in Sample(6) }
        \cup { [ZeroStandingDataMessage EXCEPT !.instrumentEventDate = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.darkEligibility = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.darkLisThreshold = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.darkMinQuantity = one] : one \in Sample(4) }
        \cup { [ZeroStandingDataMessage EXCEPT !.dateOfLastTrade = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessage EXCEPT !.depositaryList = one] : one \in Sample(20) }
        \cup { [ZeroStandingDataMessage EXCEPT !.mainDepositary = one] : one \in Sample(5) }
        \cup { [ZeroStandingDataMessage EXCEPT !.firstSettlementDate = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessage EXCEPT !.guaranteeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.icb = one] : one \in Sample(16) }
        \cup { [ZeroStandingDataMessage EXCEPT !.issuingCountry = one] : one \in Sample(3) }
        \cup { [ZeroStandingDataMessage EXCEPT !.lastAdjustedClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.lotSizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.maturityDateOptional = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.maximumDecimalsInQuantity = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.mic = one] : one \in Sample(4) }
        \cup { [ZeroStandingDataMessage EXCEPT !.micList = one] : one \in Sample(20) }
        \cup { [ZeroStandingDataMessage EXCEPT !.countryOfExchangeOptional = one] : one \in Sample(3) }
        \cup { [ZeroStandingDataMessage EXCEPT !.mnemonic = one] : one \in Sample(5) }
        \cup { [ZeroStandingDataMessage EXCEPT !.underlyingMic = one] : one \in Sample(4) }
        \cup { [ZeroStandingDataMessage EXCEPT !.underlyingIsinCode = one] : one \in Sample(12) }
        \cup { [ZeroStandingDataMessage EXCEPT !.tradingCurrencyOptional = one] : one \in Sample(3) }
        \cup { [ZeroStandingDataMessage EXCEPT !.currencyCoefficient = one] : one \in Sample(4) }
        \cup { [ZeroStandingDataMessage EXCEPT !.tradingCurrencyIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.strikeCurrencyIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.numberInstrumentCirculating = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.parValue = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.quantityNotation = one] : one \in Sample(3) }
        \cup { [ZeroStandingDataMessage EXCEPT !.instUnitExp = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.settlementDelay = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessage EXCEPT !.strikeCurrency = one] : one \in Sample(3) }
        \cup { [ZeroStandingDataMessage EXCEPT !.taxCode = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.typeOfCorporateEvent = one] : one \in Sample(2) }
        \cup { [ZeroStandingDataMessage EXCEPT !.typeOfMarketAdmission = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.repoIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.issuePrice = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.nominalCurrency = one] : one \in Sample(3) }
        \cup { [ZeroStandingDataMessage EXCEPT !.issuePriceDecimals = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.strikePriceDecimals = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.liquidInstrumentIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStandingDataMessage EXCEPT !.marketOfReferenceMic = one] : one \in Sample(4) }
        \cup { [ZeroStandingDataMessage EXCEPT !.icbCode = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.thresholdLisPostTrade60mn = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.thresholdLisPostTrade120mn = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.thresholdLisPostTradeEod = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.longMnemonic = one] : one \in Sample(6) }
        \cup { [ZeroStandingDataMessage EXCEPT !.maxOrderAmountCall = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.maxOrderAmountContinuous = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.maxOrderQuantityCall = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.maxOrderQuantityContinuous = one] : one \in Sample(8) }
        \cup { [ZeroStandingDataMessage EXCEPT !.poolFactor = one] : one \in Sample(4) }
        \cup { [ZeroStandingDataMessage EXCEPT !.standingDataMessageEmMPatternRepGroups = one] : one \in CheckedStandingDataMessageEmMPatternRepGroups }

(***************************************************************************)
(* Real Time Index Message: 50 bytes                                       *)
(***************************************************************************)

RealTimeIndexMessage ==
    [ mdSeqNum             : Sample(8),
      rebroadcastIndicator : Sample(1),
      emm                  : Sample(1),
      eventTime            : Sample(8),
      symbolIndex          : Sample(4),
      indexLevel           : Sample(8),
      pctgOfCapitalization : Sample(8),
      prctVarfromPrevClose : Sample(8),
      numTradedInstruments : Sample(2),
      indexLevelType       : Sample(1),
      indexPriceCode       : Sample(1) ]

EncodeRealTimeIndexMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emm
        \o message.eventTime
        \o message.symbolIndex
        \o message.indexLevel
        \o message.pctgOfCapitalization
        \o message.prctVarfromPrevClose
        \o message.numTradedInstruments
        \o message.indexLevelType
        \o message.indexPriceCode

DecodeRealTimeIndexMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emm == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventTime == ReadBytes(emm.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(eventTime.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET indexLevel == ReadBytes(symbolIndex.rest, 8) IN IF ~indexLevel.ok THEN Fail ELSE
    LET pctgOfCapitalization == ReadBytes(indexLevel.rest, 8) IN IF ~pctgOfCapitalization.ok THEN Fail ELSE
    LET prctVarfromPrevClose == ReadBytes(pctgOfCapitalization.rest, 8) IN IF ~prctVarfromPrevClose.ok THEN Fail ELSE
    LET numTradedInstruments == ReadBytes(prctVarfromPrevClose.rest, 2) IN IF ~numTradedInstruments.ok THEN Fail ELSE
    LET indexLevelType == ReadBytes(numTradedInstruments.rest, 1) IN IF ~indexLevelType.ok THEN Fail ELSE
    LET indexPriceCode == ReadBytes(indexLevelType.rest, 1) IN IF ~indexPriceCode.ok THEN Fail ELSE
    Ok([ mdSeqNum             |-> mdSeqNum.value,
         rebroadcastIndicator |-> rebroadcastIndicator.value,
         emm                  |-> emm.value,
         eventTime            |-> eventTime.value,
         symbolIndex          |-> symbolIndex.value,
         indexLevel           |-> indexLevel.value,
         pctgOfCapitalization |-> pctgOfCapitalization.value,
         prctVarfromPrevClose |-> prctVarfromPrevClose.value,
         numTradedInstruments |-> numTradedInstruments.value,
         indexLevelType       |-> indexLevelType.value,
         indexPriceCode       |-> indexPriceCode.value ], indexPriceCode.rest)

ZeroRealTimeIndexMessage ==
    [ mdSeqNum             |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator |-> [i \in 1 .. 1 |-> 0],
      emm                  |-> [i \in 1 .. 1 |-> 0],
      eventTime            |-> [i \in 1 .. 8 |-> 0],
      symbolIndex          |-> [i \in 1 .. 4 |-> 0],
      indexLevel           |-> [i \in 1 .. 8 |-> 0],
      pctgOfCapitalization |-> [i \in 1 .. 8 |-> 0],
      prctVarfromPrevClose |-> [i \in 1 .. 8 |-> 0],
      numTradedInstruments |-> [i \in 1 .. 2 |-> 0],
      indexLevelType       |-> [i \in 1 .. 1 |-> 0],
      indexPriceCode       |-> [i \in 1 .. 1 |-> 0] ]

(* Real Time Index Message at zero, then each field in turn at the values it is checked at *)
CheckedRealTimeIndexMessage ==
    { ZeroRealTimeIndexMessage }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.indexLevel = one] : one \in Sample(8) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.pctgOfCapitalization = one] : one \in Sample(8) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.prctVarfromPrevClose = one] : one \in Sample(8) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.numTradedInstruments = one] : one \in Sample(2) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.indexLevelType = one] : one \in Sample(1) }
        \cup { [ZeroRealTimeIndexMessage EXCEPT !.indexPriceCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Statistics Message New Stats Group: 9 bytes                             *)
(***************************************************************************)

StatisticsMessageNewStatsGroup ==
    [ statsUpdateType  : Sample(1),
      statsUpdateValue : Sample(8) ]

EncodeStatisticsMessageNewStatsGroup(message) ==
    message.statsUpdateType
        \o message.statsUpdateValue

DecodeStatisticsMessageNewStatsGroup(bytes) ==
    LET statsUpdateType == ReadBytes(bytes, 1) IN IF ~statsUpdateType.ok THEN Fail ELSE
    LET statsUpdateValue == ReadBytes(statsUpdateType.rest, 8) IN IF ~statsUpdateValue.ok THEN Fail ELSE
    Ok([ statsUpdateType  |-> statsUpdateType.value,
         statsUpdateValue |-> statsUpdateValue.value ], statsUpdateValue.rest)

ZeroStatisticsMessageNewStatsGroup ==
    [ statsUpdateType  |-> [i \in 1 .. 1 |-> 0],
      statsUpdateValue |-> [i \in 1 .. 8 |-> 0] ]

(* Statistics Message New Stats Group at zero, then each field in turn at the values it is checked at *)
CheckedStatisticsMessageNewStatsGroup ==
    { ZeroStatisticsMessageNewStatsGroup }
        \cup { [ZeroStatisticsMessageNewStatsGroup EXCEPT !.statsUpdateType = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsMessageNewStatsGroup EXCEPT !.statsUpdateValue = one] : one \in Sample(8) }

(* A run of Statistics Message New Stats Group, written one after another *)
RECURSIVE EncodeStatisticsMessageNewStatsGroupList(_)
EncodeStatisticsMessageNewStatsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStatisticsMessageNewStatsGroup(Head(messages)) \o EncodeStatisticsMessageNewStatsGroupList(Tail(messages))

(* As many Statistics Message New Stats Group as the field that counts them says *)
RECURSIVE ReadStatisticsMessageNewStatsGroupList(_, _)
ReadStatisticsMessageNewStatsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStatisticsMessageNewStatsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStatisticsMessageNewStatsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Statistics Message New Stats Group of each kind, for the lists that carry them *)
OneStatisticsMessageNewStatsGroup == { ZeroStatisticsMessageNewStatsGroup }

(***************************************************************************)
(* Statistics Message New Stats Groups                                     *)
(***************************************************************************)

StatisticsMessageNewStatsGroups ==
    [ blockLengthUint8               : Sample(1),
      statisticsMessageNewStatsGroup : SampleLists(OneStatisticsMessageNewStatsGroup) ]

EncodeStatisticsMessageNewStatsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.statisticsMessageNewStatsGroup), 1)
        \o EncodeStatisticsMessageNewStatsGroupList(message.statisticsMessageNewStatsGroup)

DecodeStatisticsMessageNewStatsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET statisticsMessageNewStatsGroup == ReadStatisticsMessageNewStatsGroupList(numInGroup.rest, numInGroup.value) IN IF ~statisticsMessageNewStatsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8               |-> blockLengthUint8.value,
         statisticsMessageNewStatsGroup |-> statisticsMessageNewStatsGroup.value ], statisticsMessageNewStatsGroup.rest)

ZeroStatisticsMessageNewStatsGroups ==
    [ blockLengthUint8               |-> [i \in 1 .. 1 |-> 0],
      statisticsMessageNewStatsGroup |-> << >> ]

(* Statistics Message New Stats Groups at zero, then each field in turn at the values it is checked at *)
CheckedStatisticsMessageNewStatsGroups ==
    { ZeroStatisticsMessageNewStatsGroups }
        \cup { [ZeroStatisticsMessageNewStatsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsMessageNewStatsGroups EXCEPT !.statisticsMessageNewStatsGroup = one] : one \in SampleLists(OneStatisticsMessageNewStatsGroup) }

(***************************************************************************)
(* Statistics Message                                                      *)
(***************************************************************************)

StatisticsMessage ==
    [ mdSeqNum                        : Sample(8),
      rebroadcastIndicator            : Sample(1),
      symbolIndex                     : Sample(4),
      statisticsMessageNewStatsGroups : StatisticsMessageNewStatsGroups ]

EncodeStatisticsMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.symbolIndex
        \o EncodeStatisticsMessageNewStatsGroups(message.statisticsMessageNewStatsGroups)

DecodeStatisticsMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(rebroadcastIndicator.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET statisticsMessageNewStatsGroups == DecodeStatisticsMessageNewStatsGroups(symbolIndex.rest) IN IF ~statisticsMessageNewStatsGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                        |-> mdSeqNum.value,
         rebroadcastIndicator            |-> rebroadcastIndicator.value,
         symbolIndex                     |-> symbolIndex.value,
         statisticsMessageNewStatsGroups |-> statisticsMessageNewStatsGroups.value ], statisticsMessageNewStatsGroups.rest)

ZeroStatisticsMessage ==
    [ mdSeqNum                        |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator            |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                     |-> [i \in 1 .. 4 |-> 0],
      statisticsMessageNewStatsGroups |-> ZeroStatisticsMessageNewStatsGroups ]

(* Statistics Message at zero, then each field in turn at the values it is checked at *)
CheckedStatisticsMessage ==
    { ZeroStatisticsMessage }
        \cup { [ZeroStatisticsMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroStatisticsMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStatisticsMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroStatisticsMessage EXCEPT !.statisticsMessageNewStatsGroups = one] : one \in CheckedStatisticsMessageNewStatsGroups }

(***************************************************************************)
(* Index Summary Message: 126 bytes                                        *)
(***************************************************************************)

IndexSummaryMessage ==
    [ mdSeqNum                : Sample(8),
      rebroadcastIndicator    : Sample(1),
      emm                     : Sample(1),
      eventTime               : Sample(8),
      symbolIndex             : Sample(4),
      openingLevel            : Sample(8),
      openingTime             : Sample(8),
      confirmedReferenceLevel : Sample(8),
      confirmedReferenceTime  : Sample(8),
      closingReferenceLevel   : Sample(8),
      closingReferenceTime    : Sample(8),
      prctVarfromPrevClose    : Sample(8),
      highLevel               : Sample(8),
      highTime                : Sample(8),
      lowLevel                : Sample(8),
      lowTime                 : Sample(8),
      liquidationLevel        : Sample(8),
      liquidationTime         : Sample(8) ]

EncodeIndexSummaryMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emm
        \o message.eventTime
        \o message.symbolIndex
        \o message.openingLevel
        \o message.openingTime
        \o message.confirmedReferenceLevel
        \o message.confirmedReferenceTime
        \o message.closingReferenceLevel
        \o message.closingReferenceTime
        \o message.prctVarfromPrevClose
        \o message.highLevel
        \o message.highTime
        \o message.lowLevel
        \o message.lowTime
        \o message.liquidationLevel
        \o message.liquidationTime

DecodeIndexSummaryMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emm == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventTime == ReadBytes(emm.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(eventTime.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET openingLevel == ReadBytes(symbolIndex.rest, 8) IN IF ~openingLevel.ok THEN Fail ELSE
    LET openingTime == ReadBytes(openingLevel.rest, 8) IN IF ~openingTime.ok THEN Fail ELSE
    LET confirmedReferenceLevel == ReadBytes(openingTime.rest, 8) IN IF ~confirmedReferenceLevel.ok THEN Fail ELSE
    LET confirmedReferenceTime == ReadBytes(confirmedReferenceLevel.rest, 8) IN IF ~confirmedReferenceTime.ok THEN Fail ELSE
    LET closingReferenceLevel == ReadBytes(confirmedReferenceTime.rest, 8) IN IF ~closingReferenceLevel.ok THEN Fail ELSE
    LET closingReferenceTime == ReadBytes(closingReferenceLevel.rest, 8) IN IF ~closingReferenceTime.ok THEN Fail ELSE
    LET prctVarfromPrevClose == ReadBytes(closingReferenceTime.rest, 8) IN IF ~prctVarfromPrevClose.ok THEN Fail ELSE
    LET highLevel == ReadBytes(prctVarfromPrevClose.rest, 8) IN IF ~highLevel.ok THEN Fail ELSE
    LET highTime == ReadBytes(highLevel.rest, 8) IN IF ~highTime.ok THEN Fail ELSE
    LET lowLevel == ReadBytes(highTime.rest, 8) IN IF ~lowLevel.ok THEN Fail ELSE
    LET lowTime == ReadBytes(lowLevel.rest, 8) IN IF ~lowTime.ok THEN Fail ELSE
    LET liquidationLevel == ReadBytes(lowTime.rest, 8) IN IF ~liquidationLevel.ok THEN Fail ELSE
    LET liquidationTime == ReadBytes(liquidationLevel.rest, 8) IN IF ~liquidationTime.ok THEN Fail ELSE
    Ok([ mdSeqNum                |-> mdSeqNum.value,
         rebroadcastIndicator    |-> rebroadcastIndicator.value,
         emm                     |-> emm.value,
         eventTime               |-> eventTime.value,
         symbolIndex             |-> symbolIndex.value,
         openingLevel            |-> openingLevel.value,
         openingTime             |-> openingTime.value,
         confirmedReferenceLevel |-> confirmedReferenceLevel.value,
         confirmedReferenceTime  |-> confirmedReferenceTime.value,
         closingReferenceLevel   |-> closingReferenceLevel.value,
         closingReferenceTime    |-> closingReferenceTime.value,
         prctVarfromPrevClose    |-> prctVarfromPrevClose.value,
         highLevel               |-> highLevel.value,
         highTime                |-> highTime.value,
         lowLevel                |-> lowLevel.value,
         lowTime                 |-> lowTime.value,
         liquidationLevel        |-> liquidationLevel.value,
         liquidationTime         |-> liquidationTime.value ], liquidationTime.rest)

ZeroIndexSummaryMessage ==
    [ mdSeqNum                |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator    |-> [i \in 1 .. 1 |-> 0],
      emm                     |-> [i \in 1 .. 1 |-> 0],
      eventTime               |-> [i \in 1 .. 8 |-> 0],
      symbolIndex             |-> [i \in 1 .. 4 |-> 0],
      openingLevel            |-> [i \in 1 .. 8 |-> 0],
      openingTime             |-> [i \in 1 .. 8 |-> 0],
      confirmedReferenceLevel |-> [i \in 1 .. 8 |-> 0],
      confirmedReferenceTime  |-> [i \in 1 .. 8 |-> 0],
      closingReferenceLevel   |-> [i \in 1 .. 8 |-> 0],
      closingReferenceTime    |-> [i \in 1 .. 8 |-> 0],
      prctVarfromPrevClose    |-> [i \in 1 .. 8 |-> 0],
      highLevel               |-> [i \in 1 .. 8 |-> 0],
      highTime                |-> [i \in 1 .. 8 |-> 0],
      lowLevel                |-> [i \in 1 .. 8 |-> 0],
      lowTime                 |-> [i \in 1 .. 8 |-> 0],
      liquidationLevel        |-> [i \in 1 .. 8 |-> 0],
      liquidationTime         |-> [i \in 1 .. 8 |-> 0] ]

(* Index Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedIndexSummaryMessage ==
    { ZeroIndexSummaryMessage }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.openingLevel = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.openingTime = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.confirmedReferenceLevel = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.confirmedReferenceTime = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.closingReferenceLevel = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.closingReferenceTime = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.prctVarfromPrevClose = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.highLevel = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.highTime = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.lowLevel = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.lowTime = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.liquidationLevel = one] : one \in Sample(8) }
        \cup { [ZeroIndexSummaryMessage EXCEPT !.liquidationTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Strategy Standing Data Message Strategy Standing Datarep 1 Group: 17    *)
(* bytes                                                                   *)
(***************************************************************************)

StrategyStandingDataMessageStrategyStandingDatarep1Group ==
    [ legSymbolIndex : Sample(4),
      legPrice       : Sample(8),
      legRatio       : Sample(4),
      legBuySell     : Sample(1) ]

EncodeStrategyStandingDataMessageStrategyStandingDatarep1Group(message) ==
    message.legSymbolIndex
        \o message.legPrice
        \o message.legRatio
        \o message.legBuySell

DecodeStrategyStandingDataMessageStrategyStandingDatarep1Group(bytes) ==
    LET legSymbolIndex == ReadBytes(bytes, 4) IN IF ~legSymbolIndex.ok THEN Fail ELSE
    LET legPrice == ReadBytes(legSymbolIndex.rest, 8) IN IF ~legPrice.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legPrice.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legBuySell == ReadBytes(legRatio.rest, 1) IN IF ~legBuySell.ok THEN Fail ELSE
    Ok([ legSymbolIndex |-> legSymbolIndex.value,
         legPrice       |-> legPrice.value,
         legRatio       |-> legRatio.value,
         legBuySell     |-> legBuySell.value ], legBuySell.rest)

ZeroStrategyStandingDataMessageStrategyStandingDatarep1Group ==
    [ legSymbolIndex |-> [i \in 1 .. 4 |-> 0],
      legPrice       |-> [i \in 1 .. 8 |-> 0],
      legRatio       |-> [i \in 1 .. 4 |-> 0],
      legBuySell     |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Standing Data Message Strategy Standing Datarep 1 Group at zero, then each field in turn at the values it is checked at *)
CheckedStrategyStandingDataMessageStrategyStandingDatarep1Group ==
    { ZeroStrategyStandingDataMessageStrategyStandingDatarep1Group }
        \cup { [ZeroStrategyStandingDataMessageStrategyStandingDatarep1Group EXCEPT !.legSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroStrategyStandingDataMessageStrategyStandingDatarep1Group EXCEPT !.legPrice = one] : one \in Sample(8) }
        \cup { [ZeroStrategyStandingDataMessageStrategyStandingDatarep1Group EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroStrategyStandingDataMessageStrategyStandingDatarep1Group EXCEPT !.legBuySell = one] : one \in Sample(1) }

(* A run of Strategy Standing Data Message Strategy Standing Datarep 1 Group, written one after another *)
RECURSIVE EncodeStrategyStandingDataMessageStrategyStandingDatarep1GroupList(_)
EncodeStrategyStandingDataMessageStrategyStandingDatarep1GroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStrategyStandingDataMessageStrategyStandingDatarep1Group(Head(messages)) \o EncodeStrategyStandingDataMessageStrategyStandingDatarep1GroupList(Tail(messages))

(* As many Strategy Standing Data Message Strategy Standing Datarep 1 Group as the field that counts them says *)
RECURSIVE ReadStrategyStandingDataMessageStrategyStandingDatarep1GroupList(_, _)
ReadStrategyStandingDataMessageStrategyStandingDatarep1GroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStrategyStandingDataMessageStrategyStandingDatarep1Group(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStrategyStandingDataMessageStrategyStandingDatarep1GroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Strategy Standing Data Message Strategy Standing Datarep 1 Group of each kind, for the lists that carry them *)
OneStrategyStandingDataMessageStrategyStandingDatarep1Group == { ZeroStrategyStandingDataMessageStrategyStandingDatarep1Group }

(***************************************************************************)
(* Strategy Standing Data Message Strategy Standing Datarep 1 Groups       *)
(***************************************************************************)

StrategyStandingDataMessageStrategyStandingDatarep1Groups ==
    [ blockLengthUint8                                         : Sample(1),
      strategyStandingDataMessageStrategyStandingDatarep1Group : SampleLists(OneStrategyStandingDataMessageStrategyStandingDatarep1Group) ]

EncodeStrategyStandingDataMessageStrategyStandingDatarep1Groups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.strategyStandingDataMessageStrategyStandingDatarep1Group), 1)
        \o EncodeStrategyStandingDataMessageStrategyStandingDatarep1GroupList(message.strategyStandingDataMessageStrategyStandingDatarep1Group)

DecodeStrategyStandingDataMessageStrategyStandingDatarep1Groups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET strategyStandingDataMessageStrategyStandingDatarep1Group == ReadStrategyStandingDataMessageStrategyStandingDatarep1GroupList(numInGroup.rest, numInGroup.value) IN IF ~strategyStandingDataMessageStrategyStandingDatarep1Group.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                         |-> blockLengthUint8.value,
         strategyStandingDataMessageStrategyStandingDatarep1Group |-> strategyStandingDataMessageStrategyStandingDatarep1Group.value ], strategyStandingDataMessageStrategyStandingDatarep1Group.rest)

ZeroStrategyStandingDataMessageStrategyStandingDatarep1Groups ==
    [ blockLengthUint8                                         |-> [i \in 1 .. 1 |-> 0],
      strategyStandingDataMessageStrategyStandingDatarep1Group |-> << >> ]

(* Strategy Standing Data Message Strategy Standing Datarep 1 Groups at zero, then each field in turn at the values it is checked at *)
CheckedStrategyStandingDataMessageStrategyStandingDatarep1Groups ==
    { ZeroStrategyStandingDataMessageStrategyStandingDatarep1Groups }
        \cup { [ZeroStrategyStandingDataMessageStrategyStandingDatarep1Groups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroStrategyStandingDataMessageStrategyStandingDatarep1Groups EXCEPT !.strategyStandingDataMessageStrategyStandingDatarep1Group = one] : one \in SampleLists(OneStrategyStandingDataMessageStrategyStandingDatarep1Group) }

(***************************************************************************)
(* Strategy Standing Data Message                                          *)
(***************************************************************************)

StrategyStandingDataMessage ==
    [ mdSeqNum                                                  : Sample(8),
      rebroadcastIndicator                                      : Sample(1),
      emm                                                       : Sample(1),
      symbolIndex                                               : Sample(4),
      derivativesInstrumentTradingCode                          : Sample(18),
      exchangeCode                                              : Sample(1),
      maturityDate                                              : Sample(8),
      strategyCode                                              : Sample(1),
      contractSymbolIndex                                       : Sample(4),
      cfiOptional                                               : Sample(6),
      strategyStandingDataMessageStrategyStandingDatarep1Groups : StrategyStandingDataMessageStrategyStandingDatarep1Groups ]

EncodeStrategyStandingDataMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emm
        \o message.symbolIndex
        \o message.derivativesInstrumentTradingCode
        \o message.exchangeCode
        \o message.maturityDate
        \o message.strategyCode
        \o message.contractSymbolIndex
        \o message.cfiOptional
        \o EncodeStrategyStandingDataMessageStrategyStandingDatarep1Groups(message.strategyStandingDataMessageStrategyStandingDatarep1Groups)

DecodeStrategyStandingDataMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emm == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(emm.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET derivativesInstrumentTradingCode == ReadBytes(symbolIndex.rest, 18) IN IF ~derivativesInstrumentTradingCode.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(derivativesInstrumentTradingCode.rest, 1) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(exchangeCode.rest, 8) IN IF ~maturityDate.ok THEN Fail ELSE
    LET strategyCode == ReadBytes(maturityDate.rest, 1) IN IF ~strategyCode.ok THEN Fail ELSE
    LET contractSymbolIndex == ReadBytes(strategyCode.rest, 4) IN IF ~contractSymbolIndex.ok THEN Fail ELSE
    LET cfiOptional == ReadBytes(contractSymbolIndex.rest, 6) IN IF ~cfiOptional.ok THEN Fail ELSE
    LET strategyStandingDataMessageStrategyStandingDatarep1Groups == DecodeStrategyStandingDataMessageStrategyStandingDatarep1Groups(cfiOptional.rest) IN IF ~strategyStandingDataMessageStrategyStandingDatarep1Groups.ok THEN Fail ELSE
    Ok([ mdSeqNum                                                  |-> mdSeqNum.value,
         rebroadcastIndicator                                      |-> rebroadcastIndicator.value,
         emm                                                       |-> emm.value,
         symbolIndex                                               |-> symbolIndex.value,
         derivativesInstrumentTradingCode                          |-> derivativesInstrumentTradingCode.value,
         exchangeCode                                              |-> exchangeCode.value,
         maturityDate                                              |-> maturityDate.value,
         strategyCode                                              |-> strategyCode.value,
         contractSymbolIndex                                       |-> contractSymbolIndex.value,
         cfiOptional                                               |-> cfiOptional.value,
         strategyStandingDataMessageStrategyStandingDatarep1Groups |-> strategyStandingDataMessageStrategyStandingDatarep1Groups.value ], strategyStandingDataMessageStrategyStandingDatarep1Groups.rest)

ZeroStrategyStandingDataMessage ==
    [ mdSeqNum                                                  |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator                                      |-> [i \in 1 .. 1 |-> 0],
      emm                                                       |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                                               |-> [i \in 1 .. 4 |-> 0],
      derivativesInstrumentTradingCode                          |-> [i \in 1 .. 18 |-> 0],
      exchangeCode                                              |-> [i \in 1 .. 1 |-> 0],
      maturityDate                                              |-> [i \in 1 .. 8 |-> 0],
      strategyCode                                              |-> [i \in 1 .. 1 |-> 0],
      contractSymbolIndex                                       |-> [i \in 1 .. 4 |-> 0],
      cfiOptional                                               |-> [i \in 1 .. 6 |-> 0],
      strategyStandingDataMessageStrategyStandingDatarep1Groups |-> ZeroStrategyStandingDataMessageStrategyStandingDatarep1Groups ]

(* Strategy Standing Data Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyStandingDataMessage ==
    { ZeroStrategyStandingDataMessage }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.derivativesInstrumentTradingCode = one] : one \in Sample(18) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.exchangeCode = one] : one \in Sample(1) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.maturityDate = one] : one \in Sample(8) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.strategyCode = one] : one \in Sample(1) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.contractSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.cfiOptional = one] : one \in Sample(6) }
        \cup { [ZeroStrategyStandingDataMessage EXCEPT !.strategyStandingDataMessageStrategyStandingDatarep1Groups = one] : one \in CheckedStrategyStandingDataMessageStrategyStandingDatarep1Groups }

(***************************************************************************)
(* Contract Standing Data Message Contract Em M Properties Group: 27 bytes *)
(***************************************************************************)

ContractStandingDataMessageContractEmMPropertiesGroup ==
    [ emmOptional        : Sample(1),
      tickSizeIndexId    : Sample(2),
      patternId          : Sample(2),
      lotSizeOptional    : Sample(8),
      strategyAuthorized : Sample(8),
      dynamicCollarLogic : Sample(1),
      collarMaxUnhaltNb  : Sample(1),
      collarUnhaltDelay  : Sample(4) ]

EncodeContractStandingDataMessageContractEmMPropertiesGroup(message) ==
    message.emmOptional
        \o message.tickSizeIndexId
        \o message.patternId
        \o message.lotSizeOptional
        \o message.strategyAuthorized
        \o message.dynamicCollarLogic
        \o message.collarMaxUnhaltNb
        \o message.collarUnhaltDelay

DecodeContractStandingDataMessageContractEmMPropertiesGroup(bytes) ==
    LET emmOptional == ReadBytes(bytes, 1) IN IF ~emmOptional.ok THEN Fail ELSE
    LET tickSizeIndexId == ReadBytes(emmOptional.rest, 2) IN IF ~tickSizeIndexId.ok THEN Fail ELSE
    LET patternId == ReadBytes(tickSizeIndexId.rest, 2) IN IF ~patternId.ok THEN Fail ELSE
    LET lotSizeOptional == ReadBytes(patternId.rest, 8) IN IF ~lotSizeOptional.ok THEN Fail ELSE
    LET strategyAuthorized == ReadBytes(lotSizeOptional.rest, 8) IN IF ~strategyAuthorized.ok THEN Fail ELSE
    LET dynamicCollarLogic == ReadBytes(strategyAuthorized.rest, 1) IN IF ~dynamicCollarLogic.ok THEN Fail ELSE
    LET collarMaxUnhaltNb == ReadBytes(dynamicCollarLogic.rest, 1) IN IF ~collarMaxUnhaltNb.ok THEN Fail ELSE
    LET collarUnhaltDelay == ReadBytes(collarMaxUnhaltNb.rest, 4) IN IF ~collarUnhaltDelay.ok THEN Fail ELSE
    Ok([ emmOptional        |-> emmOptional.value,
         tickSizeIndexId    |-> tickSizeIndexId.value,
         patternId          |-> patternId.value,
         lotSizeOptional    |-> lotSizeOptional.value,
         strategyAuthorized |-> strategyAuthorized.value,
         dynamicCollarLogic |-> dynamicCollarLogic.value,
         collarMaxUnhaltNb  |-> collarMaxUnhaltNb.value,
         collarUnhaltDelay  |-> collarUnhaltDelay.value ], collarUnhaltDelay.rest)

ZeroContractStandingDataMessageContractEmMPropertiesGroup ==
    [ emmOptional        |-> [i \in 1 .. 1 |-> 0],
      tickSizeIndexId    |-> [i \in 1 .. 2 |-> 0],
      patternId          |-> [i \in 1 .. 2 |-> 0],
      lotSizeOptional    |-> [i \in 1 .. 8 |-> 0],
      strategyAuthorized |-> [i \in 1 .. 8 |-> 0],
      dynamicCollarLogic |-> [i \in 1 .. 1 |-> 0],
      collarMaxUnhaltNb  |-> [i \in 1 .. 1 |-> 0],
      collarUnhaltDelay  |-> [i \in 1 .. 4 |-> 0] ]

(* Contract Standing Data Message Contract Em M Properties Group at zero, then each field in turn at the values it is checked at *)
CheckedContractStandingDataMessageContractEmMPropertiesGroup ==
    { ZeroContractStandingDataMessageContractEmMPropertiesGroup }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroup EXCEPT !.emmOptional = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroup EXCEPT !.tickSizeIndexId = one] : one \in Sample(2) }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroup EXCEPT !.patternId = one] : one \in Sample(2) }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroup EXCEPT !.lotSizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroup EXCEPT !.strategyAuthorized = one] : one \in Sample(8) }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroup EXCEPT !.dynamicCollarLogic = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroup EXCEPT !.collarMaxUnhaltNb = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroup EXCEPT !.collarUnhaltDelay = one] : one \in Sample(4) }

(* A run of Contract Standing Data Message Contract Em M Properties Group, written one after another *)
RECURSIVE EncodeContractStandingDataMessageContractEmMPropertiesGroupList(_)
EncodeContractStandingDataMessageContractEmMPropertiesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeContractStandingDataMessageContractEmMPropertiesGroup(Head(messages)) \o EncodeContractStandingDataMessageContractEmMPropertiesGroupList(Tail(messages))

(* As many Contract Standing Data Message Contract Em M Properties Group as the field that counts them says *)
RECURSIVE ReadContractStandingDataMessageContractEmMPropertiesGroupList(_, _)
ReadContractStandingDataMessageContractEmMPropertiesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeContractStandingDataMessageContractEmMPropertiesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadContractStandingDataMessageContractEmMPropertiesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Contract Standing Data Message Contract Em M Properties Group of each kind, for the lists that carry them *)
OneContractStandingDataMessageContractEmMPropertiesGroup == { ZeroContractStandingDataMessageContractEmMPropertiesGroup }

(***************************************************************************)
(* Contract Standing Data Message Contract Em M Properties Groups          *)
(***************************************************************************)

ContractStandingDataMessageContractEmMPropertiesGroups ==
    [ blockLengthUint8                                      : Sample(1),
      contractStandingDataMessageContractEmMPropertiesGroup : SampleLists(OneContractStandingDataMessageContractEmMPropertiesGroup) ]

EncodeContractStandingDataMessageContractEmMPropertiesGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.contractStandingDataMessageContractEmMPropertiesGroup), 1)
        \o EncodeContractStandingDataMessageContractEmMPropertiesGroupList(message.contractStandingDataMessageContractEmMPropertiesGroup)

DecodeContractStandingDataMessageContractEmMPropertiesGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET contractStandingDataMessageContractEmMPropertiesGroup == ReadContractStandingDataMessageContractEmMPropertiesGroupList(numInGroup.rest, numInGroup.value) IN IF ~contractStandingDataMessageContractEmMPropertiesGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                      |-> blockLengthUint8.value,
         contractStandingDataMessageContractEmMPropertiesGroup |-> contractStandingDataMessageContractEmMPropertiesGroup.value ], contractStandingDataMessageContractEmMPropertiesGroup.rest)

ZeroContractStandingDataMessageContractEmMPropertiesGroups ==
    [ blockLengthUint8                                      |-> [i \in 1 .. 1 |-> 0],
      contractStandingDataMessageContractEmMPropertiesGroup |-> << >> ]

(* Contract Standing Data Message Contract Em M Properties Groups at zero, then each field in turn at the values it is checked at *)
CheckedContractStandingDataMessageContractEmMPropertiesGroups ==
    { ZeroContractStandingDataMessageContractEmMPropertiesGroups }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessageContractEmMPropertiesGroups EXCEPT !.contractStandingDataMessageContractEmMPropertiesGroup = one] : one \in SampleLists(OneContractStandingDataMessageContractEmMPropertiesGroup) }

(***************************************************************************)
(* Contract Standing Data Message                                          *)
(***************************************************************************)

ContractStandingDataMessage ==
    [ mdSeqNum                                               : Sample(8),
      rebroadcastIndicator                                   : Sample(1),
      symbolIndex                                            : Sample(4),
      optiqSegment                                           : Sample(1),
      partitionId                                            : Sample(2),
      contractEventDate                                      : Sample(2),
      exchangeCode                                           : Sample(1),
      exerStyle                                              : Sample(1),
      contractName                                           : Sample(60),
      contractType                                           : Sample(1),
      underlyingType                                         : Sample(1),
      priceDecimalsOptional                                  : Sample(1),
      quantityDecimals                                       : Sample(1),
      amountDecimals                                         : Sample(1),
      ratioDecimalsOptional                                  : Sample(1),
      mainDepositary                                         : Sample(5),
      mic                                                    : Sample(4),
      countryOfExchange                                      : Sample(3),
      productCode                                            : Sample(4),
      underlyingMic                                          : Sample(4),
      underlyingIsinCode                                     : Sample(12),
      underlyingExpiry                                       : Sample(4),
      orderTypeRules                                         : Sample(2),
      settlementMethod                                       : Sample(1),
      tradingCurrency                                        : Sample(3),
      strikePriceDecimalsRatio                               : Sample(1),
      mmProtections                                          : Sample(1),
      contractTradingType                                    : Sample(1),
      instUnitExp                                            : Sample(1),
      underlyingSubtype                                      : Sample(1),
      motherStockIsin                                        : Sample(12),
      settlementTickSize                                     : Sample(8),
      edspTickSize                                           : Sample(8),
      underlyingSymbolIndex                                  : Sample(4),
      tradingPolicy                                          : Sample(1),
      referenceSpreadTableId                                 : Sample(2),
      derivativesMarketModel                                 : Sample(1),
      tradingUnit                                            : Sample(8),
      referencePriceOriginInOpeningCall                      : Sample(1),
      referencePriceOriginInContinuous                       : Sample(1),
      referencePriceOriginInTradingInterruption              : Sample(1),
      collarExpansionFactor                                  : Sample(1),
      mifidiiLiquidFlag                                      : Sample(1),
      pricingAlgorithm                                       : Sample(1),
      lotMultiplier                                          : Sample(8),
      contractStandingDataMessageContractEmMPropertiesGroups : ContractStandingDataMessageContractEmMPropertiesGroups ]

EncodeContractStandingDataMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.symbolIndex
        \o message.optiqSegment
        \o message.partitionId
        \o message.contractEventDate
        \o message.exchangeCode
        \o message.exerStyle
        \o message.contractName
        \o message.contractType
        \o message.underlyingType
        \o message.priceDecimalsOptional
        \o message.quantityDecimals
        \o message.amountDecimals
        \o message.ratioDecimalsOptional
        \o message.mainDepositary
        \o message.mic
        \o message.countryOfExchange
        \o message.productCode
        \o message.underlyingMic
        \o message.underlyingIsinCode
        \o message.underlyingExpiry
        \o message.orderTypeRules
        \o message.settlementMethod
        \o message.tradingCurrency
        \o message.strikePriceDecimalsRatio
        \o message.mmProtections
        \o message.contractTradingType
        \o message.instUnitExp
        \o message.underlyingSubtype
        \o message.motherStockIsin
        \o message.settlementTickSize
        \o message.edspTickSize
        \o message.underlyingSymbolIndex
        \o message.tradingPolicy
        \o message.referenceSpreadTableId
        \o message.derivativesMarketModel
        \o message.tradingUnit
        \o message.referencePriceOriginInOpeningCall
        \o message.referencePriceOriginInContinuous
        \o message.referencePriceOriginInTradingInterruption
        \o message.collarExpansionFactor
        \o message.mifidiiLiquidFlag
        \o message.pricingAlgorithm
        \o message.lotMultiplier
        \o EncodeContractStandingDataMessageContractEmMPropertiesGroups(message.contractStandingDataMessageContractEmMPropertiesGroups)

DecodeContractStandingDataMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(rebroadcastIndicator.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET optiqSegment == ReadBytes(symbolIndex.rest, 1) IN IF ~optiqSegment.ok THEN Fail ELSE
    LET partitionId == ReadBytes(optiqSegment.rest, 2) IN IF ~partitionId.ok THEN Fail ELSE
    LET contractEventDate == ReadBytes(partitionId.rest, 2) IN IF ~contractEventDate.ok THEN Fail ELSE
    LET exchangeCode == ReadBytes(contractEventDate.rest, 1) IN IF ~exchangeCode.ok THEN Fail ELSE
    LET exerStyle == ReadBytes(exchangeCode.rest, 1) IN IF ~exerStyle.ok THEN Fail ELSE
    LET contractName == ReadBytes(exerStyle.rest, 60) IN IF ~contractName.ok THEN Fail ELSE
    LET contractType == ReadBytes(contractName.rest, 1) IN IF ~contractType.ok THEN Fail ELSE
    LET underlyingType == ReadBytes(contractType.rest, 1) IN IF ~underlyingType.ok THEN Fail ELSE
    LET priceDecimalsOptional == ReadBytes(underlyingType.rest, 1) IN IF ~priceDecimalsOptional.ok THEN Fail ELSE
    LET quantityDecimals == ReadBytes(priceDecimalsOptional.rest, 1) IN IF ~quantityDecimals.ok THEN Fail ELSE
    LET amountDecimals == ReadBytes(quantityDecimals.rest, 1) IN IF ~amountDecimals.ok THEN Fail ELSE
    LET ratioDecimalsOptional == ReadBytes(amountDecimals.rest, 1) IN IF ~ratioDecimalsOptional.ok THEN Fail ELSE
    LET mainDepositary == ReadBytes(ratioDecimalsOptional.rest, 5) IN IF ~mainDepositary.ok THEN Fail ELSE
    LET mic == ReadBytes(mainDepositary.rest, 4) IN IF ~mic.ok THEN Fail ELSE
    LET countryOfExchange == ReadBytes(mic.rest, 3) IN IF ~countryOfExchange.ok THEN Fail ELSE
    LET productCode == ReadBytes(countryOfExchange.rest, 4) IN IF ~productCode.ok THEN Fail ELSE
    LET underlyingMic == ReadBytes(productCode.rest, 4) IN IF ~underlyingMic.ok THEN Fail ELSE
    LET underlyingIsinCode == ReadBytes(underlyingMic.rest, 12) IN IF ~underlyingIsinCode.ok THEN Fail ELSE
    LET underlyingExpiry == ReadBytes(underlyingIsinCode.rest, 4) IN IF ~underlyingExpiry.ok THEN Fail ELSE
    LET orderTypeRules == ReadBytes(underlyingExpiry.rest, 2) IN IF ~orderTypeRules.ok THEN Fail ELSE
    LET settlementMethod == ReadBytes(orderTypeRules.rest, 1) IN IF ~settlementMethod.ok THEN Fail ELSE
    LET tradingCurrency == ReadBytes(settlementMethod.rest, 3) IN IF ~tradingCurrency.ok THEN Fail ELSE
    LET strikePriceDecimalsRatio == ReadBytes(tradingCurrency.rest, 1) IN IF ~strikePriceDecimalsRatio.ok THEN Fail ELSE
    LET mmProtections == ReadBytes(strikePriceDecimalsRatio.rest, 1) IN IF ~mmProtections.ok THEN Fail ELSE
    LET contractTradingType == ReadBytes(mmProtections.rest, 1) IN IF ~contractTradingType.ok THEN Fail ELSE
    LET instUnitExp == ReadBytes(contractTradingType.rest, 1) IN IF ~instUnitExp.ok THEN Fail ELSE
    LET underlyingSubtype == ReadBytes(instUnitExp.rest, 1) IN IF ~underlyingSubtype.ok THEN Fail ELSE
    LET motherStockIsin == ReadBytes(underlyingSubtype.rest, 12) IN IF ~motherStockIsin.ok THEN Fail ELSE
    LET settlementTickSize == ReadBytes(motherStockIsin.rest, 8) IN IF ~settlementTickSize.ok THEN Fail ELSE
    LET edspTickSize == ReadBytes(settlementTickSize.rest, 8) IN IF ~edspTickSize.ok THEN Fail ELSE
    LET underlyingSymbolIndex == ReadBytes(edspTickSize.rest, 4) IN IF ~underlyingSymbolIndex.ok THEN Fail ELSE
    LET tradingPolicy == ReadBytes(underlyingSymbolIndex.rest, 1) IN IF ~tradingPolicy.ok THEN Fail ELSE
    LET referenceSpreadTableId == ReadBytes(tradingPolicy.rest, 2) IN IF ~referenceSpreadTableId.ok THEN Fail ELSE
    LET derivativesMarketModel == ReadBytes(referenceSpreadTableId.rest, 1) IN IF ~derivativesMarketModel.ok THEN Fail ELSE
    LET tradingUnit == ReadBytes(derivativesMarketModel.rest, 8) IN IF ~tradingUnit.ok THEN Fail ELSE
    LET referencePriceOriginInOpeningCall == ReadBytes(tradingUnit.rest, 1) IN IF ~referencePriceOriginInOpeningCall.ok THEN Fail ELSE
    LET referencePriceOriginInContinuous == ReadBytes(referencePriceOriginInOpeningCall.rest, 1) IN IF ~referencePriceOriginInContinuous.ok THEN Fail ELSE
    LET referencePriceOriginInTradingInterruption == ReadBytes(referencePriceOriginInContinuous.rest, 1) IN IF ~referencePriceOriginInTradingInterruption.ok THEN Fail ELSE
    LET collarExpansionFactor == ReadBytes(referencePriceOriginInTradingInterruption.rest, 1) IN IF ~collarExpansionFactor.ok THEN Fail ELSE
    LET mifidiiLiquidFlag == ReadBytes(collarExpansionFactor.rest, 1) IN IF ~mifidiiLiquidFlag.ok THEN Fail ELSE
    LET pricingAlgorithm == ReadBytes(mifidiiLiquidFlag.rest, 1) IN IF ~pricingAlgorithm.ok THEN Fail ELSE
    LET lotMultiplier == ReadBytes(pricingAlgorithm.rest, 8) IN IF ~lotMultiplier.ok THEN Fail ELSE
    LET contractStandingDataMessageContractEmMPropertiesGroups == DecodeContractStandingDataMessageContractEmMPropertiesGroups(lotMultiplier.rest) IN IF ~contractStandingDataMessageContractEmMPropertiesGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                                               |-> mdSeqNum.value,
         rebroadcastIndicator                                   |-> rebroadcastIndicator.value,
         symbolIndex                                            |-> symbolIndex.value,
         optiqSegment                                           |-> optiqSegment.value,
         partitionId                                            |-> partitionId.value,
         contractEventDate                                      |-> contractEventDate.value,
         exchangeCode                                           |-> exchangeCode.value,
         exerStyle                                              |-> exerStyle.value,
         contractName                                           |-> contractName.value,
         contractType                                           |-> contractType.value,
         underlyingType                                         |-> underlyingType.value,
         priceDecimalsOptional                                  |-> priceDecimalsOptional.value,
         quantityDecimals                                       |-> quantityDecimals.value,
         amountDecimals                                         |-> amountDecimals.value,
         ratioDecimalsOptional                                  |-> ratioDecimalsOptional.value,
         mainDepositary                                         |-> mainDepositary.value,
         mic                                                    |-> mic.value,
         countryOfExchange                                      |-> countryOfExchange.value,
         productCode                                            |-> productCode.value,
         underlyingMic                                          |-> underlyingMic.value,
         underlyingIsinCode                                     |-> underlyingIsinCode.value,
         underlyingExpiry                                       |-> underlyingExpiry.value,
         orderTypeRules                                         |-> orderTypeRules.value,
         settlementMethod                                       |-> settlementMethod.value,
         tradingCurrency                                        |-> tradingCurrency.value,
         strikePriceDecimalsRatio                               |-> strikePriceDecimalsRatio.value,
         mmProtections                                          |-> mmProtections.value,
         contractTradingType                                    |-> contractTradingType.value,
         instUnitExp                                            |-> instUnitExp.value,
         underlyingSubtype                                      |-> underlyingSubtype.value,
         motherStockIsin                                        |-> motherStockIsin.value,
         settlementTickSize                                     |-> settlementTickSize.value,
         edspTickSize                                           |-> edspTickSize.value,
         underlyingSymbolIndex                                  |-> underlyingSymbolIndex.value,
         tradingPolicy                                          |-> tradingPolicy.value,
         referenceSpreadTableId                                 |-> referenceSpreadTableId.value,
         derivativesMarketModel                                 |-> derivativesMarketModel.value,
         tradingUnit                                            |-> tradingUnit.value,
         referencePriceOriginInOpeningCall                      |-> referencePriceOriginInOpeningCall.value,
         referencePriceOriginInContinuous                       |-> referencePriceOriginInContinuous.value,
         referencePriceOriginInTradingInterruption              |-> referencePriceOriginInTradingInterruption.value,
         collarExpansionFactor                                  |-> collarExpansionFactor.value,
         mifidiiLiquidFlag                                      |-> mifidiiLiquidFlag.value,
         pricingAlgorithm                                       |-> pricingAlgorithm.value,
         lotMultiplier                                          |-> lotMultiplier.value,
         contractStandingDataMessageContractEmMPropertiesGroups |-> contractStandingDataMessageContractEmMPropertiesGroups.value ], contractStandingDataMessageContractEmMPropertiesGroups.rest)

ZeroContractStandingDataMessage ==
    [ mdSeqNum                                               |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator                                   |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                                            |-> [i \in 1 .. 4 |-> 0],
      optiqSegment                                           |-> [i \in 1 .. 1 |-> 0],
      partitionId                                            |-> [i \in 1 .. 2 |-> 0],
      contractEventDate                                      |-> [i \in 1 .. 2 |-> 0],
      exchangeCode                                           |-> [i \in 1 .. 1 |-> 0],
      exerStyle                                              |-> [i \in 1 .. 1 |-> 0],
      contractName                                           |-> [i \in 1 .. 60 |-> 0],
      contractType                                           |-> [i \in 1 .. 1 |-> 0],
      underlyingType                                         |-> [i \in 1 .. 1 |-> 0],
      priceDecimalsOptional                                  |-> [i \in 1 .. 1 |-> 0],
      quantityDecimals                                       |-> [i \in 1 .. 1 |-> 0],
      amountDecimals                                         |-> [i \in 1 .. 1 |-> 0],
      ratioDecimalsOptional                                  |-> [i \in 1 .. 1 |-> 0],
      mainDepositary                                         |-> [i \in 1 .. 5 |-> 0],
      mic                                                    |-> [i \in 1 .. 4 |-> 0],
      countryOfExchange                                      |-> [i \in 1 .. 3 |-> 0],
      productCode                                            |-> [i \in 1 .. 4 |-> 0],
      underlyingMic                                          |-> [i \in 1 .. 4 |-> 0],
      underlyingIsinCode                                     |-> [i \in 1 .. 12 |-> 0],
      underlyingExpiry                                       |-> [i \in 1 .. 4 |-> 0],
      orderTypeRules                                         |-> [i \in 1 .. 2 |-> 0],
      settlementMethod                                       |-> [i \in 1 .. 1 |-> 0],
      tradingCurrency                                        |-> [i \in 1 .. 3 |-> 0],
      strikePriceDecimalsRatio                               |-> [i \in 1 .. 1 |-> 0],
      mmProtections                                          |-> [i \in 1 .. 1 |-> 0],
      contractTradingType                                    |-> [i \in 1 .. 1 |-> 0],
      instUnitExp                                            |-> [i \in 1 .. 1 |-> 0],
      underlyingSubtype                                      |-> [i \in 1 .. 1 |-> 0],
      motherStockIsin                                        |-> [i \in 1 .. 12 |-> 0],
      settlementTickSize                                     |-> [i \in 1 .. 8 |-> 0],
      edspTickSize                                           |-> [i \in 1 .. 8 |-> 0],
      underlyingSymbolIndex                                  |-> [i \in 1 .. 4 |-> 0],
      tradingPolicy                                          |-> [i \in 1 .. 1 |-> 0],
      referenceSpreadTableId                                 |-> [i \in 1 .. 2 |-> 0],
      derivativesMarketModel                                 |-> [i \in 1 .. 1 |-> 0],
      tradingUnit                                            |-> [i \in 1 .. 8 |-> 0],
      referencePriceOriginInOpeningCall                      |-> [i \in 1 .. 1 |-> 0],
      referencePriceOriginInContinuous                       |-> [i \in 1 .. 1 |-> 0],
      referencePriceOriginInTradingInterruption              |-> [i \in 1 .. 1 |-> 0],
      collarExpansionFactor                                  |-> [i \in 1 .. 1 |-> 0],
      mifidiiLiquidFlag                                      |-> [i \in 1 .. 1 |-> 0],
      pricingAlgorithm                                       |-> [i \in 1 .. 1 |-> 0],
      lotMultiplier                                          |-> [i \in 1 .. 8 |-> 0],
      contractStandingDataMessageContractEmMPropertiesGroups |-> ZeroContractStandingDataMessageContractEmMPropertiesGroups ]

(* Contract Standing Data Message at zero, then each field in turn at the values it is checked at *)
CheckedContractStandingDataMessage ==
    { ZeroContractStandingDataMessage }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.optiqSegment = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.partitionId = one] : one \in Sample(2) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.contractEventDate = one] : one \in Sample(2) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.exchangeCode = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.exerStyle = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.contractName = one] : one \in Sample(60) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.contractType = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.underlyingType = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.priceDecimalsOptional = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.quantityDecimals = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.amountDecimals = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.ratioDecimalsOptional = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.mainDepositary = one] : one \in Sample(5) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.mic = one] : one \in Sample(4) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.countryOfExchange = one] : one \in Sample(3) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.productCode = one] : one \in Sample(4) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.underlyingMic = one] : one \in Sample(4) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.underlyingIsinCode = one] : one \in Sample(12) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.underlyingExpiry = one] : one \in Sample(4) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.orderTypeRules = one] : one \in Sample(2) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.settlementMethod = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.tradingCurrency = one] : one \in Sample(3) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.strikePriceDecimalsRatio = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.mmProtections = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.contractTradingType = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.instUnitExp = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.underlyingSubtype = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.motherStockIsin = one] : one \in Sample(12) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.settlementTickSize = one] : one \in Sample(8) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.edspTickSize = one] : one \in Sample(8) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.underlyingSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.tradingPolicy = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.referenceSpreadTableId = one] : one \in Sample(2) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.derivativesMarketModel = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.tradingUnit = one] : one \in Sample(8) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.referencePriceOriginInOpeningCall = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.referencePriceOriginInContinuous = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.referencePriceOriginInTradingInterruption = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.collarExpansionFactor = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.mifidiiLiquidFlag = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.pricingAlgorithm = one] : one \in Sample(1) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.lotMultiplier = one] : one \in Sample(8) }
        \cup { [ZeroContractStandingDataMessage EXCEPT !.contractStandingDataMessageContractEmMPropertiesGroups = one] : one \in CheckedContractStandingDataMessageContractEmMPropertiesGroups }

(***************************************************************************)
(* Outright Standing Data Message Outright Rep Group: 1 bytes              *)
(***************************************************************************)

OutrightStandingDataMessageOutrightRepGroup ==
    [ emm : Sample(1) ]

EncodeOutrightStandingDataMessageOutrightRepGroup(message) ==
    message.emm

DecodeOutrightStandingDataMessageOutrightRepGroup(bytes) ==
    LET emm == ReadBytes(bytes, 1) IN IF ~emm.ok THEN Fail ELSE
    Ok([ emm |-> emm.value ], emm.rest)

ZeroOutrightStandingDataMessageOutrightRepGroup ==
    [ emm |-> [i \in 1 .. 1 |-> 0] ]

(* Outright Standing Data Message Outright Rep Group at zero, then each field in turn at the values it is checked at *)
CheckedOutrightStandingDataMessageOutrightRepGroup ==
    { ZeroOutrightStandingDataMessageOutrightRepGroup }
        \cup { [ZeroOutrightStandingDataMessageOutrightRepGroup EXCEPT !.emm = one] : one \in Sample(1) }

(* A run of Outright Standing Data Message Outright Rep Group, written one after another *)
RECURSIVE EncodeOutrightStandingDataMessageOutrightRepGroupList(_)
EncodeOutrightStandingDataMessageOutrightRepGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOutrightStandingDataMessageOutrightRepGroup(Head(messages)) \o EncodeOutrightStandingDataMessageOutrightRepGroupList(Tail(messages))

(* As many Outright Standing Data Message Outright Rep Group as the field that counts them says *)
RECURSIVE ReadOutrightStandingDataMessageOutrightRepGroupList(_, _)
ReadOutrightStandingDataMessageOutrightRepGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOutrightStandingDataMessageOutrightRepGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOutrightStandingDataMessageOutrightRepGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Outright Standing Data Message Outright Rep Group of each kind, for the lists that carry them *)
OneOutrightStandingDataMessageOutrightRepGroup == { ZeroOutrightStandingDataMessageOutrightRepGroup }

(***************************************************************************)
(* Outright Standing Data Message Outright Rep Groups                      *)
(***************************************************************************)

OutrightStandingDataMessageOutrightRepGroups ==
    [ blockLengthUint8                            : Sample(1),
      outrightStandingDataMessageOutrightRepGroup : SampleLists(OneOutrightStandingDataMessageOutrightRepGroup) ]

EncodeOutrightStandingDataMessageOutrightRepGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.outrightStandingDataMessageOutrightRepGroup), 1)
        \o EncodeOutrightStandingDataMessageOutrightRepGroupList(message.outrightStandingDataMessageOutrightRepGroup)

DecodeOutrightStandingDataMessageOutrightRepGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET outrightStandingDataMessageOutrightRepGroup == ReadOutrightStandingDataMessageOutrightRepGroupList(numInGroup.rest, numInGroup.value) IN IF ~outrightStandingDataMessageOutrightRepGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                            |-> blockLengthUint8.value,
         outrightStandingDataMessageOutrightRepGroup |-> outrightStandingDataMessageOutrightRepGroup.value ], outrightStandingDataMessageOutrightRepGroup.rest)

ZeroOutrightStandingDataMessageOutrightRepGroups ==
    [ blockLengthUint8                            |-> [i \in 1 .. 1 |-> 0],
      outrightStandingDataMessageOutrightRepGroup |-> << >> ]

(* Outright Standing Data Message Outright Rep Groups at zero, then each field in turn at the values it is checked at *)
CheckedOutrightStandingDataMessageOutrightRepGroups ==
    { ZeroOutrightStandingDataMessageOutrightRepGroups }
        \cup { [ZeroOutrightStandingDataMessageOutrightRepGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroOutrightStandingDataMessageOutrightRepGroups EXCEPT !.outrightStandingDataMessageOutrightRepGroup = one] : one \in SampleLists(OneOutrightStandingDataMessageOutrightRepGroup) }

(***************************************************************************)
(* Outright Standing Data Message                                          *)
(***************************************************************************)

OutrightStandingDataMessage ==
    [ mdSeqNum                                     : Sample(8),
      rebroadcastIndicator                         : Sample(1),
      symbolIndex                                  : Sample(4),
      contractSymbolIndex                          : Sample(4),
      instrumentEventDate                          : Sample(2),
      isinCode                                     : Sample(12),
      cfiOptional                                  : Sample(6),
      maturityDate                                 : Sample(8),
      lotSize                                      : Sample(8),
      strikePrice                                  : Sample(8),
      lastTradingDate                              : Sample(2),
      daysToExpiry                                 : Sample(2),
      derivativesInstrumentTradingCodeOptional     : Sample(18),
      derivativesInstrumentType                    : Sample(1),
      expiryCycleType                              : Sample(1),
      underlyingDerivativesInstrumentTradingCode   : Sample(18),
      underlyingSymbolIndex                        : Sample(4),
      tradingUnit                                  : Sample(8),
      lotMultiplier                                : Sample(8),
      expirationDate                               : Sample(2),
      outrightStandingDataMessageOutrightRepGroups : OutrightStandingDataMessageOutrightRepGroups ]

EncodeOutrightStandingDataMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.symbolIndex
        \o message.contractSymbolIndex
        \o message.instrumentEventDate
        \o message.isinCode
        \o message.cfiOptional
        \o message.maturityDate
        \o message.lotSize
        \o message.strikePrice
        \o message.lastTradingDate
        \o message.daysToExpiry
        \o message.derivativesInstrumentTradingCodeOptional
        \o message.derivativesInstrumentType
        \o message.expiryCycleType
        \o message.underlyingDerivativesInstrumentTradingCode
        \o message.underlyingSymbolIndex
        \o message.tradingUnit
        \o message.lotMultiplier
        \o message.expirationDate
        \o EncodeOutrightStandingDataMessageOutrightRepGroups(message.outrightStandingDataMessageOutrightRepGroups)

DecodeOutrightStandingDataMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET symbolIndex == ReadBytes(rebroadcastIndicator.rest, 4) IN IF ~symbolIndex.ok THEN Fail ELSE
    LET contractSymbolIndex == ReadBytes(symbolIndex.rest, 4) IN IF ~contractSymbolIndex.ok THEN Fail ELSE
    LET instrumentEventDate == ReadBytes(contractSymbolIndex.rest, 2) IN IF ~instrumentEventDate.ok THEN Fail ELSE
    LET isinCode == ReadBytes(instrumentEventDate.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET cfiOptional == ReadBytes(isinCode.rest, 6) IN IF ~cfiOptional.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(cfiOptional.rest, 8) IN IF ~maturityDate.ok THEN Fail ELSE
    LET lotSize == ReadBytes(maturityDate.rest, 8) IN IF ~lotSize.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(lotSize.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET lastTradingDate == ReadBytes(strikePrice.rest, 2) IN IF ~lastTradingDate.ok THEN Fail ELSE
    LET daysToExpiry == ReadBytes(lastTradingDate.rest, 2) IN IF ~daysToExpiry.ok THEN Fail ELSE
    LET derivativesInstrumentTradingCodeOptional == ReadBytes(daysToExpiry.rest, 18) IN IF ~derivativesInstrumentTradingCodeOptional.ok THEN Fail ELSE
    LET derivativesInstrumentType == ReadBytes(derivativesInstrumentTradingCodeOptional.rest, 1) IN IF ~derivativesInstrumentType.ok THEN Fail ELSE
    LET expiryCycleType == ReadBytes(derivativesInstrumentType.rest, 1) IN IF ~expiryCycleType.ok THEN Fail ELSE
    LET underlyingDerivativesInstrumentTradingCode == ReadBytes(expiryCycleType.rest, 18) IN IF ~underlyingDerivativesInstrumentTradingCode.ok THEN Fail ELSE
    LET underlyingSymbolIndex == ReadBytes(underlyingDerivativesInstrumentTradingCode.rest, 4) IN IF ~underlyingSymbolIndex.ok THEN Fail ELSE
    LET tradingUnit == ReadBytes(underlyingSymbolIndex.rest, 8) IN IF ~tradingUnit.ok THEN Fail ELSE
    LET lotMultiplier == ReadBytes(tradingUnit.rest, 8) IN IF ~lotMultiplier.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(lotMultiplier.rest, 2) IN IF ~expirationDate.ok THEN Fail ELSE
    LET outrightStandingDataMessageOutrightRepGroups == DecodeOutrightStandingDataMessageOutrightRepGroups(expirationDate.rest) IN IF ~outrightStandingDataMessageOutrightRepGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                                     |-> mdSeqNum.value,
         rebroadcastIndicator                         |-> rebroadcastIndicator.value,
         symbolIndex                                  |-> symbolIndex.value,
         contractSymbolIndex                          |-> contractSymbolIndex.value,
         instrumentEventDate                          |-> instrumentEventDate.value,
         isinCode                                     |-> isinCode.value,
         cfiOptional                                  |-> cfiOptional.value,
         maturityDate                                 |-> maturityDate.value,
         lotSize                                      |-> lotSize.value,
         strikePrice                                  |-> strikePrice.value,
         lastTradingDate                              |-> lastTradingDate.value,
         daysToExpiry                                 |-> daysToExpiry.value,
         derivativesInstrumentTradingCodeOptional     |-> derivativesInstrumentTradingCodeOptional.value,
         derivativesInstrumentType                    |-> derivativesInstrumentType.value,
         expiryCycleType                              |-> expiryCycleType.value,
         underlyingDerivativesInstrumentTradingCode   |-> underlyingDerivativesInstrumentTradingCode.value,
         underlyingSymbolIndex                        |-> underlyingSymbolIndex.value,
         tradingUnit                                  |-> tradingUnit.value,
         lotMultiplier                                |-> lotMultiplier.value,
         expirationDate                               |-> expirationDate.value,
         outrightStandingDataMessageOutrightRepGroups |-> outrightStandingDataMessageOutrightRepGroups.value ], outrightStandingDataMessageOutrightRepGroups.rest)

ZeroOutrightStandingDataMessage ==
    [ mdSeqNum                                     |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator                         |-> [i \in 1 .. 1 |-> 0],
      symbolIndex                                  |-> [i \in 1 .. 4 |-> 0],
      contractSymbolIndex                          |-> [i \in 1 .. 4 |-> 0],
      instrumentEventDate                          |-> [i \in 1 .. 2 |-> 0],
      isinCode                                     |-> [i \in 1 .. 12 |-> 0],
      cfiOptional                                  |-> [i \in 1 .. 6 |-> 0],
      maturityDate                                 |-> [i \in 1 .. 8 |-> 0],
      lotSize                                      |-> [i \in 1 .. 8 |-> 0],
      strikePrice                                  |-> [i \in 1 .. 8 |-> 0],
      lastTradingDate                              |-> [i \in 1 .. 2 |-> 0],
      daysToExpiry                                 |-> [i \in 1 .. 2 |-> 0],
      derivativesInstrumentTradingCodeOptional     |-> [i \in 1 .. 18 |-> 0],
      derivativesInstrumentType                    |-> [i \in 1 .. 1 |-> 0],
      expiryCycleType                              |-> [i \in 1 .. 1 |-> 0],
      underlyingDerivativesInstrumentTradingCode   |-> [i \in 1 .. 18 |-> 0],
      underlyingSymbolIndex                        |-> [i \in 1 .. 4 |-> 0],
      tradingUnit                                  |-> [i \in 1 .. 8 |-> 0],
      lotMultiplier                                |-> [i \in 1 .. 8 |-> 0],
      expirationDate                               |-> [i \in 1 .. 2 |-> 0],
      outrightStandingDataMessageOutrightRepGroups |-> ZeroOutrightStandingDataMessageOutrightRepGroups ]

(* Outright Standing Data Message at zero, then each field in turn at the values it is checked at *)
CheckedOutrightStandingDataMessage ==
    { ZeroOutrightStandingDataMessage }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.symbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.contractSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.instrumentEventDate = one] : one \in Sample(2) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.cfiOptional = one] : one \in Sample(6) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.maturityDate = one] : one \in Sample(8) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.lotSize = one] : one \in Sample(8) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.lastTradingDate = one] : one \in Sample(2) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.daysToExpiry = one] : one \in Sample(2) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.derivativesInstrumentTradingCodeOptional = one] : one \in Sample(18) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.derivativesInstrumentType = one] : one \in Sample(1) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.expiryCycleType = one] : one \in Sample(1) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.underlyingDerivativesInstrumentTradingCode = one] : one \in Sample(18) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.underlyingSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.tradingUnit = one] : one \in Sample(8) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.lotMultiplier = one] : one \in Sample(8) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.expirationDate = one] : one \in Sample(2) }
        \cup { [ZeroOutrightStandingDataMessage EXCEPT !.outrightStandingDataMessageOutrightRepGroups = one] : one \in CheckedOutrightStandingDataMessageOutrightRepGroups }

(***************************************************************************)
(* Li S Package Structure Message Package Components Group: 24 bytes       *)
(***************************************************************************)

LiSPackageStructureMessagePackageComponentsGroup ==
    [ legSymbolIndex : Sample(4),
      legRatio       : Sample(4),
      legLastPx      : Sample(8),
      legLastQty     : Sample(8) ]

EncodeLiSPackageStructureMessagePackageComponentsGroup(message) ==
    message.legSymbolIndex
        \o message.legRatio
        \o message.legLastPx
        \o message.legLastQty

DecodeLiSPackageStructureMessagePackageComponentsGroup(bytes) ==
    LET legSymbolIndex == ReadBytes(bytes, 4) IN IF ~legSymbolIndex.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legSymbolIndex.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legLastPx == ReadBytes(legRatio.rest, 8) IN IF ~legLastPx.ok THEN Fail ELSE
    LET legLastQty == ReadBytes(legLastPx.rest, 8) IN IF ~legLastQty.ok THEN Fail ELSE
    Ok([ legSymbolIndex |-> legSymbolIndex.value,
         legRatio       |-> legRatio.value,
         legLastPx      |-> legLastPx.value,
         legLastQty     |-> legLastQty.value ], legLastQty.rest)

ZeroLiSPackageStructureMessagePackageComponentsGroup ==
    [ legSymbolIndex |-> [i \in 1 .. 4 |-> 0],
      legRatio       |-> [i \in 1 .. 4 |-> 0],
      legLastPx      |-> [i \in 1 .. 8 |-> 0],
      legLastQty     |-> [i \in 1 .. 8 |-> 0] ]

(* Li S Package Structure Message Package Components Group at zero, then each field in turn at the values it is checked at *)
CheckedLiSPackageStructureMessagePackageComponentsGroup ==
    { ZeroLiSPackageStructureMessagePackageComponentsGroup }
        \cup { [ZeroLiSPackageStructureMessagePackageComponentsGroup EXCEPT !.legSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroLiSPackageStructureMessagePackageComponentsGroup EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroLiSPackageStructureMessagePackageComponentsGroup EXCEPT !.legLastPx = one] : one \in Sample(8) }
        \cup { [ZeroLiSPackageStructureMessagePackageComponentsGroup EXCEPT !.legLastQty = one] : one \in Sample(8) }

(* A run of Li S Package Structure Message Package Components Group, written one after another *)
RECURSIVE EncodeLiSPackageStructureMessagePackageComponentsGroupList(_)
EncodeLiSPackageStructureMessagePackageComponentsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLiSPackageStructureMessagePackageComponentsGroup(Head(messages)) \o EncodeLiSPackageStructureMessagePackageComponentsGroupList(Tail(messages))

(* As many Li S Package Structure Message Package Components Group as the field that counts them says *)
RECURSIVE ReadLiSPackageStructureMessagePackageComponentsGroupList(_, _)
ReadLiSPackageStructureMessagePackageComponentsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLiSPackageStructureMessagePackageComponentsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLiSPackageStructureMessagePackageComponentsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Li S Package Structure Message Package Components Group of each kind, for the lists that carry them *)
OneLiSPackageStructureMessagePackageComponentsGroup == { ZeroLiSPackageStructureMessagePackageComponentsGroup }

(***************************************************************************)
(* Li S Package Structure Message Package Components Groups                *)
(***************************************************************************)

LiSPackageStructureMessagePackageComponentsGroups ==
    [ blockLengthUint8                                 : Sample(1),
      liSPackageStructureMessagePackageComponentsGroup : SampleLists(OneLiSPackageStructureMessagePackageComponentsGroup) ]

EncodeLiSPackageStructureMessagePackageComponentsGroups(message) ==
    message.blockLengthUint8
        \o EncodeUIntBE(Len(message.liSPackageStructureMessagePackageComponentsGroup), 1)
        \o EncodeLiSPackageStructureMessagePackageComponentsGroupList(message.liSPackageStructureMessagePackageComponentsGroup)

DecodeLiSPackageStructureMessagePackageComponentsGroups(bytes) ==
    LET blockLengthUint8 == ReadBytes(bytes, 1) IN IF ~blockLengthUint8.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLengthUint8.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET liSPackageStructureMessagePackageComponentsGroup == ReadLiSPackageStructureMessagePackageComponentsGroupList(numInGroup.rest, numInGroup.value) IN IF ~liSPackageStructureMessagePackageComponentsGroup.ok THEN Fail ELSE
    Ok([ blockLengthUint8                                 |-> blockLengthUint8.value,
         liSPackageStructureMessagePackageComponentsGroup |-> liSPackageStructureMessagePackageComponentsGroup.value ], liSPackageStructureMessagePackageComponentsGroup.rest)

ZeroLiSPackageStructureMessagePackageComponentsGroups ==
    [ blockLengthUint8                                 |-> [i \in 1 .. 1 |-> 0],
      liSPackageStructureMessagePackageComponentsGroup |-> << >> ]

(* Li S Package Structure Message Package Components Groups at zero, then each field in turn at the values it is checked at *)
CheckedLiSPackageStructureMessagePackageComponentsGroups ==
    { ZeroLiSPackageStructureMessagePackageComponentsGroups }
        \cup { [ZeroLiSPackageStructureMessagePackageComponentsGroups EXCEPT !.blockLengthUint8 = one] : one \in Sample(1) }
        \cup { [ZeroLiSPackageStructureMessagePackageComponentsGroups EXCEPT !.liSPackageStructureMessagePackageComponentsGroup = one] : one \in SampleLists(OneLiSPackageStructureMessagePackageComponentsGroup) }

(***************************************************************************)
(* Lis Package Structure Message                                           *)
(***************************************************************************)

LisPackageStructureMessage ==
    [ mdSeqNum                                          : Sample(8),
      rebroadcastIndicator                              : Sample(1),
      emm                                               : Sample(1),
      eventTime                                         : Sample(8),
      contractSymbolIndex                               : Sample(4),
      mifidExecutionId                                  : Sample(52),
      strategyCode                                      : Sample(1),
      liSPackageStructureMessagePackageComponentsGroups : LiSPackageStructureMessagePackageComponentsGroups ]

EncodeLisPackageStructureMessage(message) ==
    message.mdSeqNum
        \o message.rebroadcastIndicator
        \o message.emm
        \o message.eventTime
        \o message.contractSymbolIndex
        \o message.mifidExecutionId
        \o message.strategyCode
        \o EncodeLiSPackageStructureMessagePackageComponentsGroups(message.liSPackageStructureMessagePackageComponentsGroups)

DecodeLisPackageStructureMessage(bytes) ==
    LET mdSeqNum == ReadBytes(bytes, 8) IN IF ~mdSeqNum.ok THEN Fail ELSE
    LET rebroadcastIndicator == ReadBytes(mdSeqNum.rest, 1) IN IF ~rebroadcastIndicator.ok THEN Fail ELSE
    LET emm == ReadBytes(rebroadcastIndicator.rest, 1) IN IF ~emm.ok THEN Fail ELSE
    LET eventTime == ReadBytes(emm.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    LET contractSymbolIndex == ReadBytes(eventTime.rest, 4) IN IF ~contractSymbolIndex.ok THEN Fail ELSE
    LET mifidExecutionId == ReadBytes(contractSymbolIndex.rest, 52) IN IF ~mifidExecutionId.ok THEN Fail ELSE
    LET strategyCode == ReadBytes(mifidExecutionId.rest, 1) IN IF ~strategyCode.ok THEN Fail ELSE
    LET liSPackageStructureMessagePackageComponentsGroups == DecodeLiSPackageStructureMessagePackageComponentsGroups(strategyCode.rest) IN IF ~liSPackageStructureMessagePackageComponentsGroups.ok THEN Fail ELSE
    Ok([ mdSeqNum                                          |-> mdSeqNum.value,
         rebroadcastIndicator                              |-> rebroadcastIndicator.value,
         emm                                               |-> emm.value,
         eventTime                                         |-> eventTime.value,
         contractSymbolIndex                               |-> contractSymbolIndex.value,
         mifidExecutionId                                  |-> mifidExecutionId.value,
         strategyCode                                      |-> strategyCode.value,
         liSPackageStructureMessagePackageComponentsGroups |-> liSPackageStructureMessagePackageComponentsGroups.value ], liSPackageStructureMessagePackageComponentsGroups.rest)

ZeroLisPackageStructureMessage ==
    [ mdSeqNum                                          |-> [i \in 1 .. 8 |-> 0],
      rebroadcastIndicator                              |-> [i \in 1 .. 1 |-> 0],
      emm                                               |-> [i \in 1 .. 1 |-> 0],
      eventTime                                         |-> [i \in 1 .. 8 |-> 0],
      contractSymbolIndex                               |-> [i \in 1 .. 4 |-> 0],
      mifidExecutionId                                  |-> [i \in 1 .. 52 |-> 0],
      strategyCode                                      |-> [i \in 1 .. 1 |-> 0],
      liSPackageStructureMessagePackageComponentsGroups |-> ZeroLiSPackageStructureMessagePackageComponentsGroups ]

(* Lis Package Structure Message at zero, then each field in turn at the values it is checked at *)
CheckedLisPackageStructureMessage ==
    { ZeroLisPackageStructureMessage }
        \cup { [ZeroLisPackageStructureMessage EXCEPT !.mdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroLisPackageStructureMessage EXCEPT !.rebroadcastIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLisPackageStructureMessage EXCEPT !.emm = one] : one \in Sample(1) }
        \cup { [ZeroLisPackageStructureMessage EXCEPT !.eventTime = one] : one \in Sample(8) }
        \cup { [ZeroLisPackageStructureMessage EXCEPT !.contractSymbolIndex = one] : one \in Sample(4) }
        \cup { [ZeroLisPackageStructureMessage EXCEPT !.mifidExecutionId = one] : one \in Sample(52) }
        \cup { [ZeroLisPackageStructureMessage EXCEPT !.strategyCode = one] : one \in Sample(1) }
        \cup { [ZeroLisPackageStructureMessage EXCEPT !.liSPackageStructureMessagePackageComponentsGroups = one] : one \in CheckedLiSPackageStructureMessagePackageComponentsGroups }

(***************************************************************************)
(* Start Of Snapshot Message: 16 bytes                                     *)
(***************************************************************************)

StartOfSnapshotMessage ==
    [ lastMdSeqNum : Sample(8),
      snapshotTime : Sample(8) ]

EncodeStartOfSnapshotMessage(message) ==
    message.lastMdSeqNum
        \o message.snapshotTime

DecodeStartOfSnapshotMessage(bytes) ==
    LET lastMdSeqNum == ReadBytes(bytes, 8) IN IF ~lastMdSeqNum.ok THEN Fail ELSE
    LET snapshotTime == ReadBytes(lastMdSeqNum.rest, 8) IN IF ~snapshotTime.ok THEN Fail ELSE
    Ok([ lastMdSeqNum |-> lastMdSeqNum.value,
         snapshotTime |-> snapshotTime.value ], snapshotTime.rest)

ZeroStartOfSnapshotMessage ==
    [ lastMdSeqNum |-> [i \in 1 .. 8 |-> 0],
      snapshotTime |-> [i \in 1 .. 8 |-> 0] ]

(* Start Of Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfSnapshotMessage ==
    { ZeroStartOfSnapshotMessage }
        \cup { [ZeroStartOfSnapshotMessage EXCEPT !.lastMdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroStartOfSnapshotMessage EXCEPT !.snapshotTime = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Snapshot Message: 16 bytes                                       *)
(***************************************************************************)

EndOfSnapshotMessage ==
    [ lastMdSeqNum : Sample(8),
      snapshotTime : Sample(8) ]

EncodeEndOfSnapshotMessage(message) ==
    message.lastMdSeqNum
        \o message.snapshotTime

DecodeEndOfSnapshotMessage(bytes) ==
    LET lastMdSeqNum == ReadBytes(bytes, 8) IN IF ~lastMdSeqNum.ok THEN Fail ELSE
    LET snapshotTime == ReadBytes(lastMdSeqNum.rest, 8) IN IF ~snapshotTime.ok THEN Fail ELSE
    Ok([ lastMdSeqNum |-> lastMdSeqNum.value,
         snapshotTime |-> snapshotTime.value ], snapshotTime.rest)

ZeroEndOfSnapshotMessage ==
    [ lastMdSeqNum |-> [i \in 1 .. 8 |-> 0],
      snapshotTime |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Snapshot Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfSnapshotMessage ==
    { ZeroEndOfSnapshotMessage }
        \cup { [ZeroEndOfSnapshotMessage EXCEPT !.lastMdSeqNum = one] : one \in Sample(8) }
        \cup { [ZeroEndOfSnapshotMessage EXCEPT !.snapshotTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Channels Configuration Message: 793 bytes                               *)
(***************************************************************************)

ChannelsConfigurationMessage ==
    [ messageName            : Sample(255),
      sessionTradingDay      : Sample(2),
      kafkaTopicName         : Sample(20),
      kafkaTopicContentLabel : Sample(255),
      dataSetFamily          : Sample(255),
      environment            : Sample(1),
      partitionNumber        : Sample(1),
      optiqSegmentOptional   : Sample(1),
      subsegment             : Sample(1),
      channelType            : Sample(1),
      emitterType            : Sample(1) ]

EncodeChannelsConfigurationMessage(message) ==
    message.messageName
        \o message.sessionTradingDay
        \o message.kafkaTopicName
        \o message.kafkaTopicContentLabel
        \o message.dataSetFamily
        \o message.environment
        \o message.partitionNumber
        \o message.optiqSegmentOptional
        \o message.subsegment
        \o message.channelType
        \o message.emitterType

DecodeChannelsConfigurationMessage(bytes) ==
    LET messageName == ReadBytes(bytes, 255) IN IF ~messageName.ok THEN Fail ELSE
    LET sessionTradingDay == ReadBytes(messageName.rest, 2) IN IF ~sessionTradingDay.ok THEN Fail ELSE
    LET kafkaTopicName == ReadBytes(sessionTradingDay.rest, 20) IN IF ~kafkaTopicName.ok THEN Fail ELSE
    LET kafkaTopicContentLabel == ReadBytes(kafkaTopicName.rest, 255) IN IF ~kafkaTopicContentLabel.ok THEN Fail ELSE
    LET dataSetFamily == ReadBytes(kafkaTopicContentLabel.rest, 255) IN IF ~dataSetFamily.ok THEN Fail ELSE
    LET environment == ReadBytes(dataSetFamily.rest, 1) IN IF ~environment.ok THEN Fail ELSE
    LET partitionNumber == ReadBytes(environment.rest, 1) IN IF ~partitionNumber.ok THEN Fail ELSE
    LET optiqSegmentOptional == ReadBytes(partitionNumber.rest, 1) IN IF ~optiqSegmentOptional.ok THEN Fail ELSE
    LET subsegment == ReadBytes(optiqSegmentOptional.rest, 1) IN IF ~subsegment.ok THEN Fail ELSE
    LET channelType == ReadBytes(subsegment.rest, 1) IN IF ~channelType.ok THEN Fail ELSE
    LET emitterType == ReadBytes(channelType.rest, 1) IN IF ~emitterType.ok THEN Fail ELSE
    Ok([ messageName            |-> messageName.value,
         sessionTradingDay      |-> sessionTradingDay.value,
         kafkaTopicName         |-> kafkaTopicName.value,
         kafkaTopicContentLabel |-> kafkaTopicContentLabel.value,
         dataSetFamily          |-> dataSetFamily.value,
         environment            |-> environment.value,
         partitionNumber        |-> partitionNumber.value,
         optiqSegmentOptional   |-> optiqSegmentOptional.value,
         subsegment             |-> subsegment.value,
         channelType            |-> channelType.value,
         emitterType            |-> emitterType.value ], emitterType.rest)

ZeroChannelsConfigurationMessage ==
    [ messageName            |-> [i \in 1 .. 255 |-> 0],
      sessionTradingDay      |-> [i \in 1 .. 2 |-> 0],
      kafkaTopicName         |-> [i \in 1 .. 20 |-> 0],
      kafkaTopicContentLabel |-> [i \in 1 .. 255 |-> 0],
      dataSetFamily          |-> [i \in 1 .. 255 |-> 0],
      environment            |-> [i \in 1 .. 1 |-> 0],
      partitionNumber        |-> [i \in 1 .. 1 |-> 0],
      optiqSegmentOptional   |-> [i \in 1 .. 1 |-> 0],
      subsegment             |-> [i \in 1 .. 1 |-> 0],
      channelType            |-> [i \in 1 .. 1 |-> 0],
      emitterType            |-> [i \in 1 .. 1 |-> 0] ]

(* Channels Configuration Message at zero, then each field in turn at the values it is checked at *)
CheckedChannelsConfigurationMessage ==
    { ZeroChannelsConfigurationMessage }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.messageName = one] : one \in Sample(255) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.sessionTradingDay = one] : one \in Sample(2) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.kafkaTopicName = one] : one \in Sample(20) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.kafkaTopicContentLabel = one] : one \in Sample(255) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.dataSetFamily = one] : one \in Sample(255) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.environment = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.partitionNumber = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.optiqSegmentOptional = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.subsegment = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.channelType = one] : one \in Sample(1) }
        \cup { [ZeroChannelsConfigurationMessage EXCEPT !.emitterType = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

StartOfDayMessageCode == 1101  \* 0x44d
EndOfDayMessageCode == 1102  \* 0x44e
HealthStatusMessageCode == 1103  \* 0x44f
TechnicalNotificationMessageCode == 1106  \* 0x452
MarketUpdateMessageCode == 1001  \* 0x3e9
PriceUpdateMessageCode == 1003  \* 0x3eb
FullTradeInformationMessageCode == 1004  \* 0x3ec
MarketStatusChangeMessageCode == 1005  \* 0x3ed
TimetableMessageCode == 1006  \* 0x3ee
StandingDataMessageCode == 1007  \* 0x3ef
RealTimeIndexMessageCode == 1008  \* 0x3f0
StatisticsMessageCode == 1009  \* 0x3f1
IndexSummaryMessageCode == 1011  \* 0x3f3
StrategyStandingDataMessageCode == 1012  \* 0x3f4
ContractStandingDataMessageCode == 1013  \* 0x3f5
OutrightStandingDataMessageCode == 1014  \* 0x3f6
LisPackageStructureMessageCode == 1016  \* 0x3f8
StartOfSnapshotMessageCode == 2101  \* 0x835
EndOfSnapshotMessageCode == 2102  \* 0x836
ChannelsConfigurationMessageCode == 805  \* 0x325

Payload ==
    [ tag : {StartOfDayMessageCode}, body : StartOfDayMessage ]
        \cup [ tag : {EndOfDayMessageCode}, body : EndOfDayMessage ]
        \cup [ tag : {HealthStatusMessageCode}, body : HealthStatusMessage ]
        \cup [ tag : {TechnicalNotificationMessageCode}, body : TechnicalNotificationMessage ]
        \cup [ tag : {MarketUpdateMessageCode}, body : MarketUpdateMessage ]
        \cup [ tag : {PriceUpdateMessageCode}, body : PriceUpdateMessage ]
        \cup [ tag : {FullTradeInformationMessageCode}, body : FullTradeInformationMessage ]
        \cup [ tag : {MarketStatusChangeMessageCode}, body : MarketStatusChangeMessage ]
        \cup [ tag : {TimetableMessageCode}, body : TimetableMessage ]
        \cup [ tag : {StandingDataMessageCode}, body : StandingDataMessage ]
        \cup [ tag : {RealTimeIndexMessageCode}, body : RealTimeIndexMessage ]
        \cup [ tag : {StatisticsMessageCode}, body : StatisticsMessage ]
        \cup [ tag : {IndexSummaryMessageCode}, body : IndexSummaryMessage ]
        \cup [ tag : {StrategyStandingDataMessageCode}, body : StrategyStandingDataMessage ]
        \cup [ tag : {ContractStandingDataMessageCode}, body : ContractStandingDataMessage ]
        \cup [ tag : {OutrightStandingDataMessageCode}, body : OutrightStandingDataMessage ]
        \cup [ tag : {LisPackageStructureMessageCode}, body : LisPackageStructureMessage ]
        \cup [ tag : {StartOfSnapshotMessageCode}, body : StartOfSnapshotMessage ]
        \cup [ tag : {EndOfSnapshotMessageCode}, body : EndOfSnapshotMessage ]
        \cup [ tag : {ChannelsConfigurationMessageCode}, body : ChannelsConfigurationMessage ]

EncodePayload(message) ==
    CASE message.tag = StartOfDayMessageCode -> EncodeStartOfDayMessage(message.body)
      [] message.tag = EndOfDayMessageCode -> EncodeEndOfDayMessage(message.body)
      [] message.tag = HealthStatusMessageCode -> EncodeHealthStatusMessage(message.body)
      [] message.tag = TechnicalNotificationMessageCode -> EncodeTechnicalNotificationMessage(message.body)
      [] message.tag = MarketUpdateMessageCode -> EncodeMarketUpdateMessage(message.body)
      [] message.tag = PriceUpdateMessageCode -> EncodePriceUpdateMessage(message.body)
      [] message.tag = FullTradeInformationMessageCode -> EncodeFullTradeInformationMessage(message.body)
      [] message.tag = MarketStatusChangeMessageCode -> EncodeMarketStatusChangeMessage(message.body)
      [] message.tag = TimetableMessageCode -> EncodeTimetableMessage(message.body)
      [] message.tag = StandingDataMessageCode -> EncodeStandingDataMessage(message.body)
      [] message.tag = RealTimeIndexMessageCode -> EncodeRealTimeIndexMessage(message.body)
      [] message.tag = StatisticsMessageCode -> EncodeStatisticsMessage(message.body)
      [] message.tag = IndexSummaryMessageCode -> EncodeIndexSummaryMessage(message.body)
      [] message.tag = StrategyStandingDataMessageCode -> EncodeStrategyStandingDataMessage(message.body)
      [] message.tag = ContractStandingDataMessageCode -> EncodeContractStandingDataMessage(message.body)
      [] message.tag = OutrightStandingDataMessageCode -> EncodeOutrightStandingDataMessage(message.body)
      [] message.tag = LisPackageStructureMessageCode -> EncodeLisPackageStructureMessage(message.body)
      [] message.tag = StartOfSnapshotMessageCode -> EncodeStartOfSnapshotMessage(message.body)
      [] message.tag = EndOfSnapshotMessageCode -> EncodeEndOfSnapshotMessage(message.body)
      [] message.tag = ChannelsConfigurationMessageCode -> EncodeChannelsConfigurationMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = StartOfDayMessageCode -> DecodeStartOfDayMessage(bytes)
              [] tag = EndOfDayMessageCode -> DecodeEndOfDayMessage(bytes)
              [] tag = HealthStatusMessageCode -> DecodeHealthStatusMessage(bytes)
              [] tag = TechnicalNotificationMessageCode -> DecodeTechnicalNotificationMessage(bytes)
              [] tag = MarketUpdateMessageCode -> DecodeMarketUpdateMessage(bytes)
              [] tag = PriceUpdateMessageCode -> DecodePriceUpdateMessage(bytes)
              [] tag = FullTradeInformationMessageCode -> DecodeFullTradeInformationMessage(bytes)
              [] tag = MarketStatusChangeMessageCode -> DecodeMarketStatusChangeMessage(bytes)
              [] tag = TimetableMessageCode -> DecodeTimetableMessage(bytes)
              [] tag = StandingDataMessageCode -> DecodeStandingDataMessage(bytes)
              [] tag = RealTimeIndexMessageCode -> DecodeRealTimeIndexMessage(bytes)
              [] tag = StatisticsMessageCode -> DecodeStatisticsMessage(bytes)
              [] tag = IndexSummaryMessageCode -> DecodeIndexSummaryMessage(bytes)
              [] tag = StrategyStandingDataMessageCode -> DecodeStrategyStandingDataMessage(bytes)
              [] tag = ContractStandingDataMessageCode -> DecodeContractStandingDataMessage(bytes)
              [] tag = OutrightStandingDataMessageCode -> DecodeOutrightStandingDataMessage(bytes)
              [] tag = LisPackageStructureMessageCode -> DecodeLisPackageStructureMessage(bytes)
              [] tag = StartOfSnapshotMessageCode -> DecodeStartOfSnapshotMessage(bytes)
              [] tag = EndOfSnapshotMessageCode -> DecodeEndOfSnapshotMessage(bytes)
              [] tag = ChannelsConfigurationMessageCode -> DecodeChannelsConfigurationMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> StartOfDayMessageCode, body |-> ZeroStartOfDayMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> StartOfDayMessageCode, body |-> one] : one \in CheckedStartOfDayMessage }
        \cup { [tag |-> EndOfDayMessageCode, body |-> one] : one \in CheckedEndOfDayMessage }
        \cup { [tag |-> HealthStatusMessageCode, body |-> one] : one \in CheckedHealthStatusMessage }
        \cup { [tag |-> TechnicalNotificationMessageCode, body |-> one] : one \in CheckedTechnicalNotificationMessage }
        \cup { [tag |-> MarketUpdateMessageCode, body |-> one] : one \in CheckedMarketUpdateMessage }
        \cup { [tag |-> PriceUpdateMessageCode, body |-> one] : one \in CheckedPriceUpdateMessage }
        \cup { [tag |-> FullTradeInformationMessageCode, body |-> one] : one \in CheckedFullTradeInformationMessage }
        \cup { [tag |-> MarketStatusChangeMessageCode, body |-> one] : one \in CheckedMarketStatusChangeMessage }
        \cup { [tag |-> TimetableMessageCode, body |-> one] : one \in CheckedTimetableMessage }
        \cup { [tag |-> StandingDataMessageCode, body |-> one] : one \in CheckedStandingDataMessage }
        \cup { [tag |-> RealTimeIndexMessageCode, body |-> one] : one \in CheckedRealTimeIndexMessage }
        \cup { [tag |-> StatisticsMessageCode, body |-> one] : one \in CheckedStatisticsMessage }
        \cup { [tag |-> IndexSummaryMessageCode, body |-> one] : one \in CheckedIndexSummaryMessage }
        \cup { [tag |-> StrategyStandingDataMessageCode, body |-> one] : one \in CheckedStrategyStandingDataMessage }
        \cup { [tag |-> ContractStandingDataMessageCode, body |-> one] : one \in CheckedContractStandingDataMessage }
        \cup { [tag |-> OutrightStandingDataMessageCode, body |-> one] : one \in CheckedOutrightStandingDataMessage }
        \cup { [tag |-> LisPackageStructureMessageCode, body |-> one] : one \in CheckedLisPackageStructureMessage }
        \cup { [tag |-> StartOfSnapshotMessageCode, body |-> one] : one \in CheckedStartOfSnapshotMessage }
        \cup { [tag |-> EndOfSnapshotMessageCode, body |-> one] : one \in CheckedEndOfSnapshotMessage }
        \cup { [tag |-> ChannelsConfigurationMessageCode, body |-> one] : one \in CheckedChannelsConfigurationMessage }

(***************************************************************************)
(* Optiq Message, framed by Frame                                          *)
(***************************************************************************)

OptiqMessage ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeOptiqMessageBody(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

(* Frame counts the bytes it frames, so it is written from them *)
EncodeOptiqMessage(message) ==
    LET body == EncodeOptiqMessageBody(message)
    IN  EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeOptiqMessageBody(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

DecodeOptiqMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeOptiqMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroOptiqMessage ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      schemaId    |-> [i \in 1 .. 2 |-> 0],
      version     |-> [i \in 1 .. 2 |-> 0],
      payload     |-> ZeroPayload ]

(* Optiq Message at zero, then each field in turn at the values it is checked at *)
CheckedOptiqMessage ==
    { ZeroOptiqMessage }
        \cup { [ZeroOptiqMessage EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOptiqMessage EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroOptiqMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroOptiqMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(***************************************************************************)
(* Optiq Message, selected by Compression                                  *)
(***************************************************************************)

(* Compression is the lowest bit of Packet Flags, read as the number that set is. *)
(* CompressionOf is the key, PacketFlagsBeyond the bits beside it, PacketFlagsWith the two together. *)
CompressionOf(packetFlags) == packetFlags % 2
PacketFlagsBeyond(packetFlags) == packetFlags - CompressionOf(packetFlags)
PacketFlagsWith(beyond, compression) == beyond + compression

OptiqMessageLz4Code == 1  \* 0x01
OptiqMessagePlainCode == 0  \* stands for every value no other case names

OptiqMessageBody2 ==
    [ tag : {OptiqMessageLz4Code}, body : OptiqMessageLz4 ]
        \cup [ tag : (0 .. 1) \ {OptiqMessageLz4Code}, body : OptiqMessage ]

EncodeOptiqMessageBody2(message) ==
    CASE message.tag = OptiqMessageLz4Code -> EncodeOptiqMessageLz4(message.body)
      [] OTHER -> EncodeOptiqMessage(message.body)

DecodeOptiqMessageBody2(tag, bytes) ==
    LET read ==
            CASE tag = OptiqMessageLz4Code -> DecodeOptiqMessageLz4(bytes)
              [] OTHER -> DecodeOptiqMessage(bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroOptiqMessageBody2 == [tag |-> OptiqMessageLz4Code, body |-> ZeroOptiqMessageLz4]

(* Each Optiq Message in turn, at the values the message it names is checked at *)
CheckedOptiqMessageBody2 ==
    { [tag |-> OptiqMessageLz4Code, body |-> one] : one \in CheckedOptiqMessageLz4 }
        \cup [ tag : {0, 1} \ {OptiqMessageLz4Code}, body : CheckedOptiqMessage ]

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ packetTime           : Sample(8),
      packetSequenceNumber : Sample(4),
      packetFlagsBeyond    : { PacketFlagsBeyond(bits) : bits \in 0 .. 255 },
      channelId            : Sample(2),
      optiqMessage         : OptiqMessageBody2 ]

EncodePacket(message) ==
    message.packetTime
        \o message.packetSequenceNumber
        \o EncodeUIntLE(PacketFlagsWith(message.packetFlagsBeyond, message.optiqMessage.tag), 2)
        \o message.channelId
        \o EncodeOptiqMessageBody2(message.optiqMessage)

DecodePacket(bytes) ==
    LET packetTime == ReadBytes(bytes, 8) IN IF ~packetTime.ok THEN Fail ELSE
    LET packetSequenceNumber == ReadBytes(packetTime.rest, 4) IN IF ~packetSequenceNumber.ok THEN Fail ELSE
    LET packetFlags == ReadUIntLE(packetSequenceNumber.rest, 2) IN IF ~packetFlags.ok THEN Fail ELSE
    LET channelId == ReadBytes(packetFlags.rest, 2) IN IF ~channelId.ok THEN Fail ELSE
    LET optiqMessage == DecodeOptiqMessageBody2(CompressionOf(packetFlags.value), channelId.rest) IN IF ~optiqMessage.ok THEN Fail ELSE
    Ok([ packetTime           |-> packetTime.value,
         packetSequenceNumber |-> packetSequenceNumber.value,
         packetFlagsBeyond    |-> PacketFlagsBeyond(packetFlags.value),
         channelId            |-> channelId.value,
         optiqMessage         |-> optiqMessage.value ], optiqMessage.rest)

ZeroPacket ==
    [ packetTime           |-> [i \in 1 .. 8 |-> 0],
      packetSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      packetFlagsBeyond    |-> 0,
      channelId            |-> [i \in 1 .. 2 |-> 0],
      optiqMessage         |-> ZeroOptiqMessageBody2 ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.packetTime = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.packetSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.packetFlagsBeyond = one] : one \in { PacketFlagsBeyond(bits) : bits \in {0, 1, 255} } }
        \cup { [ZeroPacket EXCEPT !.channelId = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.optiqMessage = one] : one \in CheckedOptiqMessageBody2 }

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

(* Every Optiq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptiqMessageLz4 ==
    \A message \in CheckedOptiqMessageLz4 :
        LET read == DecodeOptiqMessageLz4(EncodeOptiqMessageLz4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Start Of Day Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStartOfDayMessage ==
    \A message \in CheckedStartOfDayMessage :
        LET read == DecodeStartOfDayMessage(EncodeStartOfDayMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Day Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfDayMessage ==
    \A message \in CheckedEndOfDayMessage :
        LET read == DecodeEndOfDayMessage(EncodeEndOfDayMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Health Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripHealthStatusMessage ==
    \A message \in CheckedHealthStatusMessage :
        LET read == DecodeHealthStatusMessage(EncodeHealthStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Technical Notification Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTechnicalNotificationMessage ==
    \A message \in CheckedTechnicalNotificationMessage :
        LET read == DecodeTechnicalNotificationMessage(EncodeTechnicalNotificationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Update Message Updates Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketUpdateMessageUpdatesGroup ==
    \A message \in CheckedMarketUpdateMessageUpdatesGroup :
        LET read == DecodeMarketUpdateMessageUpdatesGroup(EncodeMarketUpdateMessageUpdatesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Update Message Updates Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketUpdateMessageUpdatesGroups ==
    \A message \in CheckedMarketUpdateMessageUpdatesGroups :
        LET read == DecodeMarketUpdateMessageUpdatesGroups(EncodeMarketUpdateMessageUpdatesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketUpdateMessage ==
    \A message \in CheckedMarketUpdateMessage :
        LET read == DecodeMarketUpdateMessage(EncodeMarketUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Update Message Prices Group decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceUpdateMessagePricesGroup ==
    \A message \in CheckedPriceUpdateMessagePricesGroup :
        LET read == DecodePriceUpdateMessagePricesGroup(EncodePriceUpdateMessagePricesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Update Message Prices Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceUpdateMessagePricesGroups ==
    \A message \in CheckedPriceUpdateMessagePricesGroups :
        LET read == DecodePriceUpdateMessagePricesGroups(EncodePriceUpdateMessagePricesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceUpdateMessage ==
    \A message \in CheckedPriceUpdateMessage :
        LET read == DecodePriceUpdateMessage(EncodePriceUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Full Trade Information Message Commercial Full Trade Info Group decodes back to what was encoded, and leaves nothing over *)
RoundTripFullTradeInformationMessageCommercialFullTradeInfoGroup ==
    \A message \in CheckedFullTradeInformationMessageCommercialFullTradeInfoGroup :
        LET read == DecodeFullTradeInformationMessageCommercialFullTradeInfoGroup(EncodeFullTradeInformationMessageCommercialFullTradeInfoGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Full Trade Information Message Commercial Full Trade Info Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripFullTradeInformationMessageCommercialFullTradeInfoGroups ==
    \A message \in CheckedFullTradeInformationMessageCommercialFullTradeInfoGroups :
        LET read == DecodeFullTradeInformationMessageCommercialFullTradeInfoGroups(EncodeFullTradeInformationMessageCommercialFullTradeInfoGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Full Trade Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFullTradeInformationMessage ==
    \A message \in CheckedFullTradeInformationMessage :
        LET read == DecodeFullTradeInformationMessage(EncodeFullTradeInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Status Change Message Market States Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStatusChangeMessageMarketStatesGroup ==
    \A message \in CheckedMarketStatusChangeMessageMarketStatesGroup :
        LET read == DecodeMarketStatusChangeMessageMarketStatesGroup(EncodeMarketStatusChangeMessageMarketStatesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Status Change Message Market States Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStatusChangeMessageMarketStatesGroups ==
    \A message \in CheckedMarketStatusChangeMessageMarketStatesGroups :
        LET read == DecodeMarketStatusChangeMessageMarketStatesGroups(EncodeMarketStatusChangeMessageMarketStatesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Status Change Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketStatusChangeMessage ==
    \A message \in CheckedMarketStatusChangeMessage :
        LET read == DecodeMarketStatusChangeMessage(EncodeMarketStatusChangeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timetable Message Timetables Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTimetableMessageTimetablesGroup ==
    \A message \in CheckedTimetableMessageTimetablesGroup :
        LET read == DecodeTimetableMessageTimetablesGroup(EncodeTimetableMessageTimetablesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timetable Message Timetables Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTimetableMessageTimetablesGroups ==
    \A message \in CheckedTimetableMessageTimetablesGroups :
        LET read == DecodeTimetableMessageTimetablesGroups(EncodeTimetableMessageTimetablesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Timetable Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimetableMessage ==
    \A message \in CheckedTimetableMessage :
        LET read == DecodeTimetableMessage(EncodeTimetableMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Standing Data Message Em M Pattern Rep Group decodes back to what was encoded, and leaves nothing over *)
RoundTripStandingDataMessageEmMPatternRepGroup ==
    \A message \in CheckedStandingDataMessageEmMPatternRepGroup :
        LET read == DecodeStandingDataMessageEmMPatternRepGroup(EncodeStandingDataMessageEmMPatternRepGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Standing Data Message Em M Pattern Rep Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripStandingDataMessageEmMPatternRepGroups ==
    \A message \in CheckedStandingDataMessageEmMPatternRepGroups :
        LET read == DecodeStandingDataMessageEmMPatternRepGroups(EncodeStandingDataMessageEmMPatternRepGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Standing Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStandingDataMessage ==
    \A message \in CheckedStandingDataMessage :
        LET read == DecodeStandingDataMessage(EncodeStandingDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Real Time Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRealTimeIndexMessage ==
    \A message \in CheckedRealTimeIndexMessage :
        LET read == DecodeRealTimeIndexMessage(EncodeRealTimeIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Statistics Message New Stats Group decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsMessageNewStatsGroup ==
    \A message \in CheckedStatisticsMessageNewStatsGroup :
        LET read == DecodeStatisticsMessageNewStatsGroup(EncodeStatisticsMessageNewStatsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Statistics Message New Stats Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsMessageNewStatsGroups ==
    \A message \in CheckedStatisticsMessageNewStatsGroups :
        LET read == DecodeStatisticsMessageNewStatsGroups(EncodeStatisticsMessageNewStatsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Statistics Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStatisticsMessage ==
    \A message \in CheckedStatisticsMessage :
        LET read == DecodeStatisticsMessage(EncodeStatisticsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Index Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIndexSummaryMessage ==
    \A message \in CheckedIndexSummaryMessage :
        LET read == DecodeIndexSummaryMessage(EncodeIndexSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Standing Data Message Strategy Standing Datarep 1 Group decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyStandingDataMessageStrategyStandingDatarep1Group ==
    \A message \in CheckedStrategyStandingDataMessageStrategyStandingDatarep1Group :
        LET read == DecodeStrategyStandingDataMessageStrategyStandingDatarep1Group(EncodeStrategyStandingDataMessageStrategyStandingDatarep1Group(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Standing Data Message Strategy Standing Datarep 1 Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyStandingDataMessageStrategyStandingDatarep1Groups ==
    \A message \in CheckedStrategyStandingDataMessageStrategyStandingDatarep1Groups :
        LET read == DecodeStrategyStandingDataMessageStrategyStandingDatarep1Groups(EncodeStrategyStandingDataMessageStrategyStandingDatarep1Groups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Standing Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyStandingDataMessage ==
    \A message \in CheckedStrategyStandingDataMessage :
        LET read == DecodeStrategyStandingDataMessage(EncodeStrategyStandingDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Standing Data Message Contract Em M Properties Group decodes back to what was encoded, and leaves nothing over *)
RoundTripContractStandingDataMessageContractEmMPropertiesGroup ==
    \A message \in CheckedContractStandingDataMessageContractEmMPropertiesGroup :
        LET read == DecodeContractStandingDataMessageContractEmMPropertiesGroup(EncodeContractStandingDataMessageContractEmMPropertiesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Standing Data Message Contract Em M Properties Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripContractStandingDataMessageContractEmMPropertiesGroups ==
    \A message \in CheckedContractStandingDataMessageContractEmMPropertiesGroups :
        LET read == DecodeContractStandingDataMessageContractEmMPropertiesGroups(EncodeContractStandingDataMessageContractEmMPropertiesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Standing Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripContractStandingDataMessage ==
    \A message \in CheckedContractStandingDataMessage :
        LET read == DecodeContractStandingDataMessage(EncodeContractStandingDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outright Standing Data Message Outright Rep Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOutrightStandingDataMessageOutrightRepGroup ==
    \A message \in CheckedOutrightStandingDataMessageOutrightRepGroup :
        LET read == DecodeOutrightStandingDataMessageOutrightRepGroup(EncodeOutrightStandingDataMessageOutrightRepGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outright Standing Data Message Outright Rep Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOutrightStandingDataMessageOutrightRepGroups ==
    \A message \in CheckedOutrightStandingDataMessageOutrightRepGroups :
        LET read == DecodeOutrightStandingDataMessageOutrightRepGroups(EncodeOutrightStandingDataMessageOutrightRepGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Outright Standing Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOutrightStandingDataMessage ==
    \A message \in CheckedOutrightStandingDataMessage :
        LET read == DecodeOutrightStandingDataMessage(EncodeOutrightStandingDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Li S Package Structure Message Package Components Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLiSPackageStructureMessagePackageComponentsGroup ==
    \A message \in CheckedLiSPackageStructureMessagePackageComponentsGroup :
        LET read == DecodeLiSPackageStructureMessagePackageComponentsGroup(EncodeLiSPackageStructureMessagePackageComponentsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Li S Package Structure Message Package Components Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLiSPackageStructureMessagePackageComponentsGroups ==
    \A message \in CheckedLiSPackageStructureMessagePackageComponentsGroups :
        LET read == DecodeLiSPackageStructureMessagePackageComponentsGroups(EncodeLiSPackageStructureMessagePackageComponentsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lis Package Structure Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLisPackageStructureMessage ==
    \A message \in CheckedLisPackageStructureMessage :
        LET read == DecodeLisPackageStructureMessage(EncodeLisPackageStructureMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Start Of Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStartOfSnapshotMessage ==
    \A message \in CheckedStartOfSnapshotMessage :
        LET read == DecodeStartOfSnapshotMessage(EncodeStartOfSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Snapshot Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfSnapshotMessage ==
    \A message \in CheckedEndOfSnapshotMessage :
        LET read == DecodeEndOfSnapshotMessage(EncodeEndOfSnapshotMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Channels Configuration Message decodes back to what was encoded, and leaves nothing over *)
RoundTripChannelsConfigurationMessage ==
    \A message \in CheckedChannelsConfigurationMessage :
        LET read == DecodeChannelsConfigurationMessage(EncodeChannelsConfigurationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Optiq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptiqMessage ==
    \A message \in CheckedOptiqMessage :
        LET read == DecodeOptiqMessage(EncodeOptiqMessage(message))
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

(* A Optiq Message is selected by the Compression it is written under *)
SelectsOptiqMessageBody2 ==
    \A message \in CheckedOptiqMessageBody2 :
        LET sent == EncodeOptiqMessageBody2(message)
            read == DecodeOptiqMessageBody2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Frame is written from the bytes it frames *)
FramesOptiqMessage ==
    \A message \in CheckedOptiqMessage :
        LET bytes == EncodeOptiqMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 0

-----------------------------------------------------------------------------
(* The state the session machine will run over. It stands still until there are *)
(* transitions to take. *)

VARIABLE parsed

Init == parsed = << >>
Next == UNCHANGED parsed
Spec == Init /\ [][Next]_parsed

=============================================================================

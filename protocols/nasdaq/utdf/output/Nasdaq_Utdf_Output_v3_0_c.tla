--------------------- MODULE Nasdaq_Utdf_Output_v3_0_c ---------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Output v3.0.c                                                  *)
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
(* Note: a Message Count of 0 marks End Of Session and carries no Message. *)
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
(* Trade Report Message Short Form Message: 58 bytes                       *)
(***************************************************************************)

TradeReportMessageShortFormMessage ==
    [ marketCenterOriginator           : Sample(1),
      subMarketCenterId                : Sample(1),
      sipTimestamp                     : Sample(8),
      timestamp1                       : Sample(8),
      participantToken                 : Sample(8),
      timestamp2                       : Sample(8),
      symbolShort                      : Sample(5),
      tradeId                          : Sample(8),
      tradePriceShort                  : Sample(2),
      tradeVolumeShort                 : Sample(2),
      saleCondition                    : Sample(4),
      tradeThroughExemptFlag           : Sample(1),
      consolidatedPriceChangeIndicator : Sample(1),
      participantPriceChangeIndicator  : Sample(1) ]

EncodeTradeReportMessageShortFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolShort
        \o message.tradeId
        \o message.tradePriceShort
        \o message.tradeVolumeShort
        \o message.saleCondition
        \o message.tradeThroughExemptFlag
        \o message.consolidatedPriceChangeIndicator
        \o message.participantPriceChangeIndicator

DecodeTradeReportMessageShortFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolShort == ReadBytes(timestamp2.rest, 5) IN IF ~symbolShort.ok THEN Fail ELSE
    LET tradeId == ReadBytes(symbolShort.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradePriceShort == ReadBytes(tradeId.rest, 2) IN IF ~tradePriceShort.ok THEN Fail ELSE
    LET tradeVolumeShort == ReadBytes(tradePriceShort.rest, 2) IN IF ~tradeVolumeShort.ok THEN Fail ELSE
    LET saleCondition == ReadBytes(tradeVolumeShort.rest, 4) IN IF ~saleCondition.ok THEN Fail ELSE
    LET tradeThroughExemptFlag == ReadBytes(saleCondition.rest, 1) IN IF ~tradeThroughExemptFlag.ok THEN Fail ELSE
    LET consolidatedPriceChangeIndicator == ReadBytes(tradeThroughExemptFlag.rest, 1) IN IF ~consolidatedPriceChangeIndicator.ok THEN Fail ELSE
    LET participantPriceChangeIndicator == ReadBytes(consolidatedPriceChangeIndicator.rest, 1) IN IF ~participantPriceChangeIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator           |-> marketCenterOriginator.value,
         subMarketCenterId                |-> subMarketCenterId.value,
         sipTimestamp                     |-> sipTimestamp.value,
         timestamp1                       |-> timestamp1.value,
         participantToken                 |-> participantToken.value,
         timestamp2                       |-> timestamp2.value,
         symbolShort                      |-> symbolShort.value,
         tradeId                          |-> tradeId.value,
         tradePriceShort                  |-> tradePriceShort.value,
         tradeVolumeShort                 |-> tradeVolumeShort.value,
         saleCondition                    |-> saleCondition.value,
         tradeThroughExemptFlag           |-> tradeThroughExemptFlag.value,
         consolidatedPriceChangeIndicator |-> consolidatedPriceChangeIndicator.value,
         participantPriceChangeIndicator  |-> participantPriceChangeIndicator.value ], participantPriceChangeIndicator.rest)

ZeroTradeReportMessageShortFormMessage ==
    [ marketCenterOriginator           |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                     |-> [i \in 1 .. 8 |-> 0],
      timestamp1                       |-> [i \in 1 .. 8 |-> 0],
      participantToken                 |-> [i \in 1 .. 8 |-> 0],
      timestamp2                       |-> [i \in 1 .. 8 |-> 0],
      symbolShort                      |-> [i \in 1 .. 5 |-> 0],
      tradeId                          |-> [i \in 1 .. 8 |-> 0],
      tradePriceShort                  |-> [i \in 1 .. 2 |-> 0],
      tradeVolumeShort                 |-> [i \in 1 .. 2 |-> 0],
      saleCondition                    |-> [i \in 1 .. 4 |-> 0],
      tradeThroughExemptFlag           |-> [i \in 1 .. 1 |-> 0],
      consolidatedPriceChangeIndicator |-> [i \in 1 .. 1 |-> 0],
      participantPriceChangeIndicator  |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Report Message Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessageShortFormMessage ==
    { ZeroTradeReportMessageShortFormMessage }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.symbolShort = one] : one \in Sample(5) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.tradePriceShort = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.tradeVolumeShort = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.saleCondition = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.tradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.consolidatedPriceChangeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessageShortFormMessage EXCEPT !.participantPriceChangeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Report Message Long Form Message: 74 bytes                        *)
(***************************************************************************)

TradeReportMessageLongFormMessage ==
    [ marketCenterOriginator           : Sample(1),
      subMarketCenterId                : Sample(1),
      sipTimestamp                     : Sample(8),
      timestamp1                       : Sample(8),
      participantToken                 : Sample(8),
      timestamp2                       : Sample(8),
      symbolLong                       : Sample(11),
      tradeId                          : Sample(8),
      tradePriceLong                   : Sample(8),
      tradeVolumeLong                  : Sample(4),
      saleCondition                    : Sample(4),
      tradeThroughExemptFlag           : Sample(1),
      sellersSaleDays                  : Sample(2),
      consolidatedPriceChangeIndicator : Sample(1),
      participantPriceChangeIndicator  : Sample(1) ]

EncodeTradeReportMessageLongFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.tradeId
        \o message.tradePriceLong
        \o message.tradeVolumeLong
        \o message.saleCondition
        \o message.tradeThroughExemptFlag
        \o message.sellersSaleDays
        \o message.consolidatedPriceChangeIndicator
        \o message.participantPriceChangeIndicator

DecodeTradeReportMessageLongFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradeId == ReadBytes(symbolLong.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradePriceLong == ReadBytes(tradeId.rest, 8) IN IF ~tradePriceLong.ok THEN Fail ELSE
    LET tradeVolumeLong == ReadBytes(tradePriceLong.rest, 4) IN IF ~tradeVolumeLong.ok THEN Fail ELSE
    LET saleCondition == ReadBytes(tradeVolumeLong.rest, 4) IN IF ~saleCondition.ok THEN Fail ELSE
    LET tradeThroughExemptFlag == ReadBytes(saleCondition.rest, 1) IN IF ~tradeThroughExemptFlag.ok THEN Fail ELSE
    LET sellersSaleDays == ReadBytes(tradeThroughExemptFlag.rest, 2) IN IF ~sellersSaleDays.ok THEN Fail ELSE
    LET consolidatedPriceChangeIndicator == ReadBytes(sellersSaleDays.rest, 1) IN IF ~consolidatedPriceChangeIndicator.ok THEN Fail ELSE
    LET participantPriceChangeIndicator == ReadBytes(consolidatedPriceChangeIndicator.rest, 1) IN IF ~participantPriceChangeIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator           |-> marketCenterOriginator.value,
         subMarketCenterId                |-> subMarketCenterId.value,
         sipTimestamp                     |-> sipTimestamp.value,
         timestamp1                       |-> timestamp1.value,
         participantToken                 |-> participantToken.value,
         timestamp2                       |-> timestamp2.value,
         symbolLong                       |-> symbolLong.value,
         tradeId                          |-> tradeId.value,
         tradePriceLong                   |-> tradePriceLong.value,
         tradeVolumeLong                  |-> tradeVolumeLong.value,
         saleCondition                    |-> saleCondition.value,
         tradeThroughExemptFlag           |-> tradeThroughExemptFlag.value,
         sellersSaleDays                  |-> sellersSaleDays.value,
         consolidatedPriceChangeIndicator |-> consolidatedPriceChangeIndicator.value,
         participantPriceChangeIndicator  |-> participantPriceChangeIndicator.value ], participantPriceChangeIndicator.rest)

ZeroTradeReportMessageLongFormMessage ==
    [ marketCenterOriginator           |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                     |-> [i \in 1 .. 8 |-> 0],
      timestamp1                       |-> [i \in 1 .. 8 |-> 0],
      participantToken                 |-> [i \in 1 .. 8 |-> 0],
      timestamp2                       |-> [i \in 1 .. 8 |-> 0],
      symbolLong                       |-> [i \in 1 .. 11 |-> 0],
      tradeId                          |-> [i \in 1 .. 8 |-> 0],
      tradePriceLong                   |-> [i \in 1 .. 8 |-> 0],
      tradeVolumeLong                  |-> [i \in 1 .. 4 |-> 0],
      saleCondition                    |-> [i \in 1 .. 4 |-> 0],
      tradeThroughExemptFlag           |-> [i \in 1 .. 1 |-> 0],
      sellersSaleDays                  |-> [i \in 1 .. 2 |-> 0],
      consolidatedPriceChangeIndicator |-> [i \in 1 .. 1 |-> 0],
      participantPriceChangeIndicator  |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Report Message Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessageLongFormMessage ==
    { ZeroTradeReportMessageLongFormMessage }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.tradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.tradeVolumeLong = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.saleCondition = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.tradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.sellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.consolidatedPriceChangeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessageLongFormMessage EXCEPT !.participantPriceChangeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Cancel Error Message: 139 bytes                                   *)
(***************************************************************************)

TradeCancelErrorMessage ==
    [ marketCenterOriginator           : Sample(1),
      subMarketCenterId                : Sample(1),
      sipTimestamp                     : Sample(8),
      timestamp1                       : Sample(8),
      participantToken                 : Sample(8),
      timestamp2                       : Sample(8),
      symbolLong                       : Sample(11),
      tradeCancellationType            : Sample(1),
      originalTradeId                  : Sample(8),
      originalTradePrice               : Sample(8),
      originalVolumeShort              : Sample(4),
      originalSaleCondition            : Sample(4),
      originalTradeThroughExemptFlag   : Sample(1),
      originalSellersSaleDays          : Sample(2),
      consolidatedHighPrice            : Sample(8),
      consolidatedLowPrice             : Sample(8),
      consolidatedLastPrice            : Sample(8),
      consolidatedVolume               : Sample(8),
      consolidatedPriceChangeIndicator : Sample(1),
      consolidatedLastPriceOriginator  : Sample(1),
      marketParticipantHighPrice       : Sample(8),
      marketParticipantLowPrice        : Sample(8),
      marketParticipantLastPrice       : Sample(8),
      marketParticipantVolume          : Sample(8) ]

EncodeTradeCancelErrorMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.tradeCancellationType
        \o message.originalTradeId
        \o message.originalTradePrice
        \o message.originalVolumeShort
        \o message.originalSaleCondition
        \o message.originalTradeThroughExemptFlag
        \o message.originalSellersSaleDays
        \o message.consolidatedHighPrice
        \o message.consolidatedLowPrice
        \o message.consolidatedLastPrice
        \o message.consolidatedVolume
        \o message.consolidatedPriceChangeIndicator
        \o message.consolidatedLastPriceOriginator
        \o message.marketParticipantHighPrice
        \o message.marketParticipantLowPrice
        \o message.marketParticipantLastPrice
        \o message.marketParticipantVolume

DecodeTradeCancelErrorMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradeCancellationType == ReadBytes(symbolLong.rest, 1) IN IF ~tradeCancellationType.ok THEN Fail ELSE
    LET originalTradeId == ReadBytes(tradeCancellationType.rest, 8) IN IF ~originalTradeId.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeId.rest, 8) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalVolumeShort == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalVolumeShort.ok THEN Fail ELSE
    LET originalSaleCondition == ReadBytes(originalVolumeShort.rest, 4) IN IF ~originalSaleCondition.ok THEN Fail ELSE
    LET originalTradeThroughExemptFlag == ReadBytes(originalSaleCondition.rest, 1) IN IF ~originalTradeThroughExemptFlag.ok THEN Fail ELSE
    LET originalSellersSaleDays == ReadBytes(originalTradeThroughExemptFlag.rest, 2) IN IF ~originalSellersSaleDays.ok THEN Fail ELSE
    LET consolidatedHighPrice == ReadBytes(originalSellersSaleDays.rest, 8) IN IF ~consolidatedHighPrice.ok THEN Fail ELSE
    LET consolidatedLowPrice == ReadBytes(consolidatedHighPrice.rest, 8) IN IF ~consolidatedLowPrice.ok THEN Fail ELSE
    LET consolidatedLastPrice == ReadBytes(consolidatedLowPrice.rest, 8) IN IF ~consolidatedLastPrice.ok THEN Fail ELSE
    LET consolidatedVolume == ReadBytes(consolidatedLastPrice.rest, 8) IN IF ~consolidatedVolume.ok THEN Fail ELSE
    LET consolidatedPriceChangeIndicator == ReadBytes(consolidatedVolume.rest, 1) IN IF ~consolidatedPriceChangeIndicator.ok THEN Fail ELSE
    LET consolidatedLastPriceOriginator == ReadBytes(consolidatedPriceChangeIndicator.rest, 1) IN IF ~consolidatedLastPriceOriginator.ok THEN Fail ELSE
    LET marketParticipantHighPrice == ReadBytes(consolidatedLastPriceOriginator.rest, 8) IN IF ~marketParticipantHighPrice.ok THEN Fail ELSE
    LET marketParticipantLowPrice == ReadBytes(marketParticipantHighPrice.rest, 8) IN IF ~marketParticipantLowPrice.ok THEN Fail ELSE
    LET marketParticipantLastPrice == ReadBytes(marketParticipantLowPrice.rest, 8) IN IF ~marketParticipantLastPrice.ok THEN Fail ELSE
    LET marketParticipantVolume == ReadBytes(marketParticipantLastPrice.rest, 8) IN IF ~marketParticipantVolume.ok THEN Fail ELSE
    Ok([ marketCenterOriginator           |-> marketCenterOriginator.value,
         subMarketCenterId                |-> subMarketCenterId.value,
         sipTimestamp                     |-> sipTimestamp.value,
         timestamp1                       |-> timestamp1.value,
         participantToken                 |-> participantToken.value,
         timestamp2                       |-> timestamp2.value,
         symbolLong                       |-> symbolLong.value,
         tradeCancellationType            |-> tradeCancellationType.value,
         originalTradeId                  |-> originalTradeId.value,
         originalTradePrice               |-> originalTradePrice.value,
         originalVolumeShort              |-> originalVolumeShort.value,
         originalSaleCondition            |-> originalSaleCondition.value,
         originalTradeThroughExemptFlag   |-> originalTradeThroughExemptFlag.value,
         originalSellersSaleDays          |-> originalSellersSaleDays.value,
         consolidatedHighPrice            |-> consolidatedHighPrice.value,
         consolidatedLowPrice             |-> consolidatedLowPrice.value,
         consolidatedLastPrice            |-> consolidatedLastPrice.value,
         consolidatedVolume               |-> consolidatedVolume.value,
         consolidatedPriceChangeIndicator |-> consolidatedPriceChangeIndicator.value,
         consolidatedLastPriceOriginator  |-> consolidatedLastPriceOriginator.value,
         marketParticipantHighPrice       |-> marketParticipantHighPrice.value,
         marketParticipantLowPrice        |-> marketParticipantLowPrice.value,
         marketParticipantLastPrice       |-> marketParticipantLastPrice.value,
         marketParticipantVolume          |-> marketParticipantVolume.value ], marketParticipantVolume.rest)

ZeroTradeCancelErrorMessage ==
    [ marketCenterOriginator           |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                     |-> [i \in 1 .. 8 |-> 0],
      timestamp1                       |-> [i \in 1 .. 8 |-> 0],
      participantToken                 |-> [i \in 1 .. 8 |-> 0],
      timestamp2                       |-> [i \in 1 .. 8 |-> 0],
      symbolLong                       |-> [i \in 1 .. 11 |-> 0],
      tradeCancellationType            |-> [i \in 1 .. 1 |-> 0],
      originalTradeId                  |-> [i \in 1 .. 8 |-> 0],
      originalTradePrice               |-> [i \in 1 .. 8 |-> 0],
      originalVolumeShort              |-> [i \in 1 .. 4 |-> 0],
      originalSaleCondition            |-> [i \in 1 .. 4 |-> 0],
      originalTradeThroughExemptFlag   |-> [i \in 1 .. 1 |-> 0],
      originalSellersSaleDays          |-> [i \in 1 .. 2 |-> 0],
      consolidatedHighPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedLowPrice             |-> [i \in 1 .. 8 |-> 0],
      consolidatedLastPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedVolume               |-> [i \in 1 .. 8 |-> 0],
      consolidatedPriceChangeIndicator |-> [i \in 1 .. 1 |-> 0],
      consolidatedLastPriceOriginator  |-> [i \in 1 .. 1 |-> 0],
      marketParticipantHighPrice       |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLowPrice        |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLastPrice       |-> [i \in 1 .. 8 |-> 0],
      marketParticipantVolume          |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Cancel Error Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelErrorMessage ==
    { ZeroTradeCancelErrorMessage }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.tradeCancellationType = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalVolumeShort = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalSaleCondition = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalSellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.consolidatedHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.consolidatedLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.consolidatedLastPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.consolidatedVolume = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.consolidatedPriceChangeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.consolidatedLastPriceOriginator = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.marketParticipantHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.marketParticipantLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.marketParticipantLastPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.marketParticipantVolume = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Correction Message: 165 bytes                                     *)
(***************************************************************************)

TradeCorrectionMessage ==
    [ marketCenterOriginator           : Sample(1),
      subMarketCenterId                : Sample(1),
      sipTimestamp                     : Sample(8),
      timestamp1                       : Sample(8),
      participantToken                 : Sample(8),
      timestamp2                       : Sample(8),
      symbolLong                       : Sample(11),
      originalTradeId                  : Sample(8),
      originalTradePrice               : Sample(8),
      originalVolumeShort              : Sample(4),
      originalSaleCondition            : Sample(4),
      originalTradeThroughExemptFlag   : Sample(1),
      originalSellersSaleDays          : Sample(2),
      correctedTradeId                 : Sample(8),
      correctedTradePrice              : Sample(8),
      correctedVolumeShort             : Sample(4),
      correctedSaleCondition           : Sample(4),
      correctedTradeThroughExemptFlag  : Sample(1),
      correctedSellersSaleDays         : Sample(2),
      consolidatedHighPrice            : Sample(8),
      consolidatedLowPrice             : Sample(8),
      consolidatedLastPrice            : Sample(8),
      consolidatedVolume               : Sample(8),
      consolidatedPriceChangeIndicator : Sample(1),
      consolidatedLastPriceOriginator  : Sample(1),
      marketParticipantHighPrice       : Sample(8),
      marketParticipantLowPrice        : Sample(8),
      marketParticipantLastPrice       : Sample(8),
      marketParticipantVolume          : Sample(8) ]

EncodeTradeCorrectionMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.originalTradeId
        \o message.originalTradePrice
        \o message.originalVolumeShort
        \o message.originalSaleCondition
        \o message.originalTradeThroughExemptFlag
        \o message.originalSellersSaleDays
        \o message.correctedTradeId
        \o message.correctedTradePrice
        \o message.correctedVolumeShort
        \o message.correctedSaleCondition
        \o message.correctedTradeThroughExemptFlag
        \o message.correctedSellersSaleDays
        \o message.consolidatedHighPrice
        \o message.consolidatedLowPrice
        \o message.consolidatedLastPrice
        \o message.consolidatedVolume
        \o message.consolidatedPriceChangeIndicator
        \o message.consolidatedLastPriceOriginator
        \o message.marketParticipantHighPrice
        \o message.marketParticipantLowPrice
        \o message.marketParticipantLastPrice
        \o message.marketParticipantVolume

DecodeTradeCorrectionMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET originalTradeId == ReadBytes(symbolLong.rest, 8) IN IF ~originalTradeId.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeId.rest, 8) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalVolumeShort == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalVolumeShort.ok THEN Fail ELSE
    LET originalSaleCondition == ReadBytes(originalVolumeShort.rest, 4) IN IF ~originalSaleCondition.ok THEN Fail ELSE
    LET originalTradeThroughExemptFlag == ReadBytes(originalSaleCondition.rest, 1) IN IF ~originalTradeThroughExemptFlag.ok THEN Fail ELSE
    LET originalSellersSaleDays == ReadBytes(originalTradeThroughExemptFlag.rest, 2) IN IF ~originalSellersSaleDays.ok THEN Fail ELSE
    LET correctedTradeId == ReadBytes(originalSellersSaleDays.rest, 8) IN IF ~correctedTradeId.ok THEN Fail ELSE
    LET correctedTradePrice == ReadBytes(correctedTradeId.rest, 8) IN IF ~correctedTradePrice.ok THEN Fail ELSE
    LET correctedVolumeShort == ReadBytes(correctedTradePrice.rest, 4) IN IF ~correctedVolumeShort.ok THEN Fail ELSE
    LET correctedSaleCondition == ReadBytes(correctedVolumeShort.rest, 4) IN IF ~correctedSaleCondition.ok THEN Fail ELSE
    LET correctedTradeThroughExemptFlag == ReadBytes(correctedSaleCondition.rest, 1) IN IF ~correctedTradeThroughExemptFlag.ok THEN Fail ELSE
    LET correctedSellersSaleDays == ReadBytes(correctedTradeThroughExemptFlag.rest, 2) IN IF ~correctedSellersSaleDays.ok THEN Fail ELSE
    LET consolidatedHighPrice == ReadBytes(correctedSellersSaleDays.rest, 8) IN IF ~consolidatedHighPrice.ok THEN Fail ELSE
    LET consolidatedLowPrice == ReadBytes(consolidatedHighPrice.rest, 8) IN IF ~consolidatedLowPrice.ok THEN Fail ELSE
    LET consolidatedLastPrice == ReadBytes(consolidatedLowPrice.rest, 8) IN IF ~consolidatedLastPrice.ok THEN Fail ELSE
    LET consolidatedVolume == ReadBytes(consolidatedLastPrice.rest, 8) IN IF ~consolidatedVolume.ok THEN Fail ELSE
    LET consolidatedPriceChangeIndicator == ReadBytes(consolidatedVolume.rest, 1) IN IF ~consolidatedPriceChangeIndicator.ok THEN Fail ELSE
    LET consolidatedLastPriceOriginator == ReadBytes(consolidatedPriceChangeIndicator.rest, 1) IN IF ~consolidatedLastPriceOriginator.ok THEN Fail ELSE
    LET marketParticipantHighPrice == ReadBytes(consolidatedLastPriceOriginator.rest, 8) IN IF ~marketParticipantHighPrice.ok THEN Fail ELSE
    LET marketParticipantLowPrice == ReadBytes(marketParticipantHighPrice.rest, 8) IN IF ~marketParticipantLowPrice.ok THEN Fail ELSE
    LET marketParticipantLastPrice == ReadBytes(marketParticipantLowPrice.rest, 8) IN IF ~marketParticipantLastPrice.ok THEN Fail ELSE
    LET marketParticipantVolume == ReadBytes(marketParticipantLastPrice.rest, 8) IN IF ~marketParticipantVolume.ok THEN Fail ELSE
    Ok([ marketCenterOriginator           |-> marketCenterOriginator.value,
         subMarketCenterId                |-> subMarketCenterId.value,
         sipTimestamp                     |-> sipTimestamp.value,
         timestamp1                       |-> timestamp1.value,
         participantToken                 |-> participantToken.value,
         timestamp2                       |-> timestamp2.value,
         symbolLong                       |-> symbolLong.value,
         originalTradeId                  |-> originalTradeId.value,
         originalTradePrice               |-> originalTradePrice.value,
         originalVolumeShort              |-> originalVolumeShort.value,
         originalSaleCondition            |-> originalSaleCondition.value,
         originalTradeThroughExemptFlag   |-> originalTradeThroughExemptFlag.value,
         originalSellersSaleDays          |-> originalSellersSaleDays.value,
         correctedTradeId                 |-> correctedTradeId.value,
         correctedTradePrice              |-> correctedTradePrice.value,
         correctedVolumeShort             |-> correctedVolumeShort.value,
         correctedSaleCondition           |-> correctedSaleCondition.value,
         correctedTradeThroughExemptFlag  |-> correctedTradeThroughExemptFlag.value,
         correctedSellersSaleDays         |-> correctedSellersSaleDays.value,
         consolidatedHighPrice            |-> consolidatedHighPrice.value,
         consolidatedLowPrice             |-> consolidatedLowPrice.value,
         consolidatedLastPrice            |-> consolidatedLastPrice.value,
         consolidatedVolume               |-> consolidatedVolume.value,
         consolidatedPriceChangeIndicator |-> consolidatedPriceChangeIndicator.value,
         consolidatedLastPriceOriginator  |-> consolidatedLastPriceOriginator.value,
         marketParticipantHighPrice       |-> marketParticipantHighPrice.value,
         marketParticipantLowPrice        |-> marketParticipantLowPrice.value,
         marketParticipantLastPrice       |-> marketParticipantLastPrice.value,
         marketParticipantVolume          |-> marketParticipantVolume.value ], marketParticipantVolume.rest)

ZeroTradeCorrectionMessage ==
    [ marketCenterOriginator           |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                     |-> [i \in 1 .. 8 |-> 0],
      timestamp1                       |-> [i \in 1 .. 8 |-> 0],
      participantToken                 |-> [i \in 1 .. 8 |-> 0],
      timestamp2                       |-> [i \in 1 .. 8 |-> 0],
      symbolLong                       |-> [i \in 1 .. 11 |-> 0],
      originalTradeId                  |-> [i \in 1 .. 8 |-> 0],
      originalTradePrice               |-> [i \in 1 .. 8 |-> 0],
      originalVolumeShort              |-> [i \in 1 .. 4 |-> 0],
      originalSaleCondition            |-> [i \in 1 .. 4 |-> 0],
      originalTradeThroughExemptFlag   |-> [i \in 1 .. 1 |-> 0],
      originalSellersSaleDays          |-> [i \in 1 .. 2 |-> 0],
      correctedTradeId                 |-> [i \in 1 .. 8 |-> 0],
      correctedTradePrice              |-> [i \in 1 .. 8 |-> 0],
      correctedVolumeShort             |-> [i \in 1 .. 4 |-> 0],
      correctedSaleCondition           |-> [i \in 1 .. 4 |-> 0],
      correctedTradeThroughExemptFlag  |-> [i \in 1 .. 1 |-> 0],
      correctedSellersSaleDays         |-> [i \in 1 .. 2 |-> 0],
      consolidatedHighPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedLowPrice             |-> [i \in 1 .. 8 |-> 0],
      consolidatedLastPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedVolume               |-> [i \in 1 .. 8 |-> 0],
      consolidatedPriceChangeIndicator |-> [i \in 1 .. 1 |-> 0],
      consolidatedLastPriceOriginator  |-> [i \in 1 .. 1 |-> 0],
      marketParticipantHighPrice       |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLowPrice        |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLastPrice       |-> [i \in 1 .. 8 |-> 0],
      marketParticipantVolume          |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionMessage ==
    { ZeroTradeCorrectionMessage }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalVolumeShort = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalSaleCondition = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalSellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedVolumeShort = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedSaleCondition = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedSellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.consolidatedHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.consolidatedLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.consolidatedLastPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.consolidatedVolume = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.consolidatedPriceChangeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.consolidatedLastPriceOriginator = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.marketParticipantHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.marketParticipantLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.marketParticipantLastPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.marketParticipantVolume = one] : one \in Sample(8) }

(***************************************************************************)
(* Prior Day As Of Trade Message: 81 bytes                                 *)
(***************************************************************************)

PriorDayAsOfTradeMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      timestamp2             : Sample(8),
      symbolLong             : Sample(11),
      tradeId                : Sample(8),
      tradePriceLong         : Sample(8),
      tradeVolumeLong        : Sample(4),
      saleCondition          : Sample(4),
      tradeThroughExemptFlag : Sample(1),
      sellersSaleDays        : Sample(2),
      asOfAction             : Sample(1),
      timestampOfTrade       : Sample(8) ]

EncodePriorDayAsOfTradeMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.tradeId
        \o message.tradePriceLong
        \o message.tradeVolumeLong
        \o message.saleCondition
        \o message.tradeThroughExemptFlag
        \o message.sellersSaleDays
        \o message.asOfAction
        \o message.timestampOfTrade

DecodePriorDayAsOfTradeMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradeId == ReadBytes(symbolLong.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradePriceLong == ReadBytes(tradeId.rest, 8) IN IF ~tradePriceLong.ok THEN Fail ELSE
    LET tradeVolumeLong == ReadBytes(tradePriceLong.rest, 4) IN IF ~tradeVolumeLong.ok THEN Fail ELSE
    LET saleCondition == ReadBytes(tradeVolumeLong.rest, 4) IN IF ~saleCondition.ok THEN Fail ELSE
    LET tradeThroughExemptFlag == ReadBytes(saleCondition.rest, 1) IN IF ~tradeThroughExemptFlag.ok THEN Fail ELSE
    LET sellersSaleDays == ReadBytes(tradeThroughExemptFlag.rest, 2) IN IF ~sellersSaleDays.ok THEN Fail ELSE
    LET asOfAction == ReadBytes(sellersSaleDays.rest, 1) IN IF ~asOfAction.ok THEN Fail ELSE
    LET timestampOfTrade == ReadBytes(asOfAction.rest, 8) IN IF ~timestampOfTrade.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         timestamp2             |-> timestamp2.value,
         symbolLong             |-> symbolLong.value,
         tradeId                |-> tradeId.value,
         tradePriceLong         |-> tradePriceLong.value,
         tradeVolumeLong        |-> tradeVolumeLong.value,
         saleCondition          |-> saleCondition.value,
         tradeThroughExemptFlag |-> tradeThroughExemptFlag.value,
         sellersSaleDays        |-> sellersSaleDays.value,
         asOfAction             |-> asOfAction.value,
         timestampOfTrade       |-> timestampOfTrade.value ], timestampOfTrade.rest)

ZeroPriorDayAsOfTradeMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      timestamp2             |-> [i \in 1 .. 8 |-> 0],
      symbolLong             |-> [i \in 1 .. 11 |-> 0],
      tradeId                |-> [i \in 1 .. 8 |-> 0],
      tradePriceLong         |-> [i \in 1 .. 8 |-> 0],
      tradeVolumeLong        |-> [i \in 1 .. 4 |-> 0],
      saleCondition          |-> [i \in 1 .. 4 |-> 0],
      tradeThroughExemptFlag |-> [i \in 1 .. 1 |-> 0],
      sellersSaleDays        |-> [i \in 1 .. 2 |-> 0],
      asOfAction             |-> [i \in 1 .. 1 |-> 0],
      timestampOfTrade       |-> [i \in 1 .. 8 |-> 0] ]

(* Prior Day As Of Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedPriorDayAsOfTradeMessage ==
    { ZeroPriorDayAsOfTradeMessage }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.tradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.tradeVolumeLong = one] : one \in Sample(4) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.saleCondition = one] : one \in Sample(4) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.tradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.sellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.asOfAction = one] : one \in Sample(1) }
        \cup { [ZeroPriorDayAsOfTradeMessage EXCEPT !.timestampOfTrade = one] : one \in Sample(8) }

(***************************************************************************)
(* Fractional Trade Report Message Short Form Message: 64 bytes            *)
(***************************************************************************)

FractionalTradeReportMessageShortFormMessage ==
    [ marketCenterOriginator           : Sample(1),
      subMarketCenterId                : Sample(1),
      sipTimestamp                     : Sample(8),
      timestamp1                       : Sample(8),
      participantToken                 : Sample(8),
      timestamp2                       : Sample(8),
      symbolShort                      : Sample(5),
      tradeId                          : Sample(8),
      tradePriceShort                  : Sample(2),
      tradeVolume                      : Sample(8),
      saleCondition                    : Sample(4),
      tradeThroughExemptFlag           : Sample(1),
      consolidatedPriceChangeIndicator : Sample(1),
      participantPriceChangeIndicator  : Sample(1) ]

EncodeFractionalTradeReportMessageShortFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolShort
        \o message.tradeId
        \o message.tradePriceShort
        \o message.tradeVolume
        \o message.saleCondition
        \o message.tradeThroughExemptFlag
        \o message.consolidatedPriceChangeIndicator
        \o message.participantPriceChangeIndicator

DecodeFractionalTradeReportMessageShortFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolShort == ReadBytes(timestamp2.rest, 5) IN IF ~symbolShort.ok THEN Fail ELSE
    LET tradeId == ReadBytes(symbolShort.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradePriceShort == ReadBytes(tradeId.rest, 2) IN IF ~tradePriceShort.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(tradePriceShort.rest, 8) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET saleCondition == ReadBytes(tradeVolume.rest, 4) IN IF ~saleCondition.ok THEN Fail ELSE
    LET tradeThroughExemptFlag == ReadBytes(saleCondition.rest, 1) IN IF ~tradeThroughExemptFlag.ok THEN Fail ELSE
    LET consolidatedPriceChangeIndicator == ReadBytes(tradeThroughExemptFlag.rest, 1) IN IF ~consolidatedPriceChangeIndicator.ok THEN Fail ELSE
    LET participantPriceChangeIndicator == ReadBytes(consolidatedPriceChangeIndicator.rest, 1) IN IF ~participantPriceChangeIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator           |-> marketCenterOriginator.value,
         subMarketCenterId                |-> subMarketCenterId.value,
         sipTimestamp                     |-> sipTimestamp.value,
         timestamp1                       |-> timestamp1.value,
         participantToken                 |-> participantToken.value,
         timestamp2                       |-> timestamp2.value,
         symbolShort                      |-> symbolShort.value,
         tradeId                          |-> tradeId.value,
         tradePriceShort                  |-> tradePriceShort.value,
         tradeVolume                      |-> tradeVolume.value,
         saleCondition                    |-> saleCondition.value,
         tradeThroughExemptFlag           |-> tradeThroughExemptFlag.value,
         consolidatedPriceChangeIndicator |-> consolidatedPriceChangeIndicator.value,
         participantPriceChangeIndicator  |-> participantPriceChangeIndicator.value ], participantPriceChangeIndicator.rest)

ZeroFractionalTradeReportMessageShortFormMessage ==
    [ marketCenterOriginator           |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                     |-> [i \in 1 .. 8 |-> 0],
      timestamp1                       |-> [i \in 1 .. 8 |-> 0],
      participantToken                 |-> [i \in 1 .. 8 |-> 0],
      timestamp2                       |-> [i \in 1 .. 8 |-> 0],
      symbolShort                      |-> [i \in 1 .. 5 |-> 0],
      tradeId                          |-> [i \in 1 .. 8 |-> 0],
      tradePriceShort                  |-> [i \in 1 .. 2 |-> 0],
      tradeVolume                      |-> [i \in 1 .. 8 |-> 0],
      saleCondition                    |-> [i \in 1 .. 4 |-> 0],
      tradeThroughExemptFlag           |-> [i \in 1 .. 1 |-> 0],
      consolidatedPriceChangeIndicator |-> [i \in 1 .. 1 |-> 0],
      participantPriceChangeIndicator  |-> [i \in 1 .. 1 |-> 0] ]

(* Fractional Trade Report Message Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalTradeReportMessageShortFormMessage ==
    { ZeroFractionalTradeReportMessageShortFormMessage }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.symbolShort = one] : one \in Sample(5) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.tradePriceShort = one] : one \in Sample(2) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.tradeVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.saleCondition = one] : one \in Sample(4) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.tradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.consolidatedPriceChangeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeReportMessageShortFormMessage EXCEPT !.participantPriceChangeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Fractional Trade Report Message Long Form Message: 78 bytes             *)
(***************************************************************************)

FractionalTradeReportMessageLongFormMessage ==
    [ marketCenterOriginator           : Sample(1),
      subMarketCenterId                : Sample(1),
      sipTimestamp                     : Sample(8),
      timestamp1                       : Sample(8),
      participantToken                 : Sample(8),
      timestamp2                       : Sample(8),
      symbolLong                       : Sample(11),
      tradeId                          : Sample(8),
      tradePriceLong                   : Sample(8),
      tradeVolume                      : Sample(8),
      saleCondition                    : Sample(4),
      tradeThroughExemptFlag           : Sample(1),
      sellersSaleDays                  : Sample(2),
      consolidatedPriceChangeIndicator : Sample(1),
      participantPriceChangeIndicator  : Sample(1) ]

EncodeFractionalTradeReportMessageLongFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.tradeId
        \o message.tradePriceLong
        \o message.tradeVolume
        \o message.saleCondition
        \o message.tradeThroughExemptFlag
        \o message.sellersSaleDays
        \o message.consolidatedPriceChangeIndicator
        \o message.participantPriceChangeIndicator

DecodeFractionalTradeReportMessageLongFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradeId == ReadBytes(symbolLong.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradePriceLong == ReadBytes(tradeId.rest, 8) IN IF ~tradePriceLong.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(tradePriceLong.rest, 8) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET saleCondition == ReadBytes(tradeVolume.rest, 4) IN IF ~saleCondition.ok THEN Fail ELSE
    LET tradeThroughExemptFlag == ReadBytes(saleCondition.rest, 1) IN IF ~tradeThroughExemptFlag.ok THEN Fail ELSE
    LET sellersSaleDays == ReadBytes(tradeThroughExemptFlag.rest, 2) IN IF ~sellersSaleDays.ok THEN Fail ELSE
    LET consolidatedPriceChangeIndicator == ReadBytes(sellersSaleDays.rest, 1) IN IF ~consolidatedPriceChangeIndicator.ok THEN Fail ELSE
    LET participantPriceChangeIndicator == ReadBytes(consolidatedPriceChangeIndicator.rest, 1) IN IF ~participantPriceChangeIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator           |-> marketCenterOriginator.value,
         subMarketCenterId                |-> subMarketCenterId.value,
         sipTimestamp                     |-> sipTimestamp.value,
         timestamp1                       |-> timestamp1.value,
         participantToken                 |-> participantToken.value,
         timestamp2                       |-> timestamp2.value,
         symbolLong                       |-> symbolLong.value,
         tradeId                          |-> tradeId.value,
         tradePriceLong                   |-> tradePriceLong.value,
         tradeVolume                      |-> tradeVolume.value,
         saleCondition                    |-> saleCondition.value,
         tradeThroughExemptFlag           |-> tradeThroughExemptFlag.value,
         sellersSaleDays                  |-> sellersSaleDays.value,
         consolidatedPriceChangeIndicator |-> consolidatedPriceChangeIndicator.value,
         participantPriceChangeIndicator  |-> participantPriceChangeIndicator.value ], participantPriceChangeIndicator.rest)

ZeroFractionalTradeReportMessageLongFormMessage ==
    [ marketCenterOriginator           |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                     |-> [i \in 1 .. 8 |-> 0],
      timestamp1                       |-> [i \in 1 .. 8 |-> 0],
      participantToken                 |-> [i \in 1 .. 8 |-> 0],
      timestamp2                       |-> [i \in 1 .. 8 |-> 0],
      symbolLong                       |-> [i \in 1 .. 11 |-> 0],
      tradeId                          |-> [i \in 1 .. 8 |-> 0],
      tradePriceLong                   |-> [i \in 1 .. 8 |-> 0],
      tradeVolume                      |-> [i \in 1 .. 8 |-> 0],
      saleCondition                    |-> [i \in 1 .. 4 |-> 0],
      tradeThroughExemptFlag           |-> [i \in 1 .. 1 |-> 0],
      sellersSaleDays                  |-> [i \in 1 .. 2 |-> 0],
      consolidatedPriceChangeIndicator |-> [i \in 1 .. 1 |-> 0],
      participantPriceChangeIndicator  |-> [i \in 1 .. 1 |-> 0] ]

(* Fractional Trade Report Message Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalTradeReportMessageLongFormMessage ==
    { ZeroFractionalTradeReportMessageLongFormMessage }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.tradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.tradeVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.saleCondition = one] : one \in Sample(4) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.tradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.sellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.consolidatedPriceChangeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeReportMessageLongFormMessage EXCEPT !.participantPriceChangeIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Fractional Trade Cancel Error Message: 143 bytes                        *)
(***************************************************************************)

FractionalTradeCancelErrorMessage ==
    [ marketCenterOriginator           : Sample(1),
      subMarketCenterId                : Sample(1),
      sipTimestamp                     : Sample(8),
      timestamp1                       : Sample(8),
      participantToken                 : Sample(8),
      timestamp2                       : Sample(8),
      symbolLong                       : Sample(11),
      tradeCancellationType            : Sample(1),
      originalTradeId                  : Sample(8),
      originalTradePrice               : Sample(8),
      originalVolumeLong               : Sample(8),
      originalSaleCondition            : Sample(4),
      originalTradeThroughExemptFlag   : Sample(1),
      originalSellersSaleDays          : Sample(2),
      consolidatedHighPrice            : Sample(8),
      consolidatedLowPrice             : Sample(8),
      consolidatedLastPrice            : Sample(8),
      consolidatedVolume               : Sample(8),
      consolidatedPriceChangeIndicator : Sample(1),
      consolidatedLastPriceOriginator  : Sample(1),
      marketParticipantHighPrice       : Sample(8),
      marketParticipantLowPrice        : Sample(8),
      marketParticipantLastPrice       : Sample(8),
      marketParticipantVolume          : Sample(8) ]

EncodeFractionalTradeCancelErrorMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.tradeCancellationType
        \o message.originalTradeId
        \o message.originalTradePrice
        \o message.originalVolumeLong
        \o message.originalSaleCondition
        \o message.originalTradeThroughExemptFlag
        \o message.originalSellersSaleDays
        \o message.consolidatedHighPrice
        \o message.consolidatedLowPrice
        \o message.consolidatedLastPrice
        \o message.consolidatedVolume
        \o message.consolidatedPriceChangeIndicator
        \o message.consolidatedLastPriceOriginator
        \o message.marketParticipantHighPrice
        \o message.marketParticipantLowPrice
        \o message.marketParticipantLastPrice
        \o message.marketParticipantVolume

DecodeFractionalTradeCancelErrorMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradeCancellationType == ReadBytes(symbolLong.rest, 1) IN IF ~tradeCancellationType.ok THEN Fail ELSE
    LET originalTradeId == ReadBytes(tradeCancellationType.rest, 8) IN IF ~originalTradeId.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeId.rest, 8) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalVolumeLong == ReadBytes(originalTradePrice.rest, 8) IN IF ~originalVolumeLong.ok THEN Fail ELSE
    LET originalSaleCondition == ReadBytes(originalVolumeLong.rest, 4) IN IF ~originalSaleCondition.ok THEN Fail ELSE
    LET originalTradeThroughExemptFlag == ReadBytes(originalSaleCondition.rest, 1) IN IF ~originalTradeThroughExemptFlag.ok THEN Fail ELSE
    LET originalSellersSaleDays == ReadBytes(originalTradeThroughExemptFlag.rest, 2) IN IF ~originalSellersSaleDays.ok THEN Fail ELSE
    LET consolidatedHighPrice == ReadBytes(originalSellersSaleDays.rest, 8) IN IF ~consolidatedHighPrice.ok THEN Fail ELSE
    LET consolidatedLowPrice == ReadBytes(consolidatedHighPrice.rest, 8) IN IF ~consolidatedLowPrice.ok THEN Fail ELSE
    LET consolidatedLastPrice == ReadBytes(consolidatedLowPrice.rest, 8) IN IF ~consolidatedLastPrice.ok THEN Fail ELSE
    LET consolidatedVolume == ReadBytes(consolidatedLastPrice.rest, 8) IN IF ~consolidatedVolume.ok THEN Fail ELSE
    LET consolidatedPriceChangeIndicator == ReadBytes(consolidatedVolume.rest, 1) IN IF ~consolidatedPriceChangeIndicator.ok THEN Fail ELSE
    LET consolidatedLastPriceOriginator == ReadBytes(consolidatedPriceChangeIndicator.rest, 1) IN IF ~consolidatedLastPriceOriginator.ok THEN Fail ELSE
    LET marketParticipantHighPrice == ReadBytes(consolidatedLastPriceOriginator.rest, 8) IN IF ~marketParticipantHighPrice.ok THEN Fail ELSE
    LET marketParticipantLowPrice == ReadBytes(marketParticipantHighPrice.rest, 8) IN IF ~marketParticipantLowPrice.ok THEN Fail ELSE
    LET marketParticipantLastPrice == ReadBytes(marketParticipantLowPrice.rest, 8) IN IF ~marketParticipantLastPrice.ok THEN Fail ELSE
    LET marketParticipantVolume == ReadBytes(marketParticipantLastPrice.rest, 8) IN IF ~marketParticipantVolume.ok THEN Fail ELSE
    Ok([ marketCenterOriginator           |-> marketCenterOriginator.value,
         subMarketCenterId                |-> subMarketCenterId.value,
         sipTimestamp                     |-> sipTimestamp.value,
         timestamp1                       |-> timestamp1.value,
         participantToken                 |-> participantToken.value,
         timestamp2                       |-> timestamp2.value,
         symbolLong                       |-> symbolLong.value,
         tradeCancellationType            |-> tradeCancellationType.value,
         originalTradeId                  |-> originalTradeId.value,
         originalTradePrice               |-> originalTradePrice.value,
         originalVolumeLong               |-> originalVolumeLong.value,
         originalSaleCondition            |-> originalSaleCondition.value,
         originalTradeThroughExemptFlag   |-> originalTradeThroughExemptFlag.value,
         originalSellersSaleDays          |-> originalSellersSaleDays.value,
         consolidatedHighPrice            |-> consolidatedHighPrice.value,
         consolidatedLowPrice             |-> consolidatedLowPrice.value,
         consolidatedLastPrice            |-> consolidatedLastPrice.value,
         consolidatedVolume               |-> consolidatedVolume.value,
         consolidatedPriceChangeIndicator |-> consolidatedPriceChangeIndicator.value,
         consolidatedLastPriceOriginator  |-> consolidatedLastPriceOriginator.value,
         marketParticipantHighPrice       |-> marketParticipantHighPrice.value,
         marketParticipantLowPrice        |-> marketParticipantLowPrice.value,
         marketParticipantLastPrice       |-> marketParticipantLastPrice.value,
         marketParticipantVolume          |-> marketParticipantVolume.value ], marketParticipantVolume.rest)

ZeroFractionalTradeCancelErrorMessage ==
    [ marketCenterOriginator           |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                     |-> [i \in 1 .. 8 |-> 0],
      timestamp1                       |-> [i \in 1 .. 8 |-> 0],
      participantToken                 |-> [i \in 1 .. 8 |-> 0],
      timestamp2                       |-> [i \in 1 .. 8 |-> 0],
      symbolLong                       |-> [i \in 1 .. 11 |-> 0],
      tradeCancellationType            |-> [i \in 1 .. 1 |-> 0],
      originalTradeId                  |-> [i \in 1 .. 8 |-> 0],
      originalTradePrice               |-> [i \in 1 .. 8 |-> 0],
      originalVolumeLong               |-> [i \in 1 .. 8 |-> 0],
      originalSaleCondition            |-> [i \in 1 .. 4 |-> 0],
      originalTradeThroughExemptFlag   |-> [i \in 1 .. 1 |-> 0],
      originalSellersSaleDays          |-> [i \in 1 .. 2 |-> 0],
      consolidatedHighPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedLowPrice             |-> [i \in 1 .. 8 |-> 0],
      consolidatedLastPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedVolume               |-> [i \in 1 .. 8 |-> 0],
      consolidatedPriceChangeIndicator |-> [i \in 1 .. 1 |-> 0],
      consolidatedLastPriceOriginator  |-> [i \in 1 .. 1 |-> 0],
      marketParticipantHighPrice       |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLowPrice        |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLastPrice       |-> [i \in 1 .. 8 |-> 0],
      marketParticipantVolume          |-> [i \in 1 .. 8 |-> 0] ]

(* Fractional Trade Cancel Error Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalTradeCancelErrorMessage ==
    { ZeroFractionalTradeCancelErrorMessage }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.tradeCancellationType = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.originalTradeId = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.originalTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.originalVolumeLong = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.originalSaleCondition = one] : one \in Sample(4) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.originalTradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.originalSellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.consolidatedHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.consolidatedLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.consolidatedLastPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.consolidatedVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.consolidatedPriceChangeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.consolidatedLastPriceOriginator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.marketParticipantHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.marketParticipantLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.marketParticipantLastPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCancelErrorMessage EXCEPT !.marketParticipantVolume = one] : one \in Sample(8) }

(***************************************************************************)
(* Fractional Trade Correction Message: 173 bytes                          *)
(***************************************************************************)

FractionalTradeCorrectionMessage ==
    [ marketCenterOriginator           : Sample(1),
      subMarketCenterId                : Sample(1),
      sipTimestamp                     : Sample(8),
      timestamp1                       : Sample(8),
      participantToken                 : Sample(8),
      timestamp2                       : Sample(8),
      symbolLong                       : Sample(11),
      originalTradeId                  : Sample(8),
      originalTradePrice               : Sample(8),
      originalVolumeLong               : Sample(8),
      originalSaleCondition            : Sample(4),
      originalTradeThroughExemptFlag   : Sample(1),
      originalSellersSaleDays          : Sample(2),
      correctedTradeId                 : Sample(8),
      correctedTradePrice              : Sample(8),
      correctedVolumeLong              : Sample(8),
      correctedSaleCondition           : Sample(4),
      correctedTradeThroughExemptFlag  : Sample(1),
      correctedSellersSaleDays         : Sample(2),
      consolidatedHighPrice            : Sample(8),
      consolidatedLowPrice             : Sample(8),
      consolidatedLastPrice            : Sample(8),
      consolidatedVolume               : Sample(8),
      consolidatedPriceChangeIndicator : Sample(1),
      consolidatedLastPriceOriginator  : Sample(1),
      marketParticipantHighPrice       : Sample(8),
      marketParticipantLowPrice        : Sample(8),
      marketParticipantLastPrice       : Sample(8),
      marketParticipantVolume          : Sample(8) ]

EncodeFractionalTradeCorrectionMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.originalTradeId
        \o message.originalTradePrice
        \o message.originalVolumeLong
        \o message.originalSaleCondition
        \o message.originalTradeThroughExemptFlag
        \o message.originalSellersSaleDays
        \o message.correctedTradeId
        \o message.correctedTradePrice
        \o message.correctedVolumeLong
        \o message.correctedSaleCondition
        \o message.correctedTradeThroughExemptFlag
        \o message.correctedSellersSaleDays
        \o message.consolidatedHighPrice
        \o message.consolidatedLowPrice
        \o message.consolidatedLastPrice
        \o message.consolidatedVolume
        \o message.consolidatedPriceChangeIndicator
        \o message.consolidatedLastPriceOriginator
        \o message.marketParticipantHighPrice
        \o message.marketParticipantLowPrice
        \o message.marketParticipantLastPrice
        \o message.marketParticipantVolume

DecodeFractionalTradeCorrectionMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET originalTradeId == ReadBytes(symbolLong.rest, 8) IN IF ~originalTradeId.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeId.rest, 8) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalVolumeLong == ReadBytes(originalTradePrice.rest, 8) IN IF ~originalVolumeLong.ok THEN Fail ELSE
    LET originalSaleCondition == ReadBytes(originalVolumeLong.rest, 4) IN IF ~originalSaleCondition.ok THEN Fail ELSE
    LET originalTradeThroughExemptFlag == ReadBytes(originalSaleCondition.rest, 1) IN IF ~originalTradeThroughExemptFlag.ok THEN Fail ELSE
    LET originalSellersSaleDays == ReadBytes(originalTradeThroughExemptFlag.rest, 2) IN IF ~originalSellersSaleDays.ok THEN Fail ELSE
    LET correctedTradeId == ReadBytes(originalSellersSaleDays.rest, 8) IN IF ~correctedTradeId.ok THEN Fail ELSE
    LET correctedTradePrice == ReadBytes(correctedTradeId.rest, 8) IN IF ~correctedTradePrice.ok THEN Fail ELSE
    LET correctedVolumeLong == ReadBytes(correctedTradePrice.rest, 8) IN IF ~correctedVolumeLong.ok THEN Fail ELSE
    LET correctedSaleCondition == ReadBytes(correctedVolumeLong.rest, 4) IN IF ~correctedSaleCondition.ok THEN Fail ELSE
    LET correctedTradeThroughExemptFlag == ReadBytes(correctedSaleCondition.rest, 1) IN IF ~correctedTradeThroughExemptFlag.ok THEN Fail ELSE
    LET correctedSellersSaleDays == ReadBytes(correctedTradeThroughExemptFlag.rest, 2) IN IF ~correctedSellersSaleDays.ok THEN Fail ELSE
    LET consolidatedHighPrice == ReadBytes(correctedSellersSaleDays.rest, 8) IN IF ~consolidatedHighPrice.ok THEN Fail ELSE
    LET consolidatedLowPrice == ReadBytes(consolidatedHighPrice.rest, 8) IN IF ~consolidatedLowPrice.ok THEN Fail ELSE
    LET consolidatedLastPrice == ReadBytes(consolidatedLowPrice.rest, 8) IN IF ~consolidatedLastPrice.ok THEN Fail ELSE
    LET consolidatedVolume == ReadBytes(consolidatedLastPrice.rest, 8) IN IF ~consolidatedVolume.ok THEN Fail ELSE
    LET consolidatedPriceChangeIndicator == ReadBytes(consolidatedVolume.rest, 1) IN IF ~consolidatedPriceChangeIndicator.ok THEN Fail ELSE
    LET consolidatedLastPriceOriginator == ReadBytes(consolidatedPriceChangeIndicator.rest, 1) IN IF ~consolidatedLastPriceOriginator.ok THEN Fail ELSE
    LET marketParticipantHighPrice == ReadBytes(consolidatedLastPriceOriginator.rest, 8) IN IF ~marketParticipantHighPrice.ok THEN Fail ELSE
    LET marketParticipantLowPrice == ReadBytes(marketParticipantHighPrice.rest, 8) IN IF ~marketParticipantLowPrice.ok THEN Fail ELSE
    LET marketParticipantLastPrice == ReadBytes(marketParticipantLowPrice.rest, 8) IN IF ~marketParticipantLastPrice.ok THEN Fail ELSE
    LET marketParticipantVolume == ReadBytes(marketParticipantLastPrice.rest, 8) IN IF ~marketParticipantVolume.ok THEN Fail ELSE
    Ok([ marketCenterOriginator           |-> marketCenterOriginator.value,
         subMarketCenterId                |-> subMarketCenterId.value,
         sipTimestamp                     |-> sipTimestamp.value,
         timestamp1                       |-> timestamp1.value,
         participantToken                 |-> participantToken.value,
         timestamp2                       |-> timestamp2.value,
         symbolLong                       |-> symbolLong.value,
         originalTradeId                  |-> originalTradeId.value,
         originalTradePrice               |-> originalTradePrice.value,
         originalVolumeLong               |-> originalVolumeLong.value,
         originalSaleCondition            |-> originalSaleCondition.value,
         originalTradeThroughExemptFlag   |-> originalTradeThroughExemptFlag.value,
         originalSellersSaleDays          |-> originalSellersSaleDays.value,
         correctedTradeId                 |-> correctedTradeId.value,
         correctedTradePrice              |-> correctedTradePrice.value,
         correctedVolumeLong              |-> correctedVolumeLong.value,
         correctedSaleCondition           |-> correctedSaleCondition.value,
         correctedTradeThroughExemptFlag  |-> correctedTradeThroughExemptFlag.value,
         correctedSellersSaleDays         |-> correctedSellersSaleDays.value,
         consolidatedHighPrice            |-> consolidatedHighPrice.value,
         consolidatedLowPrice             |-> consolidatedLowPrice.value,
         consolidatedLastPrice            |-> consolidatedLastPrice.value,
         consolidatedVolume               |-> consolidatedVolume.value,
         consolidatedPriceChangeIndicator |-> consolidatedPriceChangeIndicator.value,
         consolidatedLastPriceOriginator  |-> consolidatedLastPriceOriginator.value,
         marketParticipantHighPrice       |-> marketParticipantHighPrice.value,
         marketParticipantLowPrice        |-> marketParticipantLowPrice.value,
         marketParticipantLastPrice       |-> marketParticipantLastPrice.value,
         marketParticipantVolume          |-> marketParticipantVolume.value ], marketParticipantVolume.rest)

ZeroFractionalTradeCorrectionMessage ==
    [ marketCenterOriginator           |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                     |-> [i \in 1 .. 8 |-> 0],
      timestamp1                       |-> [i \in 1 .. 8 |-> 0],
      participantToken                 |-> [i \in 1 .. 8 |-> 0],
      timestamp2                       |-> [i \in 1 .. 8 |-> 0],
      symbolLong                       |-> [i \in 1 .. 11 |-> 0],
      originalTradeId                  |-> [i \in 1 .. 8 |-> 0],
      originalTradePrice               |-> [i \in 1 .. 8 |-> 0],
      originalVolumeLong               |-> [i \in 1 .. 8 |-> 0],
      originalSaleCondition            |-> [i \in 1 .. 4 |-> 0],
      originalTradeThroughExemptFlag   |-> [i \in 1 .. 1 |-> 0],
      originalSellersSaleDays          |-> [i \in 1 .. 2 |-> 0],
      correctedTradeId                 |-> [i \in 1 .. 8 |-> 0],
      correctedTradePrice              |-> [i \in 1 .. 8 |-> 0],
      correctedVolumeLong              |-> [i \in 1 .. 8 |-> 0],
      correctedSaleCondition           |-> [i \in 1 .. 4 |-> 0],
      correctedTradeThroughExemptFlag  |-> [i \in 1 .. 1 |-> 0],
      correctedSellersSaleDays         |-> [i \in 1 .. 2 |-> 0],
      consolidatedHighPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedLowPrice             |-> [i \in 1 .. 8 |-> 0],
      consolidatedLastPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedVolume               |-> [i \in 1 .. 8 |-> 0],
      consolidatedPriceChangeIndicator |-> [i \in 1 .. 1 |-> 0],
      consolidatedLastPriceOriginator  |-> [i \in 1 .. 1 |-> 0],
      marketParticipantHighPrice       |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLowPrice        |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLastPrice       |-> [i \in 1 .. 8 |-> 0],
      marketParticipantVolume          |-> [i \in 1 .. 8 |-> 0] ]

(* Fractional Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalTradeCorrectionMessage ==
    { ZeroFractionalTradeCorrectionMessage }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.originalTradeId = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.originalTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.originalVolumeLong = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.originalSaleCondition = one] : one \in Sample(4) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.originalTradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.originalSellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.correctedTradeId = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.correctedTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.correctedVolumeLong = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.correctedSaleCondition = one] : one \in Sample(4) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.correctedTradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.correctedSellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.consolidatedHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.consolidatedLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.consolidatedLastPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.consolidatedVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.consolidatedPriceChangeIndicator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.consolidatedLastPriceOriginator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.marketParticipantHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.marketParticipantLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.marketParticipantLastPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeCorrectionMessage EXCEPT !.marketParticipantVolume = one] : one \in Sample(8) }

(***************************************************************************)
(* Fractional As Of Trade Message: 85 bytes                                *)
(***************************************************************************)

FractionalAsOfTradeMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      timestamp2             : Sample(8),
      symbolLong             : Sample(11),
      tradeId                : Sample(8),
      tradePriceLong         : Sample(8),
      tradeVolume            : Sample(8),
      saleCondition          : Sample(4),
      tradeThroughExemptFlag : Sample(1),
      sellersSaleDays        : Sample(2),
      asOfAction             : Sample(1),
      timestampOfTrade       : Sample(8) ]

EncodeFractionalAsOfTradeMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.tradeId
        \o message.tradePriceLong
        \o message.tradeVolume
        \o message.saleCondition
        \o message.tradeThroughExemptFlag
        \o message.sellersSaleDays
        \o message.asOfAction
        \o message.timestampOfTrade

DecodeFractionalAsOfTradeMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradeId == ReadBytes(symbolLong.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradePriceLong == ReadBytes(tradeId.rest, 8) IN IF ~tradePriceLong.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(tradePriceLong.rest, 8) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET saleCondition == ReadBytes(tradeVolume.rest, 4) IN IF ~saleCondition.ok THEN Fail ELSE
    LET tradeThroughExemptFlag == ReadBytes(saleCondition.rest, 1) IN IF ~tradeThroughExemptFlag.ok THEN Fail ELSE
    LET sellersSaleDays == ReadBytes(tradeThroughExemptFlag.rest, 2) IN IF ~sellersSaleDays.ok THEN Fail ELSE
    LET asOfAction == ReadBytes(sellersSaleDays.rest, 1) IN IF ~asOfAction.ok THEN Fail ELSE
    LET timestampOfTrade == ReadBytes(asOfAction.rest, 8) IN IF ~timestampOfTrade.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         timestamp2             |-> timestamp2.value,
         symbolLong             |-> symbolLong.value,
         tradeId                |-> tradeId.value,
         tradePriceLong         |-> tradePriceLong.value,
         tradeVolume            |-> tradeVolume.value,
         saleCondition          |-> saleCondition.value,
         tradeThroughExemptFlag |-> tradeThroughExemptFlag.value,
         sellersSaleDays        |-> sellersSaleDays.value,
         asOfAction             |-> asOfAction.value,
         timestampOfTrade       |-> timestampOfTrade.value ], timestampOfTrade.rest)

ZeroFractionalAsOfTradeMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      timestamp2             |-> [i \in 1 .. 8 |-> 0],
      symbolLong             |-> [i \in 1 .. 11 |-> 0],
      tradeId                |-> [i \in 1 .. 8 |-> 0],
      tradePriceLong         |-> [i \in 1 .. 8 |-> 0],
      tradeVolume            |-> [i \in 1 .. 8 |-> 0],
      saleCondition          |-> [i \in 1 .. 4 |-> 0],
      tradeThroughExemptFlag |-> [i \in 1 .. 1 |-> 0],
      sellersSaleDays        |-> [i \in 1 .. 2 |-> 0],
      asOfAction             |-> [i \in 1 .. 1 |-> 0],
      timestampOfTrade       |-> [i \in 1 .. 8 |-> 0] ]

(* Fractional As Of Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalAsOfTradeMessage ==
    { ZeroFractionalAsOfTradeMessage }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.tradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.tradeVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.saleCondition = one] : one \in Sample(4) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.tradeThroughExemptFlag = one] : one \in Sample(1) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.sellersSaleDays = one] : one \in Sample(2) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.asOfAction = one] : one \in Sample(1) }
        \cup { [ZeroFractionalAsOfTradeMessage EXCEPT !.timestampOfTrade = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Message Payload, selected by Trade Message Type                   *)
(***************************************************************************)

TradeReportMessageShortFormMessageCode == 65  \* "A"
TradeReportMessageLongFormMessageCode == 87  \* "W"
TradeCancelErrorMessageCode == 90  \* "Z"
TradeCorrectionMessageCode == 89  \* "Y"
PriorDayAsOfTradeMessageCode == 72  \* "H"
FractionalTradeReportMessageShortFormMessageCode == 77  \* "M"
FractionalTradeReportMessageLongFormMessageCode == 78  \* "N"
FractionalTradeCancelErrorMessageCode == 79  \* "O"
FractionalTradeCorrectionMessageCode == 80  \* "P"
FractionalAsOfTradeMessageCode == 81  \* "Q"

TradeMessagePayload ==
    [ tag : {TradeReportMessageShortFormMessageCode}, body : TradeReportMessageShortFormMessage ]
        \cup [ tag : {TradeReportMessageLongFormMessageCode}, body : TradeReportMessageLongFormMessage ]
        \cup [ tag : {TradeCancelErrorMessageCode}, body : TradeCancelErrorMessage ]
        \cup [ tag : {TradeCorrectionMessageCode}, body : TradeCorrectionMessage ]
        \cup [ tag : {PriorDayAsOfTradeMessageCode}, body : PriorDayAsOfTradeMessage ]
        \cup [ tag : {FractionalTradeReportMessageShortFormMessageCode}, body : FractionalTradeReportMessageShortFormMessage ]
        \cup [ tag : {FractionalTradeReportMessageLongFormMessageCode}, body : FractionalTradeReportMessageLongFormMessage ]
        \cup [ tag : {FractionalTradeCancelErrorMessageCode}, body : FractionalTradeCancelErrorMessage ]
        \cup [ tag : {FractionalTradeCorrectionMessageCode}, body : FractionalTradeCorrectionMessage ]
        \cup [ tag : {FractionalAsOfTradeMessageCode}, body : FractionalAsOfTradeMessage ]

EncodeTradeMessagePayload(message) ==
    CASE message.tag = TradeReportMessageShortFormMessageCode -> EncodeTradeReportMessageShortFormMessage(message.body)
      [] message.tag = TradeReportMessageLongFormMessageCode -> EncodeTradeReportMessageLongFormMessage(message.body)
      [] message.tag = TradeCancelErrorMessageCode -> EncodeTradeCancelErrorMessage(message.body)
      [] message.tag = TradeCorrectionMessageCode -> EncodeTradeCorrectionMessage(message.body)
      [] message.tag = PriorDayAsOfTradeMessageCode -> EncodePriorDayAsOfTradeMessage(message.body)
      [] message.tag = FractionalTradeReportMessageShortFormMessageCode -> EncodeFractionalTradeReportMessageShortFormMessage(message.body)
      [] message.tag = FractionalTradeReportMessageLongFormMessageCode -> EncodeFractionalTradeReportMessageLongFormMessage(message.body)
      [] message.tag = FractionalTradeCancelErrorMessageCode -> EncodeFractionalTradeCancelErrorMessage(message.body)
      [] message.tag = FractionalTradeCorrectionMessageCode -> EncodeFractionalTradeCorrectionMessage(message.body)
      [] message.tag = FractionalAsOfTradeMessageCode -> EncodeFractionalAsOfTradeMessage(message.body)

DecodeTradeMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = TradeReportMessageShortFormMessageCode -> DecodeTradeReportMessageShortFormMessage(bytes)
              [] tag = TradeReportMessageLongFormMessageCode -> DecodeTradeReportMessageLongFormMessage(bytes)
              [] tag = TradeCancelErrorMessageCode -> DecodeTradeCancelErrorMessage(bytes)
              [] tag = TradeCorrectionMessageCode -> DecodeTradeCorrectionMessage(bytes)
              [] tag = PriorDayAsOfTradeMessageCode -> DecodePriorDayAsOfTradeMessage(bytes)
              [] tag = FractionalTradeReportMessageShortFormMessageCode -> DecodeFractionalTradeReportMessageShortFormMessage(bytes)
              [] tag = FractionalTradeReportMessageLongFormMessageCode -> DecodeFractionalTradeReportMessageLongFormMessage(bytes)
              [] tag = FractionalTradeCancelErrorMessageCode -> DecodeFractionalTradeCancelErrorMessage(bytes)
              [] tag = FractionalTradeCorrectionMessageCode -> DecodeFractionalTradeCorrectionMessage(bytes)
              [] tag = FractionalAsOfTradeMessageCode -> DecodeFractionalAsOfTradeMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroTradeMessagePayload == [tag |-> TradeReportMessageShortFormMessageCode, body |-> ZeroTradeReportMessageShortFormMessage]

(* Each Trade Message Payload in turn, at the values the message it names is checked at *)
CheckedTradeMessagePayload ==
    { [tag |-> TradeReportMessageShortFormMessageCode, body |-> one] : one \in CheckedTradeReportMessageShortFormMessage }
        \cup { [tag |-> TradeReportMessageLongFormMessageCode, body |-> one] : one \in CheckedTradeReportMessageLongFormMessage }
        \cup { [tag |-> TradeCancelErrorMessageCode, body |-> one] : one \in CheckedTradeCancelErrorMessage }
        \cup { [tag |-> TradeCorrectionMessageCode, body |-> one] : one \in CheckedTradeCorrectionMessage }
        \cup { [tag |-> PriorDayAsOfTradeMessageCode, body |-> one] : one \in CheckedPriorDayAsOfTradeMessage }
        \cup { [tag |-> FractionalTradeReportMessageShortFormMessageCode, body |-> one] : one \in CheckedFractionalTradeReportMessageShortFormMessage }
        \cup { [tag |-> FractionalTradeReportMessageLongFormMessageCode, body |-> one] : one \in CheckedFractionalTradeReportMessageLongFormMessage }
        \cup { [tag |-> FractionalTradeCancelErrorMessageCode, body |-> one] : one \in CheckedFractionalTradeCancelErrorMessage }
        \cup { [tag |-> FractionalTradeCorrectionMessageCode, body |-> one] : one \in CheckedFractionalTradeCorrectionMessage }
        \cup { [tag |-> FractionalAsOfTradeMessageCode, body |-> one] : one \in CheckedFractionalAsOfTradeMessage }

(***************************************************************************)
(* Trade Message                                                           *)
(***************************************************************************)

TradeMessage ==
    [ tradeMessagePayload : TradeMessagePayload ]

EncodeTradeMessage(message) ==
    EncodeUIntBE(message.tradeMessagePayload.tag, 1)
        \o EncodeTradeMessagePayload(message.tradeMessagePayload)

DecodeTradeMessage(bytes) ==
    LET tradeMessageType == ReadUIntBE(bytes, 1) IN IF ~tradeMessageType.ok THEN Fail ELSE
    LET tradeMessagePayload == DecodeTradeMessagePayload(tradeMessageType.value, tradeMessageType.rest) IN IF ~tradeMessagePayload.ok THEN Fail ELSE
    Ok([ tradeMessagePayload |-> tradeMessagePayload.value ], tradeMessagePayload.rest)

ZeroTradeMessage ==
    [ tradeMessagePayload |-> ZeroTradeMessagePayload ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.tradeMessagePayload = one] : one \in CheckedTradeMessagePayload }

(***************************************************************************)
(* General Administrative Message                                          *)
(***************************************************************************)

GeneralAdministrativeMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      text                   : SampleBytes ]

EncodeGeneralAdministrativeMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o EncodeUIntBE(Len(message.text), 2)
        \o message.text

DecodeGeneralAdministrativeMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET textLength == ReadUIntBE(participantToken.rest, 2) IN IF ~textLength.ok THEN Fail ELSE
    LET text == ReadBytes(textLength.rest, textLength.value) IN IF ~text.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         text                   |-> text.value ], text.rest)

ZeroGeneralAdministrativeMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      text                   |-> << >> ]

(* General Administrative Message at zero, then each field in turn at the values it is checked at *)
CheckedGeneralAdministrativeMessage ==
    { ZeroGeneralAdministrativeMessage }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.text = one] : one \in SampleBytes }

(***************************************************************************)
(* Cross Sro Trading Action Message: 56 bytes                              *)
(***************************************************************************)

CrossSroTradingActionMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbolLong                  : Sample(11),
      tradingActionCode           : Sample(1),
      tradingActionSequenceNumber : Sample(4),
      actionTime                  : Sample(8),
      reasonForTheTradingAction   : Sample(6) ]

EncodeCrossSroTradingActionMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.tradingActionCode
        \o message.tradingActionSequenceNumber
        \o message.actionTime
        \o message.reasonForTheTradingAction

DecodeCrossSroTradingActionMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradingActionCode == ReadBytes(symbolLong.rest, 1) IN IF ~tradingActionCode.ok THEN Fail ELSE
    LET tradingActionSequenceNumber == ReadBytes(tradingActionCode.rest, 4) IN IF ~tradingActionSequenceNumber.ok THEN Fail ELSE
    LET actionTime == ReadBytes(tradingActionSequenceNumber.rest, 8) IN IF ~actionTime.ok THEN Fail ELSE
    LET reasonForTheTradingAction == ReadBytes(actionTime.rest, 6) IN IF ~reasonForTheTradingAction.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbolLong                  |-> symbolLong.value,
         tradingActionCode           |-> tradingActionCode.value,
         tradingActionSequenceNumber |-> tradingActionSequenceNumber.value,
         actionTime                  |-> actionTime.value,
         reasonForTheTradingAction   |-> reasonForTheTradingAction.value ], reasonForTheTradingAction.rest)

ZeroCrossSroTradingActionMessage ==
    [ marketCenterOriginator      |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId           |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                |-> [i \in 1 .. 8 |-> 0],
      timestamp1                  |-> [i \in 1 .. 8 |-> 0],
      participantToken            |-> [i \in 1 .. 8 |-> 0],
      symbolLong                  |-> [i \in 1 .. 11 |-> 0],
      tradingActionCode           |-> [i \in 1 .. 1 |-> 0],
      tradingActionSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      actionTime                  |-> [i \in 1 .. 8 |-> 0],
      reasonForTheTradingAction   |-> [i \in 1 .. 6 |-> 0] ]

(* Cross Sro Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedCrossSroTradingActionMessage ==
    { ZeroCrossSroTradingActionMessage }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.tradingActionCode = one] : one \in Sample(1) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.tradingActionSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.actionTime = one] : one \in Sample(8) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.reasonForTheTradingAction = one] : one \in Sample(6) }

(***************************************************************************)
(* Market Center Trading Action Message: 47 bytes                          *)
(***************************************************************************)

MarketCenterTradingActionMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      symbolLong             : Sample(11),
      tradingActionCode      : Sample(1),
      actionTime             : Sample(8),
      marketCenterIdentifier : Sample(1) ]

EncodeMarketCenterTradingActionMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.tradingActionCode
        \o message.actionTime
        \o message.marketCenterIdentifier

DecodeMarketCenterTradingActionMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradingActionCode == ReadBytes(symbolLong.rest, 1) IN IF ~tradingActionCode.ok THEN Fail ELSE
    LET actionTime == ReadBytes(tradingActionCode.rest, 8) IN IF ~actionTime.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(actionTime.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         symbolLong             |-> symbolLong.value,
         tradingActionCode      |-> tradingActionCode.value,
         actionTime             |-> actionTime.value,
         marketCenterIdentifier |-> marketCenterIdentifier.value ], marketCenterIdentifier.rest)

ZeroMarketCenterTradingActionMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      symbolLong             |-> [i \in 1 .. 11 |-> 0],
      tradingActionCode      |-> [i \in 1 .. 1 |-> 0],
      actionTime             |-> [i \in 1 .. 8 |-> 0],
      marketCenterIdentifier |-> [i \in 1 .. 1 |-> 0] ]

(* Market Center Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketCenterTradingActionMessage ==
    { ZeroMarketCenterTradingActionMessage }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.tradingActionCode = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.actionTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }

(***************************************************************************)
(* Issue Symbol Directory Message: 87 bytes                                *)
(***************************************************************************)

IssueSymbolDirectoryMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbolLong                  : Sample(11),
      oldSymbol                   : Sample(11),
      issueName                   : Sample(30),
      issueType                   : Sample(1),
      issueSubtype                : Sample(2),
      marketTier                  : Sample(1),
      authenticity                : Sample(1),
      shortSaleThresholdIndicator : Sample(1),
      roundLotSize                : Sample(2),
      financialStatusIndicator    : Sample(1) ]

EncodeIssueSymbolDirectoryMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.oldSymbol
        \o message.issueName
        \o message.issueType
        \o message.issueSubtype
        \o message.marketTier
        \o message.authenticity
        \o message.shortSaleThresholdIndicator
        \o message.roundLotSize
        \o message.financialStatusIndicator

DecodeIssueSymbolDirectoryMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET oldSymbol == ReadBytes(symbolLong.rest, 11) IN IF ~oldSymbol.ok THEN Fail ELSE
    LET issueName == ReadBytes(oldSymbol.rest, 30) IN IF ~issueName.ok THEN Fail ELSE
    LET issueType == ReadBytes(issueName.rest, 1) IN IF ~issueType.ok THEN Fail ELSE
    LET issueSubtype == ReadBytes(issueType.rest, 2) IN IF ~issueSubtype.ok THEN Fail ELSE
    LET marketTier == ReadBytes(issueSubtype.rest, 1) IN IF ~marketTier.ok THEN Fail ELSE
    LET authenticity == ReadBytes(marketTier.rest, 1) IN IF ~authenticity.ok THEN Fail ELSE
    LET shortSaleThresholdIndicator == ReadBytes(authenticity.rest, 1) IN IF ~shortSaleThresholdIndicator.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(shortSaleThresholdIndicator.rest, 2) IN IF ~roundLotSize.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(roundLotSize.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbolLong                  |-> symbolLong.value,
         oldSymbol                   |-> oldSymbol.value,
         issueName                   |-> issueName.value,
         issueType                   |-> issueType.value,
         issueSubtype                |-> issueSubtype.value,
         marketTier                  |-> marketTier.value,
         authenticity                |-> authenticity.value,
         shortSaleThresholdIndicator |-> shortSaleThresholdIndicator.value,
         roundLotSize                |-> roundLotSize.value,
         financialStatusIndicator    |-> financialStatusIndicator.value ], financialStatusIndicator.rest)

ZeroIssueSymbolDirectoryMessage ==
    [ marketCenterOriginator      |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId           |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                |-> [i \in 1 .. 8 |-> 0],
      timestamp1                  |-> [i \in 1 .. 8 |-> 0],
      participantToken            |-> [i \in 1 .. 8 |-> 0],
      symbolLong                  |-> [i \in 1 .. 11 |-> 0],
      oldSymbol                   |-> [i \in 1 .. 11 |-> 0],
      issueName                   |-> [i \in 1 .. 30 |-> 0],
      issueType                   |-> [i \in 1 .. 1 |-> 0],
      issueSubtype                |-> [i \in 1 .. 2 |-> 0],
      marketTier                  |-> [i \in 1 .. 1 |-> 0],
      authenticity                |-> [i \in 1 .. 1 |-> 0],
      shortSaleThresholdIndicator |-> [i \in 1 .. 1 |-> 0],
      roundLotSize                |-> [i \in 1 .. 2 |-> 0],
      financialStatusIndicator    |-> [i \in 1 .. 1 |-> 0] ]

(* Issue Symbol Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedIssueSymbolDirectoryMessage ==
    { ZeroIssueSymbolDirectoryMessage }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.oldSymbol = one] : one \in Sample(11) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.issueName = one] : one \in Sample(30) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.issueType = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.issueSubtype = one] : one \in Sample(2) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.marketTier = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.authenticity = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.shortSaleThresholdIndicator = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.roundLotSize = one] : one \in Sample(2) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Reg Sho Short Sale Price Test Restricted Indicator Message: 38 bytes    *)
(***************************************************************************)

RegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      symbolLong             : Sample(11),
      regShoAction           : Sample(1) ]

EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.regShoAction

DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(symbolLong.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         symbolLong             |-> symbolLong.value,
         regShoAction           |-> regShoAction.value ], regShoAction.rest)

ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      symbolLong             |-> [i \in 1 .. 11 |-> 0],
      regShoAction           |-> [i \in 1 .. 1 |-> 0] ]

(* Reg Sho Short Sale Price Test Restricted Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    { ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Limit Up Limit Down Price Band Message: 62 bytes                        *)
(***************************************************************************)

LimitUpLimitDownPriceBandMessage ==
    [ marketCenterOriginator     : Sample(1),
      subMarketCenterId          : Sample(1),
      sipTimestamp               : Sample(8),
      timestamp1                 : Sample(8),
      participantToken           : Sample(8),
      symbolLong                 : Sample(11),
      luldPriceBandIndicator     : Sample(1),
      luldPriceBandEffectiveTime : Sample(8),
      limitDownPrice             : Sample(8),
      limitUpPrice               : Sample(8) ]

EncodeLimitUpLimitDownPriceBandMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.luldPriceBandIndicator
        \o message.luldPriceBandEffectiveTime
        \o message.limitDownPrice
        \o message.limitUpPrice

DecodeLimitUpLimitDownPriceBandMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET luldPriceBandIndicator == ReadBytes(symbolLong.rest, 1) IN IF ~luldPriceBandIndicator.ok THEN Fail ELSE
    LET luldPriceBandEffectiveTime == ReadBytes(luldPriceBandIndicator.rest, 8) IN IF ~luldPriceBandEffectiveTime.ok THEN Fail ELSE
    LET limitDownPrice == ReadBytes(luldPriceBandEffectiveTime.rest, 8) IN IF ~limitDownPrice.ok THEN Fail ELSE
    LET limitUpPrice == ReadBytes(limitDownPrice.rest, 8) IN IF ~limitUpPrice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator     |-> marketCenterOriginator.value,
         subMarketCenterId          |-> subMarketCenterId.value,
         sipTimestamp               |-> sipTimestamp.value,
         timestamp1                 |-> timestamp1.value,
         participantToken           |-> participantToken.value,
         symbolLong                 |-> symbolLong.value,
         luldPriceBandIndicator     |-> luldPriceBandIndicator.value,
         luldPriceBandEffectiveTime |-> luldPriceBandEffectiveTime.value,
         limitDownPrice             |-> limitDownPrice.value,
         limitUpPrice               |-> limitUpPrice.value ], limitUpPrice.rest)

ZeroLimitUpLimitDownPriceBandMessage ==
    [ marketCenterOriginator     |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId          |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp               |-> [i \in 1 .. 8 |-> 0],
      timestamp1                 |-> [i \in 1 .. 8 |-> 0],
      participantToken           |-> [i \in 1 .. 8 |-> 0],
      symbolLong                 |-> [i \in 1 .. 11 |-> 0],
      luldPriceBandIndicator     |-> [i \in 1 .. 1 |-> 0],
      luldPriceBandEffectiveTime |-> [i \in 1 .. 8 |-> 0],
      limitDownPrice             |-> [i \in 1 .. 8 |-> 0],
      limitUpPrice               |-> [i \in 1 .. 8 |-> 0] ]

(* Limit Up Limit Down Price Band Message at zero, then each field in turn at the values it is checked at *)
CheckedLimitUpLimitDownPriceBandMessage ==
    { ZeroLimitUpLimitDownPriceBandMessage }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.luldPriceBandIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.luldPriceBandEffectiveTime = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.limitDownPrice = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.limitUpPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Wide Circuit Breaker Decline Level Message: 50 bytes             *)
(***************************************************************************)

MarketWideCircuitBreakerDeclineLevelMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      mwcbLevel1             : Sample(8),
      mwcbLevel2             : Sample(8),
      mwcbLevel3             : Sample(8) ]

EncodeMarketWideCircuitBreakerDeclineLevelMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.mwcbLevel1
        \o message.mwcbLevel2
        \o message.mwcbLevel3

DecodeMarketWideCircuitBreakerDeclineLevelMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET mwcbLevel1 == ReadBytes(participantToken.rest, 8) IN IF ~mwcbLevel1.ok THEN Fail ELSE
    LET mwcbLevel2 == ReadBytes(mwcbLevel1.rest, 8) IN IF ~mwcbLevel2.ok THEN Fail ELSE
    LET mwcbLevel3 == ReadBytes(mwcbLevel2.rest, 8) IN IF ~mwcbLevel3.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         mwcbLevel1             |-> mwcbLevel1.value,
         mwcbLevel2             |-> mwcbLevel2.value,
         mwcbLevel3             |-> mwcbLevel3.value ], mwcbLevel3.rest)

ZeroMarketWideCircuitBreakerDeclineLevelMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel1             |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel2             |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel3             |-> [i \in 1 .. 8 |-> 0] ]

(* Market Wide Circuit Breaker Decline Level Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketWideCircuitBreakerDeclineLevelMessage ==
    { ZeroMarketWideCircuitBreakerDeclineLevelMessage }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.mwcbLevel1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.mwcbLevel2 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.mwcbLevel3 = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Wide Circuit Breaker Status Message: 27 bytes                    *)
(***************************************************************************)

MarketWideCircuitBreakerStatusMessage ==
    [ marketCenterOriginator   : Sample(1),
      subMarketCenterId        : Sample(1),
      sipTimestamp             : Sample(8),
      timestamp1               : Sample(8),
      participantToken         : Sample(8),
      mwcbStatusLevelIndicator : Sample(1) ]

EncodeMarketWideCircuitBreakerStatusMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.mwcbStatusLevelIndicator

DecodeMarketWideCircuitBreakerStatusMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET mwcbStatusLevelIndicator == ReadBytes(participantToken.rest, 1) IN IF ~mwcbStatusLevelIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator   |-> marketCenterOriginator.value,
         subMarketCenterId        |-> subMarketCenterId.value,
         sipTimestamp             |-> sipTimestamp.value,
         timestamp1               |-> timestamp1.value,
         participantToken         |-> participantToken.value,
         mwcbStatusLevelIndicator |-> mwcbStatusLevelIndicator.value ], mwcbStatusLevelIndicator.rest)

ZeroMarketWideCircuitBreakerStatusMessage ==
    [ marketCenterOriginator   |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId        |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp             |-> [i \in 1 .. 8 |-> 0],
      timestamp1               |-> [i \in 1 .. 8 |-> 0],
      participantToken         |-> [i \in 1 .. 8 |-> 0],
      mwcbStatusLevelIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Market Wide Circuit Breaker Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketWideCircuitBreakerStatusMessage ==
    { ZeroMarketWideCircuitBreakerStatusMessage }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.mwcbStatusLevelIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Auction Collar Message: 66 bytes                                        *)
(***************************************************************************)

AuctionCollarMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbolLong                  : Sample(11),
      tradingActionSequenceNumber : Sample(4),
      collarReferencePrice        : Sample(8),
      collarUpPrice               : Sample(8),
      collarDownPrice             : Sample(8),
      collarExtensionIndicator    : Sample(1) ]

EncodeAuctionCollarMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.tradingActionSequenceNumber
        \o message.collarReferencePrice
        \o message.collarUpPrice
        \o message.collarDownPrice
        \o message.collarExtensionIndicator

DecodeAuctionCollarMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradingActionSequenceNumber == ReadBytes(symbolLong.rest, 4) IN IF ~tradingActionSequenceNumber.ok THEN Fail ELSE
    LET collarReferencePrice == ReadBytes(tradingActionSequenceNumber.rest, 8) IN IF ~collarReferencePrice.ok THEN Fail ELSE
    LET collarUpPrice == ReadBytes(collarReferencePrice.rest, 8) IN IF ~collarUpPrice.ok THEN Fail ELSE
    LET collarDownPrice == ReadBytes(collarUpPrice.rest, 8) IN IF ~collarDownPrice.ok THEN Fail ELSE
    LET collarExtensionIndicator == ReadBytes(collarDownPrice.rest, 1) IN IF ~collarExtensionIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbolLong                  |-> symbolLong.value,
         tradingActionSequenceNumber |-> tradingActionSequenceNumber.value,
         collarReferencePrice        |-> collarReferencePrice.value,
         collarUpPrice               |-> collarUpPrice.value,
         collarDownPrice             |-> collarDownPrice.value,
         collarExtensionIndicator    |-> collarExtensionIndicator.value ], collarExtensionIndicator.rest)

ZeroAuctionCollarMessage ==
    [ marketCenterOriginator      |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId           |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                |-> [i \in 1 .. 8 |-> 0],
      timestamp1                  |-> [i \in 1 .. 8 |-> 0],
      participantToken            |-> [i \in 1 .. 8 |-> 0],
      symbolLong                  |-> [i \in 1 .. 11 |-> 0],
      tradingActionSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      collarReferencePrice        |-> [i \in 1 .. 8 |-> 0],
      collarUpPrice               |-> [i \in 1 .. 8 |-> 0],
      collarDownPrice             |-> [i \in 1 .. 8 |-> 0],
      collarExtensionIndicator    |-> [i \in 1 .. 1 |-> 0] ]

(* Auction Collar Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionCollarMessage ==
    { ZeroAuctionCollarMessage }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.tradingActionSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarUpPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarDownPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarExtensionIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Market Center Closing Price And Volume Summary: 34 bytes                *)
(***************************************************************************)

MarketCenterClosingPriceAndVolumeSummary ==
    [ marketCenterIdentifier     : Sample(1),
      marketCenterClosingPrice   : Sample(8),
      marketCenterVolume         : Sample(8),
      marketCenterCloseIndicator : Sample(1),
      marketParticipantHighPrice : Sample(8),
      marketParticipantLowPrice  : Sample(8) ]

EncodeMarketCenterClosingPriceAndVolumeSummary(message) ==
    message.marketCenterIdentifier
        \o message.marketCenterClosingPrice
        \o message.marketCenterVolume
        \o message.marketCenterCloseIndicator
        \o message.marketParticipantHighPrice
        \o message.marketParticipantLowPrice

DecodeMarketCenterClosingPriceAndVolumeSummary(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET marketCenterClosingPrice == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~marketCenterClosingPrice.ok THEN Fail ELSE
    LET marketCenterVolume == ReadBytes(marketCenterClosingPrice.rest, 8) IN IF ~marketCenterVolume.ok THEN Fail ELSE
    LET marketCenterCloseIndicator == ReadBytes(marketCenterVolume.rest, 1) IN IF ~marketCenterCloseIndicator.ok THEN Fail ELSE
    LET marketParticipantHighPrice == ReadBytes(marketCenterCloseIndicator.rest, 8) IN IF ~marketParticipantHighPrice.ok THEN Fail ELSE
    LET marketParticipantLowPrice == ReadBytes(marketParticipantHighPrice.rest, 8) IN IF ~marketParticipantLowPrice.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier     |-> marketCenterIdentifier.value,
         marketCenterClosingPrice   |-> marketCenterClosingPrice.value,
         marketCenterVolume         |-> marketCenterVolume.value,
         marketCenterCloseIndicator |-> marketCenterCloseIndicator.value,
         marketParticipantHighPrice |-> marketParticipantHighPrice.value,
         marketParticipantLowPrice  |-> marketParticipantLowPrice.value ], marketParticipantLowPrice.rest)

ZeroMarketCenterClosingPriceAndVolumeSummary ==
    [ marketCenterIdentifier     |-> [i \in 1 .. 1 |-> 0],
      marketCenterClosingPrice   |-> [i \in 1 .. 8 |-> 0],
      marketCenterVolume         |-> [i \in 1 .. 8 |-> 0],
      marketCenterCloseIndicator |-> [i \in 1 .. 1 |-> 0],
      marketParticipantHighPrice |-> [i \in 1 .. 8 |-> 0],
      marketParticipantLowPrice  |-> [i \in 1 .. 8 |-> 0] ]

(* Market Center Closing Price And Volume Summary at zero, then each field in turn at the values it is checked at *)
CheckedMarketCenterClosingPriceAndVolumeSummary ==
    { ZeroMarketCenterClosingPriceAndVolumeSummary }
        \cup { [ZeroMarketCenterClosingPriceAndVolumeSummary EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterClosingPriceAndVolumeSummary EXCEPT !.marketCenterClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterClosingPriceAndVolumeSummary EXCEPT !.marketCenterVolume = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterClosingPriceAndVolumeSummary EXCEPT !.marketCenterCloseIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterClosingPriceAndVolumeSummary EXCEPT !.marketParticipantHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterClosingPriceAndVolumeSummary EXCEPT !.marketParticipantLowPrice = one] : one \in Sample(8) }

(* A run of Market Center Closing Price And Volume Summary, written one after another *)
RECURSIVE EncodeMarketCenterClosingPriceAndVolumeSummaryList(_)
EncodeMarketCenterClosingPriceAndVolumeSummaryList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketCenterClosingPriceAndVolumeSummary(Head(messages)) \o EncodeMarketCenterClosingPriceAndVolumeSummaryList(Tail(messages))

(* As many Market Center Closing Price And Volume Summary as the field that counts them says *)
RECURSIVE ReadMarketCenterClosingPriceAndVolumeSummaryList(_, _)
ReadMarketCenterClosingPriceAndVolumeSummaryList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketCenterClosingPriceAndVolumeSummary(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketCenterClosingPriceAndVolumeSummaryList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Center Closing Price And Volume Summary of each kind, for the lists that carry them *)
OneMarketCenterClosingPriceAndVolumeSummary == { ZeroMarketCenterClosingPriceAndVolumeSummary }

(***************************************************************************)
(* Closing Trade Summary Report Message                                    *)
(***************************************************************************)

ClosingTradeSummaryReportMessage ==
    [ marketCenterOriginator                   : Sample(1),
      subMarketCenterId                        : Sample(1),
      sipTimestamp                             : Sample(8),
      timestamp1                               : Sample(8),
      participantToken                         : Sample(8),
      symbolLong                               : Sample(11),
      dailyConsolidatedHighPrice               : Sample(8),
      dailyConsolidatedLowPrice                : Sample(8),
      dailyConsolidatedClosingPrice            : Sample(8),
      consolidatedLastPriceOriginator          : Sample(1),
      consolidatedVolume                       : Sample(8),
      tradingActionIndicator                   : Sample(1),
      marketCenterClosingPriceAndVolumeSummary : SampleLists(OneMarketCenterClosingPriceAndVolumeSummary) ]

EncodeClosingTradeSummaryReportMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.dailyConsolidatedHighPrice
        \o message.dailyConsolidatedLowPrice
        \o message.dailyConsolidatedClosingPrice
        \o message.consolidatedLastPriceOriginator
        \o message.consolidatedVolume
        \o message.tradingActionIndicator
        \o EncodeUIntBE(Len(message.marketCenterClosingPriceAndVolumeSummary), 2)
        \o EncodeMarketCenterClosingPriceAndVolumeSummaryList(message.marketCenterClosingPriceAndVolumeSummary)

DecodeClosingTradeSummaryReportMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET dailyConsolidatedHighPrice == ReadBytes(symbolLong.rest, 8) IN IF ~dailyConsolidatedHighPrice.ok THEN Fail ELSE
    LET dailyConsolidatedLowPrice == ReadBytes(dailyConsolidatedHighPrice.rest, 8) IN IF ~dailyConsolidatedLowPrice.ok THEN Fail ELSE
    LET dailyConsolidatedClosingPrice == ReadBytes(dailyConsolidatedLowPrice.rest, 8) IN IF ~dailyConsolidatedClosingPrice.ok THEN Fail ELSE
    LET consolidatedLastPriceOriginator == ReadBytes(dailyConsolidatedClosingPrice.rest, 1) IN IF ~consolidatedLastPriceOriginator.ok THEN Fail ELSE
    LET consolidatedVolume == ReadBytes(consolidatedLastPriceOriginator.rest, 8) IN IF ~consolidatedVolume.ok THEN Fail ELSE
    LET tradingActionIndicator == ReadBytes(consolidatedVolume.rest, 1) IN IF ~tradingActionIndicator.ok THEN Fail ELSE
    LET numberOfMarketCenterAttachments == ReadUIntBE(tradingActionIndicator.rest, 2) IN IF ~numberOfMarketCenterAttachments.ok THEN Fail ELSE
    LET marketCenterClosingPriceAndVolumeSummary == ReadMarketCenterClosingPriceAndVolumeSummaryList(numberOfMarketCenterAttachments.rest, numberOfMarketCenterAttachments.value) IN IF ~marketCenterClosingPriceAndVolumeSummary.ok THEN Fail ELSE
    Ok([ marketCenterOriginator                   |-> marketCenterOriginator.value,
         subMarketCenterId                        |-> subMarketCenterId.value,
         sipTimestamp                             |-> sipTimestamp.value,
         timestamp1                               |-> timestamp1.value,
         participantToken                         |-> participantToken.value,
         symbolLong                               |-> symbolLong.value,
         dailyConsolidatedHighPrice               |-> dailyConsolidatedHighPrice.value,
         dailyConsolidatedLowPrice                |-> dailyConsolidatedLowPrice.value,
         dailyConsolidatedClosingPrice            |-> dailyConsolidatedClosingPrice.value,
         consolidatedLastPriceOriginator          |-> consolidatedLastPriceOriginator.value,
         consolidatedVolume                       |-> consolidatedVolume.value,
         tradingActionIndicator                   |-> tradingActionIndicator.value,
         marketCenterClosingPriceAndVolumeSummary |-> marketCenterClosingPriceAndVolumeSummary.value ], marketCenterClosingPriceAndVolumeSummary.rest)

ZeroClosingTradeSummaryReportMessage ==
    [ marketCenterOriginator                   |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                        |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                             |-> [i \in 1 .. 8 |-> 0],
      timestamp1                               |-> [i \in 1 .. 8 |-> 0],
      participantToken                         |-> [i \in 1 .. 8 |-> 0],
      symbolLong                               |-> [i \in 1 .. 11 |-> 0],
      dailyConsolidatedHighPrice               |-> [i \in 1 .. 8 |-> 0],
      dailyConsolidatedLowPrice                |-> [i \in 1 .. 8 |-> 0],
      dailyConsolidatedClosingPrice            |-> [i \in 1 .. 8 |-> 0],
      consolidatedLastPriceOriginator          |-> [i \in 1 .. 1 |-> 0],
      consolidatedVolume                       |-> [i \in 1 .. 8 |-> 0],
      tradingActionIndicator                   |-> [i \in 1 .. 1 |-> 0],
      marketCenterClosingPriceAndVolumeSummary |-> << >> ]

(* Closing Trade Summary Report Message at zero, then each field in turn at the values it is checked at *)
CheckedClosingTradeSummaryReportMessage ==
    { ZeroClosingTradeSummaryReportMessage }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.dailyConsolidatedHighPrice = one] : one \in Sample(8) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.dailyConsolidatedLowPrice = one] : one \in Sample(8) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.dailyConsolidatedClosingPrice = one] : one \in Sample(8) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.consolidatedLastPriceOriginator = one] : one \in Sample(1) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.consolidatedVolume = one] : one \in Sample(8) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.tradingActionIndicator = one] : one \in Sample(1) }
        \cup { [ZeroClosingTradeSummaryReportMessage EXCEPT !.marketCenterClosingPriceAndVolumeSummary = one] : one \in SampleLists(OneMarketCenterClosingPriceAndVolumeSummary) }

(***************************************************************************)
(* Administrative Message Payload, selected by Administrative Message Type *)
(***************************************************************************)

GeneralAdministrativeMessageCode == 65  \* "A"
CrossSroTradingActionMessageCode == 72  \* "H"
MarketCenterTradingActionMessageCode == 75  \* "K"
IssueSymbolDirectoryMessageCode == 66  \* "B"
RegShoShortSalePriceTestRestrictedIndicatorMessageCode == 86  \* "V"
LimitUpLimitDownPriceBandMessageCode == 80  \* "P"
MarketWideCircuitBreakerDeclineLevelMessageCode == 67  \* "C"
MarketWideCircuitBreakerStatusMessageCode == 68  \* "D"
AuctionCollarMessageCode == 69  \* "E"
ClosingTradeSummaryReportMessageCode == 85  \* "U"

AdministrativeMessagePayload ==
    [ tag : {GeneralAdministrativeMessageCode}, body : GeneralAdministrativeMessage ]
        \cup [ tag : {CrossSroTradingActionMessageCode}, body : CrossSroTradingActionMessage ]
        \cup [ tag : {MarketCenterTradingActionMessageCode}, body : MarketCenterTradingActionMessage ]
        \cup [ tag : {IssueSymbolDirectoryMessageCode}, body : IssueSymbolDirectoryMessage ]
        \cup [ tag : {RegShoShortSalePriceTestRestrictedIndicatorMessageCode}, body : RegShoShortSalePriceTestRestrictedIndicatorMessage ]
        \cup [ tag : {LimitUpLimitDownPriceBandMessageCode}, body : LimitUpLimitDownPriceBandMessage ]
        \cup [ tag : {MarketWideCircuitBreakerDeclineLevelMessageCode}, body : MarketWideCircuitBreakerDeclineLevelMessage ]
        \cup [ tag : {MarketWideCircuitBreakerStatusMessageCode}, body : MarketWideCircuitBreakerStatusMessage ]
        \cup [ tag : {AuctionCollarMessageCode}, body : AuctionCollarMessage ]
        \cup [ tag : {ClosingTradeSummaryReportMessageCode}, body : ClosingTradeSummaryReportMessage ]

EncodeAdministrativeMessagePayload(message) ==
    CASE message.tag = GeneralAdministrativeMessageCode -> EncodeGeneralAdministrativeMessage(message.body)
      [] message.tag = CrossSroTradingActionMessageCode -> EncodeCrossSroTradingActionMessage(message.body)
      [] message.tag = MarketCenterTradingActionMessageCode -> EncodeMarketCenterTradingActionMessage(message.body)
      [] message.tag = IssueSymbolDirectoryMessageCode -> EncodeIssueSymbolDirectoryMessage(message.body)
      [] message.tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message.body)
      [] message.tag = LimitUpLimitDownPriceBandMessageCode -> EncodeLimitUpLimitDownPriceBandMessage(message.body)
      [] message.tag = MarketWideCircuitBreakerDeclineLevelMessageCode -> EncodeMarketWideCircuitBreakerDeclineLevelMessage(message.body)
      [] message.tag = MarketWideCircuitBreakerStatusMessageCode -> EncodeMarketWideCircuitBreakerStatusMessage(message.body)
      [] message.tag = AuctionCollarMessageCode -> EncodeAuctionCollarMessage(message.body)
      [] message.tag = ClosingTradeSummaryReportMessageCode -> EncodeClosingTradeSummaryReportMessage(message.body)

DecodeAdministrativeMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = GeneralAdministrativeMessageCode -> DecodeGeneralAdministrativeMessage(bytes)
              [] tag = CrossSroTradingActionMessageCode -> DecodeCrossSroTradingActionMessage(bytes)
              [] tag = MarketCenterTradingActionMessageCode -> DecodeMarketCenterTradingActionMessage(bytes)
              [] tag = IssueSymbolDirectoryMessageCode -> DecodeIssueSymbolDirectoryMessage(bytes)
              [] tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes)
              [] tag = LimitUpLimitDownPriceBandMessageCode -> DecodeLimitUpLimitDownPriceBandMessage(bytes)
              [] tag = MarketWideCircuitBreakerDeclineLevelMessageCode -> DecodeMarketWideCircuitBreakerDeclineLevelMessage(bytes)
              [] tag = MarketWideCircuitBreakerStatusMessageCode -> DecodeMarketWideCircuitBreakerStatusMessage(bytes)
              [] tag = AuctionCollarMessageCode -> DecodeAuctionCollarMessage(bytes)
              [] tag = ClosingTradeSummaryReportMessageCode -> DecodeClosingTradeSummaryReportMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroAdministrativeMessagePayload == [tag |-> GeneralAdministrativeMessageCode, body |-> ZeroGeneralAdministrativeMessage]

(* Each Administrative Message Payload in turn, at the values the message it names is checked at *)
CheckedAdministrativeMessagePayload ==
    { [tag |-> GeneralAdministrativeMessageCode, body |-> one] : one \in CheckedGeneralAdministrativeMessage }
        \cup { [tag |-> CrossSroTradingActionMessageCode, body |-> one] : one \in CheckedCrossSroTradingActionMessage }
        \cup { [tag |-> MarketCenterTradingActionMessageCode, body |-> one] : one \in CheckedMarketCenterTradingActionMessage }
        \cup { [tag |-> IssueSymbolDirectoryMessageCode, body |-> one] : one \in CheckedIssueSymbolDirectoryMessage }
        \cup { [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> one] : one \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [tag |-> LimitUpLimitDownPriceBandMessageCode, body |-> one] : one \in CheckedLimitUpLimitDownPriceBandMessage }
        \cup { [tag |-> MarketWideCircuitBreakerDeclineLevelMessageCode, body |-> one] : one \in CheckedMarketWideCircuitBreakerDeclineLevelMessage }
        \cup { [tag |-> MarketWideCircuitBreakerStatusMessageCode, body |-> one] : one \in CheckedMarketWideCircuitBreakerStatusMessage }
        \cup { [tag |-> AuctionCollarMessageCode, body |-> one] : one \in CheckedAuctionCollarMessage }
        \cup { [tag |-> ClosingTradeSummaryReportMessageCode, body |-> one] : one \in CheckedClosingTradeSummaryReportMessage }

(***************************************************************************)
(* Administrative Message                                                  *)
(***************************************************************************)

AdministrativeMessage ==
    [ administrativeMessagePayload : AdministrativeMessagePayload ]

EncodeAdministrativeMessage(message) ==
    EncodeUIntBE(message.administrativeMessagePayload.tag, 1)
        \o EncodeAdministrativeMessagePayload(message.administrativeMessagePayload)

DecodeAdministrativeMessage(bytes) ==
    LET administrativeMessageType == ReadUIntBE(bytes, 1) IN IF ~administrativeMessageType.ok THEN Fail ELSE
    LET administrativeMessagePayload == DecodeAdministrativeMessagePayload(administrativeMessageType.value, administrativeMessageType.rest) IN IF ~administrativeMessagePayload.ok THEN Fail ELSE
    Ok([ administrativeMessagePayload |-> administrativeMessagePayload.value ], administrativeMessagePayload.rest)

ZeroAdministrativeMessage ==
    [ administrativeMessagePayload |-> ZeroAdministrativeMessagePayload ]

(* Administrative Message at zero, then each field in turn at the values it is checked at *)
CheckedAdministrativeMessage ==
    { ZeroAdministrativeMessage }
        \cup { [ZeroAdministrativeMessage EXCEPT !.administrativeMessagePayload = one] : one \in CheckedAdministrativeMessagePayload }

(***************************************************************************)
(* Market Center Volume Group: 9 bytes                                     *)
(***************************************************************************)

MarketCenterVolumeGroup ==
    [ marketCenterIdentifier : Sample(1),
      marketCenterVolume     : Sample(8) ]

EncodeMarketCenterVolumeGroup(message) ==
    message.marketCenterIdentifier
        \o message.marketCenterVolume

DecodeMarketCenterVolumeGroup(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET marketCenterVolume == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~marketCenterVolume.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier |-> marketCenterIdentifier.value,
         marketCenterVolume     |-> marketCenterVolume.value ], marketCenterVolume.rest)

ZeroMarketCenterVolumeGroup ==
    [ marketCenterIdentifier |-> [i \in 1 .. 1 |-> 0],
      marketCenterVolume     |-> [i \in 1 .. 8 |-> 0] ]

(* Market Center Volume Group at zero, then each field in turn at the values it is checked at *)
CheckedMarketCenterVolumeGroup ==
    { ZeroMarketCenterVolumeGroup }
        \cup { [ZeroMarketCenterVolumeGroup EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterVolumeGroup EXCEPT !.marketCenterVolume = one] : one \in Sample(8) }

(* A run of Market Center Volume Group, written one after another *)
RECURSIVE EncodeMarketCenterVolumeGroupList(_)
EncodeMarketCenterVolumeGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketCenterVolumeGroup(Head(messages)) \o EncodeMarketCenterVolumeGroupList(Tail(messages))

(* As many Market Center Volume Group as the field that counts them says *)
RECURSIVE ReadMarketCenterVolumeGroupList(_, _)
ReadMarketCenterVolumeGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketCenterVolumeGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketCenterVolumeGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Center Volume Group of each kind, for the lists that carry them *)
OneMarketCenterVolumeGroup == { ZeroMarketCenterVolumeGroup }

(***************************************************************************)
(* Total Consolidated And Market Center Volume Message                     *)
(***************************************************************************)

TotalConsolidatedAndMarketCenterVolumeMessage ==
    [ marketCenterOriginator  : Sample(1),
      subMarketCenterId       : Sample(1),
      sipTimestamp            : Sample(8),
      timestamp1              : Sample(8),
      participantToken        : Sample(8),
      totalConsolidatedVolume : Sample(8),
      marketCenterVolumeGroup : SampleLists(OneMarketCenterVolumeGroup) ]

EncodeTotalConsolidatedAndMarketCenterVolumeMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.totalConsolidatedVolume
        \o EncodeUIntBE(Len(message.marketCenterVolumeGroup), 2)
        \o EncodeMarketCenterVolumeGroupList(message.marketCenterVolumeGroup)

DecodeTotalConsolidatedAndMarketCenterVolumeMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET totalConsolidatedVolume == ReadBytes(participantToken.rest, 8) IN IF ~totalConsolidatedVolume.ok THEN Fail ELSE
    LET numberOfMarketCenterAttachments == ReadUIntBE(totalConsolidatedVolume.rest, 2) IN IF ~numberOfMarketCenterAttachments.ok THEN Fail ELSE
    LET marketCenterVolumeGroup == ReadMarketCenterVolumeGroupList(numberOfMarketCenterAttachments.rest, numberOfMarketCenterAttachments.value) IN IF ~marketCenterVolumeGroup.ok THEN Fail ELSE
    Ok([ marketCenterOriginator  |-> marketCenterOriginator.value,
         subMarketCenterId       |-> subMarketCenterId.value,
         sipTimestamp            |-> sipTimestamp.value,
         timestamp1              |-> timestamp1.value,
         participantToken        |-> participantToken.value,
         totalConsolidatedVolume |-> totalConsolidatedVolume.value,
         marketCenterVolumeGroup |-> marketCenterVolumeGroup.value ], marketCenterVolumeGroup.rest)

ZeroTotalConsolidatedAndMarketCenterVolumeMessage ==
    [ marketCenterOriginator  |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId       |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp            |-> [i \in 1 .. 8 |-> 0],
      timestamp1              |-> [i \in 1 .. 8 |-> 0],
      participantToken        |-> [i \in 1 .. 8 |-> 0],
      totalConsolidatedVolume |-> [i \in 1 .. 8 |-> 0],
      marketCenterVolumeGroup |-> << >> ]

(* Total Consolidated And Market Center Volume Message at zero, then each field in turn at the values it is checked at *)
CheckedTotalConsolidatedAndMarketCenterVolumeMessage ==
    { ZeroTotalConsolidatedAndMarketCenterVolumeMessage }
        \cup { [ZeroTotalConsolidatedAndMarketCenterVolumeMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroTotalConsolidatedAndMarketCenterVolumeMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroTotalConsolidatedAndMarketCenterVolumeMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroTotalConsolidatedAndMarketCenterVolumeMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroTotalConsolidatedAndMarketCenterVolumeMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroTotalConsolidatedAndMarketCenterVolumeMessage EXCEPT !.totalConsolidatedVolume = one] : one \in Sample(8) }
        \cup { [ZeroTotalConsolidatedAndMarketCenterVolumeMessage EXCEPT !.marketCenterVolumeGroup = one] : one \in SampleLists(OneMarketCenterVolumeGroup) }

(***************************************************************************)
(* Total Consolidated Volume Message Payload, selected by Total            *)
(* Consolidated Volume Message Type                                        *)
(***************************************************************************)

TotalConsolidatedAndMarketCenterVolumeMessageCode == 86  \* "V"

TotalConsolidatedVolumeMessagePayload ==
    [ tag : {TotalConsolidatedAndMarketCenterVolumeMessageCode}, body : TotalConsolidatedAndMarketCenterVolumeMessage ]

EncodeTotalConsolidatedVolumeMessagePayload(message) ==
    CASE message.tag = TotalConsolidatedAndMarketCenterVolumeMessageCode -> EncodeTotalConsolidatedAndMarketCenterVolumeMessage(message.body)

DecodeTotalConsolidatedVolumeMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = TotalConsolidatedAndMarketCenterVolumeMessageCode -> DecodeTotalConsolidatedAndMarketCenterVolumeMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroTotalConsolidatedVolumeMessagePayload == [tag |-> TotalConsolidatedAndMarketCenterVolumeMessageCode, body |-> ZeroTotalConsolidatedAndMarketCenterVolumeMessage]

(* Each Total Consolidated Volume Message Payload in turn, at the values the message it names is checked at *)
CheckedTotalConsolidatedVolumeMessagePayload ==
    { [tag |-> TotalConsolidatedAndMarketCenterVolumeMessageCode, body |-> one] : one \in CheckedTotalConsolidatedAndMarketCenterVolumeMessage }

(***************************************************************************)
(* Total Consolidated Volume Message                                       *)
(***************************************************************************)

TotalConsolidatedVolumeMessage ==
    [ totalConsolidatedVolumeMessagePayload : TotalConsolidatedVolumeMessagePayload ]

EncodeTotalConsolidatedVolumeMessage(message) ==
    EncodeUIntBE(message.totalConsolidatedVolumeMessagePayload.tag, 1)
        \o EncodeTotalConsolidatedVolumeMessagePayload(message.totalConsolidatedVolumeMessagePayload)

DecodeTotalConsolidatedVolumeMessage(bytes) ==
    LET totalConsolidatedVolumeMessageType == ReadUIntBE(bytes, 1) IN IF ~totalConsolidatedVolumeMessageType.ok THEN Fail ELSE
    LET totalConsolidatedVolumeMessagePayload == DecodeTotalConsolidatedVolumeMessagePayload(totalConsolidatedVolumeMessageType.value, totalConsolidatedVolumeMessageType.rest) IN IF ~totalConsolidatedVolumeMessagePayload.ok THEN Fail ELSE
    Ok([ totalConsolidatedVolumeMessagePayload |-> totalConsolidatedVolumeMessagePayload.value ], totalConsolidatedVolumeMessagePayload.rest)

ZeroTotalConsolidatedVolumeMessage ==
    [ totalConsolidatedVolumeMessagePayload |-> ZeroTotalConsolidatedVolumeMessagePayload ]

(* Total Consolidated Volume Message at zero, then each field in turn at the values it is checked at *)
CheckedTotalConsolidatedVolumeMessage ==
    { ZeroTotalConsolidatedVolumeMessage }
        \cup { [ZeroTotalConsolidatedVolumeMessage EXCEPT !.totalConsolidatedVolumeMessagePayload = one] : one \in CheckedTotalConsolidatedVolumeMessagePayload }

(***************************************************************************)
(* Start Of Day Message: 26 bytes                                          *)
(***************************************************************************)

StartOfDayMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeStartOfDayMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeStartOfDayMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroStartOfDayMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* Start Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfDayMessage ==
    { ZeroStartOfDayMessage }
        \cup { [ZeroStartOfDayMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Day Message: 26 bytes                                            *)
(***************************************************************************)

EndOfDayMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeEndOfDayMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeEndOfDayMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroEndOfDayMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfDayMessage ==
    { ZeroEndOfDayMessage }
        \cup { [ZeroEndOfDayMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Session Open Message: 26 bytes                                   *)
(***************************************************************************)

MarketSessionOpenMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeMarketSessionOpenMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeMarketSessionOpenMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroMarketSessionOpenMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* Market Session Open Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSessionOpenMessage ==
    { ZeroMarketSessionOpenMessage }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Session Close Message: 26 bytes                                  *)
(***************************************************************************)

MarketSessionCloseMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeMarketSessionCloseMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeMarketSessionCloseMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroMarketSessionCloseMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* Market Session Close Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSessionCloseMessage ==
    { ZeroMarketSessionCloseMessage }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Transmissions Message: 26 bytes                                  *)
(***************************************************************************)

EndOfTransmissionsMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeEndOfTransmissionsMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeEndOfTransmissionsMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroEndOfTransmissionsMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Transmissions Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTransmissionsMessage ==
    { ZeroEndOfTransmissionsMessage }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Trade Reporting Message: 26 bytes                                *)
(***************************************************************************)

EndOfTradeReportingMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeEndOfTradeReportingMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeEndOfTradeReportingMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroEndOfTradeReportingMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Trade Reporting Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTradeReportingMessage ==
    { ZeroEndOfTradeReportingMessage }
        \cup { [ZeroEndOfTradeReportingMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTradeReportingMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTradeReportingMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEndOfTradeReportingMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroEndOfTradeReportingMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Consolidated Last Sale Eligibility Message: 26 bytes             *)
(***************************************************************************)

EndOfConsolidatedLastSaleEligibilityMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeEndOfConsolidatedLastSaleEligibilityMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeEndOfConsolidatedLastSaleEligibilityMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroEndOfConsolidatedLastSaleEligibilityMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Consolidated Last Sale Eligibility Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfConsolidatedLastSaleEligibilityMessage ==
    { ZeroEndOfConsolidatedLastSaleEligibilityMessage }
        \cup { [ZeroEndOfConsolidatedLastSaleEligibilityMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroEndOfConsolidatedLastSaleEligibilityMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfConsolidatedLastSaleEligibilityMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEndOfConsolidatedLastSaleEligibilityMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroEndOfConsolidatedLastSaleEligibilityMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* Control Message Payload, selected by Control Message Type               *)
(***************************************************************************)

StartOfDayMessageCode == 73  \* "I"
EndOfDayMessageCode == 74  \* "J"
MarketSessionOpenMessageCode == 79  \* "O"
MarketSessionCloseMessageCode == 67  \* "C"
EndOfTransmissionsMessageCode == 90  \* "Z"
EndOfTradeReportingMessageCode == 88  \* "X"
EndOfConsolidatedLastSaleEligibilityMessageCode == 83  \* "S"

ControlMessagePayload ==
    [ tag : {StartOfDayMessageCode}, body : StartOfDayMessage ]
        \cup [ tag : {EndOfDayMessageCode}, body : EndOfDayMessage ]
        \cup [ tag : {MarketSessionOpenMessageCode}, body : MarketSessionOpenMessage ]
        \cup [ tag : {MarketSessionCloseMessageCode}, body : MarketSessionCloseMessage ]
        \cup [ tag : {EndOfTransmissionsMessageCode}, body : EndOfTransmissionsMessage ]
        \cup [ tag : {EndOfTradeReportingMessageCode}, body : EndOfTradeReportingMessage ]
        \cup [ tag : {EndOfConsolidatedLastSaleEligibilityMessageCode}, body : EndOfConsolidatedLastSaleEligibilityMessage ]

EncodeControlMessagePayload(message) ==
    CASE message.tag = StartOfDayMessageCode -> EncodeStartOfDayMessage(message.body)
      [] message.tag = EndOfDayMessageCode -> EncodeEndOfDayMessage(message.body)
      [] message.tag = MarketSessionOpenMessageCode -> EncodeMarketSessionOpenMessage(message.body)
      [] message.tag = MarketSessionCloseMessageCode -> EncodeMarketSessionCloseMessage(message.body)
      [] message.tag = EndOfTransmissionsMessageCode -> EncodeEndOfTransmissionsMessage(message.body)
      [] message.tag = EndOfTradeReportingMessageCode -> EncodeEndOfTradeReportingMessage(message.body)
      [] message.tag = EndOfConsolidatedLastSaleEligibilityMessageCode -> EncodeEndOfConsolidatedLastSaleEligibilityMessage(message.body)

DecodeControlMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = StartOfDayMessageCode -> DecodeStartOfDayMessage(bytes)
              [] tag = EndOfDayMessageCode -> DecodeEndOfDayMessage(bytes)
              [] tag = MarketSessionOpenMessageCode -> DecodeMarketSessionOpenMessage(bytes)
              [] tag = MarketSessionCloseMessageCode -> DecodeMarketSessionCloseMessage(bytes)
              [] tag = EndOfTransmissionsMessageCode -> DecodeEndOfTransmissionsMessage(bytes)
              [] tag = EndOfTradeReportingMessageCode -> DecodeEndOfTradeReportingMessage(bytes)
              [] tag = EndOfConsolidatedLastSaleEligibilityMessageCode -> DecodeEndOfConsolidatedLastSaleEligibilityMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroControlMessagePayload == [tag |-> StartOfDayMessageCode, body |-> ZeroStartOfDayMessage]

(* Each Control Message Payload in turn, at the values the message it names is checked at *)
CheckedControlMessagePayload ==
    { [tag |-> StartOfDayMessageCode, body |-> one] : one \in CheckedStartOfDayMessage }
        \cup { [tag |-> EndOfDayMessageCode, body |-> one] : one \in CheckedEndOfDayMessage }
        \cup { [tag |-> MarketSessionOpenMessageCode, body |-> one] : one \in CheckedMarketSessionOpenMessage }
        \cup { [tag |-> MarketSessionCloseMessageCode, body |-> one] : one \in CheckedMarketSessionCloseMessage }
        \cup { [tag |-> EndOfTransmissionsMessageCode, body |-> one] : one \in CheckedEndOfTransmissionsMessage }
        \cup { [tag |-> EndOfTradeReportingMessageCode, body |-> one] : one \in CheckedEndOfTradeReportingMessage }
        \cup { [tag |-> EndOfConsolidatedLastSaleEligibilityMessageCode, body |-> one] : one \in CheckedEndOfConsolidatedLastSaleEligibilityMessage }

(***************************************************************************)
(* Control Message                                                         *)
(***************************************************************************)

ControlMessage ==
    [ controlMessagePayload : ControlMessagePayload ]

EncodeControlMessage(message) ==
    EncodeUIntBE(message.controlMessagePayload.tag, 1)
        \o EncodeControlMessagePayload(message.controlMessagePayload)

DecodeControlMessage(bytes) ==
    LET controlMessageType == ReadUIntBE(bytes, 1) IN IF ~controlMessageType.ok THEN Fail ELSE
    LET controlMessagePayload == DecodeControlMessagePayload(controlMessageType.value, controlMessageType.rest) IN IF ~controlMessagePayload.ok THEN Fail ELSE
    Ok([ controlMessagePayload |-> controlMessagePayload.value ], controlMessagePayload.rest)

ZeroControlMessage ==
    [ controlMessagePayload |-> ZeroControlMessagePayload ]

(* Control Message at zero, then each field in turn at the values it is checked at *)
CheckedControlMessage ==
    { ZeroControlMessage }
        \cup { [ZeroControlMessage EXCEPT !.controlMessagePayload = one] : one \in CheckedControlMessagePayload }

(***************************************************************************)
(* Category Payload, selected by Message Category                          *)
(***************************************************************************)

TradeMessageCode == 84  \* "T"
AdministrativeMessageCode == 65  \* "A"
TotalConsolidatedVolumeMessageCode == 86  \* "V"
ControlMessageCode == 67  \* "C"

CategoryPayload ==
    [ tag : {TradeMessageCode}, body : TradeMessage ]
        \cup [ tag : {AdministrativeMessageCode}, body : AdministrativeMessage ]
        \cup [ tag : {TotalConsolidatedVolumeMessageCode}, body : TotalConsolidatedVolumeMessage ]
        \cup [ tag : {ControlMessageCode}, body : ControlMessage ]

EncodeCategoryPayload(message) ==
    CASE message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)
      [] message.tag = AdministrativeMessageCode -> EncodeAdministrativeMessage(message.body)
      [] message.tag = TotalConsolidatedVolumeMessageCode -> EncodeTotalConsolidatedVolumeMessage(message.body)
      [] message.tag = ControlMessageCode -> EncodeControlMessage(message.body)

DecodeCategoryPayload(tag, bytes) ==
    LET read ==
            CASE tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] tag = AdministrativeMessageCode -> DecodeAdministrativeMessage(bytes)
              [] tag = TotalConsolidatedVolumeMessageCode -> DecodeTotalConsolidatedVolumeMessage(bytes)
              [] tag = ControlMessageCode -> DecodeControlMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCategoryPayload == [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]

(* Each Category Payload in turn, at the values the message it names is checked at *)
CheckedCategoryPayload ==
    { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }
        \cup { [tag |-> AdministrativeMessageCode, body |-> one] : one \in CheckedAdministrativeMessage }
        \cup { [tag |-> TotalConsolidatedVolumeMessageCode, body |-> one] : one \in CheckedTotalConsolidatedVolumeMessage }
        \cup { [tag |-> ControlMessageCode, body |-> one] : one \in CheckedControlMessage }

(***************************************************************************)
(* Message                                                                 *)
(***************************************************************************)

Message ==
    [ messageLength   : 0 .. 255,
      version         : Sample(1),
      categoryPayload : CategoryPayload ]

EncodeMessage(message) ==
    EncodeUIntBE(message.messageLength, 2)
        \o message.version
        \o EncodeUIntBE(message.categoryPayload.tag, 1)
        \o EncodeCategoryPayload(message.categoryPayload)

DecodeMessage(bytes) ==
    LET messageLength == ReadUIntBE(bytes, 2) IN IF ~messageLength.ok THEN Fail ELSE
    LET version == ReadBytes(messageLength.rest, 1) IN IF ~version.ok THEN Fail ELSE
    LET messageCategory == ReadUIntBE(version.rest, 1) IN IF ~messageCategory.ok THEN Fail ELSE
    LET categoryPayload == DecodeCategoryPayload(messageCategory.value, messageCategory.rest) IN IF ~categoryPayload.ok THEN Fail ELSE
    Ok([ messageLength   |-> messageLength.value,
         version         |-> version.value,
         categoryPayload |-> categoryPayload.value ], categoryPayload.rest)

ZeroMessage ==
    [ messageLength   |-> 0,
      version         |-> [i \in 1 .. 1 |-> 0],
      categoryPayload |-> ZeroCategoryPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.messageLength = one] : one \in {0, 1, 255} }
        \cup { [ZeroMessage EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroMessage EXCEPT !.categoryPayload = one] : one \in CheckedCategoryPayload }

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
    { [ZeroMessage EXCEPT !.categoryPayload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]],
      [ZeroMessage EXCEPT !.categoryPayload = [tag |-> AdministrativeMessageCode, body |-> ZeroAdministrativeMessage]],
      [ZeroMessage EXCEPT !.categoryPayload = [tag |-> TotalConsolidatedVolumeMessageCode, body |-> ZeroTotalConsolidatedVolumeMessage]],
      [ZeroMessage EXCEPT !.categoryPayload = [tag |-> ControlMessageCode, body |-> ZeroControlMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ session        : Sample(10),
      sequenceNumber : Sample(8),
      message        : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.session
        \o message.sequenceNumber
        \o EncodeUIntBE(Len(message.message), 2)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET session == ReadBytes(bytes, 10) IN IF ~session.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(session.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(sequenceNumber.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET message == ReadMessageList(messageCount.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ session        |-> session.value,
         sequenceNumber |-> sequenceNumber.value,
         message        |-> message.value ], message.rest)

ZeroPacket ==
    [ session        |-> [i \in 1 .. 10 |-> 0],
      sequenceNumber |-> [i \in 1 .. 8 |-> 0],
      message        |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(10) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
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

(* Every Trade Report Message Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeReportMessageShortFormMessage ==
    \A message \in CheckedTradeReportMessageShortFormMessage :
        LET read == DecodeTradeReportMessageShortFormMessage(EncodeTradeReportMessageShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Report Message Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeReportMessageLongFormMessage ==
    \A message \in CheckedTradeReportMessageLongFormMessage :
        LET read == DecodeTradeReportMessageLongFormMessage(EncodeTradeReportMessageLongFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancel Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelErrorMessage ==
    \A message \in CheckedTradeCancelErrorMessage :
        LET read == DecodeTradeCancelErrorMessage(EncodeTradeCancelErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCorrectionMessage ==
    \A message \in CheckedTradeCorrectionMessage :
        LET read == DecodeTradeCorrectionMessage(EncodeTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Prior Day As Of Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriorDayAsOfTradeMessage ==
    \A message \in CheckedPriorDayAsOfTradeMessage :
        LET read == DecodePriorDayAsOfTradeMessage(EncodePriorDayAsOfTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional Trade Report Message Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalTradeReportMessageShortFormMessage ==
    \A message \in CheckedFractionalTradeReportMessageShortFormMessage :
        LET read == DecodeFractionalTradeReportMessageShortFormMessage(EncodeFractionalTradeReportMessageShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional Trade Report Message Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalTradeReportMessageLongFormMessage ==
    \A message \in CheckedFractionalTradeReportMessageLongFormMessage :
        LET read == DecodeFractionalTradeReportMessageLongFormMessage(EncodeFractionalTradeReportMessageLongFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional Trade Cancel Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalTradeCancelErrorMessage ==
    \A message \in CheckedFractionalTradeCancelErrorMessage :
        LET read == DecodeFractionalTradeCancelErrorMessage(EncodeFractionalTradeCancelErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalTradeCorrectionMessage ==
    \A message \in CheckedFractionalTradeCorrectionMessage :
        LET read == DecodeFractionalTradeCorrectionMessage(EncodeFractionalTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional As Of Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalAsOfTradeMessage ==
    \A message \in CheckedFractionalAsOfTradeMessage :
        LET read == DecodeFractionalAsOfTradeMessage(EncodeFractionalAsOfTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeMessage ==
    \A message \in CheckedTradeMessage :
        LET read == DecodeTradeMessage(EncodeTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every General Administrative Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGeneralAdministrativeMessage ==
    \A message \in CheckedGeneralAdministrativeMessage :
        LET read == DecodeGeneralAdministrativeMessage(EncodeGeneralAdministrativeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Sro Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossSroTradingActionMessage ==
    \A message \in CheckedCrossSroTradingActionMessage :
        LET read == DecodeCrossSroTradingActionMessage(EncodeCrossSroTradingActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Center Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketCenterTradingActionMessage ==
    \A message \in CheckedMarketCenterTradingActionMessage :
        LET read == DecodeMarketCenterTradingActionMessage(EncodeMarketCenterTradingActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Issue Symbol Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIssueSymbolDirectoryMessage ==
    \A message \in CheckedIssueSymbolDirectoryMessage :
        LET read == DecodeIssueSymbolDirectoryMessage(EncodeIssueSymbolDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reg Sho Short Sale Price Test Restricted Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    \A message \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage :
        LET read == DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Limit Up Limit Down Price Band Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLimitUpLimitDownPriceBandMessage ==
    \A message \in CheckedLimitUpLimitDownPriceBandMessage :
        LET read == DecodeLimitUpLimitDownPriceBandMessage(EncodeLimitUpLimitDownPriceBandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Wide Circuit Breaker Decline Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketWideCircuitBreakerDeclineLevelMessage ==
    \A message \in CheckedMarketWideCircuitBreakerDeclineLevelMessage :
        LET read == DecodeMarketWideCircuitBreakerDeclineLevelMessage(EncodeMarketWideCircuitBreakerDeclineLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Wide Circuit Breaker Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketWideCircuitBreakerStatusMessage ==
    \A message \in CheckedMarketWideCircuitBreakerStatusMessage :
        LET read == DecodeMarketWideCircuitBreakerStatusMessage(EncodeMarketWideCircuitBreakerStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Collar Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionCollarMessage ==
    \A message \in CheckedAuctionCollarMessage :
        LET read == DecodeAuctionCollarMessage(EncodeAuctionCollarMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Center Closing Price And Volume Summary decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketCenterClosingPriceAndVolumeSummary ==
    \A message \in CheckedMarketCenterClosingPriceAndVolumeSummary :
        LET read == DecodeMarketCenterClosingPriceAndVolumeSummary(EncodeMarketCenterClosingPriceAndVolumeSummary(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Closing Trade Summary Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClosingTradeSummaryReportMessage ==
    \A message \in CheckedClosingTradeSummaryReportMessage :
        LET read == DecodeClosingTradeSummaryReportMessage(EncodeClosingTradeSummaryReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Administrative Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAdministrativeMessage ==
    \A message \in CheckedAdministrativeMessage :
        LET read == DecodeAdministrativeMessage(EncodeAdministrativeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Center Volume Group decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketCenterVolumeGroup ==
    \A message \in CheckedMarketCenterVolumeGroup :
        LET read == DecodeMarketCenterVolumeGroup(EncodeMarketCenterVolumeGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Consolidated And Market Center Volume Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalConsolidatedAndMarketCenterVolumeMessage ==
    \A message \in CheckedTotalConsolidatedAndMarketCenterVolumeMessage :
        LET read == DecodeTotalConsolidatedAndMarketCenterVolumeMessage(EncodeTotalConsolidatedAndMarketCenterVolumeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Total Consolidated Volume Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTotalConsolidatedVolumeMessage ==
    \A message \in CheckedTotalConsolidatedVolumeMessage :
        LET read == DecodeTotalConsolidatedVolumeMessage(EncodeTotalConsolidatedVolumeMessage(message))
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

(* Every Market Session Open Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSessionOpenMessage ==
    \A message \in CheckedMarketSessionOpenMessage :
        LET read == DecodeMarketSessionOpenMessage(EncodeMarketSessionOpenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Session Close Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSessionCloseMessage ==
    \A message \in CheckedMarketSessionCloseMessage :
        LET read == DecodeMarketSessionCloseMessage(EncodeMarketSessionCloseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Transmissions Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfTransmissionsMessage ==
    \A message \in CheckedEndOfTransmissionsMessage :
        LET read == DecodeEndOfTransmissionsMessage(EncodeEndOfTransmissionsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Trade Reporting Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfTradeReportingMessage ==
    \A message \in CheckedEndOfTradeReportingMessage :
        LET read == DecodeEndOfTradeReportingMessage(EncodeEndOfTradeReportingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Consolidated Last Sale Eligibility Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfConsolidatedLastSaleEligibilityMessage ==
    \A message \in CheckedEndOfConsolidatedLastSaleEligibilityMessage :
        LET read == DecodeEndOfConsolidatedLastSaleEligibilityMessage(EncodeEndOfConsolidatedLastSaleEligibilityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Control Message decodes back to what was encoded, and leaves nothing over *)
RoundTripControlMessage ==
    \A message \in CheckedControlMessage :
        LET read == DecodeControlMessage(EncodeControlMessage(message))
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

(* A Trade Message Payload is selected by the Trade Message Type it is written under *)
SelectsTradeMessagePayload ==
    \A message \in CheckedTradeMessagePayload :
        LET sent == EncodeTradeMessagePayload(message)
            read == DecodeTradeMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Administrative Message Payload is selected by the Administrative Message Type it is written under *)
SelectsAdministrativeMessagePayload ==
    \A message \in CheckedAdministrativeMessagePayload :
        LET sent == EncodeAdministrativeMessagePayload(message)
            read == DecodeAdministrativeMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Total Consolidated Volume Message Payload is selected by the Total Consolidated Volume Message Type it is written under *)
SelectsTotalConsolidatedVolumeMessagePayload ==
    \A message \in CheckedTotalConsolidatedVolumeMessagePayload :
        LET sent == EncodeTotalConsolidatedVolumeMessagePayload(message)
            read == DecodeTotalConsolidatedVolumeMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Control Message Payload is selected by the Control Message Type it is written under *)
SelectsControlMessagePayload ==
    \A message \in CheckedControlMessagePayload :
        LET sent == EncodeControlMessagePayload(message)
            read == DecodeControlMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Category Payload is selected by the Message Category it is written under *)
SelectsCategoryPayload ==
    \A message \in CheckedCategoryPayload :
        LET sent == EncodeCategoryPayload(message)
            read == DecodeCategoryPayload(message.tag, sent)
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

(* Trade Report Message Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessageShortFormMessage ==
    << [ value |-> [ marketCenterOriginator           |-> Placed(1, 1),
                     subMarketCenterId                |-> Placed(2, 1),
                     sipTimestamp                     |-> Placed(3, 8),
                     timestamp1                       |-> Placed(11, 8),
                     participantToken                 |-> Placed(19, 8),
                     timestamp2                       |-> Placed(27, 8),
                     symbolShort                      |-> Placed(35, 5),
                     tradeId                          |-> Placed(40, 8),
                     tradePriceShort                  |-> Placed(48, 2),
                     tradeVolumeShort                 |-> Placed(50, 2),
                     saleCondition                    |-> Placed(52, 4),
                     tradeThroughExemptFlag           |-> Placed(56, 1),
                     consolidatedPriceChangeIndicator |-> Placed(57, 1),
                     participantPriceChangeIndicator  |-> Placed(58, 1) ],
         sent  |-> Placed(1, 58) ] >>

(* Trade Report Message Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessageShortFormMessage ==
    \A at \in DOMAIN LaidTradeReportMessageShortFormMessage :
        LET laid == LaidTradeReportMessageShortFormMessage[at]
            read == DecodeTradeReportMessageShortFormMessage(laid.sent)
        IN  /\ EncodeTradeReportMessageShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessageLongFormMessage ==
    << [ value |-> [ marketCenterOriginator           |-> Placed(1, 1),
                     subMarketCenterId                |-> Placed(2, 1),
                     sipTimestamp                     |-> Placed(3, 8),
                     timestamp1                       |-> Placed(11, 8),
                     participantToken                 |-> Placed(19, 8),
                     timestamp2                       |-> Placed(27, 8),
                     symbolLong                       |-> Placed(35, 11),
                     tradeId                          |-> Placed(46, 8),
                     tradePriceLong                   |-> Placed(54, 8),
                     tradeVolumeLong                  |-> Placed(62, 4),
                     saleCondition                    |-> Placed(66, 4),
                     tradeThroughExemptFlag           |-> Placed(70, 1),
                     sellersSaleDays                  |-> Placed(71, 2),
                     consolidatedPriceChangeIndicator |-> Placed(73, 1),
                     participantPriceChangeIndicator  |-> Placed(74, 1) ],
         sent  |-> Placed(1, 74) ] >>

(* Trade Report Message Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessageLongFormMessage ==
    \A at \in DOMAIN LaidTradeReportMessageLongFormMessage :
        LET laid == LaidTradeReportMessageLongFormMessage[at]
            read == DecodeTradeReportMessageLongFormMessage(laid.sent)
        IN  /\ EncodeTradeReportMessageLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelErrorMessage ==
    << [ value |-> [ marketCenterOriginator           |-> Placed(1, 1),
                     subMarketCenterId                |-> Placed(2, 1),
                     sipTimestamp                     |-> Placed(3, 8),
                     timestamp1                       |-> Placed(11, 8),
                     participantToken                 |-> Placed(19, 8),
                     timestamp2                       |-> Placed(27, 8),
                     symbolLong                       |-> Placed(35, 11),
                     tradeCancellationType            |-> Placed(46, 1),
                     originalTradeId                  |-> Placed(47, 8),
                     originalTradePrice               |-> Placed(55, 8),
                     originalVolumeShort              |-> Placed(63, 4),
                     originalSaleCondition            |-> Placed(67, 4),
                     originalTradeThroughExemptFlag   |-> Placed(71, 1),
                     originalSellersSaleDays          |-> Placed(72, 2),
                     consolidatedHighPrice            |-> Placed(74, 8),
                     consolidatedLowPrice             |-> Placed(82, 8),
                     consolidatedLastPrice            |-> Placed(90, 8),
                     consolidatedVolume               |-> Placed(98, 8),
                     consolidatedPriceChangeIndicator |-> Placed(106, 1),
                     consolidatedLastPriceOriginator  |-> Placed(107, 1),
                     marketParticipantHighPrice       |-> Placed(108, 8),
                     marketParticipantLowPrice        |-> Placed(116, 8),
                     marketParticipantLastPrice       |-> Placed(124, 8),
                     marketParticipantVolume          |-> Placed(132, 8) ],
         sent  |-> Placed(1, 139) ] >>

(* Trade Cancel Error Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelErrorMessage ==
    \A at \in DOMAIN LaidTradeCancelErrorMessage :
        LET laid == LaidTradeCancelErrorMessage[at]
            read == DecodeTradeCancelErrorMessage(laid.sent)
        IN  /\ EncodeTradeCancelErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionMessage ==
    << [ value |-> [ marketCenterOriginator           |-> Placed(1, 1),
                     subMarketCenterId                |-> Placed(2, 1),
                     sipTimestamp                     |-> Placed(3, 8),
                     timestamp1                       |-> Placed(11, 8),
                     participantToken                 |-> Placed(19, 8),
                     timestamp2                       |-> Placed(27, 8),
                     symbolLong                       |-> Placed(35, 11),
                     originalTradeId                  |-> Placed(46, 8),
                     originalTradePrice               |-> Placed(54, 8),
                     originalVolumeShort              |-> Placed(62, 4),
                     originalSaleCondition            |-> Placed(66, 4),
                     originalTradeThroughExemptFlag   |-> Placed(70, 1),
                     originalSellersSaleDays          |-> Placed(71, 2),
                     correctedTradeId                 |-> Placed(73, 8),
                     correctedTradePrice              |-> Placed(81, 8),
                     correctedVolumeShort             |-> Placed(89, 4),
                     correctedSaleCondition           |-> Placed(93, 4),
                     correctedTradeThroughExemptFlag  |-> Placed(97, 1),
                     correctedSellersSaleDays         |-> Placed(98, 2),
                     consolidatedHighPrice            |-> Placed(100, 8),
                     consolidatedLowPrice             |-> Placed(108, 8),
                     consolidatedLastPrice            |-> Placed(116, 8),
                     consolidatedVolume               |-> Placed(124, 8),
                     consolidatedPriceChangeIndicator |-> Placed(132, 1),
                     consolidatedLastPriceOriginator  |-> Placed(133, 1),
                     marketParticipantHighPrice       |-> Placed(134, 8),
                     marketParticipantLowPrice        |-> Placed(142, 8),
                     marketParticipantLastPrice       |-> Placed(150, 8),
                     marketParticipantVolume          |-> Placed(158, 8) ],
         sent  |-> Placed(1, 165) ] >>

(* Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionMessage ==
    \A at \in DOMAIN LaidTradeCorrectionMessage :
        LET laid == LaidTradeCorrectionMessage[at]
            read == DecodeTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Prior Day As Of Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriorDayAsOfTradeMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     timestamp2             |-> Placed(27, 8),
                     symbolLong             |-> Placed(35, 11),
                     tradeId                |-> Placed(46, 8),
                     tradePriceLong         |-> Placed(54, 8),
                     tradeVolumeLong        |-> Placed(62, 4),
                     saleCondition          |-> Placed(66, 4),
                     tradeThroughExemptFlag |-> Placed(70, 1),
                     sellersSaleDays        |-> Placed(71, 2),
                     asOfAction             |-> Placed(73, 1),
                     timestampOfTrade       |-> Placed(74, 8) ],
         sent  |-> Placed(1, 81) ] >>

(* Prior Day As Of Trade Message writes every byte where the model places it, and reads it from there *)
LayoutPriorDayAsOfTradeMessage ==
    \A at \in DOMAIN LaidPriorDayAsOfTradeMessage :
        LET laid == LaidPriorDayAsOfTradeMessage[at]
            read == DecodePriorDayAsOfTradeMessage(laid.sent)
        IN  /\ EncodePriorDayAsOfTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional Trade Report Message Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalTradeReportMessageShortFormMessage ==
    << [ value |-> [ marketCenterOriginator           |-> Placed(1, 1),
                     subMarketCenterId                |-> Placed(2, 1),
                     sipTimestamp                     |-> Placed(3, 8),
                     timestamp1                       |-> Placed(11, 8),
                     participantToken                 |-> Placed(19, 8),
                     timestamp2                       |-> Placed(27, 8),
                     symbolShort                      |-> Placed(35, 5),
                     tradeId                          |-> Placed(40, 8),
                     tradePriceShort                  |-> Placed(48, 2),
                     tradeVolume                      |-> Placed(50, 8),
                     saleCondition                    |-> Placed(58, 4),
                     tradeThroughExemptFlag           |-> Placed(62, 1),
                     consolidatedPriceChangeIndicator |-> Placed(63, 1),
                     participantPriceChangeIndicator  |-> Placed(64, 1) ],
         sent  |-> Placed(1, 64) ] >>

(* Fractional Trade Report Message Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalTradeReportMessageShortFormMessage ==
    \A at \in DOMAIN LaidFractionalTradeReportMessageShortFormMessage :
        LET laid == LaidFractionalTradeReportMessageShortFormMessage[at]
            read == DecodeFractionalTradeReportMessageShortFormMessage(laid.sent)
        IN  /\ EncodeFractionalTradeReportMessageShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional Trade Report Message Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalTradeReportMessageLongFormMessage ==
    << [ value |-> [ marketCenterOriginator           |-> Placed(1, 1),
                     subMarketCenterId                |-> Placed(2, 1),
                     sipTimestamp                     |-> Placed(3, 8),
                     timestamp1                       |-> Placed(11, 8),
                     participantToken                 |-> Placed(19, 8),
                     timestamp2                       |-> Placed(27, 8),
                     symbolLong                       |-> Placed(35, 11),
                     tradeId                          |-> Placed(46, 8),
                     tradePriceLong                   |-> Placed(54, 8),
                     tradeVolume                      |-> Placed(62, 8),
                     saleCondition                    |-> Placed(70, 4),
                     tradeThroughExemptFlag           |-> Placed(74, 1),
                     sellersSaleDays                  |-> Placed(75, 2),
                     consolidatedPriceChangeIndicator |-> Placed(77, 1),
                     participantPriceChangeIndicator  |-> Placed(78, 1) ],
         sent  |-> Placed(1, 78) ] >>

(* Fractional Trade Report Message Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalTradeReportMessageLongFormMessage ==
    \A at \in DOMAIN LaidFractionalTradeReportMessageLongFormMessage :
        LET laid == LaidFractionalTradeReportMessageLongFormMessage[at]
            read == DecodeFractionalTradeReportMessageLongFormMessage(laid.sent)
        IN  /\ EncodeFractionalTradeReportMessageLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional Trade Cancel Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalTradeCancelErrorMessage ==
    << [ value |-> [ marketCenterOriginator           |-> Placed(1, 1),
                     subMarketCenterId                |-> Placed(2, 1),
                     sipTimestamp                     |-> Placed(3, 8),
                     timestamp1                       |-> Placed(11, 8),
                     participantToken                 |-> Placed(19, 8),
                     timestamp2                       |-> Placed(27, 8),
                     symbolLong                       |-> Placed(35, 11),
                     tradeCancellationType            |-> Placed(46, 1),
                     originalTradeId                  |-> Placed(47, 8),
                     originalTradePrice               |-> Placed(55, 8),
                     originalVolumeLong               |-> Placed(63, 8),
                     originalSaleCondition            |-> Placed(71, 4),
                     originalTradeThroughExemptFlag   |-> Placed(75, 1),
                     originalSellersSaleDays          |-> Placed(76, 2),
                     consolidatedHighPrice            |-> Placed(78, 8),
                     consolidatedLowPrice             |-> Placed(86, 8),
                     consolidatedLastPrice            |-> Placed(94, 8),
                     consolidatedVolume               |-> Placed(102, 8),
                     consolidatedPriceChangeIndicator |-> Placed(110, 1),
                     consolidatedLastPriceOriginator  |-> Placed(111, 1),
                     marketParticipantHighPrice       |-> Placed(112, 8),
                     marketParticipantLowPrice        |-> Placed(120, 8),
                     marketParticipantLastPrice       |-> Placed(128, 8),
                     marketParticipantVolume          |-> Placed(136, 8) ],
         sent  |-> Placed(1, 143) ] >>

(* Fractional Trade Cancel Error Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalTradeCancelErrorMessage ==
    \A at \in DOMAIN LaidFractionalTradeCancelErrorMessage :
        LET laid == LaidFractionalTradeCancelErrorMessage[at]
            read == DecodeFractionalTradeCancelErrorMessage(laid.sent)
        IN  /\ EncodeFractionalTradeCancelErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalTradeCorrectionMessage ==
    << [ value |-> [ marketCenterOriginator           |-> Placed(1, 1),
                     subMarketCenterId                |-> Placed(2, 1),
                     sipTimestamp                     |-> Placed(3, 8),
                     timestamp1                       |-> Placed(11, 8),
                     participantToken                 |-> Placed(19, 8),
                     timestamp2                       |-> Placed(27, 8),
                     symbolLong                       |-> Placed(35, 11),
                     originalTradeId                  |-> Placed(46, 8),
                     originalTradePrice               |-> Placed(54, 8),
                     originalVolumeLong               |-> Placed(62, 8),
                     originalSaleCondition            |-> Placed(70, 4),
                     originalTradeThroughExemptFlag   |-> Placed(74, 1),
                     originalSellersSaleDays          |-> Placed(75, 2),
                     correctedTradeId                 |-> Placed(77, 8),
                     correctedTradePrice              |-> Placed(85, 8),
                     correctedVolumeLong              |-> Placed(93, 8),
                     correctedSaleCondition           |-> Placed(101, 4),
                     correctedTradeThroughExemptFlag  |-> Placed(105, 1),
                     correctedSellersSaleDays         |-> Placed(106, 2),
                     consolidatedHighPrice            |-> Placed(108, 8),
                     consolidatedLowPrice             |-> Placed(116, 8),
                     consolidatedLastPrice            |-> Placed(124, 8),
                     consolidatedVolume               |-> Placed(132, 8),
                     consolidatedPriceChangeIndicator |-> Placed(140, 1),
                     consolidatedLastPriceOriginator  |-> Placed(141, 1),
                     marketParticipantHighPrice       |-> Placed(142, 8),
                     marketParticipantLowPrice        |-> Placed(150, 8),
                     marketParticipantLastPrice       |-> Placed(158, 8),
                     marketParticipantVolume          |-> Placed(166, 8) ],
         sent  |-> Placed(1, 173) ] >>

(* Fractional Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalTradeCorrectionMessage ==
    \A at \in DOMAIN LaidFractionalTradeCorrectionMessage :
        LET laid == LaidFractionalTradeCorrectionMessage[at]
            read == DecodeFractionalTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeFractionalTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional As Of Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalAsOfTradeMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     timestamp2             |-> Placed(27, 8),
                     symbolLong             |-> Placed(35, 11),
                     tradeId                |-> Placed(46, 8),
                     tradePriceLong         |-> Placed(54, 8),
                     tradeVolume            |-> Placed(62, 8),
                     saleCondition          |-> Placed(70, 4),
                     tradeThroughExemptFlag |-> Placed(74, 1),
                     sellersSaleDays        |-> Placed(75, 2),
                     asOfAction             |-> Placed(77, 1),
                     timestampOfTrade       |-> Placed(78, 8) ],
         sent  |-> Placed(1, 85) ] >>

(* Fractional As Of Trade Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalAsOfTradeMessage ==
    \A at \in DOMAIN LaidFractionalAsOfTradeMessage :
        LET laid == LaidFractionalAsOfTradeMessage[at]
            read == DecodeFractionalAsOfTradeMessage(laid.sent)
        IN  /\ EncodeFractionalAsOfTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ tradeMessagePayload |-> [tag |-> TradeReportMessageShortFormMessageCode, body |-> LaidTradeReportMessageShortFormMessage[1].value] ],
         sent  |-> <<65>> \o LaidTradeReportMessageShortFormMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> TradeReportMessageLongFormMessageCode, body |-> LaidTradeReportMessageLongFormMessage[1].value] ],
         sent  |-> <<87>> \o LaidTradeReportMessageLongFormMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> TradeCancelErrorMessageCode, body |-> LaidTradeCancelErrorMessage[1].value] ],
         sent  |-> <<90>> \o LaidTradeCancelErrorMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> TradeCorrectionMessageCode, body |-> LaidTradeCorrectionMessage[1].value] ],
         sent  |-> <<89>> \o LaidTradeCorrectionMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> PriorDayAsOfTradeMessageCode, body |-> LaidPriorDayAsOfTradeMessage[1].value] ],
         sent  |-> <<72>> \o LaidPriorDayAsOfTradeMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> FractionalTradeReportMessageShortFormMessageCode, body |-> LaidFractionalTradeReportMessageShortFormMessage[1].value] ],
         sent  |-> <<77>> \o LaidFractionalTradeReportMessageShortFormMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> FractionalTradeReportMessageLongFormMessageCode, body |-> LaidFractionalTradeReportMessageLongFormMessage[1].value] ],
         sent  |-> <<78>> \o LaidFractionalTradeReportMessageLongFormMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> FractionalTradeCancelErrorMessageCode, body |-> LaidFractionalTradeCancelErrorMessage[1].value] ],
         sent  |-> <<79>> \o LaidFractionalTradeCancelErrorMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> FractionalTradeCorrectionMessageCode, body |-> LaidFractionalTradeCorrectionMessage[1].value] ],
         sent  |-> <<80>> \o LaidFractionalTradeCorrectionMessage[1].sent ],
       [ value |-> [ tradeMessagePayload |-> [tag |-> FractionalAsOfTradeMessageCode, body |-> LaidFractionalAsOfTradeMessage[1].value] ],
         sent  |-> <<81>> \o LaidFractionalAsOfTradeMessage[1].sent ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* General Administrative Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGeneralAdministrativeMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     text                   |-> Placed(29, 3) ],
         sent  |-> Placed(1, 26) \o <<0, 3>> \o Placed(29, 3) ] >>

(* General Administrative Message writes every byte where the model places it, and reads it from there *)
LayoutGeneralAdministrativeMessage ==
    \A at \in DOMAIN LaidGeneralAdministrativeMessage :
        LET laid == LaidGeneralAdministrativeMessage[at]
            read == DecodeGeneralAdministrativeMessage(laid.sent)
        IN  /\ EncodeGeneralAdministrativeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Sro Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossSroTradingActionMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbolLong                  |-> Placed(27, 11),
                     tradingActionCode           |-> Placed(38, 1),
                     tradingActionSequenceNumber |-> Placed(39, 4),
                     actionTime                  |-> Placed(43, 8),
                     reasonForTheTradingAction   |-> Placed(51, 6) ],
         sent  |-> Placed(1, 56) ] >>

(* Cross Sro Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutCrossSroTradingActionMessage ==
    \A at \in DOMAIN LaidCrossSroTradingActionMessage :
        LET laid == LaidCrossSroTradingActionMessage[at]
            read == DecodeCrossSroTradingActionMessage(laid.sent)
        IN  /\ EncodeCrossSroTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Center Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketCenterTradingActionMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     symbolLong             |-> Placed(27, 11),
                     tradingActionCode      |-> Placed(38, 1),
                     actionTime             |-> Placed(39, 8),
                     marketCenterIdentifier |-> Placed(47, 1) ],
         sent  |-> Placed(1, 47) ] >>

(* Market Center Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutMarketCenterTradingActionMessage ==
    \A at \in DOMAIN LaidMarketCenterTradingActionMessage :
        LET laid == LaidMarketCenterTradingActionMessage[at]
            read == DecodeMarketCenterTradingActionMessage(laid.sent)
        IN  /\ EncodeMarketCenterTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Issue Symbol Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIssueSymbolDirectoryMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbolLong                  |-> Placed(27, 11),
                     oldSymbol                   |-> Placed(38, 11),
                     issueName                   |-> Placed(49, 30),
                     issueType                   |-> Placed(79, 1),
                     issueSubtype                |-> Placed(80, 2),
                     marketTier                  |-> Placed(82, 1),
                     authenticity                |-> Placed(83, 1),
                     shortSaleThresholdIndicator |-> Placed(84, 1),
                     roundLotSize                |-> Placed(85, 2),
                     financialStatusIndicator    |-> Placed(87, 1) ],
         sent  |-> Placed(1, 87) ] >>

(* Issue Symbol Directory Message writes every byte where the model places it, and reads it from there *)
LayoutIssueSymbolDirectoryMessage ==
    \A at \in DOMAIN LaidIssueSymbolDirectoryMessage :
        LET laid == LaidIssueSymbolDirectoryMessage[at]
            read == DecodeIssueSymbolDirectoryMessage(laid.sent)
        IN  /\ EncodeIssueSymbolDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     symbolLong             |-> Placed(27, 11),
                     regShoAction           |-> Placed(38, 1) ],
         sent  |-> Placed(1, 38) ] >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    \A at \in DOMAIN LaidRegShoShortSalePriceTestRestrictedIndicatorMessage :
        LET laid == LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[at]
            read == DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(laid.sent)
        IN  /\ EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Limit Up Limit Down Price Band Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLimitUpLimitDownPriceBandMessage ==
    << [ value |-> [ marketCenterOriginator     |-> Placed(1, 1),
                     subMarketCenterId          |-> Placed(2, 1),
                     sipTimestamp               |-> Placed(3, 8),
                     timestamp1                 |-> Placed(11, 8),
                     participantToken           |-> Placed(19, 8),
                     symbolLong                 |-> Placed(27, 11),
                     luldPriceBandIndicator     |-> Placed(38, 1),
                     luldPriceBandEffectiveTime |-> Placed(39, 8),
                     limitDownPrice             |-> Placed(47, 8),
                     limitUpPrice               |-> Placed(55, 8) ],
         sent  |-> Placed(1, 62) ] >>

(* Limit Up Limit Down Price Band Message writes every byte where the model places it, and reads it from there *)
LayoutLimitUpLimitDownPriceBandMessage ==
    \A at \in DOMAIN LaidLimitUpLimitDownPriceBandMessage :
        LET laid == LaidLimitUpLimitDownPriceBandMessage[at]
            read == DecodeLimitUpLimitDownPriceBandMessage(laid.sent)
        IN  /\ EncodeLimitUpLimitDownPriceBandMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Wide Circuit Breaker Decline Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketWideCircuitBreakerDeclineLevelMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     mwcbLevel1             |-> Placed(27, 8),
                     mwcbLevel2             |-> Placed(35, 8),
                     mwcbLevel3             |-> Placed(43, 8) ],
         sent  |-> Placed(1, 50) ] >>

(* Market Wide Circuit Breaker Decline Level Message writes every byte where the model places it, and reads it from there *)
LayoutMarketWideCircuitBreakerDeclineLevelMessage ==
    \A at \in DOMAIN LaidMarketWideCircuitBreakerDeclineLevelMessage :
        LET laid == LaidMarketWideCircuitBreakerDeclineLevelMessage[at]
            read == DecodeMarketWideCircuitBreakerDeclineLevelMessage(laid.sent)
        IN  /\ EncodeMarketWideCircuitBreakerDeclineLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Wide Circuit Breaker Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketWideCircuitBreakerStatusMessage ==
    << [ value |-> [ marketCenterOriginator   |-> Placed(1, 1),
                     subMarketCenterId        |-> Placed(2, 1),
                     sipTimestamp             |-> Placed(3, 8),
                     timestamp1               |-> Placed(11, 8),
                     participantToken         |-> Placed(19, 8),
                     mwcbStatusLevelIndicator |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Market Wide Circuit Breaker Status Message writes every byte where the model places it, and reads it from there *)
LayoutMarketWideCircuitBreakerStatusMessage ==
    \A at \in DOMAIN LaidMarketWideCircuitBreakerStatusMessage :
        LET laid == LaidMarketWideCircuitBreakerStatusMessage[at]
            read == DecodeMarketWideCircuitBreakerStatusMessage(laid.sent)
        IN  /\ EncodeMarketWideCircuitBreakerStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Collar Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionCollarMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbolLong                  |-> Placed(27, 11),
                     tradingActionSequenceNumber |-> Placed(38, 4),
                     collarReferencePrice        |-> Placed(42, 8),
                     collarUpPrice               |-> Placed(50, 8),
                     collarDownPrice             |-> Placed(58, 8),
                     collarExtensionIndicator    |-> Placed(66, 1) ],
         sent  |-> Placed(1, 66) ] >>

(* Auction Collar Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionCollarMessage ==
    \A at \in DOMAIN LaidAuctionCollarMessage :
        LET laid == LaidAuctionCollarMessage[at]
            read == DecodeAuctionCollarMessage(laid.sent)
        IN  /\ EncodeAuctionCollarMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Center Closing Price And Volume Summary laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketCenterClosingPriceAndVolumeSummary ==
    << [ value |-> [ marketCenterIdentifier     |-> Placed(1, 1),
                     marketCenterClosingPrice   |-> Placed(2, 8),
                     marketCenterVolume         |-> Placed(10, 8),
                     marketCenterCloseIndicator |-> Placed(18, 1),
                     marketParticipantHighPrice |-> Placed(19, 8),
                     marketParticipantLowPrice  |-> Placed(27, 8) ],
         sent  |-> Placed(1, 34) ] >>

(* Market Center Closing Price And Volume Summary writes every byte where the model places it, and reads it from there *)
LayoutMarketCenterClosingPriceAndVolumeSummary ==
    \A at \in DOMAIN LaidMarketCenterClosingPriceAndVolumeSummary :
        LET laid == LaidMarketCenterClosingPriceAndVolumeSummary[at]
            read == DecodeMarketCenterClosingPriceAndVolumeSummary(laid.sent)
        IN  /\ EncodeMarketCenterClosingPriceAndVolumeSummary(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Closing Trade Summary Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClosingTradeSummaryReportMessage ==
    << [ value |-> [ marketCenterOriginator                   |-> Placed(1, 1),
                     subMarketCenterId                        |-> Placed(2, 1),
                     sipTimestamp                             |-> Placed(3, 8),
                     timestamp1                               |-> Placed(11, 8),
                     participantToken                         |-> Placed(19, 8),
                     symbolLong                               |-> Placed(27, 11),
                     dailyConsolidatedHighPrice               |-> Placed(38, 8),
                     dailyConsolidatedLowPrice                |-> Placed(46, 8),
                     dailyConsolidatedClosingPrice            |-> Placed(54, 8),
                     consolidatedLastPriceOriginator          |-> Placed(62, 1),
                     consolidatedVolume                       |-> Placed(63, 8),
                     tradingActionIndicator                   |-> Placed(71, 1),
                     marketCenterClosingPriceAndVolumeSummary |-> <<LaidMarketCenterClosingPriceAndVolumeSummary[1].value, LaidMarketCenterClosingPriceAndVolumeSummary[1].value>> ],
         sent  |-> Placed(1, 71) \o <<0, 2>> \o LaidMarketCenterClosingPriceAndVolumeSummary[1].sent \o LaidMarketCenterClosingPriceAndVolumeSummary[1].sent ] >>

(* Closing Trade Summary Report Message writes every byte where the model places it, and reads it from there *)
LayoutClosingTradeSummaryReportMessage ==
    \A at \in DOMAIN LaidClosingTradeSummaryReportMessage :
        LET laid == LaidClosingTradeSummaryReportMessage[at]
            read == DecodeClosingTradeSummaryReportMessage(laid.sent)
        IN  /\ EncodeClosingTradeSummaryReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Administrative Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAdministrativeMessage ==
    << [ value |-> [ administrativeMessagePayload |-> [tag |-> GeneralAdministrativeMessageCode, body |-> LaidGeneralAdministrativeMessage[1].value] ],
         sent  |-> <<65>> \o LaidGeneralAdministrativeMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> CrossSroTradingActionMessageCode, body |-> LaidCrossSroTradingActionMessage[1].value] ],
         sent  |-> <<72>> \o LaidCrossSroTradingActionMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MarketCenterTradingActionMessageCode, body |-> LaidMarketCenterTradingActionMessage[1].value] ],
         sent  |-> <<75>> \o LaidMarketCenterTradingActionMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> IssueSymbolDirectoryMessageCode, body |-> LaidIssueSymbolDirectoryMessage[1].value] ],
         sent  |-> <<66>> \o LaidIssueSymbolDirectoryMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].value] ],
         sent  |-> <<86>> \o LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> LimitUpLimitDownPriceBandMessageCode, body |-> LaidLimitUpLimitDownPriceBandMessage[1].value] ],
         sent  |-> <<80>> \o LaidLimitUpLimitDownPriceBandMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MarketWideCircuitBreakerDeclineLevelMessageCode, body |-> LaidMarketWideCircuitBreakerDeclineLevelMessage[1].value] ],
         sent  |-> <<67>> \o LaidMarketWideCircuitBreakerDeclineLevelMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MarketWideCircuitBreakerStatusMessageCode, body |-> LaidMarketWideCircuitBreakerStatusMessage[1].value] ],
         sent  |-> <<68>> \o LaidMarketWideCircuitBreakerStatusMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> AuctionCollarMessageCode, body |-> LaidAuctionCollarMessage[1].value] ],
         sent  |-> <<69>> \o LaidAuctionCollarMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> ClosingTradeSummaryReportMessageCode, body |-> LaidClosingTradeSummaryReportMessage[1].value] ],
         sent  |-> <<85>> \o LaidClosingTradeSummaryReportMessage[1].sent ] >>

(* Administrative Message writes every byte where the model places it, and reads it from there *)
LayoutAdministrativeMessage ==
    \A at \in DOMAIN LaidAdministrativeMessage :
        LET laid == LaidAdministrativeMessage[at]
            read == DecodeAdministrativeMessage(laid.sent)
        IN  /\ EncodeAdministrativeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Center Volume Group laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketCenterVolumeGroup ==
    << [ value |-> [ marketCenterIdentifier |-> Placed(1, 1),
                     marketCenterVolume     |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Market Center Volume Group writes every byte where the model places it, and reads it from there *)
LayoutMarketCenterVolumeGroup ==
    \A at \in DOMAIN LaidMarketCenterVolumeGroup :
        LET laid == LaidMarketCenterVolumeGroup[at]
            read == DecodeMarketCenterVolumeGroup(laid.sent)
        IN  /\ EncodeMarketCenterVolumeGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Consolidated And Market Center Volume Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalConsolidatedAndMarketCenterVolumeMessage ==
    << [ value |-> [ marketCenterOriginator  |-> Placed(1, 1),
                     subMarketCenterId       |-> Placed(2, 1),
                     sipTimestamp            |-> Placed(3, 8),
                     timestamp1              |-> Placed(11, 8),
                     participantToken        |-> Placed(19, 8),
                     totalConsolidatedVolume |-> Placed(27, 8),
                     marketCenterVolumeGroup |-> <<LaidMarketCenterVolumeGroup[1].value, LaidMarketCenterVolumeGroup[1].value>> ],
         sent  |-> Placed(1, 34) \o <<0, 2>> \o LaidMarketCenterVolumeGroup[1].sent \o LaidMarketCenterVolumeGroup[1].sent ] >>

(* Total Consolidated And Market Center Volume Message writes every byte where the model places it, and reads it from there *)
LayoutTotalConsolidatedAndMarketCenterVolumeMessage ==
    \A at \in DOMAIN LaidTotalConsolidatedAndMarketCenterVolumeMessage :
        LET laid == LaidTotalConsolidatedAndMarketCenterVolumeMessage[at]
            read == DecodeTotalConsolidatedAndMarketCenterVolumeMessage(laid.sent)
        IN  /\ EncodeTotalConsolidatedAndMarketCenterVolumeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Total Consolidated Volume Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTotalConsolidatedVolumeMessage ==
    << [ value |-> [ totalConsolidatedVolumeMessagePayload |-> [tag |-> TotalConsolidatedAndMarketCenterVolumeMessageCode, body |-> LaidTotalConsolidatedAndMarketCenterVolumeMessage[1].value] ],
         sent  |-> <<86>> \o LaidTotalConsolidatedAndMarketCenterVolumeMessage[1].sent ] >>

(* Total Consolidated Volume Message writes every byte where the model places it, and reads it from there *)
LayoutTotalConsolidatedVolumeMessage ==
    \A at \in DOMAIN LaidTotalConsolidatedVolumeMessage :
        LET laid == LaidTotalConsolidatedVolumeMessage[at]
            read == DecodeTotalConsolidatedVolumeMessage(laid.sent)
        IN  /\ EncodeTotalConsolidatedVolumeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Start Of Day Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStartOfDayMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Start Of Day Message writes every byte where the model places it, and reads it from there *)
LayoutStartOfDayMessage ==
    \A at \in DOMAIN LaidStartOfDayMessage :
        LET laid == LaidStartOfDayMessage[at]
            read == DecodeStartOfDayMessage(laid.sent)
        IN  /\ EncodeStartOfDayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Day Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfDayMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* End Of Day Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfDayMessage ==
    \A at \in DOMAIN LaidEndOfDayMessage :
        LET laid == LaidEndOfDayMessage[at]
            read == DecodeEndOfDayMessage(laid.sent)
        IN  /\ EncodeEndOfDayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Session Open Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSessionOpenMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Market Session Open Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSessionOpenMessage ==
    \A at \in DOMAIN LaidMarketSessionOpenMessage :
        LET laid == LaidMarketSessionOpenMessage[at]
            read == DecodeMarketSessionOpenMessage(laid.sent)
        IN  /\ EncodeMarketSessionOpenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Session Close Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSessionCloseMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Market Session Close Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSessionCloseMessage ==
    \A at \in DOMAIN LaidMarketSessionCloseMessage :
        LET laid == LaidMarketSessionCloseMessage[at]
            read == DecodeMarketSessionCloseMessage(laid.sent)
        IN  /\ EncodeMarketSessionCloseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Transmissions Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTransmissionsMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* End Of Transmissions Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfTransmissionsMessage ==
    \A at \in DOMAIN LaidEndOfTransmissionsMessage :
        LET laid == LaidEndOfTransmissionsMessage[at]
            read == DecodeEndOfTransmissionsMessage(laid.sent)
        IN  /\ EncodeEndOfTransmissionsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Trade Reporting Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTradeReportingMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* End Of Trade Reporting Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfTradeReportingMessage ==
    \A at \in DOMAIN LaidEndOfTradeReportingMessage :
        LET laid == LaidEndOfTradeReportingMessage[at]
            read == DecodeEndOfTradeReportingMessage(laid.sent)
        IN  /\ EncodeEndOfTradeReportingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Consolidated Last Sale Eligibility Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfConsolidatedLastSaleEligibilityMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* End Of Consolidated Last Sale Eligibility Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfConsolidatedLastSaleEligibilityMessage ==
    \A at \in DOMAIN LaidEndOfConsolidatedLastSaleEligibilityMessage :
        LET laid == LaidEndOfConsolidatedLastSaleEligibilityMessage[at]
            read == DecodeEndOfConsolidatedLastSaleEligibilityMessage(laid.sent)
        IN  /\ EncodeEndOfConsolidatedLastSaleEligibilityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Control Message laid out: what each field holds, and the bytes the model sends it as *)
LaidControlMessage ==
    << [ value |-> [ controlMessagePayload |-> [tag |-> StartOfDayMessageCode, body |-> LaidStartOfDayMessage[1].value] ],
         sent  |-> <<73>> \o LaidStartOfDayMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfDayMessageCode, body |-> LaidEndOfDayMessage[1].value] ],
         sent  |-> <<74>> \o LaidEndOfDayMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> MarketSessionOpenMessageCode, body |-> LaidMarketSessionOpenMessage[1].value] ],
         sent  |-> <<79>> \o LaidMarketSessionOpenMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> MarketSessionCloseMessageCode, body |-> LaidMarketSessionCloseMessage[1].value] ],
         sent  |-> <<67>> \o LaidMarketSessionCloseMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfTransmissionsMessageCode, body |-> LaidEndOfTransmissionsMessage[1].value] ],
         sent  |-> <<90>> \o LaidEndOfTransmissionsMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfTradeReportingMessageCode, body |-> LaidEndOfTradeReportingMessage[1].value] ],
         sent  |-> <<88>> \o LaidEndOfTradeReportingMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfConsolidatedLastSaleEligibilityMessageCode, body |-> LaidEndOfConsolidatedLastSaleEligibilityMessage[1].value] ],
         sent  |-> <<83>> \o LaidEndOfConsolidatedLastSaleEligibilityMessage[1].sent ] >>

(* Control Message writes every byte where the model places it, and reads it from there *)
LayoutControlMessage ==
    \A at \in DOMAIN LaidControlMessage :
        LET laid == LaidControlMessage[at]
            read == DecodeControlMessage(laid.sent)
        IN  /\ EncodeControlMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ messageLength   |-> 258,
              version         |-> Placed(3, 1),
              categoryPayload |-> [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<1, 2>> \o Placed(3, 1) \o <<84>> \o LaidTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.categoryPayload = [tag |-> AdministrativeMessageCode, body |-> LaidAdministrativeMessage[1].value]],
         sent  |-> <<1, 2>> \o Placed(3, 1) \o <<65>> \o LaidAdministrativeMessage[1].sent ],
       [ value |-> [first EXCEPT !.categoryPayload = [tag |-> TotalConsolidatedVolumeMessageCode, body |-> LaidTotalConsolidatedVolumeMessage[1].value]],
         sent  |-> <<1, 2>> \o Placed(3, 1) \o <<86>> \o LaidTotalConsolidatedVolumeMessage[1].sent ],
       [ value |-> [first EXCEPT !.categoryPayload = [tag |-> ControlMessageCode, body |-> LaidControlMessage[1].value]],
         sent  |-> <<1, 2>> \o Placed(3, 1) \o <<67>> \o LaidControlMessage[1].sent ] >>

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
                     sequenceNumber |-> Placed(11, 8),
                     message        |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 18) \o <<0, 2>> \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

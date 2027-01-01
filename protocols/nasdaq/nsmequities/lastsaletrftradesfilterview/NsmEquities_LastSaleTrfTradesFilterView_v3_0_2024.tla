--------- MODULE NsmEquities_LastSaleTrfTradesFilterView_v3_0_2024 ---------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Last Sale Trf Trades FilterView v3.0.2024                      *)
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
(* System Event Message: 1 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ eventCode : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET eventCode == ReadBytes(bytes, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ eventCode |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ eventCode |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Sale Condition Modifier: 4 bytes                                        *)
(***************************************************************************)

SaleConditionModifier ==
    [ settlementType          : Sample(1),
      tradeThroughExemption   : Sample(1),
      extendedHoursOrSoldCode : Sample(1),
      specialSaleCondition    : Sample(1) ]

EncodeSaleConditionModifier(message) ==
    message.settlementType
        \o message.tradeThroughExemption
        \o message.extendedHoursOrSoldCode
        \o message.specialSaleCondition

DecodeSaleConditionModifier(bytes) ==
    LET settlementType == ReadBytes(bytes, 1) IN IF ~settlementType.ok THEN Fail ELSE
    LET tradeThroughExemption == ReadBytes(settlementType.rest, 1) IN IF ~tradeThroughExemption.ok THEN Fail ELSE
    LET extendedHoursOrSoldCode == ReadBytes(tradeThroughExemption.rest, 1) IN IF ~extendedHoursOrSoldCode.ok THEN Fail ELSE
    LET specialSaleCondition == ReadBytes(extendedHoursOrSoldCode.rest, 1) IN IF ~specialSaleCondition.ok THEN Fail ELSE
    Ok([ settlementType          |-> settlementType.value,
         tradeThroughExemption   |-> tradeThroughExemption.value,
         extendedHoursOrSoldCode |-> extendedHoursOrSoldCode.value,
         specialSaleCondition    |-> specialSaleCondition.value ], specialSaleCondition.rest)

ZeroSaleConditionModifier ==
    [ settlementType          |-> [i \in 1 .. 1 |-> 0],
      tradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      extendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      specialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedSaleConditionModifier ==
    { ZeroSaleConditionModifier }
        \cup { [ZeroSaleConditionModifier EXCEPT !.settlementType = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier EXCEPT !.tradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier EXCEPT !.extendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier EXCEPT !.specialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Report Message: 32 bytes                                          *)
(***************************************************************************)

TradeReportMessage ==
    [ marketCenterIdentifier : Sample(1),
      issueSymbol            : Sample(8),
      securityClass          : Sample(1),
      tradeControlNumber     : Sample(10),
      tradePrice             : Sample(4),
      tradeSize              : Sample(4),
      saleConditionModifier  : SaleConditionModifier ]

EncodeTradeReportMessage(message) ==
    message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.tradeControlNumber
        \o message.tradePrice
        \o message.tradeSize
        \o EncodeSaleConditionModifier(message.saleConditionModifier)

DecodeTradeReportMessage(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET tradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~tradeControlNumber.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradeControlNumber.rest, 4) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradeSize == ReadBytes(tradePrice.rest, 4) IN IF ~tradeSize.ok THEN Fail ELSE
    LET saleConditionModifier == DecodeSaleConditionModifier(tradeSize.rest) IN IF ~saleConditionModifier.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier |-> marketCenterIdentifier.value,
         issueSymbol            |-> issueSymbol.value,
         securityClass          |-> securityClass.value,
         tradeControlNumber     |-> tradeControlNumber.value,
         tradePrice             |-> tradePrice.value,
         tradeSize              |-> tradeSize.value,
         saleConditionModifier  |-> saleConditionModifier.value ], saleConditionModifier.rest)

ZeroTradeReportMessage ==
    [ marketCenterIdentifier |-> [i \in 1 .. 1 |-> 0],
      issueSymbol            |-> [i \in 1 .. 8 |-> 0],
      securityClass          |-> [i \in 1 .. 1 |-> 0],
      tradeControlNumber     |-> [i \in 1 .. 10 |-> 0],
      tradePrice             |-> [i \in 1 .. 4 |-> 0],
      tradeSize              |-> [i \in 1 .. 4 |-> 0],
      saleConditionModifier  |-> ZeroSaleConditionModifier ]

(* Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessage ==
    { ZeroTradeReportMessage }
        \cup { [ZeroTradeReportMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleConditionModifier = one] : one \in CheckedSaleConditionModifier }

(***************************************************************************)
(* Sale Condition Modifier: 4 bytes                                        *)
(***************************************************************************)

SaleConditionModifier2 ==
    [ settlementType          : Sample(1),
      tradeThroughExemption   : Sample(1),
      extendedHoursOrSoldCode : Sample(1),
      specialSaleCondition    : Sample(1) ]

EncodeSaleConditionModifier2(message) ==
    message.settlementType
        \o message.tradeThroughExemption
        \o message.extendedHoursOrSoldCode
        \o message.specialSaleCondition

DecodeSaleConditionModifier2(bytes) ==
    LET settlementType == ReadBytes(bytes, 1) IN IF ~settlementType.ok THEN Fail ELSE
    LET tradeThroughExemption == ReadBytes(settlementType.rest, 1) IN IF ~tradeThroughExemption.ok THEN Fail ELSE
    LET extendedHoursOrSoldCode == ReadBytes(tradeThroughExemption.rest, 1) IN IF ~extendedHoursOrSoldCode.ok THEN Fail ELSE
    LET specialSaleCondition == ReadBytes(extendedHoursOrSoldCode.rest, 1) IN IF ~specialSaleCondition.ok THEN Fail ELSE
    Ok([ settlementType          |-> settlementType.value,
         tradeThroughExemption   |-> tradeThroughExemption.value,
         extendedHoursOrSoldCode |-> extendedHoursOrSoldCode.value,
         specialSaleCondition    |-> specialSaleCondition.value ], specialSaleCondition.rest)

ZeroSaleConditionModifier2 ==
    [ settlementType          |-> [i \in 1 .. 1 |-> 0],
      tradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      extendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      specialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedSaleConditionModifier2 ==
    { ZeroSaleConditionModifier2 }
        \cup { [ZeroSaleConditionModifier2 EXCEPT !.settlementType = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier2 EXCEPT !.tradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier2 EXCEPT !.extendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier2 EXCEPT !.specialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Form Trade Report Message: 36 bytes                                *)
(***************************************************************************)

LongFormTradeReportMessage ==
    [ originatingMarketCenterIdentifier : Sample(1),
      issueSymbol                       : Sample(8),
      securityClass                     : Sample(1),
      tradeControlNumber                : Sample(10),
      tradePriceLong                    : Sample(8),
      tradeSize                         : Sample(4),
      saleConditionModifier             : SaleConditionModifier2 ]

EncodeLongFormTradeReportMessage(message) ==
    message.originatingMarketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.tradeControlNumber
        \o message.tradePriceLong
        \o message.tradeSize
        \o EncodeSaleConditionModifier2(message.saleConditionModifier)

DecodeLongFormTradeReportMessage(bytes) ==
    LET originatingMarketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~originatingMarketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(originatingMarketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET tradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~tradeControlNumber.ok THEN Fail ELSE
    LET tradePriceLong == ReadBytes(tradeControlNumber.rest, 8) IN IF ~tradePriceLong.ok THEN Fail ELSE
    LET tradeSize == ReadBytes(tradePriceLong.rest, 4) IN IF ~tradeSize.ok THEN Fail ELSE
    LET saleConditionModifier == DecodeSaleConditionModifier2(tradeSize.rest) IN IF ~saleConditionModifier.ok THEN Fail ELSE
    Ok([ originatingMarketCenterIdentifier |-> originatingMarketCenterIdentifier.value,
         issueSymbol                       |-> issueSymbol.value,
         securityClass                     |-> securityClass.value,
         tradeControlNumber                |-> tradeControlNumber.value,
         tradePriceLong                    |-> tradePriceLong.value,
         tradeSize                         |-> tradeSize.value,
         saleConditionModifier             |-> saleConditionModifier.value ], saleConditionModifier.rest)

ZeroLongFormTradeReportMessage ==
    [ originatingMarketCenterIdentifier |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                       |-> [i \in 1 .. 8 |-> 0],
      securityClass                     |-> [i \in 1 .. 1 |-> 0],
      tradeControlNumber                |-> [i \in 1 .. 10 |-> 0],
      tradePriceLong                    |-> [i \in 1 .. 8 |-> 0],
      tradeSize                         |-> [i \in 1 .. 4 |-> 0],
      saleConditionModifier             |-> ZeroSaleConditionModifier2 ]

(* Long Form Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedLongFormTradeReportMessage ==
    { ZeroLongFormTradeReportMessage }
        \cup { [ZeroLongFormTradeReportMessage EXCEPT !.originatingMarketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroLongFormTradeReportMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroLongFormTradeReportMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroLongFormTradeReportMessage EXCEPT !.tradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroLongFormTradeReportMessage EXCEPT !.tradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroLongFormTradeReportMessage EXCEPT !.tradeSize = one] : one \in Sample(4) }
        \cup { [ZeroLongFormTradeReportMessage EXCEPT !.saleConditionModifier = one] : one \in CheckedSaleConditionModifier2 }

(***************************************************************************)
(* Sale Condition Modifier: 4 bytes                                        *)
(***************************************************************************)

SaleConditionModifier3 ==
    [ settlementType          : Sample(1),
      tradeThroughExemption   : Sample(1),
      extendedHoursOrSoldCode : Sample(1),
      specialSaleCondition    : Sample(1) ]

EncodeSaleConditionModifier3(message) ==
    message.settlementType
        \o message.tradeThroughExemption
        \o message.extendedHoursOrSoldCode
        \o message.specialSaleCondition

DecodeSaleConditionModifier3(bytes) ==
    LET settlementType == ReadBytes(bytes, 1) IN IF ~settlementType.ok THEN Fail ELSE
    LET tradeThroughExemption == ReadBytes(settlementType.rest, 1) IN IF ~tradeThroughExemption.ok THEN Fail ELSE
    LET extendedHoursOrSoldCode == ReadBytes(tradeThroughExemption.rest, 1) IN IF ~extendedHoursOrSoldCode.ok THEN Fail ELSE
    LET specialSaleCondition == ReadBytes(extendedHoursOrSoldCode.rest, 1) IN IF ~specialSaleCondition.ok THEN Fail ELSE
    Ok([ settlementType          |-> settlementType.value,
         tradeThroughExemption   |-> tradeThroughExemption.value,
         extendedHoursOrSoldCode |-> extendedHoursOrSoldCode.value,
         specialSaleCondition    |-> specialSaleCondition.value ], specialSaleCondition.rest)

ZeroSaleConditionModifier3 ==
    [ settlementType          |-> [i \in 1 .. 1 |-> 0],
      tradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      extendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      specialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedSaleConditionModifier3 ==
    { ZeroSaleConditionModifier3 }
        \cup { [ZeroSaleConditionModifier3 EXCEPT !.settlementType = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier3 EXCEPT !.tradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier3 EXCEPT !.extendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroSaleConditionModifier3 EXCEPT !.specialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Next Shares Trade Report Message: 36 bytes                              *)
(***************************************************************************)

NextSharesTradeReportMessage ==
    [ marketCenterIdentifier   : Sample(1),
      nextSharesSymbol         : Sample(8),
      securityClass            : Sample(1),
      tradeControlNumber       : Sample(10),
      proxyPrice               : Sample(4),
      tradeSize                : Sample(4),
      navPremiumDiscountAmount : Sample(4),
      saleConditionModifier    : SaleConditionModifier3 ]

EncodeNextSharesTradeReportMessage(message) ==
    message.marketCenterIdentifier
        \o message.nextSharesSymbol
        \o message.securityClass
        \o message.tradeControlNumber
        \o message.proxyPrice
        \o message.tradeSize
        \o message.navPremiumDiscountAmount
        \o EncodeSaleConditionModifier3(message.saleConditionModifier)

DecodeNextSharesTradeReportMessage(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET nextSharesSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~nextSharesSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(nextSharesSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET tradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~tradeControlNumber.ok THEN Fail ELSE
    LET proxyPrice == ReadBytes(tradeControlNumber.rest, 4) IN IF ~proxyPrice.ok THEN Fail ELSE
    LET tradeSize == ReadBytes(proxyPrice.rest, 4) IN IF ~tradeSize.ok THEN Fail ELSE
    LET navPremiumDiscountAmount == ReadBytes(tradeSize.rest, 4) IN IF ~navPremiumDiscountAmount.ok THEN Fail ELSE
    LET saleConditionModifier == DecodeSaleConditionModifier3(navPremiumDiscountAmount.rest) IN IF ~saleConditionModifier.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier   |-> marketCenterIdentifier.value,
         nextSharesSymbol         |-> nextSharesSymbol.value,
         securityClass            |-> securityClass.value,
         tradeControlNumber       |-> tradeControlNumber.value,
         proxyPrice               |-> proxyPrice.value,
         tradeSize                |-> tradeSize.value,
         navPremiumDiscountAmount |-> navPremiumDiscountAmount.value,
         saleConditionModifier    |-> saleConditionModifier.value ], saleConditionModifier.rest)

ZeroNextSharesTradeReportMessage ==
    [ marketCenterIdentifier   |-> [i \in 1 .. 1 |-> 0],
      nextSharesSymbol         |-> [i \in 1 .. 8 |-> 0],
      securityClass            |-> [i \in 1 .. 1 |-> 0],
      tradeControlNumber       |-> [i \in 1 .. 10 |-> 0],
      proxyPrice               |-> [i \in 1 .. 4 |-> 0],
      tradeSize                |-> [i \in 1 .. 4 |-> 0],
      navPremiumDiscountAmount |-> [i \in 1 .. 4 |-> 0],
      saleConditionModifier    |-> ZeroSaleConditionModifier3 ]

(* Next Shares Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedNextSharesTradeReportMessage ==
    { ZeroNextSharesTradeReportMessage }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.nextSharesSymbol = one] : one \in Sample(8) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.tradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.proxyPrice = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.tradeSize = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.navPremiumDiscountAmount = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.saleConditionModifier = one] : one \in CheckedSaleConditionModifier3 }

(***************************************************************************)
(* Original Sale Condition Modifier: 4 bytes                               *)
(***************************************************************************)

OriginalSaleConditionModifier ==
    [ originalSettlementType          : Sample(1),
      originalTradeThroughExemption   : Sample(1),
      originalExtendedHoursOrSoldCode : Sample(1),
      originalSpecialSaleCondition    : Sample(1) ]

EncodeOriginalSaleConditionModifier(message) ==
    message.originalSettlementType
        \o message.originalTradeThroughExemption
        \o message.originalExtendedHoursOrSoldCode
        \o message.originalSpecialSaleCondition

DecodeOriginalSaleConditionModifier(bytes) ==
    LET originalSettlementType == ReadBytes(bytes, 1) IN IF ~originalSettlementType.ok THEN Fail ELSE
    LET originalTradeThroughExemption == ReadBytes(originalSettlementType.rest, 1) IN IF ~originalTradeThroughExemption.ok THEN Fail ELSE
    LET originalExtendedHoursOrSoldCode == ReadBytes(originalTradeThroughExemption.rest, 1) IN IF ~originalExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET originalSpecialSaleCondition == ReadBytes(originalExtendedHoursOrSoldCode.rest, 1) IN IF ~originalSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ originalSettlementType          |-> originalSettlementType.value,
         originalTradeThroughExemption   |-> originalTradeThroughExemption.value,
         originalExtendedHoursOrSoldCode |-> originalExtendedHoursOrSoldCode.value,
         originalSpecialSaleCondition    |-> originalSpecialSaleCondition.value ], originalSpecialSaleCondition.rest)

ZeroOriginalSaleConditionModifier ==
    [ originalSettlementType          |-> [i \in 1 .. 1 |-> 0],
      originalTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      originalExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      originalSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Original Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedOriginalSaleConditionModifier ==
    { ZeroOriginalSaleConditionModifier }
        \cup { [ZeroOriginalSaleConditionModifier EXCEPT !.originalSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier EXCEPT !.originalTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier EXCEPT !.originalExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier EXCEPT !.originalSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Cancel Error Message: 32 bytes                                    *)
(***************************************************************************)

TradeCancelErrorMessage ==
    [ marketCenterIdentifier        : Sample(1),
      issueSymbol                   : Sample(8),
      securityClass                 : Sample(1),
      originalTradeControlNumber    : Sample(10),
      originalTradePrice            : Sample(4),
      originalTradeSize             : Sample(4),
      originalSaleConditionModifier : OriginalSaleConditionModifier ]

EncodeTradeCancelErrorMessage(message) ==
    message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePrice
        \o message.originalTradeSize
        \o EncodeOriginalSaleConditionModifier(message.originalSaleConditionModifier)

DecodeTradeCancelErrorMessage(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeControlNumber.rest, 4) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == DecodeOriginalSaleConditionModifier(originalTradeSize.rest) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier        |-> marketCenterIdentifier.value,
         issueSymbol                   |-> issueSymbol.value,
         securityClass                 |-> securityClass.value,
         originalTradeControlNumber    |-> originalTradeControlNumber.value,
         originalTradePrice            |-> originalTradePrice.value,
         originalTradeSize             |-> originalTradeSize.value,
         originalSaleConditionModifier |-> originalSaleConditionModifier.value ], originalSaleConditionModifier.rest)

ZeroTradeCancelErrorMessage ==
    [ marketCenterIdentifier        |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                   |-> [i \in 1 .. 8 |-> 0],
      securityClass                 |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber    |-> [i \in 1 .. 10 |-> 0],
      originalTradePrice            |-> [i \in 1 .. 4 |-> 0],
      originalTradeSize             |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier |-> ZeroOriginalSaleConditionModifier ]

(* Trade Cancel Error Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelErrorMessage ==
    { ZeroTradeCancelErrorMessage }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalSaleConditionModifier = one] : one \in CheckedOriginalSaleConditionModifier }

(***************************************************************************)
(* Original Sale Condition Modifier: 4 bytes                               *)
(***************************************************************************)

OriginalSaleConditionModifier2 ==
    [ originalSettlementType          : Sample(1),
      originalTradeThroughExemption   : Sample(1),
      originalExtendedHoursOrSoldCode : Sample(1),
      originalSpecialSaleCondition    : Sample(1) ]

EncodeOriginalSaleConditionModifier2(message) ==
    message.originalSettlementType
        \o message.originalTradeThroughExemption
        \o message.originalExtendedHoursOrSoldCode
        \o message.originalSpecialSaleCondition

DecodeOriginalSaleConditionModifier2(bytes) ==
    LET originalSettlementType == ReadBytes(bytes, 1) IN IF ~originalSettlementType.ok THEN Fail ELSE
    LET originalTradeThroughExemption == ReadBytes(originalSettlementType.rest, 1) IN IF ~originalTradeThroughExemption.ok THEN Fail ELSE
    LET originalExtendedHoursOrSoldCode == ReadBytes(originalTradeThroughExemption.rest, 1) IN IF ~originalExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET originalSpecialSaleCondition == ReadBytes(originalExtendedHoursOrSoldCode.rest, 1) IN IF ~originalSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ originalSettlementType          |-> originalSettlementType.value,
         originalTradeThroughExemption   |-> originalTradeThroughExemption.value,
         originalExtendedHoursOrSoldCode |-> originalExtendedHoursOrSoldCode.value,
         originalSpecialSaleCondition    |-> originalSpecialSaleCondition.value ], originalSpecialSaleCondition.rest)

ZeroOriginalSaleConditionModifier2 ==
    [ originalSettlementType          |-> [i \in 1 .. 1 |-> 0],
      originalTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      originalExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      originalSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Original Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedOriginalSaleConditionModifier2 ==
    { ZeroOriginalSaleConditionModifier2 }
        \cup { [ZeroOriginalSaleConditionModifier2 EXCEPT !.originalSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier2 EXCEPT !.originalTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier2 EXCEPT !.originalExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier2 EXCEPT !.originalSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Form Trade Cancel Error Message: 36 bytes                          *)
(***************************************************************************)

LongFormTradeCancelErrorMessage ==
    [ originatingMarketCenterIdentifier : Sample(1),
      issueSymbol                       : Sample(8),
      securityClass                     : Sample(1),
      originalTradeControlNumber        : Sample(10),
      originalTradePriceLong            : Sample(8),
      originalTradeSize                 : Sample(4),
      originalSaleConditionModifier     : OriginalSaleConditionModifier2 ]

EncodeLongFormTradeCancelErrorMessage(message) ==
    message.originatingMarketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePriceLong
        \o message.originalTradeSize
        \o EncodeOriginalSaleConditionModifier2(message.originalSaleConditionModifier)

DecodeLongFormTradeCancelErrorMessage(bytes) ==
    LET originatingMarketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~originatingMarketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(originatingMarketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePriceLong == ReadBytes(originalTradeControlNumber.rest, 8) IN IF ~originalTradePriceLong.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalTradePriceLong.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == DecodeOriginalSaleConditionModifier2(originalTradeSize.rest) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    Ok([ originatingMarketCenterIdentifier |-> originatingMarketCenterIdentifier.value,
         issueSymbol                       |-> issueSymbol.value,
         securityClass                     |-> securityClass.value,
         originalTradeControlNumber        |-> originalTradeControlNumber.value,
         originalTradePriceLong            |-> originalTradePriceLong.value,
         originalTradeSize                 |-> originalTradeSize.value,
         originalSaleConditionModifier     |-> originalSaleConditionModifier.value ], originalSaleConditionModifier.rest)

ZeroLongFormTradeCancelErrorMessage ==
    [ originatingMarketCenterIdentifier |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                       |-> [i \in 1 .. 8 |-> 0],
      securityClass                     |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber        |-> [i \in 1 .. 10 |-> 0],
      originalTradePriceLong            |-> [i \in 1 .. 8 |-> 0],
      originalTradeSize                 |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier     |-> ZeroOriginalSaleConditionModifier2 ]

(* Long Form Trade Cancel Error Message at zero, then each field in turn at the values it is checked at *)
CheckedLongFormTradeCancelErrorMessage ==
    { ZeroLongFormTradeCancelErrorMessage }
        \cup { [ZeroLongFormTradeCancelErrorMessage EXCEPT !.originatingMarketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroLongFormTradeCancelErrorMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroLongFormTradeCancelErrorMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroLongFormTradeCancelErrorMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroLongFormTradeCancelErrorMessage EXCEPT !.originalTradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroLongFormTradeCancelErrorMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroLongFormTradeCancelErrorMessage EXCEPT !.originalSaleConditionModifier = one] : one \in CheckedOriginalSaleConditionModifier2 }

(***************************************************************************)
(* Original Sale Condition Modifier: 4 bytes                               *)
(***************************************************************************)

OriginalSaleConditionModifier3 ==
    [ originalSettlementType          : Sample(1),
      originalTradeThroughExemption   : Sample(1),
      originalExtendedHoursOrSoldCode : Sample(1),
      originalSpecialSaleCondition    : Sample(1) ]

EncodeOriginalSaleConditionModifier3(message) ==
    message.originalSettlementType
        \o message.originalTradeThroughExemption
        \o message.originalExtendedHoursOrSoldCode
        \o message.originalSpecialSaleCondition

DecodeOriginalSaleConditionModifier3(bytes) ==
    LET originalSettlementType == ReadBytes(bytes, 1) IN IF ~originalSettlementType.ok THEN Fail ELSE
    LET originalTradeThroughExemption == ReadBytes(originalSettlementType.rest, 1) IN IF ~originalTradeThroughExemption.ok THEN Fail ELSE
    LET originalExtendedHoursOrSoldCode == ReadBytes(originalTradeThroughExemption.rest, 1) IN IF ~originalExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET originalSpecialSaleCondition == ReadBytes(originalExtendedHoursOrSoldCode.rest, 1) IN IF ~originalSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ originalSettlementType          |-> originalSettlementType.value,
         originalTradeThroughExemption   |-> originalTradeThroughExemption.value,
         originalExtendedHoursOrSoldCode |-> originalExtendedHoursOrSoldCode.value,
         originalSpecialSaleCondition    |-> originalSpecialSaleCondition.value ], originalSpecialSaleCondition.rest)

ZeroOriginalSaleConditionModifier3 ==
    [ originalSettlementType          |-> [i \in 1 .. 1 |-> 0],
      originalTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      originalExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      originalSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Original Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedOriginalSaleConditionModifier3 ==
    { ZeroOriginalSaleConditionModifier3 }
        \cup { [ZeroOriginalSaleConditionModifier3 EXCEPT !.originalSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier3 EXCEPT !.originalTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier3 EXCEPT !.originalExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier3 EXCEPT !.originalSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Next Shares Trade Cancel Error Message: 36 bytes                        *)
(***************************************************************************)

NextSharesTradeCancelErrorMessage ==
    [ marketCenterIdentifier           : Sample(1),
      issueSymbol                      : Sample(8),
      securityClass                    : Sample(1),
      originalTradeControlNumber       : Sample(10),
      originalTradePrice               : Sample(4),
      originalNavPremiumDiscountAmount : Sample(4),
      originalTradeSize                : Sample(4),
      originalSaleConditionModifier    : OriginalSaleConditionModifier3 ]

EncodeNextSharesTradeCancelErrorMessage(message) ==
    message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePrice
        \o message.originalNavPremiumDiscountAmount
        \o message.originalTradeSize
        \o EncodeOriginalSaleConditionModifier3(message.originalSaleConditionModifier)

DecodeNextSharesTradeCancelErrorMessage(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeControlNumber.rest, 4) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalNavPremiumDiscountAmount == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalNavPremiumDiscountAmount.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalNavPremiumDiscountAmount.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == DecodeOriginalSaleConditionModifier3(originalTradeSize.rest) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier           |-> marketCenterIdentifier.value,
         issueSymbol                      |-> issueSymbol.value,
         securityClass                    |-> securityClass.value,
         originalTradeControlNumber       |-> originalTradeControlNumber.value,
         originalTradePrice               |-> originalTradePrice.value,
         originalNavPremiumDiscountAmount |-> originalNavPremiumDiscountAmount.value,
         originalTradeSize                |-> originalTradeSize.value,
         originalSaleConditionModifier    |-> originalSaleConditionModifier.value ], originalSaleConditionModifier.rest)

ZeroNextSharesTradeCancelErrorMessage ==
    [ marketCenterIdentifier           |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                      |-> [i \in 1 .. 8 |-> 0],
      securityClass                    |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber       |-> [i \in 1 .. 10 |-> 0],
      originalTradePrice               |-> [i \in 1 .. 4 |-> 0],
      originalNavPremiumDiscountAmount |-> [i \in 1 .. 4 |-> 0],
      originalTradeSize                |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier    |-> ZeroOriginalSaleConditionModifier3 ]

(* Next Shares Trade Cancel Error Message at zero, then each field in turn at the values it is checked at *)
CheckedNextSharesTradeCancelErrorMessage ==
    { ZeroNextSharesTradeCancelErrorMessage }
        \cup { [ZeroNextSharesTradeCancelErrorMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeCancelErrorMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroNextSharesTradeCancelErrorMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeCancelErrorMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroNextSharesTradeCancelErrorMessage EXCEPT !.originalTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCancelErrorMessage EXCEPT !.originalNavPremiumDiscountAmount = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCancelErrorMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCancelErrorMessage EXCEPT !.originalSaleConditionModifier = one] : one \in CheckedOriginalSaleConditionModifier3 }

(***************************************************************************)
(* Original Sale Condition Modifier: 4 bytes                               *)
(***************************************************************************)

OriginalSaleConditionModifier4 ==
    [ originalSettlementType          : Sample(1),
      originalTradeThroughExemption   : Sample(1),
      originalExtendedHoursOrSoldCode : Sample(1),
      originalSpecialSaleCondition    : Sample(1) ]

EncodeOriginalSaleConditionModifier4(message) ==
    message.originalSettlementType
        \o message.originalTradeThroughExemption
        \o message.originalExtendedHoursOrSoldCode
        \o message.originalSpecialSaleCondition

DecodeOriginalSaleConditionModifier4(bytes) ==
    LET originalSettlementType == ReadBytes(bytes, 1) IN IF ~originalSettlementType.ok THEN Fail ELSE
    LET originalTradeThroughExemption == ReadBytes(originalSettlementType.rest, 1) IN IF ~originalTradeThroughExemption.ok THEN Fail ELSE
    LET originalExtendedHoursOrSoldCode == ReadBytes(originalTradeThroughExemption.rest, 1) IN IF ~originalExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET originalSpecialSaleCondition == ReadBytes(originalExtendedHoursOrSoldCode.rest, 1) IN IF ~originalSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ originalSettlementType          |-> originalSettlementType.value,
         originalTradeThroughExemption   |-> originalTradeThroughExemption.value,
         originalExtendedHoursOrSoldCode |-> originalExtendedHoursOrSoldCode.value,
         originalSpecialSaleCondition    |-> originalSpecialSaleCondition.value ], originalSpecialSaleCondition.rest)

ZeroOriginalSaleConditionModifier4 ==
    [ originalSettlementType          |-> [i \in 1 .. 1 |-> 0],
      originalTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      originalExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      originalSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Original Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedOriginalSaleConditionModifier4 ==
    { ZeroOriginalSaleConditionModifier4 }
        \cup { [ZeroOriginalSaleConditionModifier4 EXCEPT !.originalSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier4 EXCEPT !.originalTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier4 EXCEPT !.originalExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier4 EXCEPT !.originalSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Corrected Sale Condition Modifier: 4 bytes                              *)
(***************************************************************************)

CorrectedSaleConditionModifier ==
    [ correctedSettlementType          : Sample(1),
      correctedTradeThroughExemption   : Sample(1),
      correctedExtendedHoursOrSoldCode : Sample(1),
      correctedSpecialSaleCondition    : Sample(1) ]

EncodeCorrectedSaleConditionModifier(message) ==
    message.correctedSettlementType
        \o message.correctedTradeThroughExemption
        \o message.correctedExtendedHoursOrSoldCode
        \o message.correctedSpecialSaleCondition

DecodeCorrectedSaleConditionModifier(bytes) ==
    LET correctedSettlementType == ReadBytes(bytes, 1) IN IF ~correctedSettlementType.ok THEN Fail ELSE
    LET correctedTradeThroughExemption == ReadBytes(correctedSettlementType.rest, 1) IN IF ~correctedTradeThroughExemption.ok THEN Fail ELSE
    LET correctedExtendedHoursOrSoldCode == ReadBytes(correctedTradeThroughExemption.rest, 1) IN IF ~correctedExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET correctedSpecialSaleCondition == ReadBytes(correctedExtendedHoursOrSoldCode.rest, 1) IN IF ~correctedSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ correctedSettlementType          |-> correctedSettlementType.value,
         correctedTradeThroughExemption   |-> correctedTradeThroughExemption.value,
         correctedExtendedHoursOrSoldCode |-> correctedExtendedHoursOrSoldCode.value,
         correctedSpecialSaleCondition    |-> correctedSpecialSaleCondition.value ], correctedSpecialSaleCondition.rest)

ZeroCorrectedSaleConditionModifier ==
    [ correctedSettlementType          |-> [i \in 1 .. 1 |-> 0],
      correctedTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      correctedExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      correctedSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Corrected Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedCorrectedSaleConditionModifier ==
    { ZeroCorrectedSaleConditionModifier }
        \cup { [ZeroCorrectedSaleConditionModifier EXCEPT !.correctedSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier EXCEPT !.correctedTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier EXCEPT !.correctedExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier EXCEPT !.correctedSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Correction Message: 54 bytes                                      *)
(***************************************************************************)

TradeCorrectionMessage ==
    [ marketCenterIdentifier         : Sample(1),
      issueSymbol                    : Sample(8),
      securityClass                  : Sample(1),
      originalTradeControlNumber     : Sample(10),
      originalTradePrice             : Sample(4),
      originalTradeSize              : Sample(4),
      originalSaleConditionModifier  : OriginalSaleConditionModifier4,
      correctedTradeControlNumber    : Sample(10),
      correctedTradePrice            : Sample(4),
      correctedTradeSize             : Sample(4),
      correctedSaleConditionModifier : CorrectedSaleConditionModifier ]

EncodeTradeCorrectionMessage(message) ==
    message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePrice
        \o message.originalTradeSize
        \o EncodeOriginalSaleConditionModifier4(message.originalSaleConditionModifier)
        \o message.correctedTradeControlNumber
        \o message.correctedTradePrice
        \o message.correctedTradeSize
        \o EncodeCorrectedSaleConditionModifier(message.correctedSaleConditionModifier)

DecodeTradeCorrectionMessage(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeControlNumber.rest, 4) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == DecodeOriginalSaleConditionModifier4(originalTradeSize.rest) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    LET correctedTradeControlNumber == ReadBytes(originalSaleConditionModifier.rest, 10) IN IF ~correctedTradeControlNumber.ok THEN Fail ELSE
    LET correctedTradePrice == ReadBytes(correctedTradeControlNumber.rest, 4) IN IF ~correctedTradePrice.ok THEN Fail ELSE
    LET correctedTradeSize == ReadBytes(correctedTradePrice.rest, 4) IN IF ~correctedTradeSize.ok THEN Fail ELSE
    LET correctedSaleConditionModifier == DecodeCorrectedSaleConditionModifier(correctedTradeSize.rest) IN IF ~correctedSaleConditionModifier.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier         |-> marketCenterIdentifier.value,
         issueSymbol                    |-> issueSymbol.value,
         securityClass                  |-> securityClass.value,
         originalTradeControlNumber     |-> originalTradeControlNumber.value,
         originalTradePrice             |-> originalTradePrice.value,
         originalTradeSize              |-> originalTradeSize.value,
         originalSaleConditionModifier  |-> originalSaleConditionModifier.value,
         correctedTradeControlNumber    |-> correctedTradeControlNumber.value,
         correctedTradePrice            |-> correctedTradePrice.value,
         correctedTradeSize             |-> correctedTradeSize.value,
         correctedSaleConditionModifier |-> correctedSaleConditionModifier.value ], correctedSaleConditionModifier.rest)

ZeroTradeCorrectionMessage ==
    [ marketCenterIdentifier         |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                    |-> [i \in 1 .. 8 |-> 0],
      securityClass                  |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber     |-> [i \in 1 .. 10 |-> 0],
      originalTradePrice             |-> [i \in 1 .. 4 |-> 0],
      originalTradeSize              |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier  |-> ZeroOriginalSaleConditionModifier4,
      correctedTradeControlNumber    |-> [i \in 1 .. 10 |-> 0],
      correctedTradePrice            |-> [i \in 1 .. 4 |-> 0],
      correctedTradeSize             |-> [i \in 1 .. 4 |-> 0],
      correctedSaleConditionModifier |-> ZeroCorrectedSaleConditionModifier ]

(* Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionMessage ==
    { ZeroTradeCorrectionMessage }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalSaleConditionModifier = one] : one \in CheckedOriginalSaleConditionModifier4 }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedSaleConditionModifier = one] : one \in CheckedCorrectedSaleConditionModifier }

(***************************************************************************)
(* Original Sale Condition Modifier: 4 bytes                               *)
(***************************************************************************)

OriginalSaleConditionModifier5 ==
    [ originalSettlementType          : Sample(1),
      originalTradeThroughExemption   : Sample(1),
      originalExtendedHoursOrSoldCode : Sample(1),
      originalSpecialSaleCondition    : Sample(1) ]

EncodeOriginalSaleConditionModifier5(message) ==
    message.originalSettlementType
        \o message.originalTradeThroughExemption
        \o message.originalExtendedHoursOrSoldCode
        \o message.originalSpecialSaleCondition

DecodeOriginalSaleConditionModifier5(bytes) ==
    LET originalSettlementType == ReadBytes(bytes, 1) IN IF ~originalSettlementType.ok THEN Fail ELSE
    LET originalTradeThroughExemption == ReadBytes(originalSettlementType.rest, 1) IN IF ~originalTradeThroughExemption.ok THEN Fail ELSE
    LET originalExtendedHoursOrSoldCode == ReadBytes(originalTradeThroughExemption.rest, 1) IN IF ~originalExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET originalSpecialSaleCondition == ReadBytes(originalExtendedHoursOrSoldCode.rest, 1) IN IF ~originalSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ originalSettlementType          |-> originalSettlementType.value,
         originalTradeThroughExemption   |-> originalTradeThroughExemption.value,
         originalExtendedHoursOrSoldCode |-> originalExtendedHoursOrSoldCode.value,
         originalSpecialSaleCondition    |-> originalSpecialSaleCondition.value ], originalSpecialSaleCondition.rest)

ZeroOriginalSaleConditionModifier5 ==
    [ originalSettlementType          |-> [i \in 1 .. 1 |-> 0],
      originalTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      originalExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      originalSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Original Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedOriginalSaleConditionModifier5 ==
    { ZeroOriginalSaleConditionModifier5 }
        \cup { [ZeroOriginalSaleConditionModifier5 EXCEPT !.originalSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier5 EXCEPT !.originalTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier5 EXCEPT !.originalExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier5 EXCEPT !.originalSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Corrected Sale Condition Modifier: 4 bytes                              *)
(***************************************************************************)

CorrectedSaleConditionModifier2 ==
    [ correctedSettlementType          : Sample(1),
      correctedTradeThroughExemption   : Sample(1),
      correctedExtendedHoursOrSoldCode : Sample(1),
      correctedSpecialSaleCondition    : Sample(1) ]

EncodeCorrectedSaleConditionModifier2(message) ==
    message.correctedSettlementType
        \o message.correctedTradeThroughExemption
        \o message.correctedExtendedHoursOrSoldCode
        \o message.correctedSpecialSaleCondition

DecodeCorrectedSaleConditionModifier2(bytes) ==
    LET correctedSettlementType == ReadBytes(bytes, 1) IN IF ~correctedSettlementType.ok THEN Fail ELSE
    LET correctedTradeThroughExemption == ReadBytes(correctedSettlementType.rest, 1) IN IF ~correctedTradeThroughExemption.ok THEN Fail ELSE
    LET correctedExtendedHoursOrSoldCode == ReadBytes(correctedTradeThroughExemption.rest, 1) IN IF ~correctedExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET correctedSpecialSaleCondition == ReadBytes(correctedExtendedHoursOrSoldCode.rest, 1) IN IF ~correctedSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ correctedSettlementType          |-> correctedSettlementType.value,
         correctedTradeThroughExemption   |-> correctedTradeThroughExemption.value,
         correctedExtendedHoursOrSoldCode |-> correctedExtendedHoursOrSoldCode.value,
         correctedSpecialSaleCondition    |-> correctedSpecialSaleCondition.value ], correctedSpecialSaleCondition.rest)

ZeroCorrectedSaleConditionModifier2 ==
    [ correctedSettlementType          |-> [i \in 1 .. 1 |-> 0],
      correctedTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      correctedExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      correctedSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Corrected Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedCorrectedSaleConditionModifier2 ==
    { ZeroCorrectedSaleConditionModifier2 }
        \cup { [ZeroCorrectedSaleConditionModifier2 EXCEPT !.correctedSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier2 EXCEPT !.correctedTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier2 EXCEPT !.correctedExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier2 EXCEPT !.correctedSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Form Trade Correction Message: 62 bytes                            *)
(***************************************************************************)

LongFormTradeCorrectionMessage ==
    [ originatingMarketCenterIdentifier : Sample(1),
      issueSymbol                       : Sample(8),
      securityClass                     : Sample(1),
      originalTradeControlNumber        : Sample(10),
      originalTradePriceLong            : Sample(8),
      originalTradeSize                 : Sample(4),
      originalSaleConditionModifier     : OriginalSaleConditionModifier5,
      correctedTradeControlNumber       : Sample(10),
      correctedTradePriceLong           : Sample(8),
      correctedTradeSize                : Sample(4),
      correctedSaleConditionModifier    : CorrectedSaleConditionModifier2 ]

EncodeLongFormTradeCorrectionMessage(message) ==
    message.originatingMarketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePriceLong
        \o message.originalTradeSize
        \o EncodeOriginalSaleConditionModifier5(message.originalSaleConditionModifier)
        \o message.correctedTradeControlNumber
        \o message.correctedTradePriceLong
        \o message.correctedTradeSize
        \o EncodeCorrectedSaleConditionModifier2(message.correctedSaleConditionModifier)

DecodeLongFormTradeCorrectionMessage(bytes) ==
    LET originatingMarketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~originatingMarketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(originatingMarketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePriceLong == ReadBytes(originalTradeControlNumber.rest, 8) IN IF ~originalTradePriceLong.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalTradePriceLong.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == DecodeOriginalSaleConditionModifier5(originalTradeSize.rest) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    LET correctedTradeControlNumber == ReadBytes(originalSaleConditionModifier.rest, 10) IN IF ~correctedTradeControlNumber.ok THEN Fail ELSE
    LET correctedTradePriceLong == ReadBytes(correctedTradeControlNumber.rest, 8) IN IF ~correctedTradePriceLong.ok THEN Fail ELSE
    LET correctedTradeSize == ReadBytes(correctedTradePriceLong.rest, 4) IN IF ~correctedTradeSize.ok THEN Fail ELSE
    LET correctedSaleConditionModifier == DecodeCorrectedSaleConditionModifier2(correctedTradeSize.rest) IN IF ~correctedSaleConditionModifier.ok THEN Fail ELSE
    Ok([ originatingMarketCenterIdentifier |-> originatingMarketCenterIdentifier.value,
         issueSymbol                       |-> issueSymbol.value,
         securityClass                     |-> securityClass.value,
         originalTradeControlNumber        |-> originalTradeControlNumber.value,
         originalTradePriceLong            |-> originalTradePriceLong.value,
         originalTradeSize                 |-> originalTradeSize.value,
         originalSaleConditionModifier     |-> originalSaleConditionModifier.value,
         correctedTradeControlNumber       |-> correctedTradeControlNumber.value,
         correctedTradePriceLong           |-> correctedTradePriceLong.value,
         correctedTradeSize                |-> correctedTradeSize.value,
         correctedSaleConditionModifier    |-> correctedSaleConditionModifier.value ], correctedSaleConditionModifier.rest)

ZeroLongFormTradeCorrectionMessage ==
    [ originatingMarketCenterIdentifier |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                       |-> [i \in 1 .. 8 |-> 0],
      securityClass                     |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber        |-> [i \in 1 .. 10 |-> 0],
      originalTradePriceLong            |-> [i \in 1 .. 8 |-> 0],
      originalTradeSize                 |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier     |-> ZeroOriginalSaleConditionModifier5,
      correctedTradeControlNumber       |-> [i \in 1 .. 10 |-> 0],
      correctedTradePriceLong           |-> [i \in 1 .. 8 |-> 0],
      correctedTradeSize                |-> [i \in 1 .. 4 |-> 0],
      correctedSaleConditionModifier    |-> ZeroCorrectedSaleConditionModifier2 ]

(* Long Form Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedLongFormTradeCorrectionMessage ==
    { ZeroLongFormTradeCorrectionMessage }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.originatingMarketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.originalTradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.originalSaleConditionModifier = one] : one \in CheckedOriginalSaleConditionModifier5 }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.correctedTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.correctedTradePriceLong = one] : one \in Sample(8) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.correctedTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroLongFormTradeCorrectionMessage EXCEPT !.correctedSaleConditionModifier = one] : one \in CheckedCorrectedSaleConditionModifier2 }

(***************************************************************************)
(* Original Sale Condition Modifier: 4 bytes                               *)
(***************************************************************************)

OriginalSaleConditionModifier6 ==
    [ originalSettlementType          : Sample(1),
      originalTradeThroughExemption   : Sample(1),
      originalExtendedHoursOrSoldCode : Sample(1),
      originalSpecialSaleCondition    : Sample(1) ]

EncodeOriginalSaleConditionModifier6(message) ==
    message.originalSettlementType
        \o message.originalTradeThroughExemption
        \o message.originalExtendedHoursOrSoldCode
        \o message.originalSpecialSaleCondition

DecodeOriginalSaleConditionModifier6(bytes) ==
    LET originalSettlementType == ReadBytes(bytes, 1) IN IF ~originalSettlementType.ok THEN Fail ELSE
    LET originalTradeThroughExemption == ReadBytes(originalSettlementType.rest, 1) IN IF ~originalTradeThroughExemption.ok THEN Fail ELSE
    LET originalExtendedHoursOrSoldCode == ReadBytes(originalTradeThroughExemption.rest, 1) IN IF ~originalExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET originalSpecialSaleCondition == ReadBytes(originalExtendedHoursOrSoldCode.rest, 1) IN IF ~originalSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ originalSettlementType          |-> originalSettlementType.value,
         originalTradeThroughExemption   |-> originalTradeThroughExemption.value,
         originalExtendedHoursOrSoldCode |-> originalExtendedHoursOrSoldCode.value,
         originalSpecialSaleCondition    |-> originalSpecialSaleCondition.value ], originalSpecialSaleCondition.rest)

ZeroOriginalSaleConditionModifier6 ==
    [ originalSettlementType          |-> [i \in 1 .. 1 |-> 0],
      originalTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      originalExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      originalSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Original Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedOriginalSaleConditionModifier6 ==
    { ZeroOriginalSaleConditionModifier6 }
        \cup { [ZeroOriginalSaleConditionModifier6 EXCEPT !.originalSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier6 EXCEPT !.originalTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier6 EXCEPT !.originalExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroOriginalSaleConditionModifier6 EXCEPT !.originalSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Corrected Sale Condition Modifier: 4 bytes                              *)
(***************************************************************************)

CorrectedSaleConditionModifier3 ==
    [ correctedSettlementType          : Sample(1),
      correctedTradeThroughExemption   : Sample(1),
      correctedExtendedHoursOrSoldCode : Sample(1),
      correctedSpecialSaleCondition    : Sample(1) ]

EncodeCorrectedSaleConditionModifier3(message) ==
    message.correctedSettlementType
        \o message.correctedTradeThroughExemption
        \o message.correctedExtendedHoursOrSoldCode
        \o message.correctedSpecialSaleCondition

DecodeCorrectedSaleConditionModifier3(bytes) ==
    LET correctedSettlementType == ReadBytes(bytes, 1) IN IF ~correctedSettlementType.ok THEN Fail ELSE
    LET correctedTradeThroughExemption == ReadBytes(correctedSettlementType.rest, 1) IN IF ~correctedTradeThroughExemption.ok THEN Fail ELSE
    LET correctedExtendedHoursOrSoldCode == ReadBytes(correctedTradeThroughExemption.rest, 1) IN IF ~correctedExtendedHoursOrSoldCode.ok THEN Fail ELSE
    LET correctedSpecialSaleCondition == ReadBytes(correctedExtendedHoursOrSoldCode.rest, 1) IN IF ~correctedSpecialSaleCondition.ok THEN Fail ELSE
    Ok([ correctedSettlementType          |-> correctedSettlementType.value,
         correctedTradeThroughExemption   |-> correctedTradeThroughExemption.value,
         correctedExtendedHoursOrSoldCode |-> correctedExtendedHoursOrSoldCode.value,
         correctedSpecialSaleCondition    |-> correctedSpecialSaleCondition.value ], correctedSpecialSaleCondition.rest)

ZeroCorrectedSaleConditionModifier3 ==
    [ correctedSettlementType          |-> [i \in 1 .. 1 |-> 0],
      correctedTradeThroughExemption   |-> [i \in 1 .. 1 |-> 0],
      correctedExtendedHoursOrSoldCode |-> [i \in 1 .. 1 |-> 0],
      correctedSpecialSaleCondition    |-> [i \in 1 .. 1 |-> 0] ]

(* Corrected Sale Condition Modifier at zero, then each field in turn at the values it is checked at *)
CheckedCorrectedSaleConditionModifier3 ==
    { ZeroCorrectedSaleConditionModifier3 }
        \cup { [ZeroCorrectedSaleConditionModifier3 EXCEPT !.correctedSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier3 EXCEPT !.correctedTradeThroughExemption = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier3 EXCEPT !.correctedExtendedHoursOrSoldCode = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedSaleConditionModifier3 EXCEPT !.correctedSpecialSaleCondition = one] : one \in Sample(1) }

(***************************************************************************)
(* Next Shares Trade Correction Message: 62 bytes                          *)
(***************************************************************************)

NextSharesTradeCorrectionMessage ==
    [ marketCenterIdentifier            : Sample(1),
      issueSymbol                       : Sample(8),
      securityClass                     : Sample(1),
      originalTradeControlNumber        : Sample(10),
      originalTradePrice                : Sample(4),
      originalNavPremiumDiscountAmount  : Sample(4),
      originalTradeSize                 : Sample(4),
      originalSaleConditionModifier     : OriginalSaleConditionModifier6,
      correctedTradeControlNumber       : Sample(10),
      correctedTradePrice               : Sample(4),
      correctedNavPremiumDiscountAmount : Sample(4),
      correctedTradeSize                : Sample(4),
      correctedSaleConditionModifier    : CorrectedSaleConditionModifier3 ]

EncodeNextSharesTradeCorrectionMessage(message) ==
    message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePrice
        \o message.originalNavPremiumDiscountAmount
        \o message.originalTradeSize
        \o EncodeOriginalSaleConditionModifier6(message.originalSaleConditionModifier)
        \o message.correctedTradeControlNumber
        \o message.correctedTradePrice
        \o message.correctedNavPremiumDiscountAmount
        \o message.correctedTradeSize
        \o EncodeCorrectedSaleConditionModifier3(message.correctedSaleConditionModifier)

DecodeNextSharesTradeCorrectionMessage(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeControlNumber.rest, 4) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalNavPremiumDiscountAmount == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalNavPremiumDiscountAmount.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalNavPremiumDiscountAmount.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == DecodeOriginalSaleConditionModifier6(originalTradeSize.rest) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    LET correctedTradeControlNumber == ReadBytes(originalSaleConditionModifier.rest, 10) IN IF ~correctedTradeControlNumber.ok THEN Fail ELSE
    LET correctedTradePrice == ReadBytes(correctedTradeControlNumber.rest, 4) IN IF ~correctedTradePrice.ok THEN Fail ELSE
    LET correctedNavPremiumDiscountAmount == ReadBytes(correctedTradePrice.rest, 4) IN IF ~correctedNavPremiumDiscountAmount.ok THEN Fail ELSE
    LET correctedTradeSize == ReadBytes(correctedNavPremiumDiscountAmount.rest, 4) IN IF ~correctedTradeSize.ok THEN Fail ELSE
    LET correctedSaleConditionModifier == DecodeCorrectedSaleConditionModifier3(correctedTradeSize.rest) IN IF ~correctedSaleConditionModifier.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier            |-> marketCenterIdentifier.value,
         issueSymbol                       |-> issueSymbol.value,
         securityClass                     |-> securityClass.value,
         originalTradeControlNumber        |-> originalTradeControlNumber.value,
         originalTradePrice                |-> originalTradePrice.value,
         originalNavPremiumDiscountAmount  |-> originalNavPremiumDiscountAmount.value,
         originalTradeSize                 |-> originalTradeSize.value,
         originalSaleConditionModifier     |-> originalSaleConditionModifier.value,
         correctedTradeControlNumber       |-> correctedTradeControlNumber.value,
         correctedTradePrice               |-> correctedTradePrice.value,
         correctedNavPremiumDiscountAmount |-> correctedNavPremiumDiscountAmount.value,
         correctedTradeSize                |-> correctedTradeSize.value,
         correctedSaleConditionModifier    |-> correctedSaleConditionModifier.value ], correctedSaleConditionModifier.rest)

ZeroNextSharesTradeCorrectionMessage ==
    [ marketCenterIdentifier            |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                       |-> [i \in 1 .. 8 |-> 0],
      securityClass                     |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber        |-> [i \in 1 .. 10 |-> 0],
      originalTradePrice                |-> [i \in 1 .. 4 |-> 0],
      originalNavPremiumDiscountAmount  |-> [i \in 1 .. 4 |-> 0],
      originalTradeSize                 |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier     |-> ZeroOriginalSaleConditionModifier6,
      correctedTradeControlNumber       |-> [i \in 1 .. 10 |-> 0],
      correctedTradePrice               |-> [i \in 1 .. 4 |-> 0],
      correctedNavPremiumDiscountAmount |-> [i \in 1 .. 4 |-> 0],
      correctedTradeSize                |-> [i \in 1 .. 4 |-> 0],
      correctedSaleConditionModifier    |-> ZeroCorrectedSaleConditionModifier3 ]

(* Next Shares Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedNextSharesTradeCorrectionMessage ==
    { ZeroNextSharesTradeCorrectionMessage }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.originalTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.originalNavPremiumDiscountAmount = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.originalSaleConditionModifier = one] : one \in CheckedOriginalSaleConditionModifier6 }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.correctedTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.correctedTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.correctedNavPremiumDiscountAmount = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.correctedTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeCorrectionMessage EXCEPT !.correctedSaleConditionModifier = one] : one \in CheckedCorrectedSaleConditionModifier3 }

(***************************************************************************)
(* Stock Trading Action Message: 14 bytes                                  *)
(***************************************************************************)

StockTradingActionMessage ==
    [ issueSymbol         : Sample(8),
      securityClass       : Sample(1),
      currentTradingState : Sample(1),
      reason              : Sample(4) ]

EncodeStockTradingActionMessage(message) ==
    message.issueSymbol
        \o message.securityClass
        \o message.currentTradingState
        \o message.reason

DecodeStockTradingActionMessage(bytes) ==
    LET issueSymbol == ReadBytes(bytes, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET currentTradingState == ReadBytes(securityClass.rest, 1) IN IF ~currentTradingState.ok THEN Fail ELSE
    LET reason == ReadBytes(currentTradingState.rest, 4) IN IF ~reason.ok THEN Fail ELSE
    Ok([ issueSymbol         |-> issueSymbol.value,
         securityClass       |-> securityClass.value,
         currentTradingState |-> currentTradingState.value,
         reason              |-> reason.value ], reason.rest)

ZeroStockTradingActionMessage ==
    [ issueSymbol         |-> [i \in 1 .. 8 |-> 0],
      securityClass       |-> [i \in 1 .. 1 |-> 0],
      currentTradingState |-> [i \in 1 .. 1 |-> 0],
      reason              |-> [i \in 1 .. 4 |-> 0] ]

(* Stock Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedStockTradingActionMessage ==
    { ZeroStockTradingActionMessage }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.currentTradingState = one] : one \in Sample(1) }
        \cup { [ZeroStockTradingActionMessage EXCEPT !.reason = one] : one \in Sample(4) }

(***************************************************************************)
(* Reg Sho Short Sale Price Test Restricted Indicator Message: 9 bytes     *)
(***************************************************************************)

RegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ stock        : Sample(8),
      regShoAction : Sample(1) ]

EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message) ==
    message.stock
        \o message.regShoAction

DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes) ==
    LET stock == ReadBytes(bytes, 8) IN IF ~stock.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(stock.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    Ok([ stock        |-> stock.value,
         regShoAction |-> regShoAction.value ], regShoAction.rest)

ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ stock        |-> [i \in 1 .. 8 |-> 0],
      regShoAction |-> [i \in 1 .. 1 |-> 0] ]

(* Reg Sho Short Sale Price Test Restricted Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    { ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Stock Directory Message: 40 bytes                                       *)
(***************************************************************************)

StockDirectoryMessage ==
    [ stock                       : Sample(8),
      marketCategory              : Sample(1),
      financialStatusIndicator    : Sample(1),
      roundLotSize                : Sample(4),
      roundLotsOnly               : Sample(1),
      issueClassification         : Sample(1),
      issueSubType                : Sample(2),
      authenticity                : Sample(1),
      shortSaleThresholdIndicator : Sample(1),
      ipoFlag                     : Sample(1),
      luldReferencePriceTier      : Sample(1),
      etpFlag                     : Sample(1),
      etpLeverageFactor           : Sample(4),
      inverseIndicator            : Sample(1),
      bloombergId                 : Sample(12) ]

EncodeStockDirectoryMessage(message) ==
    message.stock
        \o message.marketCategory
        \o message.financialStatusIndicator
        \o message.roundLotSize
        \o message.roundLotsOnly
        \o message.issueClassification
        \o message.issueSubType
        \o message.authenticity
        \o message.shortSaleThresholdIndicator
        \o message.ipoFlag
        \o message.luldReferencePriceTier
        \o message.etpFlag
        \o message.etpLeverageFactor
        \o message.inverseIndicator
        \o message.bloombergId

DecodeStockDirectoryMessage(bytes) ==
    LET stock == ReadBytes(bytes, 8) IN IF ~stock.ok THEN Fail ELSE
    LET marketCategory == ReadBytes(stock.rest, 1) IN IF ~marketCategory.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(marketCategory.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(financialStatusIndicator.rest, 4) IN IF ~roundLotSize.ok THEN Fail ELSE
    LET roundLotsOnly == ReadBytes(roundLotSize.rest, 1) IN IF ~roundLotsOnly.ok THEN Fail ELSE
    LET issueClassification == ReadBytes(roundLotsOnly.rest, 1) IN IF ~issueClassification.ok THEN Fail ELSE
    LET issueSubType == ReadBytes(issueClassification.rest, 2) IN IF ~issueSubType.ok THEN Fail ELSE
    LET authenticity == ReadBytes(issueSubType.rest, 1) IN IF ~authenticity.ok THEN Fail ELSE
    LET shortSaleThresholdIndicator == ReadBytes(authenticity.rest, 1) IN IF ~shortSaleThresholdIndicator.ok THEN Fail ELSE
    LET ipoFlag == ReadBytes(shortSaleThresholdIndicator.rest, 1) IN IF ~ipoFlag.ok THEN Fail ELSE
    LET luldReferencePriceTier == ReadBytes(ipoFlag.rest, 1) IN IF ~luldReferencePriceTier.ok THEN Fail ELSE
    LET etpFlag == ReadBytes(luldReferencePriceTier.rest, 1) IN IF ~etpFlag.ok THEN Fail ELSE
    LET etpLeverageFactor == ReadBytes(etpFlag.rest, 4) IN IF ~etpLeverageFactor.ok THEN Fail ELSE
    LET inverseIndicator == ReadBytes(etpLeverageFactor.rest, 1) IN IF ~inverseIndicator.ok THEN Fail ELSE
    LET bloombergId == ReadBytes(inverseIndicator.rest, 12) IN IF ~bloombergId.ok THEN Fail ELSE
    Ok([ stock                       |-> stock.value,
         marketCategory              |-> marketCategory.value,
         financialStatusIndicator    |-> financialStatusIndicator.value,
         roundLotSize                |-> roundLotSize.value,
         roundLotsOnly               |-> roundLotsOnly.value,
         issueClassification         |-> issueClassification.value,
         issueSubType                |-> issueSubType.value,
         authenticity                |-> authenticity.value,
         shortSaleThresholdIndicator |-> shortSaleThresholdIndicator.value,
         ipoFlag                     |-> ipoFlag.value,
         luldReferencePriceTier      |-> luldReferencePriceTier.value,
         etpFlag                     |-> etpFlag.value,
         etpLeverageFactor           |-> etpLeverageFactor.value,
         inverseIndicator            |-> inverseIndicator.value,
         bloombergId                 |-> bloombergId.value ], bloombergId.rest)

ZeroStockDirectoryMessage ==
    [ stock                       |-> [i \in 1 .. 8 |-> 0],
      marketCategory              |-> [i \in 1 .. 1 |-> 0],
      financialStatusIndicator    |-> [i \in 1 .. 1 |-> 0],
      roundLotSize                |-> [i \in 1 .. 4 |-> 0],
      roundLotsOnly               |-> [i \in 1 .. 1 |-> 0],
      issueClassification         |-> [i \in 1 .. 1 |-> 0],
      issueSubType                |-> [i \in 1 .. 2 |-> 0],
      authenticity                |-> [i \in 1 .. 1 |-> 0],
      shortSaleThresholdIndicator |-> [i \in 1 .. 1 |-> 0],
      ipoFlag                     |-> [i \in 1 .. 1 |-> 0],
      luldReferencePriceTier      |-> [i \in 1 .. 1 |-> 0],
      etpFlag                     |-> [i \in 1 .. 1 |-> 0],
      etpLeverageFactor           |-> [i \in 1 .. 4 |-> 0],
      inverseIndicator            |-> [i \in 1 .. 1 |-> 0],
      bloombergId                 |-> [i \in 1 .. 12 |-> 0] ]

(* Stock Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedStockDirectoryMessage ==
    { ZeroStockDirectoryMessage }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.marketCategory = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.roundLotSize = one] : one \in Sample(4) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.roundLotsOnly = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.issueClassification = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.issueSubType = one] : one \in Sample(2) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.authenticity = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.shortSaleThresholdIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.ipoFlag = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.luldReferencePriceTier = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.etpFlag = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.etpLeverageFactor = one] : one \in Sample(4) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.inverseIndicator = one] : one \in Sample(1) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.bloombergId = one] : one \in Sample(12) }

(***************************************************************************)
(* Adjusted Closing Price Message: 13 bytes                                *)
(***************************************************************************)

AdjustedClosingPriceMessage ==
    [ stock                : Sample(8),
      securityClass        : Sample(1),
      adjustedClosingPrice : Sample(4) ]

EncodeAdjustedClosingPriceMessage(message) ==
    message.stock
        \o message.securityClass
        \o message.adjustedClosingPrice

DecodeAdjustedClosingPriceMessage(bytes) ==
    LET stock == ReadBytes(bytes, 8) IN IF ~stock.ok THEN Fail ELSE
    LET securityClass == ReadBytes(stock.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET adjustedClosingPrice == ReadBytes(securityClass.rest, 4) IN IF ~adjustedClosingPrice.ok THEN Fail ELSE
    Ok([ stock                |-> stock.value,
         securityClass        |-> securityClass.value,
         adjustedClosingPrice |-> adjustedClosingPrice.value ], adjustedClosingPrice.rest)

ZeroAdjustedClosingPriceMessage ==
    [ stock                |-> [i \in 1 .. 8 |-> 0],
      securityClass        |-> [i \in 1 .. 1 |-> 0],
      adjustedClosingPrice |-> [i \in 1 .. 4 |-> 0] ]

(* Adjusted Closing Price Message at zero, then each field in turn at the values it is checked at *)
CheckedAdjustedClosingPriceMessage ==
    { ZeroAdjustedClosingPriceMessage }
        \cup { [ZeroAdjustedClosingPriceMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroAdjustedClosingPriceMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroAdjustedClosingPriceMessage EXCEPT !.adjustedClosingPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Long Form Adjusted Closing Price Message: 17 bytes                      *)
(***************************************************************************)

LongFormAdjustedClosingPriceMessage ==
    [ issueSymbol              : Sample(8),
      securityClass            : Sample(1),
      adjustedClosingPriceLong : Sample(8) ]

EncodeLongFormAdjustedClosingPriceMessage(message) ==
    message.issueSymbol
        \o message.securityClass
        \o message.adjustedClosingPriceLong

DecodeLongFormAdjustedClosingPriceMessage(bytes) ==
    LET issueSymbol == ReadBytes(bytes, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET adjustedClosingPriceLong == ReadBytes(securityClass.rest, 8) IN IF ~adjustedClosingPriceLong.ok THEN Fail ELSE
    Ok([ issueSymbol              |-> issueSymbol.value,
         securityClass            |-> securityClass.value,
         adjustedClosingPriceLong |-> adjustedClosingPriceLong.value ], adjustedClosingPriceLong.rest)

ZeroLongFormAdjustedClosingPriceMessage ==
    [ issueSymbol              |-> [i \in 1 .. 8 |-> 0],
      securityClass            |-> [i \in 1 .. 1 |-> 0],
      adjustedClosingPriceLong |-> [i \in 1 .. 8 |-> 0] ]

(* Long Form Adjusted Closing Price Message at zero, then each field in turn at the values it is checked at *)
CheckedLongFormAdjustedClosingPriceMessage ==
    { ZeroLongFormAdjustedClosingPriceMessage }
        \cup { [ZeroLongFormAdjustedClosingPriceMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroLongFormAdjustedClosingPriceMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroLongFormAdjustedClosingPriceMessage EXCEPT !.adjustedClosingPriceLong = one] : one \in Sample(8) }

(***************************************************************************)
(* Mwcb Decline Level Message: 24 bytes                                    *)
(***************************************************************************)

MwcbDeclineLevelMessage ==
    [ level1 : Sample(8),
      level2 : Sample(8),
      level3 : Sample(8) ]

EncodeMwcbDeclineLevelMessage(message) ==
    message.level1
        \o message.level2
        \o message.level3

DecodeMwcbDeclineLevelMessage(bytes) ==
    LET level1 == ReadBytes(bytes, 8) IN IF ~level1.ok THEN Fail ELSE
    LET level2 == ReadBytes(level1.rest, 8) IN IF ~level2.ok THEN Fail ELSE
    LET level3 == ReadBytes(level2.rest, 8) IN IF ~level3.ok THEN Fail ELSE
    Ok([ level1 |-> level1.value,
         level2 |-> level2.value,
         level3 |-> level3.value ], level3.rest)

ZeroMwcbDeclineLevelMessage ==
    [ level1 |-> [i \in 1 .. 8 |-> 0],
      level2 |-> [i \in 1 .. 8 |-> 0],
      level3 |-> [i \in 1 .. 8 |-> 0] ]

(* Mwcb Decline Level Message at zero, then each field in turn at the values it is checked at *)
CheckedMwcbDeclineLevelMessage ==
    { ZeroMwcbDeclineLevelMessage }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level1 = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level2 = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level3 = one] : one \in Sample(8) }

(***************************************************************************)
(* Mwcb Status Message: 1 bytes                                            *)
(***************************************************************************)

MwcbStatusMessage ==
    [ breachedLevel : Sample(1) ]

EncodeMwcbStatusMessage(message) ==
    message.breachedLevel

DecodeMwcbStatusMessage(bytes) ==
    LET breachedLevel == ReadBytes(bytes, 1) IN IF ~breachedLevel.ok THEN Fail ELSE
    Ok([ breachedLevel |-> breachedLevel.value ], breachedLevel.rest)

ZeroMwcbStatusMessage ==
    [ breachedLevel |-> [i \in 1 .. 1 |-> 0] ]

(* Mwcb Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMwcbStatusMessage ==
    { ZeroMwcbStatusMessage }
        \cup { [ZeroMwcbStatusMessage EXCEPT !.breachedLevel = one] : one \in Sample(1) }

(***************************************************************************)
(* Ipo Quoting Period Update Message: 17 bytes                             *)
(***************************************************************************)

IpoQuotingPeriodUpdateMessage ==
    [ stock                        : Sample(8),
      ipoQuotationReleaseTime      : Sample(4),
      ipoQuotationReleaseQualifier : Sample(1),
      ipoPrice                     : Sample(4) ]

EncodeIpoQuotingPeriodUpdateMessage(message) ==
    message.stock
        \o message.ipoQuotationReleaseTime
        \o message.ipoQuotationReleaseQualifier
        \o message.ipoPrice

DecodeIpoQuotingPeriodUpdateMessage(bytes) ==
    LET stock == ReadBytes(bytes, 8) IN IF ~stock.ok THEN Fail ELSE
    LET ipoQuotationReleaseTime == ReadBytes(stock.rest, 4) IN IF ~ipoQuotationReleaseTime.ok THEN Fail ELSE
    LET ipoQuotationReleaseQualifier == ReadBytes(ipoQuotationReleaseTime.rest, 1) IN IF ~ipoQuotationReleaseQualifier.ok THEN Fail ELSE
    LET ipoPrice == ReadBytes(ipoQuotationReleaseQualifier.rest, 4) IN IF ~ipoPrice.ok THEN Fail ELSE
    Ok([ stock                        |-> stock.value,
         ipoQuotationReleaseTime      |-> ipoQuotationReleaseTime.value,
         ipoQuotationReleaseQualifier |-> ipoQuotationReleaseQualifier.value,
         ipoPrice                     |-> ipoPrice.value ], ipoPrice.rest)

ZeroIpoQuotingPeriodUpdateMessage ==
    [ stock                        |-> [i \in 1 .. 8 |-> 0],
      ipoQuotationReleaseTime      |-> [i \in 1 .. 4 |-> 0],
      ipoQuotationReleaseQualifier |-> [i \in 1 .. 1 |-> 0],
      ipoPrice                     |-> [i \in 1 .. 4 |-> 0] ]

(* Ipo Quoting Period Update Message at zero, then each field in turn at the values it is checked at *)
CheckedIpoQuotingPeriodUpdateMessage ==
    { ZeroIpoQuotingPeriodUpdateMessage }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.ipoQuotationReleaseTime = one] : one \in Sample(4) }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.ipoQuotationReleaseQualifier = one] : one \in Sample(1) }
        \cup { [ZeroIpoQuotingPeriodUpdateMessage EXCEPT !.ipoPrice = one] : one \in Sample(4) }

(***************************************************************************)
(* Operational Halt Message: 10 bytes                                      *)
(***************************************************************************)

OperationalHaltMessage ==
    [ stock                 : Sample(8),
      marketCode            : Sample(1),
      operationalHaltAction : Sample(1) ]

EncodeOperationalHaltMessage(message) ==
    message.stock
        \o message.marketCode
        \o message.operationalHaltAction

DecodeOperationalHaltMessage(bytes) ==
    LET stock == ReadBytes(bytes, 8) IN IF ~stock.ok THEN Fail ELSE
    LET marketCode == ReadBytes(stock.rest, 1) IN IF ~marketCode.ok THEN Fail ELSE
    LET operationalHaltAction == ReadBytes(marketCode.rest, 1) IN IF ~operationalHaltAction.ok THEN Fail ELSE
    Ok([ stock                 |-> stock.value,
         marketCode            |-> marketCode.value,
         operationalHaltAction |-> operationalHaltAction.value ], operationalHaltAction.rest)

ZeroOperationalHaltMessage ==
    [ stock                 |-> [i \in 1 .. 8 |-> 0],
      marketCode            |-> [i \in 1 .. 1 |-> 0],
      operationalHaltAction |-> [i \in 1 .. 1 |-> 0] ]

(* Operational Halt Message at zero, then each field in turn at the values it is checked at *)
CheckedOperationalHaltMessage ==
    { ZeroOperationalHaltMessage }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.marketCode = one] : one \in Sample(1) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.operationalHaltAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
TradeReportMessageCode == 84  \* "T"
LongFormTradeReportMessageCode == 116  \* "t"
NextSharesTradeReportMessageCode == 77  \* "M"
TradeCancelErrorMessageCode == 88  \* "X"
LongFormTradeCancelErrorMessageCode == 120  \* "x"
NextSharesTradeCancelErrorMessageCode == 79  \* "O"
TradeCorrectionMessageCode == 67  \* "C"
LongFormTradeCorrectionMessageCode == 99  \* "c"
NextSharesTradeCorrectionMessageCode == 90  \* "Z"
StockTradingActionMessageCode == 72  \* "H"
RegShoShortSalePriceTestRestrictedIndicatorMessageCode == 89  \* "Y"
StockDirectoryMessageCode == 82  \* "R"
AdjustedClosingPriceMessageCode == 71  \* "G"
LongFormAdjustedClosingPriceMessageCode == 103  \* "g"
MwcbDeclineLevelMessageCode == 86  \* "V"
MwcbStatusMessageCode == 87  \* "W"
IpoQuotingPeriodUpdateMessageCode == 75  \* "K"
OperationalHaltMessageCode == 104  \* "h"

Payload ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {TradeReportMessageCode}, body : TradeReportMessage ]
        \cup [ tag : {LongFormTradeReportMessageCode}, body : LongFormTradeReportMessage ]
        \cup [ tag : {NextSharesTradeReportMessageCode}, body : NextSharesTradeReportMessage ]
        \cup [ tag : {TradeCancelErrorMessageCode}, body : TradeCancelErrorMessage ]
        \cup [ tag : {LongFormTradeCancelErrorMessageCode}, body : LongFormTradeCancelErrorMessage ]
        \cup [ tag : {NextSharesTradeCancelErrorMessageCode}, body : NextSharesTradeCancelErrorMessage ]
        \cup [ tag : {TradeCorrectionMessageCode}, body : TradeCorrectionMessage ]
        \cup [ tag : {LongFormTradeCorrectionMessageCode}, body : LongFormTradeCorrectionMessage ]
        \cup [ tag : {NextSharesTradeCorrectionMessageCode}, body : NextSharesTradeCorrectionMessage ]
        \cup [ tag : {StockTradingActionMessageCode}, body : StockTradingActionMessage ]
        \cup [ tag : {RegShoShortSalePriceTestRestrictedIndicatorMessageCode}, body : RegShoShortSalePriceTestRestrictedIndicatorMessage ]
        \cup [ tag : {StockDirectoryMessageCode}, body : StockDirectoryMessage ]
        \cup [ tag : {AdjustedClosingPriceMessageCode}, body : AdjustedClosingPriceMessage ]
        \cup [ tag : {LongFormAdjustedClosingPriceMessageCode}, body : LongFormAdjustedClosingPriceMessage ]
        \cup [ tag : {MwcbDeclineLevelMessageCode}, body : MwcbDeclineLevelMessage ]
        \cup [ tag : {MwcbStatusMessageCode}, body : MwcbStatusMessage ]
        \cup [ tag : {IpoQuotingPeriodUpdateMessageCode}, body : IpoQuotingPeriodUpdateMessage ]
        \cup [ tag : {OperationalHaltMessageCode}, body : OperationalHaltMessage ]

EncodePayload(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = TradeReportMessageCode -> EncodeTradeReportMessage(message.body)
      [] message.tag = LongFormTradeReportMessageCode -> EncodeLongFormTradeReportMessage(message.body)
      [] message.tag = NextSharesTradeReportMessageCode -> EncodeNextSharesTradeReportMessage(message.body)
      [] message.tag = TradeCancelErrorMessageCode -> EncodeTradeCancelErrorMessage(message.body)
      [] message.tag = LongFormTradeCancelErrorMessageCode -> EncodeLongFormTradeCancelErrorMessage(message.body)
      [] message.tag = NextSharesTradeCancelErrorMessageCode -> EncodeNextSharesTradeCancelErrorMessage(message.body)
      [] message.tag = TradeCorrectionMessageCode -> EncodeTradeCorrectionMessage(message.body)
      [] message.tag = LongFormTradeCorrectionMessageCode -> EncodeLongFormTradeCorrectionMessage(message.body)
      [] message.tag = NextSharesTradeCorrectionMessageCode -> EncodeNextSharesTradeCorrectionMessage(message.body)
      [] message.tag = StockTradingActionMessageCode -> EncodeStockTradingActionMessage(message.body)
      [] message.tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message.body)
      [] message.tag = StockDirectoryMessageCode -> EncodeStockDirectoryMessage(message.body)
      [] message.tag = AdjustedClosingPriceMessageCode -> EncodeAdjustedClosingPriceMessage(message.body)
      [] message.tag = LongFormAdjustedClosingPriceMessageCode -> EncodeLongFormAdjustedClosingPriceMessage(message.body)
      [] message.tag = MwcbDeclineLevelMessageCode -> EncodeMwcbDeclineLevelMessage(message.body)
      [] message.tag = MwcbStatusMessageCode -> EncodeMwcbStatusMessage(message.body)
      [] message.tag = IpoQuotingPeriodUpdateMessageCode -> EncodeIpoQuotingPeriodUpdateMessage(message.body)
      [] message.tag = OperationalHaltMessageCode -> EncodeOperationalHaltMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = TradeReportMessageCode -> DecodeTradeReportMessage(bytes)
              [] tag = LongFormTradeReportMessageCode -> DecodeLongFormTradeReportMessage(bytes)
              [] tag = NextSharesTradeReportMessageCode -> DecodeNextSharesTradeReportMessage(bytes)
              [] tag = TradeCancelErrorMessageCode -> DecodeTradeCancelErrorMessage(bytes)
              [] tag = LongFormTradeCancelErrorMessageCode -> DecodeLongFormTradeCancelErrorMessage(bytes)
              [] tag = NextSharesTradeCancelErrorMessageCode -> DecodeNextSharesTradeCancelErrorMessage(bytes)
              [] tag = TradeCorrectionMessageCode -> DecodeTradeCorrectionMessage(bytes)
              [] tag = LongFormTradeCorrectionMessageCode -> DecodeLongFormTradeCorrectionMessage(bytes)
              [] tag = NextSharesTradeCorrectionMessageCode -> DecodeNextSharesTradeCorrectionMessage(bytes)
              [] tag = StockTradingActionMessageCode -> DecodeStockTradingActionMessage(bytes)
              [] tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes)
              [] tag = StockDirectoryMessageCode -> DecodeStockDirectoryMessage(bytes)
              [] tag = AdjustedClosingPriceMessageCode -> DecodeAdjustedClosingPriceMessage(bytes)
              [] tag = LongFormAdjustedClosingPriceMessageCode -> DecodeLongFormAdjustedClosingPriceMessage(bytes)
              [] tag = MwcbDeclineLevelMessageCode -> DecodeMwcbDeclineLevelMessage(bytes)
              [] tag = MwcbStatusMessageCode -> DecodeMwcbStatusMessage(bytes)
              [] tag = IpoQuotingPeriodUpdateMessageCode -> DecodeIpoQuotingPeriodUpdateMessage(bytes)
              [] tag = OperationalHaltMessageCode -> DecodeOperationalHaltMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> TradeReportMessageCode, body |-> one] : one \in CheckedTradeReportMessage }
        \cup { [tag |-> LongFormTradeReportMessageCode, body |-> one] : one \in CheckedLongFormTradeReportMessage }
        \cup { [tag |-> NextSharesTradeReportMessageCode, body |-> one] : one \in CheckedNextSharesTradeReportMessage }
        \cup { [tag |-> TradeCancelErrorMessageCode, body |-> one] : one \in CheckedTradeCancelErrorMessage }
        \cup { [tag |-> LongFormTradeCancelErrorMessageCode, body |-> one] : one \in CheckedLongFormTradeCancelErrorMessage }
        \cup { [tag |-> NextSharesTradeCancelErrorMessageCode, body |-> one] : one \in CheckedNextSharesTradeCancelErrorMessage }
        \cup { [tag |-> TradeCorrectionMessageCode, body |-> one] : one \in CheckedTradeCorrectionMessage }
        \cup { [tag |-> LongFormTradeCorrectionMessageCode, body |-> one] : one \in CheckedLongFormTradeCorrectionMessage }
        \cup { [tag |-> NextSharesTradeCorrectionMessageCode, body |-> one] : one \in CheckedNextSharesTradeCorrectionMessage }
        \cup { [tag |-> StockTradingActionMessageCode, body |-> one] : one \in CheckedStockTradingActionMessage }
        \cup { [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> one] : one \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [tag |-> StockDirectoryMessageCode, body |-> one] : one \in CheckedStockDirectoryMessage }
        \cup { [tag |-> AdjustedClosingPriceMessageCode, body |-> one] : one \in CheckedAdjustedClosingPriceMessage }
        \cup { [tag |-> LongFormAdjustedClosingPriceMessageCode, body |-> one] : one \in CheckedLongFormAdjustedClosingPriceMessage }
        \cup { [tag |-> MwcbDeclineLevelMessageCode, body |-> one] : one \in CheckedMwcbDeclineLevelMessage }
        \cup { [tag |-> MwcbStatusMessageCode, body |-> one] : one \in CheckedMwcbStatusMessage }
        \cup { [tag |-> IpoQuotingPeriodUpdateMessageCode, body |-> one] : one \in CheckedIpoQuotingPeriodUpdateMessage }
        \cup { [tag |-> OperationalHaltMessageCode, body |-> one] : one \in CheckedOperationalHaltMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      payload        : Payload ]

EncodeMessageBody(message) ==
    message.trackingNumber
        \o message.timestamp
        \o EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET messageType == ReadUIntBE(timestamp.rest, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         payload        |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      payload        |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeReportMessageCode, body |-> ZeroTradeReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LongFormTradeReportMessageCode, body |-> ZeroLongFormTradeReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NextSharesTradeReportMessageCode, body |-> ZeroNextSharesTradeReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCancelErrorMessageCode, body |-> ZeroTradeCancelErrorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LongFormTradeCancelErrorMessageCode, body |-> ZeroLongFormTradeCancelErrorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NextSharesTradeCancelErrorMessageCode, body |-> ZeroNextSharesTradeCancelErrorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCorrectionMessageCode, body |-> ZeroTradeCorrectionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LongFormTradeCorrectionMessageCode, body |-> ZeroLongFormTradeCorrectionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NextSharesTradeCorrectionMessageCode, body |-> ZeroNextSharesTradeCorrectionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StockTradingActionMessageCode, body |-> ZeroStockTradingActionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StockDirectoryMessageCode, body |-> ZeroStockDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AdjustedClosingPriceMessageCode, body |-> ZeroAdjustedClosingPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LongFormAdjustedClosingPriceMessageCode, body |-> ZeroLongFormAdjustedClosingPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MwcbDeclineLevelMessageCode, body |-> ZeroMwcbDeclineLevelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MwcbStatusMessageCode, body |-> ZeroMwcbStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> IpoQuotingPeriodUpdateMessageCode, body |-> ZeroIpoQuotingPeriodUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OperationalHaltMessageCode, body |-> ZeroOperationalHaltMessage]] }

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

(* Every System Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSystemEventMessage ==
    \A message \in CheckedSystemEventMessage :
        LET read == DecodeSystemEventMessage(EncodeSystemEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripSaleConditionModifier ==
    \A message \in CheckedSaleConditionModifier :
        LET read == DecodeSaleConditionModifier(EncodeSaleConditionModifier(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeReportMessage ==
    \A message \in CheckedTradeReportMessage :
        LET read == DecodeTradeReportMessage(EncodeTradeReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripSaleConditionModifier2 ==
    \A message \in CheckedSaleConditionModifier2 :
        LET read == DecodeSaleConditionModifier2(EncodeSaleConditionModifier2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Form Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongFormTradeReportMessage ==
    \A message \in CheckedLongFormTradeReportMessage :
        LET read == DecodeLongFormTradeReportMessage(EncodeLongFormTradeReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripSaleConditionModifier3 ==
    \A message \in CheckedSaleConditionModifier3 :
        LET read == DecodeSaleConditionModifier3(EncodeSaleConditionModifier3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Next Shares Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNextSharesTradeReportMessage ==
    \A message \in CheckedNextSharesTradeReportMessage :
        LET read == DecodeNextSharesTradeReportMessage(EncodeNextSharesTradeReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalSaleConditionModifier ==
    \A message \in CheckedOriginalSaleConditionModifier :
        LET read == DecodeOriginalSaleConditionModifier(EncodeOriginalSaleConditionModifier(message))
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

(* Every Original Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalSaleConditionModifier2 ==
    \A message \in CheckedOriginalSaleConditionModifier2 :
        LET read == DecodeOriginalSaleConditionModifier2(EncodeOriginalSaleConditionModifier2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Form Trade Cancel Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongFormTradeCancelErrorMessage ==
    \A message \in CheckedLongFormTradeCancelErrorMessage :
        LET read == DecodeLongFormTradeCancelErrorMessage(EncodeLongFormTradeCancelErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalSaleConditionModifier3 ==
    \A message \in CheckedOriginalSaleConditionModifier3 :
        LET read == DecodeOriginalSaleConditionModifier3(EncodeOriginalSaleConditionModifier3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Next Shares Trade Cancel Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNextSharesTradeCancelErrorMessage ==
    \A message \in CheckedNextSharesTradeCancelErrorMessage :
        LET read == DecodeNextSharesTradeCancelErrorMessage(EncodeNextSharesTradeCancelErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalSaleConditionModifier4 ==
    \A message \in CheckedOriginalSaleConditionModifier4 :
        LET read == DecodeOriginalSaleConditionModifier4(EncodeOriginalSaleConditionModifier4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Corrected Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripCorrectedSaleConditionModifier ==
    \A message \in CheckedCorrectedSaleConditionModifier :
        LET read == DecodeCorrectedSaleConditionModifier(EncodeCorrectedSaleConditionModifier(message))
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

(* Every Original Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalSaleConditionModifier5 ==
    \A message \in CheckedOriginalSaleConditionModifier5 :
        LET read == DecodeOriginalSaleConditionModifier5(EncodeOriginalSaleConditionModifier5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Corrected Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripCorrectedSaleConditionModifier2 ==
    \A message \in CheckedCorrectedSaleConditionModifier2 :
        LET read == DecodeCorrectedSaleConditionModifier2(EncodeCorrectedSaleConditionModifier2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Form Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongFormTradeCorrectionMessage ==
    \A message \in CheckedLongFormTradeCorrectionMessage :
        LET read == DecodeLongFormTradeCorrectionMessage(EncodeLongFormTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Original Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripOriginalSaleConditionModifier6 ==
    \A message \in CheckedOriginalSaleConditionModifier6 :
        LET read == DecodeOriginalSaleConditionModifier6(EncodeOriginalSaleConditionModifier6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Corrected Sale Condition Modifier decodes back to what was encoded, and leaves nothing over *)
RoundTripCorrectedSaleConditionModifier3 ==
    \A message \in CheckedCorrectedSaleConditionModifier3 :
        LET read == DecodeCorrectedSaleConditionModifier3(EncodeCorrectedSaleConditionModifier3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Next Shares Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNextSharesTradeCorrectionMessage ==
    \A message \in CheckedNextSharesTradeCorrectionMessage :
        LET read == DecodeNextSharesTradeCorrectionMessage(EncodeNextSharesTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Stock Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStockTradingActionMessage ==
    \A message \in CheckedStockTradingActionMessage :
        LET read == DecodeStockTradingActionMessage(EncodeStockTradingActionMessage(message))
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

(* Every Stock Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStockDirectoryMessage ==
    \A message \in CheckedStockDirectoryMessage :
        LET read == DecodeStockDirectoryMessage(EncodeStockDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Adjusted Closing Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAdjustedClosingPriceMessage ==
    \A message \in CheckedAdjustedClosingPriceMessage :
        LET read == DecodeAdjustedClosingPriceMessage(EncodeAdjustedClosingPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Form Adjusted Closing Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLongFormAdjustedClosingPriceMessage ==
    \A message \in CheckedLongFormAdjustedClosingPriceMessage :
        LET read == DecodeLongFormAdjustedClosingPriceMessage(EncodeLongFormAdjustedClosingPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mwcb Decline Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMwcbDeclineLevelMessage ==
    \A message \in CheckedMwcbDeclineLevelMessage :
        LET read == DecodeMwcbDeclineLevelMessage(EncodeMwcbDeclineLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mwcb Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMwcbStatusMessage ==
    \A message \in CheckedMwcbStatusMessage :
        LET read == DecodeMwcbStatusMessage(EncodeMwcbStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ipo Quoting Period Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIpoQuotingPeriodUpdateMessage ==
    \A message \in CheckedIpoQuotingPeriodUpdateMessage :
        LET read == DecodeIpoQuotingPeriodUpdateMessage(EncodeIpoQuotingPeriodUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Operational Halt Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOperationalHaltMessage ==
    \A message \in CheckedOperationalHaltMessage :
        LET read == DecodeOperationalHaltMessage(EncodeOperationalHaltMessage(message))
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

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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

(* System Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSystemEventMessage ==
    << [ value |-> [ eventCode |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidSaleConditionModifier ==
    << [ value |-> [ settlementType          |-> Placed(1, 1),
                     tradeThroughExemption   |-> Placed(2, 1),
                     extendedHoursOrSoldCode |-> Placed(3, 1),
                     specialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutSaleConditionModifier ==
    \A at \in DOMAIN LaidSaleConditionModifier :
        LET laid == LaidSaleConditionModifier[at]
            read == DecodeSaleConditionModifier(laid.sent)
        IN  /\ EncodeSaleConditionModifier(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessage ==
    << [ value |-> [ marketCenterIdentifier |-> Placed(1, 1),
                     issueSymbol            |-> Placed(2, 8),
                     securityClass          |-> Placed(10, 1),
                     tradeControlNumber     |-> Placed(11, 10),
                     tradePrice             |-> Placed(21, 4),
                     tradeSize              |-> Placed(25, 4),
                     saleConditionModifier  |-> LaidSaleConditionModifier[1].value ],
         sent  |-> Placed(1, 28) \o LaidSaleConditionModifier[1].sent ] >>

(* Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessage ==
    \A at \in DOMAIN LaidTradeReportMessage :
        LET laid == LaidTradeReportMessage[at]
            read == DecodeTradeReportMessage(laid.sent)
        IN  /\ EncodeTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidSaleConditionModifier2 ==
    << [ value |-> [ settlementType          |-> Placed(1, 1),
                     tradeThroughExemption   |-> Placed(2, 1),
                     extendedHoursOrSoldCode |-> Placed(3, 1),
                     specialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutSaleConditionModifier2 ==
    \A at \in DOMAIN LaidSaleConditionModifier2 :
        LET laid == LaidSaleConditionModifier2[at]
            read == DecodeSaleConditionModifier2(laid.sent)
        IN  /\ EncodeSaleConditionModifier2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Form Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongFormTradeReportMessage ==
    << [ value |-> [ originatingMarketCenterIdentifier |-> Placed(1, 1),
                     issueSymbol                       |-> Placed(2, 8),
                     securityClass                     |-> Placed(10, 1),
                     tradeControlNumber                |-> Placed(11, 10),
                     tradePriceLong                    |-> Placed(21, 8),
                     tradeSize                         |-> Placed(29, 4),
                     saleConditionModifier             |-> LaidSaleConditionModifier2[1].value ],
         sent  |-> Placed(1, 32) \o LaidSaleConditionModifier2[1].sent ] >>

(* Long Form Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutLongFormTradeReportMessage ==
    \A at \in DOMAIN LaidLongFormTradeReportMessage :
        LET laid == LaidLongFormTradeReportMessage[at]
            read == DecodeLongFormTradeReportMessage(laid.sent)
        IN  /\ EncodeLongFormTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidSaleConditionModifier3 ==
    << [ value |-> [ settlementType          |-> Placed(1, 1),
                     tradeThroughExemption   |-> Placed(2, 1),
                     extendedHoursOrSoldCode |-> Placed(3, 1),
                     specialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutSaleConditionModifier3 ==
    \A at \in DOMAIN LaidSaleConditionModifier3 :
        LET laid == LaidSaleConditionModifier3[at]
            read == DecodeSaleConditionModifier3(laid.sent)
        IN  /\ EncodeSaleConditionModifier3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Next Shares Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNextSharesTradeReportMessage ==
    << [ value |-> [ marketCenterIdentifier   |-> Placed(1, 1),
                     nextSharesSymbol         |-> Placed(2, 8),
                     securityClass            |-> Placed(10, 1),
                     tradeControlNumber       |-> Placed(11, 10),
                     proxyPrice               |-> Placed(21, 4),
                     tradeSize                |-> Placed(25, 4),
                     navPremiumDiscountAmount |-> Placed(29, 4),
                     saleConditionModifier    |-> LaidSaleConditionModifier3[1].value ],
         sent  |-> Placed(1, 32) \o LaidSaleConditionModifier3[1].sent ] >>

(* Next Shares Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutNextSharesTradeReportMessage ==
    \A at \in DOMAIN LaidNextSharesTradeReportMessage :
        LET laid == LaidNextSharesTradeReportMessage[at]
            read == DecodeNextSharesTradeReportMessage(laid.sent)
        IN  /\ EncodeNextSharesTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalSaleConditionModifier ==
    << [ value |-> [ originalSettlementType          |-> Placed(1, 1),
                     originalTradeThroughExemption   |-> Placed(2, 1),
                     originalExtendedHoursOrSoldCode |-> Placed(3, 1),
                     originalSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Original Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutOriginalSaleConditionModifier ==
    \A at \in DOMAIN LaidOriginalSaleConditionModifier :
        LET laid == LaidOriginalSaleConditionModifier[at]
            read == DecodeOriginalSaleConditionModifier(laid.sent)
        IN  /\ EncodeOriginalSaleConditionModifier(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelErrorMessage ==
    << [ value |-> [ marketCenterIdentifier        |-> Placed(1, 1),
                     issueSymbol                   |-> Placed(2, 8),
                     securityClass                 |-> Placed(10, 1),
                     originalTradeControlNumber    |-> Placed(11, 10),
                     originalTradePrice            |-> Placed(21, 4),
                     originalTradeSize             |-> Placed(25, 4),
                     originalSaleConditionModifier |-> LaidOriginalSaleConditionModifier[1].value ],
         sent  |-> Placed(1, 28) \o LaidOriginalSaleConditionModifier[1].sent ] >>

(* Trade Cancel Error Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelErrorMessage ==
    \A at \in DOMAIN LaidTradeCancelErrorMessage :
        LET laid == LaidTradeCancelErrorMessage[at]
            read == DecodeTradeCancelErrorMessage(laid.sent)
        IN  /\ EncodeTradeCancelErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalSaleConditionModifier2 ==
    << [ value |-> [ originalSettlementType          |-> Placed(1, 1),
                     originalTradeThroughExemption   |-> Placed(2, 1),
                     originalExtendedHoursOrSoldCode |-> Placed(3, 1),
                     originalSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Original Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutOriginalSaleConditionModifier2 ==
    \A at \in DOMAIN LaidOriginalSaleConditionModifier2 :
        LET laid == LaidOriginalSaleConditionModifier2[at]
            read == DecodeOriginalSaleConditionModifier2(laid.sent)
        IN  /\ EncodeOriginalSaleConditionModifier2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Form Trade Cancel Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongFormTradeCancelErrorMessage ==
    << [ value |-> [ originatingMarketCenterIdentifier |-> Placed(1, 1),
                     issueSymbol                       |-> Placed(2, 8),
                     securityClass                     |-> Placed(10, 1),
                     originalTradeControlNumber        |-> Placed(11, 10),
                     originalTradePriceLong            |-> Placed(21, 8),
                     originalTradeSize                 |-> Placed(29, 4),
                     originalSaleConditionModifier     |-> LaidOriginalSaleConditionModifier2[1].value ],
         sent  |-> Placed(1, 32) \o LaidOriginalSaleConditionModifier2[1].sent ] >>

(* Long Form Trade Cancel Error Message writes every byte where the model places it, and reads it from there *)
LayoutLongFormTradeCancelErrorMessage ==
    \A at \in DOMAIN LaidLongFormTradeCancelErrorMessage :
        LET laid == LaidLongFormTradeCancelErrorMessage[at]
            read == DecodeLongFormTradeCancelErrorMessage(laid.sent)
        IN  /\ EncodeLongFormTradeCancelErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalSaleConditionModifier3 ==
    << [ value |-> [ originalSettlementType          |-> Placed(1, 1),
                     originalTradeThroughExemption   |-> Placed(2, 1),
                     originalExtendedHoursOrSoldCode |-> Placed(3, 1),
                     originalSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Original Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutOriginalSaleConditionModifier3 ==
    \A at \in DOMAIN LaidOriginalSaleConditionModifier3 :
        LET laid == LaidOriginalSaleConditionModifier3[at]
            read == DecodeOriginalSaleConditionModifier3(laid.sent)
        IN  /\ EncodeOriginalSaleConditionModifier3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Next Shares Trade Cancel Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNextSharesTradeCancelErrorMessage ==
    << [ value |-> [ marketCenterIdentifier           |-> Placed(1, 1),
                     issueSymbol                      |-> Placed(2, 8),
                     securityClass                    |-> Placed(10, 1),
                     originalTradeControlNumber       |-> Placed(11, 10),
                     originalTradePrice               |-> Placed(21, 4),
                     originalNavPremiumDiscountAmount |-> Placed(25, 4),
                     originalTradeSize                |-> Placed(29, 4),
                     originalSaleConditionModifier    |-> LaidOriginalSaleConditionModifier3[1].value ],
         sent  |-> Placed(1, 32) \o LaidOriginalSaleConditionModifier3[1].sent ] >>

(* Next Shares Trade Cancel Error Message writes every byte where the model places it, and reads it from there *)
LayoutNextSharesTradeCancelErrorMessage ==
    \A at \in DOMAIN LaidNextSharesTradeCancelErrorMessage :
        LET laid == LaidNextSharesTradeCancelErrorMessage[at]
            read == DecodeNextSharesTradeCancelErrorMessage(laid.sent)
        IN  /\ EncodeNextSharesTradeCancelErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalSaleConditionModifier4 ==
    << [ value |-> [ originalSettlementType          |-> Placed(1, 1),
                     originalTradeThroughExemption   |-> Placed(2, 1),
                     originalExtendedHoursOrSoldCode |-> Placed(3, 1),
                     originalSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Original Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutOriginalSaleConditionModifier4 ==
    \A at \in DOMAIN LaidOriginalSaleConditionModifier4 :
        LET laid == LaidOriginalSaleConditionModifier4[at]
            read == DecodeOriginalSaleConditionModifier4(laid.sent)
        IN  /\ EncodeOriginalSaleConditionModifier4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Corrected Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidCorrectedSaleConditionModifier ==
    << [ value |-> [ correctedSettlementType          |-> Placed(1, 1),
                     correctedTradeThroughExemption   |-> Placed(2, 1),
                     correctedExtendedHoursOrSoldCode |-> Placed(3, 1),
                     correctedSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Corrected Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutCorrectedSaleConditionModifier ==
    \A at \in DOMAIN LaidCorrectedSaleConditionModifier :
        LET laid == LaidCorrectedSaleConditionModifier[at]
            read == DecodeCorrectedSaleConditionModifier(laid.sent)
        IN  /\ EncodeCorrectedSaleConditionModifier(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionMessage ==
    << [ value |-> [ marketCenterIdentifier         |-> Placed(1, 1),
                     issueSymbol                    |-> Placed(2, 8),
                     securityClass                  |-> Placed(10, 1),
                     originalTradeControlNumber     |-> Placed(11, 10),
                     originalTradePrice             |-> Placed(21, 4),
                     originalTradeSize              |-> Placed(25, 4),
                     originalSaleConditionModifier  |-> LaidOriginalSaleConditionModifier4[1].value,
                     correctedTradeControlNumber    |-> Placed(33, 10),
                     correctedTradePrice            |-> Placed(43, 4),
                     correctedTradeSize             |-> Placed(47, 4),
                     correctedSaleConditionModifier |-> LaidCorrectedSaleConditionModifier[1].value ],
         sent  |-> Placed(1, 28) \o LaidOriginalSaleConditionModifier4[1].sent \o Placed(33, 18) \o LaidCorrectedSaleConditionModifier[1].sent ] >>

(* Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionMessage ==
    \A at \in DOMAIN LaidTradeCorrectionMessage :
        LET laid == LaidTradeCorrectionMessage[at]
            read == DecodeTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalSaleConditionModifier5 ==
    << [ value |-> [ originalSettlementType          |-> Placed(1, 1),
                     originalTradeThroughExemption   |-> Placed(2, 1),
                     originalExtendedHoursOrSoldCode |-> Placed(3, 1),
                     originalSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Original Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutOriginalSaleConditionModifier5 ==
    \A at \in DOMAIN LaidOriginalSaleConditionModifier5 :
        LET laid == LaidOriginalSaleConditionModifier5[at]
            read == DecodeOriginalSaleConditionModifier5(laid.sent)
        IN  /\ EncodeOriginalSaleConditionModifier5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Corrected Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidCorrectedSaleConditionModifier2 ==
    << [ value |-> [ correctedSettlementType          |-> Placed(1, 1),
                     correctedTradeThroughExemption   |-> Placed(2, 1),
                     correctedExtendedHoursOrSoldCode |-> Placed(3, 1),
                     correctedSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Corrected Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutCorrectedSaleConditionModifier2 ==
    \A at \in DOMAIN LaidCorrectedSaleConditionModifier2 :
        LET laid == LaidCorrectedSaleConditionModifier2[at]
            read == DecodeCorrectedSaleConditionModifier2(laid.sent)
        IN  /\ EncodeCorrectedSaleConditionModifier2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Form Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongFormTradeCorrectionMessage ==
    << [ value |-> [ originatingMarketCenterIdentifier |-> Placed(1, 1),
                     issueSymbol                       |-> Placed(2, 8),
                     securityClass                     |-> Placed(10, 1),
                     originalTradeControlNumber        |-> Placed(11, 10),
                     originalTradePriceLong            |-> Placed(21, 8),
                     originalTradeSize                 |-> Placed(29, 4),
                     originalSaleConditionModifier     |-> LaidOriginalSaleConditionModifier5[1].value,
                     correctedTradeControlNumber       |-> Placed(37, 10),
                     correctedTradePriceLong           |-> Placed(47, 8),
                     correctedTradeSize                |-> Placed(55, 4),
                     correctedSaleConditionModifier    |-> LaidCorrectedSaleConditionModifier2[1].value ],
         sent  |-> Placed(1, 32) \o LaidOriginalSaleConditionModifier5[1].sent \o Placed(37, 22) \o LaidCorrectedSaleConditionModifier2[1].sent ] >>

(* Long Form Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutLongFormTradeCorrectionMessage ==
    \A at \in DOMAIN LaidLongFormTradeCorrectionMessage :
        LET laid == LaidLongFormTradeCorrectionMessage[at]
            read == DecodeLongFormTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeLongFormTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Original Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidOriginalSaleConditionModifier6 ==
    << [ value |-> [ originalSettlementType          |-> Placed(1, 1),
                     originalTradeThroughExemption   |-> Placed(2, 1),
                     originalExtendedHoursOrSoldCode |-> Placed(3, 1),
                     originalSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Original Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutOriginalSaleConditionModifier6 ==
    \A at \in DOMAIN LaidOriginalSaleConditionModifier6 :
        LET laid == LaidOriginalSaleConditionModifier6[at]
            read == DecodeOriginalSaleConditionModifier6(laid.sent)
        IN  /\ EncodeOriginalSaleConditionModifier6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Corrected Sale Condition Modifier laid out: what each field holds, and the bytes the model sends it as *)
LaidCorrectedSaleConditionModifier3 ==
    << [ value |-> [ correctedSettlementType          |-> Placed(1, 1),
                     correctedTradeThroughExemption   |-> Placed(2, 1),
                     correctedExtendedHoursOrSoldCode |-> Placed(3, 1),
                     correctedSpecialSaleCondition    |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Corrected Sale Condition Modifier writes every byte where the model places it, and reads it from there *)
LayoutCorrectedSaleConditionModifier3 ==
    \A at \in DOMAIN LaidCorrectedSaleConditionModifier3 :
        LET laid == LaidCorrectedSaleConditionModifier3[at]
            read == DecodeCorrectedSaleConditionModifier3(laid.sent)
        IN  /\ EncodeCorrectedSaleConditionModifier3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Next Shares Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNextSharesTradeCorrectionMessage ==
    << [ value |-> [ marketCenterIdentifier            |-> Placed(1, 1),
                     issueSymbol                       |-> Placed(2, 8),
                     securityClass                     |-> Placed(10, 1),
                     originalTradeControlNumber        |-> Placed(11, 10),
                     originalTradePrice                |-> Placed(21, 4),
                     originalNavPremiumDiscountAmount  |-> Placed(25, 4),
                     originalTradeSize                 |-> Placed(29, 4),
                     originalSaleConditionModifier     |-> LaidOriginalSaleConditionModifier6[1].value,
                     correctedTradeControlNumber       |-> Placed(37, 10),
                     correctedTradePrice               |-> Placed(47, 4),
                     correctedNavPremiumDiscountAmount |-> Placed(51, 4),
                     correctedTradeSize                |-> Placed(55, 4),
                     correctedSaleConditionModifier    |-> LaidCorrectedSaleConditionModifier3[1].value ],
         sent  |-> Placed(1, 32) \o LaidOriginalSaleConditionModifier6[1].sent \o Placed(37, 22) \o LaidCorrectedSaleConditionModifier3[1].sent ] >>

(* Next Shares Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutNextSharesTradeCorrectionMessage ==
    \A at \in DOMAIN LaidNextSharesTradeCorrectionMessage :
        LET laid == LaidNextSharesTradeCorrectionMessage[at]
            read == DecodeNextSharesTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeNextSharesTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stock Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStockTradingActionMessage ==
    << [ value |-> [ issueSymbol         |-> Placed(1, 8),
                     securityClass       |-> Placed(9, 1),
                     currentTradingState |-> Placed(10, 1),
                     reason              |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Stock Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutStockTradingActionMessage ==
    \A at \in DOMAIN LaidStockTradingActionMessage :
        LET laid == LaidStockTradingActionMessage[at]
            read == DecodeStockTradingActionMessage(laid.sent)
        IN  /\ EncodeStockTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    << [ value |-> [ stock        |-> Placed(1, 8),
                     regShoAction |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    \A at \in DOMAIN LaidRegShoShortSalePriceTestRestrictedIndicatorMessage :
        LET laid == LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[at]
            read == DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(laid.sent)
        IN  /\ EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Stock Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStockDirectoryMessage ==
    << [ value |-> [ stock                       |-> Placed(1, 8),
                     marketCategory              |-> Placed(9, 1),
                     financialStatusIndicator    |-> Placed(10, 1),
                     roundLotSize                |-> Placed(11, 4),
                     roundLotsOnly               |-> Placed(15, 1),
                     issueClassification         |-> Placed(16, 1),
                     issueSubType                |-> Placed(17, 2),
                     authenticity                |-> Placed(19, 1),
                     shortSaleThresholdIndicator |-> Placed(20, 1),
                     ipoFlag                     |-> Placed(21, 1),
                     luldReferencePriceTier      |-> Placed(22, 1),
                     etpFlag                     |-> Placed(23, 1),
                     etpLeverageFactor           |-> Placed(24, 4),
                     inverseIndicator            |-> Placed(28, 1),
                     bloombergId                 |-> Placed(29, 12) ],
         sent  |-> Placed(1, 40) ] >>

(* Stock Directory Message writes every byte where the model places it, and reads it from there *)
LayoutStockDirectoryMessage ==
    \A at \in DOMAIN LaidStockDirectoryMessage :
        LET laid == LaidStockDirectoryMessage[at]
            read == DecodeStockDirectoryMessage(laid.sent)
        IN  /\ EncodeStockDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Adjusted Closing Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAdjustedClosingPriceMessage ==
    << [ value |-> [ stock                |-> Placed(1, 8),
                     securityClass        |-> Placed(9, 1),
                     adjustedClosingPrice |-> Placed(10, 4) ],
         sent  |-> Placed(1, 13) ] >>

(* Adjusted Closing Price Message writes every byte where the model places it, and reads it from there *)
LayoutAdjustedClosingPriceMessage ==
    \A at \in DOMAIN LaidAdjustedClosingPriceMessage :
        LET laid == LaidAdjustedClosingPriceMessage[at]
            read == DecodeAdjustedClosingPriceMessage(laid.sent)
        IN  /\ EncodeAdjustedClosingPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Form Adjusted Closing Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLongFormAdjustedClosingPriceMessage ==
    << [ value |-> [ issueSymbol              |-> Placed(1, 8),
                     securityClass            |-> Placed(9, 1),
                     adjustedClosingPriceLong |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* Long Form Adjusted Closing Price Message writes every byte where the model places it, and reads it from there *)
LayoutLongFormAdjustedClosingPriceMessage ==
    \A at \in DOMAIN LaidLongFormAdjustedClosingPriceMessage :
        LET laid == LaidLongFormAdjustedClosingPriceMessage[at]
            read == DecodeLongFormAdjustedClosingPriceMessage(laid.sent)
        IN  /\ EncodeLongFormAdjustedClosingPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mwcb Decline Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMwcbDeclineLevelMessage ==
    << [ value |-> [ level1 |-> Placed(1, 8),
                     level2 |-> Placed(9, 8),
                     level3 |-> Placed(17, 8) ],
         sent  |-> Placed(1, 24) ] >>

(* Mwcb Decline Level Message writes every byte where the model places it, and reads it from there *)
LayoutMwcbDeclineLevelMessage ==
    \A at \in DOMAIN LaidMwcbDeclineLevelMessage :
        LET laid == LaidMwcbDeclineLevelMessage[at]
            read == DecodeMwcbDeclineLevelMessage(laid.sent)
        IN  /\ EncodeMwcbDeclineLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mwcb Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMwcbStatusMessage ==
    << [ value |-> [ breachedLevel |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Mwcb Status Message writes every byte where the model places it, and reads it from there *)
LayoutMwcbStatusMessage ==
    \A at \in DOMAIN LaidMwcbStatusMessage :
        LET laid == LaidMwcbStatusMessage[at]
            read == DecodeMwcbStatusMessage(laid.sent)
        IN  /\ EncodeMwcbStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ipo Quoting Period Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIpoQuotingPeriodUpdateMessage ==
    << [ value |-> [ stock                        |-> Placed(1, 8),
                     ipoQuotationReleaseTime      |-> Placed(9, 4),
                     ipoQuotationReleaseQualifier |-> Placed(13, 1),
                     ipoPrice                     |-> Placed(14, 4) ],
         sent  |-> Placed(1, 17) ] >>

(* Ipo Quoting Period Update Message writes every byte where the model places it, and reads it from there *)
LayoutIpoQuotingPeriodUpdateMessage ==
    \A at \in DOMAIN LaidIpoQuotingPeriodUpdateMessage :
        LET laid == LaidIpoQuotingPeriodUpdateMessage[at]
            read == DecodeIpoQuotingPeriodUpdateMessage(laid.sent)
        IN  /\ EncodeIpoQuotingPeriodUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Operational Halt Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOperationalHaltMessage ==
    << [ value |-> [ stock                 |-> Placed(1, 8),
                     marketCode            |-> Placed(9, 1),
                     operationalHaltAction |-> Placed(10, 1) ],
         sent  |-> Placed(1, 10) ] >>

(* Operational Halt Message writes every byte where the model places it, and reads it from there *)
LayoutOperationalHaltMessage ==
    \A at \in DOMAIN LaidOperationalHaltMessage :
        LET laid == LaidOperationalHaltMessage[at]
            read == DecodeOperationalHaltMessage(laid.sent)
        IN  /\ EncodeOperationalHaltMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ trackingNumber |-> Placed(3, 2),
              timestamp      |-> Placed(5, 6),
              payload        |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<0, 10>> \o Placed(3, 8) \o <<83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeReportMessageCode, body |-> LaidTradeReportMessage[1].value]],
         sent  |-> <<0, 41>> \o Placed(3, 8) \o <<84>> \o LaidTradeReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LongFormTradeReportMessageCode, body |-> LaidLongFormTradeReportMessage[1].value]],
         sent  |-> <<0, 45>> \o Placed(3, 8) \o <<116>> \o LaidLongFormTradeReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NextSharesTradeReportMessageCode, body |-> LaidNextSharesTradeReportMessage[1].value]],
         sent  |-> <<0, 45>> \o Placed(3, 8) \o <<77>> \o LaidNextSharesTradeReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeCancelErrorMessageCode, body |-> LaidTradeCancelErrorMessage[1].value]],
         sent  |-> <<0, 41>> \o Placed(3, 8) \o <<88>> \o LaidTradeCancelErrorMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LongFormTradeCancelErrorMessageCode, body |-> LaidLongFormTradeCancelErrorMessage[1].value]],
         sent  |-> <<0, 45>> \o Placed(3, 8) \o <<120>> \o LaidLongFormTradeCancelErrorMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NextSharesTradeCancelErrorMessageCode, body |-> LaidNextSharesTradeCancelErrorMessage[1].value]],
         sent  |-> <<0, 45>> \o Placed(3, 8) \o <<79>> \o LaidNextSharesTradeCancelErrorMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeCorrectionMessageCode, body |-> LaidTradeCorrectionMessage[1].value]],
         sent  |-> <<0, 63>> \o Placed(3, 8) \o <<67>> \o LaidTradeCorrectionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LongFormTradeCorrectionMessageCode, body |-> LaidLongFormTradeCorrectionMessage[1].value]],
         sent  |-> <<0, 71>> \o Placed(3, 8) \o <<99>> \o LaidLongFormTradeCorrectionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> NextSharesTradeCorrectionMessageCode, body |-> LaidNextSharesTradeCorrectionMessage[1].value]],
         sent  |-> <<0, 71>> \o Placed(3, 8) \o <<90>> \o LaidNextSharesTradeCorrectionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> StockTradingActionMessageCode, body |-> LaidStockTradingActionMessage[1].value]],
         sent  |-> <<0, 23>> \o Placed(3, 8) \o <<72>> \o LaidStockTradingActionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].value]],
         sent  |-> <<0, 18>> \o Placed(3, 8) \o <<89>> \o LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> StockDirectoryMessageCode, body |-> LaidStockDirectoryMessage[1].value]],
         sent  |-> <<0, 49>> \o Placed(3, 8) \o <<82>> \o LaidStockDirectoryMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AdjustedClosingPriceMessageCode, body |-> LaidAdjustedClosingPriceMessage[1].value]],
         sent  |-> <<0, 22>> \o Placed(3, 8) \o <<71>> \o LaidAdjustedClosingPriceMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> LongFormAdjustedClosingPriceMessageCode, body |-> LaidLongFormAdjustedClosingPriceMessage[1].value]],
         sent  |-> <<0, 26>> \o Placed(3, 8) \o <<103>> \o LaidLongFormAdjustedClosingPriceMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MwcbDeclineLevelMessageCode, body |-> LaidMwcbDeclineLevelMessage[1].value]],
         sent  |-> <<0, 33>> \o Placed(3, 8) \o <<86>> \o LaidMwcbDeclineLevelMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MwcbStatusMessageCode, body |-> LaidMwcbStatusMessage[1].value]],
         sent  |-> <<0, 10>> \o Placed(3, 8) \o <<87>> \o LaidMwcbStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> IpoQuotingPeriodUpdateMessageCode, body |-> LaidIpoQuotingPeriodUpdateMessage[1].value]],
         sent  |-> <<0, 26>> \o Placed(3, 8) \o <<75>> \o LaidIpoQuotingPeriodUpdateMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OperationalHaltMessageCode, body |-> LaidOperationalHaltMessage[1].value]],
         sent  |-> <<0, 19>> \o Placed(3, 8) \o <<104>> \o LaidOperationalHaltMessage[1].sent ] >>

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

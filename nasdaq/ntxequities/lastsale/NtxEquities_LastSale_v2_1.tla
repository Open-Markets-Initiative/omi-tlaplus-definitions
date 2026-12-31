--------------------- MODULE NtxEquities_LastSale_v2_1 ---------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Last Sale v2.1                                                 *)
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
(* System Event Message: 9 bytes                                           *)
(***************************************************************************)

SystemEventMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      eventCode      : Sample(1) ]

EncodeSystemEventMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.eventCode

DecodeSystemEventMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET eventCode == ReadBytes(timestamp.rest, 1) IN IF ~eventCode.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         eventCode      |-> eventCode.value ], eventCode.rest)

ZeroSystemEventMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      eventCode      |-> [i \in 1 .. 1 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroSystemEventMessage EXCEPT !.eventCode = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Report Message: 40 bytes                                          *)
(***************************************************************************)

TradeReportMessage ==
    [ trackingNumber              : Sample(2),
      timestamp                   : Sample(6),
      marketCenterIdentifier      : Sample(1),
      issueSymbol                 : Sample(8),
      securityClass               : Sample(1),
      tradeControlNumber          : Sample(10),
      tradePrice                  : Sample(4),
      tradeSize                   : Sample(4),
      saleConditionModifierLevel1 : Sample(1),
      saleConditionModifierLevel2 : Sample(1),
      saleConditionModifierLevel3 : Sample(1),
      saleConditionModifierLevel4 : Sample(1) ]

EncodeTradeReportMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.tradeControlNumber
        \o message.tradePrice
        \o message.tradeSize
        \o message.saleConditionModifierLevel1
        \o message.saleConditionModifierLevel2
        \o message.saleConditionModifierLevel3
        \o message.saleConditionModifierLevel4

DecodeTradeReportMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(timestamp.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET tradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~tradeControlNumber.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradeControlNumber.rest, 4) IN IF ~tradePrice.ok THEN Fail ELSE
    LET tradeSize == ReadBytes(tradePrice.rest, 4) IN IF ~tradeSize.ok THEN Fail ELSE
    LET saleConditionModifierLevel1 == ReadBytes(tradeSize.rest, 1) IN IF ~saleConditionModifierLevel1.ok THEN Fail ELSE
    LET saleConditionModifierLevel2 == ReadBytes(saleConditionModifierLevel1.rest, 1) IN IF ~saleConditionModifierLevel2.ok THEN Fail ELSE
    LET saleConditionModifierLevel3 == ReadBytes(saleConditionModifierLevel2.rest, 1) IN IF ~saleConditionModifierLevel3.ok THEN Fail ELSE
    LET saleConditionModifierLevel4 == ReadBytes(saleConditionModifierLevel3.rest, 1) IN IF ~saleConditionModifierLevel4.ok THEN Fail ELSE
    Ok([ trackingNumber              |-> trackingNumber.value,
         timestamp                   |-> timestamp.value,
         marketCenterIdentifier      |-> marketCenterIdentifier.value,
         issueSymbol                 |-> issueSymbol.value,
         securityClass               |-> securityClass.value,
         tradeControlNumber          |-> tradeControlNumber.value,
         tradePrice                  |-> tradePrice.value,
         tradeSize                   |-> tradeSize.value,
         saleConditionModifierLevel1 |-> saleConditionModifierLevel1.value,
         saleConditionModifierLevel2 |-> saleConditionModifierLevel2.value,
         saleConditionModifierLevel3 |-> saleConditionModifierLevel3.value,
         saleConditionModifierLevel4 |-> saleConditionModifierLevel4.value ], saleConditionModifierLevel4.rest)

ZeroTradeReportMessage ==
    [ trackingNumber              |-> [i \in 1 .. 2 |-> 0],
      timestamp                   |-> [i \in 1 .. 6 |-> 0],
      marketCenterIdentifier      |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                 |-> [i \in 1 .. 8 |-> 0],
      securityClass               |-> [i \in 1 .. 1 |-> 0],
      tradeControlNumber          |-> [i \in 1 .. 10 |-> 0],
      tradePrice                  |-> [i \in 1 .. 4 |-> 0],
      tradeSize                   |-> [i \in 1 .. 4 |-> 0],
      saleConditionModifierLevel1 |-> [i \in 1 .. 1 |-> 0],
      saleConditionModifierLevel2 |-> [i \in 1 .. 1 |-> 0],
      saleConditionModifierLevel3 |-> [i \in 1 .. 1 |-> 0],
      saleConditionModifierLevel4 |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessage ==
    { ZeroTradeReportMessage }
        \cup { [ZeroTradeReportMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroTradeReportMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleConditionModifierLevel1 = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleConditionModifierLevel2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleConditionModifierLevel3 = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleConditionModifierLevel4 = one] : one \in Sample(1) }

(***************************************************************************)
(* Next Shares Trade Report Message: 44 bytes                              *)
(***************************************************************************)

NextSharesTradeReportMessage ==
    [ trackingNumber              : Sample(2),
      timestamp                   : Sample(6),
      marketCenterIdentifier      : Sample(1),
      nextSharesSymbol            : Sample(8),
      securityClass               : Sample(1),
      tradeControlNumber          : Sample(10),
      proxyPrice                  : Sample(4),
      tradeSize                   : Sample(4),
      navPremiumDiscountAmount    : Sample(4),
      saleConditionModifierLevel1 : Sample(1),
      saleConditionModifierLevel2 : Sample(1),
      saleConditionModifierLevel3 : Sample(1),
      saleConditionModifierLevel4 : Sample(1) ]

EncodeNextSharesTradeReportMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.marketCenterIdentifier
        \o message.nextSharesSymbol
        \o message.securityClass
        \o message.tradeControlNumber
        \o message.proxyPrice
        \o message.tradeSize
        \o message.navPremiumDiscountAmount
        \o message.saleConditionModifierLevel1
        \o message.saleConditionModifierLevel2
        \o message.saleConditionModifierLevel3
        \o message.saleConditionModifierLevel4

DecodeNextSharesTradeReportMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(timestamp.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET nextSharesSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~nextSharesSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(nextSharesSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET tradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~tradeControlNumber.ok THEN Fail ELSE
    LET proxyPrice == ReadBytes(tradeControlNumber.rest, 4) IN IF ~proxyPrice.ok THEN Fail ELSE
    LET tradeSize == ReadBytes(proxyPrice.rest, 4) IN IF ~tradeSize.ok THEN Fail ELSE
    LET navPremiumDiscountAmount == ReadBytes(tradeSize.rest, 4) IN IF ~navPremiumDiscountAmount.ok THEN Fail ELSE
    LET saleConditionModifierLevel1 == ReadBytes(navPremiumDiscountAmount.rest, 1) IN IF ~saleConditionModifierLevel1.ok THEN Fail ELSE
    LET saleConditionModifierLevel2 == ReadBytes(saleConditionModifierLevel1.rest, 1) IN IF ~saleConditionModifierLevel2.ok THEN Fail ELSE
    LET saleConditionModifierLevel3 == ReadBytes(saleConditionModifierLevel2.rest, 1) IN IF ~saleConditionModifierLevel3.ok THEN Fail ELSE
    LET saleConditionModifierLevel4 == ReadBytes(saleConditionModifierLevel3.rest, 1) IN IF ~saleConditionModifierLevel4.ok THEN Fail ELSE
    Ok([ trackingNumber              |-> trackingNumber.value,
         timestamp                   |-> timestamp.value,
         marketCenterIdentifier      |-> marketCenterIdentifier.value,
         nextSharesSymbol            |-> nextSharesSymbol.value,
         securityClass               |-> securityClass.value,
         tradeControlNumber          |-> tradeControlNumber.value,
         proxyPrice                  |-> proxyPrice.value,
         tradeSize                   |-> tradeSize.value,
         navPremiumDiscountAmount    |-> navPremiumDiscountAmount.value,
         saleConditionModifierLevel1 |-> saleConditionModifierLevel1.value,
         saleConditionModifierLevel2 |-> saleConditionModifierLevel2.value,
         saleConditionModifierLevel3 |-> saleConditionModifierLevel3.value,
         saleConditionModifierLevel4 |-> saleConditionModifierLevel4.value ], saleConditionModifierLevel4.rest)

ZeroNextSharesTradeReportMessage ==
    [ trackingNumber              |-> [i \in 1 .. 2 |-> 0],
      timestamp                   |-> [i \in 1 .. 6 |-> 0],
      marketCenterIdentifier      |-> [i \in 1 .. 1 |-> 0],
      nextSharesSymbol            |-> [i \in 1 .. 8 |-> 0],
      securityClass               |-> [i \in 1 .. 1 |-> 0],
      tradeControlNumber          |-> [i \in 1 .. 10 |-> 0],
      proxyPrice                  |-> [i \in 1 .. 4 |-> 0],
      tradeSize                   |-> [i \in 1 .. 4 |-> 0],
      navPremiumDiscountAmount    |-> [i \in 1 .. 4 |-> 0],
      saleConditionModifierLevel1 |-> [i \in 1 .. 1 |-> 0],
      saleConditionModifierLevel2 |-> [i \in 1 .. 1 |-> 0],
      saleConditionModifierLevel3 |-> [i \in 1 .. 1 |-> 0],
      saleConditionModifierLevel4 |-> [i \in 1 .. 1 |-> 0] ]

(* Next Shares Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedNextSharesTradeReportMessage ==
    { ZeroNextSharesTradeReportMessage }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.nextSharesSymbol = one] : one \in Sample(8) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.tradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.proxyPrice = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.tradeSize = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.navPremiumDiscountAmount = one] : one \in Sample(4) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.saleConditionModifierLevel1 = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.saleConditionModifierLevel2 = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.saleConditionModifierLevel3 = one] : one \in Sample(1) }
        \cup { [ZeroNextSharesTradeReportMessage EXCEPT !.saleConditionModifierLevel4 = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Cancel Error Message: 40 bytes                                    *)
(***************************************************************************)

TradeCancelErrorMessage ==
    [ trackingNumber                : Sample(2),
      timestamp                     : Sample(6),
      marketCenterIdentifier        : Sample(1),
      issueSymbol                   : Sample(8),
      securityClass                 : Sample(1),
      originalTradeControlNumber    : Sample(10),
      originalTradePrice            : Sample(4),
      originalTradeSize             : Sample(4),
      originalSaleConditionModifier : Sample(4) ]

EncodeTradeCancelErrorMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePrice
        \o message.originalTradeSize
        \o message.originalSaleConditionModifier

DecodeTradeCancelErrorMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(timestamp.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeControlNumber.rest, 4) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == ReadBytes(originalTradeSize.rest, 4) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    Ok([ trackingNumber                |-> trackingNumber.value,
         timestamp                     |-> timestamp.value,
         marketCenterIdentifier        |-> marketCenterIdentifier.value,
         issueSymbol                   |-> issueSymbol.value,
         securityClass                 |-> securityClass.value,
         originalTradeControlNumber    |-> originalTradeControlNumber.value,
         originalTradePrice            |-> originalTradePrice.value,
         originalTradeSize             |-> originalTradeSize.value,
         originalSaleConditionModifier |-> originalSaleConditionModifier.value ], originalSaleConditionModifier.rest)

ZeroTradeCancelErrorMessage ==
    [ trackingNumber                |-> [i \in 1 .. 2 |-> 0],
      timestamp                     |-> [i \in 1 .. 6 |-> 0],
      marketCenterIdentifier        |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                   |-> [i \in 1 .. 8 |-> 0],
      securityClass                 |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber    |-> [i \in 1 .. 10 |-> 0],
      originalTradePrice            |-> [i \in 1 .. 4 |-> 0],
      originalTradeSize             |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Cancel Error Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelErrorMessage ==
    { ZeroTradeCancelErrorMessage }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorMessage EXCEPT !.originalSaleConditionModifier = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Cancel Error For Next Shares Message: 44 bytes                    *)
(***************************************************************************)

TradeCancelErrorForNextSharesMessage ==
    [ trackingNumber                   : Sample(2),
      timestamp                        : Sample(6),
      marketCenterIdentifier           : Sample(1),
      issueSymbol                      : Sample(8),
      securityClass                    : Sample(1),
      originalTradeControlNumber       : Sample(10),
      originalTradePrice               : Sample(4),
      originalNavPremiumDiscountAmount : Sample(4),
      originalTradeSize                : Sample(4),
      originalSaleConditionModifier    : Sample(4) ]

EncodeTradeCancelErrorForNextSharesMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePrice
        \o message.originalNavPremiumDiscountAmount
        \o message.originalTradeSize
        \o message.originalSaleConditionModifier

DecodeTradeCancelErrorForNextSharesMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(timestamp.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeControlNumber.rest, 4) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalNavPremiumDiscountAmount == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalNavPremiumDiscountAmount.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalNavPremiumDiscountAmount.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == ReadBytes(originalTradeSize.rest, 4) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    Ok([ trackingNumber                   |-> trackingNumber.value,
         timestamp                        |-> timestamp.value,
         marketCenterIdentifier           |-> marketCenterIdentifier.value,
         issueSymbol                      |-> issueSymbol.value,
         securityClass                    |-> securityClass.value,
         originalTradeControlNumber       |-> originalTradeControlNumber.value,
         originalTradePrice               |-> originalTradePrice.value,
         originalNavPremiumDiscountAmount |-> originalNavPremiumDiscountAmount.value,
         originalTradeSize                |-> originalTradeSize.value,
         originalSaleConditionModifier    |-> originalSaleConditionModifier.value ], originalSaleConditionModifier.rest)

ZeroTradeCancelErrorForNextSharesMessage ==
    [ trackingNumber                   |-> [i \in 1 .. 2 |-> 0],
      timestamp                        |-> [i \in 1 .. 6 |-> 0],
      marketCenterIdentifier           |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                      |-> [i \in 1 .. 8 |-> 0],
      securityClass                    |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber       |-> [i \in 1 .. 10 |-> 0],
      originalTradePrice               |-> [i \in 1 .. 4 |-> 0],
      originalNavPremiumDiscountAmount |-> [i \in 1 .. 4 |-> 0],
      originalTradeSize                |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier    |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Cancel Error For Next Shares Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelErrorForNextSharesMessage ==
    { ZeroTradeCancelErrorForNextSharesMessage }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.originalTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.originalNavPremiumDiscountAmount = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelErrorForNextSharesMessage EXCEPT !.originalSaleConditionModifier = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Correction Message: 62 bytes                                      *)
(***************************************************************************)

TradeCorrectionMessage ==
    [ trackingNumber                 : Sample(2),
      timestamp                      : Sample(6),
      marketCenterIdentifier         : Sample(1),
      issueSymbol                    : Sample(8),
      securityClass                  : Sample(1),
      originalTradeControlNumber     : Sample(10),
      originalTradePrice             : Sample(4),
      originalTradeSize              : Sample(4),
      originalSaleConditionModifier  : Sample(4),
      correctedTradeControlNumber    : Sample(10),
      correctedTradePrice            : Sample(4),
      correctedTradeSize             : Sample(4),
      correctedSaleConditionModifier : Sample(4) ]

EncodeTradeCorrectionMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePrice
        \o message.originalTradeSize
        \o message.originalSaleConditionModifier
        \o message.correctedTradeControlNumber
        \o message.correctedTradePrice
        \o message.correctedTradeSize
        \o message.correctedSaleConditionModifier

DecodeTradeCorrectionMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(timestamp.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeControlNumber.rest, 4) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == ReadBytes(originalTradeSize.rest, 4) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    LET correctedTradeControlNumber == ReadBytes(originalSaleConditionModifier.rest, 10) IN IF ~correctedTradeControlNumber.ok THEN Fail ELSE
    LET correctedTradePrice == ReadBytes(correctedTradeControlNumber.rest, 4) IN IF ~correctedTradePrice.ok THEN Fail ELSE
    LET correctedTradeSize == ReadBytes(correctedTradePrice.rest, 4) IN IF ~correctedTradeSize.ok THEN Fail ELSE
    LET correctedSaleConditionModifier == ReadBytes(correctedTradeSize.rest, 4) IN IF ~correctedSaleConditionModifier.ok THEN Fail ELSE
    Ok([ trackingNumber                 |-> trackingNumber.value,
         timestamp                      |-> timestamp.value,
         marketCenterIdentifier         |-> marketCenterIdentifier.value,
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
    [ trackingNumber                 |-> [i \in 1 .. 2 |-> 0],
      timestamp                      |-> [i \in 1 .. 6 |-> 0],
      marketCenterIdentifier         |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                    |-> [i \in 1 .. 8 |-> 0],
      securityClass                  |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber     |-> [i \in 1 .. 10 |-> 0],
      originalTradePrice             |-> [i \in 1 .. 4 |-> 0],
      originalTradeSize              |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier  |-> [i \in 1 .. 4 |-> 0],
      correctedTradeControlNumber    |-> [i \in 1 .. 10 |-> 0],
      correctedTradePrice            |-> [i \in 1 .. 4 |-> 0],
      correctedTradeSize             |-> [i \in 1 .. 4 |-> 0],
      correctedSaleConditionModifier |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionMessage ==
    { ZeroTradeCorrectionMessage }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.originalSaleConditionModifier = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionMessage EXCEPT !.correctedSaleConditionModifier = one] : one \in Sample(4) }

(***************************************************************************)
(* Trade Correction For Next Shares Message: 70 bytes                      *)
(***************************************************************************)

TradeCorrectionForNextSharesMessage ==
    [ trackingNumber                    : Sample(2),
      timestamp                         : Sample(6),
      marketCenterIdentifier            : Sample(1),
      issueSymbol                       : Sample(8),
      securityClass                     : Sample(1),
      originalTradeControlNumber        : Sample(10),
      originalTradePrice                : Sample(4),
      originalNavPremiumDiscountAmount  : Sample(4),
      originalTradeSize                 : Sample(4),
      originalSaleConditionModifier     : Sample(4),
      correctedTradeControlNumber       : Sample(10),
      correctedTradePrice               : Sample(4),
      correctedNavPremiumDiscountAmount : Sample(4),
      correctedTradeSize                : Sample(4),
      correctedSaleConditionModifier    : Sample(4) ]

EncodeTradeCorrectionForNextSharesMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.marketCenterIdentifier
        \o message.issueSymbol
        \o message.securityClass
        \o message.originalTradeControlNumber
        \o message.originalTradePrice
        \o message.originalNavPremiumDiscountAmount
        \o message.originalTradeSize
        \o message.originalSaleConditionModifier
        \o message.correctedTradeControlNumber
        \o message.correctedTradePrice
        \o message.correctedNavPremiumDiscountAmount
        \o message.correctedTradeSize
        \o message.correctedSaleConditionModifier

DecodeTradeCorrectionForNextSharesMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(timestamp.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET originalTradeControlNumber == ReadBytes(securityClass.rest, 10) IN IF ~originalTradeControlNumber.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeControlNumber.rest, 4) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalNavPremiumDiscountAmount == ReadBytes(originalTradePrice.rest, 4) IN IF ~originalNavPremiumDiscountAmount.ok THEN Fail ELSE
    LET originalTradeSize == ReadBytes(originalNavPremiumDiscountAmount.rest, 4) IN IF ~originalTradeSize.ok THEN Fail ELSE
    LET originalSaleConditionModifier == ReadBytes(originalTradeSize.rest, 4) IN IF ~originalSaleConditionModifier.ok THEN Fail ELSE
    LET correctedTradeControlNumber == ReadBytes(originalSaleConditionModifier.rest, 10) IN IF ~correctedTradeControlNumber.ok THEN Fail ELSE
    LET correctedTradePrice == ReadBytes(correctedTradeControlNumber.rest, 4) IN IF ~correctedTradePrice.ok THEN Fail ELSE
    LET correctedNavPremiumDiscountAmount == ReadBytes(correctedTradePrice.rest, 4) IN IF ~correctedNavPremiumDiscountAmount.ok THEN Fail ELSE
    LET correctedTradeSize == ReadBytes(correctedNavPremiumDiscountAmount.rest, 4) IN IF ~correctedTradeSize.ok THEN Fail ELSE
    LET correctedSaleConditionModifier == ReadBytes(correctedTradeSize.rest, 4) IN IF ~correctedSaleConditionModifier.ok THEN Fail ELSE
    Ok([ trackingNumber                    |-> trackingNumber.value,
         timestamp                         |-> timestamp.value,
         marketCenterIdentifier            |-> marketCenterIdentifier.value,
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

ZeroTradeCorrectionForNextSharesMessage ==
    [ trackingNumber                    |-> [i \in 1 .. 2 |-> 0],
      timestamp                         |-> [i \in 1 .. 6 |-> 0],
      marketCenterIdentifier            |-> [i \in 1 .. 1 |-> 0],
      issueSymbol                       |-> [i \in 1 .. 8 |-> 0],
      securityClass                     |-> [i \in 1 .. 1 |-> 0],
      originalTradeControlNumber        |-> [i \in 1 .. 10 |-> 0],
      originalTradePrice                |-> [i \in 1 .. 4 |-> 0],
      originalNavPremiumDiscountAmount  |-> [i \in 1 .. 4 |-> 0],
      originalTradeSize                 |-> [i \in 1 .. 4 |-> 0],
      originalSaleConditionModifier     |-> [i \in 1 .. 4 |-> 0],
      correctedTradeControlNumber       |-> [i \in 1 .. 10 |-> 0],
      correctedTradePrice               |-> [i \in 1 .. 4 |-> 0],
      correctedNavPremiumDiscountAmount |-> [i \in 1 .. 4 |-> 0],
      correctedTradeSize                |-> [i \in 1 .. 4 |-> 0],
      correctedSaleConditionModifier    |-> [i \in 1 .. 4 |-> 0] ]

(* Trade Correction For Next Shares Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectionForNextSharesMessage ==
    { ZeroTradeCorrectionForNextSharesMessage }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.originalTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.originalTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.originalNavPremiumDiscountAmount = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.originalTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.originalSaleConditionModifier = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.correctedTradeControlNumber = one] : one \in Sample(10) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.correctedTradePrice = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.correctedNavPremiumDiscountAmount = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.correctedTradeSize = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectionForNextSharesMessage EXCEPT !.correctedSaleConditionModifier = one] : one \in Sample(4) }

(***************************************************************************)
(* Trading Action Message: 22 bytes                                        *)
(***************************************************************************)

TradingActionMessage ==
    [ trackingNumber      : Sample(2),
      timestamp           : Sample(6),
      issueSymbol         : Sample(8),
      securityClass       : Sample(1),
      currentTradingState : Sample(1),
      tradingActionReason : Sample(4) ]

EncodeTradingActionMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.issueSymbol
        \o message.securityClass
        \o message.currentTradingState
        \o message.tradingActionReason

DecodeTradingActionMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET issueSymbol == ReadBytes(timestamp.rest, 8) IN IF ~issueSymbol.ok THEN Fail ELSE
    LET securityClass == ReadBytes(issueSymbol.rest, 1) IN IF ~securityClass.ok THEN Fail ELSE
    LET currentTradingState == ReadBytes(securityClass.rest, 1) IN IF ~currentTradingState.ok THEN Fail ELSE
    LET tradingActionReason == ReadBytes(currentTradingState.rest, 4) IN IF ~tradingActionReason.ok THEN Fail ELSE
    Ok([ trackingNumber      |-> trackingNumber.value,
         timestamp           |-> timestamp.value,
         issueSymbol         |-> issueSymbol.value,
         securityClass       |-> securityClass.value,
         currentTradingState |-> currentTradingState.value,
         tradingActionReason |-> tradingActionReason.value ], tradingActionReason.rest)

ZeroTradingActionMessage ==
    [ trackingNumber      |-> [i \in 1 .. 2 |-> 0],
      timestamp           |-> [i \in 1 .. 6 |-> 0],
      issueSymbol         |-> [i \in 1 .. 8 |-> 0],
      securityClass       |-> [i \in 1 .. 1 |-> 0],
      currentTradingState |-> [i \in 1 .. 1 |-> 0],
      tradingActionReason |-> [i \in 1 .. 4 |-> 0] ]

(* Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingActionMessage ==
    { ZeroTradingActionMessage }
        \cup { [ZeroTradingActionMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroTradingActionMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroTradingActionMessage EXCEPT !.issueSymbol = one] : one \in Sample(8) }
        \cup { [ZeroTradingActionMessage EXCEPT !.securityClass = one] : one \in Sample(1) }
        \cup { [ZeroTradingActionMessage EXCEPT !.currentTradingState = one] : one \in Sample(1) }
        \cup { [ZeroTradingActionMessage EXCEPT !.tradingActionReason = one] : one \in Sample(4) }

(***************************************************************************)
(* Reg Sho Short Sale Price Test Restricted Indicator Message: 17 bytes    *)
(***************************************************************************)

RegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      stock          : Sample(8),
      regShoAction   : Sample(1) ]

EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.regShoAction

DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(stock.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         stock          |-> stock.value,
         regShoAction   |-> regShoAction.value ], regShoAction.rest)

ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      stock          |-> [i \in 1 .. 8 |-> 0],
      regShoAction   |-> [i \in 1 .. 1 |-> 0] ]

(* Reg Sho Short Sale Price Test Restricted Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    { ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Stock Directory Message: 36 bytes                                       *)
(***************************************************************************)

StockDirectoryMessage ==
    [ trackingNumber              : Sample(2),
      timestamp                   : Sample(6),
      stock                       : Sample(8),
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
      inverseIndicator            : Sample(1) ]

EncodeStockDirectoryMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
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

DecodeStockDirectoryMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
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
    Ok([ trackingNumber              |-> trackingNumber.value,
         timestamp                   |-> timestamp.value,
         stock                       |-> stock.value,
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
         inverseIndicator            |-> inverseIndicator.value ], inverseIndicator.rest)

ZeroStockDirectoryMessage ==
    [ trackingNumber              |-> [i \in 1 .. 2 |-> 0],
      timestamp                   |-> [i \in 1 .. 6 |-> 0],
      stock                       |-> [i \in 1 .. 8 |-> 0],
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
      inverseIndicator            |-> [i \in 1 .. 1 |-> 0] ]

(* Stock Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedStockDirectoryMessage ==
    { ZeroStockDirectoryMessage }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroStockDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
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

(***************************************************************************)
(* Mwcb Decline Level Message: 32 bytes                                    *)
(***************************************************************************)

MwcbDeclineLevelMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      level1         : Sample(8),
      level2         : Sample(8),
      level3         : Sample(8) ]

EncodeMwcbDeclineLevelMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.level1
        \o message.level2
        \o message.level3

DecodeMwcbDeclineLevelMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET level1 == ReadBytes(timestamp.rest, 8) IN IF ~level1.ok THEN Fail ELSE
    LET level2 == ReadBytes(level1.rest, 8) IN IF ~level2.ok THEN Fail ELSE
    LET level3 == ReadBytes(level2.rest, 8) IN IF ~level3.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         level1         |-> level1.value,
         level2         |-> level2.value,
         level3         |-> level3.value ], level3.rest)

ZeroMwcbDeclineLevelMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      level1         |-> [i \in 1 .. 8 |-> 0],
      level2         |-> [i \in 1 .. 8 |-> 0],
      level3         |-> [i \in 1 .. 8 |-> 0] ]

(* Mwcb Decline Level Message at zero, then each field in turn at the values it is checked at *)
CheckedMwcbDeclineLevelMessage ==
    { ZeroMwcbDeclineLevelMessage }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level1 = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level2 = one] : one \in Sample(8) }
        \cup { [ZeroMwcbDeclineLevelMessage EXCEPT !.level3 = one] : one \in Sample(8) }

(***************************************************************************)
(* Mwcb Breach Message: 9 bytes                                            *)
(***************************************************************************)

MwcbBreachMessage ==
    [ trackingNumber : Sample(2),
      timestamp      : Sample(6),
      breachedLevel  : Sample(1) ]

EncodeMwcbBreachMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.breachedLevel

DecodeMwcbBreachMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET breachedLevel == ReadBytes(timestamp.rest, 1) IN IF ~breachedLevel.ok THEN Fail ELSE
    Ok([ trackingNumber |-> trackingNumber.value,
         timestamp      |-> timestamp.value,
         breachedLevel  |-> breachedLevel.value ], breachedLevel.rest)

ZeroMwcbBreachMessage ==
    [ trackingNumber |-> [i \in 1 .. 2 |-> 0],
      timestamp      |-> [i \in 1 .. 6 |-> 0],
      breachedLevel  |-> [i \in 1 .. 1 |-> 0] ]

(* Mwcb Breach Message at zero, then each field in turn at the values it is checked at *)
CheckedMwcbBreachMessage ==
    { ZeroMwcbBreachMessage }
        \cup { [ZeroMwcbBreachMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroMwcbBreachMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroMwcbBreachMessage EXCEPT !.breachedLevel = one] : one \in Sample(1) }

(***************************************************************************)
(* Operational Halt Message: 18 bytes                                      *)
(***************************************************************************)

OperationalHaltMessage ==
    [ trackingNumber        : Sample(2),
      timestamp             : Sample(6),
      stock                 : Sample(8),
      marketCode            : Sample(1),
      operationalHaltAction : Sample(1) ]

EncodeOperationalHaltMessage(message) ==
    message.trackingNumber
        \o message.timestamp
        \o message.stock
        \o message.marketCode
        \o message.operationalHaltAction

DecodeOperationalHaltMessage(bytes) ==
    LET trackingNumber == ReadBytes(bytes, 2) IN IF ~trackingNumber.ok THEN Fail ELSE
    LET timestamp == ReadBytes(trackingNumber.rest, 6) IN IF ~timestamp.ok THEN Fail ELSE
    LET stock == ReadBytes(timestamp.rest, 8) IN IF ~stock.ok THEN Fail ELSE
    LET marketCode == ReadBytes(stock.rest, 1) IN IF ~marketCode.ok THEN Fail ELSE
    LET operationalHaltAction == ReadBytes(marketCode.rest, 1) IN IF ~operationalHaltAction.ok THEN Fail ELSE
    Ok([ trackingNumber        |-> trackingNumber.value,
         timestamp             |-> timestamp.value,
         stock                 |-> stock.value,
         marketCode            |-> marketCode.value,
         operationalHaltAction |-> operationalHaltAction.value ], operationalHaltAction.rest)

ZeroOperationalHaltMessage ==
    [ trackingNumber        |-> [i \in 1 .. 2 |-> 0],
      timestamp             |-> [i \in 1 .. 6 |-> 0],
      stock                 |-> [i \in 1 .. 8 |-> 0],
      marketCode            |-> [i \in 1 .. 1 |-> 0],
      operationalHaltAction |-> [i \in 1 .. 1 |-> 0] ]

(* Operational Halt Message at zero, then each field in turn at the values it is checked at *)
CheckedOperationalHaltMessage ==
    { ZeroOperationalHaltMessage }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.trackingNumber = one] : one \in Sample(2) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.timestamp = one] : one \in Sample(6) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.stock = one] : one \in Sample(8) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.marketCode = one] : one \in Sample(1) }
        \cup { [ZeroOperationalHaltMessage EXCEPT !.operationalHaltAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
TradeReportMessageCode == 84  \* "T"
NextSharesTradeReportMessageCode == 77  \* "M"
TradeCancelErrorMessageCode == 88  \* "X"
TradeCancelErrorForNextSharesMessageCode == 79  \* "O"
TradeCorrectionMessageCode == 67  \* "C"
TradeCorrectionForNextSharesMessageCode == 90  \* "Z"
TradingActionMessageCode == 72  \* "H"
RegShoShortSalePriceTestRestrictedIndicatorMessageCode == 89  \* "Y"
StockDirectoryMessageCode == 82  \* "R"
MwcbDeclineLevelMessageCode == 86  \* "V"
MwcbBreachMessageCode == 87  \* "W"
OperationalHaltMessageCode == 104  \* "h"

Payload ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {TradeReportMessageCode}, body : TradeReportMessage ]
        \cup [ tag : {NextSharesTradeReportMessageCode}, body : NextSharesTradeReportMessage ]
        \cup [ tag : {TradeCancelErrorMessageCode}, body : TradeCancelErrorMessage ]
        \cup [ tag : {TradeCancelErrorForNextSharesMessageCode}, body : TradeCancelErrorForNextSharesMessage ]
        \cup [ tag : {TradeCorrectionMessageCode}, body : TradeCorrectionMessage ]
        \cup [ tag : {TradeCorrectionForNextSharesMessageCode}, body : TradeCorrectionForNextSharesMessage ]
        \cup [ tag : {TradingActionMessageCode}, body : TradingActionMessage ]
        \cup [ tag : {RegShoShortSalePriceTestRestrictedIndicatorMessageCode}, body : RegShoShortSalePriceTestRestrictedIndicatorMessage ]
        \cup [ tag : {StockDirectoryMessageCode}, body : StockDirectoryMessage ]
        \cup [ tag : {MwcbDeclineLevelMessageCode}, body : MwcbDeclineLevelMessage ]
        \cup [ tag : {MwcbBreachMessageCode}, body : MwcbBreachMessage ]
        \cup [ tag : {OperationalHaltMessageCode}, body : OperationalHaltMessage ]

EncodePayload(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = TradeReportMessageCode -> EncodeTradeReportMessage(message.body)
      [] message.tag = NextSharesTradeReportMessageCode -> EncodeNextSharesTradeReportMessage(message.body)
      [] message.tag = TradeCancelErrorMessageCode -> EncodeTradeCancelErrorMessage(message.body)
      [] message.tag = TradeCancelErrorForNextSharesMessageCode -> EncodeTradeCancelErrorForNextSharesMessage(message.body)
      [] message.tag = TradeCorrectionMessageCode -> EncodeTradeCorrectionMessage(message.body)
      [] message.tag = TradeCorrectionForNextSharesMessageCode -> EncodeTradeCorrectionForNextSharesMessage(message.body)
      [] message.tag = TradingActionMessageCode -> EncodeTradingActionMessage(message.body)
      [] message.tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message.body)
      [] message.tag = StockDirectoryMessageCode -> EncodeStockDirectoryMessage(message.body)
      [] message.tag = MwcbDeclineLevelMessageCode -> EncodeMwcbDeclineLevelMessage(message.body)
      [] message.tag = MwcbBreachMessageCode -> EncodeMwcbBreachMessage(message.body)
      [] message.tag = OperationalHaltMessageCode -> EncodeOperationalHaltMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = TradeReportMessageCode -> DecodeTradeReportMessage(bytes)
              [] tag = NextSharesTradeReportMessageCode -> DecodeNextSharesTradeReportMessage(bytes)
              [] tag = TradeCancelErrorMessageCode -> DecodeTradeCancelErrorMessage(bytes)
              [] tag = TradeCancelErrorForNextSharesMessageCode -> DecodeTradeCancelErrorForNextSharesMessage(bytes)
              [] tag = TradeCorrectionMessageCode -> DecodeTradeCorrectionMessage(bytes)
              [] tag = TradeCorrectionForNextSharesMessageCode -> DecodeTradeCorrectionForNextSharesMessage(bytes)
              [] tag = TradingActionMessageCode -> DecodeTradingActionMessage(bytes)
              [] tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes)
              [] tag = StockDirectoryMessageCode -> DecodeStockDirectoryMessage(bytes)
              [] tag = MwcbDeclineLevelMessageCode -> DecodeMwcbDeclineLevelMessage(bytes)
              [] tag = MwcbBreachMessageCode -> DecodeMwcbBreachMessage(bytes)
              [] tag = OperationalHaltMessageCode -> DecodeOperationalHaltMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> TradeReportMessageCode, body |-> one] : one \in CheckedTradeReportMessage }
        \cup { [tag |-> NextSharesTradeReportMessageCode, body |-> one] : one \in CheckedNextSharesTradeReportMessage }
        \cup { [tag |-> TradeCancelErrorMessageCode, body |-> one] : one \in CheckedTradeCancelErrorMessage }
        \cup { [tag |-> TradeCancelErrorForNextSharesMessageCode, body |-> one] : one \in CheckedTradeCancelErrorForNextSharesMessage }
        \cup { [tag |-> TradeCorrectionMessageCode, body |-> one] : one \in CheckedTradeCorrectionMessage }
        \cup { [tag |-> TradeCorrectionForNextSharesMessageCode, body |-> one] : one \in CheckedTradeCorrectionForNextSharesMessage }
        \cup { [tag |-> TradingActionMessageCode, body |-> one] : one \in CheckedTradingActionMessage }
        \cup { [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> one] : one \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [tag |-> StockDirectoryMessageCode, body |-> one] : one \in CheckedStockDirectoryMessage }
        \cup { [tag |-> MwcbDeclineLevelMessageCode, body |-> one] : one \in CheckedMwcbDeclineLevelMessage }
        \cup { [tag |-> MwcbBreachMessageCode, body |-> one] : one \in CheckedMwcbBreachMessage }
        \cup { [tag |-> OperationalHaltMessageCode, body |-> one] : one \in CheckedOperationalHaltMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ payload : Payload ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o EncodePayload(message.payload)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeReportMessageCode, body |-> ZeroTradeReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> NextSharesTradeReportMessageCode, body |-> ZeroNextSharesTradeReportMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCancelErrorMessageCode, body |-> ZeroTradeCancelErrorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCancelErrorForNextSharesMessageCode, body |-> ZeroTradeCancelErrorForNextSharesMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCorrectionMessageCode, body |-> ZeroTradeCorrectionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeCorrectionForNextSharesMessageCode, body |-> ZeroTradeCorrectionForNextSharesMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingActionMessageCode, body |-> ZeroTradingActionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> StockDirectoryMessageCode, body |-> ZeroStockDirectoryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MwcbDeclineLevelMessageCode, body |-> ZeroMwcbDeclineLevelMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> MwcbBreachMessageCode, body |-> ZeroMwcbBreachMessage]],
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

(* Every Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeReportMessage ==
    \A message \in CheckedTradeReportMessage :
        LET read == DecodeTradeReportMessage(EncodeTradeReportMessage(message))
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

(* Every Trade Cancel Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelErrorMessage ==
    \A message \in CheckedTradeCancelErrorMessage :
        LET read == DecodeTradeCancelErrorMessage(EncodeTradeCancelErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancel Error For Next Shares Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelErrorForNextSharesMessage ==
    \A message \in CheckedTradeCancelErrorForNextSharesMessage :
        LET read == DecodeTradeCancelErrorForNextSharesMessage(EncodeTradeCancelErrorForNextSharesMessage(message))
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

(* Every Trade Correction For Next Shares Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCorrectionForNextSharesMessage ==
    \A message \in CheckedTradeCorrectionForNextSharesMessage :
        LET read == DecodeTradeCorrectionForNextSharesMessage(EncodeTradeCorrectionForNextSharesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingActionMessage ==
    \A message \in CheckedTradingActionMessage :
        LET read == DecodeTradingActionMessage(EncodeTradingActionMessage(message))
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

(* Every Mwcb Decline Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMwcbDeclineLevelMessage ==
    \A message \in CheckedMwcbDeclineLevelMessage :
        LET read == DecodeMwcbDeclineLevelMessage(EncodeMwcbDeclineLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mwcb Breach Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMwcbBreachMessage ==
    \A message \in CheckedMwcbBreachMessage :
        LET read == DecodeMwcbBreachMessage(EncodeMwcbBreachMessage(message))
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
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     eventCode      |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* System Event Message writes every byte where the model places it, and reads it from there *)
LayoutSystemEventMessage ==
    \A at \in DOMAIN LaidSystemEventMessage :
        LET laid == LaidSystemEventMessage[at]
            read == DecodeSystemEventMessage(laid.sent)
        IN  /\ EncodeSystemEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessage ==
    << [ value |-> [ trackingNumber              |-> Placed(1, 2),
                     timestamp                   |-> Placed(3, 6),
                     marketCenterIdentifier      |-> Placed(9, 1),
                     issueSymbol                 |-> Placed(10, 8),
                     securityClass               |-> Placed(18, 1),
                     tradeControlNumber          |-> Placed(19, 10),
                     tradePrice                  |-> Placed(29, 4),
                     tradeSize                   |-> Placed(33, 4),
                     saleConditionModifierLevel1 |-> Placed(37, 1),
                     saleConditionModifierLevel2 |-> Placed(38, 1),
                     saleConditionModifierLevel3 |-> Placed(39, 1),
                     saleConditionModifierLevel4 |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessage ==
    \A at \in DOMAIN LaidTradeReportMessage :
        LET laid == LaidTradeReportMessage[at]
            read == DecodeTradeReportMessage(laid.sent)
        IN  /\ EncodeTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Next Shares Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNextSharesTradeReportMessage ==
    << [ value |-> [ trackingNumber              |-> Placed(1, 2),
                     timestamp                   |-> Placed(3, 6),
                     marketCenterIdentifier      |-> Placed(9, 1),
                     nextSharesSymbol            |-> Placed(10, 8),
                     securityClass               |-> Placed(18, 1),
                     tradeControlNumber          |-> Placed(19, 10),
                     proxyPrice                  |-> Placed(29, 4),
                     tradeSize                   |-> Placed(33, 4),
                     navPremiumDiscountAmount    |-> Placed(37, 4),
                     saleConditionModifierLevel1 |-> Placed(41, 1),
                     saleConditionModifierLevel2 |-> Placed(42, 1),
                     saleConditionModifierLevel3 |-> Placed(43, 1),
                     saleConditionModifierLevel4 |-> Placed(44, 1) ],
         sent  |-> Placed(1, 44) ] >>

(* Next Shares Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutNextSharesTradeReportMessage ==
    \A at \in DOMAIN LaidNextSharesTradeReportMessage :
        LET laid == LaidNextSharesTradeReportMessage[at]
            read == DecodeNextSharesTradeReportMessage(laid.sent)
        IN  /\ EncodeNextSharesTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelErrorMessage ==
    << [ value |-> [ trackingNumber                |-> Placed(1, 2),
                     timestamp                     |-> Placed(3, 6),
                     marketCenterIdentifier        |-> Placed(9, 1),
                     issueSymbol                   |-> Placed(10, 8),
                     securityClass                 |-> Placed(18, 1),
                     originalTradeControlNumber    |-> Placed(19, 10),
                     originalTradePrice            |-> Placed(29, 4),
                     originalTradeSize             |-> Placed(33, 4),
                     originalSaleConditionModifier |-> Placed(37, 4) ],
         sent  |-> Placed(1, 40) ] >>

(* Trade Cancel Error Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelErrorMessage ==
    \A at \in DOMAIN LaidTradeCancelErrorMessage :
        LET laid == LaidTradeCancelErrorMessage[at]
            read == DecodeTradeCancelErrorMessage(laid.sent)
        IN  /\ EncodeTradeCancelErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Error For Next Shares Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelErrorForNextSharesMessage ==
    << [ value |-> [ trackingNumber                   |-> Placed(1, 2),
                     timestamp                        |-> Placed(3, 6),
                     marketCenterIdentifier           |-> Placed(9, 1),
                     issueSymbol                      |-> Placed(10, 8),
                     securityClass                    |-> Placed(18, 1),
                     originalTradeControlNumber       |-> Placed(19, 10),
                     originalTradePrice               |-> Placed(29, 4),
                     originalNavPremiumDiscountAmount |-> Placed(33, 4),
                     originalTradeSize                |-> Placed(37, 4),
                     originalSaleConditionModifier    |-> Placed(41, 4) ],
         sent  |-> Placed(1, 44) ] >>

(* Trade Cancel Error For Next Shares Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelErrorForNextSharesMessage ==
    \A at \in DOMAIN LaidTradeCancelErrorForNextSharesMessage :
        LET laid == LaidTradeCancelErrorForNextSharesMessage[at]
            read == DecodeTradeCancelErrorForNextSharesMessage(laid.sent)
        IN  /\ EncodeTradeCancelErrorForNextSharesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionMessage ==
    << [ value |-> [ trackingNumber                 |-> Placed(1, 2),
                     timestamp                      |-> Placed(3, 6),
                     marketCenterIdentifier         |-> Placed(9, 1),
                     issueSymbol                    |-> Placed(10, 8),
                     securityClass                  |-> Placed(18, 1),
                     originalTradeControlNumber     |-> Placed(19, 10),
                     originalTradePrice             |-> Placed(29, 4),
                     originalTradeSize              |-> Placed(33, 4),
                     originalSaleConditionModifier  |-> Placed(37, 4),
                     correctedTradeControlNumber    |-> Placed(41, 10),
                     correctedTradePrice            |-> Placed(51, 4),
                     correctedTradeSize             |-> Placed(55, 4),
                     correctedSaleConditionModifier |-> Placed(59, 4) ],
         sent  |-> Placed(1, 62) ] >>

(* Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionMessage ==
    \A at \in DOMAIN LaidTradeCorrectionMessage :
        LET laid == LaidTradeCorrectionMessage[at]
            read == DecodeTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correction For Next Shares Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectionForNextSharesMessage ==
    << [ value |-> [ trackingNumber                    |-> Placed(1, 2),
                     timestamp                         |-> Placed(3, 6),
                     marketCenterIdentifier            |-> Placed(9, 1),
                     issueSymbol                       |-> Placed(10, 8),
                     securityClass                     |-> Placed(18, 1),
                     originalTradeControlNumber        |-> Placed(19, 10),
                     originalTradePrice                |-> Placed(29, 4),
                     originalNavPremiumDiscountAmount  |-> Placed(33, 4),
                     originalTradeSize                 |-> Placed(37, 4),
                     originalSaleConditionModifier     |-> Placed(41, 4),
                     correctedTradeControlNumber       |-> Placed(45, 10),
                     correctedTradePrice               |-> Placed(55, 4),
                     correctedNavPremiumDiscountAmount |-> Placed(59, 4),
                     correctedTradeSize                |-> Placed(63, 4),
                     correctedSaleConditionModifier    |-> Placed(67, 4) ],
         sent  |-> Placed(1, 70) ] >>

(* Trade Correction For Next Shares Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectionForNextSharesMessage ==
    \A at \in DOMAIN LaidTradeCorrectionForNextSharesMessage :
        LET laid == LaidTradeCorrectionForNextSharesMessage[at]
            read == DecodeTradeCorrectionForNextSharesMessage(laid.sent)
        IN  /\ EncodeTradeCorrectionForNextSharesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingActionMessage ==
    << [ value |-> [ trackingNumber      |-> Placed(1, 2),
                     timestamp           |-> Placed(3, 6),
                     issueSymbol         |-> Placed(9, 8),
                     securityClass       |-> Placed(17, 1),
                     currentTradingState |-> Placed(18, 1),
                     tradingActionReason |-> Placed(19, 4) ],
         sent  |-> Placed(1, 22) ] >>

(* Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutTradingActionMessage ==
    \A at \in DOMAIN LaidTradingActionMessage :
        LET laid == LaidTradingActionMessage[at]
            read == DecodeTradingActionMessage(laid.sent)
        IN  /\ EncodeTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     stock          |-> Placed(9, 8),
                     regShoAction   |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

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
    << [ value |-> [ trackingNumber              |-> Placed(1, 2),
                     timestamp                   |-> Placed(3, 6),
                     stock                       |-> Placed(9, 8),
                     marketCategory              |-> Placed(17, 1),
                     financialStatusIndicator    |-> Placed(18, 1),
                     roundLotSize                |-> Placed(19, 4),
                     roundLotsOnly               |-> Placed(23, 1),
                     issueClassification         |-> Placed(24, 1),
                     issueSubType                |-> Placed(25, 2),
                     authenticity                |-> Placed(27, 1),
                     shortSaleThresholdIndicator |-> Placed(28, 1),
                     ipoFlag                     |-> Placed(29, 1),
                     luldReferencePriceTier      |-> Placed(30, 1),
                     etpFlag                     |-> Placed(31, 1),
                     etpLeverageFactor           |-> Placed(32, 4),
                     inverseIndicator            |-> Placed(36, 1) ],
         sent  |-> Placed(1, 36) ] >>

(* Stock Directory Message writes every byte where the model places it, and reads it from there *)
LayoutStockDirectoryMessage ==
    \A at \in DOMAIN LaidStockDirectoryMessage :
        LET laid == LaidStockDirectoryMessage[at]
            read == DecodeStockDirectoryMessage(laid.sent)
        IN  /\ EncodeStockDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mwcb Decline Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMwcbDeclineLevelMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     level1         |-> Placed(9, 8),
                     level2         |-> Placed(17, 8),
                     level3         |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Mwcb Decline Level Message writes every byte where the model places it, and reads it from there *)
LayoutMwcbDeclineLevelMessage ==
    \A at \in DOMAIN LaidMwcbDeclineLevelMessage :
        LET laid == LaidMwcbDeclineLevelMessage[at]
            read == DecodeMwcbDeclineLevelMessage(laid.sent)
        IN  /\ EncodeMwcbDeclineLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mwcb Breach Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMwcbBreachMessage ==
    << [ value |-> [ trackingNumber |-> Placed(1, 2),
                     timestamp      |-> Placed(3, 6),
                     breachedLevel  |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Mwcb Breach Message writes every byte where the model places it, and reads it from there *)
LayoutMwcbBreachMessage ==
    \A at \in DOMAIN LaidMwcbBreachMessage :
        LET laid == LaidMwcbBreachMessage[at]
            read == DecodeMwcbBreachMessage(laid.sent)
        IN  /\ EncodeMwcbBreachMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Operational Halt Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOperationalHaltMessage ==
    << [ value |-> [ trackingNumber        |-> Placed(1, 2),
                     timestamp             |-> Placed(3, 6),
                     stock                 |-> Placed(9, 8),
                     marketCode            |-> Placed(17, 1),
                     operationalHaltAction |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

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
    << [ value |-> [ payload |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<0, 10, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeReportMessageCode, body |-> LaidTradeReportMessage[1].value] ],
         sent  |-> <<0, 41, 84>> \o LaidTradeReportMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> NextSharesTradeReportMessageCode, body |-> LaidNextSharesTradeReportMessage[1].value] ],
         sent  |-> <<0, 45, 77>> \o LaidNextSharesTradeReportMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeCancelErrorMessageCode, body |-> LaidTradeCancelErrorMessage[1].value] ],
         sent  |-> <<0, 41, 88>> \o LaidTradeCancelErrorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeCancelErrorForNextSharesMessageCode, body |-> LaidTradeCancelErrorForNextSharesMessage[1].value] ],
         sent  |-> <<0, 45, 79>> \o LaidTradeCancelErrorForNextSharesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeCorrectionMessageCode, body |-> LaidTradeCorrectionMessage[1].value] ],
         sent  |-> <<0, 63, 67>> \o LaidTradeCorrectionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradeCorrectionForNextSharesMessageCode, body |-> LaidTradeCorrectionForNextSharesMessage[1].value] ],
         sent  |-> <<0, 71, 90>> \o LaidTradeCorrectionForNextSharesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingActionMessageCode, body |-> LaidTradingActionMessage[1].value] ],
         sent  |-> <<0, 23, 72>> \o LaidTradingActionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].value] ],
         sent  |-> <<0, 18, 89>> \o LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> StockDirectoryMessageCode, body |-> LaidStockDirectoryMessage[1].value] ],
         sent  |-> <<0, 37, 82>> \o LaidStockDirectoryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MwcbDeclineLevelMessageCode, body |-> LaidMwcbDeclineLevelMessage[1].value] ],
         sent  |-> <<0, 33, 86>> \o LaidMwcbDeclineLevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MwcbBreachMessageCode, body |-> LaidMwcbBreachMessage[1].value] ],
         sent  |-> <<0, 10, 87>> \o LaidMwcbBreachMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OperationalHaltMessageCode, body |-> LaidOperationalHaltMessage[1].value] ],
         sent  |-> <<0, 19, 104>> \o LaidOperationalHaltMessage[1].sent ] >>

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

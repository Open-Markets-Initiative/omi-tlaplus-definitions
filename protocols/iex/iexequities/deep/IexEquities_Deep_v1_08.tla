---------------------- MODULE IexEquities_Deep_v1_08 -----------------------
(***************************************************************************)
(* Investors Exchange Depth Of Book v1.08                                  *)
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
    [ systemEvent : Sample(1),
      timestamp   : Sample(8) ]

EncodeSystemEventMessage(message) ==
    message.systemEvent
        \o message.timestamp

DecodeSystemEventMessage(bytes) ==
    LET systemEvent == ReadBytes(bytes, 1) IN IF ~systemEvent.ok THEN Fail ELSE
    LET timestamp == ReadBytes(systemEvent.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    Ok([ systemEvent |-> systemEvent.value,
         timestamp   |-> timestamp.value ], timestamp.rest)

ZeroSystemEventMessage ==
    [ systemEvent |-> [i \in 1 .. 1 |-> 0],
      timestamp   |-> [i \in 1 .. 8 |-> 0] ]

(* System Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSystemEventMessage ==
    { ZeroSystemEventMessage }
        \cup { [ZeroSystemEventMessage EXCEPT !.systemEvent = one] : one \in Sample(1) }
        \cup { [ZeroSystemEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Security Directory Message: 30 bytes                                    *)
(***************************************************************************)

SecurityDirectoryMessage ==
    [ securityDirectoryFlags : Sample(1),
      timestamp              : Sample(8),
      symbol                 : Sample(8),
      roundLotSize           : Sample(4),
      adjustedPocPrice       : Sample(8),
      luldTier               : Sample(1) ]

EncodeSecurityDirectoryMessage(message) ==
    message.securityDirectoryFlags
        \o message.timestamp
        \o message.symbol
        \o message.roundLotSize
        \o message.adjustedPocPrice
        \o message.luldTier

DecodeSecurityDirectoryMessage(bytes) ==
    LET securityDirectoryFlags == ReadBytes(bytes, 1) IN IF ~securityDirectoryFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(securityDirectoryFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(symbol.rest, 4) IN IF ~roundLotSize.ok THEN Fail ELSE
    LET adjustedPocPrice == ReadBytes(roundLotSize.rest, 8) IN IF ~adjustedPocPrice.ok THEN Fail ELSE
    LET luldTier == ReadBytes(adjustedPocPrice.rest, 1) IN IF ~luldTier.ok THEN Fail ELSE
    Ok([ securityDirectoryFlags |-> securityDirectoryFlags.value,
         timestamp              |-> timestamp.value,
         symbol                 |-> symbol.value,
         roundLotSize           |-> roundLotSize.value,
         adjustedPocPrice       |-> adjustedPocPrice.value,
         luldTier               |-> luldTier.value ], luldTier.rest)

ZeroSecurityDirectoryMessage ==
    [ securityDirectoryFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp              |-> [i \in 1 .. 8 |-> 0],
      symbol                 |-> [i \in 1 .. 8 |-> 0],
      roundLotSize           |-> [i \in 1 .. 4 |-> 0],
      adjustedPocPrice       |-> [i \in 1 .. 8 |-> 0],
      luldTier               |-> [i \in 1 .. 1 |-> 0] ]

(* Security Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDirectoryMessage ==
    { ZeroSecurityDirectoryMessage }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.securityDirectoryFlags = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.roundLotSize = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.adjustedPocPrice = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDirectoryMessage EXCEPT !.luldTier = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Status Message: 21 bytes                                        *)
(***************************************************************************)

TradingStatusMessage ==
    [ tradingStatus : Sample(1),
      timestamp     : Sample(8),
      symbol        : Sample(8),
      reason        : Sample(4) ]

EncodeTradingStatusMessage(message) ==
    message.tradingStatus
        \o message.timestamp
        \o message.symbol
        \o message.reason

DecodeTradingStatusMessage(bytes) ==
    LET tradingStatus == ReadBytes(bytes, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET timestamp == ReadBytes(tradingStatus.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET reason == ReadBytes(symbol.rest, 4) IN IF ~reason.ok THEN Fail ELSE
    Ok([ tradingStatus |-> tradingStatus.value,
         timestamp     |-> timestamp.value,
         symbol        |-> symbol.value,
         reason        |-> reason.value ], reason.rest)

ZeroTradingStatusMessage ==
    [ tradingStatus |-> [i \in 1 .. 1 |-> 0],
      timestamp     |-> [i \in 1 .. 8 |-> 0],
      symbol        |-> [i \in 1 .. 8 |-> 0],
      reason        |-> [i \in 1 .. 4 |-> 0] ]

(* Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingStatusMessage ==
    { ZeroTradingStatusMessage }
        \cup { [ZeroTradingStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.reason = one] : one \in Sample(4) }

(***************************************************************************)
(* Retail Liquidity Indicator Message: 17 bytes                            *)
(***************************************************************************)

RetailLiquidityIndicatorMessage ==
    [ retailLiquidityIndicator : Sample(1),
      timestamp                : Sample(8),
      symbol                   : Sample(8) ]

EncodeRetailLiquidityIndicatorMessage(message) ==
    message.retailLiquidityIndicator
        \o message.timestamp
        \o message.symbol

DecodeRetailLiquidityIndicatorMessage(bytes) ==
    LET retailLiquidityIndicator == ReadBytes(bytes, 1) IN IF ~retailLiquidityIndicator.ok THEN Fail ELSE
    LET timestamp == ReadBytes(retailLiquidityIndicator.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ retailLiquidityIndicator |-> retailLiquidityIndicator.value,
         timestamp                |-> timestamp.value,
         symbol                   |-> symbol.value ], symbol.rest)

ZeroRetailLiquidityIndicatorMessage ==
    [ retailLiquidityIndicator |-> [i \in 1 .. 1 |-> 0],
      timestamp                |-> [i \in 1 .. 8 |-> 0],
      symbol                   |-> [i \in 1 .. 8 |-> 0] ]

(* Retail Liquidity Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRetailLiquidityIndicatorMessage ==
    { ZeroRetailLiquidityIndicatorMessage }
        \cup { [ZeroRetailLiquidityIndicatorMessage EXCEPT !.retailLiquidityIndicator = one] : one \in Sample(1) }
        \cup { [ZeroRetailLiquidityIndicatorMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroRetailLiquidityIndicatorMessage EXCEPT !.symbol = one] : one \in Sample(8) }

(***************************************************************************)
(* Operational Halt Status Message: 17 bytes                               *)
(***************************************************************************)

OperationalHaltStatusMessage ==
    [ operationalHaltStatus : Sample(1),
      timestamp             : Sample(8),
      symbol                : Sample(8) ]

EncodeOperationalHaltStatusMessage(message) ==
    message.operationalHaltStatus
        \o message.timestamp
        \o message.symbol

DecodeOperationalHaltStatusMessage(bytes) ==
    LET operationalHaltStatus == ReadBytes(bytes, 1) IN IF ~operationalHaltStatus.ok THEN Fail ELSE
    LET timestamp == ReadBytes(operationalHaltStatus.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ operationalHaltStatus |-> operationalHaltStatus.value,
         timestamp             |-> timestamp.value,
         symbol                |-> symbol.value ], symbol.rest)

ZeroOperationalHaltStatusMessage ==
    [ operationalHaltStatus |-> [i \in 1 .. 1 |-> 0],
      timestamp             |-> [i \in 1 .. 8 |-> 0],
      symbol                |-> [i \in 1 .. 8 |-> 0] ]

(* Operational Halt Status Message at zero, then each field in turn at the values it is checked at *)
CheckedOperationalHaltStatusMessage ==
    { ZeroOperationalHaltStatusMessage }
        \cup { [ZeroOperationalHaltStatusMessage EXCEPT !.operationalHaltStatus = one] : one \in Sample(1) }
        \cup { [ZeroOperationalHaltStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOperationalHaltStatusMessage EXCEPT !.symbol = one] : one \in Sample(8) }

(***************************************************************************)
(* Short Sale Price Test Status Message: 18 bytes                          *)
(***************************************************************************)

ShortSalePriceTestStatusMessage ==
    [ shortSalePriceTestStatus : Sample(1),
      timestamp                : Sample(8),
      symbol                   : Sample(8),
      detail                   : Sample(1) ]

EncodeShortSalePriceTestStatusMessage(message) ==
    message.shortSalePriceTestStatus
        \o message.timestamp
        \o message.symbol
        \o message.detail

DecodeShortSalePriceTestStatusMessage(bytes) ==
    LET shortSalePriceTestStatus == ReadBytes(bytes, 1) IN IF ~shortSalePriceTestStatus.ok THEN Fail ELSE
    LET timestamp == ReadBytes(shortSalePriceTestStatus.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET detail == ReadBytes(symbol.rest, 1) IN IF ~detail.ok THEN Fail ELSE
    Ok([ shortSalePriceTestStatus |-> shortSalePriceTestStatus.value,
         timestamp                |-> timestamp.value,
         symbol                   |-> symbol.value,
         detail                   |-> detail.value ], detail.rest)

ZeroShortSalePriceTestStatusMessage ==
    [ shortSalePriceTestStatus |-> [i \in 1 .. 1 |-> 0],
      timestamp                |-> [i \in 1 .. 8 |-> 0],
      symbol                   |-> [i \in 1 .. 8 |-> 0],
      detail                   |-> [i \in 1 .. 1 |-> 0] ]

(* Short Sale Price Test Status Message at zero, then each field in turn at the values it is checked at *)
CheckedShortSalePriceTestStatusMessage ==
    { ZeroShortSalePriceTestStatusMessage }
        \cup { [ZeroShortSalePriceTestStatusMessage EXCEPT !.shortSalePriceTestStatus = one] : one \in Sample(1) }
        \cup { [ZeroShortSalePriceTestStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroShortSalePriceTestStatusMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroShortSalePriceTestStatusMessage EXCEPT !.detail = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Event Message: 17 bytes                                        *)
(***************************************************************************)

SecurityEventMessage ==
    [ securityEvent : Sample(1),
      timestamp     : Sample(8),
      symbol        : Sample(8) ]

EncodeSecurityEventMessage(message) ==
    message.securityEvent
        \o message.timestamp
        \o message.symbol

DecodeSecurityEventMessage(bytes) ==
    LET securityEvent == ReadBytes(bytes, 1) IN IF ~securityEvent.ok THEN Fail ELSE
    LET timestamp == ReadBytes(securityEvent.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ securityEvent |-> securityEvent.value,
         timestamp     |-> timestamp.value,
         symbol        |-> symbol.value ], symbol.rest)

ZeroSecurityEventMessage ==
    [ securityEvent |-> [i \in 1 .. 1 |-> 0],
      timestamp     |-> [i \in 1 .. 8 |-> 0],
      symbol        |-> [i \in 1 .. 8 |-> 0] ]

(* Security Event Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityEventMessage ==
    { ZeroSecurityEventMessage }
        \cup { [ZeroSecurityEventMessage EXCEPT !.securityEvent = one] : one \in Sample(1) }
        \cup { [ZeroSecurityEventMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityEventMessage EXCEPT !.symbol = one] : one \in Sample(8) }

(***************************************************************************)
(* Price Level Buy Update Message: 29 bytes                                *)
(***************************************************************************)

PriceLevelBuyUpdateMessage ==
    [ eventFlags : Sample(1),
      timestamp  : Sample(8),
      symbol     : Sample(8),
      size       : Sample(4),
      price      : Sample(8) ]

EncodePriceLevelBuyUpdateMessage(message) ==
    message.eventFlags
        \o message.timestamp
        \o message.symbol
        \o message.size
        \o message.price

DecodePriceLevelBuyUpdateMessage(bytes) ==
    LET eventFlags == ReadBytes(bytes, 1) IN IF ~eventFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(eventFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET size == ReadBytes(symbol.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ eventFlags |-> eventFlags.value,
         timestamp  |-> timestamp.value,
         symbol     |-> symbol.value,
         size       |-> size.value,
         price      |-> price.value ], price.rest)

ZeroPriceLevelBuyUpdateMessage ==
    [ eventFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp  |-> [i \in 1 .. 8 |-> 0],
      symbol     |-> [i \in 1 .. 8 |-> 0],
      size       |-> [i \in 1 .. 4 |-> 0],
      price      |-> [i \in 1 .. 8 |-> 0] ]

(* Price Level Buy Update Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceLevelBuyUpdateMessage ==
    { ZeroPriceLevelBuyUpdateMessage }
        \cup { [ZeroPriceLevelBuyUpdateMessage EXCEPT !.eventFlags = one] : one \in Sample(1) }
        \cup { [ZeroPriceLevelBuyUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroPriceLevelBuyUpdateMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroPriceLevelBuyUpdateMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroPriceLevelBuyUpdateMessage EXCEPT !.price = one] : one \in Sample(8) }

(***************************************************************************)
(* Price Level Sell Update Message: 29 bytes                               *)
(***************************************************************************)

PriceLevelSellUpdateMessage ==
    [ eventFlags : Sample(1),
      timestamp  : Sample(8),
      symbol     : Sample(8),
      size       : Sample(4),
      price      : Sample(8) ]

EncodePriceLevelSellUpdateMessage(message) ==
    message.eventFlags
        \o message.timestamp
        \o message.symbol
        \o message.size
        \o message.price

DecodePriceLevelSellUpdateMessage(bytes) ==
    LET eventFlags == ReadBytes(bytes, 1) IN IF ~eventFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(eventFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET size == ReadBytes(symbol.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    Ok([ eventFlags |-> eventFlags.value,
         timestamp  |-> timestamp.value,
         symbol     |-> symbol.value,
         size       |-> size.value,
         price      |-> price.value ], price.rest)

ZeroPriceLevelSellUpdateMessage ==
    [ eventFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp  |-> [i \in 1 .. 8 |-> 0],
      symbol     |-> [i \in 1 .. 8 |-> 0],
      size       |-> [i \in 1 .. 4 |-> 0],
      price      |-> [i \in 1 .. 8 |-> 0] ]

(* Price Level Sell Update Message at zero, then each field in turn at the values it is checked at *)
CheckedPriceLevelSellUpdateMessage ==
    { ZeroPriceLevelSellUpdateMessage }
        \cup { [ZeroPriceLevelSellUpdateMessage EXCEPT !.eventFlags = one] : one \in Sample(1) }
        \cup { [ZeroPriceLevelSellUpdateMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroPriceLevelSellUpdateMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroPriceLevelSellUpdateMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroPriceLevelSellUpdateMessage EXCEPT !.price = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Report Message: 37 bytes                                          *)
(***************************************************************************)

TradeReportMessage ==
    [ saleConditionFlags : Sample(1),
      timestamp          : Sample(8),
      symbol             : Sample(8),
      size               : Sample(4),
      price              : Sample(8),
      tradeId            : Sample(8) ]

EncodeTradeReportMessage(message) ==
    message.saleConditionFlags
        \o message.timestamp
        \o message.symbol
        \o message.size
        \o message.price
        \o message.tradeId

DecodeTradeReportMessage(bytes) ==
    LET saleConditionFlags == ReadBytes(bytes, 1) IN IF ~saleConditionFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(saleConditionFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET size == ReadBytes(symbol.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET tradeId == ReadBytes(price.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    Ok([ saleConditionFlags |-> saleConditionFlags.value,
         timestamp          |-> timestamp.value,
         symbol             |-> symbol.value,
         size               |-> size.value,
         price              |-> price.value,
         tradeId            |-> tradeId.value ], tradeId.rest)

ZeroTradeReportMessage ==
    [ saleConditionFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      size               |-> [i \in 1 .. 4 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      tradeId            |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessage ==
    { ZeroTradeReportMessage }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleConditionFlags = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeId = one] : one \in Sample(8) }

(***************************************************************************)
(* Official Price Message: 25 bytes                                        *)
(***************************************************************************)

OfficialPriceMessage ==
    [ priceType     : Sample(1),
      timestamp     : Sample(8),
      symbol        : Sample(8),
      officialPrice : Sample(8) ]

EncodeOfficialPriceMessage(message) ==
    message.priceType
        \o message.timestamp
        \o message.symbol
        \o message.officialPrice

DecodeOfficialPriceMessage(bytes) ==
    LET priceType == ReadBytes(bytes, 1) IN IF ~priceType.ok THEN Fail ELSE
    LET timestamp == ReadBytes(priceType.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET officialPrice == ReadBytes(symbol.rest, 8) IN IF ~officialPrice.ok THEN Fail ELSE
    Ok([ priceType     |-> priceType.value,
         timestamp     |-> timestamp.value,
         symbol        |-> symbol.value,
         officialPrice |-> officialPrice.value ], officialPrice.rest)

ZeroOfficialPriceMessage ==
    [ priceType     |-> [i \in 1 .. 1 |-> 0],
      timestamp     |-> [i \in 1 .. 8 |-> 0],
      symbol        |-> [i \in 1 .. 8 |-> 0],
      officialPrice |-> [i \in 1 .. 8 |-> 0] ]

(* Official Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOfficialPriceMessage ==
    { ZeroOfficialPriceMessage }
        \cup { [ZeroOfficialPriceMessage EXCEPT !.priceType = one] : one \in Sample(1) }
        \cup { [ZeroOfficialPriceMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOfficialPriceMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroOfficialPriceMessage EXCEPT !.officialPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Trade Break Message: 37 bytes                                           *)
(***************************************************************************)

TradeBreakMessage ==
    [ saleConditionFlags : Sample(1),
      timestamp          : Sample(8),
      symbol             : Sample(8),
      size               : Sample(4),
      price              : Sample(8),
      tradeId            : Sample(8) ]

EncodeTradeBreakMessage(message) ==
    message.saleConditionFlags
        \o message.timestamp
        \o message.symbol
        \o message.size
        \o message.price
        \o message.tradeId

DecodeTradeBreakMessage(bytes) ==
    LET saleConditionFlags == ReadBytes(bytes, 1) IN IF ~saleConditionFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(saleConditionFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET size == ReadBytes(symbol.rest, 4) IN IF ~size.ok THEN Fail ELSE
    LET price == ReadBytes(size.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET tradeId == ReadBytes(price.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    Ok([ saleConditionFlags |-> saleConditionFlags.value,
         timestamp          |-> timestamp.value,
         symbol             |-> symbol.value,
         size               |-> size.value,
         price              |-> price.value,
         tradeId            |-> tradeId.value ], tradeId.rest)

ZeroTradeBreakMessage ==
    [ saleConditionFlags |-> [i \in 1 .. 1 |-> 0],
      timestamp          |-> [i \in 1 .. 8 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      size               |-> [i \in 1 .. 4 |-> 0],
      price              |-> [i \in 1 .. 8 |-> 0],
      tradeId            |-> [i \in 1 .. 8 |-> 0] ]

(* Trade Break Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeBreakMessage ==
    { ZeroTradeBreakMessage }
        \cup { [ZeroTradeBreakMessage EXCEPT !.saleConditionFlags = one] : one \in Sample(1) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.size = one] : one \in Sample(4) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroTradeBreakMessage EXCEPT !.tradeId = one] : one \in Sample(8) }

(***************************************************************************)
(* Auction Information Message: 79 bytes                                   *)
(***************************************************************************)

AuctionInformationMessage ==
    [ auctionType              : Sample(1),
      timestamp                : Sample(8),
      symbol                   : Sample(8),
      pairedShares             : Sample(4),
      referencePrice           : Sample(8),
      indicativeClearingPrice  : Sample(8),
      imbalanceShares          : Sample(4),
      imbalanceSide            : Sample(1),
      extensionNumber          : Sample(1),
      scheduledAuctionTime     : Sample(4),
      auctionBookClearingPrice : Sample(8),
      collarReferencePrice     : Sample(8),
      lowerAuctionCollar       : Sample(8),
      upperAuctionCollar       : Sample(8) ]

EncodeAuctionInformationMessage(message) ==
    message.auctionType
        \o message.timestamp
        \o message.symbol
        \o message.pairedShares
        \o message.referencePrice
        \o message.indicativeClearingPrice
        \o message.imbalanceShares
        \o message.imbalanceSide
        \o message.extensionNumber
        \o message.scheduledAuctionTime
        \o message.auctionBookClearingPrice
        \o message.collarReferencePrice
        \o message.lowerAuctionCollar
        \o message.upperAuctionCollar

DecodeAuctionInformationMessage(bytes) ==
    LET auctionType == ReadBytes(bytes, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET timestamp == ReadBytes(auctionType.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET pairedShares == ReadBytes(symbol.rest, 4) IN IF ~pairedShares.ok THEN Fail ELSE
    LET referencePrice == ReadBytes(pairedShares.rest, 8) IN IF ~referencePrice.ok THEN Fail ELSE
    LET indicativeClearingPrice == ReadBytes(referencePrice.rest, 8) IN IF ~indicativeClearingPrice.ok THEN Fail ELSE
    LET imbalanceShares == ReadBytes(indicativeClearingPrice.rest, 4) IN IF ~imbalanceShares.ok THEN Fail ELSE
    LET imbalanceSide == ReadBytes(imbalanceShares.rest, 1) IN IF ~imbalanceSide.ok THEN Fail ELSE
    LET extensionNumber == ReadBytes(imbalanceSide.rest, 1) IN IF ~extensionNumber.ok THEN Fail ELSE
    LET scheduledAuctionTime == ReadBytes(extensionNumber.rest, 4) IN IF ~scheduledAuctionTime.ok THEN Fail ELSE
    LET auctionBookClearingPrice == ReadBytes(scheduledAuctionTime.rest, 8) IN IF ~auctionBookClearingPrice.ok THEN Fail ELSE
    LET collarReferencePrice == ReadBytes(auctionBookClearingPrice.rest, 8) IN IF ~collarReferencePrice.ok THEN Fail ELSE
    LET lowerAuctionCollar == ReadBytes(collarReferencePrice.rest, 8) IN IF ~lowerAuctionCollar.ok THEN Fail ELSE
    LET upperAuctionCollar == ReadBytes(lowerAuctionCollar.rest, 8) IN IF ~upperAuctionCollar.ok THEN Fail ELSE
    Ok([ auctionType              |-> auctionType.value,
         timestamp                |-> timestamp.value,
         symbol                   |-> symbol.value,
         pairedShares             |-> pairedShares.value,
         referencePrice           |-> referencePrice.value,
         indicativeClearingPrice  |-> indicativeClearingPrice.value,
         imbalanceShares          |-> imbalanceShares.value,
         imbalanceSide            |-> imbalanceSide.value,
         extensionNumber          |-> extensionNumber.value,
         scheduledAuctionTime     |-> scheduledAuctionTime.value,
         auctionBookClearingPrice |-> auctionBookClearingPrice.value,
         collarReferencePrice     |-> collarReferencePrice.value,
         lowerAuctionCollar       |-> lowerAuctionCollar.value,
         upperAuctionCollar       |-> upperAuctionCollar.value ], upperAuctionCollar.rest)

ZeroAuctionInformationMessage ==
    [ auctionType              |-> [i \in 1 .. 1 |-> 0],
      timestamp                |-> [i \in 1 .. 8 |-> 0],
      symbol                   |-> [i \in 1 .. 8 |-> 0],
      pairedShares             |-> [i \in 1 .. 4 |-> 0],
      referencePrice           |-> [i \in 1 .. 8 |-> 0],
      indicativeClearingPrice  |-> [i \in 1 .. 8 |-> 0],
      imbalanceShares          |-> [i \in 1 .. 4 |-> 0],
      imbalanceSide            |-> [i \in 1 .. 1 |-> 0],
      extensionNumber          |-> [i \in 1 .. 1 |-> 0],
      scheduledAuctionTime     |-> [i \in 1 .. 4 |-> 0],
      auctionBookClearingPrice |-> [i \in 1 .. 8 |-> 0],
      collarReferencePrice     |-> [i \in 1 .. 8 |-> 0],
      lowerAuctionCollar       |-> [i \in 1 .. 8 |-> 0],
      upperAuctionCollar       |-> [i \in 1 .. 8 |-> 0] ]

(* Auction Information Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionInformationMessage ==
    { ZeroAuctionInformationMessage }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.pairedShares = one] : one \in Sample(4) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.referencePrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.indicativeClearingPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.imbalanceShares = one] : one \in Sample(4) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.imbalanceSide = one] : one \in Sample(1) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.extensionNumber = one] : one \in Sample(1) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.scheduledAuctionTime = one] : one \in Sample(4) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.auctionBookClearingPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.collarReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.lowerAuctionCollar = one] : one \in Sample(8) }
        \cup { [ZeroAuctionInformationMessage EXCEPT !.upperAuctionCollar = one] : one \in Sample(8) }

(***************************************************************************)
(* Message Data, selected by Message Type                                  *)
(***************************************************************************)

SystemEventMessageCode == 83  \* "S"
SecurityDirectoryMessageCode == 68  \* "D"
TradingStatusMessageCode == 72  \* "H"
RetailLiquidityIndicatorMessageCode == 73  \* "I"
OperationalHaltStatusMessageCode == 79  \* "O"
ShortSalePriceTestStatusMessageCode == 80  \* "P"
SecurityEventMessageCode == 69  \* "E"
PriceLevelBuyUpdateMessageCode == 56  \* "8"
PriceLevelSellUpdateMessageCode == 53  \* "5"
TradeReportMessageCode == 84  \* "T"
OfficialPriceMessageCode == 88  \* "X"
TradeBreakMessageCode == 66  \* "B"
AuctionInformationMessageCode == 65  \* "A"

MessageData ==
    [ tag : {SystemEventMessageCode}, body : SystemEventMessage ]
        \cup [ tag : {SecurityDirectoryMessageCode}, body : SecurityDirectoryMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]
        \cup [ tag : {RetailLiquidityIndicatorMessageCode}, body : RetailLiquidityIndicatorMessage ]
        \cup [ tag : {OperationalHaltStatusMessageCode}, body : OperationalHaltStatusMessage ]
        \cup [ tag : {ShortSalePriceTestStatusMessageCode}, body : ShortSalePriceTestStatusMessage ]
        \cup [ tag : {SecurityEventMessageCode}, body : SecurityEventMessage ]
        \cup [ tag : {PriceLevelBuyUpdateMessageCode}, body : PriceLevelBuyUpdateMessage ]
        \cup [ tag : {PriceLevelSellUpdateMessageCode}, body : PriceLevelSellUpdateMessage ]
        \cup [ tag : {TradeReportMessageCode}, body : TradeReportMessage ]
        \cup [ tag : {OfficialPriceMessageCode}, body : OfficialPriceMessage ]
        \cup [ tag : {TradeBreakMessageCode}, body : TradeBreakMessage ]
        \cup [ tag : {AuctionInformationMessageCode}, body : AuctionInformationMessage ]

EncodeMessageData(message) ==
    CASE message.tag = SystemEventMessageCode -> EncodeSystemEventMessage(message.body)
      [] message.tag = SecurityDirectoryMessageCode -> EncodeSecurityDirectoryMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)
      [] message.tag = RetailLiquidityIndicatorMessageCode -> EncodeRetailLiquidityIndicatorMessage(message.body)
      [] message.tag = OperationalHaltStatusMessageCode -> EncodeOperationalHaltStatusMessage(message.body)
      [] message.tag = ShortSalePriceTestStatusMessageCode -> EncodeShortSalePriceTestStatusMessage(message.body)
      [] message.tag = SecurityEventMessageCode -> EncodeSecurityEventMessage(message.body)
      [] message.tag = PriceLevelBuyUpdateMessageCode -> EncodePriceLevelBuyUpdateMessage(message.body)
      [] message.tag = PriceLevelSellUpdateMessageCode -> EncodePriceLevelSellUpdateMessage(message.body)
      [] message.tag = TradeReportMessageCode -> EncodeTradeReportMessage(message.body)
      [] message.tag = OfficialPriceMessageCode -> EncodeOfficialPriceMessage(message.body)
      [] message.tag = TradeBreakMessageCode -> EncodeTradeBreakMessage(message.body)
      [] message.tag = AuctionInformationMessageCode -> EncodeAuctionInformationMessage(message.body)

DecodeMessageData(tag, bytes) ==
    LET read ==
            CASE tag = SystemEventMessageCode -> DecodeSystemEventMessage(bytes)
              [] tag = SecurityDirectoryMessageCode -> DecodeSecurityDirectoryMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
              [] tag = RetailLiquidityIndicatorMessageCode -> DecodeRetailLiquidityIndicatorMessage(bytes)
              [] tag = OperationalHaltStatusMessageCode -> DecodeOperationalHaltStatusMessage(bytes)
              [] tag = ShortSalePriceTestStatusMessageCode -> DecodeShortSalePriceTestStatusMessage(bytes)
              [] tag = SecurityEventMessageCode -> DecodeSecurityEventMessage(bytes)
              [] tag = PriceLevelBuyUpdateMessageCode -> DecodePriceLevelBuyUpdateMessage(bytes)
              [] tag = PriceLevelSellUpdateMessageCode -> DecodePriceLevelSellUpdateMessage(bytes)
              [] tag = TradeReportMessageCode -> DecodeTradeReportMessage(bytes)
              [] tag = OfficialPriceMessageCode -> DecodeOfficialPriceMessage(bytes)
              [] tag = TradeBreakMessageCode -> DecodeTradeBreakMessage(bytes)
              [] tag = AuctionInformationMessageCode -> DecodeAuctionInformationMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessageData == [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]

(* Each Message Data in turn, at the values the message it names is checked at *)
CheckedMessageData ==
    { [tag |-> SystemEventMessageCode, body |-> one] : one \in CheckedSystemEventMessage }
        \cup { [tag |-> SecurityDirectoryMessageCode, body |-> one] : one \in CheckedSecurityDirectoryMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }
        \cup { [tag |-> RetailLiquidityIndicatorMessageCode, body |-> one] : one \in CheckedRetailLiquidityIndicatorMessage }
        \cup { [tag |-> OperationalHaltStatusMessageCode, body |-> one] : one \in CheckedOperationalHaltStatusMessage }
        \cup { [tag |-> ShortSalePriceTestStatusMessageCode, body |-> one] : one \in CheckedShortSalePriceTestStatusMessage }
        \cup { [tag |-> SecurityEventMessageCode, body |-> one] : one \in CheckedSecurityEventMessage }
        \cup { [tag |-> PriceLevelBuyUpdateMessageCode, body |-> one] : one \in CheckedPriceLevelBuyUpdateMessage }
        \cup { [tag |-> PriceLevelSellUpdateMessageCode, body |-> one] : one \in CheckedPriceLevelSellUpdateMessage }
        \cup { [tag |-> TradeReportMessageCode, body |-> one] : one \in CheckedTradeReportMessage }
        \cup { [tag |-> OfficialPriceMessageCode, body |-> one] : one \in CheckedOfficialPriceMessage }
        \cup { [tag |-> TradeBreakMessageCode, body |-> one] : one \in CheckedTradeBreakMessage }
        \cup { [tag |-> AuctionInformationMessageCode, body |-> one] : one \in CheckedAuctionInformationMessage }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ messageData : MessageData ]

EncodeMessageBody(message) ==
    EncodeUIntBE(message.messageData.tag, 1)
        \o EncodeMessageData(message.messageData)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntLE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET messageData == DecodeMessageData(messageType.value, messageType.rest) IN IF ~messageData.ok THEN Fail ELSE
    Ok([ messageData |-> messageData.value ], messageData.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntLE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ messageData |-> ZeroMessageData ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.messageData = one] : one \in CheckedMessageData }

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
    { [ZeroMessage EXCEPT !.messageData = [tag |-> SystemEventMessageCode, body |-> ZeroSystemEventMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> SecurityDirectoryMessageCode, body |-> ZeroSecurityDirectoryMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> TradingStatusMessageCode, body |-> ZeroTradingStatusMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> RetailLiquidityIndicatorMessageCode, body |-> ZeroRetailLiquidityIndicatorMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> OperationalHaltStatusMessageCode, body |-> ZeroOperationalHaltStatusMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> ShortSalePriceTestStatusMessageCode, body |-> ZeroShortSalePriceTestStatusMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> SecurityEventMessageCode, body |-> ZeroSecurityEventMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> PriceLevelBuyUpdateMessageCode, body |-> ZeroPriceLevelBuyUpdateMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> PriceLevelSellUpdateMessageCode, body |-> ZeroPriceLevelSellUpdateMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> TradeReportMessageCode, body |-> ZeroTradeReportMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> OfficialPriceMessageCode, body |-> ZeroOfficialPriceMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> TradeBreakMessageCode, body |-> ZeroTradeBreakMessage]],
      [ZeroMessage EXCEPT !.messageData = [tag |-> AuctionInformationMessageCode, body |-> ZeroAuctionInformationMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ version                    : Sample(1),
      reserved                   : Sample(1),
      messageProtocolId          : Sample(2),
      channelId                  : Sample(4),
      sessionId                  : Sample(4),
      streamOffset               : Sample(8),
      firstMessageSequenceNumber : Sample(8),
      sendTime                   : Sample(8),
      message                    : SampleLists(OneMessage) ]

EncodePacket(message) ==
    LET payload == EncodeMessageList(message.message)
    IN  message.version
            \o message.reserved
            \o message.messageProtocolId
            \o message.channelId
            \o message.sessionId
            \o EncodeUIntLE(Len(payload), 2)
            \o EncodeUIntLE(Len(message.message), 2)
            \o message.streamOffset
            \o message.firstMessageSequenceNumber
            \o message.sendTime
            \o payload

DecodePacket(bytes) ==
    LET version == ReadBytes(bytes, 1) IN IF ~version.ok THEN Fail ELSE
    LET reserved == ReadBytes(version.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    LET messageProtocolId == ReadBytes(reserved.rest, 2) IN IF ~messageProtocolId.ok THEN Fail ELSE
    LET channelId == ReadBytes(messageProtocolId.rest, 4) IN IF ~channelId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(channelId.rest, 4) IN IF ~sessionId.ok THEN Fail ELSE
    LET payloadLength == ReadUIntLE(sessionId.rest, 2) IN IF ~payloadLength.ok THEN Fail ELSE
    LET messageCount == ReadUIntLE(payloadLength.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET streamOffset == ReadBytes(messageCount.rest, 8) IN IF ~streamOffset.ok THEN Fail ELSE
    LET firstMessageSequenceNumber == ReadBytes(streamOffset.rest, 8) IN IF ~firstMessageSequenceNumber.ok THEN Fail ELSE
    LET sendTime == ReadBytes(firstMessageSequenceNumber.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    IF Len(sendTime.rest) < payloadLength.value THEN Fail ELSE
    LET framed == SubSeq(sendTime.rest, 1, payloadLength.value)
        beyond == SubSeq(sendTime.rest, payloadLength.value + 1, Len(sendTime.rest))
        message == ReadMessageList(framed, messageCount.value)
    IN  IF ~message.ok \/ message.rest # << >> THEN Fail ELSE
    Ok([ version                    |-> version.value,
         reserved                   |-> reserved.value,
         messageProtocolId          |-> messageProtocolId.value,
         channelId                  |-> channelId.value,
         sessionId                  |-> sessionId.value,
         streamOffset               |-> streamOffset.value,
         firstMessageSequenceNumber |-> firstMessageSequenceNumber.value,
         sendTime                   |-> sendTime.value,
         message                    |-> message.value ], beyond)

ZeroPacket ==
    [ version                    |-> [i \in 1 .. 1 |-> 0],
      reserved                   |-> [i \in 1 .. 1 |-> 0],
      messageProtocolId          |-> [i \in 1 .. 2 |-> 0],
      channelId                  |-> [i \in 1 .. 4 |-> 0],
      sessionId                  |-> [i \in 1 .. 4 |-> 0],
      streamOffset               |-> [i \in 1 .. 8 |-> 0],
      firstMessageSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      sendTime                   |-> [i \in 1 .. 8 |-> 0],
      message                    |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.reserved = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.messageProtocolId = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.channelId = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.sessionId = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.streamOffset = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.firstMessageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.sendTime = one] : one \in Sample(8) }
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

(* Every Security Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDirectoryMessage ==
    \A message \in CheckedSecurityDirectoryMessage :
        LET read == DecodeSecurityDirectoryMessage(EncodeSecurityDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingStatusMessage ==
    \A message \in CheckedTradingStatusMessage :
        LET read == DecodeTradingStatusMessage(EncodeTradingStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Retail Liquidity Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRetailLiquidityIndicatorMessage ==
    \A message \in CheckedRetailLiquidityIndicatorMessage :
        LET read == DecodeRetailLiquidityIndicatorMessage(EncodeRetailLiquidityIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Operational Halt Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOperationalHaltStatusMessage ==
    \A message \in CheckedOperationalHaltStatusMessage :
        LET read == DecodeOperationalHaltStatusMessage(EncodeOperationalHaltStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Sale Price Test Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripShortSalePriceTestStatusMessage ==
    \A message \in CheckedShortSalePriceTestStatusMessage :
        LET read == DecodeShortSalePriceTestStatusMessage(EncodeShortSalePriceTestStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityEventMessage ==
    \A message \in CheckedSecurityEventMessage :
        LET read == DecodeSecurityEventMessage(EncodeSecurityEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Level Buy Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceLevelBuyUpdateMessage ==
    \A message \in CheckedPriceLevelBuyUpdateMessage :
        LET read == DecodePriceLevelBuyUpdateMessage(EncodePriceLevelBuyUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Price Level Sell Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPriceLevelSellUpdateMessage ==
    \A message \in CheckedPriceLevelSellUpdateMessage :
        LET read == DecodePriceLevelSellUpdateMessage(EncodePriceLevelSellUpdateMessage(message))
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

(* Every Official Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOfficialPriceMessage ==
    \A message \in CheckedOfficialPriceMessage :
        LET read == DecodeOfficialPriceMessage(EncodeOfficialPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Break Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBreakMessage ==
    \A message \in CheckedTradeBreakMessage :
        LET read == DecodeTradeBreakMessage(EncodeTradeBreakMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionInformationMessage ==
    \A message \in CheckedAuctionInformationMessage :
        LET read == DecodeAuctionInformationMessage(EncodeAuctionInformationMessage(message))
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

(* A Message Data is selected by the Message Type it is written under *)
SelectsMessageData ==
    \A message \in CheckedMessageData :
        LET sent == EncodeMessageData(message)
            read == DecodeMessageData(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntLE(SubSeq(bytes, 1, 2)) = Len(bytes) - 2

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
    << [ value |-> [ systemEvent |-> Placed(1, 1),
                     timestamp   |-> Placed(2, 8) ],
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

(* Security Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDirectoryMessage ==
    << [ value |-> [ securityDirectoryFlags |-> Placed(1, 1),
                     timestamp              |-> Placed(2, 8),
                     symbol                 |-> Placed(10, 8),
                     roundLotSize           |-> Placed(18, 4),
                     adjustedPocPrice       |-> Placed(22, 8),
                     luldTier               |-> Placed(30, 1) ],
         sent  |-> Placed(1, 30) ] >>

(* Security Directory Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDirectoryMessage ==
    \A at \in DOMAIN LaidSecurityDirectoryMessage :
        LET laid == LaidSecurityDirectoryMessage[at]
            read == DecodeSecurityDirectoryMessage(laid.sent)
        IN  /\ EncodeSecurityDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingStatusMessage ==
    << [ value |-> [ tradingStatus |-> Placed(1, 1),
                     timestamp     |-> Placed(2, 8),
                     symbol        |-> Placed(10, 8),
                     reason        |-> Placed(18, 4) ],
         sent  |-> Placed(1, 21) ] >>

(* Trading Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingStatusMessage ==
    \A at \in DOMAIN LaidTradingStatusMessage :
        LET laid == LaidTradingStatusMessage[at]
            read == DecodeTradingStatusMessage(laid.sent)
        IN  /\ EncodeTradingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Retail Liquidity Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRetailLiquidityIndicatorMessage ==
    << [ value |-> [ retailLiquidityIndicator |-> Placed(1, 1),
                     timestamp                |-> Placed(2, 8),
                     symbol                   |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* Retail Liquidity Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutRetailLiquidityIndicatorMessage ==
    \A at \in DOMAIN LaidRetailLiquidityIndicatorMessage :
        LET laid == LaidRetailLiquidityIndicatorMessage[at]
            read == DecodeRetailLiquidityIndicatorMessage(laid.sent)
        IN  /\ EncodeRetailLiquidityIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Operational Halt Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOperationalHaltStatusMessage ==
    << [ value |-> [ operationalHaltStatus |-> Placed(1, 1),
                     timestamp             |-> Placed(2, 8),
                     symbol                |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* Operational Halt Status Message writes every byte where the model places it, and reads it from there *)
LayoutOperationalHaltStatusMessage ==
    \A at \in DOMAIN LaidOperationalHaltStatusMessage :
        LET laid == LaidOperationalHaltStatusMessage[at]
            read == DecodeOperationalHaltStatusMessage(laid.sent)
        IN  /\ EncodeOperationalHaltStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Sale Price Test Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidShortSalePriceTestStatusMessage ==
    << [ value |-> [ shortSalePriceTestStatus |-> Placed(1, 1),
                     timestamp                |-> Placed(2, 8),
                     symbol                   |-> Placed(10, 8),
                     detail                   |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Short Sale Price Test Status Message writes every byte where the model places it, and reads it from there *)
LayoutShortSalePriceTestStatusMessage ==
    \A at \in DOMAIN LaidShortSalePriceTestStatusMessage :
        LET laid == LaidShortSalePriceTestStatusMessage[at]
            read == DecodeShortSalePriceTestStatusMessage(laid.sent)
        IN  /\ EncodeShortSalePriceTestStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityEventMessage ==
    << [ value |-> [ securityEvent |-> Placed(1, 1),
                     timestamp     |-> Placed(2, 8),
                     symbol        |-> Placed(10, 8) ],
         sent  |-> Placed(1, 17) ] >>

(* Security Event Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityEventMessage ==
    \A at \in DOMAIN LaidSecurityEventMessage :
        LET laid == LaidSecurityEventMessage[at]
            read == DecodeSecurityEventMessage(laid.sent)
        IN  /\ EncodeSecurityEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Level Buy Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceLevelBuyUpdateMessage ==
    << [ value |-> [ eventFlags |-> Placed(1, 1),
                     timestamp  |-> Placed(2, 8),
                     symbol     |-> Placed(10, 8),
                     size       |-> Placed(18, 4),
                     price      |-> Placed(22, 8) ],
         sent  |-> Placed(1, 29) ] >>

(* Price Level Buy Update Message writes every byte where the model places it, and reads it from there *)
LayoutPriceLevelBuyUpdateMessage ==
    \A at \in DOMAIN LaidPriceLevelBuyUpdateMessage :
        LET laid == LaidPriceLevelBuyUpdateMessage[at]
            read == DecodePriceLevelBuyUpdateMessage(laid.sent)
        IN  /\ EncodePriceLevelBuyUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Price Level Sell Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPriceLevelSellUpdateMessage ==
    << [ value |-> [ eventFlags |-> Placed(1, 1),
                     timestamp  |-> Placed(2, 8),
                     symbol     |-> Placed(10, 8),
                     size       |-> Placed(18, 4),
                     price      |-> Placed(22, 8) ],
         sent  |-> Placed(1, 29) ] >>

(* Price Level Sell Update Message writes every byte where the model places it, and reads it from there *)
LayoutPriceLevelSellUpdateMessage ==
    \A at \in DOMAIN LaidPriceLevelSellUpdateMessage :
        LET laid == LaidPriceLevelSellUpdateMessage[at]
            read == DecodePriceLevelSellUpdateMessage(laid.sent)
        IN  /\ EncodePriceLevelSellUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessage ==
    << [ value |-> [ saleConditionFlags |-> Placed(1, 1),
                     timestamp          |-> Placed(2, 8),
                     symbol             |-> Placed(10, 8),
                     size               |-> Placed(18, 4),
                     price              |-> Placed(22, 8),
                     tradeId            |-> Placed(30, 8) ],
         sent  |-> Placed(1, 37) ] >>

(* Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessage ==
    \A at \in DOMAIN LaidTradeReportMessage :
        LET laid == LaidTradeReportMessage[at]
            read == DecodeTradeReportMessage(laid.sent)
        IN  /\ EncodeTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Official Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOfficialPriceMessage ==
    << [ value |-> [ priceType     |-> Placed(1, 1),
                     timestamp     |-> Placed(2, 8),
                     symbol        |-> Placed(10, 8),
                     officialPrice |-> Placed(18, 8) ],
         sent  |-> Placed(1, 25) ] >>

(* Official Price Message writes every byte where the model places it, and reads it from there *)
LayoutOfficialPriceMessage ==
    \A at \in DOMAIN LaidOfficialPriceMessage :
        LET laid == LaidOfficialPriceMessage[at]
            read == DecodeOfficialPriceMessage(laid.sent)
        IN  /\ EncodeOfficialPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Break Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBreakMessage ==
    << [ value |-> [ saleConditionFlags |-> Placed(1, 1),
                     timestamp          |-> Placed(2, 8),
                     symbol             |-> Placed(10, 8),
                     size               |-> Placed(18, 4),
                     price              |-> Placed(22, 8),
                     tradeId            |-> Placed(30, 8) ],
         sent  |-> Placed(1, 37) ] >>

(* Trade Break Message writes every byte where the model places it, and reads it from there *)
LayoutTradeBreakMessage ==
    \A at \in DOMAIN LaidTradeBreakMessage :
        LET laid == LaidTradeBreakMessage[at]
            read == DecodeTradeBreakMessage(laid.sent)
        IN  /\ EncodeTradeBreakMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionInformationMessage ==
    << [ value |-> [ auctionType              |-> Placed(1, 1),
                     timestamp                |-> Placed(2, 8),
                     symbol                   |-> Placed(10, 8),
                     pairedShares             |-> Placed(18, 4),
                     referencePrice           |-> Placed(22, 8),
                     indicativeClearingPrice  |-> Placed(30, 8),
                     imbalanceShares          |-> Placed(38, 4),
                     imbalanceSide            |-> Placed(42, 1),
                     extensionNumber          |-> Placed(43, 1),
                     scheduledAuctionTime     |-> Placed(44, 4),
                     auctionBookClearingPrice |-> Placed(48, 8),
                     collarReferencePrice     |-> Placed(56, 8),
                     lowerAuctionCollar       |-> Placed(64, 8),
                     upperAuctionCollar       |-> Placed(72, 8) ],
         sent  |-> Placed(1, 79) ] >>

(* Auction Information Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionInformationMessage ==
    \A at \in DOMAIN LaidAuctionInformationMessage :
        LET laid == LaidAuctionInformationMessage[at]
            read == DecodeAuctionInformationMessage(laid.sent)
        IN  /\ EncodeAuctionInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ messageData |-> [tag |-> SystemEventMessageCode, body |-> LaidSystemEventMessage[1].value] ],
         sent  |-> <<10, 0, 83>> \o LaidSystemEventMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> SecurityDirectoryMessageCode, body |-> LaidSecurityDirectoryMessage[1].value] ],
         sent  |-> <<31, 0, 68>> \o LaidSecurityDirectoryMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value] ],
         sent  |-> <<22, 0, 72>> \o LaidTradingStatusMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> RetailLiquidityIndicatorMessageCode, body |-> LaidRetailLiquidityIndicatorMessage[1].value] ],
         sent  |-> <<18, 0, 73>> \o LaidRetailLiquidityIndicatorMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> OperationalHaltStatusMessageCode, body |-> LaidOperationalHaltStatusMessage[1].value] ],
         sent  |-> <<18, 0, 79>> \o LaidOperationalHaltStatusMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> ShortSalePriceTestStatusMessageCode, body |-> LaidShortSalePriceTestStatusMessage[1].value] ],
         sent  |-> <<19, 0, 80>> \o LaidShortSalePriceTestStatusMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> SecurityEventMessageCode, body |-> LaidSecurityEventMessage[1].value] ],
         sent  |-> <<18, 0, 69>> \o LaidSecurityEventMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> PriceLevelBuyUpdateMessageCode, body |-> LaidPriceLevelBuyUpdateMessage[1].value] ],
         sent  |-> <<30, 0, 56>> \o LaidPriceLevelBuyUpdateMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> PriceLevelSellUpdateMessageCode, body |-> LaidPriceLevelSellUpdateMessage[1].value] ],
         sent  |-> <<30, 0, 53>> \o LaidPriceLevelSellUpdateMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> TradeReportMessageCode, body |-> LaidTradeReportMessage[1].value] ],
         sent  |-> <<38, 0, 84>> \o LaidTradeReportMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> OfficialPriceMessageCode, body |-> LaidOfficialPriceMessage[1].value] ],
         sent  |-> <<26, 0, 88>> \o LaidOfficialPriceMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> TradeBreakMessageCode, body |-> LaidTradeBreakMessage[1].value] ],
         sent  |-> <<38, 0, 66>> \o LaidTradeBreakMessage[1].sent ],
       [ value |-> [ messageData |-> [tag |-> AuctionInformationMessageCode, body |-> LaidAuctionInformationMessage[1].value] ],
         sent  |-> <<80, 0, 65>> \o LaidAuctionInformationMessage[1].sent ] >>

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
    << [ value |-> [ version                    |-> Placed(1, 1),
                     reserved                   |-> Placed(2, 1),
                     messageProtocolId          |-> Placed(3, 2),
                     channelId                  |-> Placed(5, 4),
                     sessionId                  |-> Placed(9, 4),
                     streamOffset               |-> Placed(17, 8),
                     firstMessageSequenceNumber |-> Placed(25, 8),
                     sendTime                   |-> Placed(33, 8),
                     message                    |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 12) \o <<45, 0, 2, 0>> \o Placed(17, 24) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

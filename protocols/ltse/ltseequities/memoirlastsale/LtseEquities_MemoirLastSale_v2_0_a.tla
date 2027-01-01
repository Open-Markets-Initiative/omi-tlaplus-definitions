---------------- MODULE LtseEquities_MemoirLastSale_v2_0_a -----------------
(***************************************************************************)
(* Long-Term Stock Exchange Member Order Information Record Last Sale      *)
(* v2.0.a                                                                  *)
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
(* Instrument Directory Message: 27 bytes                                  *)
(***************************************************************************)

InstrumentDirectoryMessage ==
    [ timestamp    : Sample(8),
      securityId   : Sample(2),
      symbol       : Sample(6),
      symbolSfx    : Sample(6),
      roundLot     : Sample(4),
      isTestSymbol : Sample(1) ]

EncodeInstrumentDirectoryMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.symbol
        \o message.symbolSfx
        \o message.roundLot
        \o message.isTestSymbol

DecodeInstrumentDirectoryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET symbol == ReadBytes(securityId.rest, 6) IN IF ~symbol.ok THEN Fail ELSE
    LET symbolSfx == ReadBytes(symbol.rest, 6) IN IF ~symbolSfx.ok THEN Fail ELSE
    LET roundLot == ReadBytes(symbolSfx.rest, 4) IN IF ~roundLot.ok THEN Fail ELSE
    LET isTestSymbol == ReadBytes(roundLot.rest, 1) IN IF ~isTestSymbol.ok THEN Fail ELSE
    Ok([ timestamp    |-> timestamp.value,
         securityId   |-> securityId.value,
         symbol       |-> symbol.value,
         symbolSfx    |-> symbolSfx.value,
         roundLot     |-> roundLot.value,
         isTestSymbol |-> isTestSymbol.value ], isTestSymbol.rest)

ZeroInstrumentDirectoryMessage ==
    [ timestamp    |-> [i \in 1 .. 8 |-> 0],
      securityId   |-> [i \in 1 .. 2 |-> 0],
      symbol       |-> [i \in 1 .. 6 |-> 0],
      symbolSfx    |-> [i \in 1 .. 6 |-> 0],
      roundLot     |-> [i \in 1 .. 4 |-> 0],
      isTestSymbol |-> [i \in 1 .. 1 |-> 0] ]

(* Instrument Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentDirectoryMessage ==
    { ZeroInstrumentDirectoryMessage }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.symbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.symbolSfx = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.roundLot = one] : one \in Sample(4) }
        \cup { [ZeroInstrumentDirectoryMessage EXCEPT !.isTestSymbol = one] : one \in Sample(1) }

(***************************************************************************)
(* Reg Sho Restriction Message: 11 bytes                                   *)
(***************************************************************************)

RegShoRestrictionMessage ==
    [ timestamp            : Sample(8),
      securityId           : Sample(2),
      shortSaleRestriction : Sample(1) ]

EncodeRegShoRestrictionMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.shortSaleRestriction

DecodeRegShoRestrictionMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET shortSaleRestriction == ReadBytes(securityId.rest, 1) IN IF ~shortSaleRestriction.ok THEN Fail ELSE
    Ok([ timestamp            |-> timestamp.value,
         securityId           |-> securityId.value,
         shortSaleRestriction |-> shortSaleRestriction.value ], shortSaleRestriction.rest)

ZeroRegShoRestrictionMessage ==
    [ timestamp            |-> [i \in 1 .. 8 |-> 0],
      securityId           |-> [i \in 1 .. 2 |-> 0],
      shortSaleRestriction |-> [i \in 1 .. 1 |-> 0] ]

(* Reg Sho Restriction Message at zero, then each field in turn at the values it is checked at *)
CheckedRegShoRestrictionMessage ==
    { ZeroRegShoRestrictionMessage }
        \cup { [ZeroRegShoRestrictionMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroRegShoRestrictionMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroRegShoRestrictionMessage EXCEPT !.shortSaleRestriction = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Trading Status Message: 13 bytes                               *)
(***************************************************************************)

SecurityTradingStatusMessage ==
    [ timestamp                   : Sample(8),
      securityId                  : Sample(2),
      securityTradingStatus       : Sample(1),
      securityTradingStatusReason : Sample(1),
      haltReason                  : Sample(1) ]

EncodeSecurityTradingStatusMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.securityTradingStatus
        \o message.securityTradingStatusReason
        \o message.haltReason

DecodeSecurityTradingStatusMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET securityTradingStatus == ReadBytes(securityId.rest, 1) IN IF ~securityTradingStatus.ok THEN Fail ELSE
    LET securityTradingStatusReason == ReadBytes(securityTradingStatus.rest, 1) IN IF ~securityTradingStatusReason.ok THEN Fail ELSE
    LET haltReason == ReadBytes(securityTradingStatusReason.rest, 1) IN IF ~haltReason.ok THEN Fail ELSE
    Ok([ timestamp                   |-> timestamp.value,
         securityId                  |-> securityId.value,
         securityTradingStatus       |-> securityTradingStatus.value,
         securityTradingStatusReason |-> securityTradingStatusReason.value,
         haltReason                  |-> haltReason.value ], haltReason.rest)

ZeroSecurityTradingStatusMessage ==
    [ timestamp                   |-> [i \in 1 .. 8 |-> 0],
      securityId                  |-> [i \in 1 .. 2 |-> 0],
      securityTradingStatus       |-> [i \in 1 .. 1 |-> 0],
      securityTradingStatusReason |-> [i \in 1 .. 1 |-> 0],
      haltReason                  |-> [i \in 1 .. 1 |-> 0] ]

(* Security Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityTradingStatusMessage ==
    { ZeroSecurityTradingStatusMessage }
        \cup { [ZeroSecurityTradingStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityTradingStatusMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroSecurityTradingStatusMessage EXCEPT !.securityTradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityTradingStatusMessage EXCEPT !.securityTradingStatusReason = one] : one \in Sample(1) }
        \cup { [ZeroSecurityTradingStatusMessage EXCEPT !.haltReason = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Session Status Message: 9 bytes                                 *)
(***************************************************************************)

TradingSessionStatusMessage ==
    [ timestamp      : Sample(8),
      tradingSession : Sample(1) ]

EncodeTradingSessionStatusMessage(message) ==
    message.timestamp
        \o message.tradingSession

DecodeTradingSessionStatusMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET tradingSession == ReadBytes(timestamp.rest, 1) IN IF ~tradingSession.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         tradingSession |-> tradingSession.value ], tradingSession.rest)

ZeroTradingSessionStatusMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      tradingSession |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Session Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingSessionStatusMessage ==
    { ZeroTradingSessionStatusMessage }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradingSessionStatusMessage EXCEPT !.tradingSession = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Report Message: 34 bytes                                          *)
(***************************************************************************)

TradeReportMessage ==
    [ timestamp      : Sample(8),
      securityId     : Sample(2),
      tradeId        : Sample(8),
      tradeQty       : Sample(4),
      tradePrice     : Sample(8),
      saleCondition1 : Sample(1),
      saleCondition2 : Sample(1),
      saleCondition3 : Sample(1),
      saleCondition4 : Sample(1) ]

EncodeTradeReportMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.tradeId
        \o message.tradeQty
        \o message.tradePrice
        \o message.saleCondition1
        \o message.saleCondition2
        \o message.saleCondition3
        \o message.saleCondition4

DecodeTradeReportMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(securityId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradeQty == ReadBytes(tradeId.rest, 4) IN IF ~tradeQty.ok THEN Fail ELSE
    LET tradePrice == ReadBytes(tradeQty.rest, 8) IN IF ~tradePrice.ok THEN Fail ELSE
    LET saleCondition1 == ReadBytes(tradePrice.rest, 1) IN IF ~saleCondition1.ok THEN Fail ELSE
    LET saleCondition2 == ReadBytes(saleCondition1.rest, 1) IN IF ~saleCondition2.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(saleCondition2.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         securityId     |-> securityId.value,
         tradeId        |-> tradeId.value,
         tradeQty       |-> tradeQty.value,
         tradePrice     |-> tradePrice.value,
         saleCondition1 |-> saleCondition1.value,
         saleCondition2 |-> saleCondition2.value,
         saleCondition3 |-> saleCondition3.value,
         saleCondition4 |-> saleCondition4.value ], saleCondition4.rest)

ZeroTradeReportMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      securityId     |-> [i \in 1 .. 2 |-> 0],
      tradeId        |-> [i \in 1 .. 8 |-> 0],
      tradeQty       |-> [i \in 1 .. 4 |-> 0],
      tradePrice     |-> [i \in 1 .. 8 |-> 0],
      saleCondition1 |-> [i \in 1 .. 1 |-> 0],
      saleCondition2 |-> [i \in 1 .. 1 |-> 0],
      saleCondition3 |-> [i \in 1 .. 1 |-> 0],
      saleCondition4 |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Report Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeReportMessage ==
    { ZeroTradeReportMessage }
        \cup { [ZeroTradeReportMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradeQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeReportMessage EXCEPT !.tradePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroTradeReportMessage EXCEPT !.saleCondition4 = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Cancel Message: 34 bytes                                          *)
(***************************************************************************)

TradeCancelMessage ==
    [ timestamp      : Sample(8),
      securityId     : Sample(2),
      tradeId        : Sample(8),
      tradeQty       : Sample(4),
      lastPrice      : Sample(8),
      saleCondition1 : Sample(1),
      saleCondition2 : Sample(1),
      saleCondition3 : Sample(1),
      saleCondition4 : Sample(1) ]

EncodeTradeCancelMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.tradeId
        \o message.tradeQty
        \o message.lastPrice
        \o message.saleCondition1
        \o message.saleCondition2
        \o message.saleCondition3
        \o message.saleCondition4

DecodeTradeCancelMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(securityId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET tradeQty == ReadBytes(tradeId.rest, 4) IN IF ~tradeQty.ok THEN Fail ELSE
    LET lastPrice == ReadBytes(tradeQty.rest, 8) IN IF ~lastPrice.ok THEN Fail ELSE
    LET saleCondition1 == ReadBytes(lastPrice.rest, 1) IN IF ~saleCondition1.ok THEN Fail ELSE
    LET saleCondition2 == ReadBytes(saleCondition1.rest, 1) IN IF ~saleCondition2.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(saleCondition2.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    Ok([ timestamp      |-> timestamp.value,
         securityId     |-> securityId.value,
         tradeId        |-> tradeId.value,
         tradeQty       |-> tradeQty.value,
         lastPrice      |-> lastPrice.value,
         saleCondition1 |-> saleCondition1.value,
         saleCondition2 |-> saleCondition2.value,
         saleCondition3 |-> saleCondition3.value,
         saleCondition4 |-> saleCondition4.value ], saleCondition4.rest)

ZeroTradeCancelMessage ==
    [ timestamp      |-> [i \in 1 .. 8 |-> 0],
      securityId     |-> [i \in 1 .. 2 |-> 0],
      tradeId        |-> [i \in 1 .. 8 |-> 0],
      tradeQty       |-> [i \in 1 .. 4 |-> 0],
      lastPrice      |-> [i \in 1 .. 8 |-> 0],
      saleCondition1 |-> [i \in 1 .. 1 |-> 0],
      saleCondition2 |-> [i \in 1 .. 1 |-> 0],
      saleCondition3 |-> [i \in 1 .. 1 |-> 0],
      saleCondition4 |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Cancel Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCancelMessage ==
    { ZeroTradeCancelMessage }
        \cup { [ZeroTradeCancelMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.tradeQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.lastPrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.saleCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.saleCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCancelMessage EXCEPT !.saleCondition4 = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Correct Message: 50 bytes                                         *)
(***************************************************************************)

TradeCorrectMessage ==
    [ timestamp               : Sample(8),
      securityId              : Sample(2),
      tradeId                 : Sample(8),
      originalTradeQty        : Sample(4),
      originalTradePrice      : Sample(8),
      originalSaleCondition1  : Sample(1),
      originalSaleCondition2  : Sample(1),
      originalSaleCondition3  : Sample(1),
      originalSaleCondition4  : Sample(1),
      correctedTradeQty       : Sample(4),
      correctedTradePrice     : Sample(8),
      correctedSaleCondition1 : Sample(1),
      correctedSaleCondition2 : Sample(1),
      correctedSaleCondition3 : Sample(1),
      correctedSaleCondition4 : Sample(1) ]

EncodeTradeCorrectMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.tradeId
        \o message.originalTradeQty
        \o message.originalTradePrice
        \o message.originalSaleCondition1
        \o message.originalSaleCondition2
        \o message.originalSaleCondition3
        \o message.originalSaleCondition4
        \o message.correctedTradeQty
        \o message.correctedTradePrice
        \o message.correctedSaleCondition1
        \o message.correctedSaleCondition2
        \o message.correctedSaleCondition3
        \o message.correctedSaleCondition4

DecodeTradeCorrectMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(securityId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET originalTradeQty == ReadBytes(tradeId.rest, 4) IN IF ~originalTradeQty.ok THEN Fail ELSE
    LET originalTradePrice == ReadBytes(originalTradeQty.rest, 8) IN IF ~originalTradePrice.ok THEN Fail ELSE
    LET originalSaleCondition1 == ReadBytes(originalTradePrice.rest, 1) IN IF ~originalSaleCondition1.ok THEN Fail ELSE
    LET originalSaleCondition2 == ReadBytes(originalSaleCondition1.rest, 1) IN IF ~originalSaleCondition2.ok THEN Fail ELSE
    LET originalSaleCondition3 == ReadBytes(originalSaleCondition2.rest, 1) IN IF ~originalSaleCondition3.ok THEN Fail ELSE
    LET originalSaleCondition4 == ReadBytes(originalSaleCondition3.rest, 1) IN IF ~originalSaleCondition4.ok THEN Fail ELSE
    LET correctedTradeQty == ReadBytes(originalSaleCondition4.rest, 4) IN IF ~correctedTradeQty.ok THEN Fail ELSE
    LET correctedTradePrice == ReadBytes(correctedTradeQty.rest, 8) IN IF ~correctedTradePrice.ok THEN Fail ELSE
    LET correctedSaleCondition1 == ReadBytes(correctedTradePrice.rest, 1) IN IF ~correctedSaleCondition1.ok THEN Fail ELSE
    LET correctedSaleCondition2 == ReadBytes(correctedSaleCondition1.rest, 1) IN IF ~correctedSaleCondition2.ok THEN Fail ELSE
    LET correctedSaleCondition3 == ReadBytes(correctedSaleCondition2.rest, 1) IN IF ~correctedSaleCondition3.ok THEN Fail ELSE
    LET correctedSaleCondition4 == ReadBytes(correctedSaleCondition3.rest, 1) IN IF ~correctedSaleCondition4.ok THEN Fail ELSE
    Ok([ timestamp               |-> timestamp.value,
         securityId              |-> securityId.value,
         tradeId                 |-> tradeId.value,
         originalTradeQty        |-> originalTradeQty.value,
         originalTradePrice      |-> originalTradePrice.value,
         originalSaleCondition1  |-> originalSaleCondition1.value,
         originalSaleCondition2  |-> originalSaleCondition2.value,
         originalSaleCondition3  |-> originalSaleCondition3.value,
         originalSaleCondition4  |-> originalSaleCondition4.value,
         correctedTradeQty       |-> correctedTradeQty.value,
         correctedTradePrice     |-> correctedTradePrice.value,
         correctedSaleCondition1 |-> correctedSaleCondition1.value,
         correctedSaleCondition2 |-> correctedSaleCondition2.value,
         correctedSaleCondition3 |-> correctedSaleCondition3.value,
         correctedSaleCondition4 |-> correctedSaleCondition4.value ], correctedSaleCondition4.rest)

ZeroTradeCorrectMessage ==
    [ timestamp               |-> [i \in 1 .. 8 |-> 0],
      securityId              |-> [i \in 1 .. 2 |-> 0],
      tradeId                 |-> [i \in 1 .. 8 |-> 0],
      originalTradeQty        |-> [i \in 1 .. 4 |-> 0],
      originalTradePrice      |-> [i \in 1 .. 8 |-> 0],
      originalSaleCondition1  |-> [i \in 1 .. 1 |-> 0],
      originalSaleCondition2  |-> [i \in 1 .. 1 |-> 0],
      originalSaleCondition3  |-> [i \in 1 .. 1 |-> 0],
      originalSaleCondition4  |-> [i \in 1 .. 1 |-> 0],
      correctedTradeQty       |-> [i \in 1 .. 4 |-> 0],
      correctedTradePrice     |-> [i \in 1 .. 8 |-> 0],
      correctedSaleCondition1 |-> [i \in 1 .. 1 |-> 0],
      correctedSaleCondition2 |-> [i \in 1 .. 1 |-> 0],
      correctedSaleCondition3 |-> [i \in 1 .. 1 |-> 0],
      correctedSaleCondition4 |-> [i \in 1 .. 1 |-> 0] ]

(* Trade Correct Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeCorrectMessage ==
    { ZeroTradeCorrectMessage }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.originalTradeQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.originalTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.originalSaleCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.originalSaleCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.originalSaleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.originalSaleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.correctedTradeQty = one] : one \in Sample(4) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.correctedTradePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.correctedSaleCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.correctedSaleCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.correctedSaleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroTradeCorrectMessage EXCEPT !.correctedSaleCondition4 = one] : one \in Sample(1) }

(***************************************************************************)
(* Auction Trade Message: 47 bytes                                         *)
(***************************************************************************)

AuctionTradeMessage ==
    [ timestamp       : Sample(8),
      securityId      : Sample(2),
      auctionId       : Sample(8),
      auctionType     : Sample(1),
      auctionQuantity : Sample(8),
      auctionPrice    : Sample(8),
      tradeId         : Sample(8),
      saleCondition1  : Sample(1),
      saleCondition2  : Sample(1),
      saleCondition3  : Sample(1),
      saleCondition4  : Sample(1) ]

EncodeAuctionTradeMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.auctionId
        \o message.auctionType
        \o message.auctionQuantity
        \o message.auctionPrice
        \o message.tradeId
        \o message.saleCondition1
        \o message.saleCondition2
        \o message.saleCondition3
        \o message.saleCondition4

DecodeAuctionTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET auctionId == ReadBytes(securityId.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET auctionType == ReadBytes(auctionId.rest, 1) IN IF ~auctionType.ok THEN Fail ELSE
    LET auctionQuantity == ReadBytes(auctionType.rest, 8) IN IF ~auctionQuantity.ok THEN Fail ELSE
    LET auctionPrice == ReadBytes(auctionQuantity.rest, 8) IN IF ~auctionPrice.ok THEN Fail ELSE
    LET tradeId == ReadBytes(auctionPrice.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET saleCondition1 == ReadBytes(tradeId.rest, 1) IN IF ~saleCondition1.ok THEN Fail ELSE
    LET saleCondition2 == ReadBytes(saleCondition1.rest, 1) IN IF ~saleCondition2.ok THEN Fail ELSE
    LET saleCondition3 == ReadBytes(saleCondition2.rest, 1) IN IF ~saleCondition3.ok THEN Fail ELSE
    LET saleCondition4 == ReadBytes(saleCondition3.rest, 1) IN IF ~saleCondition4.ok THEN Fail ELSE
    Ok([ timestamp       |-> timestamp.value,
         securityId      |-> securityId.value,
         auctionId       |-> auctionId.value,
         auctionType     |-> auctionType.value,
         auctionQuantity |-> auctionQuantity.value,
         auctionPrice    |-> auctionPrice.value,
         tradeId         |-> tradeId.value,
         saleCondition1  |-> saleCondition1.value,
         saleCondition2  |-> saleCondition2.value,
         saleCondition3  |-> saleCondition3.value,
         saleCondition4  |-> saleCondition4.value ], saleCondition4.rest)

ZeroAuctionTradeMessage ==
    [ timestamp       |-> [i \in 1 .. 8 |-> 0],
      securityId      |-> [i \in 1 .. 2 |-> 0],
      auctionId       |-> [i \in 1 .. 8 |-> 0],
      auctionType     |-> [i \in 1 .. 1 |-> 0],
      auctionQuantity |-> [i \in 1 .. 8 |-> 0],
      auctionPrice    |-> [i \in 1 .. 8 |-> 0],
      tradeId         |-> [i \in 1 .. 8 |-> 0],
      saleCondition1  |-> [i \in 1 .. 1 |-> 0],
      saleCondition2  |-> [i \in 1 .. 1 |-> 0],
      saleCondition3  |-> [i \in 1 .. 1 |-> 0],
      saleCondition4  |-> [i \in 1 .. 1 |-> 0] ]

(* Auction Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionTradeMessage ==
    { ZeroAuctionTradeMessage }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.auctionType = one] : one \in Sample(1) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.auctionQuantity = one] : one \in Sample(8) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.auctionPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.saleCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.saleCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.saleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroAuctionTradeMessage EXCEPT !.saleCondition4 = one] : one \in Sample(1) }

(***************************************************************************)
(* Broken Auction Trade Message: 42 bytes                                  *)
(***************************************************************************)

BrokenAuctionTradeMessage ==
    [ timestamp               : Sample(8),
      securityId              : Sample(2),
      auctionId               : Sample(8),
      tradeId                 : Sample(8),
      originalAuctionQuantity : Sample(8),
      originalAuctionPrice    : Sample(8) ]

EncodeBrokenAuctionTradeMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.auctionId
        \o message.tradeId
        \o message.originalAuctionQuantity
        \o message.originalAuctionPrice

DecodeBrokenAuctionTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET auctionId == ReadBytes(securityId.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(auctionId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET originalAuctionQuantity == ReadBytes(tradeId.rest, 8) IN IF ~originalAuctionQuantity.ok THEN Fail ELSE
    LET originalAuctionPrice == ReadBytes(originalAuctionQuantity.rest, 8) IN IF ~originalAuctionPrice.ok THEN Fail ELSE
    Ok([ timestamp               |-> timestamp.value,
         securityId              |-> securityId.value,
         auctionId               |-> auctionId.value,
         tradeId                 |-> tradeId.value,
         originalAuctionQuantity |-> originalAuctionQuantity.value,
         originalAuctionPrice    |-> originalAuctionPrice.value ], originalAuctionPrice.rest)

ZeroBrokenAuctionTradeMessage ==
    [ timestamp               |-> [i \in 1 .. 8 |-> 0],
      securityId              |-> [i \in 1 .. 2 |-> 0],
      auctionId               |-> [i \in 1 .. 8 |-> 0],
      tradeId                 |-> [i \in 1 .. 8 |-> 0],
      originalAuctionQuantity |-> [i \in 1 .. 8 |-> 0],
      originalAuctionPrice    |-> [i \in 1 .. 8 |-> 0] ]

(* Broken Auction Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokenAuctionTradeMessage ==
    { ZeroBrokenAuctionTradeMessage }
        \cup { [ZeroBrokenAuctionTradeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroBrokenAuctionTradeMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroBrokenAuctionTradeMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroBrokenAuctionTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroBrokenAuctionTradeMessage EXCEPT !.originalAuctionQuantity = one] : one \in Sample(8) }
        \cup { [ZeroBrokenAuctionTradeMessage EXCEPT !.originalAuctionPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Corrected Auction Trade Message: 66 bytes                               *)
(***************************************************************************)

CorrectedAuctionTradeMessage ==
    [ timestamp                : Sample(8),
      securityId               : Sample(2),
      auctionId                : Sample(8),
      tradeId                  : Sample(8),
      originalAuctionQuantity  : Sample(8),
      originalAuctionPrice     : Sample(8),
      originalSaleCondition1   : Sample(1),
      originalSaleCondition2   : Sample(1),
      originalSaleCondition3   : Sample(1),
      originalSaleCondition4   : Sample(1),
      correctedAuctionQuantity : Sample(8),
      correctedAuctionPrice    : Sample(8),
      correctedSaleCondition1  : Sample(1),
      correctedSaleCondition2  : Sample(1),
      correctedSaleCondition3  : Sample(1),
      correctedSaleCondition4  : Sample(1) ]

EncodeCorrectedAuctionTradeMessage(message) ==
    message.timestamp
        \o message.securityId
        \o message.auctionId
        \o message.tradeId
        \o message.originalAuctionQuantity
        \o message.originalAuctionPrice
        \o message.originalSaleCondition1
        \o message.originalSaleCondition2
        \o message.originalSaleCondition3
        \o message.originalSaleCondition4
        \o message.correctedAuctionQuantity
        \o message.correctedAuctionPrice
        \o message.correctedSaleCondition1
        \o message.correctedSaleCondition2
        \o message.correctedSaleCondition3
        \o message.correctedSaleCondition4

DecodeCorrectedAuctionTradeMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET securityId == ReadBytes(timestamp.rest, 2) IN IF ~securityId.ok THEN Fail ELSE
    LET auctionId == ReadBytes(securityId.rest, 8) IN IF ~auctionId.ok THEN Fail ELSE
    LET tradeId == ReadBytes(auctionId.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET originalAuctionQuantity == ReadBytes(tradeId.rest, 8) IN IF ~originalAuctionQuantity.ok THEN Fail ELSE
    LET originalAuctionPrice == ReadBytes(originalAuctionQuantity.rest, 8) IN IF ~originalAuctionPrice.ok THEN Fail ELSE
    LET originalSaleCondition1 == ReadBytes(originalAuctionPrice.rest, 1) IN IF ~originalSaleCondition1.ok THEN Fail ELSE
    LET originalSaleCondition2 == ReadBytes(originalSaleCondition1.rest, 1) IN IF ~originalSaleCondition2.ok THEN Fail ELSE
    LET originalSaleCondition3 == ReadBytes(originalSaleCondition2.rest, 1) IN IF ~originalSaleCondition3.ok THEN Fail ELSE
    LET originalSaleCondition4 == ReadBytes(originalSaleCondition3.rest, 1) IN IF ~originalSaleCondition4.ok THEN Fail ELSE
    LET correctedAuctionQuantity == ReadBytes(originalSaleCondition4.rest, 8) IN IF ~correctedAuctionQuantity.ok THEN Fail ELSE
    LET correctedAuctionPrice == ReadBytes(correctedAuctionQuantity.rest, 8) IN IF ~correctedAuctionPrice.ok THEN Fail ELSE
    LET correctedSaleCondition1 == ReadBytes(correctedAuctionPrice.rest, 1) IN IF ~correctedSaleCondition1.ok THEN Fail ELSE
    LET correctedSaleCondition2 == ReadBytes(correctedSaleCondition1.rest, 1) IN IF ~correctedSaleCondition2.ok THEN Fail ELSE
    LET correctedSaleCondition3 == ReadBytes(correctedSaleCondition2.rest, 1) IN IF ~correctedSaleCondition3.ok THEN Fail ELSE
    LET correctedSaleCondition4 == ReadBytes(correctedSaleCondition3.rest, 1) IN IF ~correctedSaleCondition4.ok THEN Fail ELSE
    Ok([ timestamp                |-> timestamp.value,
         securityId               |-> securityId.value,
         auctionId                |-> auctionId.value,
         tradeId                  |-> tradeId.value,
         originalAuctionQuantity  |-> originalAuctionQuantity.value,
         originalAuctionPrice     |-> originalAuctionPrice.value,
         originalSaleCondition1   |-> originalSaleCondition1.value,
         originalSaleCondition2   |-> originalSaleCondition2.value,
         originalSaleCondition3   |-> originalSaleCondition3.value,
         originalSaleCondition4   |-> originalSaleCondition4.value,
         correctedAuctionQuantity |-> correctedAuctionQuantity.value,
         correctedAuctionPrice    |-> correctedAuctionPrice.value,
         correctedSaleCondition1  |-> correctedSaleCondition1.value,
         correctedSaleCondition2  |-> correctedSaleCondition2.value,
         correctedSaleCondition3  |-> correctedSaleCondition3.value,
         correctedSaleCondition4  |-> correctedSaleCondition4.value ], correctedSaleCondition4.rest)

ZeroCorrectedAuctionTradeMessage ==
    [ timestamp                |-> [i \in 1 .. 8 |-> 0],
      securityId               |-> [i \in 1 .. 2 |-> 0],
      auctionId                |-> [i \in 1 .. 8 |-> 0],
      tradeId                  |-> [i \in 1 .. 8 |-> 0],
      originalAuctionQuantity  |-> [i \in 1 .. 8 |-> 0],
      originalAuctionPrice     |-> [i \in 1 .. 8 |-> 0],
      originalSaleCondition1   |-> [i \in 1 .. 1 |-> 0],
      originalSaleCondition2   |-> [i \in 1 .. 1 |-> 0],
      originalSaleCondition3   |-> [i \in 1 .. 1 |-> 0],
      originalSaleCondition4   |-> [i \in 1 .. 1 |-> 0],
      correctedAuctionQuantity |-> [i \in 1 .. 8 |-> 0],
      correctedAuctionPrice    |-> [i \in 1 .. 8 |-> 0],
      correctedSaleCondition1  |-> [i \in 1 .. 1 |-> 0],
      correctedSaleCondition2  |-> [i \in 1 .. 1 |-> 0],
      correctedSaleCondition3  |-> [i \in 1 .. 1 |-> 0],
      correctedSaleCondition4  |-> [i \in 1 .. 1 |-> 0] ]

(* Corrected Auction Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedCorrectedAuctionTradeMessage ==
    { ZeroCorrectedAuctionTradeMessage }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.securityId = one] : one \in Sample(2) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.auctionId = one] : one \in Sample(8) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.originalAuctionQuantity = one] : one \in Sample(8) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.originalAuctionPrice = one] : one \in Sample(8) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.originalSaleCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.originalSaleCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.originalSaleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.originalSaleCondition4 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.correctedAuctionQuantity = one] : one \in Sample(8) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.correctedAuctionPrice = one] : one \in Sample(8) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.correctedSaleCondition1 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.correctedSaleCondition2 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.correctedSaleCondition3 = one] : one \in Sample(1) }
        \cup { [ZeroCorrectedAuctionTradeMessage EXCEPT !.correctedSaleCondition4 = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

InstrumentDirectoryMessageCode == 1  \* 0x01
RegShoRestrictionMessageCode == 2  \* 0x02
SecurityTradingStatusMessageCode == 3  \* 0x03
TradingSessionStatusMessageCode == 5  \* 0x05
TradeReportMessageCode == 10  \* 0x0a
TradeCancelMessageCode == 11  \* 0x0b
TradeCorrectMessageCode == 12  \* 0x0c
AuctionTradeMessageCode == 13  \* 0x0d
BrokenAuctionTradeMessageCode == 14  \* 0x0e
CorrectedAuctionTradeMessageCode == 15  \* 0x0f

Payload ==
    [ tag : {InstrumentDirectoryMessageCode}, body : InstrumentDirectoryMessage ]
        \cup [ tag : {RegShoRestrictionMessageCode}, body : RegShoRestrictionMessage ]
        \cup [ tag : {SecurityTradingStatusMessageCode}, body : SecurityTradingStatusMessage ]
        \cup [ tag : {TradingSessionStatusMessageCode}, body : TradingSessionStatusMessage ]
        \cup [ tag : {TradeReportMessageCode}, body : TradeReportMessage ]
        \cup [ tag : {TradeCancelMessageCode}, body : TradeCancelMessage ]
        \cup [ tag : {TradeCorrectMessageCode}, body : TradeCorrectMessage ]
        \cup [ tag : {AuctionTradeMessageCode}, body : AuctionTradeMessage ]
        \cup [ tag : {BrokenAuctionTradeMessageCode}, body : BrokenAuctionTradeMessage ]
        \cup [ tag : {CorrectedAuctionTradeMessageCode}, body : CorrectedAuctionTradeMessage ]

EncodePayload(message) ==
    CASE message.tag = InstrumentDirectoryMessageCode -> EncodeInstrumentDirectoryMessage(message.body)
      [] message.tag = RegShoRestrictionMessageCode -> EncodeRegShoRestrictionMessage(message.body)
      [] message.tag = SecurityTradingStatusMessageCode -> EncodeSecurityTradingStatusMessage(message.body)
      [] message.tag = TradingSessionStatusMessageCode -> EncodeTradingSessionStatusMessage(message.body)
      [] message.tag = TradeReportMessageCode -> EncodeTradeReportMessage(message.body)
      [] message.tag = TradeCancelMessageCode -> EncodeTradeCancelMessage(message.body)
      [] message.tag = TradeCorrectMessageCode -> EncodeTradeCorrectMessage(message.body)
      [] message.tag = AuctionTradeMessageCode -> EncodeAuctionTradeMessage(message.body)
      [] message.tag = BrokenAuctionTradeMessageCode -> EncodeBrokenAuctionTradeMessage(message.body)
      [] message.tag = CorrectedAuctionTradeMessageCode -> EncodeCorrectedAuctionTradeMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = InstrumentDirectoryMessageCode -> DecodeInstrumentDirectoryMessage(bytes)
              [] tag = RegShoRestrictionMessageCode -> DecodeRegShoRestrictionMessage(bytes)
              [] tag = SecurityTradingStatusMessageCode -> DecodeSecurityTradingStatusMessage(bytes)
              [] tag = TradingSessionStatusMessageCode -> DecodeTradingSessionStatusMessage(bytes)
              [] tag = TradeReportMessageCode -> DecodeTradeReportMessage(bytes)
              [] tag = TradeCancelMessageCode -> DecodeTradeCancelMessage(bytes)
              [] tag = TradeCorrectMessageCode -> DecodeTradeCorrectMessage(bytes)
              [] tag = AuctionTradeMessageCode -> DecodeAuctionTradeMessage(bytes)
              [] tag = BrokenAuctionTradeMessageCode -> DecodeBrokenAuctionTradeMessage(bytes)
              [] tag = CorrectedAuctionTradeMessageCode -> DecodeCorrectedAuctionTradeMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> InstrumentDirectoryMessageCode, body |-> ZeroInstrumentDirectoryMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> InstrumentDirectoryMessageCode, body |-> one] : one \in CheckedInstrumentDirectoryMessage }
        \cup { [tag |-> RegShoRestrictionMessageCode, body |-> one] : one \in CheckedRegShoRestrictionMessage }
        \cup { [tag |-> SecurityTradingStatusMessageCode, body |-> one] : one \in CheckedSecurityTradingStatusMessage }
        \cup { [tag |-> TradingSessionStatusMessageCode, body |-> one] : one \in CheckedTradingSessionStatusMessage }
        \cup { [tag |-> TradeReportMessageCode, body |-> one] : one \in CheckedTradeReportMessage }
        \cup { [tag |-> TradeCancelMessageCode, body |-> one] : one \in CheckedTradeCancelMessage }
        \cup { [tag |-> TradeCorrectMessageCode, body |-> one] : one \in CheckedTradeCorrectMessage }
        \cup { [tag |-> AuctionTradeMessageCode, body |-> one] : one \in CheckedAuctionTradeMessage }
        \cup { [tag |-> BrokenAuctionTradeMessageCode, body |-> one] : one \in CheckedBrokenAuctionTradeMessage }
        \cup { [tag |-> CorrectedAuctionTradeMessageCode, body |-> one] : one \in CheckedCorrectedAuctionTradeMessage }

(***************************************************************************)
(* Sbe Message, framed by Block Length                                     *)
(***************************************************************************)

SbeMessage ==
    [ schemaId : Sample(1),
      version  : Sample(2),
      payload  : Payload ]

EncodeSbeMessageBody(message) ==
    EncodeUIntBE(message.payload.tag, 1)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

(* Block Length counts the bytes it frames, so it is written from them *)
EncodeSbeMessage(message) ==
    LET body == EncodeSbeMessageBody(message)
    IN  EncodeUIntBE(Len(body) - 4, 2) \o body

DecodeSbeMessageBody(bytes) ==
    LET templateId == ReadUIntBE(bytes, 1) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 1) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ schemaId |-> schemaId.value,
         version  |-> version.value,
         payload  |-> payload.value ], payload.rest)

DecodeSbeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value + 4 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
        body   == DecodeSbeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroSbeMessage ==
    [ schemaId |-> [i \in 1 .. 1 |-> 0],
      version  |-> [i \in 1 .. 2 |-> 0],
      payload  |-> ZeroPayload ]

(* Sbe Message at zero, then each field in turn at the values it is checked at *)
CheckedSbeMessage ==
    { ZeroSbeMessage }
        \cup { [ZeroSbeMessage EXCEPT !.schemaId = one] : one \in Sample(1) }
        \cup { [ZeroSbeMessage EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroSbeMessage EXCEPT !.payload = one] : one \in CheckedPayload }

(***************************************************************************)
(* Message, framed by Message Length                                       *)
(***************************************************************************)

Message ==
    [ sbeMessage : SbeMessage ]

EncodeMessageBody(message) ==
    EncodeSbeMessage(message.sbeMessage)

(* Message Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(Len(body), 2) \o body

DecodeMessageBody(bytes) ==
    LET sbeMessage == DecodeSbeMessage(bytes) IN IF ~sbeMessage.ok THEN Fail ELSE
    Ok([ sbeMessage |-> sbeMessage.value ], sbeMessage.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    IF Len(length.rest) < length.value THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, length.value)
        beyond == SubSeq(length.rest, length.value + 1, Len(length.rest))
        body   == DecodeMessageBody(framed)
    IN  IF ~body.ok \/ body.rest # << >> THEN Fail ELSE
    Ok(body.value, beyond)

ZeroMessage ==
    [ sbeMessage |-> ZeroSbeMessage ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.sbeMessage = one] : one \in CheckedSbeMessage }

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
OneMessage == { ZeroMessage }

(***************************************************************************)
(* Sequenced Message                                                       *)
(***************************************************************************)

SequencedMessage ==
    [ message : SampleLists(OneMessage) ]

EncodeSequencedMessage(message) ==
    EncodeUIntBE(Len(message.message), 2)
        \o EncodeMessageList(message.message)

DecodeSequencedMessage(bytes) ==
    LET messageCount == ReadUIntBE(bytes, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET message == ReadMessageList(messageCount.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ message |-> message.value ], message.rest)

ZeroSequencedMessage ==
    [ message |-> << >> ]

(* Sequenced Message at zero, then each field in turn at the values it is checked at *)
CheckedSequencedMessage ==
    { ZeroSequencedMessage }
        \cup { [ZeroSequencedMessage EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

(***************************************************************************)
(* Sequenced Messages, selected by Message Type                            *)
(***************************************************************************)

HeartbeatCode == 0  \* 0x00
SessionShutdownCode == 1  \* 0x01
SequencedMessageCode == 2  \* 0x02

SequencedMessages ==
    [ tag : {HeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {SessionShutdownCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {SequencedMessageCode}, body : SequencedMessage ]

EncodeSequencedMessages(message) ==
    CASE message.tag = HeartbeatCode -> << >>
      [] message.tag = SessionShutdownCode -> << >>
      [] message.tag = SequencedMessageCode -> EncodeSequencedMessage(message.body)

DecodeSequencedMessages(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = SessionShutdownCode -> Ok([empty |-> 0], bytes)
              [] tag = SequencedMessageCode -> DecodeSequencedMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroSequencedMessages == [tag |-> HeartbeatCode, body |-> [empty |-> 0]]

(* Each Sequenced Messages in turn, at the values the message it names is checked at *)
CheckedSequencedMessages ==
    { [tag |-> HeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> SessionShutdownCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> SequencedMessageCode, body |-> one] : one \in CheckedSequencedMessage }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ headerLength      : Sample(1),
      sessionId         : Sample(8),
      sequenceNumber    : Sample(8),
      sequencedMessages : SequencedMessages ]

EncodePacket(message) ==
    EncodeUIntBE(message.sequencedMessages.tag, 1)
        \o message.headerLength
        \o message.sessionId
        \o message.sequenceNumber
        \o EncodeSequencedMessages(message.sequencedMessages)

DecodePacket(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET headerLength == ReadBytes(messageType.rest, 1) IN IF ~headerLength.ok THEN Fail ELSE
    LET sessionId == ReadBytes(headerLength.rest, 8) IN IF ~sessionId.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(sessionId.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET sequencedMessages == DecodeSequencedMessages(messageType.value, sequenceNumber.rest) IN IF ~sequencedMessages.ok THEN Fail ELSE
    Ok([ headerLength      |-> headerLength.value,
         sessionId         |-> sessionId.value,
         sequenceNumber    |-> sequenceNumber.value,
         sequencedMessages |-> sequencedMessages.value ], sequencedMessages.rest)

ZeroPacket ==
    [ headerLength      |-> [i \in 1 .. 1 |-> 0],
      sessionId         |-> [i \in 1 .. 8 |-> 0],
      sequenceNumber    |-> [i \in 1 .. 8 |-> 0],
      sequencedMessages |-> ZeroSequencedMessages ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.headerLength = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sessionId = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroPacket EXCEPT !.sequencedMessages = one] : one \in CheckedSequencedMessages }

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

(* Every Instrument Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentDirectoryMessage ==
    \A message \in CheckedInstrumentDirectoryMessage :
        LET read == DecodeInstrumentDirectoryMessage(EncodeInstrumentDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reg Sho Restriction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRegShoRestrictionMessage ==
    \A message \in CheckedRegShoRestrictionMessage :
        LET read == DecodeRegShoRestrictionMessage(EncodeRegShoRestrictionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Trading Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityTradingStatusMessage ==
    \A message \in CheckedSecurityTradingStatusMessage :
        LET read == DecodeSecurityTradingStatusMessage(EncodeSecurityTradingStatusMessage(message))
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

(* Every Trade Report Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeReportMessage ==
    \A message \in CheckedTradeReportMessage :
        LET read == DecodeTradeReportMessage(EncodeTradeReportMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Cancel Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCancelMessage ==
    \A message \in CheckedTradeCancelMessage :
        LET read == DecodeTradeCancelMessage(EncodeTradeCancelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Correct Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeCorrectMessage ==
    \A message \in CheckedTradeCorrectMessage :
        LET read == DecodeTradeCorrectMessage(EncodeTradeCorrectMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionTradeMessage ==
    \A message \in CheckedAuctionTradeMessage :
        LET read == DecodeAuctionTradeMessage(EncodeAuctionTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Broken Auction Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokenAuctionTradeMessage ==
    \A message \in CheckedBrokenAuctionTradeMessage :
        LET read == DecodeBrokenAuctionTradeMessage(EncodeBrokenAuctionTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Corrected Auction Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCorrectedAuctionTradeMessage ==
    \A message \in CheckedCorrectedAuctionTradeMessage :
        LET read == DecodeCorrectedAuctionTradeMessage(EncodeCorrectedAuctionTradeMessage(message))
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

(* Every Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMessage ==
    \A message \in CheckedMessage :
        LET read == DecodeMessage(EncodeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequenced Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequencedMessage ==
    \A message \in CheckedSequencedMessage :
        LET read == DecodeSequencedMessage(EncodeSequencedMessage(message))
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

(* A Sequenced Messages is selected by the Message Type it is written under *)
SelectsSequencedMessages ==
    \A message \in CheckedSequencedMessages :
        LET sent == EncodeSequencedMessages(message)
            read == DecodeSequencedMessages(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Block Length is written from the bytes it frames *)
FramesSbeMessage ==
    \A message \in CheckedSbeMessage :
        LET bytes == EncodeSbeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 1, 2)) = Len(bytes) - 6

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

(* Instrument Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentDirectoryMessage ==
    << [ value |-> [ timestamp    |-> Placed(1, 8),
                     securityId   |-> Placed(9, 2),
                     symbol       |-> Placed(11, 6),
                     symbolSfx    |-> Placed(17, 6),
                     roundLot     |-> Placed(23, 4),
                     isTestSymbol |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Instrument Directory Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentDirectoryMessage ==
    \A at \in DOMAIN LaidInstrumentDirectoryMessage :
        LET laid == LaidInstrumentDirectoryMessage[at]
            read == DecodeInstrumentDirectoryMessage(laid.sent)
        IN  /\ EncodeInstrumentDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reg Sho Restriction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegShoRestrictionMessage ==
    << [ value |-> [ timestamp            |-> Placed(1, 8),
                     securityId           |-> Placed(9, 2),
                     shortSaleRestriction |-> Placed(11, 1) ],
         sent  |-> Placed(1, 11) ] >>

(* Reg Sho Restriction Message writes every byte where the model places it, and reads it from there *)
LayoutRegShoRestrictionMessage ==
    \A at \in DOMAIN LaidRegShoRestrictionMessage :
        LET laid == LaidRegShoRestrictionMessage[at]
            read == DecodeRegShoRestrictionMessage(laid.sent)
        IN  /\ EncodeRegShoRestrictionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityTradingStatusMessage ==
    << [ value |-> [ timestamp                   |-> Placed(1, 8),
                     securityId                  |-> Placed(9, 2),
                     securityTradingStatus       |-> Placed(11, 1),
                     securityTradingStatusReason |-> Placed(12, 1),
                     haltReason                  |-> Placed(13, 1) ],
         sent  |-> Placed(1, 13) ] >>

(* Security Trading Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityTradingStatusMessage ==
    \A at \in DOMAIN LaidSecurityTradingStatusMessage :
        LET laid == LaidSecurityTradingStatusMessage[at]
            read == DecodeSecurityTradingStatusMessage(laid.sent)
        IN  /\ EncodeSecurityTradingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Session Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingSessionStatusMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     tradingSession |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Trading Session Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingSessionStatusMessage ==
    \A at \in DOMAIN LaidTradingSessionStatusMessage :
        LET laid == LaidTradingSessionStatusMessage[at]
            read == DecodeTradingSessionStatusMessage(laid.sent)
        IN  /\ EncodeTradingSessionStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Report Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeReportMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     securityId     |-> Placed(9, 2),
                     tradeId        |-> Placed(11, 8),
                     tradeQty       |-> Placed(19, 4),
                     tradePrice     |-> Placed(23, 8),
                     saleCondition1 |-> Placed(31, 1),
                     saleCondition2 |-> Placed(32, 1),
                     saleCondition3 |-> Placed(33, 1),
                     saleCondition4 |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Trade Report Message writes every byte where the model places it, and reads it from there *)
LayoutTradeReportMessage ==
    \A at \in DOMAIN LaidTradeReportMessage :
        LET laid == LaidTradeReportMessage[at]
            read == DecodeTradeReportMessage(laid.sent)
        IN  /\ EncodeTradeReportMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Cancel Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCancelMessage ==
    << [ value |-> [ timestamp      |-> Placed(1, 8),
                     securityId     |-> Placed(9, 2),
                     tradeId        |-> Placed(11, 8),
                     tradeQty       |-> Placed(19, 4),
                     lastPrice      |-> Placed(23, 8),
                     saleCondition1 |-> Placed(31, 1),
                     saleCondition2 |-> Placed(32, 1),
                     saleCondition3 |-> Placed(33, 1),
                     saleCondition4 |-> Placed(34, 1) ],
         sent  |-> Placed(1, 34) ] >>

(* Trade Cancel Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCancelMessage ==
    \A at \in DOMAIN LaidTradeCancelMessage :
        LET laid == LaidTradeCancelMessage[at]
            read == DecodeTradeCancelMessage(laid.sent)
        IN  /\ EncodeTradeCancelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Correct Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeCorrectMessage ==
    << [ value |-> [ timestamp               |-> Placed(1, 8),
                     securityId              |-> Placed(9, 2),
                     tradeId                 |-> Placed(11, 8),
                     originalTradeQty        |-> Placed(19, 4),
                     originalTradePrice      |-> Placed(23, 8),
                     originalSaleCondition1  |-> Placed(31, 1),
                     originalSaleCondition2  |-> Placed(32, 1),
                     originalSaleCondition3  |-> Placed(33, 1),
                     originalSaleCondition4  |-> Placed(34, 1),
                     correctedTradeQty       |-> Placed(35, 4),
                     correctedTradePrice     |-> Placed(39, 8),
                     correctedSaleCondition1 |-> Placed(47, 1),
                     correctedSaleCondition2 |-> Placed(48, 1),
                     correctedSaleCondition3 |-> Placed(49, 1),
                     correctedSaleCondition4 |-> Placed(50, 1) ],
         sent  |-> Placed(1, 50) ] >>

(* Trade Correct Message writes every byte where the model places it, and reads it from there *)
LayoutTradeCorrectMessage ==
    \A at \in DOMAIN LaidTradeCorrectMessage :
        LET laid == LaidTradeCorrectMessage[at]
            read == DecodeTradeCorrectMessage(laid.sent)
        IN  /\ EncodeTradeCorrectMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionTradeMessage ==
    << [ value |-> [ timestamp       |-> Placed(1, 8),
                     securityId      |-> Placed(9, 2),
                     auctionId       |-> Placed(11, 8),
                     auctionType     |-> Placed(19, 1),
                     auctionQuantity |-> Placed(20, 8),
                     auctionPrice    |-> Placed(28, 8),
                     tradeId         |-> Placed(36, 8),
                     saleCondition1  |-> Placed(44, 1),
                     saleCondition2  |-> Placed(45, 1),
                     saleCondition3  |-> Placed(46, 1),
                     saleCondition4  |-> Placed(47, 1) ],
         sent  |-> Placed(1, 47) ] >>

(* Auction Trade Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionTradeMessage ==
    \A at \in DOMAIN LaidAuctionTradeMessage :
        LET laid == LaidAuctionTradeMessage[at]
            read == DecodeAuctionTradeMessage(laid.sent)
        IN  /\ EncodeAuctionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Broken Auction Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokenAuctionTradeMessage ==
    << [ value |-> [ timestamp               |-> Placed(1, 8),
                     securityId              |-> Placed(9, 2),
                     auctionId               |-> Placed(11, 8),
                     tradeId                 |-> Placed(19, 8),
                     originalAuctionQuantity |-> Placed(27, 8),
                     originalAuctionPrice    |-> Placed(35, 8) ],
         sent  |-> Placed(1, 42) ] >>

(* Broken Auction Trade Message writes every byte where the model places it, and reads it from there *)
LayoutBrokenAuctionTradeMessage ==
    \A at \in DOMAIN LaidBrokenAuctionTradeMessage :
        LET laid == LaidBrokenAuctionTradeMessage[at]
            read == DecodeBrokenAuctionTradeMessage(laid.sent)
        IN  /\ EncodeBrokenAuctionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Corrected Auction Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCorrectedAuctionTradeMessage ==
    << [ value |-> [ timestamp                |-> Placed(1, 8),
                     securityId               |-> Placed(9, 2),
                     auctionId                |-> Placed(11, 8),
                     tradeId                  |-> Placed(19, 8),
                     originalAuctionQuantity  |-> Placed(27, 8),
                     originalAuctionPrice     |-> Placed(35, 8),
                     originalSaleCondition1   |-> Placed(43, 1),
                     originalSaleCondition2   |-> Placed(44, 1),
                     originalSaleCondition3   |-> Placed(45, 1),
                     originalSaleCondition4   |-> Placed(46, 1),
                     correctedAuctionQuantity |-> Placed(47, 8),
                     correctedAuctionPrice    |-> Placed(55, 8),
                     correctedSaleCondition1  |-> Placed(63, 1),
                     correctedSaleCondition2  |-> Placed(64, 1),
                     correctedSaleCondition3  |-> Placed(65, 1),
                     correctedSaleCondition4  |-> Placed(66, 1) ],
         sent  |-> Placed(1, 66) ] >>

(* Corrected Auction Trade Message writes every byte where the model places it, and reads it from there *)
LayoutCorrectedAuctionTradeMessage ==
    \A at \in DOMAIN LaidCorrectedAuctionTradeMessage :
        LET laid == LaidCorrectedAuctionTradeMessage[at]
            read == DecodeCorrectedAuctionTradeMessage(laid.sent)
        IN  /\ EncodeCorrectedAuctionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sbe Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSbeMessage ==
    LET first ==
            [ schemaId |-> Placed(4, 1),
              version  |-> Placed(5, 2),
              payload  |-> [tag |-> InstrumentDirectoryMessageCode, body |-> LaidInstrumentDirectoryMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<0, 27, 1>> \o Placed(4, 3) \o LaidInstrumentDirectoryMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RegShoRestrictionMessageCode, body |-> LaidRegShoRestrictionMessage[1].value]],
         sent  |-> <<0, 11, 2>> \o Placed(4, 3) \o LaidRegShoRestrictionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityTradingStatusMessageCode, body |-> LaidSecurityTradingStatusMessage[1].value]],
         sent  |-> <<0, 13, 3>> \o Placed(4, 3) \o LaidSecurityTradingStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradingSessionStatusMessageCode, body |-> LaidTradingSessionStatusMessage[1].value]],
         sent  |-> <<0, 9, 5>> \o Placed(4, 3) \o LaidTradingSessionStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeReportMessageCode, body |-> LaidTradeReportMessage[1].value]],
         sent  |-> <<0, 34, 10>> \o Placed(4, 3) \o LaidTradeReportMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeCancelMessageCode, body |-> LaidTradeCancelMessage[1].value]],
         sent  |-> <<0, 34, 11>> \o Placed(4, 3) \o LaidTradeCancelMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeCorrectMessageCode, body |-> LaidTradeCorrectMessage[1].value]],
         sent  |-> <<0, 50, 12>> \o Placed(4, 3) \o LaidTradeCorrectMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AuctionTradeMessageCode, body |-> LaidAuctionTradeMessage[1].value]],
         sent  |-> <<0, 47, 13>> \o Placed(4, 3) \o LaidAuctionTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BrokenAuctionTradeMessageCode, body |-> LaidBrokenAuctionTradeMessage[1].value]],
         sent  |-> <<0, 42, 14>> \o Placed(4, 3) \o LaidBrokenAuctionTradeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> CorrectedAuctionTradeMessageCode, body |-> LaidCorrectedAuctionTradeMessage[1].value]],
         sent  |-> <<0, 66, 15>> \o Placed(4, 3) \o LaidCorrectedAuctionTradeMessage[1].sent ] >>

(* Sbe Message writes every byte where the model places it, and reads it from there *)
LayoutSbeMessage ==
    \A at \in DOMAIN LaidSbeMessage :
        LET laid == LaidSbeMessage[at]
            read == DecodeSbeMessage(laid.sent)
        IN  /\ EncodeSbeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ sbeMessage |-> LaidSbeMessage[1].value ],
         sent  |-> <<0, 33>> \o LaidSbeMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequenced Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequencedMessage ==
    << [ value |-> [ message |-> <<LaidMessage[1].value, LaidMessage[1].value>> ],
         sent  |-> <<0, 2>> \o LaidMessage[1].sent \o LaidMessage[1].sent ] >>

(* Sequenced Message writes every byte where the model places it, and reads it from there *)
LayoutSequencedMessage ==
    \A at \in DOMAIN LaidSequencedMessage :
        LET laid == LaidSequencedMessage[at]
            read == DecodeSequencedMessage(laid.sent)
        IN  /\ EncodeSequencedMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    LET first ==
            [ headerLength      |-> Placed(2, 1),
              sessionId         |-> Placed(3, 8),
              sequenceNumber    |-> Placed(11, 8),
              sequencedMessages |-> [tag |-> HeartbeatCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> <<0>> \o Placed(2, 17) ],
       [ value |-> [first EXCEPT !.sequencedMessages = [tag |-> SessionShutdownCode, body |-> [empty |-> 0]]],
         sent  |-> <<1>> \o Placed(2, 17) ],
       [ value |-> [first EXCEPT !.sequencedMessages = [tag |-> SequencedMessageCode, body |-> LaidSequencedMessage[1].value]],
         sent  |-> <<2>> \o Placed(2, 17) \o LaidSequencedMessage[1].sent ] >>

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

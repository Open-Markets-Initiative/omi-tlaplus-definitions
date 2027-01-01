----------------- MODULE AsiaNextDerivatives_Snapshot_v1_3 -----------------
(***************************************************************************)
(* AsiaNext Market Data Snapshot v1.3                                      *)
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
(* Snapshot Start Message: 16 bytes                                        *)
(***************************************************************************)

SnapshotStartMessage ==
    [ streamSeqNo   : Sample(4),
      securityCount : Sample(4),
      timestamp     : Sample(8) ]

EncodeSnapshotStartMessage(message) ==
    message.streamSeqNo
        \o message.securityCount
        \o message.timestamp

DecodeSnapshotStartMessage(bytes) ==
    LET streamSeqNo == ReadBytes(bytes, 4) IN IF ~streamSeqNo.ok THEN Fail ELSE
    LET securityCount == ReadBytes(streamSeqNo.rest, 4) IN IF ~securityCount.ok THEN Fail ELSE
    LET timestamp == ReadBytes(securityCount.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    Ok([ streamSeqNo   |-> streamSeqNo.value,
         securityCount |-> securityCount.value,
         timestamp     |-> timestamp.value ], timestamp.rest)

ZeroSnapshotStartMessage ==
    [ streamSeqNo   |-> [i \in 1 .. 4 |-> 0],
      securityCount |-> [i \in 1 .. 4 |-> 0],
      timestamp     |-> [i \in 1 .. 8 |-> 0] ]

(* Snapshot Start Message at zero, then each field in turn at the values it is checked at *)
CheckedSnapshotStartMessage ==
    { ZeroSnapshotStartMessage }
        \cup { [ZeroSnapshotStartMessage EXCEPT !.streamSeqNo = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotStartMessage EXCEPT !.securityCount = one] : one \in Sample(4) }
        \cup { [ZeroSnapshotStartMessage EXCEPT !.timestamp = one] : one \in Sample(8) }

(***************************************************************************)
(* Book Status Message: 32 bytes                                           *)
(***************************************************************************)

BookStatusMessage ==
    [ securityId      : Sample(4),
      tradingStatus   : Sample(1),
      marketFlags     : Sample(1),
      entries         : Sample(2),
      closingBuyQty   : Sample(8),
      closingSellQty  : Sample(8),
      indicativePrice : Sample(8) ]

EncodeBookStatusMessage(message) ==
    message.securityId
        \o message.tradingStatus
        \o message.marketFlags
        \o message.entries
        \o message.closingBuyQty
        \o message.closingSellQty
        \o message.indicativePrice

DecodeBookStatusMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(securityId.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET marketFlags == ReadBytes(tradingStatus.rest, 1) IN IF ~marketFlags.ok THEN Fail ELSE
    LET entries == ReadBytes(marketFlags.rest, 2) IN IF ~entries.ok THEN Fail ELSE
    LET closingBuyQty == ReadBytes(entries.rest, 8) IN IF ~closingBuyQty.ok THEN Fail ELSE
    LET closingSellQty == ReadBytes(closingBuyQty.rest, 8) IN IF ~closingSellQty.ok THEN Fail ELSE
    LET indicativePrice == ReadBytes(closingSellQty.rest, 8) IN IF ~indicativePrice.ok THEN Fail ELSE
    Ok([ securityId      |-> securityId.value,
         tradingStatus   |-> tradingStatus.value,
         marketFlags     |-> marketFlags.value,
         entries         |-> entries.value,
         closingBuyQty   |-> closingBuyQty.value,
         closingSellQty  |-> closingSellQty.value,
         indicativePrice |-> indicativePrice.value ], indicativePrice.rest)

ZeroBookStatusMessage ==
    [ securityId      |-> [i \in 1 .. 4 |-> 0],
      tradingStatus   |-> [i \in 1 .. 1 |-> 0],
      marketFlags     |-> [i \in 1 .. 1 |-> 0],
      entries         |-> [i \in 1 .. 2 |-> 0],
      closingBuyQty   |-> [i \in 1 .. 8 |-> 0],
      closingSellQty  |-> [i \in 1 .. 8 |-> 0],
      indicativePrice |-> [i \in 1 .. 8 |-> 0] ]

(* Book Status Message at zero, then each field in turn at the values it is checked at *)
CheckedBookStatusMessage ==
    { ZeroBookStatusMessage }
        \cup { [ZeroBookStatusMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroBookStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroBookStatusMessage EXCEPT !.marketFlags = one] : one \in Sample(1) }
        \cup { [ZeroBookStatusMessage EXCEPT !.entries = one] : one \in Sample(2) }
        \cup { [ZeroBookStatusMessage EXCEPT !.closingBuyQty = one] : one \in Sample(8) }
        \cup { [ZeroBookStatusMessage EXCEPT !.closingSellQty = one] : one \in Sample(8) }
        \cup { [ZeroBookStatusMessage EXCEPT !.indicativePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Book Entry Message: 29 bytes                                            *)
(***************************************************************************)

BookEntryMessage ==
    [ securityId : Sample(4),
      side       : Sample(1),
      quantity   : Sample(8),
      price      : Sample(8),
      orderRef   : Sample(8) ]

EncodeBookEntryMessage(message) ==
    message.securityId
        \o message.side
        \o message.quantity
        \o message.price
        \o message.orderRef

DecodeBookEntryMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET side == ReadBytes(securityId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET quantity == ReadBytes(side.rest, 8) IN IF ~quantity.ok THEN Fail ELSE
    LET price == ReadBytes(quantity.rest, 8) IN IF ~price.ok THEN Fail ELSE
    LET orderRef == ReadBytes(price.rest, 8) IN IF ~orderRef.ok THEN Fail ELSE
    Ok([ securityId |-> securityId.value,
         side       |-> side.value,
         quantity   |-> quantity.value,
         price      |-> price.value,
         orderRef   |-> orderRef.value ], orderRef.rest)

ZeroBookEntryMessage ==
    [ securityId |-> [i \in 1 .. 4 |-> 0],
      side       |-> [i \in 1 .. 1 |-> 0],
      quantity   |-> [i \in 1 .. 8 |-> 0],
      price      |-> [i \in 1 .. 8 |-> 0],
      orderRef   |-> [i \in 1 .. 8 |-> 0] ]

(* Book Entry Message at zero, then each field in turn at the values it is checked at *)
CheckedBookEntryMessage ==
    { ZeroBookEntryMessage }
        \cup { [ZeroBookEntryMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroBookEntryMessage EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroBookEntryMessage EXCEPT !.quantity = one] : one \in Sample(8) }
        \cup { [ZeroBookEntryMessage EXCEPT !.price = one] : one \in Sample(8) }
        \cup { [ZeroBookEntryMessage EXCEPT !.orderRef = one] : one \in Sample(8) }

(***************************************************************************)
(* Tick Table Data Message: 27 bytes                                       *)
(***************************************************************************)

TickTableDataMessage ==
    [ tickTableId : Sample(1),
      name        : Sample(10),
      threshold   : Sample(8),
      tickSize    : Sample(8) ]

EncodeTickTableDataMessage(message) ==
    message.tickTableId
        \o message.name
        \o message.threshold
        \o message.tickSize

DecodeTickTableDataMessage(bytes) ==
    LET tickTableId == ReadBytes(bytes, 1) IN IF ~tickTableId.ok THEN Fail ELSE
    LET name == ReadBytes(tickTableId.rest, 10) IN IF ~name.ok THEN Fail ELSE
    LET threshold == ReadBytes(name.rest, 8) IN IF ~threshold.ok THEN Fail ELSE
    LET tickSize == ReadBytes(threshold.rest, 8) IN IF ~tickSize.ok THEN Fail ELSE
    Ok([ tickTableId |-> tickTableId.value,
         name        |-> name.value,
         threshold   |-> threshold.value,
         tickSize    |-> tickSize.value ], tickSize.rest)

ZeroTickTableDataMessage ==
    [ tickTableId |-> [i \in 1 .. 1 |-> 0],
      name        |-> [i \in 1 .. 10 |-> 0],
      threshold   |-> [i \in 1 .. 8 |-> 0],
      tickSize    |-> [i \in 1 .. 8 |-> 0] ]

(* Tick Table Data Message at zero, then each field in turn at the values it is checked at *)
CheckedTickTableDataMessage ==
    { ZeroTickTableDataMessage }
        \cup { [ZeroTickTableDataMessage EXCEPT !.tickTableId = one] : one \in Sample(1) }
        \cup { [ZeroTickTableDataMessage EXCEPT !.name = one] : one \in Sample(10) }
        \cup { [ZeroTickTableDataMessage EXCEPT !.threshold = one] : one \in Sample(8) }
        \cup { [ZeroTickTableDataMessage EXCEPT !.tickSize = one] : one \in Sample(8) }

(***************************************************************************)
(* Lot Size Composite: 9 bytes                                             *)
(***************************************************************************)

LotSizeComposite ==
    [ lotSize        : Sample(8),
      lotSizeDecimal : Sample(1) ]

EncodeLotSizeComposite(message) ==
    message.lotSize
        \o message.lotSizeDecimal

DecodeLotSizeComposite(bytes) ==
    LET lotSize == ReadBytes(bytes, 8) IN IF ~lotSize.ok THEN Fail ELSE
    LET lotSizeDecimal == ReadBytes(lotSize.rest, 1) IN IF ~lotSizeDecimal.ok THEN Fail ELSE
    Ok([ lotSize        |-> lotSize.value,
         lotSizeDecimal |-> lotSizeDecimal.value ], lotSizeDecimal.rest)

ZeroLotSizeComposite ==
    [ lotSize        |-> [i \in 1 .. 8 |-> 0],
      lotSizeDecimal |-> [i \in 1 .. 1 |-> 0] ]

(* Lot Size Composite at zero, then each field in turn at the values it is checked at *)
CheckedLotSizeComposite ==
    { ZeroLotSizeComposite }
        \cup { [ZeroLotSizeComposite EXCEPT !.lotSize = one] : one \in Sample(8) }
        \cup { [ZeroLotSizeComposite EXCEPT !.lotSizeDecimal = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Definition Message: 61 bytes                                   *)
(***************************************************************************)

SecurityDefinitionMessage ==
    [ securityId       : Sample(4),
      umtf             : Sample(6),
      isin             : Sample(12),
      currency         : Sample(3),
      mic              : Sample(4),
      tickTableId      : Sample(1),
      flags            : Sample(2),
      exchangeSymbol   : Sample(20),
      lotSizeComposite : LotSizeComposite ]

EncodeSecurityDefinitionMessage(message) ==
    message.securityId
        \o message.umtf
        \o message.isin
        \o message.currency
        \o message.mic
        \o message.tickTableId
        \o message.flags
        \o message.exchangeSymbol
        \o EncodeLotSizeComposite(message.lotSizeComposite)

DecodeSecurityDefinitionMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET umtf == ReadBytes(securityId.rest, 6) IN IF ~umtf.ok THEN Fail ELSE
    LET isin == ReadBytes(umtf.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET currency == ReadBytes(isin.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET mic == ReadBytes(currency.rest, 4) IN IF ~mic.ok THEN Fail ELSE
    LET tickTableId == ReadBytes(mic.rest, 1) IN IF ~tickTableId.ok THEN Fail ELSE
    LET flags == ReadBytes(tickTableId.rest, 2) IN IF ~flags.ok THEN Fail ELSE
    LET exchangeSymbol == ReadBytes(flags.rest, 20) IN IF ~exchangeSymbol.ok THEN Fail ELSE
    LET lotSizeComposite == DecodeLotSizeComposite(exchangeSymbol.rest) IN IF ~lotSizeComposite.ok THEN Fail ELSE
    Ok([ securityId       |-> securityId.value,
         umtf             |-> umtf.value,
         isin             |-> isin.value,
         currency         |-> currency.value,
         mic              |-> mic.value,
         tickTableId      |-> tickTableId.value,
         flags            |-> flags.value,
         exchangeSymbol   |-> exchangeSymbol.value,
         lotSizeComposite |-> lotSizeComposite.value ], lotSizeComposite.rest)

ZeroSecurityDefinitionMessage ==
    [ securityId       |-> [i \in 1 .. 4 |-> 0],
      umtf             |-> [i \in 1 .. 6 |-> 0],
      isin             |-> [i \in 1 .. 12 |-> 0],
      currency         |-> [i \in 1 .. 3 |-> 0],
      mic              |-> [i \in 1 .. 4 |-> 0],
      tickTableId      |-> [i \in 1 .. 1 |-> 0],
      flags            |-> [i \in 1 .. 2 |-> 0],
      exchangeSymbol   |-> [i \in 1 .. 20 |-> 0],
      lotSizeComposite |-> ZeroLotSizeComposite ]

(* Security Definition Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionMessage ==
    { ZeroSecurityDefinitionMessage }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.umtf = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.mic = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.tickTableId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.flags = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.exchangeSymbol = one] : one \in Sample(20) }
        \cup { [ZeroSecurityDefinitionMessage EXCEPT !.lotSizeComposite = one] : one \in CheckedLotSizeComposite }

(***************************************************************************)
(* Lot Size Composite: 9 bytes                                             *)
(***************************************************************************)

LotSizeComposite2 ==
    [ lotSize        : Sample(8),
      lotSizeDecimal : Sample(1) ]

EncodeLotSizeComposite2(message) ==
    message.lotSize
        \o message.lotSizeDecimal

DecodeLotSizeComposite2(bytes) ==
    LET lotSize == ReadBytes(bytes, 8) IN IF ~lotSize.ok THEN Fail ELSE
    LET lotSizeDecimal == ReadBytes(lotSize.rest, 1) IN IF ~lotSizeDecimal.ok THEN Fail ELSE
    Ok([ lotSize        |-> lotSize.value,
         lotSizeDecimal |-> lotSizeDecimal.value ], lotSizeDecimal.rest)

ZeroLotSizeComposite2 ==
    [ lotSize        |-> [i \in 1 .. 8 |-> 0],
      lotSizeDecimal |-> [i \in 1 .. 1 |-> 0] ]

(* Lot Size Composite at zero, then each field in turn at the values it is checked at *)
CheckedLotSizeComposite2 ==
    { ZeroLotSizeComposite2 }
        \cup { [ZeroLotSizeComposite2 EXCEPT !.lotSize = one] : one \in Sample(8) }
        \cup { [ZeroLotSizeComposite2 EXCEPT !.lotSizeDecimal = one] : one \in Sample(1) }

(***************************************************************************)
(* Contract Size Composite: 9 bytes                                        *)
(***************************************************************************)

ContractSizeComposite ==
    [ contractSize         : Sample(8),
      contractSizeDecimals : Sample(1) ]

EncodeContractSizeComposite(message) ==
    message.contractSize
        \o message.contractSizeDecimals

DecodeContractSizeComposite(bytes) ==
    LET contractSize == ReadBytes(bytes, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET contractSizeDecimals == ReadBytes(contractSize.rest, 1) IN IF ~contractSizeDecimals.ok THEN Fail ELSE
    Ok([ contractSize         |-> contractSize.value,
         contractSizeDecimals |-> contractSizeDecimals.value ], contractSizeDecimals.rest)

ZeroContractSizeComposite ==
    [ contractSize         |-> [i \in 1 .. 8 |-> 0],
      contractSizeDecimals |-> [i \in 1 .. 1 |-> 0] ]

(* Contract Size Composite at zero, then each field in turn at the values it is checked at *)
CheckedContractSizeComposite ==
    { ZeroContractSizeComposite }
        \cup { [ZeroContractSizeComposite EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroContractSizeComposite EXCEPT !.contractSizeDecimals = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Definition Futures Message: 99 bytes                           *)
(***************************************************************************)

SecurityDefinitionFuturesMessage ==
    [ securityId            : Sample(4),
      umtf                  : Sample(6),
      isin                  : Sample(12),
      currency              : Sample(3),
      mic                   : Sample(4),
      tickTableId           : Sample(1),
      futuresFlags          : Sample(2),
      exchangeSymbol        : Sample(20),
      lotSizeComposite      : LotSizeComposite2,
      maturityDate          : Sample(8),
      settlementType        : Sample(1),
      contractSizeComposite : ContractSizeComposite,
      underlying            : Sample(20) ]

EncodeSecurityDefinitionFuturesMessage(message) ==
    message.securityId
        \o message.umtf
        \o message.isin
        \o message.currency
        \o message.mic
        \o message.tickTableId
        \o message.futuresFlags
        \o message.exchangeSymbol
        \o EncodeLotSizeComposite2(message.lotSizeComposite)
        \o message.maturityDate
        \o message.settlementType
        \o EncodeContractSizeComposite(message.contractSizeComposite)
        \o message.underlying

DecodeSecurityDefinitionFuturesMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET umtf == ReadBytes(securityId.rest, 6) IN IF ~umtf.ok THEN Fail ELSE
    LET isin == ReadBytes(umtf.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET currency == ReadBytes(isin.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET mic == ReadBytes(currency.rest, 4) IN IF ~mic.ok THEN Fail ELSE
    LET tickTableId == ReadBytes(mic.rest, 1) IN IF ~tickTableId.ok THEN Fail ELSE
    LET futuresFlags == ReadBytes(tickTableId.rest, 2) IN IF ~futuresFlags.ok THEN Fail ELSE
    LET exchangeSymbol == ReadBytes(futuresFlags.rest, 20) IN IF ~exchangeSymbol.ok THEN Fail ELSE
    LET lotSizeComposite == DecodeLotSizeComposite2(exchangeSymbol.rest) IN IF ~lotSizeComposite.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(lotSizeComposite.rest, 8) IN IF ~maturityDate.ok THEN Fail ELSE
    LET settlementType == ReadBytes(maturityDate.rest, 1) IN IF ~settlementType.ok THEN Fail ELSE
    LET contractSizeComposite == DecodeContractSizeComposite(settlementType.rest) IN IF ~contractSizeComposite.ok THEN Fail ELSE
    LET underlying == ReadBytes(contractSizeComposite.rest, 20) IN IF ~underlying.ok THEN Fail ELSE
    Ok([ securityId            |-> securityId.value,
         umtf                  |-> umtf.value,
         isin                  |-> isin.value,
         currency              |-> currency.value,
         mic                   |-> mic.value,
         tickTableId           |-> tickTableId.value,
         futuresFlags          |-> futuresFlags.value,
         exchangeSymbol        |-> exchangeSymbol.value,
         lotSizeComposite      |-> lotSizeComposite.value,
         maturityDate          |-> maturityDate.value,
         settlementType        |-> settlementType.value,
         contractSizeComposite |-> contractSizeComposite.value,
         underlying            |-> underlying.value ], underlying.rest)

ZeroSecurityDefinitionFuturesMessage ==
    [ securityId            |-> [i \in 1 .. 4 |-> 0],
      umtf                  |-> [i \in 1 .. 6 |-> 0],
      isin                  |-> [i \in 1 .. 12 |-> 0],
      currency              |-> [i \in 1 .. 3 |-> 0],
      mic                   |-> [i \in 1 .. 4 |-> 0],
      tickTableId           |-> [i \in 1 .. 1 |-> 0],
      futuresFlags          |-> [i \in 1 .. 2 |-> 0],
      exchangeSymbol        |-> [i \in 1 .. 20 |-> 0],
      lotSizeComposite      |-> ZeroLotSizeComposite2,
      maturityDate          |-> [i \in 1 .. 8 |-> 0],
      settlementType        |-> [i \in 1 .. 1 |-> 0],
      contractSizeComposite |-> ZeroContractSizeComposite,
      underlying            |-> [i \in 1 .. 20 |-> 0] ]

(* Security Definition Futures Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionFuturesMessage ==
    { ZeroSecurityDefinitionFuturesMessage }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.umtf = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.mic = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.tickTableId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.futuresFlags = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.exchangeSymbol = one] : one \in Sample(20) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.lotSizeComposite = one] : one \in CheckedLotSizeComposite2 }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.maturityDate = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.settlementType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.contractSizeComposite = one] : one \in CheckedContractSizeComposite }
        \cup { [ZeroSecurityDefinitionFuturesMessage EXCEPT !.underlying = one] : one \in Sample(20) }

(***************************************************************************)
(* Lot Size Composite: 9 bytes                                             *)
(***************************************************************************)

LotSizeComposite3 ==
    [ lotSize        : Sample(8),
      lotSizeDecimal : Sample(1) ]

EncodeLotSizeComposite3(message) ==
    message.lotSize
        \o message.lotSizeDecimal

DecodeLotSizeComposite3(bytes) ==
    LET lotSize == ReadBytes(bytes, 8) IN IF ~lotSize.ok THEN Fail ELSE
    LET lotSizeDecimal == ReadBytes(lotSize.rest, 1) IN IF ~lotSizeDecimal.ok THEN Fail ELSE
    Ok([ lotSize        |-> lotSize.value,
         lotSizeDecimal |-> lotSizeDecimal.value ], lotSizeDecimal.rest)

ZeroLotSizeComposite3 ==
    [ lotSize        |-> [i \in 1 .. 8 |-> 0],
      lotSizeDecimal |-> [i \in 1 .. 1 |-> 0] ]

(* Lot Size Composite at zero, then each field in turn at the values it is checked at *)
CheckedLotSizeComposite3 ==
    { ZeroLotSizeComposite3 }
        \cup { [ZeroLotSizeComposite3 EXCEPT !.lotSize = one] : one \in Sample(8) }
        \cup { [ZeroLotSizeComposite3 EXCEPT !.lotSizeDecimal = one] : one \in Sample(1) }

(***************************************************************************)
(* Contract Size Composite: 9 bytes                                        *)
(***************************************************************************)

ContractSizeComposite2 ==
    [ contractSize         : Sample(8),
      contractSizeDecimals : Sample(1) ]

EncodeContractSizeComposite2(message) ==
    message.contractSize
        \o message.contractSizeDecimals

DecodeContractSizeComposite2(bytes) ==
    LET contractSize == ReadBytes(bytes, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET contractSizeDecimals == ReadBytes(contractSize.rest, 1) IN IF ~contractSizeDecimals.ok THEN Fail ELSE
    Ok([ contractSize         |-> contractSize.value,
         contractSizeDecimals |-> contractSizeDecimals.value ], contractSizeDecimals.rest)

ZeroContractSizeComposite2 ==
    [ contractSize         |-> [i \in 1 .. 8 |-> 0],
      contractSizeDecimals |-> [i \in 1 .. 1 |-> 0] ]

(* Contract Size Composite at zero, then each field in turn at the values it is checked at *)
CheckedContractSizeComposite2 ==
    { ZeroContractSizeComposite2 }
        \cup { [ZeroContractSizeComposite2 EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroContractSizeComposite2 EXCEPT !.contractSizeDecimals = one] : one \in Sample(1) }

(***************************************************************************)
(* Security Definition Options Message: 109 bytes                          *)
(***************************************************************************)

SecurityDefinitionOptionsMessage ==
    [ securityId            : Sample(4),
      umtf                  : Sample(6),
      isin                  : Sample(12),
      currency              : Sample(3),
      mic                   : Sample(4),
      tickTableId           : Sample(1),
      optionsFlags          : Sample(2),
      exchangeSymbol        : Sample(20),
      lotSizeComposite      : LotSizeComposite3,
      maturityDate          : Sample(8),
      settlementType        : Sample(1),
      contractSizeComposite : ContractSizeComposite2,
      underlying            : Sample(20),
      optionType            : Sample(1),
      exerciseStyle         : Sample(1),
      strikePrice           : Sample(8) ]

EncodeSecurityDefinitionOptionsMessage(message) ==
    message.securityId
        \o message.umtf
        \o message.isin
        \o message.currency
        \o message.mic
        \o message.tickTableId
        \o message.optionsFlags
        \o message.exchangeSymbol
        \o EncodeLotSizeComposite3(message.lotSizeComposite)
        \o message.maturityDate
        \o message.settlementType
        \o EncodeContractSizeComposite2(message.contractSizeComposite)
        \o message.underlying
        \o message.optionType
        \o message.exerciseStyle
        \o message.strikePrice

DecodeSecurityDefinitionOptionsMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET umtf == ReadBytes(securityId.rest, 6) IN IF ~umtf.ok THEN Fail ELSE
    LET isin == ReadBytes(umtf.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET currency == ReadBytes(isin.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET mic == ReadBytes(currency.rest, 4) IN IF ~mic.ok THEN Fail ELSE
    LET tickTableId == ReadBytes(mic.rest, 1) IN IF ~tickTableId.ok THEN Fail ELSE
    LET optionsFlags == ReadBytes(tickTableId.rest, 2) IN IF ~optionsFlags.ok THEN Fail ELSE
    LET exchangeSymbol == ReadBytes(optionsFlags.rest, 20) IN IF ~exchangeSymbol.ok THEN Fail ELSE
    LET lotSizeComposite == DecodeLotSizeComposite3(exchangeSymbol.rest) IN IF ~lotSizeComposite.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(lotSizeComposite.rest, 8) IN IF ~maturityDate.ok THEN Fail ELSE
    LET settlementType == ReadBytes(maturityDate.rest, 1) IN IF ~settlementType.ok THEN Fail ELSE
    LET contractSizeComposite == DecodeContractSizeComposite2(settlementType.rest) IN IF ~contractSizeComposite.ok THEN Fail ELSE
    LET underlying == ReadBytes(contractSizeComposite.rest, 20) IN IF ~underlying.ok THEN Fail ELSE
    LET optionType == ReadBytes(underlying.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET exerciseStyle == ReadBytes(optionType.rest, 1) IN IF ~exerciseStyle.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(exerciseStyle.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    Ok([ securityId            |-> securityId.value,
         umtf                  |-> umtf.value,
         isin                  |-> isin.value,
         currency              |-> currency.value,
         mic                   |-> mic.value,
         tickTableId           |-> tickTableId.value,
         optionsFlags          |-> optionsFlags.value,
         exchangeSymbol        |-> exchangeSymbol.value,
         lotSizeComposite      |-> lotSizeComposite.value,
         maturityDate          |-> maturityDate.value,
         settlementType        |-> settlementType.value,
         contractSizeComposite |-> contractSizeComposite.value,
         underlying            |-> underlying.value,
         optionType            |-> optionType.value,
         exerciseStyle         |-> exerciseStyle.value,
         strikePrice           |-> strikePrice.value ], strikePrice.rest)

ZeroSecurityDefinitionOptionsMessage ==
    [ securityId            |-> [i \in 1 .. 4 |-> 0],
      umtf                  |-> [i \in 1 .. 6 |-> 0],
      isin                  |-> [i \in 1 .. 12 |-> 0],
      currency              |-> [i \in 1 .. 3 |-> 0],
      mic                   |-> [i \in 1 .. 4 |-> 0],
      tickTableId           |-> [i \in 1 .. 1 |-> 0],
      optionsFlags          |-> [i \in 1 .. 2 |-> 0],
      exchangeSymbol        |-> [i \in 1 .. 20 |-> 0],
      lotSizeComposite      |-> ZeroLotSizeComposite3,
      maturityDate          |-> [i \in 1 .. 8 |-> 0],
      settlementType        |-> [i \in 1 .. 1 |-> 0],
      contractSizeComposite |-> ZeroContractSizeComposite2,
      underlying            |-> [i \in 1 .. 20 |-> 0],
      optionType            |-> [i \in 1 .. 1 |-> 0],
      exerciseStyle         |-> [i \in 1 .. 1 |-> 0],
      strikePrice           |-> [i \in 1 .. 8 |-> 0] ]

(* Security Definition Options Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityDefinitionOptionsMessage ==
    { ZeroSecurityDefinitionOptionsMessage }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.umtf = one] : one \in Sample(6) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.mic = one] : one \in Sample(4) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.tickTableId = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.optionsFlags = one] : one \in Sample(2) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.exchangeSymbol = one] : one \in Sample(20) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.lotSizeComposite = one] : one \in CheckedLotSizeComposite3 }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.maturityDate = one] : one \in Sample(8) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.settlementType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.contractSizeComposite = one] : one \in CheckedContractSizeComposite2 }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.underlying = one] : one \in Sample(20) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.exerciseStyle = one] : one \in Sample(1) }
        \cup { [ZeroSecurityDefinitionOptionsMessage EXCEPT !.strikePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Security Status Message: 15 bytes                                       *)
(***************************************************************************)

SecurityStatusMessage ==
    [ securityId    : Sample(4),
      tradingStatus : Sample(1),
      marketFlags   : Sample(1),
      timestamp     : Sample(8),
      tradingPhase  : Sample(1) ]

EncodeSecurityStatusMessage(message) ==
    message.securityId
        \o message.tradingStatus
        \o message.marketFlags
        \o message.timestamp
        \o message.tradingPhase

DecodeSecurityStatusMessage(bytes) ==
    LET securityId == ReadBytes(bytes, 4) IN IF ~securityId.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(securityId.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET marketFlags == ReadBytes(tradingStatus.rest, 1) IN IF ~marketFlags.ok THEN Fail ELSE
    LET timestamp == ReadBytes(marketFlags.rest, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET tradingPhase == ReadBytes(timestamp.rest, 1) IN IF ~tradingPhase.ok THEN Fail ELSE
    Ok([ securityId    |-> securityId.value,
         tradingStatus |-> tradingStatus.value,
         marketFlags   |-> marketFlags.value,
         timestamp     |-> timestamp.value,
         tradingPhase  |-> tradingPhase.value ], tradingPhase.rest)

ZeroSecurityStatusMessage ==
    [ securityId    |-> [i \in 1 .. 4 |-> 0],
      tradingStatus |-> [i \in 1 .. 1 |-> 0],
      marketFlags   |-> [i \in 1 .. 1 |-> 0],
      timestamp     |-> [i \in 1 .. 8 |-> 0],
      tradingPhase  |-> [i \in 1 .. 1 |-> 0] ]

(* Security Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSecurityStatusMessage ==
    { ZeroSecurityStatusMessage }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.securityId = one] : one \in Sample(4) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.marketFlags = one] : one \in Sample(1) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroSecurityStatusMessage EXCEPT !.tradingPhase = one] : one \in Sample(1) }

(***************************************************************************)
(* Sequence Number Reset Message: 4 bytes                                  *)
(***************************************************************************)

SequenceNumberResetMessage ==
    [ nextSeqNo : Sample(4) ]

EncodeSequenceNumberResetMessage(message) ==
    message.nextSeqNo

DecodeSequenceNumberResetMessage(bytes) ==
    LET nextSeqNo == ReadBytes(bytes, 4) IN IF ~nextSeqNo.ok THEN Fail ELSE
    Ok([ nextSeqNo |-> nextSeqNo.value ], nextSeqNo.rest)

ZeroSequenceNumberResetMessage ==
    [ nextSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Number Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceNumberResetMessage ==
    { ZeroSequenceNumberResetMessage }
        \cup { [ZeroSequenceNumberResetMessage EXCEPT !.nextSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Msg Type                                           *)
(***************************************************************************)

SnapshotStartMessageCode == 10  \* 0x0a
BookStatusMessageCode == 11  \* 0x0b
BookEntryMessageCode == 12  \* 0x0c
TickTableDataMessageCode == 7  \* 0x07
SecurityDefinitionMessageCode == 8  \* 0x08
SecurityDefinitionFuturesMessageCode == 30  \* 0x1e
SecurityDefinitionOptionsMessageCode == 32  \* 0x20
SecurityStatusMessageCode == 9  \* 0x09
SequenceNumberResetMessageCode == 29  \* 0x1d

Payload ==
    [ tag : {SnapshotStartMessageCode}, body : SnapshotStartMessage ]
        \cup [ tag : {BookStatusMessageCode}, body : BookStatusMessage ]
        \cup [ tag : {BookEntryMessageCode}, body : BookEntryMessage ]
        \cup [ tag : {TickTableDataMessageCode}, body : TickTableDataMessage ]
        \cup [ tag : {SecurityDefinitionMessageCode}, body : SecurityDefinitionMessage ]
        \cup [ tag : {SecurityDefinitionFuturesMessageCode}, body : SecurityDefinitionFuturesMessage ]
        \cup [ tag : {SecurityDefinitionOptionsMessageCode}, body : SecurityDefinitionOptionsMessage ]
        \cup [ tag : {SecurityStatusMessageCode}, body : SecurityStatusMessage ]
        \cup [ tag : {SequenceNumberResetMessageCode}, body : SequenceNumberResetMessage ]

EncodePayload(message) ==
    CASE message.tag = SnapshotStartMessageCode -> EncodeSnapshotStartMessage(message.body)
      [] message.tag = BookStatusMessageCode -> EncodeBookStatusMessage(message.body)
      [] message.tag = BookEntryMessageCode -> EncodeBookEntryMessage(message.body)
      [] message.tag = TickTableDataMessageCode -> EncodeTickTableDataMessage(message.body)
      [] message.tag = SecurityDefinitionMessageCode -> EncodeSecurityDefinitionMessage(message.body)
      [] message.tag = SecurityDefinitionFuturesMessageCode -> EncodeSecurityDefinitionFuturesMessage(message.body)
      [] message.tag = SecurityDefinitionOptionsMessageCode -> EncodeSecurityDefinitionOptionsMessage(message.body)
      [] message.tag = SecurityStatusMessageCode -> EncodeSecurityStatusMessage(message.body)
      [] message.tag = SequenceNumberResetMessageCode -> EncodeSequenceNumberResetMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SnapshotStartMessageCode -> DecodeSnapshotStartMessage(bytes)
              [] tag = BookStatusMessageCode -> DecodeBookStatusMessage(bytes)
              [] tag = BookEntryMessageCode -> DecodeBookEntryMessage(bytes)
              [] tag = TickTableDataMessageCode -> DecodeTickTableDataMessage(bytes)
              [] tag = SecurityDefinitionMessageCode -> DecodeSecurityDefinitionMessage(bytes)
              [] tag = SecurityDefinitionFuturesMessageCode -> DecodeSecurityDefinitionFuturesMessage(bytes)
              [] tag = SecurityDefinitionOptionsMessageCode -> DecodeSecurityDefinitionOptionsMessage(bytes)
              [] tag = SecurityStatusMessageCode -> DecodeSecurityStatusMessage(bytes)
              [] tag = SequenceNumberResetMessageCode -> DecodeSequenceNumberResetMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SnapshotStartMessageCode, body |-> ZeroSnapshotStartMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SnapshotStartMessageCode, body |-> one] : one \in CheckedSnapshotStartMessage }
        \cup { [tag |-> BookStatusMessageCode, body |-> one] : one \in CheckedBookStatusMessage }
        \cup { [tag |-> BookEntryMessageCode, body |-> one] : one \in CheckedBookEntryMessage }
        \cup { [tag |-> TickTableDataMessageCode, body |-> one] : one \in CheckedTickTableDataMessage }
        \cup { [tag |-> SecurityDefinitionMessageCode, body |-> one] : one \in CheckedSecurityDefinitionMessage }
        \cup { [tag |-> SecurityDefinitionFuturesMessageCode, body |-> one] : one \in CheckedSecurityDefinitionFuturesMessage }
        \cup { [tag |-> SecurityDefinitionOptionsMessageCode, body |-> one] : one \in CheckedSecurityDefinitionOptionsMessage }
        \cup { [tag |-> SecurityStatusMessageCode, body |-> one] : one \in CheckedSecurityStatusMessage }
        \cup { [tag |-> SequenceNumberResetMessageCode, body |-> one] : one \in CheckedSequenceNumberResetMessage }

(***************************************************************************)
(* Message, framed by Msg Length                                           *)
(***************************************************************************)

Message ==
    [ seqNo   : Sample(4),
      payload : Payload ]

EncodeMessageBody(message) ==
    message.seqNo
        \o EncodePayload(message.payload)

(* Msg Length counts the bytes it frames, so it is written from them *)
EncodeMessage(message) ==
    LET body == EncodeMessageBody(message)
    IN  EncodeUIntBE(message.payload.tag, 1) \o EncodeUIntBE(Len(body) + 2, 1) \o body

DecodeMessage(bytes) ==
    LET msgType == ReadUIntBE(bytes, 1) IN IF ~msgType.ok THEN Fail ELSE
    LET length == ReadUIntBE(msgType.rest, 1) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET seqNo == ReadBytes(framed, 4) IN IF ~seqNo.ok THEN Fail ELSE
    LET payload == DecodePayload(msgType.value, seqNo.rest) IN IF ~payload.ok THEN Fail ELSE
    IF payload.rest # << >> THEN Fail ELSE
    Ok([ seqNo   |-> seqNo.value,
         payload |-> payload.value ], beyond)

ZeroMessage ==
    [ seqNo   |-> [i \in 1 .. 4 |-> 0],
      payload |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.seqNo = one] : one \in Sample(4) }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> SnapshotStartMessageCode, body |-> ZeroSnapshotStartMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BookStatusMessageCode, body |-> ZeroBookStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BookEntryMessageCode, body |-> ZeroBookEntryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TickTableDataMessageCode, body |-> ZeroTickTableDataMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> ZeroSecurityDefinitionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionFuturesMessageCode, body |-> ZeroSecurityDefinitionFuturesMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityDefinitionOptionsMessageCode, body |-> ZeroSecurityDefinitionOptionsMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> ZeroSecurityStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> SequenceNumberResetMessageCode, body |-> ZeroSequenceNumberResetMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ message : SampleLists(OneMessage) ]

EncodePacket(message) ==
    EncodeUIntBE(Len(message.message), 1)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET messageCount == ReadUIntBE(bytes, 1) IN IF ~messageCount.ok THEN Fail ELSE
    LET message == ReadMessageList(messageCount.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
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

(* Every Snapshot Start Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSnapshotStartMessage ==
    \A message \in CheckedSnapshotStartMessage :
        LET read == DecodeSnapshotStartMessage(EncodeSnapshotStartMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Book Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBookStatusMessage ==
    \A message \in CheckedBookStatusMessage :
        LET read == DecodeBookStatusMessage(EncodeBookStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Book Entry Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBookEntryMessage ==
    \A message \in CheckedBookEntryMessage :
        LET read == DecodeBookEntryMessage(EncodeBookEntryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tick Table Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTickTableDataMessage ==
    \A message \in CheckedTickTableDataMessage :
        LET read == DecodeTickTableDataMessage(EncodeTickTableDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Size Composite decodes back to what was encoded, and leaves nothing over *)
RoundTripLotSizeComposite ==
    \A message \in CheckedLotSizeComposite :
        LET read == DecodeLotSizeComposite(EncodeLotSizeComposite(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionMessage ==
    \A message \in CheckedSecurityDefinitionMessage :
        LET read == DecodeSecurityDefinitionMessage(EncodeSecurityDefinitionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Size Composite decodes back to what was encoded, and leaves nothing over *)
RoundTripLotSizeComposite2 ==
    \A message \in CheckedLotSizeComposite2 :
        LET read == DecodeLotSizeComposite2(EncodeLotSizeComposite2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Size Composite decodes back to what was encoded, and leaves nothing over *)
RoundTripContractSizeComposite ==
    \A message \in CheckedContractSizeComposite :
        LET read == DecodeContractSizeComposite(EncodeContractSizeComposite(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Futures Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionFuturesMessage ==
    \A message \in CheckedSecurityDefinitionFuturesMessage :
        LET read == DecodeSecurityDefinitionFuturesMessage(EncodeSecurityDefinitionFuturesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lot Size Composite decodes back to what was encoded, and leaves nothing over *)
RoundTripLotSizeComposite3 ==
    \A message \in CheckedLotSizeComposite3 :
        LET read == DecodeLotSizeComposite3(EncodeLotSizeComposite3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Contract Size Composite decodes back to what was encoded, and leaves nothing over *)
RoundTripContractSizeComposite2 ==
    \A message \in CheckedContractSizeComposite2 :
        LET read == DecodeContractSizeComposite2(EncodeContractSizeComposite2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Definition Options Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityDefinitionOptionsMessage ==
    \A message \in CheckedSecurityDefinitionOptionsMessage :
        LET read == DecodeSecurityDefinitionOptionsMessage(EncodeSecurityDefinitionOptionsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Security Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecurityStatusMessage ==
    \A message \in CheckedSecurityStatusMessage :
        LET read == DecodeSecurityStatusMessage(EncodeSecurityStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sequence Number Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceNumberResetMessage ==
    \A message \in CheckedSequenceNumberResetMessage :
        LET read == DecodeSequenceNumberResetMessage(EncodeSequenceNumberResetMessage(message))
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

(* A Payload is selected by the Msg Type it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Msg Length is written from the bytes it frames *)
FramesMessage ==
    \A message \in CheckedMessage :
        LET bytes == EncodeMessage(message)
        IN  DecodeUIntBE(SubSeq(bytes, 2, 2)) = Len(bytes) - 0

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

(* Snapshot Start Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSnapshotStartMessage ==
    << [ value |-> [ streamSeqNo   |-> Placed(1, 4),
                     securityCount |-> Placed(5, 4),
                     timestamp     |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Snapshot Start Message writes every byte where the model places it, and reads it from there *)
LayoutSnapshotStartMessage ==
    \A at \in DOMAIN LaidSnapshotStartMessage :
        LET laid == LaidSnapshotStartMessage[at]
            read == DecodeSnapshotStartMessage(laid.sent)
        IN  /\ EncodeSnapshotStartMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Book Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBookStatusMessage ==
    << [ value |-> [ securityId      |-> Placed(1, 4),
                     tradingStatus   |-> Placed(5, 1),
                     marketFlags     |-> Placed(6, 1),
                     entries         |-> Placed(7, 2),
                     closingBuyQty   |-> Placed(9, 8),
                     closingSellQty  |-> Placed(17, 8),
                     indicativePrice |-> Placed(25, 8) ],
         sent  |-> Placed(1, 32) ] >>

(* Book Status Message writes every byte where the model places it, and reads it from there *)
LayoutBookStatusMessage ==
    \A at \in DOMAIN LaidBookStatusMessage :
        LET laid == LaidBookStatusMessage[at]
            read == DecodeBookStatusMessage(laid.sent)
        IN  /\ EncodeBookStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Book Entry Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBookEntryMessage ==
    << [ value |-> [ securityId |-> Placed(1, 4),
                     side       |-> Placed(5, 1),
                     quantity   |-> Placed(6, 8),
                     price      |-> Placed(14, 8),
                     orderRef   |-> Placed(22, 8) ],
         sent  |-> Placed(1, 29) ] >>

(* Book Entry Message writes every byte where the model places it, and reads it from there *)
LayoutBookEntryMessage ==
    \A at \in DOMAIN LaidBookEntryMessage :
        LET laid == LaidBookEntryMessage[at]
            read == DecodeBookEntryMessage(laid.sent)
        IN  /\ EncodeBookEntryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tick Table Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTickTableDataMessage ==
    << [ value |-> [ tickTableId |-> Placed(1, 1),
                     name        |-> Placed(2, 10),
                     threshold   |-> Placed(12, 8),
                     tickSize    |-> Placed(20, 8) ],
         sent  |-> Placed(1, 27) ] >>

(* Tick Table Data Message writes every byte where the model places it, and reads it from there *)
LayoutTickTableDataMessage ==
    \A at \in DOMAIN LaidTickTableDataMessage :
        LET laid == LaidTickTableDataMessage[at]
            read == DecodeTickTableDataMessage(laid.sent)
        IN  /\ EncodeTickTableDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Size Composite laid out: what each field holds, and the bytes the model sends it as *)
LaidLotSizeComposite ==
    << [ value |-> [ lotSize        |-> Placed(1, 8),
                     lotSizeDecimal |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Lot Size Composite writes every byte where the model places it, and reads it from there *)
LayoutLotSizeComposite ==
    \A at \in DOMAIN LaidLotSizeComposite :
        LET laid == LaidLotSizeComposite[at]
            read == DecodeLotSizeComposite(laid.sent)
        IN  /\ EncodeLotSizeComposite(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionMessage ==
    << [ value |-> [ securityId       |-> Placed(1, 4),
                     umtf             |-> Placed(5, 6),
                     isin             |-> Placed(11, 12),
                     currency         |-> Placed(23, 3),
                     mic              |-> Placed(26, 4),
                     tickTableId      |-> Placed(30, 1),
                     flags            |-> Placed(31, 2),
                     exchangeSymbol   |-> Placed(33, 20),
                     lotSizeComposite |-> LaidLotSizeComposite[1].value ],
         sent  |-> Placed(1, 52) \o LaidLotSizeComposite[1].sent ] >>

(* Security Definition Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionMessage :
        LET laid == LaidSecurityDefinitionMessage[at]
            read == DecodeSecurityDefinitionMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Size Composite laid out: what each field holds, and the bytes the model sends it as *)
LaidLotSizeComposite2 ==
    << [ value |-> [ lotSize        |-> Placed(1, 8),
                     lotSizeDecimal |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Lot Size Composite writes every byte where the model places it, and reads it from there *)
LayoutLotSizeComposite2 ==
    \A at \in DOMAIN LaidLotSizeComposite2 :
        LET laid == LaidLotSizeComposite2[at]
            read == DecodeLotSizeComposite2(laid.sent)
        IN  /\ EncodeLotSizeComposite2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Size Composite laid out: what each field holds, and the bytes the model sends it as *)
LaidContractSizeComposite ==
    << [ value |-> [ contractSize         |-> Placed(1, 8),
                     contractSizeDecimals |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contract Size Composite writes every byte where the model places it, and reads it from there *)
LayoutContractSizeComposite ==
    \A at \in DOMAIN LaidContractSizeComposite :
        LET laid == LaidContractSizeComposite[at]
            read == DecodeContractSizeComposite(laid.sent)
        IN  /\ EncodeContractSizeComposite(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Futures Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionFuturesMessage ==
    << [ value |-> [ securityId            |-> Placed(1, 4),
                     umtf                  |-> Placed(5, 6),
                     isin                  |-> Placed(11, 12),
                     currency              |-> Placed(23, 3),
                     mic                   |-> Placed(26, 4),
                     tickTableId           |-> Placed(30, 1),
                     futuresFlags          |-> Placed(31, 2),
                     exchangeSymbol        |-> Placed(33, 20),
                     lotSizeComposite      |-> LaidLotSizeComposite2[1].value,
                     maturityDate          |-> Placed(62, 8),
                     settlementType        |-> Placed(70, 1),
                     contractSizeComposite |-> LaidContractSizeComposite[1].value,
                     underlying            |-> Placed(80, 20) ],
         sent  |-> Placed(1, 52) \o LaidLotSizeComposite2[1].sent \o Placed(62, 9) \o LaidContractSizeComposite[1].sent \o Placed(80, 20) ] >>

(* Security Definition Futures Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionFuturesMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionFuturesMessage :
        LET laid == LaidSecurityDefinitionFuturesMessage[at]
            read == DecodeSecurityDefinitionFuturesMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionFuturesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lot Size Composite laid out: what each field holds, and the bytes the model sends it as *)
LaidLotSizeComposite3 ==
    << [ value |-> [ lotSize        |-> Placed(1, 8),
                     lotSizeDecimal |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Lot Size Composite writes every byte where the model places it, and reads it from there *)
LayoutLotSizeComposite3 ==
    \A at \in DOMAIN LaidLotSizeComposite3 :
        LET laid == LaidLotSizeComposite3[at]
            read == DecodeLotSizeComposite3(laid.sent)
        IN  /\ EncodeLotSizeComposite3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Contract Size Composite laid out: what each field holds, and the bytes the model sends it as *)
LaidContractSizeComposite2 ==
    << [ value |-> [ contractSize         |-> Placed(1, 8),
                     contractSizeDecimals |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Contract Size Composite writes every byte where the model places it, and reads it from there *)
LayoutContractSizeComposite2 ==
    \A at \in DOMAIN LaidContractSizeComposite2 :
        LET laid == LaidContractSizeComposite2[at]
            read == DecodeContractSizeComposite2(laid.sent)
        IN  /\ EncodeContractSizeComposite2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Definition Options Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityDefinitionOptionsMessage ==
    << [ value |-> [ securityId            |-> Placed(1, 4),
                     umtf                  |-> Placed(5, 6),
                     isin                  |-> Placed(11, 12),
                     currency              |-> Placed(23, 3),
                     mic                   |-> Placed(26, 4),
                     tickTableId           |-> Placed(30, 1),
                     optionsFlags          |-> Placed(31, 2),
                     exchangeSymbol        |-> Placed(33, 20),
                     lotSizeComposite      |-> LaidLotSizeComposite3[1].value,
                     maturityDate          |-> Placed(62, 8),
                     settlementType        |-> Placed(70, 1),
                     contractSizeComposite |-> LaidContractSizeComposite2[1].value,
                     underlying            |-> Placed(80, 20),
                     optionType            |-> Placed(100, 1),
                     exerciseStyle         |-> Placed(101, 1),
                     strikePrice           |-> Placed(102, 8) ],
         sent  |-> Placed(1, 52) \o LaidLotSizeComposite3[1].sent \o Placed(62, 9) \o LaidContractSizeComposite2[1].sent \o Placed(80, 30) ] >>

(* Security Definition Options Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityDefinitionOptionsMessage ==
    \A at \in DOMAIN LaidSecurityDefinitionOptionsMessage :
        LET laid == LaidSecurityDefinitionOptionsMessage[at]
            read == DecodeSecurityDefinitionOptionsMessage(laid.sent)
        IN  /\ EncodeSecurityDefinitionOptionsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Security Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecurityStatusMessage ==
    << [ value |-> [ securityId    |-> Placed(1, 4),
                     tradingStatus |-> Placed(5, 1),
                     marketFlags   |-> Placed(6, 1),
                     timestamp     |-> Placed(7, 8),
                     tradingPhase  |-> Placed(15, 1) ],
         sent  |-> Placed(1, 15) ] >>

(* Security Status Message writes every byte where the model places it, and reads it from there *)
LayoutSecurityStatusMessage ==
    \A at \in DOMAIN LaidSecurityStatusMessage :
        LET laid == LaidSecurityStatusMessage[at]
            read == DecodeSecurityStatusMessage(laid.sent)
        IN  /\ EncodeSecurityStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sequence Number Reset Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceNumberResetMessage ==
    << [ value |-> [ nextSeqNo |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Sequence Number Reset Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceNumberResetMessage ==
    \A at \in DOMAIN LaidSequenceNumberResetMessage :
        LET laid == LaidSequenceNumberResetMessage[at]
            read == DecodeSequenceNumberResetMessage(laid.sent)
        IN  /\ EncodeSequenceNumberResetMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ seqNo   |-> Placed(3, 4),
              payload |-> [tag |-> SnapshotStartMessageCode, body |-> LaidSnapshotStartMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<10, 22>> \o Placed(3, 4) \o LaidSnapshotStartMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BookStatusMessageCode, body |-> LaidBookStatusMessage[1].value]],
         sent  |-> <<11, 38>> \o Placed(3, 4) \o LaidBookStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BookEntryMessageCode, body |-> LaidBookEntryMessage[1].value]],
         sent  |-> <<12, 35>> \o Placed(3, 4) \o LaidBookEntryMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TickTableDataMessageCode, body |-> LaidTickTableDataMessage[1].value]],
         sent  |-> <<7, 33>> \o Placed(3, 4) \o LaidTickTableDataMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionMessageCode, body |-> LaidSecurityDefinitionMessage[1].value]],
         sent  |-> <<8, 67>> \o Placed(3, 4) \o LaidSecurityDefinitionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionFuturesMessageCode, body |-> LaidSecurityDefinitionFuturesMessage[1].value]],
         sent  |-> <<30, 105>> \o Placed(3, 4) \o LaidSecurityDefinitionFuturesMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityDefinitionOptionsMessageCode, body |-> LaidSecurityDefinitionOptionsMessage[1].value]],
         sent  |-> <<32, 115>> \o Placed(3, 4) \o LaidSecurityDefinitionOptionsMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SecurityStatusMessageCode, body |-> LaidSecurityStatusMessage[1].value]],
         sent  |-> <<9, 21>> \o Placed(3, 4) \o LaidSecurityStatusMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> SequenceNumberResetMessageCode, body |-> LaidSequenceNumberResetMessage[1].value]],
         sent  |-> <<29, 10>> \o Placed(3, 4) \o LaidSequenceNumberResetMessage[1].sent ] >>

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
         sent  |-> <<2>> \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

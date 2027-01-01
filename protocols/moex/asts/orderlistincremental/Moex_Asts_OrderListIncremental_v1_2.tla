---------------- MODULE Moex_Asts_OrderListIncremental_v1_2 ----------------
(***************************************************************************)
(* Moscow Exchange SIMBA ASTS Order List Refresh v1.2                      *)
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
(* Note: Message is of no one width: each is read by its own fields, and   *)
(* since every reading of it takes at least 8 bytes off the reader the run *)
(* ends where the data does.                                               *)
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
(* Market Data Packet Header: 16 bytes                                     *)
(***************************************************************************)

MarketDataPacketHeader ==
    [ msgSeqNum   : Sample(4),
      msgSize     : Sample(2),
      msgFlags    : Sample(2),
      sendingTime : Sample(8) ]

EncodeMarketDataPacketHeader(message) ==
    message.msgSeqNum
        \o message.msgSize
        \o message.msgFlags
        \o message.sendingTime

DecodeMarketDataPacketHeader(bytes) ==
    LET msgSeqNum == ReadBytes(bytes, 4) IN IF ~msgSeqNum.ok THEN Fail ELSE
    LET msgSize == ReadBytes(msgSeqNum.rest, 2) IN IF ~msgSize.ok THEN Fail ELSE
    LET msgFlags == ReadBytes(msgSize.rest, 2) IN IF ~msgFlags.ok THEN Fail ELSE
    LET sendingTime == ReadBytes(msgFlags.rest, 8) IN IF ~sendingTime.ok THEN Fail ELSE
    Ok([ msgSeqNum   |-> msgSeqNum.value,
         msgSize     |-> msgSize.value,
         msgFlags    |-> msgFlags.value,
         sendingTime |-> sendingTime.value ], sendingTime.rest)

ZeroMarketDataPacketHeader ==
    [ msgSeqNum   |-> [i \in 1 .. 4 |-> 0],
      msgSize     |-> [i \in 1 .. 2 |-> 0],
      msgFlags    |-> [i \in 1 .. 2 |-> 0],
      sendingTime |-> [i \in 1 .. 8 |-> 0] ]

(* Market Data Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedMarketDataPacketHeader ==
    { ZeroMarketDataPacketHeader }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgSeqNum = one] : one \in Sample(4) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgSize = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.msgFlags = one] : one \in Sample(2) }
        \cup { [ZeroMarketDataPacketHeader EXCEPT !.sendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Incremental Packet Header: 12 bytes                                     *)
(***************************************************************************)

IncrementalPacketHeader ==
    [ transactTime             : Sample(8),
      exchangeTradingSessionId : Sample(4) ]

EncodeIncrementalPacketHeader(message) ==
    message.transactTime
        \o message.exchangeTradingSessionId

DecodeIncrementalPacketHeader(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET exchangeTradingSessionId == ReadBytes(transactTime.rest, 4) IN IF ~exchangeTradingSessionId.ok THEN Fail ELSE
    Ok([ transactTime             |-> transactTime.value,
         exchangeTradingSessionId |-> exchangeTradingSessionId.value ], exchangeTradingSessionId.rest)

ZeroIncrementalPacketHeader ==
    [ transactTime             |-> [i \in 1 .. 8 |-> 0],
      exchangeTradingSessionId |-> [i \in 1 .. 4 |-> 0] ]

(* Incremental Packet Header at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalPacketHeader ==
    { ZeroIncrementalPacketHeader }
        \cup { [ZeroIncrementalPacketHeader EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalPacketHeader EXCEPT !.exchangeTradingSessionId = one] : one \in Sample(4) }

(***************************************************************************)
(* Best Prices Md Entries Group: 48 bytes                                  *)
(***************************************************************************)

BestPricesMdEntriesGroup ==
    [ mktBidPx     : Sample(8),
      mktOfferPx   : Sample(8),
      mktBidSize   : Sample(8),
      mktOfferSize : Sample(8),
      board        : Sample(4),
      symbol       : Sample(12) ]

EncodeBestPricesMdEntriesGroup(message) ==
    message.mktBidPx
        \o message.mktOfferPx
        \o message.mktBidSize
        \o message.mktOfferSize
        \o message.board
        \o message.symbol

DecodeBestPricesMdEntriesGroup(bytes) ==
    LET mktBidPx == ReadBytes(bytes, 8) IN IF ~mktBidPx.ok THEN Fail ELSE
    LET mktOfferPx == ReadBytes(mktBidPx.rest, 8) IN IF ~mktOfferPx.ok THEN Fail ELSE
    LET mktBidSize == ReadBytes(mktOfferPx.rest, 8) IN IF ~mktBidSize.ok THEN Fail ELSE
    LET mktOfferSize == ReadBytes(mktBidSize.rest, 8) IN IF ~mktOfferSize.ok THEN Fail ELSE
    LET board == ReadBytes(mktOfferSize.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ mktBidPx     |-> mktBidPx.value,
         mktOfferPx   |-> mktOfferPx.value,
         mktBidSize   |-> mktBidSize.value,
         mktOfferSize |-> mktOfferSize.value,
         board        |-> board.value,
         symbol       |-> symbol.value ], symbol.rest)

ZeroBestPricesMdEntriesGroup ==
    [ mktBidPx     |-> [i \in 1 .. 8 |-> 0],
      mktOfferPx   |-> [i \in 1 .. 8 |-> 0],
      mktBidSize   |-> [i \in 1 .. 8 |-> 0],
      mktOfferSize |-> [i \in 1 .. 8 |-> 0],
      board        |-> [i \in 1 .. 4 |-> 0],
      symbol       |-> [i \in 1 .. 12 |-> 0] ]

(* Best Prices Md Entries Group at zero, then each field in turn at the values it is checked at *)
CheckedBestPricesMdEntriesGroup ==
    { ZeroBestPricesMdEntriesGroup }
        \cup { [ZeroBestPricesMdEntriesGroup EXCEPT !.mktBidPx = one] : one \in Sample(8) }
        \cup { [ZeroBestPricesMdEntriesGroup EXCEPT !.mktOfferPx = one] : one \in Sample(8) }
        \cup { [ZeroBestPricesMdEntriesGroup EXCEPT !.mktBidSize = one] : one \in Sample(8) }
        \cup { [ZeroBestPricesMdEntriesGroup EXCEPT !.mktOfferSize = one] : one \in Sample(8) }
        \cup { [ZeroBestPricesMdEntriesGroup EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroBestPricesMdEntriesGroup EXCEPT !.symbol = one] : one \in Sample(12) }

(* A run of Best Prices Md Entries Group, written one after another *)
RECURSIVE EncodeBestPricesMdEntriesGroupList(_)
EncodeBestPricesMdEntriesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBestPricesMdEntriesGroup(Head(messages)) \o EncodeBestPricesMdEntriesGroupList(Tail(messages))

(* As many Best Prices Md Entries Group as the field that counts them says *)
RECURSIVE ReadBestPricesMdEntriesGroupList(_, _)
ReadBestPricesMdEntriesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBestPricesMdEntriesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBestPricesMdEntriesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Best Prices Md Entries Group of each kind, for the lists that carry them *)
OneBestPricesMdEntriesGroup == { ZeroBestPricesMdEntriesGroup }

(***************************************************************************)
(* Best Prices Md Entries Groups                                           *)
(***************************************************************************)

BestPricesMdEntriesGroups ==
    [ blockLength              : Sample(2),
      bestPricesMdEntriesGroup : SampleLists(OneBestPricesMdEntriesGroup) ]

EncodeBestPricesMdEntriesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.bestPricesMdEntriesGroup), 1)
        \o EncodeBestPricesMdEntriesGroupList(message.bestPricesMdEntriesGroup)

DecodeBestPricesMdEntriesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup.ok THEN Fail ELSE
    LET bestPricesMdEntriesGroup == ReadBestPricesMdEntriesGroupList(numInGroup.rest, numInGroup.value) IN IF ~bestPricesMdEntriesGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         bestPricesMdEntriesGroup |-> bestPricesMdEntriesGroup.value ], bestPricesMdEntriesGroup.rest)

ZeroBestPricesMdEntriesGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      bestPricesMdEntriesGroup |-> << >> ]

(* Best Prices Md Entries Groups at zero, then each field in turn at the values it is checked at *)
CheckedBestPricesMdEntriesGroups ==
    { ZeroBestPricesMdEntriesGroups }
        \cup { [ZeroBestPricesMdEntriesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBestPricesMdEntriesGroups EXCEPT !.bestPricesMdEntriesGroup = one] : one \in SampleLists(OneBestPricesMdEntriesGroup) }

(***************************************************************************)
(* Best Prices Message                                                     *)
(***************************************************************************)

BestPricesMessage ==
    [ bestPricesMdEntriesGroups : BestPricesMdEntriesGroups ]

EncodeBestPricesMessage(message) ==
    EncodeBestPricesMdEntriesGroups(message.bestPricesMdEntriesGroups)

DecodeBestPricesMessage(bytes) ==
    LET bestPricesMdEntriesGroups == DecodeBestPricesMdEntriesGroups(bytes) IN IF ~bestPricesMdEntriesGroups.ok THEN Fail ELSE
    Ok([ bestPricesMdEntriesGroups |-> bestPricesMdEntriesGroups.value ], bestPricesMdEntriesGroups.rest)

ZeroBestPricesMessage ==
    [ bestPricesMdEntriesGroups |-> ZeroBestPricesMdEntriesGroups ]

(* Best Prices Message at zero, then each field in turn at the values it is checked at *)
CheckedBestPricesMessage ==
    { ZeroBestPricesMessage }
        \cup { [ZeroBestPricesMessage EXCEPT !.bestPricesMdEntriesGroups = one] : one \in CheckedBestPricesMdEntriesGroups }

(***************************************************************************)
(* Order Update Message: 50 bytes                                          *)
(***************************************************************************)

OrderUpdateMessage ==
    [ mdEntryId      : Sample(8),
      mdEntryPx      : Sample(8),
      mdEntrySize    : Sample(8),
      mdFlags        : Sample(4),
      rptSeqOptional : Sample(4),
      mdUpdateAction : Sample(1),
      mdEntryType    : Sample(1),
      board          : Sample(4),
      symbol         : Sample(12) ]

EncodeOrderUpdateMessage(message) ==
    message.mdEntryId
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.mdFlags
        \o message.rptSeqOptional
        \o message.mdUpdateAction
        \o message.mdEntryType
        \o message.board
        \o message.symbol

DecodeOrderUpdateMessage(bytes) ==
    LET mdEntryId == ReadBytes(bytes, 8) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(mdEntryId.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET mdFlags == ReadBytes(mdEntrySize.rest, 4) IN IF ~mdFlags.ok THEN Fail ELSE
    LET rptSeqOptional == ReadBytes(mdFlags.rest, 4) IN IF ~rptSeqOptional.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(rptSeqOptional.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET board == ReadBytes(mdEntryType.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ mdEntryId      |-> mdEntryId.value,
         mdEntryPx      |-> mdEntryPx.value,
         mdEntrySize    |-> mdEntrySize.value,
         mdFlags        |-> mdFlags.value,
         rptSeqOptional |-> rptSeqOptional.value,
         mdUpdateAction |-> mdUpdateAction.value,
         mdEntryType    |-> mdEntryType.value,
         board          |-> board.value,
         symbol         |-> symbol.value ], symbol.rest)

ZeroOrderUpdateMessage ==
    [ mdEntryId      |-> [i \in 1 .. 8 |-> 0],
      mdEntryPx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize    |-> [i \in 1 .. 8 |-> 0],
      mdFlags        |-> [i \in 1 .. 4 |-> 0],
      rptSeqOptional |-> [i \in 1 .. 4 |-> 0],
      mdUpdateAction |-> [i \in 1 .. 1 |-> 0],
      mdEntryType    |-> [i \in 1 .. 1 |-> 0],
      board          |-> [i \in 1 .. 4 |-> 0],
      symbol         |-> [i \in 1 .. 12 |-> 0] ]

(* Order Update Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderUpdateMessage ==
    { ZeroOrderUpdateMessage }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.mdEntryId = one] : one \in Sample(8) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.mdFlags = one] : one \in Sample(4) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.rptSeqOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroOrderUpdateMessage EXCEPT !.symbol = one] : one \in Sample(12) }

(***************************************************************************)
(* Order Execution Message: 74 bytes                                       *)
(***************************************************************************)

OrderExecutionMessage ==
    [ mdEntryId      : Sample(8),
      mdEntryPx      : Sample(8),
      mdEntrySize    : Sample(8),
      lastPx         : Sample(8),
      lastQty        : Sample(8),
      tradeId        : Sample(8),
      mdFlags        : Sample(4),
      rptSeqOptional : Sample(4),
      mdUpdateAction : Sample(1),
      mdEntryType    : Sample(1),
      board          : Sample(4),
      symbol         : Sample(12) ]

EncodeOrderExecutionMessage(message) ==
    message.mdEntryId
        \o message.mdEntryPx
        \o message.mdEntrySize
        \o message.lastPx
        \o message.lastQty
        \o message.tradeId
        \o message.mdFlags
        \o message.rptSeqOptional
        \o message.mdUpdateAction
        \o message.mdEntryType
        \o message.board
        \o message.symbol

DecodeOrderExecutionMessage(bytes) ==
    LET mdEntryId == ReadBytes(bytes, 8) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(mdEntryId.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == ReadBytes(mdEntryPx.rest, 8) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET lastPx == ReadBytes(mdEntrySize.rest, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 8) IN IF ~lastQty.ok THEN Fail ELSE
    LET tradeId == ReadBytes(lastQty.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET mdFlags == ReadBytes(tradeId.rest, 4) IN IF ~mdFlags.ok THEN Fail ELSE
    LET rptSeqOptional == ReadBytes(mdFlags.rest, 4) IN IF ~rptSeqOptional.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(rptSeqOptional.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdUpdateAction.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET board == ReadBytes(mdEntryType.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ mdEntryId      |-> mdEntryId.value,
         mdEntryPx      |-> mdEntryPx.value,
         mdEntrySize    |-> mdEntrySize.value,
         lastPx         |-> lastPx.value,
         lastQty        |-> lastQty.value,
         tradeId        |-> tradeId.value,
         mdFlags        |-> mdFlags.value,
         rptSeqOptional |-> rptSeqOptional.value,
         mdUpdateAction |-> mdUpdateAction.value,
         mdEntryType    |-> mdEntryType.value,
         board          |-> board.value,
         symbol         |-> symbol.value ], symbol.rest)

ZeroOrderExecutionMessage ==
    [ mdEntryId      |-> [i \in 1 .. 8 |-> 0],
      mdEntryPx      |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize    |-> [i \in 1 .. 8 |-> 0],
      lastPx         |-> [i \in 1 .. 8 |-> 0],
      lastQty        |-> [i \in 1 .. 8 |-> 0],
      tradeId        |-> [i \in 1 .. 8 |-> 0],
      mdFlags        |-> [i \in 1 .. 4 |-> 0],
      rptSeqOptional |-> [i \in 1 .. 4 |-> 0],
      mdUpdateAction |-> [i \in 1 .. 1 |-> 0],
      mdEntryType    |-> [i \in 1 .. 1 |-> 0],
      board          |-> [i \in 1 .. 4 |-> 0],
      symbol         |-> [i \in 1 .. 12 |-> 0] ]

(* Order Execution Message at zero, then each field in turn at the values it is checked at *)
CheckedOrderExecutionMessage ==
    { ZeroOrderExecutionMessage }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.mdEntryId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.mdEntrySize = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.lastQty = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.mdFlags = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.rptSeqOptional = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroOrderExecutionMessage EXCEPT !.symbol = one] : one \in Sample(12) }

(***************************************************************************)
(* Trade Message: 49 bytes                                                 *)
(***************************************************************************)

TradeMessage ==
    [ lastPx         : Sample(8),
      lastQty        : Sample(8),
      tradeId        : Sample(8),
      mdFlags        : Sample(4),
      rptSeqOptional : Sample(4),
      mdUpdateAction : Sample(1),
      board          : Sample(4),
      symbol         : Sample(12) ]

EncodeTradeMessage(message) ==
    message.lastPx
        \o message.lastQty
        \o message.tradeId
        \o message.mdFlags
        \o message.rptSeqOptional
        \o message.mdUpdateAction
        \o message.board
        \o message.symbol

DecodeTradeMessage(bytes) ==
    LET lastPx == ReadBytes(bytes, 8) IN IF ~lastPx.ok THEN Fail ELSE
    LET lastQty == ReadBytes(lastPx.rest, 8) IN IF ~lastQty.ok THEN Fail ELSE
    LET tradeId == ReadBytes(lastQty.rest, 8) IN IF ~tradeId.ok THEN Fail ELSE
    LET mdFlags == ReadBytes(tradeId.rest, 4) IN IF ~mdFlags.ok THEN Fail ELSE
    LET rptSeqOptional == ReadBytes(mdFlags.rest, 4) IN IF ~rptSeqOptional.ok THEN Fail ELSE
    LET mdUpdateAction == ReadBytes(rptSeqOptional.rest, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET board == ReadBytes(mdUpdateAction.rest, 4) IN IF ~board.ok THEN Fail ELSE
    LET symbol == ReadBytes(board.rest, 12) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ lastPx         |-> lastPx.value,
         lastQty        |-> lastQty.value,
         tradeId        |-> tradeId.value,
         mdFlags        |-> mdFlags.value,
         rptSeqOptional |-> rptSeqOptional.value,
         mdUpdateAction |-> mdUpdateAction.value,
         board          |-> board.value,
         symbol         |-> symbol.value ], symbol.rest)

ZeroTradeMessage ==
    [ lastPx         |-> [i \in 1 .. 8 |-> 0],
      lastQty        |-> [i \in 1 .. 8 |-> 0],
      tradeId        |-> [i \in 1 .. 8 |-> 0],
      mdFlags        |-> [i \in 1 .. 4 |-> 0],
      rptSeqOptional |-> [i \in 1 .. 4 |-> 0],
      mdUpdateAction |-> [i \in 1 .. 1 |-> 0],
      board          |-> [i \in 1 .. 4 |-> 0],
      symbol         |-> [i \in 1 .. 12 |-> 0] ]

(* Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedTradeMessage ==
    { ZeroTradeMessage }
        \cup { [ZeroTradeMessage EXCEPT !.lastPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.lastQty = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.tradeId = one] : one \in Sample(8) }
        \cup { [ZeroTradeMessage EXCEPT !.mdFlags = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.rptSeqOptional = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroTradeMessage EXCEPT !.board = one] : one \in Sample(4) }
        \cup { [ZeroTradeMessage EXCEPT !.symbol = one] : one \in Sample(12) }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

HeartbeatMessageCode == 1  \* 0x01
BestPricesMessageCode == 3  \* 0x03
EmptyBookMessageCode == 4  \* 0x04
OrderUpdateMessageCode == 5  \* 0x05
OrderExecutionMessageCode == 6  \* 0x06
TradeMessageCode == 16  \* 0x10

Payload ==
    [ tag : {HeartbeatMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {BestPricesMessageCode}, body : BestPricesMessage ]
        \cup [ tag : {EmptyBookMessageCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {OrderUpdateMessageCode}, body : OrderUpdateMessage ]
        \cup [ tag : {OrderExecutionMessageCode}, body : OrderExecutionMessage ]
        \cup [ tag : {TradeMessageCode}, body : TradeMessage ]

EncodePayload(message) ==
    CASE message.tag = HeartbeatMessageCode -> << >>
      [] message.tag = BestPricesMessageCode -> EncodeBestPricesMessage(message.body)
      [] message.tag = EmptyBookMessageCode -> << >>
      [] message.tag = OrderUpdateMessageCode -> EncodeOrderUpdateMessage(message.body)
      [] message.tag = OrderExecutionMessageCode -> EncodeOrderExecutionMessage(message.body)
      [] message.tag = TradeMessageCode -> EncodeTradeMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = HeartbeatMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = BestPricesMessageCode -> DecodeBestPricesMessage(bytes)
              [] tag = EmptyBookMessageCode -> Ok([empty |-> 0], bytes)
              [] tag = OrderUpdateMessageCode -> DecodeOrderUpdateMessage(bytes)
              [] tag = OrderExecutionMessageCode -> DecodeOrderExecutionMessage(bytes)
              [] tag = TradeMessageCode -> DecodeTradeMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> BestPricesMessageCode, body |-> one] : one \in CheckedBestPricesMessage }
        \cup { [tag |-> EmptyBookMessageCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> OrderUpdateMessageCode, body |-> one] : one \in CheckedOrderUpdateMessage }
        \cup { [tag |-> OrderExecutionMessageCode, body |-> one] : one \in CheckedOrderExecutionMessage }
        \cup { [tag |-> TradeMessageCode, body |-> one] : one \in CheckedTradeMessage }

(***************************************************************************)
(* Message                                                                 *)
(***************************************************************************)

Message ==
    [ blockLength : Sample(2),
      schemaId    : Sample(2),
      version     : Sample(2),
      payload     : Payload ]

EncodeMessage(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

DecodeMessage(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         schemaId    |-> schemaId.value,
         version     |-> version.value,
         payload     |-> payload.value ], payload.rest)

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
    { [ZeroMessage EXCEPT !.payload = [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BestPricesMessageCode, body |-> ZeroBestPricesMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> EmptyBookMessageCode, body |-> [empty |-> 0]]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderUpdateMessageCode, body |-> ZeroOrderUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OrderExecutionMessageCode, body |-> ZeroOrderExecutionMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> ZeroTradeMessage]] }

(***************************************************************************)
(* Udp Packet                                                              *)
(***************************************************************************)

UdpPacket ==
    [ marketDataPacketHeader  : MarketDataPacketHeader,
      incrementalPacketHeader : IncrementalPacketHeader,
      message                 : SampleLists(OneMessage) ]

EncodeUdpPacket(message) ==
    EncodeMarketDataPacketHeader(message.marketDataPacketHeader)
        \o EncodeIncrementalPacketHeader(message.incrementalPacketHeader)
        \o EncodeMessageList(message.message)

DecodeUdpPacket(bytes) ==
    LET marketDataPacketHeader == DecodeMarketDataPacketHeader(bytes) IN IF ~marketDataPacketHeader.ok THEN Fail ELSE
    LET incrementalPacketHeader == DecodeIncrementalPacketHeader(marketDataPacketHeader.rest) IN IF ~incrementalPacketHeader.ok THEN Fail ELSE
    LET message == ReadMessageAll(incrementalPacketHeader.rest) IN IF ~message.ok THEN Fail ELSE
    Ok([ marketDataPacketHeader  |-> marketDataPacketHeader.value,
         incrementalPacketHeader |-> incrementalPacketHeader.value,
         message                 |-> message.value ], message.rest)

ZeroUdpPacket ==
    [ marketDataPacketHeader  |-> ZeroMarketDataPacketHeader,
      incrementalPacketHeader |-> ZeroIncrementalPacketHeader,
      message                 |-> << >> ]

(* Udp Packet at zero, then each field in turn at the values it is checked at *)
CheckedUdpPacket ==
    { ZeroUdpPacket }
        \cup { [ZeroUdpPacket EXCEPT !.marketDataPacketHeader = one] : one \in CheckedMarketDataPacketHeader }
        \cup { [ZeroUdpPacket EXCEPT !.incrementalPacketHeader = one] : one \in CheckedIncrementalPacketHeader }
        \cup { [ZeroUdpPacket EXCEPT !.message = one] : one \in SampleLists(OneMessage) }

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

(* Every Market Data Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDataPacketHeader ==
    \A message \in CheckedMarketDataPacketHeader :
        LET read == DecodeMarketDataPacketHeader(EncodeMarketDataPacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Packet Header decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalPacketHeader ==
    \A message \in CheckedIncrementalPacketHeader :
        LET read == DecodeIncrementalPacketHeader(EncodeIncrementalPacketHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Prices Md Entries Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBestPricesMdEntriesGroup ==
    \A message \in CheckedBestPricesMdEntriesGroup :
        LET read == DecodeBestPricesMdEntriesGroup(EncodeBestPricesMdEntriesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Prices Md Entries Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBestPricesMdEntriesGroups ==
    \A message \in CheckedBestPricesMdEntriesGroups :
        LET read == DecodeBestPricesMdEntriesGroups(EncodeBestPricesMdEntriesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Prices Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestPricesMessage ==
    \A message \in CheckedBestPricesMessage :
        LET read == DecodeBestPricesMessage(EncodeBestPricesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderUpdateMessage ==
    \A message \in CheckedOrderUpdateMessage :
        LET read == DecodeOrderUpdateMessage(EncodeOrderUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Order Execution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOrderExecutionMessage ==
    \A message \in CheckedOrderExecutionMessage :
        LET read == DecodeOrderExecutionMessage(EncodeOrderExecutionMessage(message))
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

(* Every Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMessage ==
    \A message \in CheckedMessage :
        LET read == DecodeMessage(EncodeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Udp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripUdpPacket ==
    \A message \in CheckedUdpPacket :
        LET read == DecodeUdpPacket(EncodeUdpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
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

(* Market Data Packet Header laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDataPacketHeader ==
    << [ value |-> [ msgSeqNum   |-> Placed(1, 4),
                     msgSize     |-> Placed(5, 2),
                     msgFlags    |-> Placed(7, 2),
                     sendingTime |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Market Data Packet Header writes every byte where the model places it, and reads it from there *)
LayoutMarketDataPacketHeader ==
    \A at \in DOMAIN LaidMarketDataPacketHeader :
        LET laid == LaidMarketDataPacketHeader[at]
            read == DecodeMarketDataPacketHeader(laid.sent)
        IN  /\ EncodeMarketDataPacketHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Packet Header laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalPacketHeader ==
    << [ value |-> [ transactTime             |-> Placed(1, 8),
                     exchangeTradingSessionId |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Incremental Packet Header writes every byte where the model places it, and reads it from there *)
LayoutIncrementalPacketHeader ==
    \A at \in DOMAIN LaidIncrementalPacketHeader :
        LET laid == LaidIncrementalPacketHeader[at]
            read == DecodeIncrementalPacketHeader(laid.sent)
        IN  /\ EncodeIncrementalPacketHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Prices Md Entries Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBestPricesMdEntriesGroup ==
    << [ value |-> [ mktBidPx     |-> Placed(1, 8),
                     mktOfferPx   |-> Placed(9, 8),
                     mktBidSize   |-> Placed(17, 8),
                     mktOfferSize |-> Placed(25, 8),
                     board        |-> Placed(33, 4),
                     symbol       |-> Placed(37, 12) ],
         sent  |-> Placed(1, 48) ] >>

(* Best Prices Md Entries Group writes every byte where the model places it, and reads it from there *)
LayoutBestPricesMdEntriesGroup ==
    \A at \in DOMAIN LaidBestPricesMdEntriesGroup :
        LET laid == LaidBestPricesMdEntriesGroup[at]
            read == DecodeBestPricesMdEntriesGroup(laid.sent)
        IN  /\ EncodeBestPricesMdEntriesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Prices Md Entries Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBestPricesMdEntriesGroups ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     bestPricesMdEntriesGroup |-> <<LaidBestPricesMdEntriesGroup[1].value, LaidBestPricesMdEntriesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidBestPricesMdEntriesGroup[1].sent \o LaidBestPricesMdEntriesGroup[1].sent ] >>

(* Best Prices Md Entries Groups writes every byte where the model places it, and reads it from there *)
LayoutBestPricesMdEntriesGroups ==
    \A at \in DOMAIN LaidBestPricesMdEntriesGroups :
        LET laid == LaidBestPricesMdEntriesGroups[at]
            read == DecodeBestPricesMdEntriesGroups(laid.sent)
        IN  /\ EncodeBestPricesMdEntriesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Prices Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestPricesMessage ==
    << [ value |-> [ bestPricesMdEntriesGroups |-> LaidBestPricesMdEntriesGroups[1].value ],
         sent  |-> LaidBestPricesMdEntriesGroups[1].sent ] >>

(* Best Prices Message writes every byte where the model places it, and reads it from there *)
LayoutBestPricesMessage ==
    \A at \in DOMAIN LaidBestPricesMessage :
        LET laid == LaidBestPricesMessage[at]
            read == DecodeBestPricesMessage(laid.sent)
        IN  /\ EncodeBestPricesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderUpdateMessage ==
    << [ value |-> [ mdEntryId      |-> Placed(1, 8),
                     mdEntryPx      |-> Placed(9, 8),
                     mdEntrySize    |-> Placed(17, 8),
                     mdFlags        |-> Placed(25, 4),
                     rptSeqOptional |-> Placed(29, 4),
                     mdUpdateAction |-> Placed(33, 1),
                     mdEntryType    |-> Placed(34, 1),
                     board          |-> Placed(35, 4),
                     symbol         |-> Placed(39, 12) ],
         sent  |-> Placed(1, 50) ] >>

(* Order Update Message writes every byte where the model places it, and reads it from there *)
LayoutOrderUpdateMessage ==
    \A at \in DOMAIN LaidOrderUpdateMessage :
        LET laid == LaidOrderUpdateMessage[at]
            read == DecodeOrderUpdateMessage(laid.sent)
        IN  /\ EncodeOrderUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Order Execution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOrderExecutionMessage ==
    << [ value |-> [ mdEntryId      |-> Placed(1, 8),
                     mdEntryPx      |-> Placed(9, 8),
                     mdEntrySize    |-> Placed(17, 8),
                     lastPx         |-> Placed(25, 8),
                     lastQty        |-> Placed(33, 8),
                     tradeId        |-> Placed(41, 8),
                     mdFlags        |-> Placed(49, 4),
                     rptSeqOptional |-> Placed(53, 4),
                     mdUpdateAction |-> Placed(57, 1),
                     mdEntryType    |-> Placed(58, 1),
                     board          |-> Placed(59, 4),
                     symbol         |-> Placed(63, 12) ],
         sent  |-> Placed(1, 74) ] >>

(* Order Execution Message writes every byte where the model places it, and reads it from there *)
LayoutOrderExecutionMessage ==
    \A at \in DOMAIN LaidOrderExecutionMessage :
        LET laid == LaidOrderExecutionMessage[at]
            read == DecodeOrderExecutionMessage(laid.sent)
        IN  /\ EncodeOrderExecutionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeMessage ==
    << [ value |-> [ lastPx         |-> Placed(1, 8),
                     lastQty        |-> Placed(9, 8),
                     tradeId        |-> Placed(17, 8),
                     mdFlags        |-> Placed(25, 4),
                     rptSeqOptional |-> Placed(29, 4),
                     mdUpdateAction |-> Placed(33, 1),
                     board          |-> Placed(34, 4),
                     symbol         |-> Placed(38, 12) ],
         sent  |-> Placed(1, 49) ] >>

(* Trade Message writes every byte where the model places it, and reads it from there *)
LayoutTradeMessage ==
    \A at \in DOMAIN LaidTradeMessage :
        LET laid == LaidTradeMessage[at]
            read == DecodeTradeMessage(laid.sent)
        IN  /\ EncodeTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ blockLength |-> Placed(1, 2),
              schemaId    |-> Placed(5, 2),
              version     |-> Placed(7, 2),
              payload     |-> [tag |-> HeartbeatMessageCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 2) \o <<1, 0>> \o Placed(5, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> BestPricesMessageCode, body |-> LaidBestPricesMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<3, 0>> \o Placed(5, 4) \o LaidBestPricesMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> EmptyBookMessageCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 2) \o <<4, 0>> \o Placed(5, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderUpdateMessageCode, body |-> LaidOrderUpdateMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<5, 0>> \o Placed(5, 4) \o LaidOrderUpdateMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OrderExecutionMessageCode, body |-> LaidOrderExecutionMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<6, 0>> \o Placed(5, 4) \o LaidOrderExecutionMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradeMessageCode, body |-> LaidTradeMessage[1].value]],
         sent  |-> Placed(1, 2) \o <<16, 0>> \o Placed(5, 4) \o LaidTradeMessage[1].sent ] >>

(* Message writes every byte where the model places it, and reads it from there *)
LayoutMessage ==
    \A at \in DOMAIN LaidMessage :
        LET laid == LaidMessage[at]
            read == DecodeMessage(laid.sent)
        IN  /\ EncodeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Udp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidUdpPacket ==
    << [ value |-> [ marketDataPacketHeader  |-> LaidMarketDataPacketHeader[1].value,
                     incrementalPacketHeader |-> LaidIncrementalPacketHeader[1].value,
                     message                 |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> LaidMarketDataPacketHeader[1].sent \o LaidIncrementalPacketHeader[1].sent \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

(* Udp Packet writes every byte where the model places it, and reads it from there *)
LayoutUdpPacket ==
    \A at \in DOMAIN LaidUdpPacket :
        LET laid == LaidUdpPacket[at]
            read == DecodeUdpPacket(laid.sent)
        IN  /\ EncodeUdpPacket(laid.value) = laid.sent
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

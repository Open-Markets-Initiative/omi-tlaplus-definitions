--------- MODULE Cboe_TitaniumConsolidated_TcpOneEquities_v1_4_19 ----------
(***************************************************************************)
(* Chicago Board Options Exchange Tcp One Equities v1.4.19                 *)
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
(* Note: Adap Block is as many as Adap Blocks says, each of the one kind   *)
(* adapUpdate names by a field read ahead of them all, so they are read as *)
(* a choice between runs: the count is handed to it, and is varied with    *)
(* the run it counts.                                                      *)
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
(* Cboe One Login Message: 24 bytes                                        *)
(***************************************************************************)

CboeOneLoginMessage ==
    [ sessionSubId : Sample(4),
      username     : Sample(4),
      filler       : Sample(2),
      password     : Sample(10),
      nextSequence : Sample(4) ]

EncodeCboeOneLoginMessage(message) ==
    message.sessionSubId
        \o message.username
        \o message.filler
        \o message.password
        \o message.nextSequence

DecodeCboeOneLoginMessage(bytes) ==
    LET sessionSubId == ReadBytes(bytes, 4) IN IF ~sessionSubId.ok THEN Fail ELSE
    LET username == ReadBytes(sessionSubId.rest, 4) IN IF ~username.ok THEN Fail ELSE
    LET filler == ReadBytes(username.rest, 2) IN IF ~filler.ok THEN Fail ELSE
    LET password == ReadBytes(filler.rest, 10) IN IF ~password.ok THEN Fail ELSE
    LET nextSequence == ReadBytes(password.rest, 4) IN IF ~nextSequence.ok THEN Fail ELSE
    Ok([ sessionSubId |-> sessionSubId.value,
         username     |-> username.value,
         filler       |-> filler.value,
         password     |-> password.value,
         nextSequence |-> nextSequence.value ], nextSequence.rest)

ZeroCboeOneLoginMessage ==
    [ sessionSubId |-> [i \in 1 .. 4 |-> 0],
      username     |-> [i \in 1 .. 4 |-> 0],
      filler       |-> [i \in 1 .. 2 |-> 0],
      password     |-> [i \in 1 .. 10 |-> 0],
      nextSequence |-> [i \in 1 .. 4 |-> 0] ]

(* Cboe One Login Message at zero, then each field in turn at the values it is checked at *)
CheckedCboeOneLoginMessage ==
    { ZeroCboeOneLoginMessage }
        \cup { [ZeroCboeOneLoginMessage EXCEPT !.sessionSubId = one] : one \in Sample(4) }
        \cup { [ZeroCboeOneLoginMessage EXCEPT !.username = one] : one \in Sample(4) }
        \cup { [ZeroCboeOneLoginMessage EXCEPT !.filler = one] : one \in Sample(2) }
        \cup { [ZeroCboeOneLoginMessage EXCEPT !.password = one] : one \in Sample(10) }
        \cup { [ZeroCboeOneLoginMessage EXCEPT !.nextSequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Login Response Message: 1 bytes                                         *)
(***************************************************************************)

LoginResponseMessage ==
    [ status : Sample(1) ]

EncodeLoginResponseMessage(message) ==
    message.status

DecodeLoginResponseMessage(bytes) ==
    LET status == ReadBytes(bytes, 1) IN IF ~status.ok THEN Fail ELSE
    Ok([ status |-> status.value ], status.rest)

ZeroLoginResponseMessage ==
    [ status |-> [i \in 1 .. 1 |-> 0] ]

(* Login Response Message at zero, then each field in turn at the values it is checked at *)
CheckedLoginResponseMessage ==
    { ZeroLoginResponseMessage }
        \cup { [ZeroLoginResponseMessage EXCEPT !.status = one] : one \in Sample(1) }

(***************************************************************************)
(* Replay Complete Message: 4 bytes                                        *)
(***************************************************************************)

ReplayCompleteMessage ==
    [ sequence : Sample(4) ]

EncodeReplayCompleteMessage(message) ==
    message.sequence

DecodeReplayCompleteMessage(bytes) ==
    LET sequence == ReadBytes(bytes, 4) IN IF ~sequence.ok THEN Fail ELSE
    Ok([ sequence |-> sequence.value ], sequence.rest)

ZeroReplayCompleteMessage ==
    [ sequence |-> [i \in 1 .. 4 |-> 0] ]

(* Replay Complete Message at zero, then each field in turn at the values it is checked at *)
CheckedReplayCompleteMessage ==
    { ZeroReplayCompleteMessage }
        \cup { [ZeroReplayCompleteMessage EXCEPT !.sequence = one] : one \in Sample(4) }

(***************************************************************************)
(* Clear Quote Message: 17 bytes                                           *)
(***************************************************************************)

ClearQuoteMessage ==
    [ lastUpdateTimestamp : Sample(8),
      symbol              : Sample(8),
      marketCenter        : Sample(1) ]

EncodeClearQuoteMessage(message) ==
    message.lastUpdateTimestamp
        \o message.symbol
        \o message.marketCenter

DecodeClearQuoteMessage(bytes) ==
    LET lastUpdateTimestamp == ReadBytes(bytes, 8) IN IF ~lastUpdateTimestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(lastUpdateTimestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET marketCenter == ReadBytes(symbol.rest, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    Ok([ lastUpdateTimestamp |-> lastUpdateTimestamp.value,
         symbol              |-> symbol.value,
         marketCenter        |-> marketCenter.value ], marketCenter.rest)

ZeroClearQuoteMessage ==
    [ lastUpdateTimestamp |-> [i \in 1 .. 8 |-> 0],
      symbol              |-> [i \in 1 .. 8 |-> 0],
      marketCenter        |-> [i \in 1 .. 1 |-> 0] ]

(* Clear Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedClearQuoteMessage ==
    { ZeroClearQuoteMessage }
        \cup { [ZeroClearQuoteMessage EXCEPT !.lastUpdateTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroClearQuoteMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroClearQuoteMessage EXCEPT !.marketCenter = one] : one \in Sample(1) }

(***************************************************************************)
(* Fractional Symbol Summary Message: 65 bytes                             *)
(***************************************************************************)

FractionalSymbolSummaryMessage ==
    [ lastUpdateTimestamp          : Sample(8),
      symbol                       : Sample(8),
      cboeCumulativeExecutedVolume : Sample(8),
      consolidatedBestBidPrice     : Sample(8),
      consolidatedBestBidQuantity  : Sample(8),
      consolidatedBestAskPrice     : Sample(8),
      consolidatedBestAskQuantity  : Sample(8),
      nationalCumulativeVolume     : Sample(8),
      fractionalSymbolSummaryFlags : Sample(1) ]

EncodeFractionalSymbolSummaryMessage(message) ==
    message.lastUpdateTimestamp
        \o message.symbol
        \o message.cboeCumulativeExecutedVolume
        \o message.consolidatedBestBidPrice
        \o message.consolidatedBestBidQuantity
        \o message.consolidatedBestAskPrice
        \o message.consolidatedBestAskQuantity
        \o message.nationalCumulativeVolume
        \o message.fractionalSymbolSummaryFlags

DecodeFractionalSymbolSummaryMessage(bytes) ==
    LET lastUpdateTimestamp == ReadBytes(bytes, 8) IN IF ~lastUpdateTimestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(lastUpdateTimestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET cboeCumulativeExecutedVolume == ReadBytes(symbol.rest, 8) IN IF ~cboeCumulativeExecutedVolume.ok THEN Fail ELSE
    LET consolidatedBestBidPrice == ReadBytes(cboeCumulativeExecutedVolume.rest, 8) IN IF ~consolidatedBestBidPrice.ok THEN Fail ELSE
    LET consolidatedBestBidQuantity == ReadBytes(consolidatedBestBidPrice.rest, 8) IN IF ~consolidatedBestBidQuantity.ok THEN Fail ELSE
    LET consolidatedBestAskPrice == ReadBytes(consolidatedBestBidQuantity.rest, 8) IN IF ~consolidatedBestAskPrice.ok THEN Fail ELSE
    LET consolidatedBestAskQuantity == ReadBytes(consolidatedBestAskPrice.rest, 8) IN IF ~consolidatedBestAskQuantity.ok THEN Fail ELSE
    LET nationalCumulativeVolume == ReadBytes(consolidatedBestAskQuantity.rest, 8) IN IF ~nationalCumulativeVolume.ok THEN Fail ELSE
    LET fractionalSymbolSummaryFlags == ReadBytes(nationalCumulativeVolume.rest, 1) IN IF ~fractionalSymbolSummaryFlags.ok THEN Fail ELSE
    Ok([ lastUpdateTimestamp          |-> lastUpdateTimestamp.value,
         symbol                       |-> symbol.value,
         cboeCumulativeExecutedVolume |-> cboeCumulativeExecutedVolume.value,
         consolidatedBestBidPrice     |-> consolidatedBestBidPrice.value,
         consolidatedBestBidQuantity  |-> consolidatedBestBidQuantity.value,
         consolidatedBestAskPrice     |-> consolidatedBestAskPrice.value,
         consolidatedBestAskQuantity  |-> consolidatedBestAskQuantity.value,
         nationalCumulativeVolume     |-> nationalCumulativeVolume.value,
         fractionalSymbolSummaryFlags |-> fractionalSymbolSummaryFlags.value ], fractionalSymbolSummaryFlags.rest)

ZeroFractionalSymbolSummaryMessage ==
    [ lastUpdateTimestamp          |-> [i \in 1 .. 8 |-> 0],
      symbol                       |-> [i \in 1 .. 8 |-> 0],
      cboeCumulativeExecutedVolume |-> [i \in 1 .. 8 |-> 0],
      consolidatedBestBidPrice     |-> [i \in 1 .. 8 |-> 0],
      consolidatedBestBidQuantity  |-> [i \in 1 .. 8 |-> 0],
      consolidatedBestAskPrice     |-> [i \in 1 .. 8 |-> 0],
      consolidatedBestAskQuantity  |-> [i \in 1 .. 8 |-> 0],
      nationalCumulativeVolume     |-> [i \in 1 .. 8 |-> 0],
      fractionalSymbolSummaryFlags |-> [i \in 1 .. 1 |-> 0] ]

(* Fractional Symbol Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalSymbolSummaryMessage ==
    { ZeroFractionalSymbolSummaryMessage }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.lastUpdateTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.cboeCumulativeExecutedVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.consolidatedBestBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.consolidatedBestBidQuantity = one] : one \in Sample(8) }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.consolidatedBestAskPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.consolidatedBestAskQuantity = one] : one \in Sample(8) }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.nationalCumulativeVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalSymbolSummaryMessage EXCEPT !.fractionalSymbolSummaryFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Best Quote Update Message: 33 bytes                                     *)
(***************************************************************************)

BestQuoteUpdateMessage ==
    [ lastUpdateTimestamp        : Sample(8),
      symbol                     : Sample(8),
      sideIndicator              : Sample(1),
      consolidatedBestQuotePrice : Sample(8),
      consolidatedQuoteQuantity  : Sample(8) ]

EncodeBestQuoteUpdateMessage(message) ==
    message.lastUpdateTimestamp
        \o message.symbol
        \o message.sideIndicator
        \o message.consolidatedBestQuotePrice
        \o message.consolidatedQuoteQuantity

DecodeBestQuoteUpdateMessage(bytes) ==
    LET lastUpdateTimestamp == ReadBytes(bytes, 8) IN IF ~lastUpdateTimestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(lastUpdateTimestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET sideIndicator == ReadBytes(symbol.rest, 1) IN IF ~sideIndicator.ok THEN Fail ELSE
    LET consolidatedBestQuotePrice == ReadBytes(sideIndicator.rest, 8) IN IF ~consolidatedBestQuotePrice.ok THEN Fail ELSE
    LET consolidatedQuoteQuantity == ReadBytes(consolidatedBestQuotePrice.rest, 8) IN IF ~consolidatedQuoteQuantity.ok THEN Fail ELSE
    Ok([ lastUpdateTimestamp        |-> lastUpdateTimestamp.value,
         symbol                     |-> symbol.value,
         sideIndicator              |-> sideIndicator.value,
         consolidatedBestQuotePrice |-> consolidatedBestQuotePrice.value,
         consolidatedQuoteQuantity  |-> consolidatedQuoteQuantity.value ], consolidatedQuoteQuantity.rest)

ZeroBestQuoteUpdateMessage ==
    [ lastUpdateTimestamp        |-> [i \in 1 .. 8 |-> 0],
      symbol                     |-> [i \in 1 .. 8 |-> 0],
      sideIndicator              |-> [i \in 1 .. 1 |-> 0],
      consolidatedBestQuotePrice |-> [i \in 1 .. 8 |-> 0],
      consolidatedQuoteQuantity  |-> [i \in 1 .. 8 |-> 0] ]

(* Best Quote Update Message at zero, then each field in turn at the values it is checked at *)
CheckedBestQuoteUpdateMessage ==
    { ZeroBestQuoteUpdateMessage }
        \cup { [ZeroBestQuoteUpdateMessage EXCEPT !.lastUpdateTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroBestQuoteUpdateMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroBestQuoteUpdateMessage EXCEPT !.sideIndicator = one] : one \in Sample(1) }
        \cup { [ZeroBestQuoteUpdateMessage EXCEPT !.consolidatedBestQuotePrice = one] : one \in Sample(8) }
        \cup { [ZeroBestQuoteUpdateMessage EXCEPT !.consolidatedQuoteQuantity = one] : one \in Sample(8) }

(***************************************************************************)
(* Cboe Market Status Message: 11 bytes                                    *)
(***************************************************************************)

CboeMarketStatusMessage ==
    [ timestamp        : Sample(8),
      marketCenter     : Sample(1),
      marketStatus     : Sample(1),
      sessionIndicator : Sample(1) ]

EncodeCboeMarketStatusMessage(message) ==
    message.timestamp
        \o message.marketCenter
        \o message.marketStatus
        \o message.sessionIndicator

DecodeCboeMarketStatusMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketCenter == ReadBytes(timestamp.rest, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    LET marketStatus == ReadBytes(marketCenter.rest, 1) IN IF ~marketStatus.ok THEN Fail ELSE
    LET sessionIndicator == ReadBytes(marketStatus.rest, 1) IN IF ~sessionIndicator.ok THEN Fail ELSE
    Ok([ timestamp        |-> timestamp.value,
         marketCenter     |-> marketCenter.value,
         marketStatus     |-> marketStatus.value,
         sessionIndicator |-> sessionIndicator.value ], sessionIndicator.rest)

ZeroCboeMarketStatusMessage ==
    [ timestamp        |-> [i \in 1 .. 8 |-> 0],
      marketCenter     |-> [i \in 1 .. 1 |-> 0],
      marketStatus     |-> [i \in 1 .. 1 |-> 0],
      sessionIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Cboe Market Status Message at zero, then each field in turn at the values it is checked at *)
CheckedCboeMarketStatusMessage ==
    { ZeroCboeMarketStatusMessage }
        \cup { [ZeroCboeMarketStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroCboeMarketStatusMessage EXCEPT !.marketCenter = one] : one \in Sample(1) }
        \cup { [ZeroCboeMarketStatusMessage EXCEPT !.marketStatus = one] : one \in Sample(1) }
        \cup { [ZeroCboeMarketStatusMessage EXCEPT !.sessionIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Short Update Adap Block: 10 bytes                                       *)
(***************************************************************************)

ShortUpdateAdapBlock ==
    [ marketCenter  : Sample(1),
      side          : Sample(1),
      priceShort    : Sample(4),
      quantityShort : Sample(4) ]

EncodeShortUpdateAdapBlock(message) ==
    message.marketCenter
        \o message.side
        \o message.priceShort
        \o message.quantityShort

DecodeShortUpdateAdapBlock(bytes) ==
    LET marketCenter == ReadBytes(bytes, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenter.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceShort == ReadBytes(side.rest, 4) IN IF ~priceShort.ok THEN Fail ELSE
    LET quantityShort == ReadBytes(priceShort.rest, 4) IN IF ~quantityShort.ok THEN Fail ELSE
    Ok([ marketCenter  |-> marketCenter.value,
         side          |-> side.value,
         priceShort    |-> priceShort.value,
         quantityShort |-> quantityShort.value ], quantityShort.rest)

ZeroShortUpdateAdapBlock ==
    [ marketCenter  |-> [i \in 1 .. 1 |-> 0],
      side          |-> [i \in 1 .. 1 |-> 0],
      priceShort    |-> [i \in 1 .. 4 |-> 0],
      quantityShort |-> [i \in 1 .. 4 |-> 0] ]

(* Short Update Adap Block at zero, then each field in turn at the values it is checked at *)
CheckedShortUpdateAdapBlock ==
    { ZeroShortUpdateAdapBlock }
        \cup { [ZeroShortUpdateAdapBlock EXCEPT !.marketCenter = one] : one \in Sample(1) }
        \cup { [ZeroShortUpdateAdapBlock EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroShortUpdateAdapBlock EXCEPT !.priceShort = one] : one \in Sample(4) }
        \cup { [ZeroShortUpdateAdapBlock EXCEPT !.quantityShort = one] : one \in Sample(4) }

(* A run of Short Update Adap Block, written one after another *)
RECURSIVE EncodeShortUpdateAdapBlockList(_)
EncodeShortUpdateAdapBlockList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortUpdateAdapBlock(Head(messages)) \o EncodeShortUpdateAdapBlockList(Tail(messages))

(* As many Short Update Adap Block as the field that counts them says *)
RECURSIVE ReadShortUpdateAdapBlockList(_, _)
ReadShortUpdateAdapBlockList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortUpdateAdapBlock(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortUpdateAdapBlockList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Update Adap Block of each kind, for the lists that carry them *)
OneShortUpdateAdapBlock == { ZeroShortUpdateAdapBlock }

(***************************************************************************)
(* Long Update Adap Block: 18 bytes                                        *)
(***************************************************************************)

LongUpdateAdapBlock ==
    [ marketCenter : Sample(1),
      side         : Sample(1),
      priceLong    : Sample(8),
      quantityLong : Sample(8) ]

EncodeLongUpdateAdapBlock(message) ==
    message.marketCenter
        \o message.side
        \o message.priceLong
        \o message.quantityLong

DecodeLongUpdateAdapBlock(bytes) ==
    LET marketCenter == ReadBytes(bytes, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenter.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET priceLong == ReadBytes(side.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    LET quantityLong == ReadBytes(priceLong.rest, 8) IN IF ~quantityLong.ok THEN Fail ELSE
    Ok([ marketCenter |-> marketCenter.value,
         side         |-> side.value,
         priceLong    |-> priceLong.value,
         quantityLong |-> quantityLong.value ], quantityLong.rest)

ZeroLongUpdateAdapBlock ==
    [ marketCenter |-> [i \in 1 .. 1 |-> 0],
      side         |-> [i \in 1 .. 1 |-> 0],
      priceLong    |-> [i \in 1 .. 8 |-> 0],
      quantityLong |-> [i \in 1 .. 8 |-> 0] ]

(* Long Update Adap Block at zero, then each field in turn at the values it is checked at *)
CheckedLongUpdateAdapBlock ==
    { ZeroLongUpdateAdapBlock }
        \cup { [ZeroLongUpdateAdapBlock EXCEPT !.marketCenter = one] : one \in Sample(1) }
        \cup { [ZeroLongUpdateAdapBlock EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroLongUpdateAdapBlock EXCEPT !.priceLong = one] : one \in Sample(8) }
        \cup { [ZeroLongUpdateAdapBlock EXCEPT !.quantityLong = one] : one \in Sample(8) }

(* A run of Long Update Adap Block, written one after another *)
RECURSIVE EncodeLongUpdateAdapBlockList(_)
EncodeLongUpdateAdapBlockList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongUpdateAdapBlock(Head(messages)) \o EncodeLongUpdateAdapBlockList(Tail(messages))

(* As many Long Update Adap Block as the field that counts them says *)
RECURSIVE ReadLongUpdateAdapBlockList(_, _)
ReadLongUpdateAdapBlockList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongUpdateAdapBlock(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongUpdateAdapBlockList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Update Adap Block of each kind, for the lists that carry them *)
OneLongUpdateAdapBlock == { ZeroLongUpdateAdapBlock }

(***************************************************************************)
(* Adap Update, selected by Adap Block Size                                *)
(***************************************************************************)

ShortUpdateAdapBlockCode == 10  \* 0x0a
LongUpdateAdapBlockCode == 18  \* 0x12

AdapUpdate ==
    { [tag |-> ShortUpdateAdapBlockCode, body |-> one] : one \in SampleLists(OneShortUpdateAdapBlock) }
        \cup { [tag |-> LongUpdateAdapBlockCode, body |-> one] : one \in SampleLists(OneLongUpdateAdapBlock) }

EncodeAdapUpdate(message) ==
    CASE message.tag = ShortUpdateAdapBlockCode -> EncodeShortUpdateAdapBlockList(message.body)
      [] message.tag = LongUpdateAdapBlockCode -> EncodeLongUpdateAdapBlockList(message.body)

(* How many Short Update Adap Block a Adap Update holds, which is what Adap Blocks states. *)
(* A case that is no run of them says nothing about the number, so it holds whatever was stated. *)
CountAdapUpdate(choice, stated) ==
    CASE choice.tag = ShortUpdateAdapBlockCode -> Len(choice.body)
      [] choice.tag = LongUpdateAdapBlockCode -> Len(choice.body)

DecodeAdapUpdate(tag, count, bytes) ==
    LET read ==
            CASE tag = ShortUpdateAdapBlockCode -> ReadShortUpdateAdapBlockList(bytes, count)
              [] tag = LongUpdateAdapBlockCode -> ReadLongUpdateAdapBlockList(bytes, count)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroAdapUpdate == [tag |-> ShortUpdateAdapBlockCode, body |-> << >>]

(* Each Adap Update in turn, at the values the message it names is checked at *)
CheckedAdapUpdate ==
    { [tag |-> ShortUpdateAdapBlockCode, body |-> one] : one \in SampleLists(OneShortUpdateAdapBlock) }
        \cup { [tag |-> LongUpdateAdapBlockCode, body |-> one] : one \in SampleLists(OneLongUpdateAdapBlock) }

(***************************************************************************)
(* Adap Message                                                            *)
(***************************************************************************)

AdapMessage ==
    [ lastUpdateTimestamp : Sample(8),
      symbol              : Sample(8),
      adapFlags           : Sample(1),
      reserved1           : Sample(1),
      adapBlocks          : 0 .. 255,
      adapBlock           : AdapUpdate ]

EncodeAdapMessage(message) ==
    message.lastUpdateTimestamp
        \o message.symbol
        \o message.adapFlags
        \o message.reserved1
        \o EncodeUIntBE(message.adapBlocks, 1)
        \o EncodeUIntBE(message.adapBlock.tag, 1)
        \o EncodeAdapUpdate(message.adapBlock)

DecodeAdapMessage(bytes) ==
    LET lastUpdateTimestamp == ReadBytes(bytes, 8) IN IF ~lastUpdateTimestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(lastUpdateTimestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET adapFlags == ReadBytes(symbol.rest, 1) IN IF ~adapFlags.ok THEN Fail ELSE
    LET reserved1 == ReadBytes(adapFlags.rest, 1) IN IF ~reserved1.ok THEN Fail ELSE
    LET adapBlocks == ReadUIntBE(reserved1.rest, 1) IN IF ~adapBlocks.ok THEN Fail ELSE
    LET adapBlockSize == ReadUIntBE(adapBlocks.rest, 1) IN IF ~adapBlockSize.ok THEN Fail ELSE
    LET adapBlock == DecodeAdapUpdate(adapBlockSize.value, adapBlocks.value, adapBlockSize.rest) IN IF ~adapBlock.ok THEN Fail ELSE
    Ok([ lastUpdateTimestamp |-> lastUpdateTimestamp.value,
         symbol              |-> symbol.value,
         adapFlags           |-> adapFlags.value,
         reserved1           |-> reserved1.value,
         adapBlocks          |-> adapBlocks.value,
         adapBlock           |-> adapBlock.value ], adapBlock.rest)

ZeroAdapMessage ==
    [ lastUpdateTimestamp |-> [i \in 1 .. 8 |-> 0],
      symbol              |-> [i \in 1 .. 8 |-> 0],
      adapFlags           |-> [i \in 1 .. 1 |-> 0],
      reserved1           |-> [i \in 1 .. 1 |-> 0],
      adapBlocks          |-> 0,
      adapBlock           |-> ZeroAdapUpdate ]

(* Adap Message at zero, then each field in turn at the values it is checked at *)
(* Adap Blocks is varied with the Adap Update it counts, which is read as many as it says *)
CheckedAdapMessage ==
    { ZeroAdapMessage }
        \cup { [ZeroAdapMessage EXCEPT !.lastUpdateTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroAdapMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroAdapMessage EXCEPT !.adapFlags = one] : one \in Sample(1) }
        \cup { [ZeroAdapMessage EXCEPT !.reserved1 = one] : one \in Sample(1) }
        \cup { [ZeroAdapMessage EXCEPT !.adapBlocks = CountAdapUpdate(one, 0), !.adapBlock = one] : one \in CheckedAdapUpdate }

(***************************************************************************)
(* Rpi Message: 18 bytes                                                   *)
(***************************************************************************)

RpiMessage ==
    [ timestamp              : Sample(8),
      symbol                 : Sample(8),
      marketCenter           : Sample(1),
      retailPriceImprovement : Sample(1) ]

EncodeRpiMessage(message) ==
    message.timestamp
        \o message.symbol
        \o message.marketCenter
        \o message.retailPriceImprovement

DecodeRpiMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET marketCenter == ReadBytes(symbol.rest, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    LET retailPriceImprovement == ReadBytes(marketCenter.rest, 1) IN IF ~retailPriceImprovement.ok THEN Fail ELSE
    Ok([ timestamp              |-> timestamp.value,
         symbol                 |-> symbol.value,
         marketCenter           |-> marketCenter.value,
         retailPriceImprovement |-> retailPriceImprovement.value ], retailPriceImprovement.rest)

ZeroRpiMessage ==
    [ timestamp              |-> [i \in 1 .. 8 |-> 0],
      symbol                 |-> [i \in 1 .. 8 |-> 0],
      marketCenter           |-> [i \in 1 .. 1 |-> 0],
      retailPriceImprovement |-> [i \in 1 .. 1 |-> 0] ]

(* Rpi Message at zero, then each field in turn at the values it is checked at *)
CheckedRpiMessage ==
    { ZeroRpiMessage }
        \cup { [ZeroRpiMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroRpiMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroRpiMessage EXCEPT !.marketCenter = one] : one \in Sample(1) }
        \cup { [ZeroRpiMessage EXCEPT !.retailPriceImprovement = one] : one \in Sample(1) }

(***************************************************************************)
(* Fractional Trade Message: 58 bytes                                      *)
(***************************************************************************)

FractionalTradeMessage ==
    [ transactionTime              : Sample(8),
      symbol                       : Sample(8),
      marketCenter                 : Sample(1),
      marketCenterExecutionId      : Sample(8),
      lastPrice                    : Sample(8),
      lastQuantity                 : Sample(8),
      cboeCumulativeExecutedVolume : Sample(8),
      nationalCumulativeVolume     : Sample(8),
      fractionalTradeFlags         : Sample(1) ]

EncodeFractionalTradeMessage(message) ==
    message.transactionTime
        \o message.symbol
        \o message.marketCenter
        \o message.marketCenterExecutionId
        \o message.lastPrice
        \o message.lastQuantity
        \o message.cboeCumulativeExecutedVolume
        \o message.nationalCumulativeVolume
        \o message.fractionalTradeFlags

DecodeFractionalTradeMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET symbol == ReadBytes(transactionTime.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET marketCenter == ReadBytes(symbol.rest, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    LET marketCenterExecutionId == ReadBytes(marketCenter.rest, 8) IN IF ~marketCenterExecutionId.ok THEN Fail ELSE
    LET lastPrice == ReadBytes(marketCenterExecutionId.rest, 8) IN IF ~lastPrice.ok THEN Fail ELSE
    LET lastQuantity == ReadBytes(lastPrice.rest, 8) IN IF ~lastQuantity.ok THEN Fail ELSE
    LET cboeCumulativeExecutedVolume == ReadBytes(lastQuantity.rest, 8) IN IF ~cboeCumulativeExecutedVolume.ok THEN Fail ELSE
    LET nationalCumulativeVolume == ReadBytes(cboeCumulativeExecutedVolume.rest, 8) IN IF ~nationalCumulativeVolume.ok THEN Fail ELSE
    LET fractionalTradeFlags == ReadBytes(nationalCumulativeVolume.rest, 1) IN IF ~fractionalTradeFlags.ok THEN Fail ELSE
    Ok([ transactionTime              |-> transactionTime.value,
         symbol                       |-> symbol.value,
         marketCenter                 |-> marketCenter.value,
         marketCenterExecutionId      |-> marketCenterExecutionId.value,
         lastPrice                    |-> lastPrice.value,
         lastQuantity                 |-> lastQuantity.value,
         cboeCumulativeExecutedVolume |-> cboeCumulativeExecutedVolume.value,
         nationalCumulativeVolume     |-> nationalCumulativeVolume.value,
         fractionalTradeFlags         |-> fractionalTradeFlags.value ], fractionalTradeFlags.rest)

ZeroFractionalTradeMessage ==
    [ transactionTime              |-> [i \in 1 .. 8 |-> 0],
      symbol                       |-> [i \in 1 .. 8 |-> 0],
      marketCenter                 |-> [i \in 1 .. 1 |-> 0],
      marketCenterExecutionId      |-> [i \in 1 .. 8 |-> 0],
      lastPrice                    |-> [i \in 1 .. 8 |-> 0],
      lastQuantity                 |-> [i \in 1 .. 8 |-> 0],
      cboeCumulativeExecutedVolume |-> [i \in 1 .. 8 |-> 0],
      nationalCumulativeVolume     |-> [i \in 1 .. 8 |-> 0],
      fractionalTradeFlags         |-> [i \in 1 .. 1 |-> 0] ]

(* Fractional Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalTradeMessage ==
    { ZeroFractionalTradeMessage }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.marketCenter = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.marketCenterExecutionId = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.lastPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.lastQuantity = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.cboeCumulativeExecutedVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.nationalCumulativeVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeMessage EXCEPT !.fractionalTradeFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Fractional Trade Break Message: 42 bytes                                *)
(***************************************************************************)

FractionalTradeBreakMessage ==
    [ transactionTime              : Sample(8),
      symbol                       : Sample(8),
      marketCenter                 : Sample(1),
      marketCenterExecutionId      : Sample(8),
      cboeCumulativeExecutedVolume : Sample(8),
      nationalCumulativeVolume     : Sample(8),
      fractionalTradeBreakFlags    : Sample(1) ]

EncodeFractionalTradeBreakMessage(message) ==
    message.transactionTime
        \o message.symbol
        \o message.marketCenter
        \o message.marketCenterExecutionId
        \o message.cboeCumulativeExecutedVolume
        \o message.nationalCumulativeVolume
        \o message.fractionalTradeBreakFlags

DecodeFractionalTradeBreakMessage(bytes) ==
    LET transactionTime == ReadBytes(bytes, 8) IN IF ~transactionTime.ok THEN Fail ELSE
    LET symbol == ReadBytes(transactionTime.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET marketCenter == ReadBytes(symbol.rest, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    LET marketCenterExecutionId == ReadBytes(marketCenter.rest, 8) IN IF ~marketCenterExecutionId.ok THEN Fail ELSE
    LET cboeCumulativeExecutedVolume == ReadBytes(marketCenterExecutionId.rest, 8) IN IF ~cboeCumulativeExecutedVolume.ok THEN Fail ELSE
    LET nationalCumulativeVolume == ReadBytes(cboeCumulativeExecutedVolume.rest, 8) IN IF ~nationalCumulativeVolume.ok THEN Fail ELSE
    LET fractionalTradeBreakFlags == ReadBytes(nationalCumulativeVolume.rest, 1) IN IF ~fractionalTradeBreakFlags.ok THEN Fail ELSE
    Ok([ transactionTime              |-> transactionTime.value,
         symbol                       |-> symbol.value,
         marketCenter                 |-> marketCenter.value,
         marketCenterExecutionId      |-> marketCenterExecutionId.value,
         cboeCumulativeExecutedVolume |-> cboeCumulativeExecutedVolume.value,
         nationalCumulativeVolume     |-> nationalCumulativeVolume.value,
         fractionalTradeBreakFlags    |-> fractionalTradeBreakFlags.value ], fractionalTradeBreakFlags.rest)

ZeroFractionalTradeBreakMessage ==
    [ transactionTime              |-> [i \in 1 .. 8 |-> 0],
      symbol                       |-> [i \in 1 .. 8 |-> 0],
      marketCenter                 |-> [i \in 1 .. 1 |-> 0],
      marketCenterExecutionId      |-> [i \in 1 .. 8 |-> 0],
      cboeCumulativeExecutedVolume |-> [i \in 1 .. 8 |-> 0],
      nationalCumulativeVolume     |-> [i \in 1 .. 8 |-> 0],
      fractionalTradeBreakFlags    |-> [i \in 1 .. 1 |-> 0] ]

(* Fractional Trade Break Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalTradeBreakMessage ==
    { ZeroFractionalTradeBreakMessage }
        \cup { [ZeroFractionalTradeBreakMessage EXCEPT !.transactionTime = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeBreakMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeBreakMessage EXCEPT !.marketCenter = one] : one \in Sample(1) }
        \cup { [ZeroFractionalTradeBreakMessage EXCEPT !.marketCenterExecutionId = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeBreakMessage EXCEPT !.cboeCumulativeExecutedVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeBreakMessage EXCEPT !.nationalCumulativeVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalTradeBreakMessage EXCEPT !.fractionalTradeBreakFlags = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Status Message: 19 bytes                                        *)
(***************************************************************************)

TradingStatusMessage ==
    [ timestamp     : Sample(8),
      symbol        : Sample(8),
      marketCenter  : Sample(1),
      tradingStatus : Sample(1),
      regShoAction  : Sample(1) ]

EncodeTradingStatusMessage(message) ==
    message.timestamp
        \o message.symbol
        \o message.marketCenter
        \o message.tradingStatus
        \o message.regShoAction

DecodeTradingStatusMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET marketCenter == ReadBytes(symbol.rest, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    LET tradingStatus == ReadBytes(marketCenter.rest, 1) IN IF ~tradingStatus.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(tradingStatus.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    Ok([ timestamp     |-> timestamp.value,
         symbol        |-> symbol.value,
         marketCenter  |-> marketCenter.value,
         tradingStatus |-> tradingStatus.value,
         regShoAction  |-> regShoAction.value ], regShoAction.rest)

ZeroTradingStatusMessage ==
    [ timestamp     |-> [i \in 1 .. 8 |-> 0],
      symbol        |-> [i \in 1 .. 8 |-> 0],
      marketCenter  |-> [i \in 1 .. 1 |-> 0],
      tradingStatus |-> [i \in 1 .. 1 |-> 0],
      regShoAction  |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Status Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingStatusMessage ==
    { ZeroTradingStatusMessage }
        \cup { [ZeroTradingStatusMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.marketCenter = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.tradingStatus = one] : one \in Sample(1) }
        \cup { [ZeroTradingStatusMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Opening Closing Price Message: 26 bytes                                 *)
(***************************************************************************)

OpeningClosingPriceMessage ==
    [ timestamp          : Sample(8),
      symbol             : Sample(8),
      marketCenter       : Sample(1),
      openCloseIndicator : Sample(1),
      priceLong          : Sample(8) ]

EncodeOpeningClosingPriceMessage(message) ==
    message.timestamp
        \o message.symbol
        \o message.marketCenter
        \o message.openCloseIndicator
        \o message.priceLong

DecodeOpeningClosingPriceMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET marketCenter == ReadBytes(symbol.rest, 1) IN IF ~marketCenter.ok THEN Fail ELSE
    LET openCloseIndicator == ReadBytes(marketCenter.rest, 1) IN IF ~openCloseIndicator.ok THEN Fail ELSE
    LET priceLong == ReadBytes(openCloseIndicator.rest, 8) IN IF ~priceLong.ok THEN Fail ELSE
    Ok([ timestamp          |-> timestamp.value,
         symbol             |-> symbol.value,
         marketCenter       |-> marketCenter.value,
         openCloseIndicator |-> openCloseIndicator.value,
         priceLong          |-> priceLong.value ], priceLong.rest)

ZeroOpeningClosingPriceMessage ==
    [ timestamp          |-> [i \in 1 .. 8 |-> 0],
      symbol             |-> [i \in 1 .. 8 |-> 0],
      marketCenter       |-> [i \in 1 .. 1 |-> 0],
      openCloseIndicator |-> [i \in 1 .. 1 |-> 0],
      priceLong          |-> [i \in 1 .. 8 |-> 0] ]

(* Opening Closing Price Message at zero, then each field in turn at the values it is checked at *)
CheckedOpeningClosingPriceMessage ==
    { ZeroOpeningClosingPriceMessage }
        \cup { [ZeroOpeningClosingPriceMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroOpeningClosingPriceMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroOpeningClosingPriceMessage EXCEPT !.marketCenter = one] : one \in Sample(1) }
        \cup { [ZeroOpeningClosingPriceMessage EXCEPT !.openCloseIndicator = one] : one \in Sample(1) }
        \cup { [ZeroOpeningClosingPriceMessage EXCEPT !.priceLong = one] : one \in Sample(8) }

(***************************************************************************)
(* Fractional End Of Day Summary Message: 65 bytes                         *)
(***************************************************************************)

FractionalEndOfDaySummaryMessage ==
    [ timestamp                   : Sample(8),
      symbol                      : Sample(8),
      dataSource                  : Sample(1),
      openingPrice                : Sample(8),
      closingPrice                : Sample(8),
      highPrice                   : Sample(8),
      lowPrice                    : Sample(8),
      nationalCumulativeVolume    : Sample(8),
      firstRegularHoursTradePrice : Sample(8) ]

EncodeFractionalEndOfDaySummaryMessage(message) ==
    message.timestamp
        \o message.symbol
        \o message.dataSource
        \o message.openingPrice
        \o message.closingPrice
        \o message.highPrice
        \o message.lowPrice
        \o message.nationalCumulativeVolume
        \o message.firstRegularHoursTradePrice

DecodeFractionalEndOfDaySummaryMessage(bytes) ==
    LET timestamp == ReadBytes(bytes, 8) IN IF ~timestamp.ok THEN Fail ELSE
    LET symbol == ReadBytes(timestamp.rest, 8) IN IF ~symbol.ok THEN Fail ELSE
    LET dataSource == ReadBytes(symbol.rest, 1) IN IF ~dataSource.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(dataSource.rest, 8) IN IF ~openingPrice.ok THEN Fail ELSE
    LET closingPrice == ReadBytes(openingPrice.rest, 8) IN IF ~closingPrice.ok THEN Fail ELSE
    LET highPrice == ReadBytes(closingPrice.rest, 8) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 8) IN IF ~lowPrice.ok THEN Fail ELSE
    LET nationalCumulativeVolume == ReadBytes(lowPrice.rest, 8) IN IF ~nationalCumulativeVolume.ok THEN Fail ELSE
    LET firstRegularHoursTradePrice == ReadBytes(nationalCumulativeVolume.rest, 8) IN IF ~firstRegularHoursTradePrice.ok THEN Fail ELSE
    Ok([ timestamp                   |-> timestamp.value,
         symbol                      |-> symbol.value,
         dataSource                  |-> dataSource.value,
         openingPrice                |-> openingPrice.value,
         closingPrice                |-> closingPrice.value,
         highPrice                   |-> highPrice.value,
         lowPrice                    |-> lowPrice.value,
         nationalCumulativeVolume    |-> nationalCumulativeVolume.value,
         firstRegularHoursTradePrice |-> firstRegularHoursTradePrice.value ], firstRegularHoursTradePrice.rest)

ZeroFractionalEndOfDaySummaryMessage ==
    [ timestamp                   |-> [i \in 1 .. 8 |-> 0],
      symbol                      |-> [i \in 1 .. 8 |-> 0],
      dataSource                  |-> [i \in 1 .. 1 |-> 0],
      openingPrice                |-> [i \in 1 .. 8 |-> 0],
      closingPrice                |-> [i \in 1 .. 8 |-> 0],
      highPrice                   |-> [i \in 1 .. 8 |-> 0],
      lowPrice                    |-> [i \in 1 .. 8 |-> 0],
      nationalCumulativeVolume    |-> [i \in 1 .. 8 |-> 0],
      firstRegularHoursTradePrice |-> [i \in 1 .. 8 |-> 0] ]

(* Fractional End Of Day Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedFractionalEndOfDaySummaryMessage ==
    { ZeroFractionalEndOfDaySummaryMessage }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.timestamp = one] : one \in Sample(8) }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.symbol = one] : one \in Sample(8) }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.dataSource = one] : one \in Sample(1) }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.openingPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.closingPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.highPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.lowPrice = one] : one \in Sample(8) }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.nationalCumulativeVolume = one] : one \in Sample(8) }
        \cup { [ZeroFractionalEndOfDaySummaryMessage EXCEPT !.firstRegularHoursTradePrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Payload, selected by Message Type                                       *)
(***************************************************************************)

CboeOneLoginMessageCode == 160  \* 0xa0
LoginResponseMessageCode == 2  \* 0x02
ReplayCompleteMessageCode == 161  \* 0xa1
ClearQuoteMessageCode == 162  \* 0xa2
FractionalSymbolSummaryMessageCode == 231  \* 0xe7
BestQuoteUpdateMessageCode == 165  \* 0xa5
CboeMarketStatusMessageCode == 166  \* 0xa6
AdapMessageCode == 167  \* 0xa7
RpiMessageCode == 168  \* 0xa8
FractionalTradeMessageCode == 232  \* 0xe8
FractionalTradeBreakMessageCode == 233  \* 0xe9
TradingStatusMessageCode == 171  \* 0xab
OpeningClosingPriceMessageCode == 176  \* 0xb0
FractionalEndOfDaySummaryMessageCode == 234  \* 0xea

Payload ==
    [ tag : {CboeOneLoginMessageCode}, body : CboeOneLoginMessage ]
        \cup [ tag : {LoginResponseMessageCode}, body : LoginResponseMessage ]
        \cup [ tag : {ReplayCompleteMessageCode}, body : ReplayCompleteMessage ]
        \cup [ tag : {ClearQuoteMessageCode}, body : ClearQuoteMessage ]
        \cup [ tag : {FractionalSymbolSummaryMessageCode}, body : FractionalSymbolSummaryMessage ]
        \cup [ tag : {BestQuoteUpdateMessageCode}, body : BestQuoteUpdateMessage ]
        \cup [ tag : {CboeMarketStatusMessageCode}, body : CboeMarketStatusMessage ]
        \cup [ tag : {AdapMessageCode}, body : AdapMessage ]
        \cup [ tag : {RpiMessageCode}, body : RpiMessage ]
        \cup [ tag : {FractionalTradeMessageCode}, body : FractionalTradeMessage ]
        \cup [ tag : {FractionalTradeBreakMessageCode}, body : FractionalTradeBreakMessage ]
        \cup [ tag : {TradingStatusMessageCode}, body : TradingStatusMessage ]
        \cup [ tag : {OpeningClosingPriceMessageCode}, body : OpeningClosingPriceMessage ]
        \cup [ tag : {FractionalEndOfDaySummaryMessageCode}, body : FractionalEndOfDaySummaryMessage ]

EncodePayload(message) ==
    CASE message.tag = CboeOneLoginMessageCode -> EncodeCboeOneLoginMessage(message.body)
      [] message.tag = LoginResponseMessageCode -> EncodeLoginResponseMessage(message.body)
      [] message.tag = ReplayCompleteMessageCode -> EncodeReplayCompleteMessage(message.body)
      [] message.tag = ClearQuoteMessageCode -> EncodeClearQuoteMessage(message.body)
      [] message.tag = FractionalSymbolSummaryMessageCode -> EncodeFractionalSymbolSummaryMessage(message.body)
      [] message.tag = BestQuoteUpdateMessageCode -> EncodeBestQuoteUpdateMessage(message.body)
      [] message.tag = CboeMarketStatusMessageCode -> EncodeCboeMarketStatusMessage(message.body)
      [] message.tag = AdapMessageCode -> EncodeAdapMessage(message.body)
      [] message.tag = RpiMessageCode -> EncodeRpiMessage(message.body)
      [] message.tag = FractionalTradeMessageCode -> EncodeFractionalTradeMessage(message.body)
      [] message.tag = FractionalTradeBreakMessageCode -> EncodeFractionalTradeBreakMessage(message.body)
      [] message.tag = TradingStatusMessageCode -> EncodeTradingStatusMessage(message.body)
      [] message.tag = OpeningClosingPriceMessageCode -> EncodeOpeningClosingPriceMessage(message.body)
      [] message.tag = FractionalEndOfDaySummaryMessageCode -> EncodeFractionalEndOfDaySummaryMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = CboeOneLoginMessageCode -> DecodeCboeOneLoginMessage(bytes)
              [] tag = LoginResponseMessageCode -> DecodeLoginResponseMessage(bytes)
              [] tag = ReplayCompleteMessageCode -> DecodeReplayCompleteMessage(bytes)
              [] tag = ClearQuoteMessageCode -> DecodeClearQuoteMessage(bytes)
              [] tag = FractionalSymbolSummaryMessageCode -> DecodeFractionalSymbolSummaryMessage(bytes)
              [] tag = BestQuoteUpdateMessageCode -> DecodeBestQuoteUpdateMessage(bytes)
              [] tag = CboeMarketStatusMessageCode -> DecodeCboeMarketStatusMessage(bytes)
              [] tag = AdapMessageCode -> DecodeAdapMessage(bytes)
              [] tag = RpiMessageCode -> DecodeRpiMessage(bytes)
              [] tag = FractionalTradeMessageCode -> DecodeFractionalTradeMessage(bytes)
              [] tag = FractionalTradeBreakMessageCode -> DecodeFractionalTradeBreakMessage(bytes)
              [] tag = TradingStatusMessageCode -> DecodeTradingStatusMessage(bytes)
              [] tag = OpeningClosingPriceMessageCode -> DecodeOpeningClosingPriceMessage(bytes)
              [] tag = FractionalEndOfDaySummaryMessageCode -> DecodeFractionalEndOfDaySummaryMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> CboeOneLoginMessageCode, body |-> ZeroCboeOneLoginMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> CboeOneLoginMessageCode, body |-> one] : one \in CheckedCboeOneLoginMessage }
        \cup { [tag |-> LoginResponseMessageCode, body |-> one] : one \in CheckedLoginResponseMessage }
        \cup { [tag |-> ReplayCompleteMessageCode, body |-> one] : one \in CheckedReplayCompleteMessage }
        \cup { [tag |-> ClearQuoteMessageCode, body |-> one] : one \in CheckedClearQuoteMessage }
        \cup { [tag |-> FractionalSymbolSummaryMessageCode, body |-> one] : one \in CheckedFractionalSymbolSummaryMessage }
        \cup { [tag |-> BestQuoteUpdateMessageCode, body |-> one] : one \in CheckedBestQuoteUpdateMessage }
        \cup { [tag |-> CboeMarketStatusMessageCode, body |-> one] : one \in CheckedCboeMarketStatusMessage }
        \cup { [tag |-> AdapMessageCode, body |-> one] : one \in CheckedAdapMessage }
        \cup { [tag |-> RpiMessageCode, body |-> one] : one \in CheckedRpiMessage }
        \cup { [tag |-> FractionalTradeMessageCode, body |-> one] : one \in CheckedFractionalTradeMessage }
        \cup { [tag |-> FractionalTradeBreakMessageCode, body |-> one] : one \in CheckedFractionalTradeBreakMessage }
        \cup { [tag |-> TradingStatusMessageCode, body |-> one] : one \in CheckedTradingStatusMessage }
        \cup { [tag |-> OpeningClosingPriceMessageCode, body |-> one] : one \in CheckedOpeningClosingPriceMessage }
        \cup { [tag |-> FractionalEndOfDaySummaryMessageCode, body |-> one] : one \in CheckedFractionalEndOfDaySummaryMessage }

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
    IN  EncodeUIntBE(Len(body) + 1, 1) \o body

DecodeMessageBody(bytes) ==
    LET messageType == ReadUIntBE(bytes, 1) IN IF ~messageType.ok THEN Fail ELSE
    LET payload == DecodePayload(messageType.value, messageType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

DecodeMessage(bytes) ==
    LET length == ReadUIntBE(bytes, 1) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 1 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> CboeOneLoginMessageCode, body |-> ZeroCboeOneLoginMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> LoginResponseMessageCode, body |-> ZeroLoginResponseMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ReplayCompleteMessageCode, body |-> ZeroReplayCompleteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> ClearQuoteMessageCode, body |-> ZeroClearQuoteMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FractionalSymbolSummaryMessageCode, body |-> ZeroFractionalSymbolSummaryMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> BestQuoteUpdateMessageCode, body |-> ZeroBestQuoteUpdateMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> CboeMarketStatusMessageCode, body |-> ZeroCboeMarketStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> AdapMessageCode, body |-> ZeroAdapMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RpiMessageCode, body |-> ZeroRpiMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FractionalTradeMessageCode, body |-> ZeroFractionalTradeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FractionalTradeBreakMessageCode, body |-> ZeroFractionalTradeBreakMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingStatusMessageCode, body |-> ZeroTradingStatusMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpeningClosingPriceMessageCode, body |-> ZeroOpeningClosingPriceMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> FractionalEndOfDaySummaryMessageCode, body |-> ZeroFractionalEndOfDaySummaryMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ length   : Sample(2),
      unit     : Sample(1),
      sequence : Sample(4),
      message  : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.length
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.unit
        \o message.sequence
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET length == ReadBytes(bytes, 2) IN IF ~length.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(length.rest, 1) IN IF ~messageCount.ok THEN Fail ELSE
    LET unit == ReadBytes(messageCount.rest, 1) IN IF ~unit.ok THEN Fail ELSE
    LET sequence == ReadBytes(unit.rest, 4) IN IF ~sequence.ok THEN Fail ELSE
    LET message == ReadMessageList(sequence.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ length   |-> length.value,
         unit     |-> unit.value,
         sequence |-> sequence.value,
         message  |-> message.value ], message.rest)

ZeroPacket ==
    [ length   |-> [i \in 1 .. 2 |-> 0],
      unit     |-> [i \in 1 .. 1 |-> 0],
      sequence |-> [i \in 1 .. 4 |-> 0],
      message  |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.length = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.unit = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.sequence = one] : one \in Sample(4) }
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

(* Every Cboe One Login Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCboeOneLoginMessage ==
    \A message \in CheckedCboeOneLoginMessage :
        LET read == DecodeCboeOneLoginMessage(EncodeCboeOneLoginMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Login Response Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoginResponseMessage ==
    \A message \in CheckedLoginResponseMessage :
        LET read == DecodeLoginResponseMessage(EncodeLoginResponseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Replay Complete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripReplayCompleteMessage ==
    \A message \in CheckedReplayCompleteMessage :
        LET read == DecodeReplayCompleteMessage(EncodeReplayCompleteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Clear Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClearQuoteMessage ==
    \A message \in CheckedClearQuoteMessage :
        LET read == DecodeClearQuoteMessage(EncodeClearQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional Symbol Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalSymbolSummaryMessage ==
    \A message \in CheckedFractionalSymbolSummaryMessage :
        LET read == DecodeFractionalSymbolSummaryMessage(EncodeFractionalSymbolSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Best Quote Update Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBestQuoteUpdateMessage ==
    \A message \in CheckedBestQuoteUpdateMessage :
        LET read == DecodeBestQuoteUpdateMessage(EncodeBestQuoteUpdateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cboe Market Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCboeMarketStatusMessage ==
    \A message \in CheckedCboeMarketStatusMessage :
        LET read == DecodeCboeMarketStatusMessage(EncodeCboeMarketStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Update Adap Block decodes back to what was encoded, and leaves nothing over *)
RoundTripShortUpdateAdapBlock ==
    \A message \in CheckedShortUpdateAdapBlock :
        LET read == DecodeShortUpdateAdapBlock(EncodeShortUpdateAdapBlock(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Update Adap Block decodes back to what was encoded, and leaves nothing over *)
RoundTripLongUpdateAdapBlock ==
    \A message \in CheckedLongUpdateAdapBlock :
        LET read == DecodeLongUpdateAdapBlock(EncodeLongUpdateAdapBlock(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Adap Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAdapMessage ==
    \A message \in CheckedAdapMessage :
        LET read == DecodeAdapMessage(EncodeAdapMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Rpi Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRpiMessage ==
    \A message \in CheckedRpiMessage :
        LET read == DecodeRpiMessage(EncodeRpiMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalTradeMessage ==
    \A message \in CheckedFractionalTradeMessage :
        LET read == DecodeFractionalTradeMessage(EncodeFractionalTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional Trade Break Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalTradeBreakMessage ==
    \A message \in CheckedFractionalTradeBreakMessage :
        LET read == DecodeFractionalTradeBreakMessage(EncodeFractionalTradeBreakMessage(message))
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

(* Every Opening Closing Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpeningClosingPriceMessage ==
    \A message \in CheckedOpeningClosingPriceMessage :
        LET read == DecodeOpeningClosingPriceMessage(EncodeOpeningClosingPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fractional End Of Day Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFractionalEndOfDaySummaryMessage ==
    \A message \in CheckedFractionalEndOfDaySummaryMessage :
        LET read == DecodeFractionalEndOfDaySummaryMessage(EncodeFractionalEndOfDaySummaryMessage(message))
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

(* A Adap Update is selected by the Adap Block Size it is written under *)
SelectsAdapUpdate ==
    \A message \in CheckedAdapUpdate :
        LET sent == EncodeAdapUpdate(message)
            read == DecodeAdapUpdate(message.tag, CountAdapUpdate(message, 0), sent)
        IN  read.ok /\ read.value.tag = message.tag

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
        IN  DecodeUIntBE(SubSeq(bytes, 1, 1)) = Len(bytes) - 0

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

(* Cboe One Login Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCboeOneLoginMessage ==
    << [ value |-> [ sessionSubId |-> Placed(1, 4),
                     username     |-> Placed(5, 4),
                     filler       |-> Placed(9, 2),
                     password     |-> Placed(11, 10),
                     nextSequence |-> Placed(21, 4) ],
         sent  |-> Placed(1, 24) ] >>

(* Cboe One Login Message writes every byte where the model places it, and reads it from there *)
LayoutCboeOneLoginMessage ==
    \A at \in DOMAIN LaidCboeOneLoginMessage :
        LET laid == LaidCboeOneLoginMessage[at]
            read == DecodeCboeOneLoginMessage(laid.sent)
        IN  /\ EncodeCboeOneLoginMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Login Response Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoginResponseMessage ==
    << [ value |-> [ status |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Login Response Message writes every byte where the model places it, and reads it from there *)
LayoutLoginResponseMessage ==
    \A at \in DOMAIN LaidLoginResponseMessage :
        LET laid == LaidLoginResponseMessage[at]
            read == DecodeLoginResponseMessage(laid.sent)
        IN  /\ EncodeLoginResponseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Replay Complete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidReplayCompleteMessage ==
    << [ value |-> [ sequence |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Replay Complete Message writes every byte where the model places it, and reads it from there *)
LayoutReplayCompleteMessage ==
    \A at \in DOMAIN LaidReplayCompleteMessage :
        LET laid == LaidReplayCompleteMessage[at]
            read == DecodeReplayCompleteMessage(laid.sent)
        IN  /\ EncodeReplayCompleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Clear Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClearQuoteMessage ==
    << [ value |-> [ lastUpdateTimestamp |-> Placed(1, 8),
                     symbol              |-> Placed(9, 8),
                     marketCenter        |-> Placed(17, 1) ],
         sent  |-> Placed(1, 17) ] >>

(* Clear Quote Message writes every byte where the model places it, and reads it from there *)
LayoutClearQuoteMessage ==
    \A at \in DOMAIN LaidClearQuoteMessage :
        LET laid == LaidClearQuoteMessage[at]
            read == DecodeClearQuoteMessage(laid.sent)
        IN  /\ EncodeClearQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional Symbol Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalSymbolSummaryMessage ==
    << [ value |-> [ lastUpdateTimestamp          |-> Placed(1, 8),
                     symbol                       |-> Placed(9, 8),
                     cboeCumulativeExecutedVolume |-> Placed(17, 8),
                     consolidatedBestBidPrice     |-> Placed(25, 8),
                     consolidatedBestBidQuantity  |-> Placed(33, 8),
                     consolidatedBestAskPrice     |-> Placed(41, 8),
                     consolidatedBestAskQuantity  |-> Placed(49, 8),
                     nationalCumulativeVolume     |-> Placed(57, 8),
                     fractionalSymbolSummaryFlags |-> Placed(65, 1) ],
         sent  |-> Placed(1, 65) ] >>

(* Fractional Symbol Summary Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalSymbolSummaryMessage ==
    \A at \in DOMAIN LaidFractionalSymbolSummaryMessage :
        LET laid == LaidFractionalSymbolSummaryMessage[at]
            read == DecodeFractionalSymbolSummaryMessage(laid.sent)
        IN  /\ EncodeFractionalSymbolSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Best Quote Update Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBestQuoteUpdateMessage ==
    << [ value |-> [ lastUpdateTimestamp        |-> Placed(1, 8),
                     symbol                     |-> Placed(9, 8),
                     sideIndicator              |-> Placed(17, 1),
                     consolidatedBestQuotePrice |-> Placed(18, 8),
                     consolidatedQuoteQuantity  |-> Placed(26, 8) ],
         sent  |-> Placed(1, 33) ] >>

(* Best Quote Update Message writes every byte where the model places it, and reads it from there *)
LayoutBestQuoteUpdateMessage ==
    \A at \in DOMAIN LaidBestQuoteUpdateMessage :
        LET laid == LaidBestQuoteUpdateMessage[at]
            read == DecodeBestQuoteUpdateMessage(laid.sent)
        IN  /\ EncodeBestQuoteUpdateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cboe Market Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCboeMarketStatusMessage ==
    << [ value |-> [ timestamp        |-> Placed(1, 8),
                     marketCenter     |-> Placed(9, 1),
                     marketStatus     |-> Placed(10, 1),
                     sessionIndicator |-> Placed(11, 1) ],
         sent  |-> Placed(1, 11) ] >>

(* Cboe Market Status Message writes every byte where the model places it, and reads it from there *)
LayoutCboeMarketStatusMessage ==
    \A at \in DOMAIN LaidCboeMarketStatusMessage :
        LET laid == LaidCboeMarketStatusMessage[at]
            read == DecodeCboeMarketStatusMessage(laid.sent)
        IN  /\ EncodeCboeMarketStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Update Adap Block laid out: what each field holds, and the bytes the model sends it as *)
LaidShortUpdateAdapBlock ==
    << [ value |-> [ marketCenter  |-> Placed(1, 1),
                     side          |-> Placed(2, 1),
                     priceShort    |-> Placed(3, 4),
                     quantityShort |-> Placed(7, 4) ],
         sent  |-> Placed(1, 10) ] >>

(* Short Update Adap Block writes every byte where the model places it, and reads it from there *)
LayoutShortUpdateAdapBlock ==
    \A at \in DOMAIN LaidShortUpdateAdapBlock :
        LET laid == LaidShortUpdateAdapBlock[at]
            read == DecodeShortUpdateAdapBlock(laid.sent)
        IN  /\ EncodeShortUpdateAdapBlock(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Update Adap Block laid out: what each field holds, and the bytes the model sends it as *)
LaidLongUpdateAdapBlock ==
    << [ value |-> [ marketCenter |-> Placed(1, 1),
                     side         |-> Placed(2, 1),
                     priceLong    |-> Placed(3, 8),
                     quantityLong |-> Placed(11, 8) ],
         sent  |-> Placed(1, 18) ] >>

(* Long Update Adap Block writes every byte where the model places it, and reads it from there *)
LayoutLongUpdateAdapBlock ==
    \A at \in DOMAIN LaidLongUpdateAdapBlock :
        LET laid == LaidLongUpdateAdapBlock[at]
            read == DecodeLongUpdateAdapBlock(laid.sent)
        IN  /\ EncodeLongUpdateAdapBlock(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Adap Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAdapMessage ==
    LET first ==
            [ lastUpdateTimestamp |-> Placed(1, 8),
              symbol              |-> Placed(9, 8),
              adapFlags           |-> Placed(17, 1),
              reserved1           |-> Placed(18, 1),
              adapBlocks          |-> 2,
              adapBlock           |-> [tag |-> ShortUpdateAdapBlockCode, body |-> <<LaidShortUpdateAdapBlock[1].value, LaidShortUpdateAdapBlock[1].value>>] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 18) \o <<2, 10>> \o LaidShortUpdateAdapBlock[1].sent \o LaidShortUpdateAdapBlock[1].sent ],
       [ value |-> [first EXCEPT !.adapBlock = [tag |-> LongUpdateAdapBlockCode, body |-> <<LaidLongUpdateAdapBlock[1].value, LaidLongUpdateAdapBlock[1].value>>]],
         sent  |-> Placed(1, 18) \o <<2, 18>> \o LaidLongUpdateAdapBlock[1].sent \o LaidLongUpdateAdapBlock[1].sent ] >>

(* Adap Message writes every byte where the model places it, and reads it from there *)
LayoutAdapMessage ==
    \A at \in DOMAIN LaidAdapMessage :
        LET laid == LaidAdapMessage[at]
            read == DecodeAdapMessage(laid.sent)
        IN  /\ EncodeAdapMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Rpi Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRpiMessage ==
    << [ value |-> [ timestamp              |-> Placed(1, 8),
                     symbol                 |-> Placed(9, 8),
                     marketCenter           |-> Placed(17, 1),
                     retailPriceImprovement |-> Placed(18, 1) ],
         sent  |-> Placed(1, 18) ] >>

(* Rpi Message writes every byte where the model places it, and reads it from there *)
LayoutRpiMessage ==
    \A at \in DOMAIN LaidRpiMessage :
        LET laid == LaidRpiMessage[at]
            read == DecodeRpiMessage(laid.sent)
        IN  /\ EncodeRpiMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalTradeMessage ==
    << [ value |-> [ transactionTime              |-> Placed(1, 8),
                     symbol                       |-> Placed(9, 8),
                     marketCenter                 |-> Placed(17, 1),
                     marketCenterExecutionId      |-> Placed(18, 8),
                     lastPrice                    |-> Placed(26, 8),
                     lastQuantity                 |-> Placed(34, 8),
                     cboeCumulativeExecutedVolume |-> Placed(42, 8),
                     nationalCumulativeVolume     |-> Placed(50, 8),
                     fractionalTradeFlags         |-> Placed(58, 1) ],
         sent  |-> Placed(1, 58) ] >>

(* Fractional Trade Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalTradeMessage ==
    \A at \in DOMAIN LaidFractionalTradeMessage :
        LET laid == LaidFractionalTradeMessage[at]
            read == DecodeFractionalTradeMessage(laid.sent)
        IN  /\ EncodeFractionalTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional Trade Break Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalTradeBreakMessage ==
    << [ value |-> [ transactionTime              |-> Placed(1, 8),
                     symbol                       |-> Placed(9, 8),
                     marketCenter                 |-> Placed(17, 1),
                     marketCenterExecutionId      |-> Placed(18, 8),
                     cboeCumulativeExecutedVolume |-> Placed(26, 8),
                     nationalCumulativeVolume     |-> Placed(34, 8),
                     fractionalTradeBreakFlags    |-> Placed(42, 1) ],
         sent  |-> Placed(1, 42) ] >>

(* Fractional Trade Break Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalTradeBreakMessage ==
    \A at \in DOMAIN LaidFractionalTradeBreakMessage :
        LET laid == LaidFractionalTradeBreakMessage[at]
            read == DecodeFractionalTradeBreakMessage(laid.sent)
        IN  /\ EncodeFractionalTradeBreakMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingStatusMessage ==
    << [ value |-> [ timestamp     |-> Placed(1, 8),
                     symbol        |-> Placed(9, 8),
                     marketCenter  |-> Placed(17, 1),
                     tradingStatus |-> Placed(18, 1),
                     regShoAction  |-> Placed(19, 1) ],
         sent  |-> Placed(1, 19) ] >>

(* Trading Status Message writes every byte where the model places it, and reads it from there *)
LayoutTradingStatusMessage ==
    \A at \in DOMAIN LaidTradingStatusMessage :
        LET laid == LaidTradingStatusMessage[at]
            read == DecodeTradingStatusMessage(laid.sent)
        IN  /\ EncodeTradingStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Opening Closing Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpeningClosingPriceMessage ==
    << [ value |-> [ timestamp          |-> Placed(1, 8),
                     symbol             |-> Placed(9, 8),
                     marketCenter       |-> Placed(17, 1),
                     openCloseIndicator |-> Placed(18, 1),
                     priceLong          |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Opening Closing Price Message writes every byte where the model places it, and reads it from there *)
LayoutOpeningClosingPriceMessage ==
    \A at \in DOMAIN LaidOpeningClosingPriceMessage :
        LET laid == LaidOpeningClosingPriceMessage[at]
            read == DecodeOpeningClosingPriceMessage(laid.sent)
        IN  /\ EncodeOpeningClosingPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fractional End Of Day Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFractionalEndOfDaySummaryMessage ==
    << [ value |-> [ timestamp                   |-> Placed(1, 8),
                     symbol                      |-> Placed(9, 8),
                     dataSource                  |-> Placed(17, 1),
                     openingPrice                |-> Placed(18, 8),
                     closingPrice                |-> Placed(26, 8),
                     highPrice                   |-> Placed(34, 8),
                     lowPrice                    |-> Placed(42, 8),
                     nationalCumulativeVolume    |-> Placed(50, 8),
                     firstRegularHoursTradePrice |-> Placed(58, 8) ],
         sent  |-> Placed(1, 65) ] >>

(* Fractional End Of Day Summary Message writes every byte where the model places it, and reads it from there *)
LayoutFractionalEndOfDaySummaryMessage ==
    \A at \in DOMAIN LaidFractionalEndOfDaySummaryMessage :
        LET laid == LaidFractionalEndOfDaySummaryMessage[at]
            read == DecodeFractionalEndOfDaySummaryMessage(laid.sent)
        IN  /\ EncodeFractionalEndOfDaySummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    << [ value |-> [ payload |-> [tag |-> CboeOneLoginMessageCode, body |-> LaidCboeOneLoginMessage[1].value] ],
         sent  |-> <<26, 160>> \o LaidCboeOneLoginMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoginResponseMessageCode, body |-> LaidLoginResponseMessage[1].value] ],
         sent  |-> <<3, 2>> \o LaidLoginResponseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ReplayCompleteMessageCode, body |-> LaidReplayCompleteMessage[1].value] ],
         sent  |-> <<6, 161>> \o LaidReplayCompleteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ClearQuoteMessageCode, body |-> LaidClearQuoteMessage[1].value] ],
         sent  |-> <<19, 162>> \o LaidClearQuoteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FractionalSymbolSummaryMessageCode, body |-> LaidFractionalSymbolSummaryMessage[1].value] ],
         sent  |-> <<67, 231>> \o LaidFractionalSymbolSummaryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BestQuoteUpdateMessageCode, body |-> LaidBestQuoteUpdateMessage[1].value] ],
         sent  |-> <<35, 165>> \o LaidBestQuoteUpdateMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CboeMarketStatusMessageCode, body |-> LaidCboeMarketStatusMessage[1].value] ],
         sent  |-> <<13, 166>> \o LaidCboeMarketStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> AdapMessageCode, body |-> LaidAdapMessage[1].value] ],
         sent  |-> <<42, 167>> \o LaidAdapMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> RpiMessageCode, body |-> LaidRpiMessage[1].value] ],
         sent  |-> <<20, 168>> \o LaidRpiMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FractionalTradeMessageCode, body |-> LaidFractionalTradeMessage[1].value] ],
         sent  |-> <<60, 232>> \o LaidFractionalTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FractionalTradeBreakMessageCode, body |-> LaidFractionalTradeBreakMessage[1].value] ],
         sent  |-> <<44, 233>> \o LaidFractionalTradeBreakMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingStatusMessageCode, body |-> LaidTradingStatusMessage[1].value] ],
         sent  |-> <<21, 171>> \o LaidTradingStatusMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OpeningClosingPriceMessageCode, body |-> LaidOpeningClosingPriceMessage[1].value] ],
         sent  |-> <<28, 176>> \o LaidOpeningClosingPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FractionalEndOfDaySummaryMessageCode, body |-> LaidFractionalEndOfDaySummaryMessage[1].value] ],
         sent  |-> <<67, 234>> \o LaidFractionalEndOfDaySummaryMessage[1].sent ] >>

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
    << [ value |-> [ length   |-> Placed(1, 2),
                     unit     |-> Placed(4, 1),
                     sequence |-> Placed(5, 4),
                     message  |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o Placed(4, 5) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

---------------- MODULE Nextrade_StockCommon_NxtAscii_v2_12 ----------------
(***************************************************************************)
(* Nextrade Nextrade Stock Market Data Common v2.12                        *)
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
(* Note: Packet fills its datagram with as many messages as the bytes      *)
(* hold, so it is read as a run of them.                                   *)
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

(* The integer a text protocol writes as the characters of itself: a count of one is *)
(* the character "1", which is the byte 49. Read by its digits, and written back *)
(* zero filled to the width the field states, which is how such a field is filled. *)
Digit == 48 .. 57

RECURSIVE DecodeDigits(_)
DecodeDigits(bytes) ==
    IF bytes = << >>
    THEN 0
    ELSE DecodeDigits(SubSeq(bytes, 1, Len(bytes) - 1)) * 10 + (bytes[Len(bytes)] - 48)

RECURSIVE EncodeDigits(_, _)
EncodeDigits(value, width) ==
    IF width = 0
    THEN << >>
    ELSE EncodeDigits(value \div 10, width - 1) \o <<48 + (value % 10)>>

(* A field written as digits that holds anything else is no number, so it is not read: *)
(* the value would not be what the bytes say, and would not write back as them. *)
ReadDigits(bytes, width) ==
    IF Len(bytes) < width \/ \E i \in 1 .. width : bytes[i] \notin Digit
    THEN Fail
    ELSE Ok(DecodeDigits(SubSeq(bytes, 1, width)), SubSeq(bytes, width + 1, Len(bytes)))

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
(* Polling Data Message: 5 bytes                                           *)
(***************************************************************************)

PollingDataMessage ==
    [ currentTime1MinuteInterval : Sample(4),
      endKeyword                 : Sample(1) ]

EncodePollingDataMessage(message) ==
    message.currentTime1MinuteInterval
        \o message.endKeyword

DecodePollingDataMessage(bytes) ==
    LET currentTime1MinuteInterval == ReadBytes(bytes, 4) IN IF ~currentTime1MinuteInterval.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(currentTime1MinuteInterval.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ currentTime1MinuteInterval |-> currentTime1MinuteInterval.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroPollingDataMessage ==
    [ currentTime1MinuteInterval |-> [i \in 1 .. 4 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Polling Data Message at zero, then each field in turn at the values it is checked at *)
CheckedPollingDataMessage ==
    { ZeroPollingDataMessage }
        \cup { [ZeroPollingDataMessage EXCEPT !.currentTime1MinuteInterval = one] : one \in Sample(4) }
        \cup { [ZeroPollingDataMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Securities Quote 10 Level Message: 585 bytes                            *)
(***************************************************************************)

SecuritiesQuote10LevelMessage ==
    [ messageSequenceNumber                          : Sample(8),
      boardId                                        : Sample(2),
      sessionId                                      : Sample(2),
      isinCode                                       : Sample(12),
      aDesignatedNumberForAnIssueFromKrx             : Sample(6),
      processingTimeOfTradingSystem                  : Sample(12),
      askLevel1Price                                 : Sample(11),
      bidLevel1Price                                 : Sample(11),
      askLevel1Volume                                : Sample(12),
      bidLevel1Volume                                : Sample(12),
      askLevel2Price                                 : Sample(11),
      bidLevel2Price                                 : Sample(11),
      askLevel2Volume                                : Sample(12),
      bidLevel2Volume                                : Sample(12),
      askLevel3Price                                 : Sample(11),
      bidLevel3Price                                 : Sample(11),
      askLevel3Volume                                : Sample(12),
      bidLevel3Volume                                : Sample(12),
      askLevel4Price                                 : Sample(11),
      bidLevel4Price                                 : Sample(11),
      askLevel4Volume                                : Sample(12),
      bidLevel4Volume                                : Sample(12),
      askLevel5Price                                 : Sample(11),
      bidLevel5Price                                 : Sample(11),
      askLevel5Volume                                : Sample(12),
      bidLevel5Volume                                : Sample(12),
      askLevel6Price                                 : Sample(11),
      bidLevel6Price                                 : Sample(11),
      askLevel6Volume                                : Sample(12),
      bidLevel6Volume                                : Sample(12),
      askLevel7Price                                 : Sample(11),
      bidLevel7Price                                 : Sample(11),
      askLevel7Volume                                : Sample(12),
      bidLevel7Volume                                : Sample(12),
      askLevel8Price                                 : Sample(11),
      bidLevel8Price                                 : Sample(11),
      askLevel8Volume                                : Sample(12),
      bidLevel8Volume                                : Sample(12),
      askLevel9Price                                 : Sample(11),
      bidLevel9Price                                 : Sample(11),
      askLevel9Volume                                : Sample(12),
      bidLevel9Volume                                : Sample(12),
      askLevel10Price                                : Sample(11),
      bidLevel10Price                                : Sample(11),
      askLevel10Volume                               : Sample(12),
      bidLevel10Volume                               : Sample(12),
      totalAskVolume                                 : Sample(12),
      totalBidVolume                                 : Sample(12),
      estimatedTradingPrice                          : Sample(11),
      estimatedTradingVolume                         : Sample(12),
      midPrice                                       : Sample(11),
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice : Sample(12),
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice : Sample(12),
      endKeyword                                     : Sample(1) ]

EncodeSecuritiesQuote10LevelMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.processingTimeOfTradingSystem
        \o message.askLevel1Price
        \o message.bidLevel1Price
        \o message.askLevel1Volume
        \o message.bidLevel1Volume
        \o message.askLevel2Price
        \o message.bidLevel2Price
        \o message.askLevel2Volume
        \o message.bidLevel2Volume
        \o message.askLevel3Price
        \o message.bidLevel3Price
        \o message.askLevel3Volume
        \o message.bidLevel3Volume
        \o message.askLevel4Price
        \o message.bidLevel4Price
        \o message.askLevel4Volume
        \o message.bidLevel4Volume
        \o message.askLevel5Price
        \o message.bidLevel5Price
        \o message.askLevel5Volume
        \o message.bidLevel5Volume
        \o message.askLevel6Price
        \o message.bidLevel6Price
        \o message.askLevel6Volume
        \o message.bidLevel6Volume
        \o message.askLevel7Price
        \o message.bidLevel7Price
        \o message.askLevel7Volume
        \o message.bidLevel7Volume
        \o message.askLevel8Price
        \o message.bidLevel8Price
        \o message.askLevel8Volume
        \o message.bidLevel8Volume
        \o message.askLevel9Price
        \o message.bidLevel9Price
        \o message.askLevel9Volume
        \o message.bidLevel9Volume
        \o message.askLevel10Price
        \o message.bidLevel10Price
        \o message.askLevel10Volume
        \o message.bidLevel10Volume
        \o message.totalAskVolume
        \o message.totalBidVolume
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.midPrice
        \o message.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice
        \o message.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice
        \o message.endKeyword

DecodeSecuritiesQuote10LevelMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET askLevel1Price == ReadBytes(processingTimeOfTradingSystem.rest, 11) IN IF ~askLevel1Price.ok THEN Fail ELSE
    LET bidLevel1Price == ReadBytes(askLevel1Price.rest, 11) IN IF ~bidLevel1Price.ok THEN Fail ELSE
    LET askLevel1Volume == ReadBytes(bidLevel1Price.rest, 12) IN IF ~askLevel1Volume.ok THEN Fail ELSE
    LET bidLevel1Volume == ReadBytes(askLevel1Volume.rest, 12) IN IF ~bidLevel1Volume.ok THEN Fail ELSE
    LET askLevel2Price == ReadBytes(bidLevel1Volume.rest, 11) IN IF ~askLevel2Price.ok THEN Fail ELSE
    LET bidLevel2Price == ReadBytes(askLevel2Price.rest, 11) IN IF ~bidLevel2Price.ok THEN Fail ELSE
    LET askLevel2Volume == ReadBytes(bidLevel2Price.rest, 12) IN IF ~askLevel2Volume.ok THEN Fail ELSE
    LET bidLevel2Volume == ReadBytes(askLevel2Volume.rest, 12) IN IF ~bidLevel2Volume.ok THEN Fail ELSE
    LET askLevel3Price == ReadBytes(bidLevel2Volume.rest, 11) IN IF ~askLevel3Price.ok THEN Fail ELSE
    LET bidLevel3Price == ReadBytes(askLevel3Price.rest, 11) IN IF ~bidLevel3Price.ok THEN Fail ELSE
    LET askLevel3Volume == ReadBytes(bidLevel3Price.rest, 12) IN IF ~askLevel3Volume.ok THEN Fail ELSE
    LET bidLevel3Volume == ReadBytes(askLevel3Volume.rest, 12) IN IF ~bidLevel3Volume.ok THEN Fail ELSE
    LET askLevel4Price == ReadBytes(bidLevel3Volume.rest, 11) IN IF ~askLevel4Price.ok THEN Fail ELSE
    LET bidLevel4Price == ReadBytes(askLevel4Price.rest, 11) IN IF ~bidLevel4Price.ok THEN Fail ELSE
    LET askLevel4Volume == ReadBytes(bidLevel4Price.rest, 12) IN IF ~askLevel4Volume.ok THEN Fail ELSE
    LET bidLevel4Volume == ReadBytes(askLevel4Volume.rest, 12) IN IF ~bidLevel4Volume.ok THEN Fail ELSE
    LET askLevel5Price == ReadBytes(bidLevel4Volume.rest, 11) IN IF ~askLevel5Price.ok THEN Fail ELSE
    LET bidLevel5Price == ReadBytes(askLevel5Price.rest, 11) IN IF ~bidLevel5Price.ok THEN Fail ELSE
    LET askLevel5Volume == ReadBytes(bidLevel5Price.rest, 12) IN IF ~askLevel5Volume.ok THEN Fail ELSE
    LET bidLevel5Volume == ReadBytes(askLevel5Volume.rest, 12) IN IF ~bidLevel5Volume.ok THEN Fail ELSE
    LET askLevel6Price == ReadBytes(bidLevel5Volume.rest, 11) IN IF ~askLevel6Price.ok THEN Fail ELSE
    LET bidLevel6Price == ReadBytes(askLevel6Price.rest, 11) IN IF ~bidLevel6Price.ok THEN Fail ELSE
    LET askLevel6Volume == ReadBytes(bidLevel6Price.rest, 12) IN IF ~askLevel6Volume.ok THEN Fail ELSE
    LET bidLevel6Volume == ReadBytes(askLevel6Volume.rest, 12) IN IF ~bidLevel6Volume.ok THEN Fail ELSE
    LET askLevel7Price == ReadBytes(bidLevel6Volume.rest, 11) IN IF ~askLevel7Price.ok THEN Fail ELSE
    LET bidLevel7Price == ReadBytes(askLevel7Price.rest, 11) IN IF ~bidLevel7Price.ok THEN Fail ELSE
    LET askLevel7Volume == ReadBytes(bidLevel7Price.rest, 12) IN IF ~askLevel7Volume.ok THEN Fail ELSE
    LET bidLevel7Volume == ReadBytes(askLevel7Volume.rest, 12) IN IF ~bidLevel7Volume.ok THEN Fail ELSE
    LET askLevel8Price == ReadBytes(bidLevel7Volume.rest, 11) IN IF ~askLevel8Price.ok THEN Fail ELSE
    LET bidLevel8Price == ReadBytes(askLevel8Price.rest, 11) IN IF ~bidLevel8Price.ok THEN Fail ELSE
    LET askLevel8Volume == ReadBytes(bidLevel8Price.rest, 12) IN IF ~askLevel8Volume.ok THEN Fail ELSE
    LET bidLevel8Volume == ReadBytes(askLevel8Volume.rest, 12) IN IF ~bidLevel8Volume.ok THEN Fail ELSE
    LET askLevel9Price == ReadBytes(bidLevel8Volume.rest, 11) IN IF ~askLevel9Price.ok THEN Fail ELSE
    LET bidLevel9Price == ReadBytes(askLevel9Price.rest, 11) IN IF ~bidLevel9Price.ok THEN Fail ELSE
    LET askLevel9Volume == ReadBytes(bidLevel9Price.rest, 12) IN IF ~askLevel9Volume.ok THEN Fail ELSE
    LET bidLevel9Volume == ReadBytes(askLevel9Volume.rest, 12) IN IF ~bidLevel9Volume.ok THEN Fail ELSE
    LET askLevel10Price == ReadBytes(bidLevel9Volume.rest, 11) IN IF ~askLevel10Price.ok THEN Fail ELSE
    LET bidLevel10Price == ReadBytes(askLevel10Price.rest, 11) IN IF ~bidLevel10Price.ok THEN Fail ELSE
    LET askLevel10Volume == ReadBytes(bidLevel10Price.rest, 12) IN IF ~askLevel10Volume.ok THEN Fail ELSE
    LET bidLevel10Volume == ReadBytes(askLevel10Volume.rest, 12) IN IF ~bidLevel10Volume.ok THEN Fail ELSE
    LET totalAskVolume == ReadBytes(bidLevel10Volume.rest, 12) IN IF ~totalAskVolume.ok THEN Fail ELSE
    LET totalBidVolume == ReadBytes(totalAskVolume.rest, 12) IN IF ~totalBidVolume.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(totalBidVolume.rest, 11) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
    LET estimatedTradingVolume == ReadBytes(estimatedTradingPrice.rest, 12) IN IF ~estimatedTradingVolume.ok THEN Fail ELSE
    LET midPrice == ReadBytes(estimatedTradingVolume.rest, 11) IN IF ~midPrice.ok THEN Fail ELSE
    LET totalMidPriceAskVolumeTotalAskVolumeOnMidPrice == ReadBytes(midPrice.rest, 12) IN IF ~totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.ok THEN Fail ELSE
    LET totalMidPriceBidVolumeTotalBidVolumeOnMidPrice == ReadBytes(totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.rest, 12) IN IF ~totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber                          |-> messageSequenceNumber.value,
         boardId                                        |-> boardId.value,
         sessionId                                      |-> sessionId.value,
         isinCode                                       |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx             |-> aDesignatedNumberForAnIssueFromKrx.value,
         processingTimeOfTradingSystem                  |-> processingTimeOfTradingSystem.value,
         askLevel1Price                                 |-> askLevel1Price.value,
         bidLevel1Price                                 |-> bidLevel1Price.value,
         askLevel1Volume                                |-> askLevel1Volume.value,
         bidLevel1Volume                                |-> bidLevel1Volume.value,
         askLevel2Price                                 |-> askLevel2Price.value,
         bidLevel2Price                                 |-> bidLevel2Price.value,
         askLevel2Volume                                |-> askLevel2Volume.value,
         bidLevel2Volume                                |-> bidLevel2Volume.value,
         askLevel3Price                                 |-> askLevel3Price.value,
         bidLevel3Price                                 |-> bidLevel3Price.value,
         askLevel3Volume                                |-> askLevel3Volume.value,
         bidLevel3Volume                                |-> bidLevel3Volume.value,
         askLevel4Price                                 |-> askLevel4Price.value,
         bidLevel4Price                                 |-> bidLevel4Price.value,
         askLevel4Volume                                |-> askLevel4Volume.value,
         bidLevel4Volume                                |-> bidLevel4Volume.value,
         askLevel5Price                                 |-> askLevel5Price.value,
         bidLevel5Price                                 |-> bidLevel5Price.value,
         askLevel5Volume                                |-> askLevel5Volume.value,
         bidLevel5Volume                                |-> bidLevel5Volume.value,
         askLevel6Price                                 |-> askLevel6Price.value,
         bidLevel6Price                                 |-> bidLevel6Price.value,
         askLevel6Volume                                |-> askLevel6Volume.value,
         bidLevel6Volume                                |-> bidLevel6Volume.value,
         askLevel7Price                                 |-> askLevel7Price.value,
         bidLevel7Price                                 |-> bidLevel7Price.value,
         askLevel7Volume                                |-> askLevel7Volume.value,
         bidLevel7Volume                                |-> bidLevel7Volume.value,
         askLevel8Price                                 |-> askLevel8Price.value,
         bidLevel8Price                                 |-> bidLevel8Price.value,
         askLevel8Volume                                |-> askLevel8Volume.value,
         bidLevel8Volume                                |-> bidLevel8Volume.value,
         askLevel9Price                                 |-> askLevel9Price.value,
         bidLevel9Price                                 |-> bidLevel9Price.value,
         askLevel9Volume                                |-> askLevel9Volume.value,
         bidLevel9Volume                                |-> bidLevel9Volume.value,
         askLevel10Price                                |-> askLevel10Price.value,
         bidLevel10Price                                |-> bidLevel10Price.value,
         askLevel10Volume                               |-> askLevel10Volume.value,
         bidLevel10Volume                               |-> bidLevel10Volume.value,
         totalAskVolume                                 |-> totalAskVolume.value,
         totalBidVolume                                 |-> totalBidVolume.value,
         estimatedTradingPrice                          |-> estimatedTradingPrice.value,
         estimatedTradingVolume                         |-> estimatedTradingVolume.value,
         midPrice                                       |-> midPrice.value,
         totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.value,
         totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.value,
         endKeyword                                     |-> endKeyword.value ], endKeyword.rest)

ZeroSecuritiesQuote10LevelMessage ==
    [ messageSequenceNumber                          |-> [i \in 1 .. 8 |-> 0],
      boardId                                        |-> [i \in 1 .. 2 |-> 0],
      sessionId                                      |-> [i \in 1 .. 2 |-> 0],
      isinCode                                       |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx             |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem                  |-> [i \in 1 .. 12 |-> 0],
      askLevel1Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel1Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel1Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel1Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel6Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel6Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel6Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel6Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel7Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel7Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel7Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel7Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel8Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel8Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel8Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel8Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel9Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel9Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel9Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel9Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel10Price                                |-> [i \in 1 .. 11 |-> 0],
      bidLevel10Price                                |-> [i \in 1 .. 11 |-> 0],
      askLevel10Volume                               |-> [i \in 1 .. 12 |-> 0],
      bidLevel10Volume                               |-> [i \in 1 .. 12 |-> 0],
      totalAskVolume                                 |-> [i \in 1 .. 12 |-> 0],
      totalBidVolume                                 |-> [i \in 1 .. 12 |-> 0],
      estimatedTradingPrice                          |-> [i \in 1 .. 11 |-> 0],
      estimatedTradingVolume                         |-> [i \in 1 .. 12 |-> 0],
      midPrice                                       |-> [i \in 1 .. 11 |-> 0],
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      endKeyword                                     |-> [i \in 1 .. 1 |-> 0] ]

(* Securities Quote 10 Level Message at zero, then each field in turn at the values it is checked at *)
CheckedSecuritiesQuote10LevelMessage ==
    { ZeroSecuritiesQuote10LevelMessage }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel6Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel6Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel6Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel6Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel7Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel7Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel7Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel7Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel8Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel8Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel8Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel8Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel9Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel9Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel9Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel9Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel10Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel10Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.askLevel10Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.bidLevel10Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.totalAskVolume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.totalBidVolume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.midPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuote10LevelMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Securities Order Filled Message: 181 bytes                              *)
(***************************************************************************)

SecuritiesOrderFilledMessage ==
    [ messageSequenceNumber              : Sample(8),
      boardId                            : Sample(2),
      sessionId                          : Sample(2),
      isinCode                           : Sample(12),
      aDesignatedNumberForAnIssueFromKrx : Sample(6),
      processingTimeOfTradingSystem      : Sample(12),
      priceChangeAgainstPreviousDay      : Sample(1),
      aPriceChangeAgainstThePreviousDay  : Sample(11),
      tradingPrice                       : Sample(11),
      tradingVolume                      : Sample(10),
      openingPrice                       : Sample(11),
      todaysHigh                         : Sample(11),
      todaysLow                          : Sample(11),
      accumulatedTradingVolume           : Sample(12),
      accumulatedTradingValue            : Sample(22),
      finalAskBidTypeCode                : Sample(1),
      lpHoldingQuantity                  : Sample(15),
      theBestAsk                         : Sample(11),
      theBestBid                         : Sample(11),
      endKeyword                         : Sample(1) ]

EncodeSecuritiesOrderFilledMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.processingTimeOfTradingSystem
        \o message.priceChangeAgainstPreviousDay
        \o message.aPriceChangeAgainstThePreviousDay
        \o message.tradingPrice
        \o message.tradingVolume
        \o message.openingPrice
        \o message.todaysHigh
        \o message.todaysLow
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.finalAskBidTypeCode
        \o message.lpHoldingQuantity
        \o message.theBestAsk
        \o message.theBestBid
        \o message.endKeyword

DecodeSecuritiesOrderFilledMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET priceChangeAgainstPreviousDay == ReadBytes(processingTimeOfTradingSystem.rest, 1) IN IF ~priceChangeAgainstPreviousDay.ok THEN Fail ELSE
    LET aPriceChangeAgainstThePreviousDay == ReadBytes(priceChangeAgainstPreviousDay.rest, 11) IN IF ~aPriceChangeAgainstThePreviousDay.ok THEN Fail ELSE
    LET tradingPrice == ReadBytes(aPriceChangeAgainstThePreviousDay.rest, 11) IN IF ~tradingPrice.ok THEN Fail ELSE
    LET tradingVolume == ReadBytes(tradingPrice.rest, 10) IN IF ~tradingVolume.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(tradingVolume.rest, 11) IN IF ~openingPrice.ok THEN Fail ELSE
    LET todaysHigh == ReadBytes(openingPrice.rest, 11) IN IF ~todaysHigh.ok THEN Fail ELSE
    LET todaysLow == ReadBytes(todaysHigh.rest, 11) IN IF ~todaysLow.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(todaysLow.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET finalAskBidTypeCode == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~finalAskBidTypeCode.ok THEN Fail ELSE
    LET lpHoldingQuantity == ReadBytes(finalAskBidTypeCode.rest, 15) IN IF ~lpHoldingQuantity.ok THEN Fail ELSE
    LET theBestAsk == ReadBytes(lpHoldingQuantity.rest, 11) IN IF ~theBestAsk.ok THEN Fail ELSE
    LET theBestBid == ReadBytes(theBestAsk.rest, 11) IN IF ~theBestBid.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(theBestBid.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber              |-> messageSequenceNumber.value,
         boardId                            |-> boardId.value,
         sessionId                          |-> sessionId.value,
         isinCode                           |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx |-> aDesignatedNumberForAnIssueFromKrx.value,
         processingTimeOfTradingSystem      |-> processingTimeOfTradingSystem.value,
         priceChangeAgainstPreviousDay      |-> priceChangeAgainstPreviousDay.value,
         aPriceChangeAgainstThePreviousDay  |-> aPriceChangeAgainstThePreviousDay.value,
         tradingPrice                       |-> tradingPrice.value,
         tradingVolume                      |-> tradingVolume.value,
         openingPrice                       |-> openingPrice.value,
         todaysHigh                         |-> todaysHigh.value,
         todaysLow                          |-> todaysLow.value,
         accumulatedTradingVolume           |-> accumulatedTradingVolume.value,
         accumulatedTradingValue            |-> accumulatedTradingValue.value,
         finalAskBidTypeCode                |-> finalAskBidTypeCode.value,
         lpHoldingQuantity                  |-> lpHoldingQuantity.value,
         theBestAsk                         |-> theBestAsk.value,
         theBestBid                         |-> theBestBid.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroSecuritiesOrderFilledMessage ==
    [ messageSequenceNumber              |-> [i \in 1 .. 8 |-> 0],
      boardId                            |-> [i \in 1 .. 2 |-> 0],
      sessionId                          |-> [i \in 1 .. 2 |-> 0],
      isinCode                           |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem      |-> [i \in 1 .. 12 |-> 0],
      priceChangeAgainstPreviousDay      |-> [i \in 1 .. 1 |-> 0],
      aPriceChangeAgainstThePreviousDay  |-> [i \in 1 .. 11 |-> 0],
      tradingPrice                       |-> [i \in 1 .. 11 |-> 0],
      tradingVolume                      |-> [i \in 1 .. 10 |-> 0],
      openingPrice                       |-> [i \in 1 .. 11 |-> 0],
      todaysHigh                         |-> [i \in 1 .. 11 |-> 0],
      todaysLow                          |-> [i \in 1 .. 11 |-> 0],
      accumulatedTradingVolume           |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue            |-> [i \in 1 .. 22 |-> 0],
      finalAskBidTypeCode                |-> [i \in 1 .. 1 |-> 0],
      lpHoldingQuantity                  |-> [i \in 1 .. 15 |-> 0],
      theBestAsk                         |-> [i \in 1 .. 11 |-> 0],
      theBestBid                         |-> [i \in 1 .. 11 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* Securities Order Filled Message at zero, then each field in turn at the values it is checked at *)
CheckedSecuritiesOrderFilledMessage ==
    { ZeroSecuritiesOrderFilledMessage }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.priceChangeAgainstPreviousDay = one] : one \in Sample(1) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.aPriceChangeAgainstThePreviousDay = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.tradingPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.tradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.openingPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.todaysHigh = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.todaysLow = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.finalAskBidTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.lpHoldingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.theBestAsk = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.theBestBid = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Market Operation Ts Message: 63 bytes                                   *)
(***************************************************************************)

MarketOperationTsMessage ==
    [ messageSequenceNumber              : Sample(8),
      boardId                            : Sample(2),
      sessionId                          : Sample(2),
      isinCode                           : Sample(12),
      aDesignatedNumberForAnIssueFromKrx : Sample(6),
      processingTimeOfTradingSystem      : Sample(12),
      boardEventId                       : Sample(3),
      startTimeOfABoardEvent             : Sample(9),
      boardEventGroupCode                : Sample(5),
      tradingHaltReasonCode              : Sample(3),
      endKeyword                         : Sample(1) ]

EncodeMarketOperationTsMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.processingTimeOfTradingSystem
        \o message.boardEventId
        \o message.startTimeOfABoardEvent
        \o message.boardEventGroupCode
        \o message.tradingHaltReasonCode
        \o message.endKeyword

DecodeMarketOperationTsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET boardEventId == ReadBytes(processingTimeOfTradingSystem.rest, 3) IN IF ~boardEventId.ok THEN Fail ELSE
    LET startTimeOfABoardEvent == ReadBytes(boardEventId.rest, 9) IN IF ~startTimeOfABoardEvent.ok THEN Fail ELSE
    LET boardEventGroupCode == ReadBytes(startTimeOfABoardEvent.rest, 5) IN IF ~boardEventGroupCode.ok THEN Fail ELSE
    LET tradingHaltReasonCode == ReadBytes(boardEventGroupCode.rest, 3) IN IF ~tradingHaltReasonCode.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(tradingHaltReasonCode.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber              |-> messageSequenceNumber.value,
         boardId                            |-> boardId.value,
         sessionId                          |-> sessionId.value,
         isinCode                           |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx |-> aDesignatedNumberForAnIssueFromKrx.value,
         processingTimeOfTradingSystem      |-> processingTimeOfTradingSystem.value,
         boardEventId                       |-> boardEventId.value,
         startTimeOfABoardEvent             |-> startTimeOfABoardEvent.value,
         boardEventGroupCode                |-> boardEventGroupCode.value,
         tradingHaltReasonCode              |-> tradingHaltReasonCode.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroMarketOperationTsMessage ==
    [ messageSequenceNumber              |-> [i \in 1 .. 8 |-> 0],
      boardId                            |-> [i \in 1 .. 2 |-> 0],
      sessionId                          |-> [i \in 1 .. 2 |-> 0],
      isinCode                           |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem      |-> [i \in 1 .. 12 |-> 0],
      boardEventId                       |-> [i \in 1 .. 3 |-> 0],
      startTimeOfABoardEvent             |-> [i \in 1 .. 9 |-> 0],
      boardEventGroupCode                |-> [i \in 1 .. 5 |-> 0],
      tradingHaltReasonCode              |-> [i \in 1 .. 3 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* Market Operation Ts Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketOperationTsMessage ==
    { ZeroMarketOperationTsMessage }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.boardEventId = one] : one \in Sample(3) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.startTimeOfABoardEvent = one] : one \in Sample(9) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.boardEventGroupCode = one] : one \in Sample(5) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.tradingHaltReasonCode = one] : one \in Sample(3) }
        \cup { [ZeroMarketOperationTsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Issue Closing Message: 107 bytes                                        *)
(***************************************************************************)

IssueClosingMessage ==
    [ messageSequenceNumber                                    : Sample(8),
      boardId                                                  : Sample(2),
      isinCode                                                 : Sample(12),
      aDesignatedNumberForAnIssueFromKrx                       : Sample(6),
      closingPrice                                             : Sample(11),
      closingPriceTypeCode                                     : Sample(1),
      upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession : Sample(11),
      lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession : Sample(11),
      closingPriceWeightedStockPriceAverage                    : Sample(11),
      closingPriceBasePriceOfBuyIn                             : Sample(11),
      closingPriceUpperLimitOfBuyIn                            : Sample(11),
      closingPriceLowerLimitOfBuyIn                            : Sample(11),
      endKeyword                                               : Sample(1) ]

EncodeIssueClosingMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.closingPrice
        \o message.closingPriceTypeCode
        \o message.upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession
        \o message.lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession
        \o message.closingPriceWeightedStockPriceAverage
        \o message.closingPriceBasePriceOfBuyIn
        \o message.closingPriceUpperLimitOfBuyIn
        \o message.closingPriceLowerLimitOfBuyIn
        \o message.endKeyword

DecodeIssueClosingMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(boardId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET closingPrice == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 11) IN IF ~closingPrice.ok THEN Fail ELSE
    LET closingPriceTypeCode == ReadBytes(closingPrice.rest, 1) IN IF ~closingPriceTypeCode.ok THEN Fail ELSE
    LET upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession == ReadBytes(closingPriceTypeCode.rest, 11) IN IF ~upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession.ok THEN Fail ELSE
    LET lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession == ReadBytes(upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession.rest, 11) IN IF ~lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession.ok THEN Fail ELSE
    LET closingPriceWeightedStockPriceAverage == ReadBytes(lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession.rest, 11) IN IF ~closingPriceWeightedStockPriceAverage.ok THEN Fail ELSE
    LET closingPriceBasePriceOfBuyIn == ReadBytes(closingPriceWeightedStockPriceAverage.rest, 11) IN IF ~closingPriceBasePriceOfBuyIn.ok THEN Fail ELSE
    LET closingPriceUpperLimitOfBuyIn == ReadBytes(closingPriceBasePriceOfBuyIn.rest, 11) IN IF ~closingPriceUpperLimitOfBuyIn.ok THEN Fail ELSE
    LET closingPriceLowerLimitOfBuyIn == ReadBytes(closingPriceUpperLimitOfBuyIn.rest, 11) IN IF ~closingPriceLowerLimitOfBuyIn.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(closingPriceLowerLimitOfBuyIn.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber                                    |-> messageSequenceNumber.value,
         boardId                                                  |-> boardId.value,
         isinCode                                                 |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx                       |-> aDesignatedNumberForAnIssueFromKrx.value,
         closingPrice                                             |-> closingPrice.value,
         closingPriceTypeCode                                     |-> closingPriceTypeCode.value,
         upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession |-> upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession.value,
         lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession |-> lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession.value,
         closingPriceWeightedStockPriceAverage                    |-> closingPriceWeightedStockPriceAverage.value,
         closingPriceBasePriceOfBuyIn                             |-> closingPriceBasePriceOfBuyIn.value,
         closingPriceUpperLimitOfBuyIn                            |-> closingPriceUpperLimitOfBuyIn.value,
         closingPriceLowerLimitOfBuyIn                            |-> closingPriceLowerLimitOfBuyIn.value,
         endKeyword                                               |-> endKeyword.value ], endKeyword.rest)

ZeroIssueClosingMessage ==
    [ messageSequenceNumber                                    |-> [i \in 1 .. 8 |-> 0],
      boardId                                                  |-> [i \in 1 .. 2 |-> 0],
      isinCode                                                 |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx                       |-> [i \in 1 .. 6 |-> 0],
      closingPrice                                             |-> [i \in 1 .. 11 |-> 0],
      closingPriceTypeCode                                     |-> [i \in 1 .. 1 |-> 0],
      upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession |-> [i \in 1 .. 11 |-> 0],
      lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession |-> [i \in 1 .. 11 |-> 0],
      closingPriceWeightedStockPriceAverage                    |-> [i \in 1 .. 11 |-> 0],
      closingPriceBasePriceOfBuyIn                             |-> [i \in 1 .. 11 |-> 0],
      closingPriceUpperLimitOfBuyIn                            |-> [i \in 1 .. 11 |-> 0],
      closingPriceLowerLimitOfBuyIn                            |-> [i \in 1 .. 11 |-> 0],
      endKeyword                                               |-> [i \in 1 .. 1 |-> 0] ]

(* Issue Closing Message at zero, then each field in turn at the values it is checked at *)
CheckedIssueClosingMessage ==
    { ZeroIssueClosingMessage }
        \cup { [ZeroIssueClosingMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.closingPrice = one] : one \in Sample(11) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.closingPriceTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession = one] : one \in Sample(11) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession = one] : one \in Sample(11) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.closingPriceWeightedStockPriceAverage = one] : one \in Sample(11) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.closingPriceBasePriceOfBuyIn = one] : one \in Sample(11) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.closingPriceUpperLimitOfBuyIn = one] : one \in Sample(11) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.closingPriceLowerLimitOfBuyIn = one] : one \in Sample(11) }
        \cup { [ZeroIssueClosingMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Triggering Removing Vi Message: 111 bytes                               *)
(***************************************************************************)

TriggeringRemovingViMessage ==
    [ messageSequenceNumber              : Sample(8),
      boardId                            : Sample(2),
      isinCode                           : Sample(12),
      aDesignatedNumberForAnIssueFromKrx : Sample(6),
      processingTimeOfTradingSystem      : Sample(12),
      theTimeEndingVi                    : Sample(9),
      viStatusCode                       : Sample(1),
      viTypeCode                         : Sample(1),
      aBasePriceToTriggerStaticVi        : Sample(11),
      aBasePriceToTriggerDynamicVi       : Sample(11),
      viTriggeringPrice                  : Sample(11),
      disparateRatioToTriggerStaticVi    : Sample(13),
      disparateRatioToTriggerDynamicVi   : Sample(13),
      endKeyword                         : Sample(1) ]

EncodeTriggeringRemovingViMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.processingTimeOfTradingSystem
        \o message.theTimeEndingVi
        \o message.viStatusCode
        \o message.viTypeCode
        \o message.aBasePriceToTriggerStaticVi
        \o message.aBasePriceToTriggerDynamicVi
        \o message.viTriggeringPrice
        \o message.disparateRatioToTriggerStaticVi
        \o message.disparateRatioToTriggerDynamicVi
        \o message.endKeyword

DecodeTriggeringRemovingViMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(boardId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET theTimeEndingVi == ReadBytes(processingTimeOfTradingSystem.rest, 9) IN IF ~theTimeEndingVi.ok THEN Fail ELSE
    LET viStatusCode == ReadBytes(theTimeEndingVi.rest, 1) IN IF ~viStatusCode.ok THEN Fail ELSE
    LET viTypeCode == ReadBytes(viStatusCode.rest, 1) IN IF ~viTypeCode.ok THEN Fail ELSE
    LET aBasePriceToTriggerStaticVi == ReadBytes(viTypeCode.rest, 11) IN IF ~aBasePriceToTriggerStaticVi.ok THEN Fail ELSE
    LET aBasePriceToTriggerDynamicVi == ReadBytes(aBasePriceToTriggerStaticVi.rest, 11) IN IF ~aBasePriceToTriggerDynamicVi.ok THEN Fail ELSE
    LET viTriggeringPrice == ReadBytes(aBasePriceToTriggerDynamicVi.rest, 11) IN IF ~viTriggeringPrice.ok THEN Fail ELSE
    LET disparateRatioToTriggerStaticVi == ReadBytes(viTriggeringPrice.rest, 13) IN IF ~disparateRatioToTriggerStaticVi.ok THEN Fail ELSE
    LET disparateRatioToTriggerDynamicVi == ReadBytes(disparateRatioToTriggerStaticVi.rest, 13) IN IF ~disparateRatioToTriggerDynamicVi.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(disparateRatioToTriggerDynamicVi.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber              |-> messageSequenceNumber.value,
         boardId                            |-> boardId.value,
         isinCode                           |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx |-> aDesignatedNumberForAnIssueFromKrx.value,
         processingTimeOfTradingSystem      |-> processingTimeOfTradingSystem.value,
         theTimeEndingVi                    |-> theTimeEndingVi.value,
         viStatusCode                       |-> viStatusCode.value,
         viTypeCode                         |-> viTypeCode.value,
         aBasePriceToTriggerStaticVi        |-> aBasePriceToTriggerStaticVi.value,
         aBasePriceToTriggerDynamicVi       |-> aBasePriceToTriggerDynamicVi.value,
         viTriggeringPrice                  |-> viTriggeringPrice.value,
         disparateRatioToTriggerStaticVi    |-> disparateRatioToTriggerStaticVi.value,
         disparateRatioToTriggerDynamicVi   |-> disparateRatioToTriggerDynamicVi.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroTriggeringRemovingViMessage ==
    [ messageSequenceNumber              |-> [i \in 1 .. 8 |-> 0],
      boardId                            |-> [i \in 1 .. 2 |-> 0],
      isinCode                           |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem      |-> [i \in 1 .. 12 |-> 0],
      theTimeEndingVi                    |-> [i \in 1 .. 9 |-> 0],
      viStatusCode                       |-> [i \in 1 .. 1 |-> 0],
      viTypeCode                         |-> [i \in 1 .. 1 |-> 0],
      aBasePriceToTriggerStaticVi        |-> [i \in 1 .. 11 |-> 0],
      aBasePriceToTriggerDynamicVi       |-> [i \in 1 .. 11 |-> 0],
      viTriggeringPrice                  |-> [i \in 1 .. 11 |-> 0],
      disparateRatioToTriggerStaticVi    |-> [i \in 1 .. 13 |-> 0],
      disparateRatioToTriggerDynamicVi   |-> [i \in 1 .. 13 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* Triggering Removing Vi Message at zero, then each field in turn at the values it is checked at *)
CheckedTriggeringRemovingViMessage ==
    { ZeroTriggeringRemovingViMessage }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.theTimeEndingVi = one] : one \in Sample(9) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.viStatusCode = one] : one \in Sample(1) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.viTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.aBasePriceToTriggerStaticVi = one] : one \in Sample(11) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.aBasePriceToTriggerDynamicVi = one] : one \in Sample(11) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.viTriggeringPrice = one] : one \in Sample(11) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.disparateRatioToTriggerStaticVi = one] : one \in Sample(13) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.disparateRatioToTriggerDynamicVi = one] : one \in Sample(13) }
        \cup { [ZeroTriggeringRemovingViMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Closing Price Trading Quote Message: 53 bytes                           *)
(***************************************************************************)

ClosingPriceTradingQuoteMessage ==
    [ messageSequenceNumber              : Sample(8),
      boardId                            : Sample(2),
      isinCode                           : Sample(12),
      aDesignatedNumberForAnIssueFromKrx : Sample(6),
      totalAskVolume                     : Sample(12),
      totalBidVolume                     : Sample(12),
      endKeyword                         : Sample(1) ]

EncodeClosingPriceTradingQuoteMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.totalAskVolume
        \o message.totalBidVolume
        \o message.endKeyword

DecodeClosingPriceTradingQuoteMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(boardId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET totalAskVolume == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 12) IN IF ~totalAskVolume.ok THEN Fail ELSE
    LET totalBidVolume == ReadBytes(totalAskVolume.rest, 12) IN IF ~totalBidVolume.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(totalBidVolume.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber              |-> messageSequenceNumber.value,
         boardId                            |-> boardId.value,
         isinCode                           |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx |-> aDesignatedNumberForAnIssueFromKrx.value,
         totalAskVolume                     |-> totalAskVolume.value,
         totalBidVolume                     |-> totalBidVolume.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroClosingPriceTradingQuoteMessage ==
    [ messageSequenceNumber              |-> [i \in 1 .. 8 |-> 0],
      boardId                            |-> [i \in 1 .. 2 |-> 0],
      isinCode                           |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx |-> [i \in 1 .. 6 |-> 0],
      totalAskVolume                     |-> [i \in 1 .. 12 |-> 0],
      totalBidVolume                     |-> [i \in 1 .. 12 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* Closing Price Trading Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedClosingPriceTradingQuoteMessage ==
    { ZeroClosingPriceTradingQuoteMessage }
        \cup { [ZeroClosingPriceTradingQuoteMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroClosingPriceTradingQuoteMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroClosingPriceTradingQuoteMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroClosingPriceTradingQuoteMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroClosingPriceTradingQuoteMessage EXCEPT !.totalAskVolume = one] : one \in Sample(12) }
        \cup { [ZeroClosingPriceTradingQuoteMessage EXCEPT !.totalBidVolume = one] : one \in Sample(12) }
        \cup { [ZeroClosingPriceTradingQuoteMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Equities Snapshot 10 Level Message: 680 bytes                           *)
(***************************************************************************)

EquitiesSnapshot10LevelMessage ==
    [ boardId                                        : Sample(2),
      sessionId                                      : Sample(2),
      isinCode                                       : Sample(12),
      aDesignatedNumberForAnIssueFromKrx             : Sample(6),
      priceChangeAgainstPreviousDay                  : Sample(1),
      aPriceChangeAgainstThePreviousDay              : Sample(11),
      upperLimitPrice                                : Sample(11),
      lowerLimitPrice                                : Sample(11),
      currentPrice                                   : Sample(11),
      openingPrice                                   : Sample(11),
      todaysHigh                                     : Sample(11),
      todaysLow                                      : Sample(11),
      accumulatedTradingVolume                       : Sample(12),
      accumulatedTradingValue                        : Sample(22),
      finalAskBidTypeCode                            : Sample(1),
      askLevel1Price                                 : Sample(11),
      bidLevel1Price                                 : Sample(11),
      askLevel1Volume                                : Sample(12),
      bidLevel1Volume                                : Sample(12),
      askLevel2Price                                 : Sample(11),
      bidLevel2Price                                 : Sample(11),
      askLevel2Volume                                : Sample(12),
      bidLevel2Volume                                : Sample(12),
      askLevel3Price                                 : Sample(11),
      bidLevel3Price                                 : Sample(11),
      askLevel3Volume                                : Sample(12),
      bidLevel3Volume                                : Sample(12),
      askLevel4Price                                 : Sample(11),
      bidLevel4Price                                 : Sample(11),
      askLevel4Volume                                : Sample(12),
      bidLevel4Volume                                : Sample(12),
      askLevel5Price                                 : Sample(11),
      bidLevel5Price                                 : Sample(11),
      askLevel5Volume                                : Sample(12),
      bidLevel5Volume                                : Sample(12),
      askLevel6Price                                 : Sample(11),
      bidLevel6Price                                 : Sample(11),
      askLevel6Volume                                : Sample(12),
      bidLevel6Volume                                : Sample(12),
      askLevel7Price                                 : Sample(11),
      bidLevel7Price                                 : Sample(11),
      askLevel7Volume                                : Sample(12),
      bidLevel7Volume                                : Sample(12),
      askLevel8Price                                 : Sample(11),
      bidLevel8Price                                 : Sample(11),
      askLevel8Volume                                : Sample(12),
      bidLevel8Volume                                : Sample(12),
      askLevel9Price                                 : Sample(11),
      bidLevel9Price                                 : Sample(11),
      askLevel9Volume                                : Sample(12),
      bidLevel9Volume                                : Sample(12),
      askLevel10Price                                : Sample(11),
      bidLevel10Price                                : Sample(11),
      askLevel10Volume                               : Sample(12),
      bidLevel10Volume                               : Sample(12),
      totalAskVolume                                 : Sample(12),
      totalBidVolume                                 : Sample(12),
      estimatedTradingPrice                          : Sample(11),
      estimatedTradingVolume                         : Sample(12),
      closingPriceTypeCode                           : Sample(1),
      tradingHalt                                    : Sample(1),
      midPrice                                       : Sample(11),
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice : Sample(12),
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice : Sample(12),
      endKeyword                                     : Sample(1) ]

EncodeEquitiesSnapshot10LevelMessage(message) ==
    message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.priceChangeAgainstPreviousDay
        \o message.aPriceChangeAgainstThePreviousDay
        \o message.upperLimitPrice
        \o message.lowerLimitPrice
        \o message.currentPrice
        \o message.openingPrice
        \o message.todaysHigh
        \o message.todaysLow
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.finalAskBidTypeCode
        \o message.askLevel1Price
        \o message.bidLevel1Price
        \o message.askLevel1Volume
        \o message.bidLevel1Volume
        \o message.askLevel2Price
        \o message.bidLevel2Price
        \o message.askLevel2Volume
        \o message.bidLevel2Volume
        \o message.askLevel3Price
        \o message.bidLevel3Price
        \o message.askLevel3Volume
        \o message.bidLevel3Volume
        \o message.askLevel4Price
        \o message.bidLevel4Price
        \o message.askLevel4Volume
        \o message.bidLevel4Volume
        \o message.askLevel5Price
        \o message.bidLevel5Price
        \o message.askLevel5Volume
        \o message.bidLevel5Volume
        \o message.askLevel6Price
        \o message.bidLevel6Price
        \o message.askLevel6Volume
        \o message.bidLevel6Volume
        \o message.askLevel7Price
        \o message.bidLevel7Price
        \o message.askLevel7Volume
        \o message.bidLevel7Volume
        \o message.askLevel8Price
        \o message.bidLevel8Price
        \o message.askLevel8Volume
        \o message.bidLevel8Volume
        \o message.askLevel9Price
        \o message.bidLevel9Price
        \o message.askLevel9Volume
        \o message.bidLevel9Volume
        \o message.askLevel10Price
        \o message.bidLevel10Price
        \o message.askLevel10Volume
        \o message.bidLevel10Volume
        \o message.totalAskVolume
        \o message.totalBidVolume
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.closingPriceTypeCode
        \o message.tradingHalt
        \o message.midPrice
        \o message.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice
        \o message.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice
        \o message.endKeyword

DecodeEquitiesSnapshot10LevelMessage(bytes) ==
    LET boardId == ReadBytes(bytes, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET priceChangeAgainstPreviousDay == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 1) IN IF ~priceChangeAgainstPreviousDay.ok THEN Fail ELSE
    LET aPriceChangeAgainstThePreviousDay == ReadBytes(priceChangeAgainstPreviousDay.rest, 11) IN IF ~aPriceChangeAgainstThePreviousDay.ok THEN Fail ELSE
    LET upperLimitPrice == ReadBytes(aPriceChangeAgainstThePreviousDay.rest, 11) IN IF ~upperLimitPrice.ok THEN Fail ELSE
    LET lowerLimitPrice == ReadBytes(upperLimitPrice.rest, 11) IN IF ~lowerLimitPrice.ok THEN Fail ELSE
    LET currentPrice == ReadBytes(lowerLimitPrice.rest, 11) IN IF ~currentPrice.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(currentPrice.rest, 11) IN IF ~openingPrice.ok THEN Fail ELSE
    LET todaysHigh == ReadBytes(openingPrice.rest, 11) IN IF ~todaysHigh.ok THEN Fail ELSE
    LET todaysLow == ReadBytes(todaysHigh.rest, 11) IN IF ~todaysLow.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(todaysLow.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET finalAskBidTypeCode == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~finalAskBidTypeCode.ok THEN Fail ELSE
    LET askLevel1Price == ReadBytes(finalAskBidTypeCode.rest, 11) IN IF ~askLevel1Price.ok THEN Fail ELSE
    LET bidLevel1Price == ReadBytes(askLevel1Price.rest, 11) IN IF ~bidLevel1Price.ok THEN Fail ELSE
    LET askLevel1Volume == ReadBytes(bidLevel1Price.rest, 12) IN IF ~askLevel1Volume.ok THEN Fail ELSE
    LET bidLevel1Volume == ReadBytes(askLevel1Volume.rest, 12) IN IF ~bidLevel1Volume.ok THEN Fail ELSE
    LET askLevel2Price == ReadBytes(bidLevel1Volume.rest, 11) IN IF ~askLevel2Price.ok THEN Fail ELSE
    LET bidLevel2Price == ReadBytes(askLevel2Price.rest, 11) IN IF ~bidLevel2Price.ok THEN Fail ELSE
    LET askLevel2Volume == ReadBytes(bidLevel2Price.rest, 12) IN IF ~askLevel2Volume.ok THEN Fail ELSE
    LET bidLevel2Volume == ReadBytes(askLevel2Volume.rest, 12) IN IF ~bidLevel2Volume.ok THEN Fail ELSE
    LET askLevel3Price == ReadBytes(bidLevel2Volume.rest, 11) IN IF ~askLevel3Price.ok THEN Fail ELSE
    LET bidLevel3Price == ReadBytes(askLevel3Price.rest, 11) IN IF ~bidLevel3Price.ok THEN Fail ELSE
    LET askLevel3Volume == ReadBytes(bidLevel3Price.rest, 12) IN IF ~askLevel3Volume.ok THEN Fail ELSE
    LET bidLevel3Volume == ReadBytes(askLevel3Volume.rest, 12) IN IF ~bidLevel3Volume.ok THEN Fail ELSE
    LET askLevel4Price == ReadBytes(bidLevel3Volume.rest, 11) IN IF ~askLevel4Price.ok THEN Fail ELSE
    LET bidLevel4Price == ReadBytes(askLevel4Price.rest, 11) IN IF ~bidLevel4Price.ok THEN Fail ELSE
    LET askLevel4Volume == ReadBytes(bidLevel4Price.rest, 12) IN IF ~askLevel4Volume.ok THEN Fail ELSE
    LET bidLevel4Volume == ReadBytes(askLevel4Volume.rest, 12) IN IF ~bidLevel4Volume.ok THEN Fail ELSE
    LET askLevel5Price == ReadBytes(bidLevel4Volume.rest, 11) IN IF ~askLevel5Price.ok THEN Fail ELSE
    LET bidLevel5Price == ReadBytes(askLevel5Price.rest, 11) IN IF ~bidLevel5Price.ok THEN Fail ELSE
    LET askLevel5Volume == ReadBytes(bidLevel5Price.rest, 12) IN IF ~askLevel5Volume.ok THEN Fail ELSE
    LET bidLevel5Volume == ReadBytes(askLevel5Volume.rest, 12) IN IF ~bidLevel5Volume.ok THEN Fail ELSE
    LET askLevel6Price == ReadBytes(bidLevel5Volume.rest, 11) IN IF ~askLevel6Price.ok THEN Fail ELSE
    LET bidLevel6Price == ReadBytes(askLevel6Price.rest, 11) IN IF ~bidLevel6Price.ok THEN Fail ELSE
    LET askLevel6Volume == ReadBytes(bidLevel6Price.rest, 12) IN IF ~askLevel6Volume.ok THEN Fail ELSE
    LET bidLevel6Volume == ReadBytes(askLevel6Volume.rest, 12) IN IF ~bidLevel6Volume.ok THEN Fail ELSE
    LET askLevel7Price == ReadBytes(bidLevel6Volume.rest, 11) IN IF ~askLevel7Price.ok THEN Fail ELSE
    LET bidLevel7Price == ReadBytes(askLevel7Price.rest, 11) IN IF ~bidLevel7Price.ok THEN Fail ELSE
    LET askLevel7Volume == ReadBytes(bidLevel7Price.rest, 12) IN IF ~askLevel7Volume.ok THEN Fail ELSE
    LET bidLevel7Volume == ReadBytes(askLevel7Volume.rest, 12) IN IF ~bidLevel7Volume.ok THEN Fail ELSE
    LET askLevel8Price == ReadBytes(bidLevel7Volume.rest, 11) IN IF ~askLevel8Price.ok THEN Fail ELSE
    LET bidLevel8Price == ReadBytes(askLevel8Price.rest, 11) IN IF ~bidLevel8Price.ok THEN Fail ELSE
    LET askLevel8Volume == ReadBytes(bidLevel8Price.rest, 12) IN IF ~askLevel8Volume.ok THEN Fail ELSE
    LET bidLevel8Volume == ReadBytes(askLevel8Volume.rest, 12) IN IF ~bidLevel8Volume.ok THEN Fail ELSE
    LET askLevel9Price == ReadBytes(bidLevel8Volume.rest, 11) IN IF ~askLevel9Price.ok THEN Fail ELSE
    LET bidLevel9Price == ReadBytes(askLevel9Price.rest, 11) IN IF ~bidLevel9Price.ok THEN Fail ELSE
    LET askLevel9Volume == ReadBytes(bidLevel9Price.rest, 12) IN IF ~askLevel9Volume.ok THEN Fail ELSE
    LET bidLevel9Volume == ReadBytes(askLevel9Volume.rest, 12) IN IF ~bidLevel9Volume.ok THEN Fail ELSE
    LET askLevel10Price == ReadBytes(bidLevel9Volume.rest, 11) IN IF ~askLevel10Price.ok THEN Fail ELSE
    LET bidLevel10Price == ReadBytes(askLevel10Price.rest, 11) IN IF ~bidLevel10Price.ok THEN Fail ELSE
    LET askLevel10Volume == ReadBytes(bidLevel10Price.rest, 12) IN IF ~askLevel10Volume.ok THEN Fail ELSE
    LET bidLevel10Volume == ReadBytes(askLevel10Volume.rest, 12) IN IF ~bidLevel10Volume.ok THEN Fail ELSE
    LET totalAskVolume == ReadBytes(bidLevel10Volume.rest, 12) IN IF ~totalAskVolume.ok THEN Fail ELSE
    LET totalBidVolume == ReadBytes(totalAskVolume.rest, 12) IN IF ~totalBidVolume.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(totalBidVolume.rest, 11) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
    LET estimatedTradingVolume == ReadBytes(estimatedTradingPrice.rest, 12) IN IF ~estimatedTradingVolume.ok THEN Fail ELSE
    LET closingPriceTypeCode == ReadBytes(estimatedTradingVolume.rest, 1) IN IF ~closingPriceTypeCode.ok THEN Fail ELSE
    LET tradingHalt == ReadBytes(closingPriceTypeCode.rest, 1) IN IF ~tradingHalt.ok THEN Fail ELSE
    LET midPrice == ReadBytes(tradingHalt.rest, 11) IN IF ~midPrice.ok THEN Fail ELSE
    LET totalMidPriceAskVolumeTotalAskVolumeOnMidPrice == ReadBytes(midPrice.rest, 12) IN IF ~totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.ok THEN Fail ELSE
    LET totalMidPriceBidVolumeTotalBidVolumeOnMidPrice == ReadBytes(totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.rest, 12) IN IF ~totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ boardId                                        |-> boardId.value,
         sessionId                                      |-> sessionId.value,
         isinCode                                       |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx             |-> aDesignatedNumberForAnIssueFromKrx.value,
         priceChangeAgainstPreviousDay                  |-> priceChangeAgainstPreviousDay.value,
         aPriceChangeAgainstThePreviousDay              |-> aPriceChangeAgainstThePreviousDay.value,
         upperLimitPrice                                |-> upperLimitPrice.value,
         lowerLimitPrice                                |-> lowerLimitPrice.value,
         currentPrice                                   |-> currentPrice.value,
         openingPrice                                   |-> openingPrice.value,
         todaysHigh                                     |-> todaysHigh.value,
         todaysLow                                      |-> todaysLow.value,
         accumulatedTradingVolume                       |-> accumulatedTradingVolume.value,
         accumulatedTradingValue                        |-> accumulatedTradingValue.value,
         finalAskBidTypeCode                            |-> finalAskBidTypeCode.value,
         askLevel1Price                                 |-> askLevel1Price.value,
         bidLevel1Price                                 |-> bidLevel1Price.value,
         askLevel1Volume                                |-> askLevel1Volume.value,
         bidLevel1Volume                                |-> bidLevel1Volume.value,
         askLevel2Price                                 |-> askLevel2Price.value,
         bidLevel2Price                                 |-> bidLevel2Price.value,
         askLevel2Volume                                |-> askLevel2Volume.value,
         bidLevel2Volume                                |-> bidLevel2Volume.value,
         askLevel3Price                                 |-> askLevel3Price.value,
         bidLevel3Price                                 |-> bidLevel3Price.value,
         askLevel3Volume                                |-> askLevel3Volume.value,
         bidLevel3Volume                                |-> bidLevel3Volume.value,
         askLevel4Price                                 |-> askLevel4Price.value,
         bidLevel4Price                                 |-> bidLevel4Price.value,
         askLevel4Volume                                |-> askLevel4Volume.value,
         bidLevel4Volume                                |-> bidLevel4Volume.value,
         askLevel5Price                                 |-> askLevel5Price.value,
         bidLevel5Price                                 |-> bidLevel5Price.value,
         askLevel5Volume                                |-> askLevel5Volume.value,
         bidLevel5Volume                                |-> bidLevel5Volume.value,
         askLevel6Price                                 |-> askLevel6Price.value,
         bidLevel6Price                                 |-> bidLevel6Price.value,
         askLevel6Volume                                |-> askLevel6Volume.value,
         bidLevel6Volume                                |-> bidLevel6Volume.value,
         askLevel7Price                                 |-> askLevel7Price.value,
         bidLevel7Price                                 |-> bidLevel7Price.value,
         askLevel7Volume                                |-> askLevel7Volume.value,
         bidLevel7Volume                                |-> bidLevel7Volume.value,
         askLevel8Price                                 |-> askLevel8Price.value,
         bidLevel8Price                                 |-> bidLevel8Price.value,
         askLevel8Volume                                |-> askLevel8Volume.value,
         bidLevel8Volume                                |-> bidLevel8Volume.value,
         askLevel9Price                                 |-> askLevel9Price.value,
         bidLevel9Price                                 |-> bidLevel9Price.value,
         askLevel9Volume                                |-> askLevel9Volume.value,
         bidLevel9Volume                                |-> bidLevel9Volume.value,
         askLevel10Price                                |-> askLevel10Price.value,
         bidLevel10Price                                |-> bidLevel10Price.value,
         askLevel10Volume                               |-> askLevel10Volume.value,
         bidLevel10Volume                               |-> bidLevel10Volume.value,
         totalAskVolume                                 |-> totalAskVolume.value,
         totalBidVolume                                 |-> totalBidVolume.value,
         estimatedTradingPrice                          |-> estimatedTradingPrice.value,
         estimatedTradingVolume                         |-> estimatedTradingVolume.value,
         closingPriceTypeCode                           |-> closingPriceTypeCode.value,
         tradingHalt                                    |-> tradingHalt.value,
         midPrice                                       |-> midPrice.value,
         totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.value,
         totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.value,
         endKeyword                                     |-> endKeyword.value ], endKeyword.rest)

ZeroEquitiesSnapshot10LevelMessage ==
    [ boardId                                        |-> [i \in 1 .. 2 |-> 0],
      sessionId                                      |-> [i \in 1 .. 2 |-> 0],
      isinCode                                       |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx             |-> [i \in 1 .. 6 |-> 0],
      priceChangeAgainstPreviousDay                  |-> [i \in 1 .. 1 |-> 0],
      aPriceChangeAgainstThePreviousDay              |-> [i \in 1 .. 11 |-> 0],
      upperLimitPrice                                |-> [i \in 1 .. 11 |-> 0],
      lowerLimitPrice                                |-> [i \in 1 .. 11 |-> 0],
      currentPrice                                   |-> [i \in 1 .. 11 |-> 0],
      openingPrice                                   |-> [i \in 1 .. 11 |-> 0],
      todaysHigh                                     |-> [i \in 1 .. 11 |-> 0],
      todaysLow                                      |-> [i \in 1 .. 11 |-> 0],
      accumulatedTradingVolume                       |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue                        |-> [i \in 1 .. 22 |-> 0],
      finalAskBidTypeCode                            |-> [i \in 1 .. 1 |-> 0],
      askLevel1Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel1Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel1Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel1Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel6Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel6Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel6Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel6Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel7Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel7Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel7Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel7Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel8Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel8Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel8Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel8Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel9Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel9Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel9Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel9Volume                                |-> [i \in 1 .. 12 |-> 0],
      askLevel10Price                                |-> [i \in 1 .. 11 |-> 0],
      bidLevel10Price                                |-> [i \in 1 .. 11 |-> 0],
      askLevel10Volume                               |-> [i \in 1 .. 12 |-> 0],
      bidLevel10Volume                               |-> [i \in 1 .. 12 |-> 0],
      totalAskVolume                                 |-> [i \in 1 .. 12 |-> 0],
      totalBidVolume                                 |-> [i \in 1 .. 12 |-> 0],
      estimatedTradingPrice                          |-> [i \in 1 .. 11 |-> 0],
      estimatedTradingVolume                         |-> [i \in 1 .. 12 |-> 0],
      closingPriceTypeCode                           |-> [i \in 1 .. 1 |-> 0],
      tradingHalt                                    |-> [i \in 1 .. 1 |-> 0],
      midPrice                                       |-> [i \in 1 .. 11 |-> 0],
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      endKeyword                                     |-> [i \in 1 .. 1 |-> 0] ]

(* Equities Snapshot 10 Level Message at zero, then each field in turn at the values it is checked at *)
CheckedEquitiesSnapshot10LevelMessage ==
    { ZeroEquitiesSnapshot10LevelMessage }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.priceChangeAgainstPreviousDay = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.aPriceChangeAgainstThePreviousDay = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.upperLimitPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.lowerLimitPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.currentPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.openingPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.todaysHigh = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.todaysLow = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.finalAskBidTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel6Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel6Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel6Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel6Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel7Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel7Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel7Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel7Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel8Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel8Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel8Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel8Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel9Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel9Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel9Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel9Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel10Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel10Price = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.askLevel10Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.bidLevel10Volume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.totalAskVolume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.totalBidVolume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.closingPriceTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.tradingHalt = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.midPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesSnapshot10LevelMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Investor Activities Per An Industry Message: 100 bytes                  *)
(***************************************************************************)

InvestorActivitiesPerAnIndustryMessage ==
    [ calculationTime             : Sample(6),
      investorCode                : Sample(4),
      interfaceIndexId            : Sample(6),
      indexIsinCode               : Sample(12),
      accumulatedAskTradingVolume : Sample(12),
      accumulatedAskTradingValue  : Sample(22),
      accumulatedBidTradingVolume : Sample(12),
      accumulatedBidTradingValue  : Sample(22),
      filler3                     : Sample(3),
      endKeyword                  : Sample(1) ]

EncodeInvestorActivitiesPerAnIndustryMessage(message) ==
    message.calculationTime
        \o message.investorCode
        \o message.interfaceIndexId
        \o message.indexIsinCode
        \o message.accumulatedAskTradingVolume
        \o message.accumulatedAskTradingValue
        \o message.accumulatedBidTradingVolume
        \o message.accumulatedBidTradingValue
        \o message.filler3
        \o message.endKeyword

DecodeInvestorActivitiesPerAnIndustryMessage(bytes) ==
    LET calculationTime == ReadBytes(bytes, 6) IN IF ~calculationTime.ok THEN Fail ELSE
    LET investorCode == ReadBytes(calculationTime.rest, 4) IN IF ~investorCode.ok THEN Fail ELSE
    LET interfaceIndexId == ReadBytes(investorCode.rest, 6) IN IF ~interfaceIndexId.ok THEN Fail ELSE
    LET indexIsinCode == ReadBytes(interfaceIndexId.rest, 12) IN IF ~indexIsinCode.ok THEN Fail ELSE
    LET accumulatedAskTradingVolume == ReadBytes(indexIsinCode.rest, 12) IN IF ~accumulatedAskTradingVolume.ok THEN Fail ELSE
    LET accumulatedAskTradingValue == ReadBytes(accumulatedAskTradingVolume.rest, 22) IN IF ~accumulatedAskTradingValue.ok THEN Fail ELSE
    LET accumulatedBidTradingVolume == ReadBytes(accumulatedAskTradingValue.rest, 12) IN IF ~accumulatedBidTradingVolume.ok THEN Fail ELSE
    LET accumulatedBidTradingValue == ReadBytes(accumulatedBidTradingVolume.rest, 22) IN IF ~accumulatedBidTradingValue.ok THEN Fail ELSE
    LET filler3 == ReadBytes(accumulatedBidTradingValue.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler3.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ calculationTime             |-> calculationTime.value,
         investorCode                |-> investorCode.value,
         interfaceIndexId            |-> interfaceIndexId.value,
         indexIsinCode               |-> indexIsinCode.value,
         accumulatedAskTradingVolume |-> accumulatedAskTradingVolume.value,
         accumulatedAskTradingValue  |-> accumulatedAskTradingValue.value,
         accumulatedBidTradingVolume |-> accumulatedBidTradingVolume.value,
         accumulatedBidTradingValue  |-> accumulatedBidTradingValue.value,
         filler3                     |-> filler3.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroInvestorActivitiesPerAnIndustryMessage ==
    [ calculationTime             |-> [i \in 1 .. 6 |-> 0],
      investorCode                |-> [i \in 1 .. 4 |-> 0],
      interfaceIndexId            |-> [i \in 1 .. 6 |-> 0],
      indexIsinCode               |-> [i \in 1 .. 12 |-> 0],
      accumulatedAskTradingVolume |-> [i \in 1 .. 12 |-> 0],
      accumulatedAskTradingValue  |-> [i \in 1 .. 22 |-> 0],
      accumulatedBidTradingVolume |-> [i \in 1 .. 12 |-> 0],
      accumulatedBidTradingValue  |-> [i \in 1 .. 22 |-> 0],
      filler3                     |-> [i \in 1 .. 3 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Investor Activities Per An Industry Message at zero, then each field in turn at the values it is checked at *)
CheckedInvestorActivitiesPerAnIndustryMessage ==
    { ZeroInvestorActivitiesPerAnIndustryMessage }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.calculationTime = one] : one \in Sample(6) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.investorCode = one] : one \in Sample(4) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.interfaceIndexId = one] : one \in Sample(6) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.indexIsinCode = one] : one \in Sample(12) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.accumulatedAskTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.accumulatedAskTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.accumulatedBidTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.accumulatedBidTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroInvestorActivitiesPerAnIndustryMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Current Movement Message: 51 bytes                                      *)
(***************************************************************************)

CurrentMovementMessage ==
    [ totalNumberOfIssues                      : Sample(5),
      numberOfIssuesForMovementCalculation     : Sample(5),
      numberOfIssuesOfUpperLimit               : Sample(5),
      numberOfIssuesOfGoingUp                  : Sample(5),
      numberOfIssuesOfSteadiness               : Sample(5),
      numberOfIssuesOfLowerLimit               : Sample(5),
      numberOfIssuesOfGoingDown                : Sample(5),
      numberOfIssuesHavingQuotes               : Sample(5),
      numberOfIssuesOfWhichQuotesAreIncreasing : Sample(5),
      numberOfIssuesOfWhichQuotesAreDecreasing : Sample(5),
      endKeyword                               : Sample(1) ]

EncodeCurrentMovementMessage(message) ==
    message.totalNumberOfIssues
        \o message.numberOfIssuesForMovementCalculation
        \o message.numberOfIssuesOfUpperLimit
        \o message.numberOfIssuesOfGoingUp
        \o message.numberOfIssuesOfSteadiness
        \o message.numberOfIssuesOfLowerLimit
        \o message.numberOfIssuesOfGoingDown
        \o message.numberOfIssuesHavingQuotes
        \o message.numberOfIssuesOfWhichQuotesAreIncreasing
        \o message.numberOfIssuesOfWhichQuotesAreDecreasing
        \o message.endKeyword

DecodeCurrentMovementMessage(bytes) ==
    LET totalNumberOfIssues == ReadBytes(bytes, 5) IN IF ~totalNumberOfIssues.ok THEN Fail ELSE
    LET numberOfIssuesForMovementCalculation == ReadBytes(totalNumberOfIssues.rest, 5) IN IF ~numberOfIssuesForMovementCalculation.ok THEN Fail ELSE
    LET numberOfIssuesOfUpperLimit == ReadBytes(numberOfIssuesForMovementCalculation.rest, 5) IN IF ~numberOfIssuesOfUpperLimit.ok THEN Fail ELSE
    LET numberOfIssuesOfGoingUp == ReadBytes(numberOfIssuesOfUpperLimit.rest, 5) IN IF ~numberOfIssuesOfGoingUp.ok THEN Fail ELSE
    LET numberOfIssuesOfSteadiness == ReadBytes(numberOfIssuesOfGoingUp.rest, 5) IN IF ~numberOfIssuesOfSteadiness.ok THEN Fail ELSE
    LET numberOfIssuesOfLowerLimit == ReadBytes(numberOfIssuesOfSteadiness.rest, 5) IN IF ~numberOfIssuesOfLowerLimit.ok THEN Fail ELSE
    LET numberOfIssuesOfGoingDown == ReadBytes(numberOfIssuesOfLowerLimit.rest, 5) IN IF ~numberOfIssuesOfGoingDown.ok THEN Fail ELSE
    LET numberOfIssuesHavingQuotes == ReadBytes(numberOfIssuesOfGoingDown.rest, 5) IN IF ~numberOfIssuesHavingQuotes.ok THEN Fail ELSE
    LET numberOfIssuesOfWhichQuotesAreIncreasing == ReadBytes(numberOfIssuesHavingQuotes.rest, 5) IN IF ~numberOfIssuesOfWhichQuotesAreIncreasing.ok THEN Fail ELSE
    LET numberOfIssuesOfWhichQuotesAreDecreasing == ReadBytes(numberOfIssuesOfWhichQuotesAreIncreasing.rest, 5) IN IF ~numberOfIssuesOfWhichQuotesAreDecreasing.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(numberOfIssuesOfWhichQuotesAreDecreasing.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ totalNumberOfIssues                      |-> totalNumberOfIssues.value,
         numberOfIssuesForMovementCalculation     |-> numberOfIssuesForMovementCalculation.value,
         numberOfIssuesOfUpperLimit               |-> numberOfIssuesOfUpperLimit.value,
         numberOfIssuesOfGoingUp                  |-> numberOfIssuesOfGoingUp.value,
         numberOfIssuesOfSteadiness               |-> numberOfIssuesOfSteadiness.value,
         numberOfIssuesOfLowerLimit               |-> numberOfIssuesOfLowerLimit.value,
         numberOfIssuesOfGoingDown                |-> numberOfIssuesOfGoingDown.value,
         numberOfIssuesHavingQuotes               |-> numberOfIssuesHavingQuotes.value,
         numberOfIssuesOfWhichQuotesAreIncreasing |-> numberOfIssuesOfWhichQuotesAreIncreasing.value,
         numberOfIssuesOfWhichQuotesAreDecreasing |-> numberOfIssuesOfWhichQuotesAreDecreasing.value,
         endKeyword                               |-> endKeyword.value ], endKeyword.rest)

ZeroCurrentMovementMessage ==
    [ totalNumberOfIssues                      |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesForMovementCalculation     |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesOfUpperLimit               |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesOfGoingUp                  |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesOfSteadiness               |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesOfLowerLimit               |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesOfGoingDown                |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesHavingQuotes               |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesOfWhichQuotesAreIncreasing |-> [i \in 1 .. 5 |-> 0],
      numberOfIssuesOfWhichQuotesAreDecreasing |-> [i \in 1 .. 5 |-> 0],
      endKeyword                               |-> [i \in 1 .. 1 |-> 0] ]

(* Current Movement Message at zero, then each field in turn at the values it is checked at *)
CheckedCurrentMovementMessage ==
    { ZeroCurrentMovementMessage }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.totalNumberOfIssues = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesForMovementCalculation = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesOfUpperLimit = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesOfGoingUp = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesOfSteadiness = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesOfLowerLimit = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesOfGoingDown = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesHavingQuotes = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesOfWhichQuotesAreIncreasing = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.numberOfIssuesOfWhichQuotesAreDecreasing = one] : one \in Sample(5) }
        \cup { [ZeroCurrentMovementMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Program Trading Activity Per Investor Message: 159 bytes                *)
(***************************************************************************)

ProgramTradingActivityPerInvestorMessage ==
    [ calculationTime            : Sample(6),
      investorCode               : Sample(4),
      sellSideArbitrageVolume    : Sample(15),
      sellSideArbitrageValue     : Sample(22),
      sellSideNonArbitrageVolume : Sample(15),
      sellSideNonArbitrageValue  : Sample(22),
      buySideArbitrageVolume     : Sample(15),
      buySideArbitrageValue      : Sample(22),
      buySideNonArbitrageVolume  : Sample(15),
      buySideNonArbitrageValue   : Sample(22),
      endKeyword                 : Sample(1) ]

EncodeProgramTradingActivityPerInvestorMessage(message) ==
    message.calculationTime
        \o message.investorCode
        \o message.sellSideArbitrageVolume
        \o message.sellSideArbitrageValue
        \o message.sellSideNonArbitrageVolume
        \o message.sellSideNonArbitrageValue
        \o message.buySideArbitrageVolume
        \o message.buySideArbitrageValue
        \o message.buySideNonArbitrageVolume
        \o message.buySideNonArbitrageValue
        \o message.endKeyword

DecodeProgramTradingActivityPerInvestorMessage(bytes) ==
    LET calculationTime == ReadBytes(bytes, 6) IN IF ~calculationTime.ok THEN Fail ELSE
    LET investorCode == ReadBytes(calculationTime.rest, 4) IN IF ~investorCode.ok THEN Fail ELSE
    LET sellSideArbitrageVolume == ReadBytes(investorCode.rest, 15) IN IF ~sellSideArbitrageVolume.ok THEN Fail ELSE
    LET sellSideArbitrageValue == ReadBytes(sellSideArbitrageVolume.rest, 22) IN IF ~sellSideArbitrageValue.ok THEN Fail ELSE
    LET sellSideNonArbitrageVolume == ReadBytes(sellSideArbitrageValue.rest, 15) IN IF ~sellSideNonArbitrageVolume.ok THEN Fail ELSE
    LET sellSideNonArbitrageValue == ReadBytes(sellSideNonArbitrageVolume.rest, 22) IN IF ~sellSideNonArbitrageValue.ok THEN Fail ELSE
    LET buySideArbitrageVolume == ReadBytes(sellSideNonArbitrageValue.rest, 15) IN IF ~buySideArbitrageVolume.ok THEN Fail ELSE
    LET buySideArbitrageValue == ReadBytes(buySideArbitrageVolume.rest, 22) IN IF ~buySideArbitrageValue.ok THEN Fail ELSE
    LET buySideNonArbitrageVolume == ReadBytes(buySideArbitrageValue.rest, 15) IN IF ~buySideNonArbitrageVolume.ok THEN Fail ELSE
    LET buySideNonArbitrageValue == ReadBytes(buySideNonArbitrageVolume.rest, 22) IN IF ~buySideNonArbitrageValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(buySideNonArbitrageValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ calculationTime            |-> calculationTime.value,
         investorCode               |-> investorCode.value,
         sellSideArbitrageVolume    |-> sellSideArbitrageVolume.value,
         sellSideArbitrageValue     |-> sellSideArbitrageValue.value,
         sellSideNonArbitrageVolume |-> sellSideNonArbitrageVolume.value,
         sellSideNonArbitrageValue  |-> sellSideNonArbitrageValue.value,
         buySideArbitrageVolume     |-> buySideArbitrageVolume.value,
         buySideArbitrageValue      |-> buySideArbitrageValue.value,
         buySideNonArbitrageVolume  |-> buySideNonArbitrageVolume.value,
         buySideNonArbitrageValue   |-> buySideNonArbitrageValue.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroProgramTradingActivityPerInvestorMessage ==
    [ calculationTime            |-> [i \in 1 .. 6 |-> 0],
      investorCode               |-> [i \in 1 .. 4 |-> 0],
      sellSideArbitrageVolume    |-> [i \in 1 .. 15 |-> 0],
      sellSideArbitrageValue     |-> [i \in 1 .. 22 |-> 0],
      sellSideNonArbitrageVolume |-> [i \in 1 .. 15 |-> 0],
      sellSideNonArbitrageValue  |-> [i \in 1 .. 22 |-> 0],
      buySideArbitrageVolume     |-> [i \in 1 .. 15 |-> 0],
      buySideArbitrageValue      |-> [i \in 1 .. 22 |-> 0],
      buySideNonArbitrageVolume  |-> [i \in 1 .. 15 |-> 0],
      buySideNonArbitrageValue   |-> [i \in 1 .. 22 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Program Trading Activity Per Investor Message at zero, then each field in turn at the values it is checked at *)
CheckedProgramTradingActivityPerInvestorMessage ==
    { ZeroProgramTradingActivityPerInvestorMessage }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.calculationTime = one] : one \in Sample(6) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.investorCode = one] : one \in Sample(4) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.sellSideArbitrageVolume = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.sellSideArbitrageValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.sellSideNonArbitrageVolume = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.sellSideNonArbitrageValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.buySideArbitrageVolume = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.buySideArbitrageValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.buySideNonArbitrageVolume = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.buySideNonArbitrageValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingActivityPerInvestorMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Program Trading Information Per Issue Aggregated Information Message:   *)
(* 395 bytes                                                               *)
(***************************************************************************)

ProgramTradingInformationPerIssueAggregatedInformationMessage ==
    [ isinCode                                  : Sample(12),
      aDesignatedNumberForAnIssueFromKrx        : Sample(6),
      sellSideArbitrageTradingRemainingQuantity : Sample(15),
      buySideArbitrageTradingRemainingQuantity  : Sample(15),
      sellSideNonArbitrageRemainingQuantity     : Sample(15),
      buySideNonArbitrageRemainingQuantity      : Sample(15),
      sellSideArbitrageQuantity                 : Sample(15),
      buySideArbitrageQuantity                  : Sample(15),
      sellSideNonArbitrageQuantity              : Sample(15),
      buySideNonArbitrageQuantity               : Sample(15),
      arbitrageAskTrustTradingVolume            : Sample(10),
      arbitrageAskPrincipalTradingVolume        : Sample(10),
      arbitrageBidTrustTradingVolume            : Sample(10),
      arbitrageBidPrincipalTradingVolume        : Sample(10),
      nonArbitrageAskTrustTradingVolume         : Sample(10),
      nonArbitrageAskPrincipalTradingVolume     : Sample(10),
      nonArbitrageBidTrustTradingVolume         : Sample(10),
      nonArbitrageBidPrincipalTradingVolume     : Sample(10),
      arbitrageAskTrustTradingValue             : Sample(22),
      arbitrageAskPrincipalTradingValue         : Sample(22),
      arbitrageBidTrustTradingValue             : Sample(22),
      arbitrageBidPrincipalTradingValue         : Sample(22),
      nonArbitrageAskTrustTradingValue          : Sample(22),
      nonArbitrageAskPrincipalTradingValue      : Sample(22),
      nonArbitrageBidTrustTradingValue          : Sample(22),
      nonArbitrageBidPrincipalTradingValue      : Sample(22),
      endKeyword                                : Sample(1) ]

EncodeProgramTradingInformationPerIssueAggregatedInformationMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.sellSideArbitrageTradingRemainingQuantity
        \o message.buySideArbitrageTradingRemainingQuantity
        \o message.sellSideNonArbitrageRemainingQuantity
        \o message.buySideNonArbitrageRemainingQuantity
        \o message.sellSideArbitrageQuantity
        \o message.buySideArbitrageQuantity
        \o message.sellSideNonArbitrageQuantity
        \o message.buySideNonArbitrageQuantity
        \o message.arbitrageAskTrustTradingVolume
        \o message.arbitrageAskPrincipalTradingVolume
        \o message.arbitrageBidTrustTradingVolume
        \o message.arbitrageBidPrincipalTradingVolume
        \o message.nonArbitrageAskTrustTradingVolume
        \o message.nonArbitrageAskPrincipalTradingVolume
        \o message.nonArbitrageBidTrustTradingVolume
        \o message.nonArbitrageBidPrincipalTradingVolume
        \o message.arbitrageAskTrustTradingValue
        \o message.arbitrageAskPrincipalTradingValue
        \o message.arbitrageBidTrustTradingValue
        \o message.arbitrageBidPrincipalTradingValue
        \o message.nonArbitrageAskTrustTradingValue
        \o message.nonArbitrageAskPrincipalTradingValue
        \o message.nonArbitrageBidTrustTradingValue
        \o message.nonArbitrageBidPrincipalTradingValue
        \o message.endKeyword

DecodeProgramTradingInformationPerIssueAggregatedInformationMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET sellSideArbitrageTradingRemainingQuantity == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 15) IN IF ~sellSideArbitrageTradingRemainingQuantity.ok THEN Fail ELSE
    LET buySideArbitrageTradingRemainingQuantity == ReadBytes(sellSideArbitrageTradingRemainingQuantity.rest, 15) IN IF ~buySideArbitrageTradingRemainingQuantity.ok THEN Fail ELSE
    LET sellSideNonArbitrageRemainingQuantity == ReadBytes(buySideArbitrageTradingRemainingQuantity.rest, 15) IN IF ~sellSideNonArbitrageRemainingQuantity.ok THEN Fail ELSE
    LET buySideNonArbitrageRemainingQuantity == ReadBytes(sellSideNonArbitrageRemainingQuantity.rest, 15) IN IF ~buySideNonArbitrageRemainingQuantity.ok THEN Fail ELSE
    LET sellSideArbitrageQuantity == ReadBytes(buySideNonArbitrageRemainingQuantity.rest, 15) IN IF ~sellSideArbitrageQuantity.ok THEN Fail ELSE
    LET buySideArbitrageQuantity == ReadBytes(sellSideArbitrageQuantity.rest, 15) IN IF ~buySideArbitrageQuantity.ok THEN Fail ELSE
    LET sellSideNonArbitrageQuantity == ReadBytes(buySideArbitrageQuantity.rest, 15) IN IF ~sellSideNonArbitrageQuantity.ok THEN Fail ELSE
    LET buySideNonArbitrageQuantity == ReadBytes(sellSideNonArbitrageQuantity.rest, 15) IN IF ~buySideNonArbitrageQuantity.ok THEN Fail ELSE
    LET arbitrageAskTrustTradingVolume == ReadBytes(buySideNonArbitrageQuantity.rest, 10) IN IF ~arbitrageAskTrustTradingVolume.ok THEN Fail ELSE
    LET arbitrageAskPrincipalTradingVolume == ReadBytes(arbitrageAskTrustTradingVolume.rest, 10) IN IF ~arbitrageAskPrincipalTradingVolume.ok THEN Fail ELSE
    LET arbitrageBidTrustTradingVolume == ReadBytes(arbitrageAskPrincipalTradingVolume.rest, 10) IN IF ~arbitrageBidTrustTradingVolume.ok THEN Fail ELSE
    LET arbitrageBidPrincipalTradingVolume == ReadBytes(arbitrageBidTrustTradingVolume.rest, 10) IN IF ~arbitrageBidPrincipalTradingVolume.ok THEN Fail ELSE
    LET nonArbitrageAskTrustTradingVolume == ReadBytes(arbitrageBidPrincipalTradingVolume.rest, 10) IN IF ~nonArbitrageAskTrustTradingVolume.ok THEN Fail ELSE
    LET nonArbitrageAskPrincipalTradingVolume == ReadBytes(nonArbitrageAskTrustTradingVolume.rest, 10) IN IF ~nonArbitrageAskPrincipalTradingVolume.ok THEN Fail ELSE
    LET nonArbitrageBidTrustTradingVolume == ReadBytes(nonArbitrageAskPrincipalTradingVolume.rest, 10) IN IF ~nonArbitrageBidTrustTradingVolume.ok THEN Fail ELSE
    LET nonArbitrageBidPrincipalTradingVolume == ReadBytes(nonArbitrageBidTrustTradingVolume.rest, 10) IN IF ~nonArbitrageBidPrincipalTradingVolume.ok THEN Fail ELSE
    LET arbitrageAskTrustTradingValue == ReadBytes(nonArbitrageBidPrincipalTradingVolume.rest, 22) IN IF ~arbitrageAskTrustTradingValue.ok THEN Fail ELSE
    LET arbitrageAskPrincipalTradingValue == ReadBytes(arbitrageAskTrustTradingValue.rest, 22) IN IF ~arbitrageAskPrincipalTradingValue.ok THEN Fail ELSE
    LET arbitrageBidTrustTradingValue == ReadBytes(arbitrageAskPrincipalTradingValue.rest, 22) IN IF ~arbitrageBidTrustTradingValue.ok THEN Fail ELSE
    LET arbitrageBidPrincipalTradingValue == ReadBytes(arbitrageBidTrustTradingValue.rest, 22) IN IF ~arbitrageBidPrincipalTradingValue.ok THEN Fail ELSE
    LET nonArbitrageAskTrustTradingValue == ReadBytes(arbitrageBidPrincipalTradingValue.rest, 22) IN IF ~nonArbitrageAskTrustTradingValue.ok THEN Fail ELSE
    LET nonArbitrageAskPrincipalTradingValue == ReadBytes(nonArbitrageAskTrustTradingValue.rest, 22) IN IF ~nonArbitrageAskPrincipalTradingValue.ok THEN Fail ELSE
    LET nonArbitrageBidTrustTradingValue == ReadBytes(nonArbitrageAskPrincipalTradingValue.rest, 22) IN IF ~nonArbitrageBidTrustTradingValue.ok THEN Fail ELSE
    LET nonArbitrageBidPrincipalTradingValue == ReadBytes(nonArbitrageBidTrustTradingValue.rest, 22) IN IF ~nonArbitrageBidPrincipalTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(nonArbitrageBidPrincipalTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                                  |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx        |-> aDesignatedNumberForAnIssueFromKrx.value,
         sellSideArbitrageTradingRemainingQuantity |-> sellSideArbitrageTradingRemainingQuantity.value,
         buySideArbitrageTradingRemainingQuantity  |-> buySideArbitrageTradingRemainingQuantity.value,
         sellSideNonArbitrageRemainingQuantity     |-> sellSideNonArbitrageRemainingQuantity.value,
         buySideNonArbitrageRemainingQuantity      |-> buySideNonArbitrageRemainingQuantity.value,
         sellSideArbitrageQuantity                 |-> sellSideArbitrageQuantity.value,
         buySideArbitrageQuantity                  |-> buySideArbitrageQuantity.value,
         sellSideNonArbitrageQuantity              |-> sellSideNonArbitrageQuantity.value,
         buySideNonArbitrageQuantity               |-> buySideNonArbitrageQuantity.value,
         arbitrageAskTrustTradingVolume            |-> arbitrageAskTrustTradingVolume.value,
         arbitrageAskPrincipalTradingVolume        |-> arbitrageAskPrincipalTradingVolume.value,
         arbitrageBidTrustTradingVolume            |-> arbitrageBidTrustTradingVolume.value,
         arbitrageBidPrincipalTradingVolume        |-> arbitrageBidPrincipalTradingVolume.value,
         nonArbitrageAskTrustTradingVolume         |-> nonArbitrageAskTrustTradingVolume.value,
         nonArbitrageAskPrincipalTradingVolume     |-> nonArbitrageAskPrincipalTradingVolume.value,
         nonArbitrageBidTrustTradingVolume         |-> nonArbitrageBidTrustTradingVolume.value,
         nonArbitrageBidPrincipalTradingVolume     |-> nonArbitrageBidPrincipalTradingVolume.value,
         arbitrageAskTrustTradingValue             |-> arbitrageAskTrustTradingValue.value,
         arbitrageAskPrincipalTradingValue         |-> arbitrageAskPrincipalTradingValue.value,
         arbitrageBidTrustTradingValue             |-> arbitrageBidTrustTradingValue.value,
         arbitrageBidPrincipalTradingValue         |-> arbitrageBidPrincipalTradingValue.value,
         nonArbitrageAskTrustTradingValue          |-> nonArbitrageAskTrustTradingValue.value,
         nonArbitrageAskPrincipalTradingValue      |-> nonArbitrageAskPrincipalTradingValue.value,
         nonArbitrageBidTrustTradingValue          |-> nonArbitrageBidTrustTradingValue.value,
         nonArbitrageBidPrincipalTradingValue      |-> nonArbitrageBidPrincipalTradingValue.value,
         endKeyword                                |-> endKeyword.value ], endKeyword.rest)

ZeroProgramTradingInformationPerIssueAggregatedInformationMessage ==
    [ isinCode                                  |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx        |-> [i \in 1 .. 6 |-> 0],
      sellSideArbitrageTradingRemainingQuantity |-> [i \in 1 .. 15 |-> 0],
      buySideArbitrageTradingRemainingQuantity  |-> [i \in 1 .. 15 |-> 0],
      sellSideNonArbitrageRemainingQuantity     |-> [i \in 1 .. 15 |-> 0],
      buySideNonArbitrageRemainingQuantity      |-> [i \in 1 .. 15 |-> 0],
      sellSideArbitrageQuantity                 |-> [i \in 1 .. 15 |-> 0],
      buySideArbitrageQuantity                  |-> [i \in 1 .. 15 |-> 0],
      sellSideNonArbitrageQuantity              |-> [i \in 1 .. 15 |-> 0],
      buySideNonArbitrageQuantity               |-> [i \in 1 .. 15 |-> 0],
      arbitrageAskTrustTradingVolume            |-> [i \in 1 .. 10 |-> 0],
      arbitrageAskPrincipalTradingVolume        |-> [i \in 1 .. 10 |-> 0],
      arbitrageBidTrustTradingVolume            |-> [i \in 1 .. 10 |-> 0],
      arbitrageBidPrincipalTradingVolume        |-> [i \in 1 .. 10 |-> 0],
      nonArbitrageAskTrustTradingVolume         |-> [i \in 1 .. 10 |-> 0],
      nonArbitrageAskPrincipalTradingVolume     |-> [i \in 1 .. 10 |-> 0],
      nonArbitrageBidTrustTradingVolume         |-> [i \in 1 .. 10 |-> 0],
      nonArbitrageBidPrincipalTradingVolume     |-> [i \in 1 .. 10 |-> 0],
      arbitrageAskTrustTradingValue             |-> [i \in 1 .. 22 |-> 0],
      arbitrageAskPrincipalTradingValue         |-> [i \in 1 .. 22 |-> 0],
      arbitrageBidTrustTradingValue             |-> [i \in 1 .. 22 |-> 0],
      arbitrageBidPrincipalTradingValue         |-> [i \in 1 .. 22 |-> 0],
      nonArbitrageAskTrustTradingValue          |-> [i \in 1 .. 22 |-> 0],
      nonArbitrageAskPrincipalTradingValue      |-> [i \in 1 .. 22 |-> 0],
      nonArbitrageBidTrustTradingValue          |-> [i \in 1 .. 22 |-> 0],
      nonArbitrageBidPrincipalTradingValue      |-> [i \in 1 .. 22 |-> 0],
      endKeyword                                |-> [i \in 1 .. 1 |-> 0] ]

(* Program Trading Information Per Issue Aggregated Information Message at zero, then each field in turn at the values it is checked at *)
CheckedProgramTradingInformationPerIssueAggregatedInformationMessage ==
    { ZeroProgramTradingInformationPerIssueAggregatedInformationMessage }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.sellSideArbitrageTradingRemainingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.buySideArbitrageTradingRemainingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.sellSideNonArbitrageRemainingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.buySideNonArbitrageRemainingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.sellSideArbitrageQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.buySideArbitrageQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.sellSideNonArbitrageQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.buySideNonArbitrageQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.arbitrageAskTrustTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.arbitrageAskPrincipalTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.arbitrageBidTrustTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.arbitrageBidPrincipalTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.nonArbitrageAskTrustTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.nonArbitrageAskPrincipalTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.nonArbitrageBidTrustTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.nonArbitrageBidPrincipalTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.arbitrageAskTrustTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.arbitrageAskPrincipalTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.arbitrageBidTrustTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.arbitrageBidPrincipalTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.nonArbitrageAskTrustTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.nonArbitrageAskPrincipalTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.nonArbitrageBidTrustTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.nonArbitrageBidPrincipalTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationPerIssueAggregatedInformationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Program Trading Information Of Total Aggregated Information Message:    *)
(* 377 bytes                                                               *)
(***************************************************************************)

ProgramTradingInformationOfTotalAggregatedInformationMessage ==
    [ sellSideArbitrageTradingRemainingQuantity : Sample(15),
      buySideArbitrageTradingRemainingQuantity  : Sample(15),
      sellSideNonArbitrageRemainingQuantity     : Sample(15),
      buySideNonArbitrageRemainingQuantity      : Sample(15),
      sellSideArbitrageQuantity                 : Sample(15),
      buySideArbitrageQuantity                  : Sample(15),
      sellSideNonArbitrageQuantity              : Sample(15),
      buySideNonArbitrageQuantity               : Sample(15),
      arbitrageAskTrustTradingVolume            : Sample(10),
      arbitrageAskPrincipalTradingVolume        : Sample(10),
      arbitrageBidTrustTradingVolume            : Sample(10),
      arbitrageBidPrincipalTradingVolume        : Sample(10),
      nonArbitrageAskTrustTradingVolume         : Sample(10),
      nonArbitrageAskPrincipalTradingVolume     : Sample(10),
      nonArbitrageBidTrustTradingVolume         : Sample(10),
      nonArbitrageBidPrincipalTradingVolume     : Sample(10),
      arbitrageAskTrustTradingValue             : Sample(22),
      arbitrageAskPrincipalTradingValue         : Sample(22),
      arbitrageBidTrustTradingValue             : Sample(22),
      arbitrageBidPrincipalTradingValue         : Sample(22),
      nonArbitrageAskTrustTradingValue          : Sample(22),
      nonArbitrageAskPrincipalTradingValue      : Sample(22),
      nonArbitrageBidTrustTradingValue          : Sample(22),
      nonArbitrageBidPrincipalTradingValue      : Sample(22),
      endKeyword                                : Sample(1) ]

EncodeProgramTradingInformationOfTotalAggregatedInformationMessage(message) ==
    message.sellSideArbitrageTradingRemainingQuantity
        \o message.buySideArbitrageTradingRemainingQuantity
        \o message.sellSideNonArbitrageRemainingQuantity
        \o message.buySideNonArbitrageRemainingQuantity
        \o message.sellSideArbitrageQuantity
        \o message.buySideArbitrageQuantity
        \o message.sellSideNonArbitrageQuantity
        \o message.buySideNonArbitrageQuantity
        \o message.arbitrageAskTrustTradingVolume
        \o message.arbitrageAskPrincipalTradingVolume
        \o message.arbitrageBidTrustTradingVolume
        \o message.arbitrageBidPrincipalTradingVolume
        \o message.nonArbitrageAskTrustTradingVolume
        \o message.nonArbitrageAskPrincipalTradingVolume
        \o message.nonArbitrageBidTrustTradingVolume
        \o message.nonArbitrageBidPrincipalTradingVolume
        \o message.arbitrageAskTrustTradingValue
        \o message.arbitrageAskPrincipalTradingValue
        \o message.arbitrageBidTrustTradingValue
        \o message.arbitrageBidPrincipalTradingValue
        \o message.nonArbitrageAskTrustTradingValue
        \o message.nonArbitrageAskPrincipalTradingValue
        \o message.nonArbitrageBidTrustTradingValue
        \o message.nonArbitrageBidPrincipalTradingValue
        \o message.endKeyword

DecodeProgramTradingInformationOfTotalAggregatedInformationMessage(bytes) ==
    LET sellSideArbitrageTradingRemainingQuantity == ReadBytes(bytes, 15) IN IF ~sellSideArbitrageTradingRemainingQuantity.ok THEN Fail ELSE
    LET buySideArbitrageTradingRemainingQuantity == ReadBytes(sellSideArbitrageTradingRemainingQuantity.rest, 15) IN IF ~buySideArbitrageTradingRemainingQuantity.ok THEN Fail ELSE
    LET sellSideNonArbitrageRemainingQuantity == ReadBytes(buySideArbitrageTradingRemainingQuantity.rest, 15) IN IF ~sellSideNonArbitrageRemainingQuantity.ok THEN Fail ELSE
    LET buySideNonArbitrageRemainingQuantity == ReadBytes(sellSideNonArbitrageRemainingQuantity.rest, 15) IN IF ~buySideNonArbitrageRemainingQuantity.ok THEN Fail ELSE
    LET sellSideArbitrageQuantity == ReadBytes(buySideNonArbitrageRemainingQuantity.rest, 15) IN IF ~sellSideArbitrageQuantity.ok THEN Fail ELSE
    LET buySideArbitrageQuantity == ReadBytes(sellSideArbitrageQuantity.rest, 15) IN IF ~buySideArbitrageQuantity.ok THEN Fail ELSE
    LET sellSideNonArbitrageQuantity == ReadBytes(buySideArbitrageQuantity.rest, 15) IN IF ~sellSideNonArbitrageQuantity.ok THEN Fail ELSE
    LET buySideNonArbitrageQuantity == ReadBytes(sellSideNonArbitrageQuantity.rest, 15) IN IF ~buySideNonArbitrageQuantity.ok THEN Fail ELSE
    LET arbitrageAskTrustTradingVolume == ReadBytes(buySideNonArbitrageQuantity.rest, 10) IN IF ~arbitrageAskTrustTradingVolume.ok THEN Fail ELSE
    LET arbitrageAskPrincipalTradingVolume == ReadBytes(arbitrageAskTrustTradingVolume.rest, 10) IN IF ~arbitrageAskPrincipalTradingVolume.ok THEN Fail ELSE
    LET arbitrageBidTrustTradingVolume == ReadBytes(arbitrageAskPrincipalTradingVolume.rest, 10) IN IF ~arbitrageBidTrustTradingVolume.ok THEN Fail ELSE
    LET arbitrageBidPrincipalTradingVolume == ReadBytes(arbitrageBidTrustTradingVolume.rest, 10) IN IF ~arbitrageBidPrincipalTradingVolume.ok THEN Fail ELSE
    LET nonArbitrageAskTrustTradingVolume == ReadBytes(arbitrageBidPrincipalTradingVolume.rest, 10) IN IF ~nonArbitrageAskTrustTradingVolume.ok THEN Fail ELSE
    LET nonArbitrageAskPrincipalTradingVolume == ReadBytes(nonArbitrageAskTrustTradingVolume.rest, 10) IN IF ~nonArbitrageAskPrincipalTradingVolume.ok THEN Fail ELSE
    LET nonArbitrageBidTrustTradingVolume == ReadBytes(nonArbitrageAskPrincipalTradingVolume.rest, 10) IN IF ~nonArbitrageBidTrustTradingVolume.ok THEN Fail ELSE
    LET nonArbitrageBidPrincipalTradingVolume == ReadBytes(nonArbitrageBidTrustTradingVolume.rest, 10) IN IF ~nonArbitrageBidPrincipalTradingVolume.ok THEN Fail ELSE
    LET arbitrageAskTrustTradingValue == ReadBytes(nonArbitrageBidPrincipalTradingVolume.rest, 22) IN IF ~arbitrageAskTrustTradingValue.ok THEN Fail ELSE
    LET arbitrageAskPrincipalTradingValue == ReadBytes(arbitrageAskTrustTradingValue.rest, 22) IN IF ~arbitrageAskPrincipalTradingValue.ok THEN Fail ELSE
    LET arbitrageBidTrustTradingValue == ReadBytes(arbitrageAskPrincipalTradingValue.rest, 22) IN IF ~arbitrageBidTrustTradingValue.ok THEN Fail ELSE
    LET arbitrageBidPrincipalTradingValue == ReadBytes(arbitrageBidTrustTradingValue.rest, 22) IN IF ~arbitrageBidPrincipalTradingValue.ok THEN Fail ELSE
    LET nonArbitrageAskTrustTradingValue == ReadBytes(arbitrageBidPrincipalTradingValue.rest, 22) IN IF ~nonArbitrageAskTrustTradingValue.ok THEN Fail ELSE
    LET nonArbitrageAskPrincipalTradingValue == ReadBytes(nonArbitrageAskTrustTradingValue.rest, 22) IN IF ~nonArbitrageAskPrincipalTradingValue.ok THEN Fail ELSE
    LET nonArbitrageBidTrustTradingValue == ReadBytes(nonArbitrageAskPrincipalTradingValue.rest, 22) IN IF ~nonArbitrageBidTrustTradingValue.ok THEN Fail ELSE
    LET nonArbitrageBidPrincipalTradingValue == ReadBytes(nonArbitrageBidTrustTradingValue.rest, 22) IN IF ~nonArbitrageBidPrincipalTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(nonArbitrageBidPrincipalTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ sellSideArbitrageTradingRemainingQuantity |-> sellSideArbitrageTradingRemainingQuantity.value,
         buySideArbitrageTradingRemainingQuantity  |-> buySideArbitrageTradingRemainingQuantity.value,
         sellSideNonArbitrageRemainingQuantity     |-> sellSideNonArbitrageRemainingQuantity.value,
         buySideNonArbitrageRemainingQuantity      |-> buySideNonArbitrageRemainingQuantity.value,
         sellSideArbitrageQuantity                 |-> sellSideArbitrageQuantity.value,
         buySideArbitrageQuantity                  |-> buySideArbitrageQuantity.value,
         sellSideNonArbitrageQuantity              |-> sellSideNonArbitrageQuantity.value,
         buySideNonArbitrageQuantity               |-> buySideNonArbitrageQuantity.value,
         arbitrageAskTrustTradingVolume            |-> arbitrageAskTrustTradingVolume.value,
         arbitrageAskPrincipalTradingVolume        |-> arbitrageAskPrincipalTradingVolume.value,
         arbitrageBidTrustTradingVolume            |-> arbitrageBidTrustTradingVolume.value,
         arbitrageBidPrincipalTradingVolume        |-> arbitrageBidPrincipalTradingVolume.value,
         nonArbitrageAskTrustTradingVolume         |-> nonArbitrageAskTrustTradingVolume.value,
         nonArbitrageAskPrincipalTradingVolume     |-> nonArbitrageAskPrincipalTradingVolume.value,
         nonArbitrageBidTrustTradingVolume         |-> nonArbitrageBidTrustTradingVolume.value,
         nonArbitrageBidPrincipalTradingVolume     |-> nonArbitrageBidPrincipalTradingVolume.value,
         arbitrageAskTrustTradingValue             |-> arbitrageAskTrustTradingValue.value,
         arbitrageAskPrincipalTradingValue         |-> arbitrageAskPrincipalTradingValue.value,
         arbitrageBidTrustTradingValue             |-> arbitrageBidTrustTradingValue.value,
         arbitrageBidPrincipalTradingValue         |-> arbitrageBidPrincipalTradingValue.value,
         nonArbitrageAskTrustTradingValue          |-> nonArbitrageAskTrustTradingValue.value,
         nonArbitrageAskPrincipalTradingValue      |-> nonArbitrageAskPrincipalTradingValue.value,
         nonArbitrageBidTrustTradingValue          |-> nonArbitrageBidTrustTradingValue.value,
         nonArbitrageBidPrincipalTradingValue      |-> nonArbitrageBidPrincipalTradingValue.value,
         endKeyword                                |-> endKeyword.value ], endKeyword.rest)

ZeroProgramTradingInformationOfTotalAggregatedInformationMessage ==
    [ sellSideArbitrageTradingRemainingQuantity |-> [i \in 1 .. 15 |-> 0],
      buySideArbitrageTradingRemainingQuantity  |-> [i \in 1 .. 15 |-> 0],
      sellSideNonArbitrageRemainingQuantity     |-> [i \in 1 .. 15 |-> 0],
      buySideNonArbitrageRemainingQuantity      |-> [i \in 1 .. 15 |-> 0],
      sellSideArbitrageQuantity                 |-> [i \in 1 .. 15 |-> 0],
      buySideArbitrageQuantity                  |-> [i \in 1 .. 15 |-> 0],
      sellSideNonArbitrageQuantity              |-> [i \in 1 .. 15 |-> 0],
      buySideNonArbitrageQuantity               |-> [i \in 1 .. 15 |-> 0],
      arbitrageAskTrustTradingVolume            |-> [i \in 1 .. 10 |-> 0],
      arbitrageAskPrincipalTradingVolume        |-> [i \in 1 .. 10 |-> 0],
      arbitrageBidTrustTradingVolume            |-> [i \in 1 .. 10 |-> 0],
      arbitrageBidPrincipalTradingVolume        |-> [i \in 1 .. 10 |-> 0],
      nonArbitrageAskTrustTradingVolume         |-> [i \in 1 .. 10 |-> 0],
      nonArbitrageAskPrincipalTradingVolume     |-> [i \in 1 .. 10 |-> 0],
      nonArbitrageBidTrustTradingVolume         |-> [i \in 1 .. 10 |-> 0],
      nonArbitrageBidPrincipalTradingVolume     |-> [i \in 1 .. 10 |-> 0],
      arbitrageAskTrustTradingValue             |-> [i \in 1 .. 22 |-> 0],
      arbitrageAskPrincipalTradingValue         |-> [i \in 1 .. 22 |-> 0],
      arbitrageBidTrustTradingValue             |-> [i \in 1 .. 22 |-> 0],
      arbitrageBidPrincipalTradingValue         |-> [i \in 1 .. 22 |-> 0],
      nonArbitrageAskTrustTradingValue          |-> [i \in 1 .. 22 |-> 0],
      nonArbitrageAskPrincipalTradingValue      |-> [i \in 1 .. 22 |-> 0],
      nonArbitrageBidTrustTradingValue          |-> [i \in 1 .. 22 |-> 0],
      nonArbitrageBidPrincipalTradingValue      |-> [i \in 1 .. 22 |-> 0],
      endKeyword                                |-> [i \in 1 .. 1 |-> 0] ]

(* Program Trading Information Of Total Aggregated Information Message at zero, then each field in turn at the values it is checked at *)
CheckedProgramTradingInformationOfTotalAggregatedInformationMessage ==
    { ZeroProgramTradingInformationOfTotalAggregatedInformationMessage }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.sellSideArbitrageTradingRemainingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.buySideArbitrageTradingRemainingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.sellSideNonArbitrageRemainingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.buySideNonArbitrageRemainingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.sellSideArbitrageQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.buySideArbitrageQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.sellSideNonArbitrageQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.buySideNonArbitrageQuantity = one] : one \in Sample(15) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.arbitrageAskTrustTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.arbitrageAskPrincipalTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.arbitrageBidTrustTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.arbitrageBidPrincipalTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.nonArbitrageAskTrustTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.nonArbitrageAskPrincipalTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.nonArbitrageBidTrustTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.nonArbitrageBidPrincipalTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.arbitrageAskTrustTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.arbitrageAskPrincipalTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.arbitrageBidTrustTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.arbitrageBidPrincipalTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.nonArbitrageAskTrustTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.nonArbitrageAskPrincipalTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.nonArbitrageBidTrustTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.nonArbitrageBidPrincipalTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroProgramTradingInformationOfTotalAggregatedInformationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Market Operation Schedule Message: 78 bytes                             *)
(***************************************************************************)

MarketOperationScheduleMessage ==
    [ marketOperationProductId                     : Sample(3),
      boardId                                      : Sample(2),
      boardEventId                                 : Sample(3),
      startTimeOfABoardEvent                       : Sample(9),
      boardEventGroupCode                          : Sample(5),
      sessionStartEndCode                          : Sample(2),
      sessionId                                    : Sample(2),
      isinCode                                     : Sample(12),
      isinCodeOfACommonStock                       : Sample(12),
      productId                                    : Sample(11),
      tradingHaltReasonCode                        : Sample(3),
      tradingHaltTypeCode                          : Sample(1),
      stepApplied                                  : Sample(2),
      priceLimitRangeExpansionForBaseIssueTypeCode : Sample(1),
      expectedTimeOfExpandingPriceLimitRange       : Sample(9),
      endKeyword                                   : Sample(1) ]

EncodeMarketOperationScheduleMessage(message) ==
    message.marketOperationProductId
        \o message.boardId
        \o message.boardEventId
        \o message.startTimeOfABoardEvent
        \o message.boardEventGroupCode
        \o message.sessionStartEndCode
        \o message.sessionId
        \o message.isinCode
        \o message.isinCodeOfACommonStock
        \o message.productId
        \o message.tradingHaltReasonCode
        \o message.tradingHaltTypeCode
        \o message.stepApplied
        \o message.priceLimitRangeExpansionForBaseIssueTypeCode
        \o message.expectedTimeOfExpandingPriceLimitRange
        \o message.endKeyword

DecodeMarketOperationScheduleMessage(bytes) ==
    LET marketOperationProductId == ReadBytes(bytes, 3) IN IF ~marketOperationProductId.ok THEN Fail ELSE
    LET boardId == ReadBytes(marketOperationProductId.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET boardEventId == ReadBytes(boardId.rest, 3) IN IF ~boardEventId.ok THEN Fail ELSE
    LET startTimeOfABoardEvent == ReadBytes(boardEventId.rest, 9) IN IF ~startTimeOfABoardEvent.ok THEN Fail ELSE
    LET boardEventGroupCode == ReadBytes(startTimeOfABoardEvent.rest, 5) IN IF ~boardEventGroupCode.ok THEN Fail ELSE
    LET sessionStartEndCode == ReadBytes(boardEventGroupCode.rest, 2) IN IF ~sessionStartEndCode.ok THEN Fail ELSE
    LET sessionId == ReadBytes(sessionStartEndCode.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET isinCodeOfACommonStock == ReadBytes(isinCode.rest, 12) IN IF ~isinCodeOfACommonStock.ok THEN Fail ELSE
    LET productId == ReadBytes(isinCodeOfACommonStock.rest, 11) IN IF ~productId.ok THEN Fail ELSE
    LET tradingHaltReasonCode == ReadBytes(productId.rest, 3) IN IF ~tradingHaltReasonCode.ok THEN Fail ELSE
    LET tradingHaltTypeCode == ReadBytes(tradingHaltReasonCode.rest, 1) IN IF ~tradingHaltTypeCode.ok THEN Fail ELSE
    LET stepApplied == ReadBytes(tradingHaltTypeCode.rest, 2) IN IF ~stepApplied.ok THEN Fail ELSE
    LET priceLimitRangeExpansionForBaseIssueTypeCode == ReadBytes(stepApplied.rest, 1) IN IF ~priceLimitRangeExpansionForBaseIssueTypeCode.ok THEN Fail ELSE
    LET expectedTimeOfExpandingPriceLimitRange == ReadBytes(priceLimitRangeExpansionForBaseIssueTypeCode.rest, 9) IN IF ~expectedTimeOfExpandingPriceLimitRange.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(expectedTimeOfExpandingPriceLimitRange.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ marketOperationProductId                     |-> marketOperationProductId.value,
         boardId                                      |-> boardId.value,
         boardEventId                                 |-> boardEventId.value,
         startTimeOfABoardEvent                       |-> startTimeOfABoardEvent.value,
         boardEventGroupCode                          |-> boardEventGroupCode.value,
         sessionStartEndCode                          |-> sessionStartEndCode.value,
         sessionId                                    |-> sessionId.value,
         isinCode                                     |-> isinCode.value,
         isinCodeOfACommonStock                       |-> isinCodeOfACommonStock.value,
         productId                                    |-> productId.value,
         tradingHaltReasonCode                        |-> tradingHaltReasonCode.value,
         tradingHaltTypeCode                          |-> tradingHaltTypeCode.value,
         stepApplied                                  |-> stepApplied.value,
         priceLimitRangeExpansionForBaseIssueTypeCode |-> priceLimitRangeExpansionForBaseIssueTypeCode.value,
         expectedTimeOfExpandingPriceLimitRange       |-> expectedTimeOfExpandingPriceLimitRange.value,
         endKeyword                                   |-> endKeyword.value ], endKeyword.rest)

ZeroMarketOperationScheduleMessage ==
    [ marketOperationProductId                     |-> [i \in 1 .. 3 |-> 0],
      boardId                                      |-> [i \in 1 .. 2 |-> 0],
      boardEventId                                 |-> [i \in 1 .. 3 |-> 0],
      startTimeOfABoardEvent                       |-> [i \in 1 .. 9 |-> 0],
      boardEventGroupCode                          |-> [i \in 1 .. 5 |-> 0],
      sessionStartEndCode                          |-> [i \in 1 .. 2 |-> 0],
      sessionId                                    |-> [i \in 1 .. 2 |-> 0],
      isinCode                                     |-> [i \in 1 .. 12 |-> 0],
      isinCodeOfACommonStock                       |-> [i \in 1 .. 12 |-> 0],
      productId                                    |-> [i \in 1 .. 11 |-> 0],
      tradingHaltReasonCode                        |-> [i \in 1 .. 3 |-> 0],
      tradingHaltTypeCode                          |-> [i \in 1 .. 1 |-> 0],
      stepApplied                                  |-> [i \in 1 .. 2 |-> 0],
      priceLimitRangeExpansionForBaseIssueTypeCode |-> [i \in 1 .. 1 |-> 0],
      expectedTimeOfExpandingPriceLimitRange       |-> [i \in 1 .. 9 |-> 0],
      endKeyword                                   |-> [i \in 1 .. 1 |-> 0] ]

(* Market Operation Schedule Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketOperationScheduleMessage ==
    { ZeroMarketOperationScheduleMessage }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.marketOperationProductId = one] : one \in Sample(3) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.boardEventId = one] : one \in Sample(3) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.startTimeOfABoardEvent = one] : one \in Sample(9) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.boardEventGroupCode = one] : one \in Sample(5) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.sessionStartEndCode = one] : one \in Sample(2) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.isinCodeOfACommonStock = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.productId = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.tradingHaltReasonCode = one] : one \in Sample(3) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.tradingHaltTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.stepApplied = one] : one \in Sample(2) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.priceLimitRangeExpansionForBaseIssueTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.expectedTimeOfExpandingPriceLimitRange = one] : one \in Sample(9) }
        \cup { [ZeroMarketOperationScheduleMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Member Firm Imposing Lifting Sanctions Message: 41 bytes                *)
(***************************************************************************)

MemberFirmImposingLiftingSanctionsMessage ==
    [ isinCode                           : Sample(12),
      aDesignatedNumberForAnIssueFromKrx : Sample(6),
      disclosingDataTypeCode             : Sample(3),
      disclosureTime                     : Sample(9),
      memberNumber                       : Sample(5),
      memberFirmTrustPrincipalTypeCode   : Sample(5),
      endKeyword                         : Sample(1) ]

EncodeMemberFirmImposingLiftingSanctionsMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.disclosingDataTypeCode
        \o message.disclosureTime
        \o message.memberNumber
        \o message.memberFirmTrustPrincipalTypeCode
        \o message.endKeyword

DecodeMemberFirmImposingLiftingSanctionsMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET disclosingDataTypeCode == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 3) IN IF ~disclosingDataTypeCode.ok THEN Fail ELSE
    LET disclosureTime == ReadBytes(disclosingDataTypeCode.rest, 9) IN IF ~disclosureTime.ok THEN Fail ELSE
    LET memberNumber == ReadBytes(disclosureTime.rest, 5) IN IF ~memberNumber.ok THEN Fail ELSE
    LET memberFirmTrustPrincipalTypeCode == ReadBytes(memberNumber.rest, 5) IN IF ~memberFirmTrustPrincipalTypeCode.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(memberFirmTrustPrincipalTypeCode.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                           |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx |-> aDesignatedNumberForAnIssueFromKrx.value,
         disclosingDataTypeCode             |-> disclosingDataTypeCode.value,
         disclosureTime                     |-> disclosureTime.value,
         memberNumber                       |-> memberNumber.value,
         memberFirmTrustPrincipalTypeCode   |-> memberFirmTrustPrincipalTypeCode.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroMemberFirmImposingLiftingSanctionsMessage ==
    [ isinCode                           |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx |-> [i \in 1 .. 6 |-> 0],
      disclosingDataTypeCode             |-> [i \in 1 .. 3 |-> 0],
      disclosureTime                     |-> [i \in 1 .. 9 |-> 0],
      memberNumber                       |-> [i \in 1 .. 5 |-> 0],
      memberFirmTrustPrincipalTypeCode   |-> [i \in 1 .. 5 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* Member Firm Imposing Lifting Sanctions Message at zero, then each field in turn at the values it is checked at *)
CheckedMemberFirmImposingLiftingSanctionsMessage ==
    { ZeroMemberFirmImposingLiftingSanctionsMessage }
        \cup { [ZeroMemberFirmImposingLiftingSanctionsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroMemberFirmImposingLiftingSanctionsMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroMemberFirmImposingLiftingSanctionsMessage EXCEPT !.disclosingDataTypeCode = one] : one \in Sample(3) }
        \cup { [ZeroMemberFirmImposingLiftingSanctionsMessage EXCEPT !.disclosureTime = one] : one \in Sample(9) }
        \cup { [ZeroMemberFirmImposingLiftingSanctionsMessage EXCEPT !.memberNumber = one] : one \in Sample(5) }
        \cup { [ZeroMemberFirmImposingLiftingSanctionsMessage EXCEPT !.memberFirmTrustPrincipalTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroMemberFirmImposingLiftingSanctionsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Top Five Traders Activities Message: 409 bytes                          *)
(***************************************************************************)

TopFiveTradersActivitiesMessage ==
    [ isinCode                           : Sample(12),
      aDesignatedNumberForAnIssueFromKrx : Sample(6),
      memberNumber1ForAsk                : Sample(5),
      askTradingVolume1                  : Sample(12),
      askTradingValue1                   : Sample(22),
      memberNumber1ForBid                : Sample(5),
      bidTradingVolume1                  : Sample(12),
      bidTradingValue1                   : Sample(22),
      memberNumber2ForAsk                : Sample(5),
      askTradingVolume2                  : Sample(12),
      askTradingValue2                   : Sample(22),
      memberNumber2ForBid                : Sample(5),
      bidTradingVolume2                  : Sample(12),
      bidTradingValue2                   : Sample(22),
      memberNumber3ForAsk                : Sample(5),
      askTradingVolume3                  : Sample(12),
      askTradingValue3                   : Sample(22),
      memberNumber3ForBid                : Sample(5),
      bidTradingVolume3                  : Sample(12),
      bidTradingValue3                   : Sample(22),
      memberNumber4ForAsk                : Sample(5),
      askTradingVolume4                  : Sample(12),
      askTradingValue4                   : Sample(22),
      memberNumber4ForBid                : Sample(5),
      bidTradingVolume4                  : Sample(12),
      bidTradingValue4                   : Sample(22),
      memberNumber5ForAsk                : Sample(5),
      askTradingVolume5                  : Sample(12),
      askTradingValue5                   : Sample(22),
      memberNumber5ForBid                : Sample(5),
      bidTradingVolume5                  : Sample(12),
      bidTradingValue5                   : Sample(22),
      endKeyword                         : Sample(1) ]

EncodeTopFiveTradersActivitiesMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.memberNumber1ForAsk
        \o message.askTradingVolume1
        \o message.askTradingValue1
        \o message.memberNumber1ForBid
        \o message.bidTradingVolume1
        \o message.bidTradingValue1
        \o message.memberNumber2ForAsk
        \o message.askTradingVolume2
        \o message.askTradingValue2
        \o message.memberNumber2ForBid
        \o message.bidTradingVolume2
        \o message.bidTradingValue2
        \o message.memberNumber3ForAsk
        \o message.askTradingVolume3
        \o message.askTradingValue3
        \o message.memberNumber3ForBid
        \o message.bidTradingVolume3
        \o message.bidTradingValue3
        \o message.memberNumber4ForAsk
        \o message.askTradingVolume4
        \o message.askTradingValue4
        \o message.memberNumber4ForBid
        \o message.bidTradingVolume4
        \o message.bidTradingValue4
        \o message.memberNumber5ForAsk
        \o message.askTradingVolume5
        \o message.askTradingValue5
        \o message.memberNumber5ForBid
        \o message.bidTradingVolume5
        \o message.bidTradingValue5
        \o message.endKeyword

DecodeTopFiveTradersActivitiesMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET memberNumber1ForAsk == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 5) IN IF ~memberNumber1ForAsk.ok THEN Fail ELSE
    LET askTradingVolume1 == ReadBytes(memberNumber1ForAsk.rest, 12) IN IF ~askTradingVolume1.ok THEN Fail ELSE
    LET askTradingValue1 == ReadBytes(askTradingVolume1.rest, 22) IN IF ~askTradingValue1.ok THEN Fail ELSE
    LET memberNumber1ForBid == ReadBytes(askTradingValue1.rest, 5) IN IF ~memberNumber1ForBid.ok THEN Fail ELSE
    LET bidTradingVolume1 == ReadBytes(memberNumber1ForBid.rest, 12) IN IF ~bidTradingVolume1.ok THEN Fail ELSE
    LET bidTradingValue1 == ReadBytes(bidTradingVolume1.rest, 22) IN IF ~bidTradingValue1.ok THEN Fail ELSE
    LET memberNumber2ForAsk == ReadBytes(bidTradingValue1.rest, 5) IN IF ~memberNumber2ForAsk.ok THEN Fail ELSE
    LET askTradingVolume2 == ReadBytes(memberNumber2ForAsk.rest, 12) IN IF ~askTradingVolume2.ok THEN Fail ELSE
    LET askTradingValue2 == ReadBytes(askTradingVolume2.rest, 22) IN IF ~askTradingValue2.ok THEN Fail ELSE
    LET memberNumber2ForBid == ReadBytes(askTradingValue2.rest, 5) IN IF ~memberNumber2ForBid.ok THEN Fail ELSE
    LET bidTradingVolume2 == ReadBytes(memberNumber2ForBid.rest, 12) IN IF ~bidTradingVolume2.ok THEN Fail ELSE
    LET bidTradingValue2 == ReadBytes(bidTradingVolume2.rest, 22) IN IF ~bidTradingValue2.ok THEN Fail ELSE
    LET memberNumber3ForAsk == ReadBytes(bidTradingValue2.rest, 5) IN IF ~memberNumber3ForAsk.ok THEN Fail ELSE
    LET askTradingVolume3 == ReadBytes(memberNumber3ForAsk.rest, 12) IN IF ~askTradingVolume3.ok THEN Fail ELSE
    LET askTradingValue3 == ReadBytes(askTradingVolume3.rest, 22) IN IF ~askTradingValue3.ok THEN Fail ELSE
    LET memberNumber3ForBid == ReadBytes(askTradingValue3.rest, 5) IN IF ~memberNumber3ForBid.ok THEN Fail ELSE
    LET bidTradingVolume3 == ReadBytes(memberNumber3ForBid.rest, 12) IN IF ~bidTradingVolume3.ok THEN Fail ELSE
    LET bidTradingValue3 == ReadBytes(bidTradingVolume3.rest, 22) IN IF ~bidTradingValue3.ok THEN Fail ELSE
    LET memberNumber4ForAsk == ReadBytes(bidTradingValue3.rest, 5) IN IF ~memberNumber4ForAsk.ok THEN Fail ELSE
    LET askTradingVolume4 == ReadBytes(memberNumber4ForAsk.rest, 12) IN IF ~askTradingVolume4.ok THEN Fail ELSE
    LET askTradingValue4 == ReadBytes(askTradingVolume4.rest, 22) IN IF ~askTradingValue4.ok THEN Fail ELSE
    LET memberNumber4ForBid == ReadBytes(askTradingValue4.rest, 5) IN IF ~memberNumber4ForBid.ok THEN Fail ELSE
    LET bidTradingVolume4 == ReadBytes(memberNumber4ForBid.rest, 12) IN IF ~bidTradingVolume4.ok THEN Fail ELSE
    LET bidTradingValue4 == ReadBytes(bidTradingVolume4.rest, 22) IN IF ~bidTradingValue4.ok THEN Fail ELSE
    LET memberNumber5ForAsk == ReadBytes(bidTradingValue4.rest, 5) IN IF ~memberNumber5ForAsk.ok THEN Fail ELSE
    LET askTradingVolume5 == ReadBytes(memberNumber5ForAsk.rest, 12) IN IF ~askTradingVolume5.ok THEN Fail ELSE
    LET askTradingValue5 == ReadBytes(askTradingVolume5.rest, 22) IN IF ~askTradingValue5.ok THEN Fail ELSE
    LET memberNumber5ForBid == ReadBytes(askTradingValue5.rest, 5) IN IF ~memberNumber5ForBid.ok THEN Fail ELSE
    LET bidTradingVolume5 == ReadBytes(memberNumber5ForBid.rest, 12) IN IF ~bidTradingVolume5.ok THEN Fail ELSE
    LET bidTradingValue5 == ReadBytes(bidTradingVolume5.rest, 22) IN IF ~bidTradingValue5.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(bidTradingValue5.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                           |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx |-> aDesignatedNumberForAnIssueFromKrx.value,
         memberNumber1ForAsk                |-> memberNumber1ForAsk.value,
         askTradingVolume1                  |-> askTradingVolume1.value,
         askTradingValue1                   |-> askTradingValue1.value,
         memberNumber1ForBid                |-> memberNumber1ForBid.value,
         bidTradingVolume1                  |-> bidTradingVolume1.value,
         bidTradingValue1                   |-> bidTradingValue1.value,
         memberNumber2ForAsk                |-> memberNumber2ForAsk.value,
         askTradingVolume2                  |-> askTradingVolume2.value,
         askTradingValue2                   |-> askTradingValue2.value,
         memberNumber2ForBid                |-> memberNumber2ForBid.value,
         bidTradingVolume2                  |-> bidTradingVolume2.value,
         bidTradingValue2                   |-> bidTradingValue2.value,
         memberNumber3ForAsk                |-> memberNumber3ForAsk.value,
         askTradingVolume3                  |-> askTradingVolume3.value,
         askTradingValue3                   |-> askTradingValue3.value,
         memberNumber3ForBid                |-> memberNumber3ForBid.value,
         bidTradingVolume3                  |-> bidTradingVolume3.value,
         bidTradingValue3                   |-> bidTradingValue3.value,
         memberNumber4ForAsk                |-> memberNumber4ForAsk.value,
         askTradingVolume4                  |-> askTradingVolume4.value,
         askTradingValue4                   |-> askTradingValue4.value,
         memberNumber4ForBid                |-> memberNumber4ForBid.value,
         bidTradingVolume4                  |-> bidTradingVolume4.value,
         bidTradingValue4                   |-> bidTradingValue4.value,
         memberNumber5ForAsk                |-> memberNumber5ForAsk.value,
         askTradingVolume5                  |-> askTradingVolume5.value,
         askTradingValue5                   |-> askTradingValue5.value,
         memberNumber5ForBid                |-> memberNumber5ForBid.value,
         bidTradingVolume5                  |-> bidTradingVolume5.value,
         bidTradingValue5                   |-> bidTradingValue5.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroTopFiveTradersActivitiesMessage ==
    [ isinCode                           |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx |-> [i \in 1 .. 6 |-> 0],
      memberNumber1ForAsk                |-> [i \in 1 .. 5 |-> 0],
      askTradingVolume1                  |-> [i \in 1 .. 12 |-> 0],
      askTradingValue1                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber1ForBid                |-> [i \in 1 .. 5 |-> 0],
      bidTradingVolume1                  |-> [i \in 1 .. 12 |-> 0],
      bidTradingValue1                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber2ForAsk                |-> [i \in 1 .. 5 |-> 0],
      askTradingVolume2                  |-> [i \in 1 .. 12 |-> 0],
      askTradingValue2                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber2ForBid                |-> [i \in 1 .. 5 |-> 0],
      bidTradingVolume2                  |-> [i \in 1 .. 12 |-> 0],
      bidTradingValue2                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber3ForAsk                |-> [i \in 1 .. 5 |-> 0],
      askTradingVolume3                  |-> [i \in 1 .. 12 |-> 0],
      askTradingValue3                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber3ForBid                |-> [i \in 1 .. 5 |-> 0],
      bidTradingVolume3                  |-> [i \in 1 .. 12 |-> 0],
      bidTradingValue3                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber4ForAsk                |-> [i \in 1 .. 5 |-> 0],
      askTradingVolume4                  |-> [i \in 1 .. 12 |-> 0],
      askTradingValue4                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber4ForBid                |-> [i \in 1 .. 5 |-> 0],
      bidTradingVolume4                  |-> [i \in 1 .. 12 |-> 0],
      bidTradingValue4                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber5ForAsk                |-> [i \in 1 .. 5 |-> 0],
      askTradingVolume5                  |-> [i \in 1 .. 12 |-> 0],
      askTradingValue5                   |-> [i \in 1 .. 22 |-> 0],
      memberNumber5ForBid                |-> [i \in 1 .. 5 |-> 0],
      bidTradingVolume5                  |-> [i \in 1 .. 12 |-> 0],
      bidTradingValue5                   |-> [i \in 1 .. 22 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* Top Five Traders Activities Message at zero, then each field in turn at the values it is checked at *)
CheckedTopFiveTradersActivitiesMessage ==
    { ZeroTopFiveTradersActivitiesMessage }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber1ForAsk = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingVolume1 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingValue1 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber1ForBid = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingVolume1 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingValue1 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber2ForAsk = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingVolume2 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingValue2 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber2ForBid = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingVolume2 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingValue2 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber3ForAsk = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingVolume3 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingValue3 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber3ForBid = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingVolume3 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingValue3 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber4ForAsk = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingVolume4 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingValue4 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber4ForBid = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingVolume4 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingValue4 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber5ForAsk = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingVolume5 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.askTradingValue5 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.memberNumber5ForBid = one] : one \in Sample(5) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingVolume5 = one] : one \in Sample(12) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.bidTradingValue5 = one] : one \in Sample(22) }
        \cup { [ZeroTopFiveTradersActivitiesMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Equities Batch Data Message: 649 bytes                                  *)
(***************************************************************************)

EquitiesBatchDataMessage ==
    [ messageSequenceNumber                                  : Sample(8),
      totalNumberOfInstrumentsOfTheContract                  : Sample(6),
      businessDate                                           : Sample(8),
      isinCode                                               : Sample(12),
      aDesignatedNumberForAnIssueFromKrx                     : Sample(6),
      abbreviatedIssueCode                                   : Sample(9),
      abbreviatedIssueName                                   : Sample(40),
      abbreviatedIssueNameInEn                               : Sample(40),
      groupNumber                                            : Sample(5),
      marketOperationProductId                               : Sample(3),
      securityGroupId                                        : Sample(2),
      unitTrading                                            : Sample(1),
      rightsTypeCode                                         : Sample(2),
      parValueTypeCode                                       : Sample(2),
      anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice : Sample(1),
      reevaluationReasonCode                                 : Sample(2),
      basePriceChange                                        : Sample(1),
      randomEndTriggerCode                                   : Sample(1),
      marketAlert                                            : Sample(1),
      marketAlertTypeCode                                    : Sample(2),
      koreaCorporateGovernanceStockPriceIndexKogi            : Sample(1),
      issueForAdministration                                 : Sample(1),
      unfaithfulDisclosure                                   : Sample(1),
      backDoorListing                                        : Sample(1),
      tradingHalt                                            : Sample(1),
      industryId                                             : Sample(10),
      smallMediumSizedBusiness                               : Sample(1),
      sectionTypeCode                                        : Sample(1),
      investmentInstitutionTypeCode                          : Sample(1),
      basePrice                                              : Sample(11),
      yesterdaysClosingPriceTypeCodeKrx                      : Sample(1),
      yesterdaysClosingPriceKrx                              : Sample(11),
      yesterdaysAccumulatedTradingAmount                     : Sample(12),
      yesterdaysAccumulatedTradingValue                      : Sample(22),
      upperLimitPrice                                        : Sample(11),
      lowerLimitPrice                                        : Sample(11),
      substitutePriceOfSecurities                            : Sample(11),
      parValue                                               : Sample(11),
      issuingPrice                                           : Sample(11),
      listingDate                                            : Sample(8),
      numberOfListedShares                                   : Sample(16),
      liquidationTrade                                       : Sample(1),
      theEstablishmentDate                                   : Sample(8),
      maturityDate                                           : Sample(8),
      exercisingPeriod                                       : Sample(8),
      expirationDateForRight                                 : Sample(8),
      exercisePriceOfElwOrBw                                 : Sample(13),
      capital                                                : Sample(22),
      creditOrderPossibility                                 : Sample(1),
      limitOrderPermissionTypeCode                           : Sample(5),
      marketPriceOrderPermissionTypeCode                     : Sample(5),
      conditionedOrderPermissionTypeCode                     : Sample(5),
      bestFavorableOrderPermissionTypeCode                   : Sample(5),
      firstBestOrderPermissionType                           : Sample(5),
      midPriceOrderPermissionTypeCode                        : Sample(5),
      stopLimitPriceOrderPermissionTypeCode                  : Sample(5),
      capitalIncreaseTypeCode                                : Sample(2),
      otherStockTypeCode                                     : Sample(1),
      nationalStock                                          : Sample(1),
      appraisedPrice                                         : Sample(11),
      lowestOrderPrice                                       : Sample(11),
      highestOrderPrice                                      : Sample(11),
      unitOfVolumeInMainBoard                                : Sample(11),
      lotSizeAfterHoursTrading                               : Sample(11),
      reiTsTypeCode                                          : Sample(1),
      targetStockIsinCode                                    : Sample(12),
      currencyIsoCode                                        : Sample(3),
      countryCode                                            : Sample(3),
      marketMakingPossibility                                : Sample(1),
      closingPriceTradingPossibilityInTheAfterHours          : Sample(1),
      closingPriceTradingInThePreOpeningMarket               : Sample(1),
      blockTradingInThePreOpeningMarket                      : Sample(1),
      basketTradingInThePreOpeningMarket                     : Sample(1),
      announcementOfEstimatedTradingPrice                    : Sample(1),
      shortSelling                                           : Sample(1),
      etfTrackingDifference                                  : Sample(13),
      regs                                                   : Sample(1),
      spac                                                   : Sample(1),
      taxTypeCode                                            : Sample(1),
      appraisalRatioOfSubstitutePrice                        : Sample(13),
      investmentCautionIssue                                 : Sample(1),
      delistingDate                                          : Sample(8),
      shortTermOverheatIssueTypeCode                         : Sample(1),
      etfReplicationMethodsTypeCode                          : Sample(1),
      expirationDate                                         : Sample(8),
      distributionTypeCode                                   : Sample(2),
      calculationOfRedemptionPriceStartDate                  : Sample(8),
      calculationOfRedemptionPriceEndDate                    : Sample(8),
      etpProductTypeCode                                     : Sample(1),
      indexCalculationInstitutionTypeCode                    : Sample(2),
      indexMarketClassificationId                            : Sample(6),
      indexSequenceNumber                                    : Sample(3),
      trackingIndexLeverageInverseTypeCode                   : Sample(2),
      referenceIndexLeverageInverseTypeCode                  : Sample(2),
      indexAssetClassificationId1                            : Sample(6),
      indexAssetClassificationId2                            : Sample(6),
      ipoUnderwriterMemberNumber                             : Sample(5),
      lpOrder                                                : Sample(1),
      lowLiquidity                                           : Sample(1),
      abnormalRise                                           : Sample(1),
      upperLimitQuantity                                     : Sample(23),
      investmentPrecautionIssue                              : Sample(1),
      preferredStocksWithLesserShares                        : Sample(1),
      spacMerger                                             : Sample(1),
      segmentTypeCode                                        : Sample(1),
      afterMarketPossibility                                 : Sample(1),
      choiceOnCompetitiveTrading                             : Sample(1),
      limitOnCompetitiveTradingVolume                        : Sample(1),
      occurrenceOfReasonsProhibitingCompetitiveTrading       : Sample(1),
      approvalOnCompetitiveTrading                           : Sample(1),
      approvalOnNegotiationTrading                           : Sample(1),
      yesterdaysClosingPriceTypeCodeNxt                      : Sample(1),
      yesterdaysClosingPriceNxt                              : Sample(11),
      competitionBoardTradePermissionCode                    : Sample(5),
      negotiationPossibleOrNotBeforeMainMarket               : Sample(1),
      endKeyword                                             : Sample(1) ]

EncodeEquitiesBatchDataMessage(message) ==
    message.messageSequenceNumber
        \o message.totalNumberOfInstrumentsOfTheContract
        \o message.businessDate
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.abbreviatedIssueCode
        \o message.abbreviatedIssueName
        \o message.abbreviatedIssueNameInEn
        \o message.groupNumber
        \o message.marketOperationProductId
        \o message.securityGroupId
        \o message.unitTrading
        \o message.rightsTypeCode
        \o message.parValueTypeCode
        \o message.anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice
        \o message.reevaluationReasonCode
        \o message.basePriceChange
        \o message.randomEndTriggerCode
        \o message.marketAlert
        \o message.marketAlertTypeCode
        \o message.koreaCorporateGovernanceStockPriceIndexKogi
        \o message.issueForAdministration
        \o message.unfaithfulDisclosure
        \o message.backDoorListing
        \o message.tradingHalt
        \o message.industryId
        \o message.smallMediumSizedBusiness
        \o message.sectionTypeCode
        \o message.investmentInstitutionTypeCode
        \o message.basePrice
        \o message.yesterdaysClosingPriceTypeCodeKrx
        \o message.yesterdaysClosingPriceKrx
        \o message.yesterdaysAccumulatedTradingAmount
        \o message.yesterdaysAccumulatedTradingValue
        \o message.upperLimitPrice
        \o message.lowerLimitPrice
        \o message.substitutePriceOfSecurities
        \o message.parValue
        \o message.issuingPrice
        \o message.listingDate
        \o message.numberOfListedShares
        \o message.liquidationTrade
        \o message.theEstablishmentDate
        \o message.maturityDate
        \o message.exercisingPeriod
        \o message.expirationDateForRight
        \o message.exercisePriceOfElwOrBw
        \o message.capital
        \o message.creditOrderPossibility
        \o message.limitOrderPermissionTypeCode
        \o message.marketPriceOrderPermissionTypeCode
        \o message.conditionedOrderPermissionTypeCode
        \o message.bestFavorableOrderPermissionTypeCode
        \o message.firstBestOrderPermissionType
        \o message.midPriceOrderPermissionTypeCode
        \o message.stopLimitPriceOrderPermissionTypeCode
        \o message.capitalIncreaseTypeCode
        \o message.otherStockTypeCode
        \o message.nationalStock
        \o message.appraisedPrice
        \o message.lowestOrderPrice
        \o message.highestOrderPrice
        \o message.unitOfVolumeInMainBoard
        \o message.lotSizeAfterHoursTrading
        \o message.reiTsTypeCode
        \o message.targetStockIsinCode
        \o message.currencyIsoCode
        \o message.countryCode
        \o message.marketMakingPossibility
        \o message.closingPriceTradingPossibilityInTheAfterHours
        \o message.closingPriceTradingInThePreOpeningMarket
        \o message.blockTradingInThePreOpeningMarket
        \o message.basketTradingInThePreOpeningMarket
        \o message.announcementOfEstimatedTradingPrice
        \o message.shortSelling
        \o message.etfTrackingDifference
        \o message.regs
        \o message.spac
        \o message.taxTypeCode
        \o message.appraisalRatioOfSubstitutePrice
        \o message.investmentCautionIssue
        \o message.delistingDate
        \o message.shortTermOverheatIssueTypeCode
        \o message.etfReplicationMethodsTypeCode
        \o message.expirationDate
        \o message.distributionTypeCode
        \o message.calculationOfRedemptionPriceStartDate
        \o message.calculationOfRedemptionPriceEndDate
        \o message.etpProductTypeCode
        \o message.indexCalculationInstitutionTypeCode
        \o message.indexMarketClassificationId
        \o message.indexSequenceNumber
        \o message.trackingIndexLeverageInverseTypeCode
        \o message.referenceIndexLeverageInverseTypeCode
        \o message.indexAssetClassificationId1
        \o message.indexAssetClassificationId2
        \o message.ipoUnderwriterMemberNumber
        \o message.lpOrder
        \o message.lowLiquidity
        \o message.abnormalRise
        \o message.upperLimitQuantity
        \o message.investmentPrecautionIssue
        \o message.preferredStocksWithLesserShares
        \o message.spacMerger
        \o message.segmentTypeCode
        \o message.afterMarketPossibility
        \o message.choiceOnCompetitiveTrading
        \o message.limitOnCompetitiveTradingVolume
        \o message.occurrenceOfReasonsProhibitingCompetitiveTrading
        \o message.approvalOnCompetitiveTrading
        \o message.approvalOnNegotiationTrading
        \o message.yesterdaysClosingPriceTypeCodeNxt
        \o message.yesterdaysClosingPriceNxt
        \o message.competitionBoardTradePermissionCode
        \o message.negotiationPossibleOrNotBeforeMainMarket
        \o message.endKeyword

DecodeEquitiesBatchDataMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET totalNumberOfInstrumentsOfTheContract == ReadBytes(messageSequenceNumber.rest, 6) IN IF ~totalNumberOfInstrumentsOfTheContract.ok THEN Fail ELSE
    LET businessDate == ReadBytes(totalNumberOfInstrumentsOfTheContract.rest, 8) IN IF ~businessDate.ok THEN Fail ELSE
    LET isinCode == ReadBytes(businessDate.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET abbreviatedIssueCode == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 9) IN IF ~abbreviatedIssueCode.ok THEN Fail ELSE
    LET abbreviatedIssueName == ReadBytes(abbreviatedIssueCode.rest, 40) IN IF ~abbreviatedIssueName.ok THEN Fail ELSE
    LET abbreviatedIssueNameInEn == ReadBytes(abbreviatedIssueName.rest, 40) IN IF ~abbreviatedIssueNameInEn.ok THEN Fail ELSE
    LET groupNumber == ReadBytes(abbreviatedIssueNameInEn.rest, 5) IN IF ~groupNumber.ok THEN Fail ELSE
    LET marketOperationProductId == ReadBytes(groupNumber.rest, 3) IN IF ~marketOperationProductId.ok THEN Fail ELSE
    LET securityGroupId == ReadBytes(marketOperationProductId.rest, 2) IN IF ~securityGroupId.ok THEN Fail ELSE
    LET unitTrading == ReadBytes(securityGroupId.rest, 1) IN IF ~unitTrading.ok THEN Fail ELSE
    LET rightsTypeCode == ReadBytes(unitTrading.rest, 2) IN IF ~rightsTypeCode.ok THEN Fail ELSE
    LET parValueTypeCode == ReadBytes(rightsTypeCode.rest, 2) IN IF ~parValueTypeCode.ok THEN Fail ELSE
    LET anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice == ReadBytes(parValueTypeCode.rest, 1) IN IF ~anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice.ok THEN Fail ELSE
    LET reevaluationReasonCode == ReadBytes(anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice.rest, 2) IN IF ~reevaluationReasonCode.ok THEN Fail ELSE
    LET basePriceChange == ReadBytes(reevaluationReasonCode.rest, 1) IN IF ~basePriceChange.ok THEN Fail ELSE
    LET randomEndTriggerCode == ReadBytes(basePriceChange.rest, 1) IN IF ~randomEndTriggerCode.ok THEN Fail ELSE
    LET marketAlert == ReadBytes(randomEndTriggerCode.rest, 1) IN IF ~marketAlert.ok THEN Fail ELSE
    LET marketAlertTypeCode == ReadBytes(marketAlert.rest, 2) IN IF ~marketAlertTypeCode.ok THEN Fail ELSE
    LET koreaCorporateGovernanceStockPriceIndexKogi == ReadBytes(marketAlertTypeCode.rest, 1) IN IF ~koreaCorporateGovernanceStockPriceIndexKogi.ok THEN Fail ELSE
    LET issueForAdministration == ReadBytes(koreaCorporateGovernanceStockPriceIndexKogi.rest, 1) IN IF ~issueForAdministration.ok THEN Fail ELSE
    LET unfaithfulDisclosure == ReadBytes(issueForAdministration.rest, 1) IN IF ~unfaithfulDisclosure.ok THEN Fail ELSE
    LET backDoorListing == ReadBytes(unfaithfulDisclosure.rest, 1) IN IF ~backDoorListing.ok THEN Fail ELSE
    LET tradingHalt == ReadBytes(backDoorListing.rest, 1) IN IF ~tradingHalt.ok THEN Fail ELSE
    LET industryId == ReadBytes(tradingHalt.rest, 10) IN IF ~industryId.ok THEN Fail ELSE
    LET smallMediumSizedBusiness == ReadBytes(industryId.rest, 1) IN IF ~smallMediumSizedBusiness.ok THEN Fail ELSE
    LET sectionTypeCode == ReadBytes(smallMediumSizedBusiness.rest, 1) IN IF ~sectionTypeCode.ok THEN Fail ELSE
    LET investmentInstitutionTypeCode == ReadBytes(sectionTypeCode.rest, 1) IN IF ~investmentInstitutionTypeCode.ok THEN Fail ELSE
    LET basePrice == ReadBytes(investmentInstitutionTypeCode.rest, 11) IN IF ~basePrice.ok THEN Fail ELSE
    LET yesterdaysClosingPriceTypeCodeKrx == ReadBytes(basePrice.rest, 1) IN IF ~yesterdaysClosingPriceTypeCodeKrx.ok THEN Fail ELSE
    LET yesterdaysClosingPriceKrx == ReadBytes(yesterdaysClosingPriceTypeCodeKrx.rest, 11) IN IF ~yesterdaysClosingPriceKrx.ok THEN Fail ELSE
    LET yesterdaysAccumulatedTradingAmount == ReadBytes(yesterdaysClosingPriceKrx.rest, 12) IN IF ~yesterdaysAccumulatedTradingAmount.ok THEN Fail ELSE
    LET yesterdaysAccumulatedTradingValue == ReadBytes(yesterdaysAccumulatedTradingAmount.rest, 22) IN IF ~yesterdaysAccumulatedTradingValue.ok THEN Fail ELSE
    LET upperLimitPrice == ReadBytes(yesterdaysAccumulatedTradingValue.rest, 11) IN IF ~upperLimitPrice.ok THEN Fail ELSE
    LET lowerLimitPrice == ReadBytes(upperLimitPrice.rest, 11) IN IF ~lowerLimitPrice.ok THEN Fail ELSE
    LET substitutePriceOfSecurities == ReadBytes(lowerLimitPrice.rest, 11) IN IF ~substitutePriceOfSecurities.ok THEN Fail ELSE
    LET parValue == ReadBytes(substitutePriceOfSecurities.rest, 11) IN IF ~parValue.ok THEN Fail ELSE
    LET issuingPrice == ReadBytes(parValue.rest, 11) IN IF ~issuingPrice.ok THEN Fail ELSE
    LET listingDate == ReadBytes(issuingPrice.rest, 8) IN IF ~listingDate.ok THEN Fail ELSE
    LET numberOfListedShares == ReadBytes(listingDate.rest, 16) IN IF ~numberOfListedShares.ok THEN Fail ELSE
    LET liquidationTrade == ReadBytes(numberOfListedShares.rest, 1) IN IF ~liquidationTrade.ok THEN Fail ELSE
    LET theEstablishmentDate == ReadBytes(liquidationTrade.rest, 8) IN IF ~theEstablishmentDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(theEstablishmentDate.rest, 8) IN IF ~maturityDate.ok THEN Fail ELSE
    LET exercisingPeriod == ReadBytes(maturityDate.rest, 8) IN IF ~exercisingPeriod.ok THEN Fail ELSE
    LET expirationDateForRight == ReadBytes(exercisingPeriod.rest, 8) IN IF ~expirationDateForRight.ok THEN Fail ELSE
    LET exercisePriceOfElwOrBw == ReadBytes(expirationDateForRight.rest, 13) IN IF ~exercisePriceOfElwOrBw.ok THEN Fail ELSE
    LET capital == ReadBytes(exercisePriceOfElwOrBw.rest, 22) IN IF ~capital.ok THEN Fail ELSE
    LET creditOrderPossibility == ReadBytes(capital.rest, 1) IN IF ~creditOrderPossibility.ok THEN Fail ELSE
    LET limitOrderPermissionTypeCode == ReadBytes(creditOrderPossibility.rest, 5) IN IF ~limitOrderPermissionTypeCode.ok THEN Fail ELSE
    LET marketPriceOrderPermissionTypeCode == ReadBytes(limitOrderPermissionTypeCode.rest, 5) IN IF ~marketPriceOrderPermissionTypeCode.ok THEN Fail ELSE
    LET conditionedOrderPermissionTypeCode == ReadBytes(marketPriceOrderPermissionTypeCode.rest, 5) IN IF ~conditionedOrderPermissionTypeCode.ok THEN Fail ELSE
    LET bestFavorableOrderPermissionTypeCode == ReadBytes(conditionedOrderPermissionTypeCode.rest, 5) IN IF ~bestFavorableOrderPermissionTypeCode.ok THEN Fail ELSE
    LET firstBestOrderPermissionType == ReadBytes(bestFavorableOrderPermissionTypeCode.rest, 5) IN IF ~firstBestOrderPermissionType.ok THEN Fail ELSE
    LET midPriceOrderPermissionTypeCode == ReadBytes(firstBestOrderPermissionType.rest, 5) IN IF ~midPriceOrderPermissionTypeCode.ok THEN Fail ELSE
    LET stopLimitPriceOrderPermissionTypeCode == ReadBytes(midPriceOrderPermissionTypeCode.rest, 5) IN IF ~stopLimitPriceOrderPermissionTypeCode.ok THEN Fail ELSE
    LET capitalIncreaseTypeCode == ReadBytes(stopLimitPriceOrderPermissionTypeCode.rest, 2) IN IF ~capitalIncreaseTypeCode.ok THEN Fail ELSE
    LET otherStockTypeCode == ReadBytes(capitalIncreaseTypeCode.rest, 1) IN IF ~otherStockTypeCode.ok THEN Fail ELSE
    LET nationalStock == ReadBytes(otherStockTypeCode.rest, 1) IN IF ~nationalStock.ok THEN Fail ELSE
    LET appraisedPrice == ReadBytes(nationalStock.rest, 11) IN IF ~appraisedPrice.ok THEN Fail ELSE
    LET lowestOrderPrice == ReadBytes(appraisedPrice.rest, 11) IN IF ~lowestOrderPrice.ok THEN Fail ELSE
    LET highestOrderPrice == ReadBytes(lowestOrderPrice.rest, 11) IN IF ~highestOrderPrice.ok THEN Fail ELSE
    LET unitOfVolumeInMainBoard == ReadBytes(highestOrderPrice.rest, 11) IN IF ~unitOfVolumeInMainBoard.ok THEN Fail ELSE
    LET lotSizeAfterHoursTrading == ReadBytes(unitOfVolumeInMainBoard.rest, 11) IN IF ~lotSizeAfterHoursTrading.ok THEN Fail ELSE
    LET reiTsTypeCode == ReadBytes(lotSizeAfterHoursTrading.rest, 1) IN IF ~reiTsTypeCode.ok THEN Fail ELSE
    LET targetStockIsinCode == ReadBytes(reiTsTypeCode.rest, 12) IN IF ~targetStockIsinCode.ok THEN Fail ELSE
    LET currencyIsoCode == ReadBytes(targetStockIsinCode.rest, 3) IN IF ~currencyIsoCode.ok THEN Fail ELSE
    LET countryCode == ReadBytes(currencyIsoCode.rest, 3) IN IF ~countryCode.ok THEN Fail ELSE
    LET marketMakingPossibility == ReadBytes(countryCode.rest, 1) IN IF ~marketMakingPossibility.ok THEN Fail ELSE
    LET closingPriceTradingPossibilityInTheAfterHours == ReadBytes(marketMakingPossibility.rest, 1) IN IF ~closingPriceTradingPossibilityInTheAfterHours.ok THEN Fail ELSE
    LET closingPriceTradingInThePreOpeningMarket == ReadBytes(closingPriceTradingPossibilityInTheAfterHours.rest, 1) IN IF ~closingPriceTradingInThePreOpeningMarket.ok THEN Fail ELSE
    LET blockTradingInThePreOpeningMarket == ReadBytes(closingPriceTradingInThePreOpeningMarket.rest, 1) IN IF ~blockTradingInThePreOpeningMarket.ok THEN Fail ELSE
    LET basketTradingInThePreOpeningMarket == ReadBytes(blockTradingInThePreOpeningMarket.rest, 1) IN IF ~basketTradingInThePreOpeningMarket.ok THEN Fail ELSE
    LET announcementOfEstimatedTradingPrice == ReadBytes(basketTradingInThePreOpeningMarket.rest, 1) IN IF ~announcementOfEstimatedTradingPrice.ok THEN Fail ELSE
    LET shortSelling == ReadBytes(announcementOfEstimatedTradingPrice.rest, 1) IN IF ~shortSelling.ok THEN Fail ELSE
    LET etfTrackingDifference == ReadBytes(shortSelling.rest, 13) IN IF ~etfTrackingDifference.ok THEN Fail ELSE
    LET regs == ReadBytes(etfTrackingDifference.rest, 1) IN IF ~regs.ok THEN Fail ELSE
    LET spac == ReadBytes(regs.rest, 1) IN IF ~spac.ok THEN Fail ELSE
    LET taxTypeCode == ReadBytes(spac.rest, 1) IN IF ~taxTypeCode.ok THEN Fail ELSE
    LET appraisalRatioOfSubstitutePrice == ReadBytes(taxTypeCode.rest, 13) IN IF ~appraisalRatioOfSubstitutePrice.ok THEN Fail ELSE
    LET investmentCautionIssue == ReadBytes(appraisalRatioOfSubstitutePrice.rest, 1) IN IF ~investmentCautionIssue.ok THEN Fail ELSE
    LET delistingDate == ReadBytes(investmentCautionIssue.rest, 8) IN IF ~delistingDate.ok THEN Fail ELSE
    LET shortTermOverheatIssueTypeCode == ReadBytes(delistingDate.rest, 1) IN IF ~shortTermOverheatIssueTypeCode.ok THEN Fail ELSE
    LET etfReplicationMethodsTypeCode == ReadBytes(shortTermOverheatIssueTypeCode.rest, 1) IN IF ~etfReplicationMethodsTypeCode.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(etfReplicationMethodsTypeCode.rest, 8) IN IF ~expirationDate.ok THEN Fail ELSE
    LET distributionTypeCode == ReadBytes(expirationDate.rest, 2) IN IF ~distributionTypeCode.ok THEN Fail ELSE
    LET calculationOfRedemptionPriceStartDate == ReadBytes(distributionTypeCode.rest, 8) IN IF ~calculationOfRedemptionPriceStartDate.ok THEN Fail ELSE
    LET calculationOfRedemptionPriceEndDate == ReadBytes(calculationOfRedemptionPriceStartDate.rest, 8) IN IF ~calculationOfRedemptionPriceEndDate.ok THEN Fail ELSE
    LET etpProductTypeCode == ReadBytes(calculationOfRedemptionPriceEndDate.rest, 1) IN IF ~etpProductTypeCode.ok THEN Fail ELSE
    LET indexCalculationInstitutionTypeCode == ReadBytes(etpProductTypeCode.rest, 2) IN IF ~indexCalculationInstitutionTypeCode.ok THEN Fail ELSE
    LET indexMarketClassificationId == ReadBytes(indexCalculationInstitutionTypeCode.rest, 6) IN IF ~indexMarketClassificationId.ok THEN Fail ELSE
    LET indexSequenceNumber == ReadBytes(indexMarketClassificationId.rest, 3) IN IF ~indexSequenceNumber.ok THEN Fail ELSE
    LET trackingIndexLeverageInverseTypeCode == ReadBytes(indexSequenceNumber.rest, 2) IN IF ~trackingIndexLeverageInverseTypeCode.ok THEN Fail ELSE
    LET referenceIndexLeverageInverseTypeCode == ReadBytes(trackingIndexLeverageInverseTypeCode.rest, 2) IN IF ~referenceIndexLeverageInverseTypeCode.ok THEN Fail ELSE
    LET indexAssetClassificationId1 == ReadBytes(referenceIndexLeverageInverseTypeCode.rest, 6) IN IF ~indexAssetClassificationId1.ok THEN Fail ELSE
    LET indexAssetClassificationId2 == ReadBytes(indexAssetClassificationId1.rest, 6) IN IF ~indexAssetClassificationId2.ok THEN Fail ELSE
    LET ipoUnderwriterMemberNumber == ReadBytes(indexAssetClassificationId2.rest, 5) IN IF ~ipoUnderwriterMemberNumber.ok THEN Fail ELSE
    LET lpOrder == ReadBytes(ipoUnderwriterMemberNumber.rest, 1) IN IF ~lpOrder.ok THEN Fail ELSE
    LET lowLiquidity == ReadBytes(lpOrder.rest, 1) IN IF ~lowLiquidity.ok THEN Fail ELSE
    LET abnormalRise == ReadBytes(lowLiquidity.rest, 1) IN IF ~abnormalRise.ok THEN Fail ELSE
    LET upperLimitQuantity == ReadBytes(abnormalRise.rest, 23) IN IF ~upperLimitQuantity.ok THEN Fail ELSE
    LET investmentPrecautionIssue == ReadBytes(upperLimitQuantity.rest, 1) IN IF ~investmentPrecautionIssue.ok THEN Fail ELSE
    LET preferredStocksWithLesserShares == ReadBytes(investmentPrecautionIssue.rest, 1) IN IF ~preferredStocksWithLesserShares.ok THEN Fail ELSE
    LET spacMerger == ReadBytes(preferredStocksWithLesserShares.rest, 1) IN IF ~spacMerger.ok THEN Fail ELSE
    LET segmentTypeCode == ReadBytes(spacMerger.rest, 1) IN IF ~segmentTypeCode.ok THEN Fail ELSE
    LET afterMarketPossibility == ReadBytes(segmentTypeCode.rest, 1) IN IF ~afterMarketPossibility.ok THEN Fail ELSE
    LET choiceOnCompetitiveTrading == ReadBytes(afterMarketPossibility.rest, 1) IN IF ~choiceOnCompetitiveTrading.ok THEN Fail ELSE
    LET limitOnCompetitiveTradingVolume == ReadBytes(choiceOnCompetitiveTrading.rest, 1) IN IF ~limitOnCompetitiveTradingVolume.ok THEN Fail ELSE
    LET occurrenceOfReasonsProhibitingCompetitiveTrading == ReadBytes(limitOnCompetitiveTradingVolume.rest, 1) IN IF ~occurrenceOfReasonsProhibitingCompetitiveTrading.ok THEN Fail ELSE
    LET approvalOnCompetitiveTrading == ReadBytes(occurrenceOfReasonsProhibitingCompetitiveTrading.rest, 1) IN IF ~approvalOnCompetitiveTrading.ok THEN Fail ELSE
    LET approvalOnNegotiationTrading == ReadBytes(approvalOnCompetitiveTrading.rest, 1) IN IF ~approvalOnNegotiationTrading.ok THEN Fail ELSE
    LET yesterdaysClosingPriceTypeCodeNxt == ReadBytes(approvalOnNegotiationTrading.rest, 1) IN IF ~yesterdaysClosingPriceTypeCodeNxt.ok THEN Fail ELSE
    LET yesterdaysClosingPriceNxt == ReadBytes(yesterdaysClosingPriceTypeCodeNxt.rest, 11) IN IF ~yesterdaysClosingPriceNxt.ok THEN Fail ELSE
    LET competitionBoardTradePermissionCode == ReadBytes(yesterdaysClosingPriceNxt.rest, 5) IN IF ~competitionBoardTradePermissionCode.ok THEN Fail ELSE
    LET negotiationPossibleOrNotBeforeMainMarket == ReadBytes(competitionBoardTradePermissionCode.rest, 1) IN IF ~negotiationPossibleOrNotBeforeMainMarket.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(negotiationPossibleOrNotBeforeMainMarket.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber                                  |-> messageSequenceNumber.value,
         totalNumberOfInstrumentsOfTheContract                  |-> totalNumberOfInstrumentsOfTheContract.value,
         businessDate                                           |-> businessDate.value,
         isinCode                                               |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx                     |-> aDesignatedNumberForAnIssueFromKrx.value,
         abbreviatedIssueCode                                   |-> abbreviatedIssueCode.value,
         abbreviatedIssueName                                   |-> abbreviatedIssueName.value,
         abbreviatedIssueNameInEn                               |-> abbreviatedIssueNameInEn.value,
         groupNumber                                            |-> groupNumber.value,
         marketOperationProductId                               |-> marketOperationProductId.value,
         securityGroupId                                        |-> securityGroupId.value,
         unitTrading                                            |-> unitTrading.value,
         rightsTypeCode                                         |-> rightsTypeCode.value,
         parValueTypeCode                                       |-> parValueTypeCode.value,
         anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice |-> anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice.value,
         reevaluationReasonCode                                 |-> reevaluationReasonCode.value,
         basePriceChange                                        |-> basePriceChange.value,
         randomEndTriggerCode                                   |-> randomEndTriggerCode.value,
         marketAlert                                            |-> marketAlert.value,
         marketAlertTypeCode                                    |-> marketAlertTypeCode.value,
         koreaCorporateGovernanceStockPriceIndexKogi            |-> koreaCorporateGovernanceStockPriceIndexKogi.value,
         issueForAdministration                                 |-> issueForAdministration.value,
         unfaithfulDisclosure                                   |-> unfaithfulDisclosure.value,
         backDoorListing                                        |-> backDoorListing.value,
         tradingHalt                                            |-> tradingHalt.value,
         industryId                                             |-> industryId.value,
         smallMediumSizedBusiness                               |-> smallMediumSizedBusiness.value,
         sectionTypeCode                                        |-> sectionTypeCode.value,
         investmentInstitutionTypeCode                          |-> investmentInstitutionTypeCode.value,
         basePrice                                              |-> basePrice.value,
         yesterdaysClosingPriceTypeCodeKrx                      |-> yesterdaysClosingPriceTypeCodeKrx.value,
         yesterdaysClosingPriceKrx                              |-> yesterdaysClosingPriceKrx.value,
         yesterdaysAccumulatedTradingAmount                     |-> yesterdaysAccumulatedTradingAmount.value,
         yesterdaysAccumulatedTradingValue                      |-> yesterdaysAccumulatedTradingValue.value,
         upperLimitPrice                                        |-> upperLimitPrice.value,
         lowerLimitPrice                                        |-> lowerLimitPrice.value,
         substitutePriceOfSecurities                            |-> substitutePriceOfSecurities.value,
         parValue                                               |-> parValue.value,
         issuingPrice                                           |-> issuingPrice.value,
         listingDate                                            |-> listingDate.value,
         numberOfListedShares                                   |-> numberOfListedShares.value,
         liquidationTrade                                       |-> liquidationTrade.value,
         theEstablishmentDate                                   |-> theEstablishmentDate.value,
         maturityDate                                           |-> maturityDate.value,
         exercisingPeriod                                       |-> exercisingPeriod.value,
         expirationDateForRight                                 |-> expirationDateForRight.value,
         exercisePriceOfElwOrBw                                 |-> exercisePriceOfElwOrBw.value,
         capital                                                |-> capital.value,
         creditOrderPossibility                                 |-> creditOrderPossibility.value,
         limitOrderPermissionTypeCode                           |-> limitOrderPermissionTypeCode.value,
         marketPriceOrderPermissionTypeCode                     |-> marketPriceOrderPermissionTypeCode.value,
         conditionedOrderPermissionTypeCode                     |-> conditionedOrderPermissionTypeCode.value,
         bestFavorableOrderPermissionTypeCode                   |-> bestFavorableOrderPermissionTypeCode.value,
         firstBestOrderPermissionType                           |-> firstBestOrderPermissionType.value,
         midPriceOrderPermissionTypeCode                        |-> midPriceOrderPermissionTypeCode.value,
         stopLimitPriceOrderPermissionTypeCode                  |-> stopLimitPriceOrderPermissionTypeCode.value,
         capitalIncreaseTypeCode                                |-> capitalIncreaseTypeCode.value,
         otherStockTypeCode                                     |-> otherStockTypeCode.value,
         nationalStock                                          |-> nationalStock.value,
         appraisedPrice                                         |-> appraisedPrice.value,
         lowestOrderPrice                                       |-> lowestOrderPrice.value,
         highestOrderPrice                                      |-> highestOrderPrice.value,
         unitOfVolumeInMainBoard                                |-> unitOfVolumeInMainBoard.value,
         lotSizeAfterHoursTrading                               |-> lotSizeAfterHoursTrading.value,
         reiTsTypeCode                                          |-> reiTsTypeCode.value,
         targetStockIsinCode                                    |-> targetStockIsinCode.value,
         currencyIsoCode                                        |-> currencyIsoCode.value,
         countryCode                                            |-> countryCode.value,
         marketMakingPossibility                                |-> marketMakingPossibility.value,
         closingPriceTradingPossibilityInTheAfterHours          |-> closingPriceTradingPossibilityInTheAfterHours.value,
         closingPriceTradingInThePreOpeningMarket               |-> closingPriceTradingInThePreOpeningMarket.value,
         blockTradingInThePreOpeningMarket                      |-> blockTradingInThePreOpeningMarket.value,
         basketTradingInThePreOpeningMarket                     |-> basketTradingInThePreOpeningMarket.value,
         announcementOfEstimatedTradingPrice                    |-> announcementOfEstimatedTradingPrice.value,
         shortSelling                                           |-> shortSelling.value,
         etfTrackingDifference                                  |-> etfTrackingDifference.value,
         regs                                                   |-> regs.value,
         spac                                                   |-> spac.value,
         taxTypeCode                                            |-> taxTypeCode.value,
         appraisalRatioOfSubstitutePrice                        |-> appraisalRatioOfSubstitutePrice.value,
         investmentCautionIssue                                 |-> investmentCautionIssue.value,
         delistingDate                                          |-> delistingDate.value,
         shortTermOverheatIssueTypeCode                         |-> shortTermOverheatIssueTypeCode.value,
         etfReplicationMethodsTypeCode                          |-> etfReplicationMethodsTypeCode.value,
         expirationDate                                         |-> expirationDate.value,
         distributionTypeCode                                   |-> distributionTypeCode.value,
         calculationOfRedemptionPriceStartDate                  |-> calculationOfRedemptionPriceStartDate.value,
         calculationOfRedemptionPriceEndDate                    |-> calculationOfRedemptionPriceEndDate.value,
         etpProductTypeCode                                     |-> etpProductTypeCode.value,
         indexCalculationInstitutionTypeCode                    |-> indexCalculationInstitutionTypeCode.value,
         indexMarketClassificationId                            |-> indexMarketClassificationId.value,
         indexSequenceNumber                                    |-> indexSequenceNumber.value,
         trackingIndexLeverageInverseTypeCode                   |-> trackingIndexLeverageInverseTypeCode.value,
         referenceIndexLeverageInverseTypeCode                  |-> referenceIndexLeverageInverseTypeCode.value,
         indexAssetClassificationId1                            |-> indexAssetClassificationId1.value,
         indexAssetClassificationId2                            |-> indexAssetClassificationId2.value,
         ipoUnderwriterMemberNumber                             |-> ipoUnderwriterMemberNumber.value,
         lpOrder                                                |-> lpOrder.value,
         lowLiquidity                                           |-> lowLiquidity.value,
         abnormalRise                                           |-> abnormalRise.value,
         upperLimitQuantity                                     |-> upperLimitQuantity.value,
         investmentPrecautionIssue                              |-> investmentPrecautionIssue.value,
         preferredStocksWithLesserShares                        |-> preferredStocksWithLesserShares.value,
         spacMerger                                             |-> spacMerger.value,
         segmentTypeCode                                        |-> segmentTypeCode.value,
         afterMarketPossibility                                 |-> afterMarketPossibility.value,
         choiceOnCompetitiveTrading                             |-> choiceOnCompetitiveTrading.value,
         limitOnCompetitiveTradingVolume                        |-> limitOnCompetitiveTradingVolume.value,
         occurrenceOfReasonsProhibitingCompetitiveTrading       |-> occurrenceOfReasonsProhibitingCompetitiveTrading.value,
         approvalOnCompetitiveTrading                           |-> approvalOnCompetitiveTrading.value,
         approvalOnNegotiationTrading                           |-> approvalOnNegotiationTrading.value,
         yesterdaysClosingPriceTypeCodeNxt                      |-> yesterdaysClosingPriceTypeCodeNxt.value,
         yesterdaysClosingPriceNxt                              |-> yesterdaysClosingPriceNxt.value,
         competitionBoardTradePermissionCode                    |-> competitionBoardTradePermissionCode.value,
         negotiationPossibleOrNotBeforeMainMarket               |-> negotiationPossibleOrNotBeforeMainMarket.value,
         endKeyword                                             |-> endKeyword.value ], endKeyword.rest)

ZeroEquitiesBatchDataMessage ==
    [ messageSequenceNumber                                  |-> [i \in 1 .. 8 |-> 0],
      totalNumberOfInstrumentsOfTheContract                  |-> [i \in 1 .. 6 |-> 0],
      businessDate                                           |-> [i \in 1 .. 8 |-> 0],
      isinCode                                               |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx                     |-> [i \in 1 .. 6 |-> 0],
      abbreviatedIssueCode                                   |-> [i \in 1 .. 9 |-> 0],
      abbreviatedIssueName                                   |-> [i \in 1 .. 40 |-> 0],
      abbreviatedIssueNameInEn                               |-> [i \in 1 .. 40 |-> 0],
      groupNumber                                            |-> [i \in 1 .. 5 |-> 0],
      marketOperationProductId                               |-> [i \in 1 .. 3 |-> 0],
      securityGroupId                                        |-> [i \in 1 .. 2 |-> 0],
      unitTrading                                            |-> [i \in 1 .. 1 |-> 0],
      rightsTypeCode                                         |-> [i \in 1 .. 2 |-> 0],
      parValueTypeCode                                       |-> [i \in 1 .. 2 |-> 0],
      anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice |-> [i \in 1 .. 1 |-> 0],
      reevaluationReasonCode                                 |-> [i \in 1 .. 2 |-> 0],
      basePriceChange                                        |-> [i \in 1 .. 1 |-> 0],
      randomEndTriggerCode                                   |-> [i \in 1 .. 1 |-> 0],
      marketAlert                                            |-> [i \in 1 .. 1 |-> 0],
      marketAlertTypeCode                                    |-> [i \in 1 .. 2 |-> 0],
      koreaCorporateGovernanceStockPriceIndexKogi            |-> [i \in 1 .. 1 |-> 0],
      issueForAdministration                                 |-> [i \in 1 .. 1 |-> 0],
      unfaithfulDisclosure                                   |-> [i \in 1 .. 1 |-> 0],
      backDoorListing                                        |-> [i \in 1 .. 1 |-> 0],
      tradingHalt                                            |-> [i \in 1 .. 1 |-> 0],
      industryId                                             |-> [i \in 1 .. 10 |-> 0],
      smallMediumSizedBusiness                               |-> [i \in 1 .. 1 |-> 0],
      sectionTypeCode                                        |-> [i \in 1 .. 1 |-> 0],
      investmentInstitutionTypeCode                          |-> [i \in 1 .. 1 |-> 0],
      basePrice                                              |-> [i \in 1 .. 11 |-> 0],
      yesterdaysClosingPriceTypeCodeKrx                      |-> [i \in 1 .. 1 |-> 0],
      yesterdaysClosingPriceKrx                              |-> [i \in 1 .. 11 |-> 0],
      yesterdaysAccumulatedTradingAmount                     |-> [i \in 1 .. 12 |-> 0],
      yesterdaysAccumulatedTradingValue                      |-> [i \in 1 .. 22 |-> 0],
      upperLimitPrice                                        |-> [i \in 1 .. 11 |-> 0],
      lowerLimitPrice                                        |-> [i \in 1 .. 11 |-> 0],
      substitutePriceOfSecurities                            |-> [i \in 1 .. 11 |-> 0],
      parValue                                               |-> [i \in 1 .. 11 |-> 0],
      issuingPrice                                           |-> [i \in 1 .. 11 |-> 0],
      listingDate                                            |-> [i \in 1 .. 8 |-> 0],
      numberOfListedShares                                   |-> [i \in 1 .. 16 |-> 0],
      liquidationTrade                                       |-> [i \in 1 .. 1 |-> 0],
      theEstablishmentDate                                   |-> [i \in 1 .. 8 |-> 0],
      maturityDate                                           |-> [i \in 1 .. 8 |-> 0],
      exercisingPeriod                                       |-> [i \in 1 .. 8 |-> 0],
      expirationDateForRight                                 |-> [i \in 1 .. 8 |-> 0],
      exercisePriceOfElwOrBw                                 |-> [i \in 1 .. 13 |-> 0],
      capital                                                |-> [i \in 1 .. 22 |-> 0],
      creditOrderPossibility                                 |-> [i \in 1 .. 1 |-> 0],
      limitOrderPermissionTypeCode                           |-> [i \in 1 .. 5 |-> 0],
      marketPriceOrderPermissionTypeCode                     |-> [i \in 1 .. 5 |-> 0],
      conditionedOrderPermissionTypeCode                     |-> [i \in 1 .. 5 |-> 0],
      bestFavorableOrderPermissionTypeCode                   |-> [i \in 1 .. 5 |-> 0],
      firstBestOrderPermissionType                           |-> [i \in 1 .. 5 |-> 0],
      midPriceOrderPermissionTypeCode                        |-> [i \in 1 .. 5 |-> 0],
      stopLimitPriceOrderPermissionTypeCode                  |-> [i \in 1 .. 5 |-> 0],
      capitalIncreaseTypeCode                                |-> [i \in 1 .. 2 |-> 0],
      otherStockTypeCode                                     |-> [i \in 1 .. 1 |-> 0],
      nationalStock                                          |-> [i \in 1 .. 1 |-> 0],
      appraisedPrice                                         |-> [i \in 1 .. 11 |-> 0],
      lowestOrderPrice                                       |-> [i \in 1 .. 11 |-> 0],
      highestOrderPrice                                      |-> [i \in 1 .. 11 |-> 0],
      unitOfVolumeInMainBoard                                |-> [i \in 1 .. 11 |-> 0],
      lotSizeAfterHoursTrading                               |-> [i \in 1 .. 11 |-> 0],
      reiTsTypeCode                                          |-> [i \in 1 .. 1 |-> 0],
      targetStockIsinCode                                    |-> [i \in 1 .. 12 |-> 0],
      currencyIsoCode                                        |-> [i \in 1 .. 3 |-> 0],
      countryCode                                            |-> [i \in 1 .. 3 |-> 0],
      marketMakingPossibility                                |-> [i \in 1 .. 1 |-> 0],
      closingPriceTradingPossibilityInTheAfterHours          |-> [i \in 1 .. 1 |-> 0],
      closingPriceTradingInThePreOpeningMarket               |-> [i \in 1 .. 1 |-> 0],
      blockTradingInThePreOpeningMarket                      |-> [i \in 1 .. 1 |-> 0],
      basketTradingInThePreOpeningMarket                     |-> [i \in 1 .. 1 |-> 0],
      announcementOfEstimatedTradingPrice                    |-> [i \in 1 .. 1 |-> 0],
      shortSelling                                           |-> [i \in 1 .. 1 |-> 0],
      etfTrackingDifference                                  |-> [i \in 1 .. 13 |-> 0],
      regs                                                   |-> [i \in 1 .. 1 |-> 0],
      spac                                                   |-> [i \in 1 .. 1 |-> 0],
      taxTypeCode                                            |-> [i \in 1 .. 1 |-> 0],
      appraisalRatioOfSubstitutePrice                        |-> [i \in 1 .. 13 |-> 0],
      investmentCautionIssue                                 |-> [i \in 1 .. 1 |-> 0],
      delistingDate                                          |-> [i \in 1 .. 8 |-> 0],
      shortTermOverheatIssueTypeCode                         |-> [i \in 1 .. 1 |-> 0],
      etfReplicationMethodsTypeCode                          |-> [i \in 1 .. 1 |-> 0],
      expirationDate                                         |-> [i \in 1 .. 8 |-> 0],
      distributionTypeCode                                   |-> [i \in 1 .. 2 |-> 0],
      calculationOfRedemptionPriceStartDate                  |-> [i \in 1 .. 8 |-> 0],
      calculationOfRedemptionPriceEndDate                    |-> [i \in 1 .. 8 |-> 0],
      etpProductTypeCode                                     |-> [i \in 1 .. 1 |-> 0],
      indexCalculationInstitutionTypeCode                    |-> [i \in 1 .. 2 |-> 0],
      indexMarketClassificationId                            |-> [i \in 1 .. 6 |-> 0],
      indexSequenceNumber                                    |-> [i \in 1 .. 3 |-> 0],
      trackingIndexLeverageInverseTypeCode                   |-> [i \in 1 .. 2 |-> 0],
      referenceIndexLeverageInverseTypeCode                  |-> [i \in 1 .. 2 |-> 0],
      indexAssetClassificationId1                            |-> [i \in 1 .. 6 |-> 0],
      indexAssetClassificationId2                            |-> [i \in 1 .. 6 |-> 0],
      ipoUnderwriterMemberNumber                             |-> [i \in 1 .. 5 |-> 0],
      lpOrder                                                |-> [i \in 1 .. 1 |-> 0],
      lowLiquidity                                           |-> [i \in 1 .. 1 |-> 0],
      abnormalRise                                           |-> [i \in 1 .. 1 |-> 0],
      upperLimitQuantity                                     |-> [i \in 1 .. 23 |-> 0],
      investmentPrecautionIssue                              |-> [i \in 1 .. 1 |-> 0],
      preferredStocksWithLesserShares                        |-> [i \in 1 .. 1 |-> 0],
      spacMerger                                             |-> [i \in 1 .. 1 |-> 0],
      segmentTypeCode                                        |-> [i \in 1 .. 1 |-> 0],
      afterMarketPossibility                                 |-> [i \in 1 .. 1 |-> 0],
      choiceOnCompetitiveTrading                             |-> [i \in 1 .. 1 |-> 0],
      limitOnCompetitiveTradingVolume                        |-> [i \in 1 .. 1 |-> 0],
      occurrenceOfReasonsProhibitingCompetitiveTrading       |-> [i \in 1 .. 1 |-> 0],
      approvalOnCompetitiveTrading                           |-> [i \in 1 .. 1 |-> 0],
      approvalOnNegotiationTrading                           |-> [i \in 1 .. 1 |-> 0],
      yesterdaysClosingPriceTypeCodeNxt                      |-> [i \in 1 .. 1 |-> 0],
      yesterdaysClosingPriceNxt                              |-> [i \in 1 .. 11 |-> 0],
      competitionBoardTradePermissionCode                    |-> [i \in 1 .. 5 |-> 0],
      negotiationPossibleOrNotBeforeMainMarket               |-> [i \in 1 .. 1 |-> 0],
      endKeyword                                             |-> [i \in 1 .. 1 |-> 0] ]

(* Equities Batch Data Message at zero, then each field in turn at the values it is checked at *)
CheckedEquitiesBatchDataMessage ==
    { ZeroEquitiesBatchDataMessage }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.totalNumberOfInstrumentsOfTheContract = one] : one \in Sample(6) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.businessDate = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.abbreviatedIssueCode = one] : one \in Sample(9) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.abbreviatedIssueName = one] : one \in Sample(40) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.abbreviatedIssueNameInEn = one] : one \in Sample(40) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.groupNumber = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.marketOperationProductId = one] : one \in Sample(3) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.securityGroupId = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.unitTrading = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.rightsTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.parValueTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.reevaluationReasonCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.basePriceChange = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.randomEndTriggerCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.marketAlert = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.marketAlertTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.koreaCorporateGovernanceStockPriceIndexKogi = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.issueForAdministration = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.unfaithfulDisclosure = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.backDoorListing = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.tradingHalt = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.industryId = one] : one \in Sample(10) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.smallMediumSizedBusiness = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.sectionTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.investmentInstitutionTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.basePrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.yesterdaysClosingPriceTypeCodeKrx = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.yesterdaysClosingPriceKrx = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.yesterdaysAccumulatedTradingAmount = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.yesterdaysAccumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.upperLimitPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.lowerLimitPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.substitutePriceOfSecurities = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.parValue = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.issuingPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.listingDate = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.numberOfListedShares = one] : one \in Sample(16) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.liquidationTrade = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.theEstablishmentDate = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.maturityDate = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.exercisingPeriod = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.expirationDateForRight = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.exercisePriceOfElwOrBw = one] : one \in Sample(13) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.capital = one] : one \in Sample(22) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.creditOrderPossibility = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.limitOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.marketPriceOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.conditionedOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.bestFavorableOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.firstBestOrderPermissionType = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.midPriceOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.stopLimitPriceOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.capitalIncreaseTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.otherStockTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.nationalStock = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.appraisedPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.lowestOrderPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.highestOrderPrice = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.unitOfVolumeInMainBoard = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.lotSizeAfterHoursTrading = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.reiTsTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.targetStockIsinCode = one] : one \in Sample(12) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.currencyIsoCode = one] : one \in Sample(3) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.countryCode = one] : one \in Sample(3) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.marketMakingPossibility = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.closingPriceTradingPossibilityInTheAfterHours = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.closingPriceTradingInThePreOpeningMarket = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.blockTradingInThePreOpeningMarket = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.basketTradingInThePreOpeningMarket = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.announcementOfEstimatedTradingPrice = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.shortSelling = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.etfTrackingDifference = one] : one \in Sample(13) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.regs = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.spac = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.taxTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.appraisalRatioOfSubstitutePrice = one] : one \in Sample(13) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.investmentCautionIssue = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.delistingDate = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.shortTermOverheatIssueTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.etfReplicationMethodsTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.expirationDate = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.distributionTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.calculationOfRedemptionPriceStartDate = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.calculationOfRedemptionPriceEndDate = one] : one \in Sample(8) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.etpProductTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.indexCalculationInstitutionTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.indexMarketClassificationId = one] : one \in Sample(6) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.indexSequenceNumber = one] : one \in Sample(3) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.trackingIndexLeverageInverseTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.referenceIndexLeverageInverseTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.indexAssetClassificationId1 = one] : one \in Sample(6) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.indexAssetClassificationId2 = one] : one \in Sample(6) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.ipoUnderwriterMemberNumber = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.lpOrder = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.lowLiquidity = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.abnormalRise = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.upperLimitQuantity = one] : one \in Sample(23) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.investmentPrecautionIssue = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.preferredStocksWithLesserShares = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.spacMerger = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.segmentTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.afterMarketPossibility = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.choiceOnCompetitiveTrading = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.limitOnCompetitiveTradingVolume = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.occurrenceOfReasonsProhibitingCompetitiveTrading = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.approvalOnCompetitiveTrading = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.approvalOnNegotiationTrading = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.yesterdaysClosingPriceTypeCodeNxt = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.yesterdaysClosingPriceNxt = one] : one \in Sample(11) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.competitionBoardTradePermissionCode = one] : one \in Sample(5) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.negotiationPossibleOrNotBeforeMainMarket = one] : one \in Sample(1) }
        \cup { [ZeroEquitiesBatchDataMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Member Information Message: 202 bytes                                   *)
(***************************************************************************)

MemberInformationMessage ==
    [ messageSequenceNumber                     : Sample(8),
      businessDate                              : Sample(8),
      marketParticipantNumber                   : Sample(5),
      nameOfAMarketParticipantInKr              : Sample(80),
      nameOfAMarketParticipantInEn              : Sample(80),
      anAbbreviatedNameOfAMarketParticipantInKr : Sample(20),
      endKeyword                                : Sample(1) ]

EncodeMemberInformationMessage(message) ==
    message.messageSequenceNumber
        \o message.businessDate
        \o message.marketParticipantNumber
        \o message.nameOfAMarketParticipantInKr
        \o message.nameOfAMarketParticipantInEn
        \o message.anAbbreviatedNameOfAMarketParticipantInKr
        \o message.endKeyword

DecodeMemberInformationMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET businessDate == ReadBytes(messageSequenceNumber.rest, 8) IN IF ~businessDate.ok THEN Fail ELSE
    LET marketParticipantNumber == ReadBytes(businessDate.rest, 5) IN IF ~marketParticipantNumber.ok THEN Fail ELSE
    LET nameOfAMarketParticipantInKr == ReadBytes(marketParticipantNumber.rest, 80) IN IF ~nameOfAMarketParticipantInKr.ok THEN Fail ELSE
    LET nameOfAMarketParticipantInEn == ReadBytes(nameOfAMarketParticipantInKr.rest, 80) IN IF ~nameOfAMarketParticipantInEn.ok THEN Fail ELSE
    LET anAbbreviatedNameOfAMarketParticipantInKr == ReadBytes(nameOfAMarketParticipantInEn.rest, 20) IN IF ~anAbbreviatedNameOfAMarketParticipantInKr.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(anAbbreviatedNameOfAMarketParticipantInKr.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber                     |-> messageSequenceNumber.value,
         businessDate                              |-> businessDate.value,
         marketParticipantNumber                   |-> marketParticipantNumber.value,
         nameOfAMarketParticipantInKr              |-> nameOfAMarketParticipantInKr.value,
         nameOfAMarketParticipantInEn              |-> nameOfAMarketParticipantInEn.value,
         anAbbreviatedNameOfAMarketParticipantInKr |-> anAbbreviatedNameOfAMarketParticipantInKr.value,
         endKeyword                                |-> endKeyword.value ], endKeyword.rest)

ZeroMemberInformationMessage ==
    [ messageSequenceNumber                     |-> [i \in 1 .. 8 |-> 0],
      businessDate                              |-> [i \in 1 .. 8 |-> 0],
      marketParticipantNumber                   |-> [i \in 1 .. 5 |-> 0],
      nameOfAMarketParticipantInKr              |-> [i \in 1 .. 80 |-> 0],
      nameOfAMarketParticipantInEn              |-> [i \in 1 .. 80 |-> 0],
      anAbbreviatedNameOfAMarketParticipantInKr |-> [i \in 1 .. 20 |-> 0],
      endKeyword                                |-> [i \in 1 .. 1 |-> 0] ]

(* Member Information Message at zero, then each field in turn at the values it is checked at *)
CheckedMemberInformationMessage ==
    { ZeroMemberInformationMessage }
        \cup { [ZeroMemberInformationMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMemberInformationMessage EXCEPT !.businessDate = one] : one \in Sample(8) }
        \cup { [ZeroMemberInformationMessage EXCEPT !.marketParticipantNumber = one] : one \in Sample(5) }
        \cup { [ZeroMemberInformationMessage EXCEPT !.nameOfAMarketParticipantInKr = one] : one \in Sample(80) }
        \cup { [ZeroMemberInformationMessage EXCEPT !.nameOfAMarketParticipantInEn = one] : one \in Sample(80) }
        \cup { [ZeroMemberInformationMessage EXCEPT !.anAbbreviatedNameOfAMarketParticipantInKr = one] : one \in Sample(20) }
        \cup { [ZeroMemberInformationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Issue Event Message: 43 bytes                                           *)
(***************************************************************************)

IssueEventMessage ==
    [ messageSequenceNumber : Sample(8),
      isinCode              : Sample(12),
      eventTypeCode         : Sample(2),
      eventReasonCode       : Sample(4),
      eventStartDate        : Sample(8),
      eventEndDate          : Sample(8),
      endKeyword            : Sample(1) ]

EncodeIssueEventMessage(message) ==
    message.messageSequenceNumber
        \o message.isinCode
        \o message.eventTypeCode
        \o message.eventReasonCode
        \o message.eventStartDate
        \o message.eventEndDate
        \o message.endKeyword

DecodeIssueEventMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET isinCode == ReadBytes(messageSequenceNumber.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET eventTypeCode == ReadBytes(isinCode.rest, 2) IN IF ~eventTypeCode.ok THEN Fail ELSE
    LET eventReasonCode == ReadBytes(eventTypeCode.rest, 4) IN IF ~eventReasonCode.ok THEN Fail ELSE
    LET eventStartDate == ReadBytes(eventReasonCode.rest, 8) IN IF ~eventStartDate.ok THEN Fail ELSE
    LET eventEndDate == ReadBytes(eventStartDate.rest, 8) IN IF ~eventEndDate.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(eventEndDate.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber |-> messageSequenceNumber.value,
         isinCode              |-> isinCode.value,
         eventTypeCode         |-> eventTypeCode.value,
         eventReasonCode       |-> eventReasonCode.value,
         eventStartDate        |-> eventStartDate.value,
         eventEndDate          |-> eventEndDate.value,
         endKeyword            |-> endKeyword.value ], endKeyword.rest)

ZeroIssueEventMessage ==
    [ messageSequenceNumber |-> [i \in 1 .. 8 |-> 0],
      isinCode              |-> [i \in 1 .. 12 |-> 0],
      eventTypeCode         |-> [i \in 1 .. 2 |-> 0],
      eventReasonCode       |-> [i \in 1 .. 4 |-> 0],
      eventStartDate        |-> [i \in 1 .. 8 |-> 0],
      eventEndDate          |-> [i \in 1 .. 8 |-> 0],
      endKeyword            |-> [i \in 1 .. 1 |-> 0] ]

(* Issue Event Message at zero, then each field in turn at the values it is checked at *)
CheckedIssueEventMessage ==
    { ZeroIssueEventMessage }
        \cup { [ZeroIssueEventMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroIssueEventMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroIssueEventMessage EXCEPT !.eventTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroIssueEventMessage EXCEPT !.eventReasonCode = one] : one \in Sample(4) }
        \cup { [ZeroIssueEventMessage EXCEPT !.eventStartDate = one] : one \in Sample(8) }
        \cup { [ZeroIssueEventMessage EXCEPT !.eventEndDate = one] : one \in Sample(8) }
        \cup { [ZeroIssueEventMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Block Basket Trade Data Message: 55 bytes                               *)
(***************************************************************************)

BlockBasketTradeDataMessage ==
    [ boardId                            : Sample(2),
      isinCode                           : Sample(12),
      aDesignatedNumberForAnIssueFromKrx : Sample(6),
      accumulatedTradingVolume           : Sample(12),
      accumulatedTradingValue            : Sample(22),
      endKeyword                         : Sample(1) ]

EncodeBlockBasketTradeDataMessage(message) ==
    message.boardId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.endKeyword

DecodeBlockBasketTradeDataMessage(bytes) ==
    LET boardId == ReadBytes(bytes, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(boardId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ boardId                            |-> boardId.value,
         isinCode                           |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx |-> aDesignatedNumberForAnIssueFromKrx.value,
         accumulatedTradingVolume           |-> accumulatedTradingVolume.value,
         accumulatedTradingValue            |-> accumulatedTradingValue.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroBlockBasketTradeDataMessage ==
    [ boardId                            |-> [i \in 1 .. 2 |-> 0],
      isinCode                           |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx |-> [i \in 1 .. 6 |-> 0],
      accumulatedTradingVolume           |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue            |-> [i \in 1 .. 22 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* Block Basket Trade Data Message at zero, then each field in turn at the values it is checked at *)
CheckedBlockBasketTradeDataMessage ==
    { ZeroBlockBasketTradeDataMessage }
        \cup { [ZeroBlockBasketTradeDataMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroBlockBasketTradeDataMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroBlockBasketTradeDataMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroBlockBasketTradeDataMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroBlockBasketTradeDataMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroBlockBasketTradeDataMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Investor Activities Per An Issue Eod Message: 91 bytes                  *)
(***************************************************************************)

InvestorActivitiesPerAnIssueEodMessage ==
    [ isinCode                           : Sample(12),
      aDesignatedNumberForAnIssueFromKrx : Sample(6),
      investorCode                       : Sample(4),
      accumulatedAskTradingVolume        : Sample(12),
      accumulatedAskTradingValue         : Sample(22),
      accumulatedBidTradingVolume        : Sample(12),
      accumulatedBidTradingValue         : Sample(22),
      endKeyword                         : Sample(1) ]

EncodeInvestorActivitiesPerAnIssueEodMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssueFromKrx
        \o message.investorCode
        \o message.accumulatedAskTradingVolume
        \o message.accumulatedAskTradingValue
        \o message.accumulatedBidTradingVolume
        \o message.accumulatedBidTradingValue
        \o message.endKeyword

DecodeInvestorActivitiesPerAnIssueEodMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssueFromKrx == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssueFromKrx.ok THEN Fail ELSE
    LET investorCode == ReadBytes(aDesignatedNumberForAnIssueFromKrx.rest, 4) IN IF ~investorCode.ok THEN Fail ELSE
    LET accumulatedAskTradingVolume == ReadBytes(investorCode.rest, 12) IN IF ~accumulatedAskTradingVolume.ok THEN Fail ELSE
    LET accumulatedAskTradingValue == ReadBytes(accumulatedAskTradingVolume.rest, 22) IN IF ~accumulatedAskTradingValue.ok THEN Fail ELSE
    LET accumulatedBidTradingVolume == ReadBytes(accumulatedAskTradingValue.rest, 12) IN IF ~accumulatedBidTradingVolume.ok THEN Fail ELSE
    LET accumulatedBidTradingValue == ReadBytes(accumulatedBidTradingVolume.rest, 22) IN IF ~accumulatedBidTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(accumulatedBidTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                           |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx |-> aDesignatedNumberForAnIssueFromKrx.value,
         investorCode                       |-> investorCode.value,
         accumulatedAskTradingVolume        |-> accumulatedAskTradingVolume.value,
         accumulatedAskTradingValue         |-> accumulatedAskTradingValue.value,
         accumulatedBidTradingVolume        |-> accumulatedBidTradingVolume.value,
         accumulatedBidTradingValue         |-> accumulatedBidTradingValue.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroInvestorActivitiesPerAnIssueEodMessage ==
    [ isinCode                           |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx |-> [i \in 1 .. 6 |-> 0],
      investorCode                       |-> [i \in 1 .. 4 |-> 0],
      accumulatedAskTradingVolume        |-> [i \in 1 .. 12 |-> 0],
      accumulatedAskTradingValue         |-> [i \in 1 .. 22 |-> 0],
      accumulatedBidTradingVolume        |-> [i \in 1 .. 12 |-> 0],
      accumulatedBidTradingValue         |-> [i \in 1 .. 22 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* Investor Activities Per An Issue Eod Message at zero, then each field in turn at the values it is checked at *)
CheckedInvestorActivitiesPerAnIssueEodMessage ==
    { ZeroInvestorActivitiesPerAnIssueEodMessage }
        \cup { [ZeroInvestorActivitiesPerAnIssueEodMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroInvestorActivitiesPerAnIssueEodMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroInvestorActivitiesPerAnIssueEodMessage EXCEPT !.investorCode = one] : one \in Sample(4) }
        \cup { [ZeroInvestorActivitiesPerAnIssueEodMessage EXCEPT !.accumulatedAskTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroInvestorActivitiesPerAnIssueEodMessage EXCEPT !.accumulatedAskTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroInvestorActivitiesPerAnIssueEodMessage EXCEPT !.accumulatedBidTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroInvestorActivitiesPerAnIssueEodMessage EXCEPT !.accumulatedBidTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroInvestorActivitiesPerAnIssueEodMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Short Selling Message: 115 bytes                                        *)
(***************************************************************************)

ShortSellingMessage ==
    [ isinCode                                            : Sample(12),
      coveredShortSellingTradingVolume                    : Sample(12),
      coveredShortSellingTradingValue                     : Sample(22),
      uptickRuleAppliedCoveredShortSellingTradingVolume   : Sample(12),
      uptickRuleAppliedCoveredShortSellingTradingValue    : Sample(22),
      uptickRuleUnappliedCoveredShortSellingTradingVolume : Sample(12),
      uptickRuleUnappliedCoveredShortSellingTradingValue  : Sample(22),
      endKeyword                                          : Sample(1) ]

EncodeShortSellingMessage(message) ==
    message.isinCode
        \o message.coveredShortSellingTradingVolume
        \o message.coveredShortSellingTradingValue
        \o message.uptickRuleAppliedCoveredShortSellingTradingVolume
        \o message.uptickRuleAppliedCoveredShortSellingTradingValue
        \o message.uptickRuleUnappliedCoveredShortSellingTradingVolume
        \o message.uptickRuleUnappliedCoveredShortSellingTradingValue
        \o message.endKeyword

DecodeShortSellingMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET coveredShortSellingTradingVolume == ReadBytes(isinCode.rest, 12) IN IF ~coveredShortSellingTradingVolume.ok THEN Fail ELSE
    LET coveredShortSellingTradingValue == ReadBytes(coveredShortSellingTradingVolume.rest, 22) IN IF ~coveredShortSellingTradingValue.ok THEN Fail ELSE
    LET uptickRuleAppliedCoveredShortSellingTradingVolume == ReadBytes(coveredShortSellingTradingValue.rest, 12) IN IF ~uptickRuleAppliedCoveredShortSellingTradingVolume.ok THEN Fail ELSE
    LET uptickRuleAppliedCoveredShortSellingTradingValue == ReadBytes(uptickRuleAppliedCoveredShortSellingTradingVolume.rest, 22) IN IF ~uptickRuleAppliedCoveredShortSellingTradingValue.ok THEN Fail ELSE
    LET uptickRuleUnappliedCoveredShortSellingTradingVolume == ReadBytes(uptickRuleAppliedCoveredShortSellingTradingValue.rest, 12) IN IF ~uptickRuleUnappliedCoveredShortSellingTradingVolume.ok THEN Fail ELSE
    LET uptickRuleUnappliedCoveredShortSellingTradingValue == ReadBytes(uptickRuleUnappliedCoveredShortSellingTradingVolume.rest, 22) IN IF ~uptickRuleUnappliedCoveredShortSellingTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(uptickRuleUnappliedCoveredShortSellingTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                                            |-> isinCode.value,
         coveredShortSellingTradingVolume                    |-> coveredShortSellingTradingVolume.value,
         coveredShortSellingTradingValue                     |-> coveredShortSellingTradingValue.value,
         uptickRuleAppliedCoveredShortSellingTradingVolume   |-> uptickRuleAppliedCoveredShortSellingTradingVolume.value,
         uptickRuleAppliedCoveredShortSellingTradingValue    |-> uptickRuleAppliedCoveredShortSellingTradingValue.value,
         uptickRuleUnappliedCoveredShortSellingTradingVolume |-> uptickRuleUnappliedCoveredShortSellingTradingVolume.value,
         uptickRuleUnappliedCoveredShortSellingTradingValue  |-> uptickRuleUnappliedCoveredShortSellingTradingValue.value,
         endKeyword                                          |-> endKeyword.value ], endKeyword.rest)

ZeroShortSellingMessage ==
    [ isinCode                                            |-> [i \in 1 .. 12 |-> 0],
      coveredShortSellingTradingVolume                    |-> [i \in 1 .. 12 |-> 0],
      coveredShortSellingTradingValue                     |-> [i \in 1 .. 22 |-> 0],
      uptickRuleAppliedCoveredShortSellingTradingVolume   |-> [i \in 1 .. 12 |-> 0],
      uptickRuleAppliedCoveredShortSellingTradingValue    |-> [i \in 1 .. 22 |-> 0],
      uptickRuleUnappliedCoveredShortSellingTradingVolume |-> [i \in 1 .. 12 |-> 0],
      uptickRuleUnappliedCoveredShortSellingTradingValue  |-> [i \in 1 .. 22 |-> 0],
      endKeyword                                          |-> [i \in 1 .. 1 |-> 0] ]

(* Short Selling Message at zero, then each field in turn at the values it is checked at *)
CheckedShortSellingMessage ==
    { ZeroShortSellingMessage }
        \cup { [ZeroShortSellingMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroShortSellingMessage EXCEPT !.coveredShortSellingTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroShortSellingMessage EXCEPT !.coveredShortSellingTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroShortSellingMessage EXCEPT !.uptickRuleAppliedCoveredShortSellingTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroShortSellingMessage EXCEPT !.uptickRuleAppliedCoveredShortSellingTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroShortSellingMessage EXCEPT !.uptickRuleUnappliedCoveredShortSellingTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroShortSellingMessage EXCEPT !.uptickRuleUnappliedCoveredShortSellingTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroShortSellingMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Brokers Acitity Information Message: 86 bytes                           *)
(***************************************************************************)

BrokersAcitityInformationMessage ==
    [ isinCode                    : Sample(12),
      memberNumber                : Sample(5),
      accumulatedAskTradingVolume : Sample(12),
      accumulatedAskTradingValue  : Sample(22),
      accumulatedBidTradingVolume : Sample(12),
      accumulatedBidTradingValue  : Sample(22),
      endKeyword                  : Sample(1) ]

EncodeBrokersAcitityInformationMessage(message) ==
    message.isinCode
        \o message.memberNumber
        \o message.accumulatedAskTradingVolume
        \o message.accumulatedAskTradingValue
        \o message.accumulatedBidTradingVolume
        \o message.accumulatedBidTradingValue
        \o message.endKeyword

DecodeBrokersAcitityInformationMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET memberNumber == ReadBytes(isinCode.rest, 5) IN IF ~memberNumber.ok THEN Fail ELSE
    LET accumulatedAskTradingVolume == ReadBytes(memberNumber.rest, 12) IN IF ~accumulatedAskTradingVolume.ok THEN Fail ELSE
    LET accumulatedAskTradingValue == ReadBytes(accumulatedAskTradingVolume.rest, 22) IN IF ~accumulatedAskTradingValue.ok THEN Fail ELSE
    LET accumulatedBidTradingVolume == ReadBytes(accumulatedAskTradingValue.rest, 12) IN IF ~accumulatedBidTradingVolume.ok THEN Fail ELSE
    LET accumulatedBidTradingValue == ReadBytes(accumulatedBidTradingVolume.rest, 22) IN IF ~accumulatedBidTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(accumulatedBidTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                    |-> isinCode.value,
         memberNumber                |-> memberNumber.value,
         accumulatedAskTradingVolume |-> accumulatedAskTradingVolume.value,
         accumulatedAskTradingValue  |-> accumulatedAskTradingValue.value,
         accumulatedBidTradingVolume |-> accumulatedBidTradingVolume.value,
         accumulatedBidTradingValue  |-> accumulatedBidTradingValue.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroBrokersAcitityInformationMessage ==
    [ isinCode                    |-> [i \in 1 .. 12 |-> 0],
      memberNumber                |-> [i \in 1 .. 5 |-> 0],
      accumulatedAskTradingVolume |-> [i \in 1 .. 12 |-> 0],
      accumulatedAskTradingValue  |-> [i \in 1 .. 22 |-> 0],
      accumulatedBidTradingVolume |-> [i \in 1 .. 12 |-> 0],
      accumulatedBidTradingValue  |-> [i \in 1 .. 22 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Brokers Acitity Information Message at zero, then each field in turn at the values it is checked at *)
CheckedBrokersAcitityInformationMessage ==
    { ZeroBrokersAcitityInformationMessage }
        \cup { [ZeroBrokersAcitityInformationMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroBrokersAcitityInformationMessage EXCEPT !.memberNumber = one] : one \in Sample(5) }
        \cup { [ZeroBrokersAcitityInformationMessage EXCEPT !.accumulatedAskTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroBrokersAcitityInformationMessage EXCEPT !.accumulatedAskTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroBrokersAcitityInformationMessage EXCEPT !.accumulatedBidTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroBrokersAcitityInformationMessage EXCEPT !.accumulatedBidTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroBrokersAcitityInformationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Trading Activity By Session Per An Issue Message: 120 bytes             *)
(***************************************************************************)

TradingActivityBySessionPerAnIssueMessage ==
    [ isinCode                                        : Sample(12),
      totalNumberOfTradableIssuesOnCompetitiveTrading : Sample(5),
      preMarketAccumulatedTradingVolume               : Sample(12),
      preMarketAccumulatedTradingValue                : Sample(22),
      mainMarketAccumulatedTradingVolume              : Sample(12),
      mainMarketAccumulatedTradingValue               : Sample(22),
      afterMarketAccumulatedTradingVolume             : Sample(12),
      afterMarketAccumulatedTradingValue              : Sample(22),
      endKeyword                                      : Sample(1) ]

EncodeTradingActivityBySessionPerAnIssueMessage(message) ==
    message.isinCode
        \o message.totalNumberOfTradableIssuesOnCompetitiveTrading
        \o message.preMarketAccumulatedTradingVolume
        \o message.preMarketAccumulatedTradingValue
        \o message.mainMarketAccumulatedTradingVolume
        \o message.mainMarketAccumulatedTradingValue
        \o message.afterMarketAccumulatedTradingVolume
        \o message.afterMarketAccumulatedTradingValue
        \o message.endKeyword

DecodeTradingActivityBySessionPerAnIssueMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET totalNumberOfTradableIssuesOnCompetitiveTrading == ReadBytes(isinCode.rest, 5) IN IF ~totalNumberOfTradableIssuesOnCompetitiveTrading.ok THEN Fail ELSE
    LET preMarketAccumulatedTradingVolume == ReadBytes(totalNumberOfTradableIssuesOnCompetitiveTrading.rest, 12) IN IF ~preMarketAccumulatedTradingVolume.ok THEN Fail ELSE
    LET preMarketAccumulatedTradingValue == ReadBytes(preMarketAccumulatedTradingVolume.rest, 22) IN IF ~preMarketAccumulatedTradingValue.ok THEN Fail ELSE
    LET mainMarketAccumulatedTradingVolume == ReadBytes(preMarketAccumulatedTradingValue.rest, 12) IN IF ~mainMarketAccumulatedTradingVolume.ok THEN Fail ELSE
    LET mainMarketAccumulatedTradingValue == ReadBytes(mainMarketAccumulatedTradingVolume.rest, 22) IN IF ~mainMarketAccumulatedTradingValue.ok THEN Fail ELSE
    LET afterMarketAccumulatedTradingVolume == ReadBytes(mainMarketAccumulatedTradingValue.rest, 12) IN IF ~afterMarketAccumulatedTradingVolume.ok THEN Fail ELSE
    LET afterMarketAccumulatedTradingValue == ReadBytes(afterMarketAccumulatedTradingVolume.rest, 22) IN IF ~afterMarketAccumulatedTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(afterMarketAccumulatedTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                                        |-> isinCode.value,
         totalNumberOfTradableIssuesOnCompetitiveTrading |-> totalNumberOfTradableIssuesOnCompetitiveTrading.value,
         preMarketAccumulatedTradingVolume               |-> preMarketAccumulatedTradingVolume.value,
         preMarketAccumulatedTradingValue                |-> preMarketAccumulatedTradingValue.value,
         mainMarketAccumulatedTradingVolume              |-> mainMarketAccumulatedTradingVolume.value,
         mainMarketAccumulatedTradingValue               |-> mainMarketAccumulatedTradingValue.value,
         afterMarketAccumulatedTradingVolume             |-> afterMarketAccumulatedTradingVolume.value,
         afterMarketAccumulatedTradingValue              |-> afterMarketAccumulatedTradingValue.value,
         endKeyword                                      |-> endKeyword.value ], endKeyword.rest)

ZeroTradingActivityBySessionPerAnIssueMessage ==
    [ isinCode                                        |-> [i \in 1 .. 12 |-> 0],
      totalNumberOfTradableIssuesOnCompetitiveTrading |-> [i \in 1 .. 5 |-> 0],
      preMarketAccumulatedTradingVolume               |-> [i \in 1 .. 12 |-> 0],
      preMarketAccumulatedTradingValue                |-> [i \in 1 .. 22 |-> 0],
      mainMarketAccumulatedTradingVolume              |-> [i \in 1 .. 12 |-> 0],
      mainMarketAccumulatedTradingValue               |-> [i \in 1 .. 22 |-> 0],
      afterMarketAccumulatedTradingVolume             |-> [i \in 1 .. 12 |-> 0],
      afterMarketAccumulatedTradingValue              |-> [i \in 1 .. 22 |-> 0],
      endKeyword                                      |-> [i \in 1 .. 1 |-> 0] ]

(* Trading Activity By Session Per An Issue Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingActivityBySessionPerAnIssueMessage ==
    { ZeroTradingActivityBySessionPerAnIssueMessage }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.totalNumberOfTradableIssuesOnCompetitiveTrading = one] : one \in Sample(5) }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.preMarketAccumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.preMarketAccumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.mainMarketAccumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.mainMarketAccumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.afterMarketAccumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.afterMarketAccumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroTradingActivityBySessionPerAnIssueMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by TR Code                                            *)
(***************************************************************************)

PollingDataMessageCode == <<73, 50, 53, 48, 48>>  \* "I2500"
SecuritiesQuote10LevelMessageCode == <<66, 54, 53, 49, 83>>  \* "B651S"
SecuritiesQuote10LevelMessageCode2 == <<66, 54, 53, 49, 81>>  \* "B651Q"
SecuritiesOrderFilledMessageCode == <<65, 51, 53, 49, 83>>  \* "A351S"
SecuritiesOrderFilledMessageCode2 == <<65, 51, 53, 49, 81>>  \* "A351Q"
MarketOperationTsMessageCode == <<65, 55, 53, 49, 83>>  \* "A751S"
MarketOperationTsMessageCode2 == <<65, 55, 53, 49, 81>>  \* "A751Q"
IssueClosingMessageCode == <<65, 54, 53, 49, 83>>  \* "A651S"
IssueClosingMessageCode2 == <<65, 54, 53, 49, 81>>  \* "A651Q"
TriggeringRemovingViMessageCode == <<82, 56, 53, 49, 83>>  \* "R851S"
TriggeringRemovingViMessageCode2 == <<82, 56, 53, 49, 81>>  \* "R851Q"
ClosingPriceTradingQuoteMessageCode == <<69, 49, 53, 49, 83>>  \* "E151S"
ClosingPriceTradingQuoteMessageCode2 == <<69, 49, 53, 49, 81>>  \* "E151Q"
EquitiesSnapshot10LevelMessageCode == <<66, 50, 53, 49, 83>>  \* "B251S"
EquitiesSnapshot10LevelMessageCode2 == <<66, 50, 53, 49, 81>>  \* "B251Q"
InvestorActivitiesPerAnIndustryMessageCode == <<67, 48, 53, 49, 83>>  \* "C051S"
InvestorActivitiesPerAnIndustryMessageCode2 == <<67, 48, 53, 49, 81>>  \* "C051Q"
CurrentMovementMessageCode == <<66, 53, 53, 49, 83>>  \* "B551S"
CurrentMovementMessageCode2 == <<66, 53, 53, 49, 81>>  \* "B551Q"
ProgramTradingActivityPerInvestorMessageCode == <<80, 48, 53, 49, 83>>  \* "P051S"
ProgramTradingActivityPerInvestorMessageCode2 == <<80, 48, 53, 49, 81>>  \* "P051Q"
ProgramTradingInformationPerIssueAggregatedInformationMessageCode == <<67, 51, 53, 49, 83>>  \* "C351S"
ProgramTradingInformationPerIssueAggregatedInformationMessageCode2 == <<67, 51, 53, 49, 81>>  \* "C351Q"
ProgramTradingInformationOfTotalAggregatedInformationMessageCode == <<74, 48, 53, 49, 83>>  \* "J051S"
ProgramTradingInformationOfTotalAggregatedInformationMessageCode2 == <<74, 48, 53, 49, 81>>  \* "J051Q"
MarketOperationScheduleMessageCode == <<77, 52, 53, 49, 83>>  \* "M451S"
MarketOperationScheduleMessageCode2 == <<77, 52, 53, 49, 81>>  \* "M451Q"
MemberFirmImposingLiftingSanctionsMessageCode == <<82, 51, 53, 49, 84>>  \* "R351T"
TopFiveTradersActivitiesMessageCode == <<66, 57, 53, 49, 83>>  \* "B951S"
TopFiveTradersActivitiesMessageCode2 == <<66, 57, 53, 49, 81>>  \* "B951Q"
EquitiesBatchDataMessageCode == <<65, 48, 53, 49, 83>>  \* "A051S"
EquitiesBatchDataMessageCode2 == <<69, 48, 53, 49, 83>>  \* "E051S"
EquitiesBatchDataMessageCode3 == <<65, 48, 53, 49, 81>>  \* "A051Q"
EquitiesBatchDataMessageCode4 == <<69, 48, 53, 49, 81>>  \* "E051Q"
MemberInformationMessageCode == <<77, 57, 53, 49, 84>>  \* "M951T"
MemberInformationMessageCode2 == <<69, 56, 53, 49, 84>>  \* "E851T"
IssueEventMessageCode == <<73, 54, 53, 49, 83>>  \* "I651S"
IssueEventMessageCode2 == <<69, 54, 53, 49, 83>>  \* "E651S"
IssueEventMessageCode3 == <<73, 54, 53, 49, 81>>  \* "I651Q"
IssueEventMessageCode4 == <<69, 54, 53, 49, 81>>  \* "E651Q"
BlockBasketTradeDataMessageCode == <<67, 52, 53, 49, 83>>  \* "C451S"
BlockBasketTradeDataMessageCode2 == <<67, 52, 53, 49, 81>>  \* "C451Q"
InvestorActivitiesPerAnIssueEodMessageCode == <<67, 49, 53, 49, 83>>  \* "C151S"
InvestorActivitiesPerAnIssueEodMessageCode2 == <<67, 49, 53, 49, 81>>  \* "C151Q"
ShortSellingMessageCode == <<73, 56, 53, 49, 83>>  \* "I851S"
ShortSellingMessageCode2 == <<73, 56, 53, 49, 81>>  \* "I851Q"
BrokersAcitityInformationMessageCode == <<69, 50, 53, 49, 83>>  \* "E251S"
BrokersAcitityInformationMessageCode2 == <<69, 50, 53, 49, 81>>  \* "E251Q"
TradingActivityBySessionPerAnIssueMessageCode == <<69, 51, 53, 49, 83>>  \* "E351S"
TradingActivityBySessionPerAnIssueMessageCode2 == <<69, 51, 53, 49, 81>>  \* "E351Q"

Payload ==
    [ tag : {PollingDataMessageCode}, body : PollingDataMessage ]
        \cup [ tag : {SecuritiesQuote10LevelMessageCode}, body : SecuritiesQuote10LevelMessage ]
        \cup [ tag : {SecuritiesQuote10LevelMessageCode2}, body : SecuritiesQuote10LevelMessage ]
        \cup [ tag : {SecuritiesOrderFilledMessageCode}, body : SecuritiesOrderFilledMessage ]
        \cup [ tag : {SecuritiesOrderFilledMessageCode2}, body : SecuritiesOrderFilledMessage ]
        \cup [ tag : {MarketOperationTsMessageCode}, body : MarketOperationTsMessage ]
        \cup [ tag : {MarketOperationTsMessageCode2}, body : MarketOperationTsMessage ]
        \cup [ tag : {IssueClosingMessageCode}, body : IssueClosingMessage ]
        \cup [ tag : {IssueClosingMessageCode2}, body : IssueClosingMessage ]
        \cup [ tag : {TriggeringRemovingViMessageCode}, body : TriggeringRemovingViMessage ]
        \cup [ tag : {TriggeringRemovingViMessageCode2}, body : TriggeringRemovingViMessage ]
        \cup [ tag : {ClosingPriceTradingQuoteMessageCode}, body : ClosingPriceTradingQuoteMessage ]
        \cup [ tag : {ClosingPriceTradingQuoteMessageCode2}, body : ClosingPriceTradingQuoteMessage ]
        \cup [ tag : {EquitiesSnapshot10LevelMessageCode}, body : EquitiesSnapshot10LevelMessage ]
        \cup [ tag : {EquitiesSnapshot10LevelMessageCode2}, body : EquitiesSnapshot10LevelMessage ]
        \cup [ tag : {InvestorActivitiesPerAnIndustryMessageCode}, body : InvestorActivitiesPerAnIndustryMessage ]
        \cup [ tag : {InvestorActivitiesPerAnIndustryMessageCode2}, body : InvestorActivitiesPerAnIndustryMessage ]
        \cup [ tag : {CurrentMovementMessageCode}, body : CurrentMovementMessage ]
        \cup [ tag : {CurrentMovementMessageCode2}, body : CurrentMovementMessage ]
        \cup [ tag : {ProgramTradingActivityPerInvestorMessageCode}, body : ProgramTradingActivityPerInvestorMessage ]
        \cup [ tag : {ProgramTradingActivityPerInvestorMessageCode2}, body : ProgramTradingActivityPerInvestorMessage ]
        \cup [ tag : {ProgramTradingInformationPerIssueAggregatedInformationMessageCode}, body : ProgramTradingInformationPerIssueAggregatedInformationMessage ]
        \cup [ tag : {ProgramTradingInformationPerIssueAggregatedInformationMessageCode2}, body : ProgramTradingInformationPerIssueAggregatedInformationMessage ]
        \cup [ tag : {ProgramTradingInformationOfTotalAggregatedInformationMessageCode}, body : ProgramTradingInformationOfTotalAggregatedInformationMessage ]
        \cup [ tag : {ProgramTradingInformationOfTotalAggregatedInformationMessageCode2}, body : ProgramTradingInformationOfTotalAggregatedInformationMessage ]
        \cup [ tag : {MarketOperationScheduleMessageCode}, body : MarketOperationScheduleMessage ]
        \cup [ tag : {MarketOperationScheduleMessageCode2}, body : MarketOperationScheduleMessage ]
        \cup [ tag : {MemberFirmImposingLiftingSanctionsMessageCode}, body : MemberFirmImposingLiftingSanctionsMessage ]
        \cup [ tag : {TopFiveTradersActivitiesMessageCode}, body : TopFiveTradersActivitiesMessage ]
        \cup [ tag : {TopFiveTradersActivitiesMessageCode2}, body : TopFiveTradersActivitiesMessage ]
        \cup [ tag : {EquitiesBatchDataMessageCode}, body : EquitiesBatchDataMessage ]
        \cup [ tag : {EquitiesBatchDataMessageCode2}, body : EquitiesBatchDataMessage ]
        \cup [ tag : {EquitiesBatchDataMessageCode3}, body : EquitiesBatchDataMessage ]
        \cup [ tag : {EquitiesBatchDataMessageCode4}, body : EquitiesBatchDataMessage ]
        \cup [ tag : {MemberInformationMessageCode}, body : MemberInformationMessage ]
        \cup [ tag : {MemberInformationMessageCode2}, body : MemberInformationMessage ]
        \cup [ tag : {IssueEventMessageCode}, body : IssueEventMessage ]
        \cup [ tag : {IssueEventMessageCode2}, body : IssueEventMessage ]
        \cup [ tag : {IssueEventMessageCode3}, body : IssueEventMessage ]
        \cup [ tag : {IssueEventMessageCode4}, body : IssueEventMessage ]
        \cup [ tag : {BlockBasketTradeDataMessageCode}, body : BlockBasketTradeDataMessage ]
        \cup [ tag : {BlockBasketTradeDataMessageCode2}, body : BlockBasketTradeDataMessage ]
        \cup [ tag : {InvestorActivitiesPerAnIssueEodMessageCode}, body : InvestorActivitiesPerAnIssueEodMessage ]
        \cup [ tag : {InvestorActivitiesPerAnIssueEodMessageCode2}, body : InvestorActivitiesPerAnIssueEodMessage ]
        \cup [ tag : {ShortSellingMessageCode}, body : ShortSellingMessage ]
        \cup [ tag : {ShortSellingMessageCode2}, body : ShortSellingMessage ]
        \cup [ tag : {BrokersAcitityInformationMessageCode}, body : BrokersAcitityInformationMessage ]
        \cup [ tag : {BrokersAcitityInformationMessageCode2}, body : BrokersAcitityInformationMessage ]
        \cup [ tag : {TradingActivityBySessionPerAnIssueMessageCode}, body : TradingActivityBySessionPerAnIssueMessage ]
        \cup [ tag : {TradingActivityBySessionPerAnIssueMessageCode2}, body : TradingActivityBySessionPerAnIssueMessage ]

EncodePayload(message) ==
    CASE message.tag = PollingDataMessageCode -> EncodePollingDataMessage(message.body)
      [] message.tag = SecuritiesQuote10LevelMessageCode -> EncodeSecuritiesQuote10LevelMessage(message.body)
      [] message.tag = SecuritiesQuote10LevelMessageCode2 -> EncodeSecuritiesQuote10LevelMessage(message.body)
      [] message.tag = SecuritiesOrderFilledMessageCode -> EncodeSecuritiesOrderFilledMessage(message.body)
      [] message.tag = SecuritiesOrderFilledMessageCode2 -> EncodeSecuritiesOrderFilledMessage(message.body)
      [] message.tag = MarketOperationTsMessageCode -> EncodeMarketOperationTsMessage(message.body)
      [] message.tag = MarketOperationTsMessageCode2 -> EncodeMarketOperationTsMessage(message.body)
      [] message.tag = IssueClosingMessageCode -> EncodeIssueClosingMessage(message.body)
      [] message.tag = IssueClosingMessageCode2 -> EncodeIssueClosingMessage(message.body)
      [] message.tag = TriggeringRemovingViMessageCode -> EncodeTriggeringRemovingViMessage(message.body)
      [] message.tag = TriggeringRemovingViMessageCode2 -> EncodeTriggeringRemovingViMessage(message.body)
      [] message.tag = ClosingPriceTradingQuoteMessageCode -> EncodeClosingPriceTradingQuoteMessage(message.body)
      [] message.tag = ClosingPriceTradingQuoteMessageCode2 -> EncodeClosingPriceTradingQuoteMessage(message.body)
      [] message.tag = EquitiesSnapshot10LevelMessageCode -> EncodeEquitiesSnapshot10LevelMessage(message.body)
      [] message.tag = EquitiesSnapshot10LevelMessageCode2 -> EncodeEquitiesSnapshot10LevelMessage(message.body)
      [] message.tag = InvestorActivitiesPerAnIndustryMessageCode -> EncodeInvestorActivitiesPerAnIndustryMessage(message.body)
      [] message.tag = InvestorActivitiesPerAnIndustryMessageCode2 -> EncodeInvestorActivitiesPerAnIndustryMessage(message.body)
      [] message.tag = CurrentMovementMessageCode -> EncodeCurrentMovementMessage(message.body)
      [] message.tag = CurrentMovementMessageCode2 -> EncodeCurrentMovementMessage(message.body)
      [] message.tag = ProgramTradingActivityPerInvestorMessageCode -> EncodeProgramTradingActivityPerInvestorMessage(message.body)
      [] message.tag = ProgramTradingActivityPerInvestorMessageCode2 -> EncodeProgramTradingActivityPerInvestorMessage(message.body)
      [] message.tag = ProgramTradingInformationPerIssueAggregatedInformationMessageCode -> EncodeProgramTradingInformationPerIssueAggregatedInformationMessage(message.body)
      [] message.tag = ProgramTradingInformationPerIssueAggregatedInformationMessageCode2 -> EncodeProgramTradingInformationPerIssueAggregatedInformationMessage(message.body)
      [] message.tag = ProgramTradingInformationOfTotalAggregatedInformationMessageCode -> EncodeProgramTradingInformationOfTotalAggregatedInformationMessage(message.body)
      [] message.tag = ProgramTradingInformationOfTotalAggregatedInformationMessageCode2 -> EncodeProgramTradingInformationOfTotalAggregatedInformationMessage(message.body)
      [] message.tag = MarketOperationScheduleMessageCode -> EncodeMarketOperationScheduleMessage(message.body)
      [] message.tag = MarketOperationScheduleMessageCode2 -> EncodeMarketOperationScheduleMessage(message.body)
      [] message.tag = MemberFirmImposingLiftingSanctionsMessageCode -> EncodeMemberFirmImposingLiftingSanctionsMessage(message.body)
      [] message.tag = TopFiveTradersActivitiesMessageCode -> EncodeTopFiveTradersActivitiesMessage(message.body)
      [] message.tag = TopFiveTradersActivitiesMessageCode2 -> EncodeTopFiveTradersActivitiesMessage(message.body)
      [] message.tag = EquitiesBatchDataMessageCode -> EncodeEquitiesBatchDataMessage(message.body)
      [] message.tag = EquitiesBatchDataMessageCode2 -> EncodeEquitiesBatchDataMessage(message.body)
      [] message.tag = EquitiesBatchDataMessageCode3 -> EncodeEquitiesBatchDataMessage(message.body)
      [] message.tag = EquitiesBatchDataMessageCode4 -> EncodeEquitiesBatchDataMessage(message.body)
      [] message.tag = MemberInformationMessageCode -> EncodeMemberInformationMessage(message.body)
      [] message.tag = MemberInformationMessageCode2 -> EncodeMemberInformationMessage(message.body)
      [] message.tag = IssueEventMessageCode -> EncodeIssueEventMessage(message.body)
      [] message.tag = IssueEventMessageCode2 -> EncodeIssueEventMessage(message.body)
      [] message.tag = IssueEventMessageCode3 -> EncodeIssueEventMessage(message.body)
      [] message.tag = IssueEventMessageCode4 -> EncodeIssueEventMessage(message.body)
      [] message.tag = BlockBasketTradeDataMessageCode -> EncodeBlockBasketTradeDataMessage(message.body)
      [] message.tag = BlockBasketTradeDataMessageCode2 -> EncodeBlockBasketTradeDataMessage(message.body)
      [] message.tag = InvestorActivitiesPerAnIssueEodMessageCode -> EncodeInvestorActivitiesPerAnIssueEodMessage(message.body)
      [] message.tag = InvestorActivitiesPerAnIssueEodMessageCode2 -> EncodeInvestorActivitiesPerAnIssueEodMessage(message.body)
      [] message.tag = ShortSellingMessageCode -> EncodeShortSellingMessage(message.body)
      [] message.tag = ShortSellingMessageCode2 -> EncodeShortSellingMessage(message.body)
      [] message.tag = BrokersAcitityInformationMessageCode -> EncodeBrokersAcitityInformationMessage(message.body)
      [] message.tag = BrokersAcitityInformationMessageCode2 -> EncodeBrokersAcitityInformationMessage(message.body)
      [] message.tag = TradingActivityBySessionPerAnIssueMessageCode -> EncodeTradingActivityBySessionPerAnIssueMessage(message.body)
      [] message.tag = TradingActivityBySessionPerAnIssueMessageCode2 -> EncodeTradingActivityBySessionPerAnIssueMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = PollingDataMessageCode -> DecodePollingDataMessage(bytes)
              [] tag = SecuritiesQuote10LevelMessageCode -> DecodeSecuritiesQuote10LevelMessage(bytes)
              [] tag = SecuritiesQuote10LevelMessageCode2 -> DecodeSecuritiesQuote10LevelMessage(bytes)
              [] tag = SecuritiesOrderFilledMessageCode -> DecodeSecuritiesOrderFilledMessage(bytes)
              [] tag = SecuritiesOrderFilledMessageCode2 -> DecodeSecuritiesOrderFilledMessage(bytes)
              [] tag = MarketOperationTsMessageCode -> DecodeMarketOperationTsMessage(bytes)
              [] tag = MarketOperationTsMessageCode2 -> DecodeMarketOperationTsMessage(bytes)
              [] tag = IssueClosingMessageCode -> DecodeIssueClosingMessage(bytes)
              [] tag = IssueClosingMessageCode2 -> DecodeIssueClosingMessage(bytes)
              [] tag = TriggeringRemovingViMessageCode -> DecodeTriggeringRemovingViMessage(bytes)
              [] tag = TriggeringRemovingViMessageCode2 -> DecodeTriggeringRemovingViMessage(bytes)
              [] tag = ClosingPriceTradingQuoteMessageCode -> DecodeClosingPriceTradingQuoteMessage(bytes)
              [] tag = ClosingPriceTradingQuoteMessageCode2 -> DecodeClosingPriceTradingQuoteMessage(bytes)
              [] tag = EquitiesSnapshot10LevelMessageCode -> DecodeEquitiesSnapshot10LevelMessage(bytes)
              [] tag = EquitiesSnapshot10LevelMessageCode2 -> DecodeEquitiesSnapshot10LevelMessage(bytes)
              [] tag = InvestorActivitiesPerAnIndustryMessageCode -> DecodeInvestorActivitiesPerAnIndustryMessage(bytes)
              [] tag = InvestorActivitiesPerAnIndustryMessageCode2 -> DecodeInvestorActivitiesPerAnIndustryMessage(bytes)
              [] tag = CurrentMovementMessageCode -> DecodeCurrentMovementMessage(bytes)
              [] tag = CurrentMovementMessageCode2 -> DecodeCurrentMovementMessage(bytes)
              [] tag = ProgramTradingActivityPerInvestorMessageCode -> DecodeProgramTradingActivityPerInvestorMessage(bytes)
              [] tag = ProgramTradingActivityPerInvestorMessageCode2 -> DecodeProgramTradingActivityPerInvestorMessage(bytes)
              [] tag = ProgramTradingInformationPerIssueAggregatedInformationMessageCode -> DecodeProgramTradingInformationPerIssueAggregatedInformationMessage(bytes)
              [] tag = ProgramTradingInformationPerIssueAggregatedInformationMessageCode2 -> DecodeProgramTradingInformationPerIssueAggregatedInformationMessage(bytes)
              [] tag = ProgramTradingInformationOfTotalAggregatedInformationMessageCode -> DecodeProgramTradingInformationOfTotalAggregatedInformationMessage(bytes)
              [] tag = ProgramTradingInformationOfTotalAggregatedInformationMessageCode2 -> DecodeProgramTradingInformationOfTotalAggregatedInformationMessage(bytes)
              [] tag = MarketOperationScheduleMessageCode -> DecodeMarketOperationScheduleMessage(bytes)
              [] tag = MarketOperationScheduleMessageCode2 -> DecodeMarketOperationScheduleMessage(bytes)
              [] tag = MemberFirmImposingLiftingSanctionsMessageCode -> DecodeMemberFirmImposingLiftingSanctionsMessage(bytes)
              [] tag = TopFiveTradersActivitiesMessageCode -> DecodeTopFiveTradersActivitiesMessage(bytes)
              [] tag = TopFiveTradersActivitiesMessageCode2 -> DecodeTopFiveTradersActivitiesMessage(bytes)
              [] tag = EquitiesBatchDataMessageCode -> DecodeEquitiesBatchDataMessage(bytes)
              [] tag = EquitiesBatchDataMessageCode2 -> DecodeEquitiesBatchDataMessage(bytes)
              [] tag = EquitiesBatchDataMessageCode3 -> DecodeEquitiesBatchDataMessage(bytes)
              [] tag = EquitiesBatchDataMessageCode4 -> DecodeEquitiesBatchDataMessage(bytes)
              [] tag = MemberInformationMessageCode -> DecodeMemberInformationMessage(bytes)
              [] tag = MemberInformationMessageCode2 -> DecodeMemberInformationMessage(bytes)
              [] tag = IssueEventMessageCode -> DecodeIssueEventMessage(bytes)
              [] tag = IssueEventMessageCode2 -> DecodeIssueEventMessage(bytes)
              [] tag = IssueEventMessageCode3 -> DecodeIssueEventMessage(bytes)
              [] tag = IssueEventMessageCode4 -> DecodeIssueEventMessage(bytes)
              [] tag = BlockBasketTradeDataMessageCode -> DecodeBlockBasketTradeDataMessage(bytes)
              [] tag = BlockBasketTradeDataMessageCode2 -> DecodeBlockBasketTradeDataMessage(bytes)
              [] tag = InvestorActivitiesPerAnIssueEodMessageCode -> DecodeInvestorActivitiesPerAnIssueEodMessage(bytes)
              [] tag = InvestorActivitiesPerAnIssueEodMessageCode2 -> DecodeInvestorActivitiesPerAnIssueEodMessage(bytes)
              [] tag = ShortSellingMessageCode -> DecodeShortSellingMessage(bytes)
              [] tag = ShortSellingMessageCode2 -> DecodeShortSellingMessage(bytes)
              [] tag = BrokersAcitityInformationMessageCode -> DecodeBrokersAcitityInformationMessage(bytes)
              [] tag = BrokersAcitityInformationMessageCode2 -> DecodeBrokersAcitityInformationMessage(bytes)
              [] tag = TradingActivityBySessionPerAnIssueMessageCode -> DecodeTradingActivityBySessionPerAnIssueMessage(bytes)
              [] tag = TradingActivityBySessionPerAnIssueMessageCode2 -> DecodeTradingActivityBySessionPerAnIssueMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> PollingDataMessageCode, body |-> ZeroPollingDataMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> PollingDataMessageCode, body |-> one] : one \in CheckedPollingDataMessage }
        \cup { [tag |-> SecuritiesQuote10LevelMessageCode, body |-> one] : one \in CheckedSecuritiesQuote10LevelMessage }
        \cup { [tag |-> SecuritiesQuote10LevelMessageCode2, body |-> one] : one \in CheckedSecuritiesQuote10LevelMessage }
        \cup { [tag |-> SecuritiesOrderFilledMessageCode, body |-> one] : one \in CheckedSecuritiesOrderFilledMessage }
        \cup { [tag |-> SecuritiesOrderFilledMessageCode2, body |-> one] : one \in CheckedSecuritiesOrderFilledMessage }
        \cup { [tag |-> MarketOperationTsMessageCode, body |-> one] : one \in CheckedMarketOperationTsMessage }
        \cup { [tag |-> MarketOperationTsMessageCode2, body |-> one] : one \in CheckedMarketOperationTsMessage }
        \cup { [tag |-> IssueClosingMessageCode, body |-> one] : one \in CheckedIssueClosingMessage }
        \cup { [tag |-> IssueClosingMessageCode2, body |-> one] : one \in CheckedIssueClosingMessage }
        \cup { [tag |-> TriggeringRemovingViMessageCode, body |-> one] : one \in CheckedTriggeringRemovingViMessage }
        \cup { [tag |-> TriggeringRemovingViMessageCode2, body |-> one] : one \in CheckedTriggeringRemovingViMessage }
        \cup { [tag |-> ClosingPriceTradingQuoteMessageCode, body |-> one] : one \in CheckedClosingPriceTradingQuoteMessage }
        \cup { [tag |-> ClosingPriceTradingQuoteMessageCode2, body |-> one] : one \in CheckedClosingPriceTradingQuoteMessage }
        \cup { [tag |-> EquitiesSnapshot10LevelMessageCode, body |-> one] : one \in CheckedEquitiesSnapshot10LevelMessage }
        \cup { [tag |-> EquitiesSnapshot10LevelMessageCode2, body |-> one] : one \in CheckedEquitiesSnapshot10LevelMessage }
        \cup { [tag |-> InvestorActivitiesPerAnIndustryMessageCode, body |-> one] : one \in CheckedInvestorActivitiesPerAnIndustryMessage }
        \cup { [tag |-> InvestorActivitiesPerAnIndustryMessageCode2, body |-> one] : one \in CheckedInvestorActivitiesPerAnIndustryMessage }
        \cup { [tag |-> CurrentMovementMessageCode, body |-> one] : one \in CheckedCurrentMovementMessage }
        \cup { [tag |-> CurrentMovementMessageCode2, body |-> one] : one \in CheckedCurrentMovementMessage }
        \cup { [tag |-> ProgramTradingActivityPerInvestorMessageCode, body |-> one] : one \in CheckedProgramTradingActivityPerInvestorMessage }
        \cup { [tag |-> ProgramTradingActivityPerInvestorMessageCode2, body |-> one] : one \in CheckedProgramTradingActivityPerInvestorMessage }
        \cup { [tag |-> ProgramTradingInformationPerIssueAggregatedInformationMessageCode, body |-> one] : one \in CheckedProgramTradingInformationPerIssueAggregatedInformationMessage }
        \cup { [tag |-> ProgramTradingInformationPerIssueAggregatedInformationMessageCode2, body |-> one] : one \in CheckedProgramTradingInformationPerIssueAggregatedInformationMessage }
        \cup { [tag |-> ProgramTradingInformationOfTotalAggregatedInformationMessageCode, body |-> one] : one \in CheckedProgramTradingInformationOfTotalAggregatedInformationMessage }
        \cup { [tag |-> ProgramTradingInformationOfTotalAggregatedInformationMessageCode2, body |-> one] : one \in CheckedProgramTradingInformationOfTotalAggregatedInformationMessage }
        \cup { [tag |-> MarketOperationScheduleMessageCode, body |-> one] : one \in CheckedMarketOperationScheduleMessage }
        \cup { [tag |-> MarketOperationScheduleMessageCode2, body |-> one] : one \in CheckedMarketOperationScheduleMessage }
        \cup { [tag |-> MemberFirmImposingLiftingSanctionsMessageCode, body |-> one] : one \in CheckedMemberFirmImposingLiftingSanctionsMessage }
        \cup { [tag |-> TopFiveTradersActivitiesMessageCode, body |-> one] : one \in CheckedTopFiveTradersActivitiesMessage }
        \cup { [tag |-> TopFiveTradersActivitiesMessageCode2, body |-> one] : one \in CheckedTopFiveTradersActivitiesMessage }
        \cup { [tag |-> EquitiesBatchDataMessageCode, body |-> one] : one \in CheckedEquitiesBatchDataMessage }
        \cup { [tag |-> EquitiesBatchDataMessageCode2, body |-> one] : one \in CheckedEquitiesBatchDataMessage }
        \cup { [tag |-> EquitiesBatchDataMessageCode3, body |-> one] : one \in CheckedEquitiesBatchDataMessage }
        \cup { [tag |-> EquitiesBatchDataMessageCode4, body |-> one] : one \in CheckedEquitiesBatchDataMessage }
        \cup { [tag |-> MemberInformationMessageCode, body |-> one] : one \in CheckedMemberInformationMessage }
        \cup { [tag |-> MemberInformationMessageCode2, body |-> one] : one \in CheckedMemberInformationMessage }
        \cup { [tag |-> IssueEventMessageCode, body |-> one] : one \in CheckedIssueEventMessage }
        \cup { [tag |-> IssueEventMessageCode2, body |-> one] : one \in CheckedIssueEventMessage }
        \cup { [tag |-> IssueEventMessageCode3, body |-> one] : one \in CheckedIssueEventMessage }
        \cup { [tag |-> IssueEventMessageCode4, body |-> one] : one \in CheckedIssueEventMessage }
        \cup { [tag |-> BlockBasketTradeDataMessageCode, body |-> one] : one \in CheckedBlockBasketTradeDataMessage }
        \cup { [tag |-> BlockBasketTradeDataMessageCode2, body |-> one] : one \in CheckedBlockBasketTradeDataMessage }
        \cup { [tag |-> InvestorActivitiesPerAnIssueEodMessageCode, body |-> one] : one \in CheckedInvestorActivitiesPerAnIssueEodMessage }
        \cup { [tag |-> InvestorActivitiesPerAnIssueEodMessageCode2, body |-> one] : one \in CheckedInvestorActivitiesPerAnIssueEodMessage }
        \cup { [tag |-> ShortSellingMessageCode, body |-> one] : one \in CheckedShortSellingMessage }
        \cup { [tag |-> ShortSellingMessageCode2, body |-> one] : one \in CheckedShortSellingMessage }
        \cup { [tag |-> BrokersAcitityInformationMessageCode, body |-> one] : one \in CheckedBrokersAcitityInformationMessage }
        \cup { [tag |-> BrokersAcitityInformationMessageCode2, body |-> one] : one \in CheckedBrokersAcitityInformationMessage }
        \cup { [tag |-> TradingActivityBySessionPerAnIssueMessageCode, body |-> one] : one \in CheckedTradingActivityBySessionPerAnIssueMessage }
        \cup { [tag |-> TradingActivityBySessionPerAnIssueMessageCode2, body |-> one] : one \in CheckedTradingActivityBySessionPerAnIssueMessage }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ payload : Payload ]

EncodePacket(message) ==
    message.payload.tag
        \o EncodePayload(message.payload)

DecodePacket(bytes) ==
    LET trCode == ReadBytes(bytes, 5) IN IF ~trCode.ok THEN Fail ELSE
    LET payload == DecodePayload(trCode.value, trCode.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ payload |-> payload.value ], payload.rest)

ZeroPacket ==
    [ payload |-> ZeroPayload ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Packet, written one after another *)
RECURSIVE EncodePacketList(_)
EncodePacketList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodePacket(Head(messages)) \o EncodePacketList(Tail(messages))

(* As many Packet as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadPacketAll(_)
ReadPacketAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodePacket(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadPacketAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Packet of each kind, for the lists that carry them *)
OnePacket ==
    { [ZeroPacket EXCEPT !.payload = [tag |-> PollingDataMessageCode, body |-> ZeroPollingDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> SecuritiesQuote10LevelMessageCode, body |-> ZeroSecuritiesQuote10LevelMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> SecuritiesQuote10LevelMessageCode2, body |-> ZeroSecuritiesQuote10LevelMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> SecuritiesOrderFilledMessageCode, body |-> ZeroSecuritiesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> SecuritiesOrderFilledMessageCode2, body |-> ZeroSecuritiesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MarketOperationTsMessageCode, body |-> ZeroMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MarketOperationTsMessageCode2, body |-> ZeroMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> IssueClosingMessageCode, body |-> ZeroIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> IssueClosingMessageCode2, body |-> ZeroIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> TriggeringRemovingViMessageCode, body |-> ZeroTriggeringRemovingViMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> TriggeringRemovingViMessageCode2, body |-> ZeroTriggeringRemovingViMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ClosingPriceTradingQuoteMessageCode, body |-> ZeroClosingPriceTradingQuoteMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ClosingPriceTradingQuoteMessageCode2, body |-> ZeroClosingPriceTradingQuoteMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquitiesSnapshot10LevelMessageCode, body |-> ZeroEquitiesSnapshot10LevelMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquitiesSnapshot10LevelMessageCode2, body |-> ZeroEquitiesSnapshot10LevelMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> InvestorActivitiesPerAnIndustryMessageCode, body |-> ZeroInvestorActivitiesPerAnIndustryMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> InvestorActivitiesPerAnIndustryMessageCode2, body |-> ZeroInvestorActivitiesPerAnIndustryMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> CurrentMovementMessageCode, body |-> ZeroCurrentMovementMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> CurrentMovementMessageCode2, body |-> ZeroCurrentMovementMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ProgramTradingActivityPerInvestorMessageCode, body |-> ZeroProgramTradingActivityPerInvestorMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ProgramTradingActivityPerInvestorMessageCode2, body |-> ZeroProgramTradingActivityPerInvestorMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ProgramTradingInformationPerIssueAggregatedInformationMessageCode, body |-> ZeroProgramTradingInformationPerIssueAggregatedInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ProgramTradingInformationPerIssueAggregatedInformationMessageCode2, body |-> ZeroProgramTradingInformationPerIssueAggregatedInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ProgramTradingInformationOfTotalAggregatedInformationMessageCode, body |-> ZeroProgramTradingInformationOfTotalAggregatedInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ProgramTradingInformationOfTotalAggregatedInformationMessageCode2, body |-> ZeroProgramTradingInformationOfTotalAggregatedInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MarketOperationScheduleMessageCode, body |-> ZeroMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MarketOperationScheduleMessageCode2, body |-> ZeroMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MemberFirmImposingLiftingSanctionsMessageCode, body |-> ZeroMemberFirmImposingLiftingSanctionsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> TopFiveTradersActivitiesMessageCode, body |-> ZeroTopFiveTradersActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> TopFiveTradersActivitiesMessageCode2, body |-> ZeroTopFiveTradersActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquitiesBatchDataMessageCode, body |-> ZeroEquitiesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquitiesBatchDataMessageCode2, body |-> ZeroEquitiesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquitiesBatchDataMessageCode3, body |-> ZeroEquitiesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquitiesBatchDataMessageCode4, body |-> ZeroEquitiesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MemberInformationMessageCode, body |-> ZeroMemberInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MemberInformationMessageCode2, body |-> ZeroMemberInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> IssueEventMessageCode, body |-> ZeroIssueEventMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> IssueEventMessageCode2, body |-> ZeroIssueEventMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> IssueEventMessageCode3, body |-> ZeroIssueEventMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> IssueEventMessageCode4, body |-> ZeroIssueEventMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BlockBasketTradeDataMessageCode, body |-> ZeroBlockBasketTradeDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BlockBasketTradeDataMessageCode2, body |-> ZeroBlockBasketTradeDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> InvestorActivitiesPerAnIssueEodMessageCode, body |-> ZeroInvestorActivitiesPerAnIssueEodMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> InvestorActivitiesPerAnIssueEodMessageCode2, body |-> ZeroInvestorActivitiesPerAnIssueEodMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ShortSellingMessageCode, body |-> ZeroShortSellingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ShortSellingMessageCode2, body |-> ZeroShortSellingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BrokersAcitityInformationMessageCode, body |-> ZeroBrokersAcitityInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BrokersAcitityInformationMessageCode2, body |-> ZeroBrokersAcitityInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> TradingActivityBySessionPerAnIssueMessageCode, body |-> ZeroTradingActivityBySessionPerAnIssueMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> TradingActivityBySessionPerAnIssueMessageCode2, body |-> ZeroTradingActivityBySessionPerAnIssueMessage]] }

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

(* Every Polling Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPollingDataMessage ==
    \A message \in CheckedPollingDataMessage :
        LET read == DecodePollingDataMessage(EncodePollingDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Securities Quote 10 Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecuritiesQuote10LevelMessage ==
    \A message \in CheckedSecuritiesQuote10LevelMessage :
        LET read == DecodeSecuritiesQuote10LevelMessage(EncodeSecuritiesQuote10LevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Securities Order Filled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecuritiesOrderFilledMessage ==
    \A message \in CheckedSecuritiesOrderFilledMessage :
        LET read == DecodeSecuritiesOrderFilledMessage(EncodeSecuritiesOrderFilledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Operation Ts Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketOperationTsMessage ==
    \A message \in CheckedMarketOperationTsMessage :
        LET read == DecodeMarketOperationTsMessage(EncodeMarketOperationTsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Issue Closing Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIssueClosingMessage ==
    \A message \in CheckedIssueClosingMessage :
        LET read == DecodeIssueClosingMessage(EncodeIssueClosingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Triggering Removing Vi Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTriggeringRemovingViMessage ==
    \A message \in CheckedTriggeringRemovingViMessage :
        LET read == DecodeTriggeringRemovingViMessage(EncodeTriggeringRemovingViMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Closing Price Trading Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripClosingPriceTradingQuoteMessage ==
    \A message \in CheckedClosingPriceTradingQuoteMessage :
        LET read == DecodeClosingPriceTradingQuoteMessage(EncodeClosingPriceTradingQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Equities Snapshot 10 Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEquitiesSnapshot10LevelMessage ==
    \A message \in CheckedEquitiesSnapshot10LevelMessage :
        LET read == DecodeEquitiesSnapshot10LevelMessage(EncodeEquitiesSnapshot10LevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Investor Activities Per An Industry Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInvestorActivitiesPerAnIndustryMessage ==
    \A message \in CheckedInvestorActivitiesPerAnIndustryMessage :
        LET read == DecodeInvestorActivitiesPerAnIndustryMessage(EncodeInvestorActivitiesPerAnIndustryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Current Movement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCurrentMovementMessage ==
    \A message \in CheckedCurrentMovementMessage :
        LET read == DecodeCurrentMovementMessage(EncodeCurrentMovementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Program Trading Activity Per Investor Message decodes back to what was encoded, and leaves nothing over *)
RoundTripProgramTradingActivityPerInvestorMessage ==
    \A message \in CheckedProgramTradingActivityPerInvestorMessage :
        LET read == DecodeProgramTradingActivityPerInvestorMessage(EncodeProgramTradingActivityPerInvestorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Program Trading Information Per Issue Aggregated Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripProgramTradingInformationPerIssueAggregatedInformationMessage ==
    \A message \in CheckedProgramTradingInformationPerIssueAggregatedInformationMessage :
        LET read == DecodeProgramTradingInformationPerIssueAggregatedInformationMessage(EncodeProgramTradingInformationPerIssueAggregatedInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Program Trading Information Of Total Aggregated Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripProgramTradingInformationOfTotalAggregatedInformationMessage ==
    \A message \in CheckedProgramTradingInformationOfTotalAggregatedInformationMessage :
        LET read == DecodeProgramTradingInformationOfTotalAggregatedInformationMessage(EncodeProgramTradingInformationOfTotalAggregatedInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Operation Schedule Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketOperationScheduleMessage ==
    \A message \in CheckedMarketOperationScheduleMessage :
        LET read == DecodeMarketOperationScheduleMessage(EncodeMarketOperationScheduleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Member Firm Imposing Lifting Sanctions Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMemberFirmImposingLiftingSanctionsMessage ==
    \A message \in CheckedMemberFirmImposingLiftingSanctionsMessage :
        LET read == DecodeMemberFirmImposingLiftingSanctionsMessage(EncodeMemberFirmImposingLiftingSanctionsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Top Five Traders Activities Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTopFiveTradersActivitiesMessage ==
    \A message \in CheckedTopFiveTradersActivitiesMessage :
        LET read == DecodeTopFiveTradersActivitiesMessage(EncodeTopFiveTradersActivitiesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Equities Batch Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEquitiesBatchDataMessage ==
    \A message \in CheckedEquitiesBatchDataMessage :
        LET read == DecodeEquitiesBatchDataMessage(EncodeEquitiesBatchDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Member Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMemberInformationMessage ==
    \A message \in CheckedMemberInformationMessage :
        LET read == DecodeMemberInformationMessage(EncodeMemberInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Issue Event Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIssueEventMessage ==
    \A message \in CheckedIssueEventMessage :
        LET read == DecodeIssueEventMessage(EncodeIssueEventMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Basket Trade Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockBasketTradeDataMessage ==
    \A message \in CheckedBlockBasketTradeDataMessage :
        LET read == DecodeBlockBasketTradeDataMessage(EncodeBlockBasketTradeDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Investor Activities Per An Issue Eod Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInvestorActivitiesPerAnIssueEodMessage ==
    \A message \in CheckedInvestorActivitiesPerAnIssueEodMessage :
        LET read == DecodeInvestorActivitiesPerAnIssueEodMessage(EncodeInvestorActivitiesPerAnIssueEodMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Selling Message decodes back to what was encoded, and leaves nothing over *)
RoundTripShortSellingMessage ==
    \A message \in CheckedShortSellingMessage :
        LET read == DecodeShortSellingMessage(EncodeShortSellingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Brokers Acitity Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBrokersAcitityInformationMessage ==
    \A message \in CheckedBrokersAcitityInformationMessage :
        LET read == DecodeBrokersAcitityInformationMessage(EncodeBrokersAcitityInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Activity By Session Per An Issue Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingActivityBySessionPerAnIssueMessage ==
    \A message \in CheckedTradingActivityBySessionPerAnIssueMessage :
        LET read == DecodeTradingActivityBySessionPerAnIssueMessage(EncodeTradingActivityBySessionPerAnIssueMessage(message))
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

(* A Payload is selected by the TR Code it is written under *)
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

(* The same bytes, each holding which 256 its position is in *)
Paged(first, width) == [index \in 1 .. width |-> (first + index - 2) \div 256]

(* Polling Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPollingDataMessage ==
    << [ value |-> [ currentTime1MinuteInterval |-> Placed(1, 4),
                     endKeyword                 |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Polling Data Message writes every byte where the model places it, and reads it from there *)
LayoutPollingDataMessage ==
    \A at \in DOMAIN LaidPollingDataMessage :
        LET laid == LaidPollingDataMessage[at]
            read == DecodePollingDataMessage(laid.sent)
        IN  /\ EncodePollingDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Securities Quote 10 Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecuritiesQuote10LevelMessage ==
    LET first ==
            [ messageSequenceNumber                          |-> Placed(1, 8),
              boardId                                        |-> Placed(9, 2),
              sessionId                                      |-> Placed(11, 2),
              isinCode                                       |-> Placed(13, 12),
              aDesignatedNumberForAnIssueFromKrx             |-> Placed(25, 6),
              processingTimeOfTradingSystem                  |-> Placed(31, 12),
              askLevel1Price                                 |-> Placed(43, 11),
              bidLevel1Price                                 |-> Placed(54, 11),
              askLevel1Volume                                |-> Placed(65, 12),
              bidLevel1Volume                                |-> Placed(77, 12),
              askLevel2Price                                 |-> Placed(89, 11),
              bidLevel2Price                                 |-> Placed(100, 11),
              askLevel2Volume                                |-> Placed(111, 12),
              bidLevel2Volume                                |-> Placed(123, 12),
              askLevel3Price                                 |-> Placed(135, 11),
              bidLevel3Price                                 |-> Placed(146, 11),
              askLevel3Volume                                |-> Placed(157, 12),
              bidLevel3Volume                                |-> Placed(169, 12),
              askLevel4Price                                 |-> Placed(181, 11),
              bidLevel4Price                                 |-> Placed(192, 11),
              askLevel4Volume                                |-> Placed(203, 12),
              bidLevel4Volume                                |-> Placed(215, 12),
              askLevel5Price                                 |-> Placed(227, 11),
              bidLevel5Price                                 |-> Placed(238, 11),
              askLevel5Volume                                |-> Placed(249, 12),
              bidLevel5Volume                                |-> Placed(261, 12),
              askLevel6Price                                 |-> Placed(273, 11),
              bidLevel6Price                                 |-> Placed(284, 11),
              askLevel6Volume                                |-> Placed(295, 12),
              bidLevel6Volume                                |-> Placed(307, 12),
              askLevel7Price                                 |-> Placed(319, 11),
              bidLevel7Price                                 |-> Placed(330, 11),
              askLevel7Volume                                |-> Placed(341, 12),
              bidLevel7Volume                                |-> Placed(353, 12),
              askLevel8Price                                 |-> Placed(365, 11),
              bidLevel8Price                                 |-> Placed(376, 11),
              askLevel8Volume                                |-> Placed(387, 12),
              bidLevel8Volume                                |-> Placed(399, 12),
              askLevel9Price                                 |-> Placed(411, 11),
              bidLevel9Price                                 |-> Placed(422, 11),
              askLevel9Volume                                |-> Placed(433, 12),
              bidLevel9Volume                                |-> Placed(445, 12),
              askLevel10Price                                |-> Placed(457, 11),
              bidLevel10Price                                |-> Placed(468, 11),
              askLevel10Volume                               |-> Placed(479, 12),
              bidLevel10Volume                               |-> Placed(491, 12),
              totalAskVolume                                 |-> Placed(503, 12),
              totalBidVolume                                 |-> Placed(515, 12),
              estimatedTradingPrice                          |-> Placed(527, 11),
              estimatedTradingVolume                         |-> Placed(538, 12),
              midPrice                                       |-> Placed(550, 11),
              totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> Placed(561, 12),
              totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> Placed(573, 12),
              endKeyword                                     |-> Placed(585, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 585) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssueFromKrx = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.askLevel1Price = Paged(43, 11), !.bidLevel1Price = Paged(54, 11), !.askLevel1Volume = Paged(65, 12), !.bidLevel1Volume = Paged(77, 12), !.askLevel2Price = Paged(89, 11), !.bidLevel2Price = Paged(100, 11), !.askLevel2Volume = Paged(111, 12), !.bidLevel2Volume = Paged(123, 12), !.askLevel3Price = Paged(135, 11), !.bidLevel3Price = Paged(146, 11), !.askLevel3Volume = Paged(157, 12), !.bidLevel3Volume = Paged(169, 12), !.askLevel4Price = Paged(181, 11), !.bidLevel4Price = Paged(192, 11), !.askLevel4Volume = Paged(203, 12), !.bidLevel4Volume = Paged(215, 12), !.askLevel5Price = Paged(227, 11), !.bidLevel5Price = Paged(238, 11), !.askLevel5Volume = Paged(249, 12), !.bidLevel5Volume = Paged(261, 12), !.askLevel6Price = Paged(273, 11), !.bidLevel6Price = Paged(284, 11), !.askLevel6Volume = Paged(295, 12), !.bidLevel6Volume = Paged(307, 12), !.askLevel7Price = Paged(319, 11), !.bidLevel7Price = Paged(330, 11), !.askLevel7Volume = Paged(341, 12), !.bidLevel7Volume = Paged(353, 12), !.askLevel8Price = Paged(365, 11), !.bidLevel8Price = Paged(376, 11), !.askLevel8Volume = Paged(387, 12), !.bidLevel8Volume = Paged(399, 12), !.askLevel9Price = Paged(411, 11), !.bidLevel9Price = Paged(422, 11), !.askLevel9Volume = Paged(433, 12), !.bidLevel9Volume = Paged(445, 12), !.askLevel10Price = Paged(457, 11), !.bidLevel10Price = Paged(468, 11), !.askLevel10Volume = Paged(479, 12), !.bidLevel10Volume = Paged(491, 12), !.totalAskVolume = Paged(503, 12), !.totalBidVolume = Paged(515, 12), !.estimatedTradingPrice = Paged(527, 11), !.estimatedTradingVolume = Paged(538, 12), !.midPrice = Paged(550, 11), !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = Paged(561, 12), !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = Paged(573, 12), !.endKeyword = Paged(585, 1)],
         sent  |-> Paged(1, 585) ] >>

(* Securities Quote 10 Level Message writes every byte where the model places it, and reads it from there *)
LayoutSecuritiesQuote10LevelMessage ==
    \A at \in DOMAIN LaidSecuritiesQuote10LevelMessage :
        LET laid == LaidSecuritiesQuote10LevelMessage[at]
            read == DecodeSecuritiesQuote10LevelMessage(laid.sent)
        IN  /\ EncodeSecuritiesQuote10LevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Securities Order Filled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecuritiesOrderFilledMessage ==
    << [ value |-> [ messageSequenceNumber              |-> Placed(1, 8),
                     boardId                            |-> Placed(9, 2),
                     sessionId                          |-> Placed(11, 2),
                     isinCode                           |-> Placed(13, 12),
                     aDesignatedNumberForAnIssueFromKrx |-> Placed(25, 6),
                     processingTimeOfTradingSystem      |-> Placed(31, 12),
                     priceChangeAgainstPreviousDay      |-> Placed(43, 1),
                     aPriceChangeAgainstThePreviousDay  |-> Placed(44, 11),
                     tradingPrice                       |-> Placed(55, 11),
                     tradingVolume                      |-> Placed(66, 10),
                     openingPrice                       |-> Placed(76, 11),
                     todaysHigh                         |-> Placed(87, 11),
                     todaysLow                          |-> Placed(98, 11),
                     accumulatedTradingVolume           |-> Placed(109, 12),
                     accumulatedTradingValue            |-> Placed(121, 22),
                     finalAskBidTypeCode                |-> Placed(143, 1),
                     lpHoldingQuantity                  |-> Placed(144, 15),
                     theBestAsk                         |-> Placed(159, 11),
                     theBestBid                         |-> Placed(170, 11),
                     endKeyword                         |-> Placed(181, 1) ],
         sent  |-> Placed(1, 181) ] >>

(* Securities Order Filled Message writes every byte where the model places it, and reads it from there *)
LayoutSecuritiesOrderFilledMessage ==
    \A at \in DOMAIN LaidSecuritiesOrderFilledMessage :
        LET laid == LaidSecuritiesOrderFilledMessage[at]
            read == DecodeSecuritiesOrderFilledMessage(laid.sent)
        IN  /\ EncodeSecuritiesOrderFilledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Operation Ts Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketOperationTsMessage ==
    << [ value |-> [ messageSequenceNumber              |-> Placed(1, 8),
                     boardId                            |-> Placed(9, 2),
                     sessionId                          |-> Placed(11, 2),
                     isinCode                           |-> Placed(13, 12),
                     aDesignatedNumberForAnIssueFromKrx |-> Placed(25, 6),
                     processingTimeOfTradingSystem      |-> Placed(31, 12),
                     boardEventId                       |-> Placed(43, 3),
                     startTimeOfABoardEvent             |-> Placed(46, 9),
                     boardEventGroupCode                |-> Placed(55, 5),
                     tradingHaltReasonCode              |-> Placed(60, 3),
                     endKeyword                         |-> Placed(63, 1) ],
         sent  |-> Placed(1, 63) ] >>

(* Market Operation Ts Message writes every byte where the model places it, and reads it from there *)
LayoutMarketOperationTsMessage ==
    \A at \in DOMAIN LaidMarketOperationTsMessage :
        LET laid == LaidMarketOperationTsMessage[at]
            read == DecodeMarketOperationTsMessage(laid.sent)
        IN  /\ EncodeMarketOperationTsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Issue Closing Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIssueClosingMessage ==
    << [ value |-> [ messageSequenceNumber                                    |-> Placed(1, 8),
                     boardId                                                  |-> Placed(9, 2),
                     isinCode                                                 |-> Placed(11, 12),
                     aDesignatedNumberForAnIssueFromKrx                       |-> Placed(23, 6),
                     closingPrice                                             |-> Placed(29, 11),
                     closingPriceTypeCode                                     |-> Placed(40, 1),
                     upperLimitPriceOnTheSinglePriceTradeInTheOffHoursSession |-> Placed(41, 11),
                     lowerLimitPriceOnTheSinglePriceTradeInTheOffHoursSession |-> Placed(52, 11),
                     closingPriceWeightedStockPriceAverage                    |-> Placed(63, 11),
                     closingPriceBasePriceOfBuyIn                             |-> Placed(74, 11),
                     closingPriceUpperLimitOfBuyIn                            |-> Placed(85, 11),
                     closingPriceLowerLimitOfBuyIn                            |-> Placed(96, 11),
                     endKeyword                                               |-> Placed(107, 1) ],
         sent  |-> Placed(1, 107) ] >>

(* Issue Closing Message writes every byte where the model places it, and reads it from there *)
LayoutIssueClosingMessage ==
    \A at \in DOMAIN LaidIssueClosingMessage :
        LET laid == LaidIssueClosingMessage[at]
            read == DecodeIssueClosingMessage(laid.sent)
        IN  /\ EncodeIssueClosingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Triggering Removing Vi Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTriggeringRemovingViMessage ==
    << [ value |-> [ messageSequenceNumber              |-> Placed(1, 8),
                     boardId                            |-> Placed(9, 2),
                     isinCode                           |-> Placed(11, 12),
                     aDesignatedNumberForAnIssueFromKrx |-> Placed(23, 6),
                     processingTimeOfTradingSystem      |-> Placed(29, 12),
                     theTimeEndingVi                    |-> Placed(41, 9),
                     viStatusCode                       |-> Placed(50, 1),
                     viTypeCode                         |-> Placed(51, 1),
                     aBasePriceToTriggerStaticVi        |-> Placed(52, 11),
                     aBasePriceToTriggerDynamicVi       |-> Placed(63, 11),
                     viTriggeringPrice                  |-> Placed(74, 11),
                     disparateRatioToTriggerStaticVi    |-> Placed(85, 13),
                     disparateRatioToTriggerDynamicVi   |-> Placed(98, 13),
                     endKeyword                         |-> Placed(111, 1) ],
         sent  |-> Placed(1, 111) ] >>

(* Triggering Removing Vi Message writes every byte where the model places it, and reads it from there *)
LayoutTriggeringRemovingViMessage ==
    \A at \in DOMAIN LaidTriggeringRemovingViMessage :
        LET laid == LaidTriggeringRemovingViMessage[at]
            read == DecodeTriggeringRemovingViMessage(laid.sent)
        IN  /\ EncodeTriggeringRemovingViMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Closing Price Trading Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidClosingPriceTradingQuoteMessage ==
    << [ value |-> [ messageSequenceNumber              |-> Placed(1, 8),
                     boardId                            |-> Placed(9, 2),
                     isinCode                           |-> Placed(11, 12),
                     aDesignatedNumberForAnIssueFromKrx |-> Placed(23, 6),
                     totalAskVolume                     |-> Placed(29, 12),
                     totalBidVolume                     |-> Placed(41, 12),
                     endKeyword                         |-> Placed(53, 1) ],
         sent  |-> Placed(1, 53) ] >>

(* Closing Price Trading Quote Message writes every byte where the model places it, and reads it from there *)
LayoutClosingPriceTradingQuoteMessage ==
    \A at \in DOMAIN LaidClosingPriceTradingQuoteMessage :
        LET laid == LaidClosingPriceTradingQuoteMessage[at]
            read == DecodeClosingPriceTradingQuoteMessage(laid.sent)
        IN  /\ EncodeClosingPriceTradingQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Equities Snapshot 10 Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEquitiesSnapshot10LevelMessage ==
    LET first ==
            [ boardId                                        |-> Placed(1, 2),
              sessionId                                      |-> Placed(3, 2),
              isinCode                                       |-> Placed(5, 12),
              aDesignatedNumberForAnIssueFromKrx             |-> Placed(17, 6),
              priceChangeAgainstPreviousDay                  |-> Placed(23, 1),
              aPriceChangeAgainstThePreviousDay              |-> Placed(24, 11),
              upperLimitPrice                                |-> Placed(35, 11),
              lowerLimitPrice                                |-> Placed(46, 11),
              currentPrice                                   |-> Placed(57, 11),
              openingPrice                                   |-> Placed(68, 11),
              todaysHigh                                     |-> Placed(79, 11),
              todaysLow                                      |-> Placed(90, 11),
              accumulatedTradingVolume                       |-> Placed(101, 12),
              accumulatedTradingValue                        |-> Placed(113, 22),
              finalAskBidTypeCode                            |-> Placed(135, 1),
              askLevel1Price                                 |-> Placed(136, 11),
              bidLevel1Price                                 |-> Placed(147, 11),
              askLevel1Volume                                |-> Placed(158, 12),
              bidLevel1Volume                                |-> Placed(170, 12),
              askLevel2Price                                 |-> Placed(182, 11),
              bidLevel2Price                                 |-> Placed(193, 11),
              askLevel2Volume                                |-> Placed(204, 12),
              bidLevel2Volume                                |-> Placed(216, 12),
              askLevel3Price                                 |-> Placed(228, 11),
              bidLevel3Price                                 |-> Placed(239, 11),
              askLevel3Volume                                |-> Placed(250, 12),
              bidLevel3Volume                                |-> Placed(262, 12),
              askLevel4Price                                 |-> Placed(274, 11),
              bidLevel4Price                                 |-> Placed(285, 11),
              askLevel4Volume                                |-> Placed(296, 12),
              bidLevel4Volume                                |-> Placed(308, 12),
              askLevel5Price                                 |-> Placed(320, 11),
              bidLevel5Price                                 |-> Placed(331, 11),
              askLevel5Volume                                |-> Placed(342, 12),
              bidLevel5Volume                                |-> Placed(354, 12),
              askLevel6Price                                 |-> Placed(366, 11),
              bidLevel6Price                                 |-> Placed(377, 11),
              askLevel6Volume                                |-> Placed(388, 12),
              bidLevel6Volume                                |-> Placed(400, 12),
              askLevel7Price                                 |-> Placed(412, 11),
              bidLevel7Price                                 |-> Placed(423, 11),
              askLevel7Volume                                |-> Placed(434, 12),
              bidLevel7Volume                                |-> Placed(446, 12),
              askLevel8Price                                 |-> Placed(458, 11),
              bidLevel8Price                                 |-> Placed(469, 11),
              askLevel8Volume                                |-> Placed(480, 12),
              bidLevel8Volume                                |-> Placed(492, 12),
              askLevel9Price                                 |-> Placed(504, 11),
              bidLevel9Price                                 |-> Placed(515, 11),
              askLevel9Volume                                |-> Placed(526, 12),
              bidLevel9Volume                                |-> Placed(538, 12),
              askLevel10Price                                |-> Placed(550, 11),
              bidLevel10Price                                |-> Placed(561, 11),
              askLevel10Volume                               |-> Placed(572, 12),
              bidLevel10Volume                               |-> Placed(584, 12),
              totalAskVolume                                 |-> Placed(596, 12),
              totalBidVolume                                 |-> Placed(608, 12),
              estimatedTradingPrice                          |-> Placed(620, 11),
              estimatedTradingVolume                         |-> Placed(631, 12),
              closingPriceTypeCode                           |-> Placed(643, 1),
              tradingHalt                                    |-> Placed(644, 1),
              midPrice                                       |-> Placed(645, 11),
              totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> Placed(656, 12),
              totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> Placed(668, 12),
              endKeyword                                     |-> Placed(680, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 680) ],
       [ value |-> [first EXCEPT !.boardId = Paged(1, 2), !.sessionId = Paged(3, 2), !.isinCode = Paged(5, 12), !.aDesignatedNumberForAnIssueFromKrx = Paged(17, 6), !.priceChangeAgainstPreviousDay = Paged(23, 1), !.aPriceChangeAgainstThePreviousDay = Paged(24, 11), !.upperLimitPrice = Paged(35, 11), !.lowerLimitPrice = Paged(46, 11), !.currentPrice = Paged(57, 11), !.openingPrice = Paged(68, 11), !.todaysHigh = Paged(79, 11), !.todaysLow = Paged(90, 11), !.accumulatedTradingVolume = Paged(101, 12), !.accumulatedTradingValue = Paged(113, 22), !.finalAskBidTypeCode = Paged(135, 1), !.askLevel1Price = Paged(136, 11), !.bidLevel1Price = Paged(147, 11), !.askLevel1Volume = Paged(158, 12), !.bidLevel1Volume = Paged(170, 12), !.askLevel2Price = Paged(182, 11), !.bidLevel2Price = Paged(193, 11), !.askLevel2Volume = Paged(204, 12), !.bidLevel2Volume = Paged(216, 12), !.askLevel3Price = Paged(228, 11), !.bidLevel3Price = Paged(239, 11), !.askLevel3Volume = Paged(250, 12), !.bidLevel3Volume = Paged(262, 12), !.askLevel4Price = Paged(274, 11), !.bidLevel4Price = Paged(285, 11), !.askLevel4Volume = Paged(296, 12), !.bidLevel4Volume = Paged(308, 12), !.askLevel5Price = Paged(320, 11), !.bidLevel5Price = Paged(331, 11), !.askLevel5Volume = Paged(342, 12), !.bidLevel5Volume = Paged(354, 12), !.askLevel6Price = Paged(366, 11), !.bidLevel6Price = Paged(377, 11), !.askLevel6Volume = Paged(388, 12), !.bidLevel6Volume = Paged(400, 12), !.askLevel7Price = Paged(412, 11), !.bidLevel7Price = Paged(423, 11), !.askLevel7Volume = Paged(434, 12), !.bidLevel7Volume = Paged(446, 12), !.askLevel8Price = Paged(458, 11), !.bidLevel8Price = Paged(469, 11), !.askLevel8Volume = Paged(480, 12), !.bidLevel8Volume = Paged(492, 12), !.askLevel9Price = Paged(504, 11), !.bidLevel9Price = Paged(515, 11), !.askLevel9Volume = Paged(526, 12), !.bidLevel9Volume = Paged(538, 12), !.askLevel10Price = Paged(550, 11), !.bidLevel10Price = Paged(561, 11), !.askLevel10Volume = Paged(572, 12), !.bidLevel10Volume = Paged(584, 12), !.totalAskVolume = Paged(596, 12), !.totalBidVolume = Paged(608, 12), !.estimatedTradingPrice = Paged(620, 11), !.estimatedTradingVolume = Paged(631, 12), !.closingPriceTypeCode = Paged(643, 1), !.tradingHalt = Paged(644, 1), !.midPrice = Paged(645, 11), !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = Paged(656, 12), !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = Paged(668, 12), !.endKeyword = Paged(680, 1)],
         sent  |-> Paged(1, 680) ] >>

(* Equities Snapshot 10 Level Message writes every byte where the model places it, and reads it from there *)
LayoutEquitiesSnapshot10LevelMessage ==
    \A at \in DOMAIN LaidEquitiesSnapshot10LevelMessage :
        LET laid == LaidEquitiesSnapshot10LevelMessage[at]
            read == DecodeEquitiesSnapshot10LevelMessage(laid.sent)
        IN  /\ EncodeEquitiesSnapshot10LevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Investor Activities Per An Industry Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInvestorActivitiesPerAnIndustryMessage ==
    << [ value |-> [ calculationTime             |-> Placed(1, 6),
                     investorCode                |-> Placed(7, 4),
                     interfaceIndexId            |-> Placed(11, 6),
                     indexIsinCode               |-> Placed(17, 12),
                     accumulatedAskTradingVolume |-> Placed(29, 12),
                     accumulatedAskTradingValue  |-> Placed(41, 22),
                     accumulatedBidTradingVolume |-> Placed(63, 12),
                     accumulatedBidTradingValue  |-> Placed(75, 22),
                     filler3                     |-> Placed(97, 3),
                     endKeyword                  |-> Placed(100, 1) ],
         sent  |-> Placed(1, 100) ] >>

(* Investor Activities Per An Industry Message writes every byte where the model places it, and reads it from there *)
LayoutInvestorActivitiesPerAnIndustryMessage ==
    \A at \in DOMAIN LaidInvestorActivitiesPerAnIndustryMessage :
        LET laid == LaidInvestorActivitiesPerAnIndustryMessage[at]
            read == DecodeInvestorActivitiesPerAnIndustryMessage(laid.sent)
        IN  /\ EncodeInvestorActivitiesPerAnIndustryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Current Movement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCurrentMovementMessage ==
    << [ value |-> [ totalNumberOfIssues                      |-> Placed(1, 5),
                     numberOfIssuesForMovementCalculation     |-> Placed(6, 5),
                     numberOfIssuesOfUpperLimit               |-> Placed(11, 5),
                     numberOfIssuesOfGoingUp                  |-> Placed(16, 5),
                     numberOfIssuesOfSteadiness               |-> Placed(21, 5),
                     numberOfIssuesOfLowerLimit               |-> Placed(26, 5),
                     numberOfIssuesOfGoingDown                |-> Placed(31, 5),
                     numberOfIssuesHavingQuotes               |-> Placed(36, 5),
                     numberOfIssuesOfWhichQuotesAreIncreasing |-> Placed(41, 5),
                     numberOfIssuesOfWhichQuotesAreDecreasing |-> Placed(46, 5),
                     endKeyword                               |-> Placed(51, 1) ],
         sent  |-> Placed(1, 51) ] >>

(* Current Movement Message writes every byte where the model places it, and reads it from there *)
LayoutCurrentMovementMessage ==
    \A at \in DOMAIN LaidCurrentMovementMessage :
        LET laid == LaidCurrentMovementMessage[at]
            read == DecodeCurrentMovementMessage(laid.sent)
        IN  /\ EncodeCurrentMovementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Program Trading Activity Per Investor Message laid out: what each field holds, and the bytes the model sends it as *)
LaidProgramTradingActivityPerInvestorMessage ==
    << [ value |-> [ calculationTime            |-> Placed(1, 6),
                     investorCode               |-> Placed(7, 4),
                     sellSideArbitrageVolume    |-> Placed(11, 15),
                     sellSideArbitrageValue     |-> Placed(26, 22),
                     sellSideNonArbitrageVolume |-> Placed(48, 15),
                     sellSideNonArbitrageValue  |-> Placed(63, 22),
                     buySideArbitrageVolume     |-> Placed(85, 15),
                     buySideArbitrageValue      |-> Placed(100, 22),
                     buySideNonArbitrageVolume  |-> Placed(122, 15),
                     buySideNonArbitrageValue   |-> Placed(137, 22),
                     endKeyword                 |-> Placed(159, 1) ],
         sent  |-> Placed(1, 159) ] >>

(* Program Trading Activity Per Investor Message writes every byte where the model places it, and reads it from there *)
LayoutProgramTradingActivityPerInvestorMessage ==
    \A at \in DOMAIN LaidProgramTradingActivityPerInvestorMessage :
        LET laid == LaidProgramTradingActivityPerInvestorMessage[at]
            read == DecodeProgramTradingActivityPerInvestorMessage(laid.sent)
        IN  /\ EncodeProgramTradingActivityPerInvestorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Program Trading Information Per Issue Aggregated Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidProgramTradingInformationPerIssueAggregatedInformationMessage ==
    LET first ==
            [ isinCode                                  |-> Placed(1, 12),
              aDesignatedNumberForAnIssueFromKrx        |-> Placed(13, 6),
              sellSideArbitrageTradingRemainingQuantity |-> Placed(19, 15),
              buySideArbitrageTradingRemainingQuantity  |-> Placed(34, 15),
              sellSideNonArbitrageRemainingQuantity     |-> Placed(49, 15),
              buySideNonArbitrageRemainingQuantity      |-> Placed(64, 15),
              sellSideArbitrageQuantity                 |-> Placed(79, 15),
              buySideArbitrageQuantity                  |-> Placed(94, 15),
              sellSideNonArbitrageQuantity              |-> Placed(109, 15),
              buySideNonArbitrageQuantity               |-> Placed(124, 15),
              arbitrageAskTrustTradingVolume            |-> Placed(139, 10),
              arbitrageAskPrincipalTradingVolume        |-> Placed(149, 10),
              arbitrageBidTrustTradingVolume            |-> Placed(159, 10),
              arbitrageBidPrincipalTradingVolume        |-> Placed(169, 10),
              nonArbitrageAskTrustTradingVolume         |-> Placed(179, 10),
              nonArbitrageAskPrincipalTradingVolume     |-> Placed(189, 10),
              nonArbitrageBidTrustTradingVolume         |-> Placed(199, 10),
              nonArbitrageBidPrincipalTradingVolume     |-> Placed(209, 10),
              arbitrageAskTrustTradingValue             |-> Placed(219, 22),
              arbitrageAskPrincipalTradingValue         |-> Placed(241, 22),
              arbitrageBidTrustTradingValue             |-> Placed(263, 22),
              arbitrageBidPrincipalTradingValue         |-> Placed(285, 22),
              nonArbitrageAskTrustTradingValue          |-> Placed(307, 22),
              nonArbitrageAskPrincipalTradingValue      |-> Placed(329, 22),
              nonArbitrageBidTrustTradingValue          |-> Placed(351, 22),
              nonArbitrageBidPrincipalTradingValue      |-> Placed(373, 22),
              endKeyword                                |-> Placed(395, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 395) ],
       [ value |-> [first EXCEPT !.isinCode = Paged(1, 12), !.aDesignatedNumberForAnIssueFromKrx = Paged(13, 6), !.sellSideArbitrageTradingRemainingQuantity = Paged(19, 15), !.buySideArbitrageTradingRemainingQuantity = Paged(34, 15), !.sellSideNonArbitrageRemainingQuantity = Paged(49, 15), !.buySideNonArbitrageRemainingQuantity = Paged(64, 15), !.sellSideArbitrageQuantity = Paged(79, 15), !.buySideArbitrageQuantity = Paged(94, 15), !.sellSideNonArbitrageQuantity = Paged(109, 15), !.buySideNonArbitrageQuantity = Paged(124, 15), !.arbitrageAskTrustTradingVolume = Paged(139, 10), !.arbitrageAskPrincipalTradingVolume = Paged(149, 10), !.arbitrageBidTrustTradingVolume = Paged(159, 10), !.arbitrageBidPrincipalTradingVolume = Paged(169, 10), !.nonArbitrageAskTrustTradingVolume = Paged(179, 10), !.nonArbitrageAskPrincipalTradingVolume = Paged(189, 10), !.nonArbitrageBidTrustTradingVolume = Paged(199, 10), !.nonArbitrageBidPrincipalTradingVolume = Paged(209, 10), !.arbitrageAskTrustTradingValue = Paged(219, 22), !.arbitrageAskPrincipalTradingValue = Paged(241, 22), !.arbitrageBidTrustTradingValue = Paged(263, 22), !.arbitrageBidPrincipalTradingValue = Paged(285, 22), !.nonArbitrageAskTrustTradingValue = Paged(307, 22), !.nonArbitrageAskPrincipalTradingValue = Paged(329, 22), !.nonArbitrageBidTrustTradingValue = Paged(351, 22), !.nonArbitrageBidPrincipalTradingValue = Paged(373, 22), !.endKeyword = Paged(395, 1)],
         sent  |-> Paged(1, 395) ] >>

(* Program Trading Information Per Issue Aggregated Information Message writes every byte where the model places it, and reads it from there *)
LayoutProgramTradingInformationPerIssueAggregatedInformationMessage ==
    \A at \in DOMAIN LaidProgramTradingInformationPerIssueAggregatedInformationMessage :
        LET laid == LaidProgramTradingInformationPerIssueAggregatedInformationMessage[at]
            read == DecodeProgramTradingInformationPerIssueAggregatedInformationMessage(laid.sent)
        IN  /\ EncodeProgramTradingInformationPerIssueAggregatedInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Program Trading Information Of Total Aggregated Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidProgramTradingInformationOfTotalAggregatedInformationMessage ==
    LET first ==
            [ sellSideArbitrageTradingRemainingQuantity |-> Placed(1, 15),
              buySideArbitrageTradingRemainingQuantity  |-> Placed(16, 15),
              sellSideNonArbitrageRemainingQuantity     |-> Placed(31, 15),
              buySideNonArbitrageRemainingQuantity      |-> Placed(46, 15),
              sellSideArbitrageQuantity                 |-> Placed(61, 15),
              buySideArbitrageQuantity                  |-> Placed(76, 15),
              sellSideNonArbitrageQuantity              |-> Placed(91, 15),
              buySideNonArbitrageQuantity               |-> Placed(106, 15),
              arbitrageAskTrustTradingVolume            |-> Placed(121, 10),
              arbitrageAskPrincipalTradingVolume        |-> Placed(131, 10),
              arbitrageBidTrustTradingVolume            |-> Placed(141, 10),
              arbitrageBidPrincipalTradingVolume        |-> Placed(151, 10),
              nonArbitrageAskTrustTradingVolume         |-> Placed(161, 10),
              nonArbitrageAskPrincipalTradingVolume     |-> Placed(171, 10),
              nonArbitrageBidTrustTradingVolume         |-> Placed(181, 10),
              nonArbitrageBidPrincipalTradingVolume     |-> Placed(191, 10),
              arbitrageAskTrustTradingValue             |-> Placed(201, 22),
              arbitrageAskPrincipalTradingValue         |-> Placed(223, 22),
              arbitrageBidTrustTradingValue             |-> Placed(245, 22),
              arbitrageBidPrincipalTradingValue         |-> Placed(267, 22),
              nonArbitrageAskTrustTradingValue          |-> Placed(289, 22),
              nonArbitrageAskPrincipalTradingValue      |-> Placed(311, 22),
              nonArbitrageBidTrustTradingValue          |-> Placed(333, 22),
              nonArbitrageBidPrincipalTradingValue      |-> Placed(355, 22),
              endKeyword                                |-> Placed(377, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 377) ],
       [ value |-> [first EXCEPT !.sellSideArbitrageTradingRemainingQuantity = Paged(1, 15), !.buySideArbitrageTradingRemainingQuantity = Paged(16, 15), !.sellSideNonArbitrageRemainingQuantity = Paged(31, 15), !.buySideNonArbitrageRemainingQuantity = Paged(46, 15), !.sellSideArbitrageQuantity = Paged(61, 15), !.buySideArbitrageQuantity = Paged(76, 15), !.sellSideNonArbitrageQuantity = Paged(91, 15), !.buySideNonArbitrageQuantity = Paged(106, 15), !.arbitrageAskTrustTradingVolume = Paged(121, 10), !.arbitrageAskPrincipalTradingVolume = Paged(131, 10), !.arbitrageBidTrustTradingVolume = Paged(141, 10), !.arbitrageBidPrincipalTradingVolume = Paged(151, 10), !.nonArbitrageAskTrustTradingVolume = Paged(161, 10), !.nonArbitrageAskPrincipalTradingVolume = Paged(171, 10), !.nonArbitrageBidTrustTradingVolume = Paged(181, 10), !.nonArbitrageBidPrincipalTradingVolume = Paged(191, 10), !.arbitrageAskTrustTradingValue = Paged(201, 22), !.arbitrageAskPrincipalTradingValue = Paged(223, 22), !.arbitrageBidTrustTradingValue = Paged(245, 22), !.arbitrageBidPrincipalTradingValue = Paged(267, 22), !.nonArbitrageAskTrustTradingValue = Paged(289, 22), !.nonArbitrageAskPrincipalTradingValue = Paged(311, 22), !.nonArbitrageBidTrustTradingValue = Paged(333, 22), !.nonArbitrageBidPrincipalTradingValue = Paged(355, 22), !.endKeyword = Paged(377, 1)],
         sent  |-> Paged(1, 377) ] >>

(* Program Trading Information Of Total Aggregated Information Message writes every byte where the model places it, and reads it from there *)
LayoutProgramTradingInformationOfTotalAggregatedInformationMessage ==
    \A at \in DOMAIN LaidProgramTradingInformationOfTotalAggregatedInformationMessage :
        LET laid == LaidProgramTradingInformationOfTotalAggregatedInformationMessage[at]
            read == DecodeProgramTradingInformationOfTotalAggregatedInformationMessage(laid.sent)
        IN  /\ EncodeProgramTradingInformationOfTotalAggregatedInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Operation Schedule Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketOperationScheduleMessage ==
    << [ value |-> [ marketOperationProductId                     |-> Placed(1, 3),
                     boardId                                      |-> Placed(4, 2),
                     boardEventId                                 |-> Placed(6, 3),
                     startTimeOfABoardEvent                       |-> Placed(9, 9),
                     boardEventGroupCode                          |-> Placed(18, 5),
                     sessionStartEndCode                          |-> Placed(23, 2),
                     sessionId                                    |-> Placed(25, 2),
                     isinCode                                     |-> Placed(27, 12),
                     isinCodeOfACommonStock                       |-> Placed(39, 12),
                     productId                                    |-> Placed(51, 11),
                     tradingHaltReasonCode                        |-> Placed(62, 3),
                     tradingHaltTypeCode                          |-> Placed(65, 1),
                     stepApplied                                  |-> Placed(66, 2),
                     priceLimitRangeExpansionForBaseIssueTypeCode |-> Placed(68, 1),
                     expectedTimeOfExpandingPriceLimitRange       |-> Placed(69, 9),
                     endKeyword                                   |-> Placed(78, 1) ],
         sent  |-> Placed(1, 78) ] >>

(* Market Operation Schedule Message writes every byte where the model places it, and reads it from there *)
LayoutMarketOperationScheduleMessage ==
    \A at \in DOMAIN LaidMarketOperationScheduleMessage :
        LET laid == LaidMarketOperationScheduleMessage[at]
            read == DecodeMarketOperationScheduleMessage(laid.sent)
        IN  /\ EncodeMarketOperationScheduleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Member Firm Imposing Lifting Sanctions Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMemberFirmImposingLiftingSanctionsMessage ==
    << [ value |-> [ isinCode                           |-> Placed(1, 12),
                     aDesignatedNumberForAnIssueFromKrx |-> Placed(13, 6),
                     disclosingDataTypeCode             |-> Placed(19, 3),
                     disclosureTime                     |-> Placed(22, 9),
                     memberNumber                       |-> Placed(31, 5),
                     memberFirmTrustPrincipalTypeCode   |-> Placed(36, 5),
                     endKeyword                         |-> Placed(41, 1) ],
         sent  |-> Placed(1, 41) ] >>

(* Member Firm Imposing Lifting Sanctions Message writes every byte where the model places it, and reads it from there *)
LayoutMemberFirmImposingLiftingSanctionsMessage ==
    \A at \in DOMAIN LaidMemberFirmImposingLiftingSanctionsMessage :
        LET laid == LaidMemberFirmImposingLiftingSanctionsMessage[at]
            read == DecodeMemberFirmImposingLiftingSanctionsMessage(laid.sent)
        IN  /\ EncodeMemberFirmImposingLiftingSanctionsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Top Five Traders Activities Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTopFiveTradersActivitiesMessage ==
    LET first ==
            [ isinCode                           |-> Placed(1, 12),
              aDesignatedNumberForAnIssueFromKrx |-> Placed(13, 6),
              memberNumber1ForAsk                |-> Placed(19, 5),
              askTradingVolume1                  |-> Placed(24, 12),
              askTradingValue1                   |-> Placed(36, 22),
              memberNumber1ForBid                |-> Placed(58, 5),
              bidTradingVolume1                  |-> Placed(63, 12),
              bidTradingValue1                   |-> Placed(75, 22),
              memberNumber2ForAsk                |-> Placed(97, 5),
              askTradingVolume2                  |-> Placed(102, 12),
              askTradingValue2                   |-> Placed(114, 22),
              memberNumber2ForBid                |-> Placed(136, 5),
              bidTradingVolume2                  |-> Placed(141, 12),
              bidTradingValue2                   |-> Placed(153, 22),
              memberNumber3ForAsk                |-> Placed(175, 5),
              askTradingVolume3                  |-> Placed(180, 12),
              askTradingValue3                   |-> Placed(192, 22),
              memberNumber3ForBid                |-> Placed(214, 5),
              bidTradingVolume3                  |-> Placed(219, 12),
              bidTradingValue3                   |-> Placed(231, 22),
              memberNumber4ForAsk                |-> Placed(253, 5),
              askTradingVolume4                  |-> Placed(258, 12),
              askTradingValue4                   |-> Placed(270, 22),
              memberNumber4ForBid                |-> Placed(292, 5),
              bidTradingVolume4                  |-> Placed(297, 12),
              bidTradingValue4                   |-> Placed(309, 22),
              memberNumber5ForAsk                |-> Placed(331, 5),
              askTradingVolume5                  |-> Placed(336, 12),
              askTradingValue5                   |-> Placed(348, 22),
              memberNumber5ForBid                |-> Placed(370, 5),
              bidTradingVolume5                  |-> Placed(375, 12),
              bidTradingValue5                   |-> Placed(387, 22),
              endKeyword                         |-> Placed(409, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 409) ],
       [ value |-> [first EXCEPT !.isinCode = Paged(1, 12), !.aDesignatedNumberForAnIssueFromKrx = Paged(13, 6), !.memberNumber1ForAsk = Paged(19, 5), !.askTradingVolume1 = Paged(24, 12), !.askTradingValue1 = Paged(36, 22), !.memberNumber1ForBid = Paged(58, 5), !.bidTradingVolume1 = Paged(63, 12), !.bidTradingValue1 = Paged(75, 22), !.memberNumber2ForAsk = Paged(97, 5), !.askTradingVolume2 = Paged(102, 12), !.askTradingValue2 = Paged(114, 22), !.memberNumber2ForBid = Paged(136, 5), !.bidTradingVolume2 = Paged(141, 12), !.bidTradingValue2 = Paged(153, 22), !.memberNumber3ForAsk = Paged(175, 5), !.askTradingVolume3 = Paged(180, 12), !.askTradingValue3 = Paged(192, 22), !.memberNumber3ForBid = Paged(214, 5), !.bidTradingVolume3 = Paged(219, 12), !.bidTradingValue3 = Paged(231, 22), !.memberNumber4ForAsk = Paged(253, 5), !.askTradingVolume4 = Paged(258, 12), !.askTradingValue4 = Paged(270, 22), !.memberNumber4ForBid = Paged(292, 5), !.bidTradingVolume4 = Paged(297, 12), !.bidTradingValue4 = Paged(309, 22), !.memberNumber5ForAsk = Paged(331, 5), !.askTradingVolume5 = Paged(336, 12), !.askTradingValue5 = Paged(348, 22), !.memberNumber5ForBid = Paged(370, 5), !.bidTradingVolume5 = Paged(375, 12), !.bidTradingValue5 = Paged(387, 22), !.endKeyword = Paged(409, 1)],
         sent  |-> Paged(1, 409) ] >>

(* Top Five Traders Activities Message writes every byte where the model places it, and reads it from there *)
LayoutTopFiveTradersActivitiesMessage ==
    \A at \in DOMAIN LaidTopFiveTradersActivitiesMessage :
        LET laid == LaidTopFiveTradersActivitiesMessage[at]
            read == DecodeTopFiveTradersActivitiesMessage(laid.sent)
        IN  /\ EncodeTopFiveTradersActivitiesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Equities Batch Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEquitiesBatchDataMessage ==
    LET first ==
            [ messageSequenceNumber                                  |-> Placed(1, 8),
              totalNumberOfInstrumentsOfTheContract                  |-> Placed(9, 6),
              businessDate                                           |-> Placed(15, 8),
              isinCode                                               |-> Placed(23, 12),
              aDesignatedNumberForAnIssueFromKrx                     |-> Placed(35, 6),
              abbreviatedIssueCode                                   |-> Placed(41, 9),
              abbreviatedIssueName                                   |-> Placed(50, 40),
              abbreviatedIssueNameInEn                               |-> Placed(90, 40),
              groupNumber                                            |-> Placed(130, 5),
              marketOperationProductId                               |-> Placed(135, 3),
              securityGroupId                                        |-> Placed(138, 2),
              unitTrading                                            |-> Placed(140, 1),
              rightsTypeCode                                         |-> Placed(141, 2),
              parValueTypeCode                                       |-> Placed(143, 2),
              anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice |-> Placed(145, 1),
              reevaluationReasonCode                                 |-> Placed(146, 2),
              basePriceChange                                        |-> Placed(148, 1),
              randomEndTriggerCode                                   |-> Placed(149, 1),
              marketAlert                                            |-> Placed(150, 1),
              marketAlertTypeCode                                    |-> Placed(151, 2),
              koreaCorporateGovernanceStockPriceIndexKogi            |-> Placed(153, 1),
              issueForAdministration                                 |-> Placed(154, 1),
              unfaithfulDisclosure                                   |-> Placed(155, 1),
              backDoorListing                                        |-> Placed(156, 1),
              tradingHalt                                            |-> Placed(157, 1),
              industryId                                             |-> Placed(158, 10),
              smallMediumSizedBusiness                               |-> Placed(168, 1),
              sectionTypeCode                                        |-> Placed(169, 1),
              investmentInstitutionTypeCode                          |-> Placed(170, 1),
              basePrice                                              |-> Placed(171, 11),
              yesterdaysClosingPriceTypeCodeKrx                      |-> Placed(182, 1),
              yesterdaysClosingPriceKrx                              |-> Placed(183, 11),
              yesterdaysAccumulatedTradingAmount                     |-> Placed(194, 12),
              yesterdaysAccumulatedTradingValue                      |-> Placed(206, 22),
              upperLimitPrice                                        |-> Placed(228, 11),
              lowerLimitPrice                                        |-> Placed(239, 11),
              substitutePriceOfSecurities                            |-> Placed(250, 11),
              parValue                                               |-> Placed(261, 11),
              issuingPrice                                           |-> Placed(272, 11),
              listingDate                                            |-> Placed(283, 8),
              numberOfListedShares                                   |-> Placed(291, 16),
              liquidationTrade                                       |-> Placed(307, 1),
              theEstablishmentDate                                   |-> Placed(308, 8),
              maturityDate                                           |-> Placed(316, 8),
              exercisingPeriod                                       |-> Placed(324, 8),
              expirationDateForRight                                 |-> Placed(332, 8),
              exercisePriceOfElwOrBw                                 |-> Placed(340, 13),
              capital                                                |-> Placed(353, 22),
              creditOrderPossibility                                 |-> Placed(375, 1),
              limitOrderPermissionTypeCode                           |-> Placed(376, 5),
              marketPriceOrderPermissionTypeCode                     |-> Placed(381, 5),
              conditionedOrderPermissionTypeCode                     |-> Placed(386, 5),
              bestFavorableOrderPermissionTypeCode                   |-> Placed(391, 5),
              firstBestOrderPermissionType                           |-> Placed(396, 5),
              midPriceOrderPermissionTypeCode                        |-> Placed(401, 5),
              stopLimitPriceOrderPermissionTypeCode                  |-> Placed(406, 5),
              capitalIncreaseTypeCode                                |-> Placed(411, 2),
              otherStockTypeCode                                     |-> Placed(413, 1),
              nationalStock                                          |-> Placed(414, 1),
              appraisedPrice                                         |-> Placed(415, 11),
              lowestOrderPrice                                       |-> Placed(426, 11),
              highestOrderPrice                                      |-> Placed(437, 11),
              unitOfVolumeInMainBoard                                |-> Placed(448, 11),
              lotSizeAfterHoursTrading                               |-> Placed(459, 11),
              reiTsTypeCode                                          |-> Placed(470, 1),
              targetStockIsinCode                                    |-> Placed(471, 12),
              currencyIsoCode                                        |-> Placed(483, 3),
              countryCode                                            |-> Placed(486, 3),
              marketMakingPossibility                                |-> Placed(489, 1),
              closingPriceTradingPossibilityInTheAfterHours          |-> Placed(490, 1),
              closingPriceTradingInThePreOpeningMarket               |-> Placed(491, 1),
              blockTradingInThePreOpeningMarket                      |-> Placed(492, 1),
              basketTradingInThePreOpeningMarket                     |-> Placed(493, 1),
              announcementOfEstimatedTradingPrice                    |-> Placed(494, 1),
              shortSelling                                           |-> Placed(495, 1),
              etfTrackingDifference                                  |-> Placed(496, 13),
              regs                                                   |-> Placed(509, 1),
              spac                                                   |-> Placed(510, 1),
              taxTypeCode                                            |-> Placed(511, 1),
              appraisalRatioOfSubstitutePrice                        |-> Placed(512, 13),
              investmentCautionIssue                                 |-> Placed(525, 1),
              delistingDate                                          |-> Placed(526, 8),
              shortTermOverheatIssueTypeCode                         |-> Placed(534, 1),
              etfReplicationMethodsTypeCode                          |-> Placed(535, 1),
              expirationDate                                         |-> Placed(536, 8),
              distributionTypeCode                                   |-> Placed(544, 2),
              calculationOfRedemptionPriceStartDate                  |-> Placed(546, 8),
              calculationOfRedemptionPriceEndDate                    |-> Placed(554, 8),
              etpProductTypeCode                                     |-> Placed(562, 1),
              indexCalculationInstitutionTypeCode                    |-> Placed(563, 2),
              indexMarketClassificationId                            |-> Placed(565, 6),
              indexSequenceNumber                                    |-> Placed(571, 3),
              trackingIndexLeverageInverseTypeCode                   |-> Placed(574, 2),
              referenceIndexLeverageInverseTypeCode                  |-> Placed(576, 2),
              indexAssetClassificationId1                            |-> Placed(578, 6),
              indexAssetClassificationId2                            |-> Placed(584, 6),
              ipoUnderwriterMemberNumber                             |-> Placed(590, 5),
              lpOrder                                                |-> Placed(595, 1),
              lowLiquidity                                           |-> Placed(596, 1),
              abnormalRise                                           |-> Placed(597, 1),
              upperLimitQuantity                                     |-> Placed(598, 23),
              investmentPrecautionIssue                              |-> Placed(621, 1),
              preferredStocksWithLesserShares                        |-> Placed(622, 1),
              spacMerger                                             |-> Placed(623, 1),
              segmentTypeCode                                        |-> Placed(624, 1),
              afterMarketPossibility                                 |-> Placed(625, 1),
              choiceOnCompetitiveTrading                             |-> Placed(626, 1),
              limitOnCompetitiveTradingVolume                        |-> Placed(627, 1),
              occurrenceOfReasonsProhibitingCompetitiveTrading       |-> Placed(628, 1),
              approvalOnCompetitiveTrading                           |-> Placed(629, 1),
              approvalOnNegotiationTrading                           |-> Placed(630, 1),
              yesterdaysClosingPriceTypeCodeNxt                      |-> Placed(631, 1),
              yesterdaysClosingPriceNxt                              |-> Placed(632, 11),
              competitionBoardTradePermissionCode                    |-> Placed(643, 5),
              negotiationPossibleOrNotBeforeMainMarket               |-> Placed(648, 1),
              endKeyword                                             |-> Placed(649, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 649) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.totalNumberOfInstrumentsOfTheContract = Paged(9, 6), !.businessDate = Paged(15, 8), !.isinCode = Paged(23, 12), !.aDesignatedNumberForAnIssueFromKrx = Paged(35, 6), !.abbreviatedIssueCode = Paged(41, 9), !.abbreviatedIssueName = Paged(50, 40), !.abbreviatedIssueNameInEn = Paged(90, 40), !.groupNumber = Paged(130, 5), !.marketOperationProductId = Paged(135, 3), !.securityGroupId = Paged(138, 2), !.unitTrading = Paged(140, 1), !.rightsTypeCode = Paged(141, 2), !.parValueTypeCode = Paged(143, 2), !.anIssueOfWhichBasePriceIsSettledWithATodaysSinglePrice = Paged(145, 1), !.reevaluationReasonCode = Paged(146, 2), !.basePriceChange = Paged(148, 1), !.randomEndTriggerCode = Paged(149, 1), !.marketAlert = Paged(150, 1), !.marketAlertTypeCode = Paged(151, 2), !.koreaCorporateGovernanceStockPriceIndexKogi = Paged(153, 1), !.issueForAdministration = Paged(154, 1), !.unfaithfulDisclosure = Paged(155, 1), !.backDoorListing = Paged(156, 1), !.tradingHalt = Paged(157, 1), !.industryId = Paged(158, 10), !.smallMediumSizedBusiness = Paged(168, 1), !.sectionTypeCode = Paged(169, 1), !.investmentInstitutionTypeCode = Paged(170, 1), !.basePrice = Paged(171, 11), !.yesterdaysClosingPriceTypeCodeKrx = Paged(182, 1), !.yesterdaysClosingPriceKrx = Paged(183, 11), !.yesterdaysAccumulatedTradingAmount = Paged(194, 12), !.yesterdaysAccumulatedTradingValue = Paged(206, 22), !.upperLimitPrice = Paged(228, 11), !.lowerLimitPrice = Paged(239, 11), !.substitutePriceOfSecurities = Paged(250, 11), !.parValue = Paged(261, 11), !.issuingPrice = Paged(272, 11), !.listingDate = Paged(283, 8), !.numberOfListedShares = Paged(291, 16), !.liquidationTrade = Paged(307, 1), !.theEstablishmentDate = Paged(308, 8), !.maturityDate = Paged(316, 8), !.exercisingPeriod = Paged(324, 8), !.expirationDateForRight = Paged(332, 8), !.exercisePriceOfElwOrBw = Paged(340, 13), !.capital = Paged(353, 22), !.creditOrderPossibility = Paged(375, 1), !.limitOrderPermissionTypeCode = Paged(376, 5), !.marketPriceOrderPermissionTypeCode = Paged(381, 5), !.conditionedOrderPermissionTypeCode = Paged(386, 5), !.bestFavorableOrderPermissionTypeCode = Paged(391, 5), !.firstBestOrderPermissionType = Paged(396, 5), !.midPriceOrderPermissionTypeCode = Paged(401, 5), !.stopLimitPriceOrderPermissionTypeCode = Paged(406, 5), !.capitalIncreaseTypeCode = Paged(411, 2), !.otherStockTypeCode = Paged(413, 1), !.nationalStock = Paged(414, 1), !.appraisedPrice = Paged(415, 11), !.lowestOrderPrice = Paged(426, 11), !.highestOrderPrice = Paged(437, 11), !.unitOfVolumeInMainBoard = Paged(448, 11), !.lotSizeAfterHoursTrading = Paged(459, 11), !.reiTsTypeCode = Paged(470, 1), !.targetStockIsinCode = Paged(471, 12), !.currencyIsoCode = Paged(483, 3), !.countryCode = Paged(486, 3), !.marketMakingPossibility = Paged(489, 1), !.closingPriceTradingPossibilityInTheAfterHours = Paged(490, 1), !.closingPriceTradingInThePreOpeningMarket = Paged(491, 1), !.blockTradingInThePreOpeningMarket = Paged(492, 1), !.basketTradingInThePreOpeningMarket = Paged(493, 1), !.announcementOfEstimatedTradingPrice = Paged(494, 1), !.shortSelling = Paged(495, 1), !.etfTrackingDifference = Paged(496, 13), !.regs = Paged(509, 1), !.spac = Paged(510, 1), !.taxTypeCode = Paged(511, 1), !.appraisalRatioOfSubstitutePrice = Paged(512, 13), !.investmentCautionIssue = Paged(525, 1), !.delistingDate = Paged(526, 8), !.shortTermOverheatIssueTypeCode = Paged(534, 1), !.etfReplicationMethodsTypeCode = Paged(535, 1), !.expirationDate = Paged(536, 8), !.distributionTypeCode = Paged(544, 2), !.calculationOfRedemptionPriceStartDate = Paged(546, 8), !.calculationOfRedemptionPriceEndDate = Paged(554, 8), !.etpProductTypeCode = Paged(562, 1), !.indexCalculationInstitutionTypeCode = Paged(563, 2), !.indexMarketClassificationId = Paged(565, 6), !.indexSequenceNumber = Paged(571, 3), !.trackingIndexLeverageInverseTypeCode = Paged(574, 2), !.referenceIndexLeverageInverseTypeCode = Paged(576, 2), !.indexAssetClassificationId1 = Paged(578, 6), !.indexAssetClassificationId2 = Paged(584, 6), !.ipoUnderwriterMemberNumber = Paged(590, 5), !.lpOrder = Paged(595, 1), !.lowLiquidity = Paged(596, 1), !.abnormalRise = Paged(597, 1), !.upperLimitQuantity = Paged(598, 23), !.investmentPrecautionIssue = Paged(621, 1), !.preferredStocksWithLesserShares = Paged(622, 1), !.spacMerger = Paged(623, 1), !.segmentTypeCode = Paged(624, 1), !.afterMarketPossibility = Paged(625, 1), !.choiceOnCompetitiveTrading = Paged(626, 1), !.limitOnCompetitiveTradingVolume = Paged(627, 1), !.occurrenceOfReasonsProhibitingCompetitiveTrading = Paged(628, 1), !.approvalOnCompetitiveTrading = Paged(629, 1), !.approvalOnNegotiationTrading = Paged(630, 1), !.yesterdaysClosingPriceTypeCodeNxt = Paged(631, 1), !.yesterdaysClosingPriceNxt = Paged(632, 11), !.competitionBoardTradePermissionCode = Paged(643, 5), !.negotiationPossibleOrNotBeforeMainMarket = Paged(648, 1), !.endKeyword = Paged(649, 1)],
         sent  |-> Paged(1, 649) ] >>

(* Equities Batch Data Message writes every byte where the model places it, and reads it from there *)
LayoutEquitiesBatchDataMessage ==
    \A at \in DOMAIN LaidEquitiesBatchDataMessage :
        LET laid == LaidEquitiesBatchDataMessage[at]
            read == DecodeEquitiesBatchDataMessage(laid.sent)
        IN  /\ EncodeEquitiesBatchDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Member Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMemberInformationMessage ==
    << [ value |-> [ messageSequenceNumber                     |-> Placed(1, 8),
                     businessDate                              |-> Placed(9, 8),
                     marketParticipantNumber                   |-> Placed(17, 5),
                     nameOfAMarketParticipantInKr              |-> Placed(22, 80),
                     nameOfAMarketParticipantInEn              |-> Placed(102, 80),
                     anAbbreviatedNameOfAMarketParticipantInKr |-> Placed(182, 20),
                     endKeyword                                |-> Placed(202, 1) ],
         sent  |-> Placed(1, 202) ] >>

(* Member Information Message writes every byte where the model places it, and reads it from there *)
LayoutMemberInformationMessage ==
    \A at \in DOMAIN LaidMemberInformationMessage :
        LET laid == LaidMemberInformationMessage[at]
            read == DecodeMemberInformationMessage(laid.sent)
        IN  /\ EncodeMemberInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Issue Event Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIssueEventMessage ==
    << [ value |-> [ messageSequenceNumber |-> Placed(1, 8),
                     isinCode              |-> Placed(9, 12),
                     eventTypeCode         |-> Placed(21, 2),
                     eventReasonCode       |-> Placed(23, 4),
                     eventStartDate        |-> Placed(27, 8),
                     eventEndDate          |-> Placed(35, 8),
                     endKeyword            |-> Placed(43, 1) ],
         sent  |-> Placed(1, 43) ] >>

(* Issue Event Message writes every byte where the model places it, and reads it from there *)
LayoutIssueEventMessage ==
    \A at \in DOMAIN LaidIssueEventMessage :
        LET laid == LaidIssueEventMessage[at]
            read == DecodeIssueEventMessage(laid.sent)
        IN  /\ EncodeIssueEventMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Basket Trade Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockBasketTradeDataMessage ==
    << [ value |-> [ boardId                            |-> Placed(1, 2),
                     isinCode                           |-> Placed(3, 12),
                     aDesignatedNumberForAnIssueFromKrx |-> Placed(15, 6),
                     accumulatedTradingVolume           |-> Placed(21, 12),
                     accumulatedTradingValue            |-> Placed(33, 22),
                     endKeyword                         |-> Placed(55, 1) ],
         sent  |-> Placed(1, 55) ] >>

(* Block Basket Trade Data Message writes every byte where the model places it, and reads it from there *)
LayoutBlockBasketTradeDataMessage ==
    \A at \in DOMAIN LaidBlockBasketTradeDataMessage :
        LET laid == LaidBlockBasketTradeDataMessage[at]
            read == DecodeBlockBasketTradeDataMessage(laid.sent)
        IN  /\ EncodeBlockBasketTradeDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Investor Activities Per An Issue Eod Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInvestorActivitiesPerAnIssueEodMessage ==
    << [ value |-> [ isinCode                           |-> Placed(1, 12),
                     aDesignatedNumberForAnIssueFromKrx |-> Placed(13, 6),
                     investorCode                       |-> Placed(19, 4),
                     accumulatedAskTradingVolume        |-> Placed(23, 12),
                     accumulatedAskTradingValue         |-> Placed(35, 22),
                     accumulatedBidTradingVolume        |-> Placed(57, 12),
                     accumulatedBidTradingValue         |-> Placed(69, 22),
                     endKeyword                         |-> Placed(91, 1) ],
         sent  |-> Placed(1, 91) ] >>

(* Investor Activities Per An Issue Eod Message writes every byte where the model places it, and reads it from there *)
LayoutInvestorActivitiesPerAnIssueEodMessage ==
    \A at \in DOMAIN LaidInvestorActivitiesPerAnIssueEodMessage :
        LET laid == LaidInvestorActivitiesPerAnIssueEodMessage[at]
            read == DecodeInvestorActivitiesPerAnIssueEodMessage(laid.sent)
        IN  /\ EncodeInvestorActivitiesPerAnIssueEodMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Selling Message laid out: what each field holds, and the bytes the model sends it as *)
LaidShortSellingMessage ==
    << [ value |-> [ isinCode                                            |-> Placed(1, 12),
                     coveredShortSellingTradingVolume                    |-> Placed(13, 12),
                     coveredShortSellingTradingValue                     |-> Placed(25, 22),
                     uptickRuleAppliedCoveredShortSellingTradingVolume   |-> Placed(47, 12),
                     uptickRuleAppliedCoveredShortSellingTradingValue    |-> Placed(59, 22),
                     uptickRuleUnappliedCoveredShortSellingTradingVolume |-> Placed(81, 12),
                     uptickRuleUnappliedCoveredShortSellingTradingValue  |-> Placed(93, 22),
                     endKeyword                                          |-> Placed(115, 1) ],
         sent  |-> Placed(1, 115) ] >>

(* Short Selling Message writes every byte where the model places it, and reads it from there *)
LayoutShortSellingMessage ==
    \A at \in DOMAIN LaidShortSellingMessage :
        LET laid == LaidShortSellingMessage[at]
            read == DecodeShortSellingMessage(laid.sent)
        IN  /\ EncodeShortSellingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Brokers Acitity Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBrokersAcitityInformationMessage ==
    << [ value |-> [ isinCode                    |-> Placed(1, 12),
                     memberNumber                |-> Placed(13, 5),
                     accumulatedAskTradingVolume |-> Placed(18, 12),
                     accumulatedAskTradingValue  |-> Placed(30, 22),
                     accumulatedBidTradingVolume |-> Placed(52, 12),
                     accumulatedBidTradingValue  |-> Placed(64, 22),
                     endKeyword                  |-> Placed(86, 1) ],
         sent  |-> Placed(1, 86) ] >>

(* Brokers Acitity Information Message writes every byte where the model places it, and reads it from there *)
LayoutBrokersAcitityInformationMessage ==
    \A at \in DOMAIN LaidBrokersAcitityInformationMessage :
        LET laid == LaidBrokersAcitityInformationMessage[at]
            read == DecodeBrokersAcitityInformationMessage(laid.sent)
        IN  /\ EncodeBrokersAcitityInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Activity By Session Per An Issue Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingActivityBySessionPerAnIssueMessage ==
    << [ value |-> [ isinCode                                        |-> Placed(1, 12),
                     totalNumberOfTradableIssuesOnCompetitiveTrading |-> Placed(13, 5),
                     preMarketAccumulatedTradingVolume               |-> Placed(18, 12),
                     preMarketAccumulatedTradingValue                |-> Placed(30, 22),
                     mainMarketAccumulatedTradingVolume              |-> Placed(52, 12),
                     mainMarketAccumulatedTradingValue               |-> Placed(64, 22),
                     afterMarketAccumulatedTradingVolume             |-> Placed(86, 12),
                     afterMarketAccumulatedTradingValue              |-> Placed(98, 22),
                     endKeyword                                      |-> Placed(120, 1) ],
         sent  |-> Placed(1, 120) ] >>

(* Trading Activity By Session Per An Issue Message writes every byte where the model places it, and reads it from there *)
LayoutTradingActivityBySessionPerAnIssueMessage ==
    \A at \in DOMAIN LaidTradingActivityBySessionPerAnIssueMessage :
        LET laid == LaidTradingActivityBySessionPerAnIssueMessage[at]
            read == DecodeTradingActivityBySessionPerAnIssueMessage(laid.sent)
        IN  /\ EncodeTradingActivityBySessionPerAnIssueMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ payload |-> [tag |-> PollingDataMessageCode, body |-> LaidPollingDataMessage[1].value] ],
         sent  |-> <<73, 50, 53, 48, 48>> \o LaidPollingDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecuritiesQuote10LevelMessageCode, body |-> LaidSecuritiesQuote10LevelMessage[1].value] ],
         sent  |-> <<66, 54, 53, 49, 83>> \o LaidSecuritiesQuote10LevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecuritiesQuote10LevelMessageCode2, body |-> LaidSecuritiesQuote10LevelMessage[1].value] ],
         sent  |-> <<66, 54, 53, 49, 81>> \o LaidSecuritiesQuote10LevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecuritiesOrderFilledMessageCode, body |-> LaidSecuritiesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 53, 49, 83>> \o LaidSecuritiesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecuritiesOrderFilledMessageCode2, body |-> LaidSecuritiesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 53, 49, 81>> \o LaidSecuritiesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketOperationTsMessageCode, body |-> LaidMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 53, 49, 83>> \o LaidMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketOperationTsMessageCode2, body |-> LaidMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 53, 49, 81>> \o LaidMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IssueClosingMessageCode, body |-> LaidIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 53, 49, 83>> \o LaidIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IssueClosingMessageCode2, body |-> LaidIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 53, 49, 81>> \o LaidIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TriggeringRemovingViMessageCode, body |-> LaidTriggeringRemovingViMessage[1].value] ],
         sent  |-> <<82, 56, 53, 49, 83>> \o LaidTriggeringRemovingViMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TriggeringRemovingViMessageCode2, body |-> LaidTriggeringRemovingViMessage[1].value] ],
         sent  |-> <<82, 56, 53, 49, 81>> \o LaidTriggeringRemovingViMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ClosingPriceTradingQuoteMessageCode, body |-> LaidClosingPriceTradingQuoteMessage[1].value] ],
         sent  |-> <<69, 49, 53, 49, 83>> \o LaidClosingPriceTradingQuoteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ClosingPriceTradingQuoteMessageCode2, body |-> LaidClosingPriceTradingQuoteMessage[1].value] ],
         sent  |-> <<69, 49, 53, 49, 81>> \o LaidClosingPriceTradingQuoteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquitiesSnapshot10LevelMessageCode, body |-> LaidEquitiesSnapshot10LevelMessage[1].value] ],
         sent  |-> <<66, 50, 53, 49, 83>> \o LaidEquitiesSnapshot10LevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquitiesSnapshot10LevelMessageCode2, body |-> LaidEquitiesSnapshot10LevelMessage[1].value] ],
         sent  |-> <<66, 50, 53, 49, 81>> \o LaidEquitiesSnapshot10LevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InvestorActivitiesPerAnIndustryMessageCode, body |-> LaidInvestorActivitiesPerAnIndustryMessage[1].value] ],
         sent  |-> <<67, 48, 53, 49, 83>> \o LaidInvestorActivitiesPerAnIndustryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InvestorActivitiesPerAnIndustryMessageCode2, body |-> LaidInvestorActivitiesPerAnIndustryMessage[1].value] ],
         sent  |-> <<67, 48, 53, 49, 81>> \o LaidInvestorActivitiesPerAnIndustryMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CurrentMovementMessageCode, body |-> LaidCurrentMovementMessage[1].value] ],
         sent  |-> <<66, 53, 53, 49, 83>> \o LaidCurrentMovementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CurrentMovementMessageCode2, body |-> LaidCurrentMovementMessage[1].value] ],
         sent  |-> <<66, 53, 53, 49, 81>> \o LaidCurrentMovementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ProgramTradingActivityPerInvestorMessageCode, body |-> LaidProgramTradingActivityPerInvestorMessage[1].value] ],
         sent  |-> <<80, 48, 53, 49, 83>> \o LaidProgramTradingActivityPerInvestorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ProgramTradingActivityPerInvestorMessageCode2, body |-> LaidProgramTradingActivityPerInvestorMessage[1].value] ],
         sent  |-> <<80, 48, 53, 49, 81>> \o LaidProgramTradingActivityPerInvestorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ProgramTradingInformationPerIssueAggregatedInformationMessageCode, body |-> LaidProgramTradingInformationPerIssueAggregatedInformationMessage[1].value] ],
         sent  |-> <<67, 51, 53, 49, 83>> \o LaidProgramTradingInformationPerIssueAggregatedInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ProgramTradingInformationPerIssueAggregatedInformationMessageCode2, body |-> LaidProgramTradingInformationPerIssueAggregatedInformationMessage[1].value] ],
         sent  |-> <<67, 51, 53, 49, 81>> \o LaidProgramTradingInformationPerIssueAggregatedInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ProgramTradingInformationOfTotalAggregatedInformationMessageCode, body |-> LaidProgramTradingInformationOfTotalAggregatedInformationMessage[1].value] ],
         sent  |-> <<74, 48, 53, 49, 83>> \o LaidProgramTradingInformationOfTotalAggregatedInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ProgramTradingInformationOfTotalAggregatedInformationMessageCode2, body |-> LaidProgramTradingInformationOfTotalAggregatedInformationMessage[1].value] ],
         sent  |-> <<74, 48, 53, 49, 81>> \o LaidProgramTradingInformationOfTotalAggregatedInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketOperationScheduleMessageCode, body |-> LaidMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 53, 49, 83>> \o LaidMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketOperationScheduleMessageCode2, body |-> LaidMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 53, 49, 81>> \o LaidMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MemberFirmImposingLiftingSanctionsMessageCode, body |-> LaidMemberFirmImposingLiftingSanctionsMessage[1].value] ],
         sent  |-> <<82, 51, 53, 49, 84>> \o LaidMemberFirmImposingLiftingSanctionsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TopFiveTradersActivitiesMessageCode, body |-> LaidTopFiveTradersActivitiesMessage[1].value] ],
         sent  |-> <<66, 57, 53, 49, 83>> \o LaidTopFiveTradersActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TopFiveTradersActivitiesMessageCode2, body |-> LaidTopFiveTradersActivitiesMessage[1].value] ],
         sent  |-> <<66, 57, 53, 49, 81>> \o LaidTopFiveTradersActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquitiesBatchDataMessageCode, body |-> LaidEquitiesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 53, 49, 83>> \o LaidEquitiesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquitiesBatchDataMessageCode2, body |-> LaidEquitiesBatchDataMessage[1].value] ],
         sent  |-> <<69, 48, 53, 49, 83>> \o LaidEquitiesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquitiesBatchDataMessageCode3, body |-> LaidEquitiesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 53, 49, 81>> \o LaidEquitiesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquitiesBatchDataMessageCode4, body |-> LaidEquitiesBatchDataMessage[1].value] ],
         sent  |-> <<69, 48, 53, 49, 81>> \o LaidEquitiesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MemberInformationMessageCode, body |-> LaidMemberInformationMessage[1].value] ],
         sent  |-> <<77, 57, 53, 49, 84>> \o LaidMemberInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MemberInformationMessageCode2, body |-> LaidMemberInformationMessage[1].value] ],
         sent  |-> <<69, 56, 53, 49, 84>> \o LaidMemberInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IssueEventMessageCode, body |-> LaidIssueEventMessage[1].value] ],
         sent  |-> <<73, 54, 53, 49, 83>> \o LaidIssueEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IssueEventMessageCode2, body |-> LaidIssueEventMessage[1].value] ],
         sent  |-> <<69, 54, 53, 49, 83>> \o LaidIssueEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IssueEventMessageCode3, body |-> LaidIssueEventMessage[1].value] ],
         sent  |-> <<73, 54, 53, 49, 81>> \o LaidIssueEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IssueEventMessageCode4, body |-> LaidIssueEventMessage[1].value] ],
         sent  |-> <<69, 54, 53, 49, 81>> \o LaidIssueEventMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BlockBasketTradeDataMessageCode, body |-> LaidBlockBasketTradeDataMessage[1].value] ],
         sent  |-> <<67, 52, 53, 49, 83>> \o LaidBlockBasketTradeDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BlockBasketTradeDataMessageCode2, body |-> LaidBlockBasketTradeDataMessage[1].value] ],
         sent  |-> <<67, 52, 53, 49, 81>> \o LaidBlockBasketTradeDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InvestorActivitiesPerAnIssueEodMessageCode, body |-> LaidInvestorActivitiesPerAnIssueEodMessage[1].value] ],
         sent  |-> <<67, 49, 53, 49, 83>> \o LaidInvestorActivitiesPerAnIssueEodMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> InvestorActivitiesPerAnIssueEodMessageCode2, body |-> LaidInvestorActivitiesPerAnIssueEodMessage[1].value] ],
         sent  |-> <<67, 49, 53, 49, 81>> \o LaidInvestorActivitiesPerAnIssueEodMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ShortSellingMessageCode, body |-> LaidShortSellingMessage[1].value] ],
         sent  |-> <<73, 56, 53, 49, 83>> \o LaidShortSellingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ShortSellingMessageCode2, body |-> LaidShortSellingMessage[1].value] ],
         sent  |-> <<73, 56, 53, 49, 81>> \o LaidShortSellingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BrokersAcitityInformationMessageCode, body |-> LaidBrokersAcitityInformationMessage[1].value] ],
         sent  |-> <<69, 50, 53, 49, 83>> \o LaidBrokersAcitityInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BrokersAcitityInformationMessageCode2, body |-> LaidBrokersAcitityInformationMessage[1].value] ],
         sent  |-> <<69, 50, 53, 49, 81>> \o LaidBrokersAcitityInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingActivityBySessionPerAnIssueMessageCode, body |-> LaidTradingActivityBySessionPerAnIssueMessage[1].value] ],
         sent  |-> <<69, 51, 53, 49, 83>> \o LaidTradingActivityBySessionPerAnIssueMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TradingActivityBySessionPerAnIssueMessageCode2, body |-> LaidTradingActivityBySessionPerAnIssueMessage[1].value] ],
         sent  |-> <<69, 51, 53, 49, 81>> \o LaidTradingActivityBySessionPerAnIssueMessage[1].sent ] >>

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

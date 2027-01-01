----------------- MODULE Nextrade_Etp5Level_NxtAscii_v2_12 -----------------
(***************************************************************************)
(* Nextrade Nextrade Etp Market Data 5 Level v2.12                         *)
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
(* Securities Quote Mm Lp Quotes Included 5 Level Message: 475 bytes       *)
(***************************************************************************)

SecuritiesQuoteMmLpQuotesIncluded5LevelMessage ==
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
      lpAskLevel1Volume                              : Sample(12),
      lpBidLevel1Volume                              : Sample(12),
      askLevel2Price                                 : Sample(11),
      bidLevel2Price                                 : Sample(11),
      askLevel2Volume                                : Sample(12),
      bidLevel2Volume                                : Sample(12),
      lpAskLevel2Volume                              : Sample(12),
      lpBidLevel2Volume                              : Sample(12),
      askLevel3Price                                 : Sample(11),
      bidLevel3Price                                 : Sample(11),
      askLevel3Volume                                : Sample(12),
      bidLevel3Volume                                : Sample(12),
      lpAskLevel3Volume                              : Sample(12),
      lpBidLevel3Volume                              : Sample(12),
      askLevel4Price                                 : Sample(11),
      bidLevel4Price                                 : Sample(11),
      askLevel4Volume                                : Sample(12),
      bidLevel4Volume                                : Sample(12),
      lpAskLevel4Volume                              : Sample(12),
      lpBidLevel4Volume                              : Sample(12),
      askLevel5Price                                 : Sample(11),
      bidLevel5Price                                 : Sample(11),
      askLevel5Volume                                : Sample(12),
      bidLevel5Volume                                : Sample(12),
      lpAskLevel5Volume                              : Sample(12),
      lpBidLevel5Volume                              : Sample(12),
      totalAskVolume                                 : Sample(12),
      totalBidVolume                                 : Sample(12),
      estimatedTradingPrice                          : Sample(11),
      estimatedTradingVolume                         : Sample(12),
      midPrice                                       : Sample(11),
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice : Sample(12),
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice : Sample(12),
      endKeyword                                     : Sample(1) ]

EncodeSecuritiesQuoteMmLpQuotesIncluded5LevelMessage(message) ==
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
        \o message.lpAskLevel1Volume
        \o message.lpBidLevel1Volume
        \o message.askLevel2Price
        \o message.bidLevel2Price
        \o message.askLevel2Volume
        \o message.bidLevel2Volume
        \o message.lpAskLevel2Volume
        \o message.lpBidLevel2Volume
        \o message.askLevel3Price
        \o message.bidLevel3Price
        \o message.askLevel3Volume
        \o message.bidLevel3Volume
        \o message.lpAskLevel3Volume
        \o message.lpBidLevel3Volume
        \o message.askLevel4Price
        \o message.bidLevel4Price
        \o message.askLevel4Volume
        \o message.bidLevel4Volume
        \o message.lpAskLevel4Volume
        \o message.lpBidLevel4Volume
        \o message.askLevel5Price
        \o message.bidLevel5Price
        \o message.askLevel5Volume
        \o message.bidLevel5Volume
        \o message.lpAskLevel5Volume
        \o message.lpBidLevel5Volume
        \o message.totalAskVolume
        \o message.totalBidVolume
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.midPrice
        \o message.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice
        \o message.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice
        \o message.endKeyword

DecodeSecuritiesQuoteMmLpQuotesIncluded5LevelMessage(bytes) ==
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
    LET lpAskLevel1Volume == ReadBytes(bidLevel1Volume.rest, 12) IN IF ~lpAskLevel1Volume.ok THEN Fail ELSE
    LET lpBidLevel1Volume == ReadBytes(lpAskLevel1Volume.rest, 12) IN IF ~lpBidLevel1Volume.ok THEN Fail ELSE
    LET askLevel2Price == ReadBytes(lpBidLevel1Volume.rest, 11) IN IF ~askLevel2Price.ok THEN Fail ELSE
    LET bidLevel2Price == ReadBytes(askLevel2Price.rest, 11) IN IF ~bidLevel2Price.ok THEN Fail ELSE
    LET askLevel2Volume == ReadBytes(bidLevel2Price.rest, 12) IN IF ~askLevel2Volume.ok THEN Fail ELSE
    LET bidLevel2Volume == ReadBytes(askLevel2Volume.rest, 12) IN IF ~bidLevel2Volume.ok THEN Fail ELSE
    LET lpAskLevel2Volume == ReadBytes(bidLevel2Volume.rest, 12) IN IF ~lpAskLevel2Volume.ok THEN Fail ELSE
    LET lpBidLevel2Volume == ReadBytes(lpAskLevel2Volume.rest, 12) IN IF ~lpBidLevel2Volume.ok THEN Fail ELSE
    LET askLevel3Price == ReadBytes(lpBidLevel2Volume.rest, 11) IN IF ~askLevel3Price.ok THEN Fail ELSE
    LET bidLevel3Price == ReadBytes(askLevel3Price.rest, 11) IN IF ~bidLevel3Price.ok THEN Fail ELSE
    LET askLevel3Volume == ReadBytes(bidLevel3Price.rest, 12) IN IF ~askLevel3Volume.ok THEN Fail ELSE
    LET bidLevel3Volume == ReadBytes(askLevel3Volume.rest, 12) IN IF ~bidLevel3Volume.ok THEN Fail ELSE
    LET lpAskLevel3Volume == ReadBytes(bidLevel3Volume.rest, 12) IN IF ~lpAskLevel3Volume.ok THEN Fail ELSE
    LET lpBidLevel3Volume == ReadBytes(lpAskLevel3Volume.rest, 12) IN IF ~lpBidLevel3Volume.ok THEN Fail ELSE
    LET askLevel4Price == ReadBytes(lpBidLevel3Volume.rest, 11) IN IF ~askLevel4Price.ok THEN Fail ELSE
    LET bidLevel4Price == ReadBytes(askLevel4Price.rest, 11) IN IF ~bidLevel4Price.ok THEN Fail ELSE
    LET askLevel4Volume == ReadBytes(bidLevel4Price.rest, 12) IN IF ~askLevel4Volume.ok THEN Fail ELSE
    LET bidLevel4Volume == ReadBytes(askLevel4Volume.rest, 12) IN IF ~bidLevel4Volume.ok THEN Fail ELSE
    LET lpAskLevel4Volume == ReadBytes(bidLevel4Volume.rest, 12) IN IF ~lpAskLevel4Volume.ok THEN Fail ELSE
    LET lpBidLevel4Volume == ReadBytes(lpAskLevel4Volume.rest, 12) IN IF ~lpBidLevel4Volume.ok THEN Fail ELSE
    LET askLevel5Price == ReadBytes(lpBidLevel4Volume.rest, 11) IN IF ~askLevel5Price.ok THEN Fail ELSE
    LET bidLevel5Price == ReadBytes(askLevel5Price.rest, 11) IN IF ~bidLevel5Price.ok THEN Fail ELSE
    LET askLevel5Volume == ReadBytes(bidLevel5Price.rest, 12) IN IF ~askLevel5Volume.ok THEN Fail ELSE
    LET bidLevel5Volume == ReadBytes(askLevel5Volume.rest, 12) IN IF ~bidLevel5Volume.ok THEN Fail ELSE
    LET lpAskLevel5Volume == ReadBytes(bidLevel5Volume.rest, 12) IN IF ~lpAskLevel5Volume.ok THEN Fail ELSE
    LET lpBidLevel5Volume == ReadBytes(lpAskLevel5Volume.rest, 12) IN IF ~lpBidLevel5Volume.ok THEN Fail ELSE
    LET totalAskVolume == ReadBytes(lpBidLevel5Volume.rest, 12) IN IF ~totalAskVolume.ok THEN Fail ELSE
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
         lpAskLevel1Volume                              |-> lpAskLevel1Volume.value,
         lpBidLevel1Volume                              |-> lpBidLevel1Volume.value,
         askLevel2Price                                 |-> askLevel2Price.value,
         bidLevel2Price                                 |-> bidLevel2Price.value,
         askLevel2Volume                                |-> askLevel2Volume.value,
         bidLevel2Volume                                |-> bidLevel2Volume.value,
         lpAskLevel2Volume                              |-> lpAskLevel2Volume.value,
         lpBidLevel2Volume                              |-> lpBidLevel2Volume.value,
         askLevel3Price                                 |-> askLevel3Price.value,
         bidLevel3Price                                 |-> bidLevel3Price.value,
         askLevel3Volume                                |-> askLevel3Volume.value,
         bidLevel3Volume                                |-> bidLevel3Volume.value,
         lpAskLevel3Volume                              |-> lpAskLevel3Volume.value,
         lpBidLevel3Volume                              |-> lpBidLevel3Volume.value,
         askLevel4Price                                 |-> askLevel4Price.value,
         bidLevel4Price                                 |-> bidLevel4Price.value,
         askLevel4Volume                                |-> askLevel4Volume.value,
         bidLevel4Volume                                |-> bidLevel4Volume.value,
         lpAskLevel4Volume                              |-> lpAskLevel4Volume.value,
         lpBidLevel4Volume                              |-> lpBidLevel4Volume.value,
         askLevel5Price                                 |-> askLevel5Price.value,
         bidLevel5Price                                 |-> bidLevel5Price.value,
         askLevel5Volume                                |-> askLevel5Volume.value,
         bidLevel5Volume                                |-> bidLevel5Volume.value,
         lpAskLevel5Volume                              |-> lpAskLevel5Volume.value,
         lpBidLevel5Volume                              |-> lpBidLevel5Volume.value,
         totalAskVolume                                 |-> totalAskVolume.value,
         totalBidVolume                                 |-> totalBidVolume.value,
         estimatedTradingPrice                          |-> estimatedTradingPrice.value,
         estimatedTradingVolume                         |-> estimatedTradingVolume.value,
         midPrice                                       |-> midPrice.value,
         totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.value,
         totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.value,
         endKeyword                                     |-> endKeyword.value ], endKeyword.rest)

ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage ==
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
      lpAskLevel1Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel1Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel2Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel2Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel3Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel3Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel4Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel4Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel5Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel5Volume                              |-> [i \in 1 .. 12 |-> 0],
      totalAskVolume                                 |-> [i \in 1 .. 12 |-> 0],
      totalBidVolume                                 |-> [i \in 1 .. 12 |-> 0],
      estimatedTradingPrice                          |-> [i \in 1 .. 11 |-> 0],
      estimatedTradingVolume                         |-> [i \in 1 .. 12 |-> 0],
      midPrice                                       |-> [i \in 1 .. 11 |-> 0],
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      endKeyword                                     |-> [i \in 1 .. 1 |-> 0] ]

(* Securities Quote Mm Lp Quotes Included 5 Level Message at zero, then each field in turn at the values it is checked at *)
CheckedSecuritiesQuoteMmLpQuotesIncluded5LevelMessage ==
    { ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalAskVolume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalBidVolume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.midPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Securities Order Filled Plus Quote Mm Lp Quotes Included 5 Level        *)
(* Message: 568 bytes                                                      *)
(***************************************************************************)

SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    [ messageSequenceNumber                          : Sample(8),
      boardId                                        : Sample(2),
      sessionId                                      : Sample(2),
      isinCode                                       : Sample(12),
      aDesignatedNumberForAnIssueFromKrx             : Sample(6),
      processingTimeOfTradingSystem                  : Sample(12),
      priceChangeAgainstPreviousDay                  : Sample(1),
      aPriceChangeAgainstThePreviousDay              : Sample(11),
      tradingPrice                                   : Sample(11),
      tradingVolume                                  : Sample(10),
      openingPrice                                   : Sample(11),
      todaysHigh                                     : Sample(11),
      todaysLow                                      : Sample(11),
      accumulatedTradingVolume                       : Sample(12),
      accumulatedTradingValue                        : Sample(22),
      finalAskBidTypeCode                            : Sample(1),
      lpHoldingQuantity                              : Sample(15),
      askLevel1Price                                 : Sample(11),
      bidLevel1Price                                 : Sample(11),
      askLevel1Volume                                : Sample(12),
      bidLevel1Volume                                : Sample(12),
      lpAskLevel1Volume                              : Sample(12),
      lpBidLevel1Volume                              : Sample(12),
      askLevel2Price                                 : Sample(11),
      bidLevel2Price                                 : Sample(11),
      askLevel2Volume                                : Sample(12),
      bidLevel2Volume                                : Sample(12),
      lpAskLevel2Volume                              : Sample(12),
      lpBidLevel2Volume                              : Sample(12),
      askLevel3Price                                 : Sample(11),
      bidLevel3Price                                 : Sample(11),
      askLevel3Volume                                : Sample(12),
      bidLevel3Volume                                : Sample(12),
      lpAskLevel3Volume                              : Sample(12),
      lpBidLevel3Volume                              : Sample(12),
      askLevel4Price                                 : Sample(11),
      bidLevel4Price                                 : Sample(11),
      askLevel4Volume                                : Sample(12),
      bidLevel4Volume                                : Sample(12),
      lpAskLevel4Volume                              : Sample(12),
      lpBidLevel4Volume                              : Sample(12),
      askLevel5Price                                 : Sample(11),
      bidLevel5Price                                 : Sample(11),
      askLevel5Volume                                : Sample(12),
      bidLevel5Volume                                : Sample(12),
      lpAskLevel5Volume                              : Sample(12),
      lpBidLevel5Volume                              : Sample(12),
      totalAskVolumeLevel10                          : Sample(12),
      totalBidVolumeLevel10                          : Sample(12),
      midPrice                                       : Sample(11),
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice : Sample(12),
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice : Sample(12),
      endKeyword                                     : Sample(1) ]

EncodeSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage(message) ==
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
        \o message.askLevel1Price
        \o message.bidLevel1Price
        \o message.askLevel1Volume
        \o message.bidLevel1Volume
        \o message.lpAskLevel1Volume
        \o message.lpBidLevel1Volume
        \o message.askLevel2Price
        \o message.bidLevel2Price
        \o message.askLevel2Volume
        \o message.bidLevel2Volume
        \o message.lpAskLevel2Volume
        \o message.lpBidLevel2Volume
        \o message.askLevel3Price
        \o message.bidLevel3Price
        \o message.askLevel3Volume
        \o message.bidLevel3Volume
        \o message.lpAskLevel3Volume
        \o message.lpBidLevel3Volume
        \o message.askLevel4Price
        \o message.bidLevel4Price
        \o message.askLevel4Volume
        \o message.bidLevel4Volume
        \o message.lpAskLevel4Volume
        \o message.lpBidLevel4Volume
        \o message.askLevel5Price
        \o message.bidLevel5Price
        \o message.askLevel5Volume
        \o message.bidLevel5Volume
        \o message.lpAskLevel5Volume
        \o message.lpBidLevel5Volume
        \o message.totalAskVolumeLevel10
        \o message.totalBidVolumeLevel10
        \o message.midPrice
        \o message.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice
        \o message.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice
        \o message.endKeyword

DecodeSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage(bytes) ==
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
    LET askLevel1Price == ReadBytes(lpHoldingQuantity.rest, 11) IN IF ~askLevel1Price.ok THEN Fail ELSE
    LET bidLevel1Price == ReadBytes(askLevel1Price.rest, 11) IN IF ~bidLevel1Price.ok THEN Fail ELSE
    LET askLevel1Volume == ReadBytes(bidLevel1Price.rest, 12) IN IF ~askLevel1Volume.ok THEN Fail ELSE
    LET bidLevel1Volume == ReadBytes(askLevel1Volume.rest, 12) IN IF ~bidLevel1Volume.ok THEN Fail ELSE
    LET lpAskLevel1Volume == ReadBytes(bidLevel1Volume.rest, 12) IN IF ~lpAskLevel1Volume.ok THEN Fail ELSE
    LET lpBidLevel1Volume == ReadBytes(lpAskLevel1Volume.rest, 12) IN IF ~lpBidLevel1Volume.ok THEN Fail ELSE
    LET askLevel2Price == ReadBytes(lpBidLevel1Volume.rest, 11) IN IF ~askLevel2Price.ok THEN Fail ELSE
    LET bidLevel2Price == ReadBytes(askLevel2Price.rest, 11) IN IF ~bidLevel2Price.ok THEN Fail ELSE
    LET askLevel2Volume == ReadBytes(bidLevel2Price.rest, 12) IN IF ~askLevel2Volume.ok THEN Fail ELSE
    LET bidLevel2Volume == ReadBytes(askLevel2Volume.rest, 12) IN IF ~bidLevel2Volume.ok THEN Fail ELSE
    LET lpAskLevel2Volume == ReadBytes(bidLevel2Volume.rest, 12) IN IF ~lpAskLevel2Volume.ok THEN Fail ELSE
    LET lpBidLevel2Volume == ReadBytes(lpAskLevel2Volume.rest, 12) IN IF ~lpBidLevel2Volume.ok THEN Fail ELSE
    LET askLevel3Price == ReadBytes(lpBidLevel2Volume.rest, 11) IN IF ~askLevel3Price.ok THEN Fail ELSE
    LET bidLevel3Price == ReadBytes(askLevel3Price.rest, 11) IN IF ~bidLevel3Price.ok THEN Fail ELSE
    LET askLevel3Volume == ReadBytes(bidLevel3Price.rest, 12) IN IF ~askLevel3Volume.ok THEN Fail ELSE
    LET bidLevel3Volume == ReadBytes(askLevel3Volume.rest, 12) IN IF ~bidLevel3Volume.ok THEN Fail ELSE
    LET lpAskLevel3Volume == ReadBytes(bidLevel3Volume.rest, 12) IN IF ~lpAskLevel3Volume.ok THEN Fail ELSE
    LET lpBidLevel3Volume == ReadBytes(lpAskLevel3Volume.rest, 12) IN IF ~lpBidLevel3Volume.ok THEN Fail ELSE
    LET askLevel4Price == ReadBytes(lpBidLevel3Volume.rest, 11) IN IF ~askLevel4Price.ok THEN Fail ELSE
    LET bidLevel4Price == ReadBytes(askLevel4Price.rest, 11) IN IF ~bidLevel4Price.ok THEN Fail ELSE
    LET askLevel4Volume == ReadBytes(bidLevel4Price.rest, 12) IN IF ~askLevel4Volume.ok THEN Fail ELSE
    LET bidLevel4Volume == ReadBytes(askLevel4Volume.rest, 12) IN IF ~bidLevel4Volume.ok THEN Fail ELSE
    LET lpAskLevel4Volume == ReadBytes(bidLevel4Volume.rest, 12) IN IF ~lpAskLevel4Volume.ok THEN Fail ELSE
    LET lpBidLevel4Volume == ReadBytes(lpAskLevel4Volume.rest, 12) IN IF ~lpBidLevel4Volume.ok THEN Fail ELSE
    LET askLevel5Price == ReadBytes(lpBidLevel4Volume.rest, 11) IN IF ~askLevel5Price.ok THEN Fail ELSE
    LET bidLevel5Price == ReadBytes(askLevel5Price.rest, 11) IN IF ~bidLevel5Price.ok THEN Fail ELSE
    LET askLevel5Volume == ReadBytes(bidLevel5Price.rest, 12) IN IF ~askLevel5Volume.ok THEN Fail ELSE
    LET bidLevel5Volume == ReadBytes(askLevel5Volume.rest, 12) IN IF ~bidLevel5Volume.ok THEN Fail ELSE
    LET lpAskLevel5Volume == ReadBytes(bidLevel5Volume.rest, 12) IN IF ~lpAskLevel5Volume.ok THEN Fail ELSE
    LET lpBidLevel5Volume == ReadBytes(lpAskLevel5Volume.rest, 12) IN IF ~lpBidLevel5Volume.ok THEN Fail ELSE
    LET totalAskVolumeLevel10 == ReadBytes(lpBidLevel5Volume.rest, 12) IN IF ~totalAskVolumeLevel10.ok THEN Fail ELSE
    LET totalBidVolumeLevel10 == ReadBytes(totalAskVolumeLevel10.rest, 12) IN IF ~totalBidVolumeLevel10.ok THEN Fail ELSE
    LET midPrice == ReadBytes(totalBidVolumeLevel10.rest, 11) IN IF ~midPrice.ok THEN Fail ELSE
    LET totalMidPriceAskVolumeTotalAskVolumeOnMidPrice == ReadBytes(midPrice.rest, 12) IN IF ~totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.ok THEN Fail ELSE
    LET totalMidPriceBidVolumeTotalBidVolumeOnMidPrice == ReadBytes(totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.rest, 12) IN IF ~totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber                          |-> messageSequenceNumber.value,
         boardId                                        |-> boardId.value,
         sessionId                                      |-> sessionId.value,
         isinCode                                       |-> isinCode.value,
         aDesignatedNumberForAnIssueFromKrx             |-> aDesignatedNumberForAnIssueFromKrx.value,
         processingTimeOfTradingSystem                  |-> processingTimeOfTradingSystem.value,
         priceChangeAgainstPreviousDay                  |-> priceChangeAgainstPreviousDay.value,
         aPriceChangeAgainstThePreviousDay              |-> aPriceChangeAgainstThePreviousDay.value,
         tradingPrice                                   |-> tradingPrice.value,
         tradingVolume                                  |-> tradingVolume.value,
         openingPrice                                   |-> openingPrice.value,
         todaysHigh                                     |-> todaysHigh.value,
         todaysLow                                      |-> todaysLow.value,
         accumulatedTradingVolume                       |-> accumulatedTradingVolume.value,
         accumulatedTradingValue                        |-> accumulatedTradingValue.value,
         finalAskBidTypeCode                            |-> finalAskBidTypeCode.value,
         lpHoldingQuantity                              |-> lpHoldingQuantity.value,
         askLevel1Price                                 |-> askLevel1Price.value,
         bidLevel1Price                                 |-> bidLevel1Price.value,
         askLevel1Volume                                |-> askLevel1Volume.value,
         bidLevel1Volume                                |-> bidLevel1Volume.value,
         lpAskLevel1Volume                              |-> lpAskLevel1Volume.value,
         lpBidLevel1Volume                              |-> lpBidLevel1Volume.value,
         askLevel2Price                                 |-> askLevel2Price.value,
         bidLevel2Price                                 |-> bidLevel2Price.value,
         askLevel2Volume                                |-> askLevel2Volume.value,
         bidLevel2Volume                                |-> bidLevel2Volume.value,
         lpAskLevel2Volume                              |-> lpAskLevel2Volume.value,
         lpBidLevel2Volume                              |-> lpBidLevel2Volume.value,
         askLevel3Price                                 |-> askLevel3Price.value,
         bidLevel3Price                                 |-> bidLevel3Price.value,
         askLevel3Volume                                |-> askLevel3Volume.value,
         bidLevel3Volume                                |-> bidLevel3Volume.value,
         lpAskLevel3Volume                              |-> lpAskLevel3Volume.value,
         lpBidLevel3Volume                              |-> lpBidLevel3Volume.value,
         askLevel4Price                                 |-> askLevel4Price.value,
         bidLevel4Price                                 |-> bidLevel4Price.value,
         askLevel4Volume                                |-> askLevel4Volume.value,
         bidLevel4Volume                                |-> bidLevel4Volume.value,
         lpAskLevel4Volume                              |-> lpAskLevel4Volume.value,
         lpBidLevel4Volume                              |-> lpBidLevel4Volume.value,
         askLevel5Price                                 |-> askLevel5Price.value,
         bidLevel5Price                                 |-> bidLevel5Price.value,
         askLevel5Volume                                |-> askLevel5Volume.value,
         bidLevel5Volume                                |-> bidLevel5Volume.value,
         lpAskLevel5Volume                              |-> lpAskLevel5Volume.value,
         lpBidLevel5Volume                              |-> lpBidLevel5Volume.value,
         totalAskVolumeLevel10                          |-> totalAskVolumeLevel10.value,
         totalBidVolumeLevel10                          |-> totalBidVolumeLevel10.value,
         midPrice                                       |-> midPrice.value,
         totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.value,
         totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.value,
         endKeyword                                     |-> endKeyword.value ], endKeyword.rest)

ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    [ messageSequenceNumber                          |-> [i \in 1 .. 8 |-> 0],
      boardId                                        |-> [i \in 1 .. 2 |-> 0],
      sessionId                                      |-> [i \in 1 .. 2 |-> 0],
      isinCode                                       |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx             |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem                  |-> [i \in 1 .. 12 |-> 0],
      priceChangeAgainstPreviousDay                  |-> [i \in 1 .. 1 |-> 0],
      aPriceChangeAgainstThePreviousDay              |-> [i \in 1 .. 11 |-> 0],
      tradingPrice                                   |-> [i \in 1 .. 11 |-> 0],
      tradingVolume                                  |-> [i \in 1 .. 10 |-> 0],
      openingPrice                                   |-> [i \in 1 .. 11 |-> 0],
      todaysHigh                                     |-> [i \in 1 .. 11 |-> 0],
      todaysLow                                      |-> [i \in 1 .. 11 |-> 0],
      accumulatedTradingVolume                       |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue                        |-> [i \in 1 .. 22 |-> 0],
      finalAskBidTypeCode                            |-> [i \in 1 .. 1 |-> 0],
      lpHoldingQuantity                              |-> [i \in 1 .. 15 |-> 0],
      askLevel1Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel1Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel1Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel1Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel1Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel1Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel2Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel2Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel3Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel3Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel4Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel4Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel5Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel5Volume                              |-> [i \in 1 .. 12 |-> 0],
      totalAskVolumeLevel10                          |-> [i \in 1 .. 12 |-> 0],
      totalBidVolumeLevel10                          |-> [i \in 1 .. 12 |-> 0],
      midPrice                                       |-> [i \in 1 .. 11 |-> 0],
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      endKeyword                                     |-> [i \in 1 .. 1 |-> 0] ]

(* Securities Order Filled Plus Quote Mm Lp Quotes Included 5 Level Message at zero, then each field in turn at the values it is checked at *)
CheckedSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    { ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.priceChangeAgainstPreviousDay = one] : one \in Sample(1) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.aPriceChangeAgainstThePreviousDay = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.tradingPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.tradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.openingPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.todaysHigh = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.todaysLow = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.finalAskBidTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpHoldingQuantity = one] : one \in Sample(15) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalAskVolumeLevel10 = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalBidVolumeLevel10 = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.midPrice = one] : one \in Sample(11) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Market Operation Ts Plus Quote Mm Lp Quotes Included 5 Level Message:   *)
(* 495 bytes                                                               *)
(***************************************************************************)

MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    [ messageSequenceNumber                          : Sample(8),
      boardId                                        : Sample(2),
      sessionId                                      : Sample(2),
      isinCode                                       : Sample(12),
      aDesignatedNumberForAnIssueFromKrx             : Sample(6),
      processingTimeOfTradingSystem                  : Sample(12),
      boardEventId                                   : Sample(3),
      startTimeOfABoardEvent                         : Sample(9),
      boardEventGroupCode                            : Sample(5),
      tradingHaltReasonCode                          : Sample(3),
      askLevel1Price                                 : Sample(11),
      bidLevel1Price                                 : Sample(11),
      askLevel1Volume                                : Sample(12),
      bidLevel1Volume                                : Sample(12),
      lpAskLevel1Volume                              : Sample(12),
      lpBidLevel1Volume                              : Sample(12),
      askLevel2Price                                 : Sample(11),
      bidLevel2Price                                 : Sample(11),
      askLevel2Volume                                : Sample(12),
      bidLevel2Volume                                : Sample(12),
      lpAskLevel2Volume                              : Sample(12),
      lpBidLevel2Volume                              : Sample(12),
      askLevel3Price                                 : Sample(11),
      bidLevel3Price                                 : Sample(11),
      askLevel3Volume                                : Sample(12),
      bidLevel3Volume                                : Sample(12),
      lpAskLevel3Volume                              : Sample(12),
      lpBidLevel3Volume                              : Sample(12),
      askLevel4Price                                 : Sample(11),
      bidLevel4Price                                 : Sample(11),
      askLevel4Volume                                : Sample(12),
      bidLevel4Volume                                : Sample(12),
      lpAskLevel4Volume                              : Sample(12),
      lpBidLevel4Volume                              : Sample(12),
      askLevel5Price                                 : Sample(11),
      bidLevel5Price                                 : Sample(11),
      askLevel5Volume                                : Sample(12),
      bidLevel5Volume                                : Sample(12),
      lpAskLevel5Volume                              : Sample(12),
      lpBidLevel5Volume                              : Sample(12),
      totalAskVolumeLevel10                          : Sample(12),
      totalBidVolumeLevel10                          : Sample(12),
      estimatedTradingPrice                          : Sample(11),
      estimatedTradingVolume                         : Sample(12),
      midPrice                                       : Sample(11),
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice : Sample(12),
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice : Sample(12),
      endKeyword                                     : Sample(1) ]

EncodeMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage(message) ==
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
        \o message.askLevel1Price
        \o message.bidLevel1Price
        \o message.askLevel1Volume
        \o message.bidLevel1Volume
        \o message.lpAskLevel1Volume
        \o message.lpBidLevel1Volume
        \o message.askLevel2Price
        \o message.bidLevel2Price
        \o message.askLevel2Volume
        \o message.bidLevel2Volume
        \o message.lpAskLevel2Volume
        \o message.lpBidLevel2Volume
        \o message.askLevel3Price
        \o message.bidLevel3Price
        \o message.askLevel3Volume
        \o message.bidLevel3Volume
        \o message.lpAskLevel3Volume
        \o message.lpBidLevel3Volume
        \o message.askLevel4Price
        \o message.bidLevel4Price
        \o message.askLevel4Volume
        \o message.bidLevel4Volume
        \o message.lpAskLevel4Volume
        \o message.lpBidLevel4Volume
        \o message.askLevel5Price
        \o message.bidLevel5Price
        \o message.askLevel5Volume
        \o message.bidLevel5Volume
        \o message.lpAskLevel5Volume
        \o message.lpBidLevel5Volume
        \o message.totalAskVolumeLevel10
        \o message.totalBidVolumeLevel10
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.midPrice
        \o message.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice
        \o message.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice
        \o message.endKeyword

DecodeMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage(bytes) ==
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
    LET askLevel1Price == ReadBytes(tradingHaltReasonCode.rest, 11) IN IF ~askLevel1Price.ok THEN Fail ELSE
    LET bidLevel1Price == ReadBytes(askLevel1Price.rest, 11) IN IF ~bidLevel1Price.ok THEN Fail ELSE
    LET askLevel1Volume == ReadBytes(bidLevel1Price.rest, 12) IN IF ~askLevel1Volume.ok THEN Fail ELSE
    LET bidLevel1Volume == ReadBytes(askLevel1Volume.rest, 12) IN IF ~bidLevel1Volume.ok THEN Fail ELSE
    LET lpAskLevel1Volume == ReadBytes(bidLevel1Volume.rest, 12) IN IF ~lpAskLevel1Volume.ok THEN Fail ELSE
    LET lpBidLevel1Volume == ReadBytes(lpAskLevel1Volume.rest, 12) IN IF ~lpBidLevel1Volume.ok THEN Fail ELSE
    LET askLevel2Price == ReadBytes(lpBidLevel1Volume.rest, 11) IN IF ~askLevel2Price.ok THEN Fail ELSE
    LET bidLevel2Price == ReadBytes(askLevel2Price.rest, 11) IN IF ~bidLevel2Price.ok THEN Fail ELSE
    LET askLevel2Volume == ReadBytes(bidLevel2Price.rest, 12) IN IF ~askLevel2Volume.ok THEN Fail ELSE
    LET bidLevel2Volume == ReadBytes(askLevel2Volume.rest, 12) IN IF ~bidLevel2Volume.ok THEN Fail ELSE
    LET lpAskLevel2Volume == ReadBytes(bidLevel2Volume.rest, 12) IN IF ~lpAskLevel2Volume.ok THEN Fail ELSE
    LET lpBidLevel2Volume == ReadBytes(lpAskLevel2Volume.rest, 12) IN IF ~lpBidLevel2Volume.ok THEN Fail ELSE
    LET askLevel3Price == ReadBytes(lpBidLevel2Volume.rest, 11) IN IF ~askLevel3Price.ok THEN Fail ELSE
    LET bidLevel3Price == ReadBytes(askLevel3Price.rest, 11) IN IF ~bidLevel3Price.ok THEN Fail ELSE
    LET askLevel3Volume == ReadBytes(bidLevel3Price.rest, 12) IN IF ~askLevel3Volume.ok THEN Fail ELSE
    LET bidLevel3Volume == ReadBytes(askLevel3Volume.rest, 12) IN IF ~bidLevel3Volume.ok THEN Fail ELSE
    LET lpAskLevel3Volume == ReadBytes(bidLevel3Volume.rest, 12) IN IF ~lpAskLevel3Volume.ok THEN Fail ELSE
    LET lpBidLevel3Volume == ReadBytes(lpAskLevel3Volume.rest, 12) IN IF ~lpBidLevel3Volume.ok THEN Fail ELSE
    LET askLevel4Price == ReadBytes(lpBidLevel3Volume.rest, 11) IN IF ~askLevel4Price.ok THEN Fail ELSE
    LET bidLevel4Price == ReadBytes(askLevel4Price.rest, 11) IN IF ~bidLevel4Price.ok THEN Fail ELSE
    LET askLevel4Volume == ReadBytes(bidLevel4Price.rest, 12) IN IF ~askLevel4Volume.ok THEN Fail ELSE
    LET bidLevel4Volume == ReadBytes(askLevel4Volume.rest, 12) IN IF ~bidLevel4Volume.ok THEN Fail ELSE
    LET lpAskLevel4Volume == ReadBytes(bidLevel4Volume.rest, 12) IN IF ~lpAskLevel4Volume.ok THEN Fail ELSE
    LET lpBidLevel4Volume == ReadBytes(lpAskLevel4Volume.rest, 12) IN IF ~lpBidLevel4Volume.ok THEN Fail ELSE
    LET askLevel5Price == ReadBytes(lpBidLevel4Volume.rest, 11) IN IF ~askLevel5Price.ok THEN Fail ELSE
    LET bidLevel5Price == ReadBytes(askLevel5Price.rest, 11) IN IF ~bidLevel5Price.ok THEN Fail ELSE
    LET askLevel5Volume == ReadBytes(bidLevel5Price.rest, 12) IN IF ~askLevel5Volume.ok THEN Fail ELSE
    LET bidLevel5Volume == ReadBytes(askLevel5Volume.rest, 12) IN IF ~bidLevel5Volume.ok THEN Fail ELSE
    LET lpAskLevel5Volume == ReadBytes(bidLevel5Volume.rest, 12) IN IF ~lpAskLevel5Volume.ok THEN Fail ELSE
    LET lpBidLevel5Volume == ReadBytes(lpAskLevel5Volume.rest, 12) IN IF ~lpBidLevel5Volume.ok THEN Fail ELSE
    LET totalAskVolumeLevel10 == ReadBytes(lpBidLevel5Volume.rest, 12) IN IF ~totalAskVolumeLevel10.ok THEN Fail ELSE
    LET totalBidVolumeLevel10 == ReadBytes(totalAskVolumeLevel10.rest, 12) IN IF ~totalBidVolumeLevel10.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(totalBidVolumeLevel10.rest, 11) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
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
         boardEventId                                   |-> boardEventId.value,
         startTimeOfABoardEvent                         |-> startTimeOfABoardEvent.value,
         boardEventGroupCode                            |-> boardEventGroupCode.value,
         tradingHaltReasonCode                          |-> tradingHaltReasonCode.value,
         askLevel1Price                                 |-> askLevel1Price.value,
         bidLevel1Price                                 |-> bidLevel1Price.value,
         askLevel1Volume                                |-> askLevel1Volume.value,
         bidLevel1Volume                                |-> bidLevel1Volume.value,
         lpAskLevel1Volume                              |-> lpAskLevel1Volume.value,
         lpBidLevel1Volume                              |-> lpBidLevel1Volume.value,
         askLevel2Price                                 |-> askLevel2Price.value,
         bidLevel2Price                                 |-> bidLevel2Price.value,
         askLevel2Volume                                |-> askLevel2Volume.value,
         bidLevel2Volume                                |-> bidLevel2Volume.value,
         lpAskLevel2Volume                              |-> lpAskLevel2Volume.value,
         lpBidLevel2Volume                              |-> lpBidLevel2Volume.value,
         askLevel3Price                                 |-> askLevel3Price.value,
         bidLevel3Price                                 |-> bidLevel3Price.value,
         askLevel3Volume                                |-> askLevel3Volume.value,
         bidLevel3Volume                                |-> bidLevel3Volume.value,
         lpAskLevel3Volume                              |-> lpAskLevel3Volume.value,
         lpBidLevel3Volume                              |-> lpBidLevel3Volume.value,
         askLevel4Price                                 |-> askLevel4Price.value,
         bidLevel4Price                                 |-> bidLevel4Price.value,
         askLevel4Volume                                |-> askLevel4Volume.value,
         bidLevel4Volume                                |-> bidLevel4Volume.value,
         lpAskLevel4Volume                              |-> lpAskLevel4Volume.value,
         lpBidLevel4Volume                              |-> lpBidLevel4Volume.value,
         askLevel5Price                                 |-> askLevel5Price.value,
         bidLevel5Price                                 |-> bidLevel5Price.value,
         askLevel5Volume                                |-> askLevel5Volume.value,
         bidLevel5Volume                                |-> bidLevel5Volume.value,
         lpAskLevel5Volume                              |-> lpAskLevel5Volume.value,
         lpBidLevel5Volume                              |-> lpBidLevel5Volume.value,
         totalAskVolumeLevel10                          |-> totalAskVolumeLevel10.value,
         totalBidVolumeLevel10                          |-> totalBidVolumeLevel10.value,
         estimatedTradingPrice                          |-> estimatedTradingPrice.value,
         estimatedTradingVolume                         |-> estimatedTradingVolume.value,
         midPrice                                       |-> midPrice.value,
         totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> totalMidPriceAskVolumeTotalAskVolumeOnMidPrice.value,
         totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> totalMidPriceBidVolumeTotalBidVolumeOnMidPrice.value,
         endKeyword                                     |-> endKeyword.value ], endKeyword.rest)

ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    [ messageSequenceNumber                          |-> [i \in 1 .. 8 |-> 0],
      boardId                                        |-> [i \in 1 .. 2 |-> 0],
      sessionId                                      |-> [i \in 1 .. 2 |-> 0],
      isinCode                                       |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssueFromKrx             |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem                  |-> [i \in 1 .. 12 |-> 0],
      boardEventId                                   |-> [i \in 1 .. 3 |-> 0],
      startTimeOfABoardEvent                         |-> [i \in 1 .. 9 |-> 0],
      boardEventGroupCode                            |-> [i \in 1 .. 5 |-> 0],
      tradingHaltReasonCode                          |-> [i \in 1 .. 3 |-> 0],
      askLevel1Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel1Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel1Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel1Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel1Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel1Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel2Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel2Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel2Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel2Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel3Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel3Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel3Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel3Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel4Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel4Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel4Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel4Volume                              |-> [i \in 1 .. 12 |-> 0],
      askLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      bidLevel5Price                                 |-> [i \in 1 .. 11 |-> 0],
      askLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      bidLevel5Volume                                |-> [i \in 1 .. 12 |-> 0],
      lpAskLevel5Volume                              |-> [i \in 1 .. 12 |-> 0],
      lpBidLevel5Volume                              |-> [i \in 1 .. 12 |-> 0],
      totalAskVolumeLevel10                          |-> [i \in 1 .. 12 |-> 0],
      totalBidVolumeLevel10                          |-> [i \in 1 .. 12 |-> 0],
      estimatedTradingPrice                          |-> [i \in 1 .. 11 |-> 0],
      estimatedTradingVolume                         |-> [i \in 1 .. 12 |-> 0],
      midPrice                                       |-> [i \in 1 .. 11 |-> 0],
      totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> [i \in 1 .. 12 |-> 0],
      endKeyword                                     |-> [i \in 1 .. 1 |-> 0] ]

(* Market Operation Ts Plus Quote Mm Lp Quotes Included 5 Level Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    { ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.aDesignatedNumberForAnIssueFromKrx = one] : one \in Sample(6) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.boardEventId = one] : one \in Sample(3) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.startTimeOfABoardEvent = one] : one \in Sample(9) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.boardEventGroupCode = one] : one \in Sample(5) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.tradingHaltReasonCode = one] : one \in Sample(3) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel1Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel1Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel2Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel2Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel3Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel3Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel4Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel4Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel5Price = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.askLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.bidLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpAskLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.lpBidLevel5Volume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalAskVolumeLevel10 = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalBidVolumeLevel10 = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.midPrice = one] : one \in Sample(11) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = one] : one \in Sample(12) }
        \cup { [ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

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
(* Payload, selected by TR Code                                            *)
(***************************************************************************)

PollingDataMessageCode == <<73, 50, 53, 48, 48>>  \* "I2500"
SecuritiesQuoteMmLpQuotesIncluded5LevelMessageCode == <<66, 55, 53, 51, 83>>  \* "B753S"
SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessageCode == <<71, 55, 53, 51, 83>>  \* "G753S"
MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessageCode == <<82, 49, 53, 51, 83>>  \* "R153S"
SecuritiesOrderFilledMessageCode == <<65, 51, 53, 51, 83>>  \* "A353S"
MarketOperationTsMessageCode == <<65, 55, 53, 51, 83>>  \* "A753S"
IssueClosingMessageCode == <<65, 54, 53, 51, 83>>  \* "A653S"
TriggeringRemovingViMessageCode == <<82, 56, 53, 51, 83>>  \* "R853S"
ClosingPriceTradingQuoteMessageCode == <<69, 49, 53, 51, 83>>  \* "E153S"

Payload ==
    [ tag : {PollingDataMessageCode}, body : PollingDataMessage ]
        \cup [ tag : {SecuritiesQuoteMmLpQuotesIncluded5LevelMessageCode}, body : SecuritiesQuoteMmLpQuotesIncluded5LevelMessage ]
        \cup [ tag : {SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessageCode}, body : SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage ]
        \cup [ tag : {MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessageCode}, body : MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage ]
        \cup [ tag : {SecuritiesOrderFilledMessageCode}, body : SecuritiesOrderFilledMessage ]
        \cup [ tag : {MarketOperationTsMessageCode}, body : MarketOperationTsMessage ]
        \cup [ tag : {IssueClosingMessageCode}, body : IssueClosingMessage ]
        \cup [ tag : {TriggeringRemovingViMessageCode}, body : TriggeringRemovingViMessage ]
        \cup [ tag : {ClosingPriceTradingQuoteMessageCode}, body : ClosingPriceTradingQuoteMessage ]

EncodePayload(message) ==
    CASE message.tag = PollingDataMessageCode -> EncodePollingDataMessage(message.body)
      [] message.tag = SecuritiesQuoteMmLpQuotesIncluded5LevelMessageCode -> EncodeSecuritiesQuoteMmLpQuotesIncluded5LevelMessage(message.body)
      [] message.tag = SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessageCode -> EncodeSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage(message.body)
      [] message.tag = MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessageCode -> EncodeMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage(message.body)
      [] message.tag = SecuritiesOrderFilledMessageCode -> EncodeSecuritiesOrderFilledMessage(message.body)
      [] message.tag = MarketOperationTsMessageCode -> EncodeMarketOperationTsMessage(message.body)
      [] message.tag = IssueClosingMessageCode -> EncodeIssueClosingMessage(message.body)
      [] message.tag = TriggeringRemovingViMessageCode -> EncodeTriggeringRemovingViMessage(message.body)
      [] message.tag = ClosingPriceTradingQuoteMessageCode -> EncodeClosingPriceTradingQuoteMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = PollingDataMessageCode -> DecodePollingDataMessage(bytes)
              [] tag = SecuritiesQuoteMmLpQuotesIncluded5LevelMessageCode -> DecodeSecuritiesQuoteMmLpQuotesIncluded5LevelMessage(bytes)
              [] tag = SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessageCode -> DecodeSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage(bytes)
              [] tag = MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessageCode -> DecodeMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage(bytes)
              [] tag = SecuritiesOrderFilledMessageCode -> DecodeSecuritiesOrderFilledMessage(bytes)
              [] tag = MarketOperationTsMessageCode -> DecodeMarketOperationTsMessage(bytes)
              [] tag = IssueClosingMessageCode -> DecodeIssueClosingMessage(bytes)
              [] tag = TriggeringRemovingViMessageCode -> DecodeTriggeringRemovingViMessage(bytes)
              [] tag = ClosingPriceTradingQuoteMessageCode -> DecodeClosingPriceTradingQuoteMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> PollingDataMessageCode, body |-> ZeroPollingDataMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> PollingDataMessageCode, body |-> one] : one \in CheckedPollingDataMessage }
        \cup { [tag |-> SecuritiesQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> one] : one \in CheckedSecuritiesQuoteMmLpQuotesIncluded5LevelMessage }
        \cup { [tag |-> SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> one] : one \in CheckedSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage }
        \cup { [tag |-> MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> one] : one \in CheckedMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage }
        \cup { [tag |-> SecuritiesOrderFilledMessageCode, body |-> one] : one \in CheckedSecuritiesOrderFilledMessage }
        \cup { [tag |-> MarketOperationTsMessageCode, body |-> one] : one \in CheckedMarketOperationTsMessage }
        \cup { [tag |-> IssueClosingMessageCode, body |-> one] : one \in CheckedIssueClosingMessage }
        \cup { [tag |-> TriggeringRemovingViMessageCode, body |-> one] : one \in CheckedTriggeringRemovingViMessage }
        \cup { [tag |-> ClosingPriceTradingQuoteMessageCode, body |-> one] : one \in CheckedClosingPriceTradingQuoteMessage }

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
      [ZeroPacket EXCEPT !.payload = [tag |-> SecuritiesQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> ZeroSecuritiesQuoteMmLpQuotesIncluded5LevelMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> ZeroSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> ZeroMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> SecuritiesOrderFilledMessageCode, body |-> ZeroSecuritiesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MarketOperationTsMessageCode, body |-> ZeroMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> IssueClosingMessageCode, body |-> ZeroIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> TriggeringRemovingViMessageCode, body |-> ZeroTriggeringRemovingViMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ClosingPriceTradingQuoteMessageCode, body |-> ZeroClosingPriceTradingQuoteMessage]] }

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

(* Every Securities Quote Mm Lp Quotes Included 5 Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecuritiesQuoteMmLpQuotesIncluded5LevelMessage ==
    \A message \in CheckedSecuritiesQuoteMmLpQuotesIncluded5LevelMessage :
        LET read == DecodeSecuritiesQuoteMmLpQuotesIncluded5LevelMessage(EncodeSecuritiesQuoteMmLpQuotesIncluded5LevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Securities Order Filled Plus Quote Mm Lp Quotes Included 5 Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    \A message \in CheckedSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage :
        LET read == DecodeSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage(EncodeSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Operation Ts Plus Quote Mm Lp Quotes Included 5 Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    \A message \in CheckedMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage :
        LET read == DecodeMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage(EncodeMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage(message))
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

(* Securities Quote Mm Lp Quotes Included 5 Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecuritiesQuoteMmLpQuotesIncluded5LevelMessage ==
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
              lpAskLevel1Volume                              |-> Placed(89, 12),
              lpBidLevel1Volume                              |-> Placed(101, 12),
              askLevel2Price                                 |-> Placed(113, 11),
              bidLevel2Price                                 |-> Placed(124, 11),
              askLevel2Volume                                |-> Placed(135, 12),
              bidLevel2Volume                                |-> Placed(147, 12),
              lpAskLevel2Volume                              |-> Placed(159, 12),
              lpBidLevel2Volume                              |-> Placed(171, 12),
              askLevel3Price                                 |-> Placed(183, 11),
              bidLevel3Price                                 |-> Placed(194, 11),
              askLevel3Volume                                |-> Placed(205, 12),
              bidLevel3Volume                                |-> Placed(217, 12),
              lpAskLevel3Volume                              |-> Placed(229, 12),
              lpBidLevel3Volume                              |-> Placed(241, 12),
              askLevel4Price                                 |-> Placed(253, 11),
              bidLevel4Price                                 |-> Placed(264, 11),
              askLevel4Volume                                |-> Placed(275, 12),
              bidLevel4Volume                                |-> Placed(287, 12),
              lpAskLevel4Volume                              |-> Placed(299, 12),
              lpBidLevel4Volume                              |-> Placed(311, 12),
              askLevel5Price                                 |-> Placed(323, 11),
              bidLevel5Price                                 |-> Placed(334, 11),
              askLevel5Volume                                |-> Placed(345, 12),
              bidLevel5Volume                                |-> Placed(357, 12),
              lpAskLevel5Volume                              |-> Placed(369, 12),
              lpBidLevel5Volume                              |-> Placed(381, 12),
              totalAskVolume                                 |-> Placed(393, 12),
              totalBidVolume                                 |-> Placed(405, 12),
              estimatedTradingPrice                          |-> Placed(417, 11),
              estimatedTradingVolume                         |-> Placed(428, 12),
              midPrice                                       |-> Placed(440, 11),
              totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> Placed(451, 12),
              totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> Placed(463, 12),
              endKeyword                                     |-> Placed(475, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 475) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssueFromKrx = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.askLevel1Price = Paged(43, 11), !.bidLevel1Price = Paged(54, 11), !.askLevel1Volume = Paged(65, 12), !.bidLevel1Volume = Paged(77, 12), !.lpAskLevel1Volume = Paged(89, 12), !.lpBidLevel1Volume = Paged(101, 12), !.askLevel2Price = Paged(113, 11), !.bidLevel2Price = Paged(124, 11), !.askLevel2Volume = Paged(135, 12), !.bidLevel2Volume = Paged(147, 12), !.lpAskLevel2Volume = Paged(159, 12), !.lpBidLevel2Volume = Paged(171, 12), !.askLevel3Price = Paged(183, 11), !.bidLevel3Price = Paged(194, 11), !.askLevel3Volume = Paged(205, 12), !.bidLevel3Volume = Paged(217, 12), !.lpAskLevel3Volume = Paged(229, 12), !.lpBidLevel3Volume = Paged(241, 12), !.askLevel4Price = Paged(253, 11), !.bidLevel4Price = Paged(264, 11), !.askLevel4Volume = Paged(275, 12), !.bidLevel4Volume = Paged(287, 12), !.lpAskLevel4Volume = Paged(299, 12), !.lpBidLevel4Volume = Paged(311, 12), !.askLevel5Price = Paged(323, 11), !.bidLevel5Price = Paged(334, 11), !.askLevel5Volume = Paged(345, 12), !.bidLevel5Volume = Paged(357, 12), !.lpAskLevel5Volume = Paged(369, 12), !.lpBidLevel5Volume = Paged(381, 12), !.totalAskVolume = Paged(393, 12), !.totalBidVolume = Paged(405, 12), !.estimatedTradingPrice = Paged(417, 11), !.estimatedTradingVolume = Paged(428, 12), !.midPrice = Paged(440, 11), !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = Paged(451, 12), !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = Paged(463, 12), !.endKeyword = Paged(475, 1)],
         sent  |-> Paged(1, 475) ] >>

(* Securities Quote Mm Lp Quotes Included 5 Level Message writes every byte where the model places it, and reads it from there *)
LayoutSecuritiesQuoteMmLpQuotesIncluded5LevelMessage ==
    \A at \in DOMAIN LaidSecuritiesQuoteMmLpQuotesIncluded5LevelMessage :
        LET laid == LaidSecuritiesQuoteMmLpQuotesIncluded5LevelMessage[at]
            read == DecodeSecuritiesQuoteMmLpQuotesIncluded5LevelMessage(laid.sent)
        IN  /\ EncodeSecuritiesQuoteMmLpQuotesIncluded5LevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Securities Order Filled Plus Quote Mm Lp Quotes Included 5 Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    LET first ==
            [ messageSequenceNumber                          |-> Placed(1, 8),
              boardId                                        |-> Placed(9, 2),
              sessionId                                      |-> Placed(11, 2),
              isinCode                                       |-> Placed(13, 12),
              aDesignatedNumberForAnIssueFromKrx             |-> Placed(25, 6),
              processingTimeOfTradingSystem                  |-> Placed(31, 12),
              priceChangeAgainstPreviousDay                  |-> Placed(43, 1),
              aPriceChangeAgainstThePreviousDay              |-> Placed(44, 11),
              tradingPrice                                   |-> Placed(55, 11),
              tradingVolume                                  |-> Placed(66, 10),
              openingPrice                                   |-> Placed(76, 11),
              todaysHigh                                     |-> Placed(87, 11),
              todaysLow                                      |-> Placed(98, 11),
              accumulatedTradingVolume                       |-> Placed(109, 12),
              accumulatedTradingValue                        |-> Placed(121, 22),
              finalAskBidTypeCode                            |-> Placed(143, 1),
              lpHoldingQuantity                              |-> Placed(144, 15),
              askLevel1Price                                 |-> Placed(159, 11),
              bidLevel1Price                                 |-> Placed(170, 11),
              askLevel1Volume                                |-> Placed(181, 12),
              bidLevel1Volume                                |-> Placed(193, 12),
              lpAskLevel1Volume                              |-> Placed(205, 12),
              lpBidLevel1Volume                              |-> Placed(217, 12),
              askLevel2Price                                 |-> Placed(229, 11),
              bidLevel2Price                                 |-> Placed(240, 11),
              askLevel2Volume                                |-> Placed(251, 12),
              bidLevel2Volume                                |-> Placed(263, 12),
              lpAskLevel2Volume                              |-> Placed(275, 12),
              lpBidLevel2Volume                              |-> Placed(287, 12),
              askLevel3Price                                 |-> Placed(299, 11),
              bidLevel3Price                                 |-> Placed(310, 11),
              askLevel3Volume                                |-> Placed(321, 12),
              bidLevel3Volume                                |-> Placed(333, 12),
              lpAskLevel3Volume                              |-> Placed(345, 12),
              lpBidLevel3Volume                              |-> Placed(357, 12),
              askLevel4Price                                 |-> Placed(369, 11),
              bidLevel4Price                                 |-> Placed(380, 11),
              askLevel4Volume                                |-> Placed(391, 12),
              bidLevel4Volume                                |-> Placed(403, 12),
              lpAskLevel4Volume                              |-> Placed(415, 12),
              lpBidLevel4Volume                              |-> Placed(427, 12),
              askLevel5Price                                 |-> Placed(439, 11),
              bidLevel5Price                                 |-> Placed(450, 11),
              askLevel5Volume                                |-> Placed(461, 12),
              bidLevel5Volume                                |-> Placed(473, 12),
              lpAskLevel5Volume                              |-> Placed(485, 12),
              lpBidLevel5Volume                              |-> Placed(497, 12),
              totalAskVolumeLevel10                          |-> Placed(509, 12),
              totalBidVolumeLevel10                          |-> Placed(521, 12),
              midPrice                                       |-> Placed(533, 11),
              totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> Placed(544, 12),
              totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> Placed(556, 12),
              endKeyword                                     |-> Placed(568, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 568) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssueFromKrx = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.priceChangeAgainstPreviousDay = Paged(43, 1), !.aPriceChangeAgainstThePreviousDay = Paged(44, 11), !.tradingPrice = Paged(55, 11), !.tradingVolume = Paged(66, 10), !.openingPrice = Paged(76, 11), !.todaysHigh = Paged(87, 11), !.todaysLow = Paged(98, 11), !.accumulatedTradingVolume = Paged(109, 12), !.accumulatedTradingValue = Paged(121, 22), !.finalAskBidTypeCode = Paged(143, 1), !.lpHoldingQuantity = Paged(144, 15), !.askLevel1Price = Paged(159, 11), !.bidLevel1Price = Paged(170, 11), !.askLevel1Volume = Paged(181, 12), !.bidLevel1Volume = Paged(193, 12), !.lpAskLevel1Volume = Paged(205, 12), !.lpBidLevel1Volume = Paged(217, 12), !.askLevel2Price = Paged(229, 11), !.bidLevel2Price = Paged(240, 11), !.askLevel2Volume = Paged(251, 12), !.bidLevel2Volume = Paged(263, 12), !.lpAskLevel2Volume = Paged(275, 12), !.lpBidLevel2Volume = Paged(287, 12), !.askLevel3Price = Paged(299, 11), !.bidLevel3Price = Paged(310, 11), !.askLevel3Volume = Paged(321, 12), !.bidLevel3Volume = Paged(333, 12), !.lpAskLevel3Volume = Paged(345, 12), !.lpBidLevel3Volume = Paged(357, 12), !.askLevel4Price = Paged(369, 11), !.bidLevel4Price = Paged(380, 11), !.askLevel4Volume = Paged(391, 12), !.bidLevel4Volume = Paged(403, 12), !.lpAskLevel4Volume = Paged(415, 12), !.lpBidLevel4Volume = Paged(427, 12), !.askLevel5Price = Paged(439, 11), !.bidLevel5Price = Paged(450, 11), !.askLevel5Volume = Paged(461, 12), !.bidLevel5Volume = Paged(473, 12), !.lpAskLevel5Volume = Paged(485, 12), !.lpBidLevel5Volume = Paged(497, 12), !.totalAskVolumeLevel10 = Paged(509, 12), !.totalBidVolumeLevel10 = Paged(521, 12), !.midPrice = Paged(533, 11), !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = Paged(544, 12), !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = Paged(556, 12), !.endKeyword = Paged(568, 1)],
         sent  |-> Paged(1, 568) ] >>

(* Securities Order Filled Plus Quote Mm Lp Quotes Included 5 Level Message writes every byte where the model places it, and reads it from there *)
LayoutSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    \A at \in DOMAIN LaidSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage :
        LET laid == LaidSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage[at]
            read == DecodeSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage(laid.sent)
        IN  /\ EncodeSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Operation Ts Plus Quote Mm Lp Quotes Included 5 Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    LET first ==
            [ messageSequenceNumber                          |-> Placed(1, 8),
              boardId                                        |-> Placed(9, 2),
              sessionId                                      |-> Placed(11, 2),
              isinCode                                       |-> Placed(13, 12),
              aDesignatedNumberForAnIssueFromKrx             |-> Placed(25, 6),
              processingTimeOfTradingSystem                  |-> Placed(31, 12),
              boardEventId                                   |-> Placed(43, 3),
              startTimeOfABoardEvent                         |-> Placed(46, 9),
              boardEventGroupCode                            |-> Placed(55, 5),
              tradingHaltReasonCode                          |-> Placed(60, 3),
              askLevel1Price                                 |-> Placed(63, 11),
              bidLevel1Price                                 |-> Placed(74, 11),
              askLevel1Volume                                |-> Placed(85, 12),
              bidLevel1Volume                                |-> Placed(97, 12),
              lpAskLevel1Volume                              |-> Placed(109, 12),
              lpBidLevel1Volume                              |-> Placed(121, 12),
              askLevel2Price                                 |-> Placed(133, 11),
              bidLevel2Price                                 |-> Placed(144, 11),
              askLevel2Volume                                |-> Placed(155, 12),
              bidLevel2Volume                                |-> Placed(167, 12),
              lpAskLevel2Volume                              |-> Placed(179, 12),
              lpBidLevel2Volume                              |-> Placed(191, 12),
              askLevel3Price                                 |-> Placed(203, 11),
              bidLevel3Price                                 |-> Placed(214, 11),
              askLevel3Volume                                |-> Placed(225, 12),
              bidLevel3Volume                                |-> Placed(237, 12),
              lpAskLevel3Volume                              |-> Placed(249, 12),
              lpBidLevel3Volume                              |-> Placed(261, 12),
              askLevel4Price                                 |-> Placed(273, 11),
              bidLevel4Price                                 |-> Placed(284, 11),
              askLevel4Volume                                |-> Placed(295, 12),
              bidLevel4Volume                                |-> Placed(307, 12),
              lpAskLevel4Volume                              |-> Placed(319, 12),
              lpBidLevel4Volume                              |-> Placed(331, 12),
              askLevel5Price                                 |-> Placed(343, 11),
              bidLevel5Price                                 |-> Placed(354, 11),
              askLevel5Volume                                |-> Placed(365, 12),
              bidLevel5Volume                                |-> Placed(377, 12),
              lpAskLevel5Volume                              |-> Placed(389, 12),
              lpBidLevel5Volume                              |-> Placed(401, 12),
              totalAskVolumeLevel10                          |-> Placed(413, 12),
              totalBidVolumeLevel10                          |-> Placed(425, 12),
              estimatedTradingPrice                          |-> Placed(437, 11),
              estimatedTradingVolume                         |-> Placed(448, 12),
              midPrice                                       |-> Placed(460, 11),
              totalMidPriceAskVolumeTotalAskVolumeOnMidPrice |-> Placed(471, 12),
              totalMidPriceBidVolumeTotalBidVolumeOnMidPrice |-> Placed(483, 12),
              endKeyword                                     |-> Placed(495, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 495) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssueFromKrx = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.boardEventId = Paged(43, 3), !.startTimeOfABoardEvent = Paged(46, 9), !.boardEventGroupCode = Paged(55, 5), !.tradingHaltReasonCode = Paged(60, 3), !.askLevel1Price = Paged(63, 11), !.bidLevel1Price = Paged(74, 11), !.askLevel1Volume = Paged(85, 12), !.bidLevel1Volume = Paged(97, 12), !.lpAskLevel1Volume = Paged(109, 12), !.lpBidLevel1Volume = Paged(121, 12), !.askLevel2Price = Paged(133, 11), !.bidLevel2Price = Paged(144, 11), !.askLevel2Volume = Paged(155, 12), !.bidLevel2Volume = Paged(167, 12), !.lpAskLevel2Volume = Paged(179, 12), !.lpBidLevel2Volume = Paged(191, 12), !.askLevel3Price = Paged(203, 11), !.bidLevel3Price = Paged(214, 11), !.askLevel3Volume = Paged(225, 12), !.bidLevel3Volume = Paged(237, 12), !.lpAskLevel3Volume = Paged(249, 12), !.lpBidLevel3Volume = Paged(261, 12), !.askLevel4Price = Paged(273, 11), !.bidLevel4Price = Paged(284, 11), !.askLevel4Volume = Paged(295, 12), !.bidLevel4Volume = Paged(307, 12), !.lpAskLevel4Volume = Paged(319, 12), !.lpBidLevel4Volume = Paged(331, 12), !.askLevel5Price = Paged(343, 11), !.bidLevel5Price = Paged(354, 11), !.askLevel5Volume = Paged(365, 12), !.bidLevel5Volume = Paged(377, 12), !.lpAskLevel5Volume = Paged(389, 12), !.lpBidLevel5Volume = Paged(401, 12), !.totalAskVolumeLevel10 = Paged(413, 12), !.totalBidVolumeLevel10 = Paged(425, 12), !.estimatedTradingPrice = Paged(437, 11), !.estimatedTradingVolume = Paged(448, 12), !.midPrice = Paged(460, 11), !.totalMidPriceAskVolumeTotalAskVolumeOnMidPrice = Paged(471, 12), !.totalMidPriceBidVolumeTotalBidVolumeOnMidPrice = Paged(483, 12), !.endKeyword = Paged(495, 1)],
         sent  |-> Paged(1, 495) ] >>

(* Market Operation Ts Plus Quote Mm Lp Quotes Included 5 Level Message writes every byte where the model places it, and reads it from there *)
LayoutMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage ==
    \A at \in DOMAIN LaidMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage :
        LET laid == LaidMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage[at]
            read == DecodeMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage(laid.sent)
        IN  /\ EncodeMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage(laid.value) = laid.sent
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

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ payload |-> [tag |-> PollingDataMessageCode, body |-> LaidPollingDataMessage[1].value] ],
         sent  |-> <<73, 50, 53, 48, 48>> \o LaidPollingDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecuritiesQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> LaidSecuritiesQuoteMmLpQuotesIncluded5LevelMessage[1].value] ],
         sent  |-> <<66, 55, 53, 51, 83>> \o LaidSecuritiesQuoteMmLpQuotesIncluded5LevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> LaidSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage[1].value] ],
         sent  |-> <<71, 55, 53, 51, 83>> \o LaidSecuritiesOrderFilledPlusQuoteMmLpQuotesIncluded5LevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessageCode, body |-> LaidMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage[1].value] ],
         sent  |-> <<82, 49, 53, 51, 83>> \o LaidMarketOperationTsPlusQuoteMmLpQuotesIncluded5LevelMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SecuritiesOrderFilledMessageCode, body |-> LaidSecuritiesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 53, 51, 83>> \o LaidSecuritiesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MarketOperationTsMessageCode, body |-> LaidMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 53, 51, 83>> \o LaidMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> IssueClosingMessageCode, body |-> LaidIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 53, 51, 83>> \o LaidIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> TriggeringRemovingViMessageCode, body |-> LaidTriggeringRemovingViMessage[1].value] ],
         sent  |-> <<82, 56, 53, 51, 83>> \o LaidTriggeringRemovingViMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ClosingPriceTradingQuoteMessageCode, body |-> LaidClosingPriceTradingQuoteMessage[1].value] ],
         sent  |-> <<69, 49, 53, 51, 83>> \o LaidClosingPriceTradingQuoteMessage[1].sent ] >>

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

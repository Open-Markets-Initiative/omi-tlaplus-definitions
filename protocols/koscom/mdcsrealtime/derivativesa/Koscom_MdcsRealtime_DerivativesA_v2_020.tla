-------------- MODULE Koscom_MdcsRealtime_DerivativesA_v2_020 --------------
(***************************************************************************)
(* Koscom Co., Ltd. MDCS Realtime Derivatives A v2.020                     *)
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
(* Note: Five Levels is written as 5 slots, however many of them the count *)
(* beside it says are in use.                                              *)
(*                                                                         *)
(* Note: Ten Levels is written as 10 slots, however many of them the count *)
(* beside it says are in use.                                              *)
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
(* Five Levels: 46 bytes                                                   *)
(***************************************************************************)

FiveLevels ==
    [ askPrice       : Sample(9),
      bidPrice       : Sample(9),
      askVolume      : Sample(9),
      bidVolume      : Sample(9),
      askOrderCounts : Sample(5),
      bidOrderCounts : Sample(5) ]

EncodeFiveLevels(message) ==
    message.askPrice
        \o message.bidPrice
        \o message.askVolume
        \o message.bidVolume
        \o message.askOrderCounts
        \o message.bidOrderCounts

DecodeFiveLevels(bytes) ==
    LET askPrice == ReadBytes(bytes, 9) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askPrice.rest, 9) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(bidPrice.rest, 9) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(askVolume.rest, 9) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askOrderCounts == ReadBytes(bidVolume.rest, 5) IN IF ~askOrderCounts.ok THEN Fail ELSE
    LET bidOrderCounts == ReadBytes(askOrderCounts.rest, 5) IN IF ~bidOrderCounts.ok THEN Fail ELSE
    Ok([ askPrice       |-> askPrice.value,
         bidPrice       |-> bidPrice.value,
         askVolume      |-> askVolume.value,
         bidVolume      |-> bidVolume.value,
         askOrderCounts |-> askOrderCounts.value,
         bidOrderCounts |-> bidOrderCounts.value ], bidOrderCounts.rest)

ZeroFiveLevels ==
    [ askPrice       |-> [i \in 1 .. 9 |-> 0],
      bidPrice       |-> [i \in 1 .. 9 |-> 0],
      askVolume      |-> [i \in 1 .. 9 |-> 0],
      bidVolume      |-> [i \in 1 .. 9 |-> 0],
      askOrderCounts |-> [i \in 1 .. 5 |-> 0],
      bidOrderCounts |-> [i \in 1 .. 5 |-> 0] ]

(* Five Levels at zero, then each field in turn at the values it is checked at *)
CheckedFiveLevels ==
    { ZeroFiveLevels }
        \cup { [ZeroFiveLevels EXCEPT !.askPrice = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels EXCEPT !.bidPrice = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels EXCEPT !.askVolume = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels EXCEPT !.bidVolume = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels EXCEPT !.askOrderCounts = one] : one \in Sample(5) }
        \cup { [ZeroFiveLevels EXCEPT !.bidOrderCounts = one] : one \in Sample(5) }

(* A run of Five Levels, written one after another *)
RECURSIVE EncodeFiveLevelsList(_)
EncodeFiveLevelsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFiveLevels(Head(messages)) \o EncodeFiveLevelsList(Tail(messages))

(* As many Five Levels as the field that counts them says *)
RECURSIVE ReadFiveLevelsList(_, _)
ReadFiveLevelsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFiveLevels(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFiveLevelsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Five Levels of each kind, for the lists that carry them *)
OneFiveLevels == { ZeroFiveLevels }

(* The 5 slots a run of Five Levels is written as, whatever the field beside it says are in use *)
SlotsFiveLevels == { [i \in 1 .. 5 |-> one] : one \in OneFiveLevels }

(***************************************************************************)
(* Derivatives Quote Five Levels Message                                   *)
(***************************************************************************)

DerivativesQuoteFiveLevelsMessage ==
    [ messageSequenceNumber         : Sample(8),
      boardId                       : Sample(2),
      sessionId                     : Sample(2),
      isinCode                      : Sample(12),
      aDesignatedNumberForAnIssue   : Sample(6),
      processingTimeOfTradingSystem : Sample(12),
      fiveLevels                    : SlotsFiveLevels,
      askTotalVolume                : Sample(9),
      bidTotalVolume                : Sample(9),
      askPriceValidCounts           : Sample(5),
      bidPriceValidCounts           : Sample(5),
      estimatedTradingPrice         : Sample(9),
      estimatedTradingVolume        : Sample(9),
      endKeyword                    : Sample(1) ]

EncodeDerivativesQuoteFiveLevelsMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o EncodeFiveLevelsList(message.fiveLevels)
        \o message.askTotalVolume
        \o message.bidTotalVolume
        \o message.askPriceValidCounts
        \o message.bidPriceValidCounts
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.endKeyword

DecodeDerivativesQuoteFiveLevelsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET fiveLevels == ReadFiveLevelsList(processingTimeOfTradingSystem.rest, 5) IN IF ~fiveLevels.ok THEN Fail ELSE
    LET askTotalVolume == ReadBytes(fiveLevels.rest, 9) IN IF ~askTotalVolume.ok THEN Fail ELSE
    LET bidTotalVolume == ReadBytes(askTotalVolume.rest, 9) IN IF ~bidTotalVolume.ok THEN Fail ELSE
    LET askPriceValidCounts == ReadBytes(bidTotalVolume.rest, 5) IN IF ~askPriceValidCounts.ok THEN Fail ELSE
    LET bidPriceValidCounts == ReadBytes(askPriceValidCounts.rest, 5) IN IF ~bidPriceValidCounts.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(bidPriceValidCounts.rest, 9) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
    LET estimatedTradingVolume == ReadBytes(estimatedTradingPrice.rest, 9) IN IF ~estimatedTradingVolume.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(estimatedTradingVolume.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber         |-> messageSequenceNumber.value,
         boardId                       |-> boardId.value,
         sessionId                     |-> sessionId.value,
         isinCode                      |-> isinCode.value,
         aDesignatedNumberForAnIssue   |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem |-> processingTimeOfTradingSystem.value,
         fiveLevels                    |-> fiveLevels.value,
         askTotalVolume                |-> askTotalVolume.value,
         bidTotalVolume                |-> bidTotalVolume.value,
         askPriceValidCounts           |-> askPriceValidCounts.value,
         bidPriceValidCounts           |-> bidPriceValidCounts.value,
         estimatedTradingPrice         |-> estimatedTradingPrice.value,
         estimatedTradingVolume        |-> estimatedTradingVolume.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesQuoteFiveLevelsMessage ==
    [ messageSequenceNumber         |-> [i \in 1 .. 8 |-> 0],
      boardId                       |-> [i \in 1 .. 2 |-> 0],
      sessionId                     |-> [i \in 1 .. 2 |-> 0],
      isinCode                      |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue   |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem |-> [i \in 1 .. 12 |-> 0],
      fiveLevels                    |-> [i \in 1 .. 5 |-> ZeroFiveLevels],
      askTotalVolume                |-> [i \in 1 .. 9 |-> 0],
      bidTotalVolume                |-> [i \in 1 .. 9 |-> 0],
      askPriceValidCounts           |-> [i \in 1 .. 5 |-> 0],
      bidPriceValidCounts           |-> [i \in 1 .. 5 |-> 0],
      estimatedTradingPrice         |-> [i \in 1 .. 9 |-> 0],
      estimatedTradingVolume        |-> [i \in 1 .. 9 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Quote Five Levels Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesQuoteFiveLevelsMessage ==
    { ZeroDerivativesQuoteFiveLevelsMessage }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.fiveLevels = one] : one \in SlotsFiveLevels }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.askTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.bidTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.askPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.bidPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuoteFiveLevelsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Ten Levels: 46 bytes                                                    *)
(***************************************************************************)

TenLevels ==
    [ askPrice       : Sample(9),
      bidPrice       : Sample(9),
      askVolume      : Sample(9),
      bidVolume      : Sample(9),
      askOrderCounts : Sample(5),
      bidOrderCounts : Sample(5) ]

EncodeTenLevels(message) ==
    message.askPrice
        \o message.bidPrice
        \o message.askVolume
        \o message.bidVolume
        \o message.askOrderCounts
        \o message.bidOrderCounts

DecodeTenLevels(bytes) ==
    LET askPrice == ReadBytes(bytes, 9) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askPrice.rest, 9) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(bidPrice.rest, 9) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(askVolume.rest, 9) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askOrderCounts == ReadBytes(bidVolume.rest, 5) IN IF ~askOrderCounts.ok THEN Fail ELSE
    LET bidOrderCounts == ReadBytes(askOrderCounts.rest, 5) IN IF ~bidOrderCounts.ok THEN Fail ELSE
    Ok([ askPrice       |-> askPrice.value,
         bidPrice       |-> bidPrice.value,
         askVolume      |-> askVolume.value,
         bidVolume      |-> bidVolume.value,
         askOrderCounts |-> askOrderCounts.value,
         bidOrderCounts |-> bidOrderCounts.value ], bidOrderCounts.rest)

ZeroTenLevels ==
    [ askPrice       |-> [i \in 1 .. 9 |-> 0],
      bidPrice       |-> [i \in 1 .. 9 |-> 0],
      askVolume      |-> [i \in 1 .. 9 |-> 0],
      bidVolume      |-> [i \in 1 .. 9 |-> 0],
      askOrderCounts |-> [i \in 1 .. 5 |-> 0],
      bidOrderCounts |-> [i \in 1 .. 5 |-> 0] ]

(* Ten Levels at zero, then each field in turn at the values it is checked at *)
CheckedTenLevels ==
    { ZeroTenLevels }
        \cup { [ZeroTenLevels EXCEPT !.askPrice = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels EXCEPT !.bidPrice = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels EXCEPT !.askVolume = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels EXCEPT !.bidVolume = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels EXCEPT !.askOrderCounts = one] : one \in Sample(5) }
        \cup { [ZeroTenLevels EXCEPT !.bidOrderCounts = one] : one \in Sample(5) }

(* A run of Ten Levels, written one after another *)
RECURSIVE EncodeTenLevelsList(_)
EncodeTenLevelsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTenLevels(Head(messages)) \o EncodeTenLevelsList(Tail(messages))

(* As many Ten Levels as the field that counts them says *)
RECURSIVE ReadTenLevelsList(_, _)
ReadTenLevelsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTenLevels(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTenLevelsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ten Levels of each kind, for the lists that carry them *)
OneTenLevels == { ZeroTenLevels }

(* The 10 slots a run of Ten Levels is written as, whatever the field beside it says are in use *)
SlotsTenLevels == { [i \in 1 .. 10 |-> one] : one \in OneTenLevels }

(***************************************************************************)
(* Derivatives Quote Ten Levels Message                                    *)
(***************************************************************************)

DerivativesQuoteTenLevelsMessage ==
    [ messageSequenceNumber         : Sample(8),
      boardId                       : Sample(2),
      sessionId                     : Sample(2),
      isinCode                      : Sample(12),
      aDesignatedNumberForAnIssue   : Sample(6),
      processingTimeOfTradingSystem : Sample(12),
      tenLevels                     : SlotsTenLevels,
      askTotalVolume                : Sample(9),
      bidTotalVolume                : Sample(9),
      askPriceValidCounts           : Sample(5),
      bidPriceValidCounts           : Sample(5),
      estimatedTradingPrice         : Sample(9),
      estimatedTradingVolume        : Sample(9),
      endKeyword                    : Sample(1) ]

EncodeDerivativesQuoteTenLevelsMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o EncodeTenLevelsList(message.tenLevels)
        \o message.askTotalVolume
        \o message.bidTotalVolume
        \o message.askPriceValidCounts
        \o message.bidPriceValidCounts
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.endKeyword

DecodeDerivativesQuoteTenLevelsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET tenLevels == ReadTenLevelsList(processingTimeOfTradingSystem.rest, 10) IN IF ~tenLevels.ok THEN Fail ELSE
    LET askTotalVolume == ReadBytes(tenLevels.rest, 9) IN IF ~askTotalVolume.ok THEN Fail ELSE
    LET bidTotalVolume == ReadBytes(askTotalVolume.rest, 9) IN IF ~bidTotalVolume.ok THEN Fail ELSE
    LET askPriceValidCounts == ReadBytes(bidTotalVolume.rest, 5) IN IF ~askPriceValidCounts.ok THEN Fail ELSE
    LET bidPriceValidCounts == ReadBytes(askPriceValidCounts.rest, 5) IN IF ~bidPriceValidCounts.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(bidPriceValidCounts.rest, 9) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
    LET estimatedTradingVolume == ReadBytes(estimatedTradingPrice.rest, 9) IN IF ~estimatedTradingVolume.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(estimatedTradingVolume.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber         |-> messageSequenceNumber.value,
         boardId                       |-> boardId.value,
         sessionId                     |-> sessionId.value,
         isinCode                      |-> isinCode.value,
         aDesignatedNumberForAnIssue   |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem |-> processingTimeOfTradingSystem.value,
         tenLevels                     |-> tenLevels.value,
         askTotalVolume                |-> askTotalVolume.value,
         bidTotalVolume                |-> bidTotalVolume.value,
         askPriceValidCounts           |-> askPriceValidCounts.value,
         bidPriceValidCounts           |-> bidPriceValidCounts.value,
         estimatedTradingPrice         |-> estimatedTradingPrice.value,
         estimatedTradingVolume        |-> estimatedTradingVolume.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesQuoteTenLevelsMessage ==
    [ messageSequenceNumber         |-> [i \in 1 .. 8 |-> 0],
      boardId                       |-> [i \in 1 .. 2 |-> 0],
      sessionId                     |-> [i \in 1 .. 2 |-> 0],
      isinCode                      |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue   |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem |-> [i \in 1 .. 12 |-> 0],
      tenLevels                     |-> [i \in 1 .. 10 |-> ZeroTenLevels],
      askTotalVolume                |-> [i \in 1 .. 9 |-> 0],
      bidTotalVolume                |-> [i \in 1 .. 9 |-> 0],
      askPriceValidCounts           |-> [i \in 1 .. 5 |-> 0],
      bidPriceValidCounts           |-> [i \in 1 .. 5 |-> 0],
      estimatedTradingPrice         |-> [i \in 1 .. 9 |-> 0],
      estimatedTradingVolume        |-> [i \in 1 .. 9 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Quote Ten Levels Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesQuoteTenLevelsMessage ==
    { ZeroDerivativesQuoteTenLevelsMessage }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.tenLevels = one] : one \in SlotsTenLevels }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.askTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.bidTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.askPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.bidPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuoteTenLevelsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Five Levels: 46 bytes                                                   *)
(***************************************************************************)

FiveLevels2 ==
    [ askPrice       : Sample(9),
      bidPrice       : Sample(9),
      askVolume      : Sample(9),
      bidVolume      : Sample(9),
      askOrderCounts : Sample(5),
      bidOrderCounts : Sample(5) ]

EncodeFiveLevels2(message) ==
    message.askPrice
        \o message.bidPrice
        \o message.askVolume
        \o message.bidVolume
        \o message.askOrderCounts
        \o message.bidOrderCounts

DecodeFiveLevels2(bytes) ==
    LET askPrice == ReadBytes(bytes, 9) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askPrice.rest, 9) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(bidPrice.rest, 9) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(askVolume.rest, 9) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askOrderCounts == ReadBytes(bidVolume.rest, 5) IN IF ~askOrderCounts.ok THEN Fail ELSE
    LET bidOrderCounts == ReadBytes(askOrderCounts.rest, 5) IN IF ~bidOrderCounts.ok THEN Fail ELSE
    Ok([ askPrice       |-> askPrice.value,
         bidPrice       |-> bidPrice.value,
         askVolume      |-> askVolume.value,
         bidVolume      |-> bidVolume.value,
         askOrderCounts |-> askOrderCounts.value,
         bidOrderCounts |-> bidOrderCounts.value ], bidOrderCounts.rest)

ZeroFiveLevels2 ==
    [ askPrice       |-> [i \in 1 .. 9 |-> 0],
      bidPrice       |-> [i \in 1 .. 9 |-> 0],
      askVolume      |-> [i \in 1 .. 9 |-> 0],
      bidVolume      |-> [i \in 1 .. 9 |-> 0],
      askOrderCounts |-> [i \in 1 .. 5 |-> 0],
      bidOrderCounts |-> [i \in 1 .. 5 |-> 0] ]

(* Five Levels at zero, then each field in turn at the values it is checked at *)
CheckedFiveLevels2 ==
    { ZeroFiveLevels2 }
        \cup { [ZeroFiveLevels2 EXCEPT !.askPrice = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels2 EXCEPT !.bidPrice = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels2 EXCEPT !.askVolume = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels2 EXCEPT !.bidVolume = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels2 EXCEPT !.askOrderCounts = one] : one \in Sample(5) }
        \cup { [ZeroFiveLevels2 EXCEPT !.bidOrderCounts = one] : one \in Sample(5) }

(* A run of Five Levels, written one after another *)
RECURSIVE EncodeFiveLevels2List(_)
EncodeFiveLevels2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFiveLevels2(Head(messages)) \o EncodeFiveLevels2List(Tail(messages))

(* As many Five Levels as the field that counts them says *)
RECURSIVE ReadFiveLevels2List(_, _)
ReadFiveLevels2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFiveLevels2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFiveLevels2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Five Levels of each kind, for the lists that carry them *)
OneFiveLevels2 == { ZeroFiveLevels2 }

(* The 5 slots a run of Five Levels is written as, whatever the field beside it says are in use *)
SlotsFiveLevels2 == { [i \in 1 .. 5 |-> one] : one \in OneFiveLevels2 }

(***************************************************************************)
(* Derivatives Snapshot Five Levels Message                                *)
(***************************************************************************)

DerivativesSnapshotFiveLevelsMessage ==
    [ boardId                          : Sample(2),
      sessionId                        : Sample(2),
      isinCode                         : Sample(12),
      aDesignatedNumberForAnIssue      : Sample(6),
      upperLimitPrice                  : Sample(9),
      lowerLimitPrice                  : Sample(9),
      tradingPrice                     : Sample(9),
      nearbyMonthContractTradingPrice  : Sample(9),
      distantMonthContractTradingPrice : Sample(9),
      openingPrice                     : Sample(9),
      todaysHigh                       : Sample(9),
      todaysLow                        : Sample(9),
      openInterest                     : Sample(10),
      accumulatedTradingVolume         : Sample(12),
      accumulatedTradingValue          : Sample(22),
      finalAskBidTypeCode              : Sample(1),
      fiveLevels                       : SlotsFiveLevels2,
      askTotalVolume                   : Sample(9),
      bidTotalVolume                   : Sample(9),
      askPriceValidCounts              : Sample(5),
      bidPriceValidCounts              : Sample(5),
      estimatedTradingPrice            : Sample(9),
      estimatedTradingVolume           : Sample(9),
      endKeyword                       : Sample(1) ]

EncodeDerivativesSnapshotFiveLevelsMessage(message) ==
    message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.upperLimitPrice
        \o message.lowerLimitPrice
        \o message.tradingPrice
        \o message.nearbyMonthContractTradingPrice
        \o message.distantMonthContractTradingPrice
        \o message.openingPrice
        \o message.todaysHigh
        \o message.todaysLow
        \o message.openInterest
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.finalAskBidTypeCode
        \o EncodeFiveLevels2List(message.fiveLevels)
        \o message.askTotalVolume
        \o message.bidTotalVolume
        \o message.askPriceValidCounts
        \o message.bidPriceValidCounts
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.endKeyword

DecodeDerivativesSnapshotFiveLevelsMessage(bytes) ==
    LET boardId == ReadBytes(bytes, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET upperLimitPrice == ReadBytes(aDesignatedNumberForAnIssue.rest, 9) IN IF ~upperLimitPrice.ok THEN Fail ELSE
    LET lowerLimitPrice == ReadBytes(upperLimitPrice.rest, 9) IN IF ~lowerLimitPrice.ok THEN Fail ELSE
    LET tradingPrice == ReadBytes(lowerLimitPrice.rest, 9) IN IF ~tradingPrice.ok THEN Fail ELSE
    LET nearbyMonthContractTradingPrice == ReadBytes(tradingPrice.rest, 9) IN IF ~nearbyMonthContractTradingPrice.ok THEN Fail ELSE
    LET distantMonthContractTradingPrice == ReadBytes(nearbyMonthContractTradingPrice.rest, 9) IN IF ~distantMonthContractTradingPrice.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(distantMonthContractTradingPrice.rest, 9) IN IF ~openingPrice.ok THEN Fail ELSE
    LET todaysHigh == ReadBytes(openingPrice.rest, 9) IN IF ~todaysHigh.ok THEN Fail ELSE
    LET todaysLow == ReadBytes(todaysHigh.rest, 9) IN IF ~todaysLow.ok THEN Fail ELSE
    LET openInterest == ReadBytes(todaysLow.rest, 10) IN IF ~openInterest.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(openInterest.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET finalAskBidTypeCode == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~finalAskBidTypeCode.ok THEN Fail ELSE
    LET fiveLevels == ReadFiveLevels2List(finalAskBidTypeCode.rest, 5) IN IF ~fiveLevels.ok THEN Fail ELSE
    LET askTotalVolume == ReadBytes(fiveLevels.rest, 9) IN IF ~askTotalVolume.ok THEN Fail ELSE
    LET bidTotalVolume == ReadBytes(askTotalVolume.rest, 9) IN IF ~bidTotalVolume.ok THEN Fail ELSE
    LET askPriceValidCounts == ReadBytes(bidTotalVolume.rest, 5) IN IF ~askPriceValidCounts.ok THEN Fail ELSE
    LET bidPriceValidCounts == ReadBytes(askPriceValidCounts.rest, 5) IN IF ~bidPriceValidCounts.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(bidPriceValidCounts.rest, 9) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
    LET estimatedTradingVolume == ReadBytes(estimatedTradingPrice.rest, 9) IN IF ~estimatedTradingVolume.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(estimatedTradingVolume.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ boardId                          |-> boardId.value,
         sessionId                        |-> sessionId.value,
         isinCode                         |-> isinCode.value,
         aDesignatedNumberForAnIssue      |-> aDesignatedNumberForAnIssue.value,
         upperLimitPrice                  |-> upperLimitPrice.value,
         lowerLimitPrice                  |-> lowerLimitPrice.value,
         tradingPrice                     |-> tradingPrice.value,
         nearbyMonthContractTradingPrice  |-> nearbyMonthContractTradingPrice.value,
         distantMonthContractTradingPrice |-> distantMonthContractTradingPrice.value,
         openingPrice                     |-> openingPrice.value,
         todaysHigh                       |-> todaysHigh.value,
         todaysLow                        |-> todaysLow.value,
         openInterest                     |-> openInterest.value,
         accumulatedTradingVolume         |-> accumulatedTradingVolume.value,
         accumulatedTradingValue          |-> accumulatedTradingValue.value,
         finalAskBidTypeCode              |-> finalAskBidTypeCode.value,
         fiveLevels                       |-> fiveLevels.value,
         askTotalVolume                   |-> askTotalVolume.value,
         bidTotalVolume                   |-> bidTotalVolume.value,
         askPriceValidCounts              |-> askPriceValidCounts.value,
         bidPriceValidCounts              |-> bidPriceValidCounts.value,
         estimatedTradingPrice            |-> estimatedTradingPrice.value,
         estimatedTradingVolume           |-> estimatedTradingVolume.value,
         endKeyword                       |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesSnapshotFiveLevelsMessage ==
    [ boardId                          |-> [i \in 1 .. 2 |-> 0],
      sessionId                        |-> [i \in 1 .. 2 |-> 0],
      isinCode                         |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue      |-> [i \in 1 .. 6 |-> 0],
      upperLimitPrice                  |-> [i \in 1 .. 9 |-> 0],
      lowerLimitPrice                  |-> [i \in 1 .. 9 |-> 0],
      tradingPrice                     |-> [i \in 1 .. 9 |-> 0],
      nearbyMonthContractTradingPrice  |-> [i \in 1 .. 9 |-> 0],
      distantMonthContractTradingPrice |-> [i \in 1 .. 9 |-> 0],
      openingPrice                     |-> [i \in 1 .. 9 |-> 0],
      todaysHigh                       |-> [i \in 1 .. 9 |-> 0],
      todaysLow                        |-> [i \in 1 .. 9 |-> 0],
      openInterest                     |-> [i \in 1 .. 10 |-> 0],
      accumulatedTradingVolume         |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue          |-> [i \in 1 .. 22 |-> 0],
      finalAskBidTypeCode              |-> [i \in 1 .. 1 |-> 0],
      fiveLevels                       |-> [i \in 1 .. 5 |-> ZeroFiveLevels2],
      askTotalVolume                   |-> [i \in 1 .. 9 |-> 0],
      bidTotalVolume                   |-> [i \in 1 .. 9 |-> 0],
      askPriceValidCounts              |-> [i \in 1 .. 5 |-> 0],
      bidPriceValidCounts              |-> [i \in 1 .. 5 |-> 0],
      estimatedTradingPrice            |-> [i \in 1 .. 9 |-> 0],
      estimatedTradingVolume           |-> [i \in 1 .. 9 |-> 0],
      endKeyword                       |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Snapshot Five Levels Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesSnapshotFiveLevelsMessage ==
    { ZeroDerivativesSnapshotFiveLevelsMessage }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.upperLimitPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.lowerLimitPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.tradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.nearbyMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.distantMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.openingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.todaysHigh = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.todaysLow = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.openInterest = one] : one \in Sample(10) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.finalAskBidTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.fiveLevels = one] : one \in SlotsFiveLevels2 }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.askTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.bidTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.askPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.bidPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotFiveLevelsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Ten Levels: 46 bytes                                                    *)
(***************************************************************************)

TenLevels2 ==
    [ askPrice       : Sample(9),
      bidPrice       : Sample(9),
      askVolume      : Sample(9),
      bidVolume      : Sample(9),
      askOrderCounts : Sample(5),
      bidOrderCounts : Sample(5) ]

EncodeTenLevels2(message) ==
    message.askPrice
        \o message.bidPrice
        \o message.askVolume
        \o message.bidVolume
        \o message.askOrderCounts
        \o message.bidOrderCounts

DecodeTenLevels2(bytes) ==
    LET askPrice == ReadBytes(bytes, 9) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askPrice.rest, 9) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(bidPrice.rest, 9) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(askVolume.rest, 9) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askOrderCounts == ReadBytes(bidVolume.rest, 5) IN IF ~askOrderCounts.ok THEN Fail ELSE
    LET bidOrderCounts == ReadBytes(askOrderCounts.rest, 5) IN IF ~bidOrderCounts.ok THEN Fail ELSE
    Ok([ askPrice       |-> askPrice.value,
         bidPrice       |-> bidPrice.value,
         askVolume      |-> askVolume.value,
         bidVolume      |-> bidVolume.value,
         askOrderCounts |-> askOrderCounts.value,
         bidOrderCounts |-> bidOrderCounts.value ], bidOrderCounts.rest)

ZeroTenLevels2 ==
    [ askPrice       |-> [i \in 1 .. 9 |-> 0],
      bidPrice       |-> [i \in 1 .. 9 |-> 0],
      askVolume      |-> [i \in 1 .. 9 |-> 0],
      bidVolume      |-> [i \in 1 .. 9 |-> 0],
      askOrderCounts |-> [i \in 1 .. 5 |-> 0],
      bidOrderCounts |-> [i \in 1 .. 5 |-> 0] ]

(* Ten Levels at zero, then each field in turn at the values it is checked at *)
CheckedTenLevels2 ==
    { ZeroTenLevels2 }
        \cup { [ZeroTenLevels2 EXCEPT !.askPrice = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels2 EXCEPT !.bidPrice = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels2 EXCEPT !.askVolume = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels2 EXCEPT !.bidVolume = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels2 EXCEPT !.askOrderCounts = one] : one \in Sample(5) }
        \cup { [ZeroTenLevels2 EXCEPT !.bidOrderCounts = one] : one \in Sample(5) }

(* A run of Ten Levels, written one after another *)
RECURSIVE EncodeTenLevels2List(_)
EncodeTenLevels2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTenLevels2(Head(messages)) \o EncodeTenLevels2List(Tail(messages))

(* As many Ten Levels as the field that counts them says *)
RECURSIVE ReadTenLevels2List(_, _)
ReadTenLevels2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTenLevels2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTenLevels2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ten Levels of each kind, for the lists that carry them *)
OneTenLevels2 == { ZeroTenLevels2 }

(* The 10 slots a run of Ten Levels is written as, whatever the field beside it says are in use *)
SlotsTenLevels2 == { [i \in 1 .. 10 |-> one] : one \in OneTenLevels2 }

(***************************************************************************)
(* Derivatives Snapshot Ten Levels Message                                 *)
(***************************************************************************)

DerivativesSnapshotTenLevelsMessage ==
    [ boardId                          : Sample(2),
      sessionId                        : Sample(2),
      isinCode                         : Sample(12),
      aDesignatedNumberForAnIssue      : Sample(6),
      upperLimitPrice                  : Sample(9),
      lowerLimitPrice                  : Sample(9),
      tradingPrice                     : Sample(9),
      nearbyMonthContractTradingPrice  : Sample(9),
      distantMonthContractTradingPrice : Sample(9),
      openingPrice                     : Sample(9),
      todaysHigh                       : Sample(9),
      todaysLow                        : Sample(9),
      openInterest                     : Sample(10),
      accumulatedTradingVolume         : Sample(12),
      accumulatedTradingValue          : Sample(22),
      finalAskBidTypeCode              : Sample(1),
      tenLevels                        : SlotsTenLevels2,
      askTotalVolume                   : Sample(9),
      bidTotalVolume                   : Sample(9),
      askPriceValidCounts              : Sample(5),
      bidPriceValidCounts              : Sample(5),
      estimatedTradingPrice            : Sample(9),
      estimatedTradingVolume           : Sample(9),
      endKeyword                       : Sample(1) ]

EncodeDerivativesSnapshotTenLevelsMessage(message) ==
    message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.upperLimitPrice
        \o message.lowerLimitPrice
        \o message.tradingPrice
        \o message.nearbyMonthContractTradingPrice
        \o message.distantMonthContractTradingPrice
        \o message.openingPrice
        \o message.todaysHigh
        \o message.todaysLow
        \o message.openInterest
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.finalAskBidTypeCode
        \o EncodeTenLevels2List(message.tenLevels)
        \o message.askTotalVolume
        \o message.bidTotalVolume
        \o message.askPriceValidCounts
        \o message.bidPriceValidCounts
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.endKeyword

DecodeDerivativesSnapshotTenLevelsMessage(bytes) ==
    LET boardId == ReadBytes(bytes, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET upperLimitPrice == ReadBytes(aDesignatedNumberForAnIssue.rest, 9) IN IF ~upperLimitPrice.ok THEN Fail ELSE
    LET lowerLimitPrice == ReadBytes(upperLimitPrice.rest, 9) IN IF ~lowerLimitPrice.ok THEN Fail ELSE
    LET tradingPrice == ReadBytes(lowerLimitPrice.rest, 9) IN IF ~tradingPrice.ok THEN Fail ELSE
    LET nearbyMonthContractTradingPrice == ReadBytes(tradingPrice.rest, 9) IN IF ~nearbyMonthContractTradingPrice.ok THEN Fail ELSE
    LET distantMonthContractTradingPrice == ReadBytes(nearbyMonthContractTradingPrice.rest, 9) IN IF ~distantMonthContractTradingPrice.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(distantMonthContractTradingPrice.rest, 9) IN IF ~openingPrice.ok THEN Fail ELSE
    LET todaysHigh == ReadBytes(openingPrice.rest, 9) IN IF ~todaysHigh.ok THEN Fail ELSE
    LET todaysLow == ReadBytes(todaysHigh.rest, 9) IN IF ~todaysLow.ok THEN Fail ELSE
    LET openInterest == ReadBytes(todaysLow.rest, 10) IN IF ~openInterest.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(openInterest.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET finalAskBidTypeCode == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~finalAskBidTypeCode.ok THEN Fail ELSE
    LET tenLevels == ReadTenLevels2List(finalAskBidTypeCode.rest, 10) IN IF ~tenLevels.ok THEN Fail ELSE
    LET askTotalVolume == ReadBytes(tenLevels.rest, 9) IN IF ~askTotalVolume.ok THEN Fail ELSE
    LET bidTotalVolume == ReadBytes(askTotalVolume.rest, 9) IN IF ~bidTotalVolume.ok THEN Fail ELSE
    LET askPriceValidCounts == ReadBytes(bidTotalVolume.rest, 5) IN IF ~askPriceValidCounts.ok THEN Fail ELSE
    LET bidPriceValidCounts == ReadBytes(askPriceValidCounts.rest, 5) IN IF ~bidPriceValidCounts.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(bidPriceValidCounts.rest, 9) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
    LET estimatedTradingVolume == ReadBytes(estimatedTradingPrice.rest, 9) IN IF ~estimatedTradingVolume.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(estimatedTradingVolume.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ boardId                          |-> boardId.value,
         sessionId                        |-> sessionId.value,
         isinCode                         |-> isinCode.value,
         aDesignatedNumberForAnIssue      |-> aDesignatedNumberForAnIssue.value,
         upperLimitPrice                  |-> upperLimitPrice.value,
         lowerLimitPrice                  |-> lowerLimitPrice.value,
         tradingPrice                     |-> tradingPrice.value,
         nearbyMonthContractTradingPrice  |-> nearbyMonthContractTradingPrice.value,
         distantMonthContractTradingPrice |-> distantMonthContractTradingPrice.value,
         openingPrice                     |-> openingPrice.value,
         todaysHigh                       |-> todaysHigh.value,
         todaysLow                        |-> todaysLow.value,
         openInterest                     |-> openInterest.value,
         accumulatedTradingVolume         |-> accumulatedTradingVolume.value,
         accumulatedTradingValue          |-> accumulatedTradingValue.value,
         finalAskBidTypeCode              |-> finalAskBidTypeCode.value,
         tenLevels                        |-> tenLevels.value,
         askTotalVolume                   |-> askTotalVolume.value,
         bidTotalVolume                   |-> bidTotalVolume.value,
         askPriceValidCounts              |-> askPriceValidCounts.value,
         bidPriceValidCounts              |-> bidPriceValidCounts.value,
         estimatedTradingPrice            |-> estimatedTradingPrice.value,
         estimatedTradingVolume           |-> estimatedTradingVolume.value,
         endKeyword                       |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesSnapshotTenLevelsMessage ==
    [ boardId                          |-> [i \in 1 .. 2 |-> 0],
      sessionId                        |-> [i \in 1 .. 2 |-> 0],
      isinCode                         |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue      |-> [i \in 1 .. 6 |-> 0],
      upperLimitPrice                  |-> [i \in 1 .. 9 |-> 0],
      lowerLimitPrice                  |-> [i \in 1 .. 9 |-> 0],
      tradingPrice                     |-> [i \in 1 .. 9 |-> 0],
      nearbyMonthContractTradingPrice  |-> [i \in 1 .. 9 |-> 0],
      distantMonthContractTradingPrice |-> [i \in 1 .. 9 |-> 0],
      openingPrice                     |-> [i \in 1 .. 9 |-> 0],
      todaysHigh                       |-> [i \in 1 .. 9 |-> 0],
      todaysLow                        |-> [i \in 1 .. 9 |-> 0],
      openInterest                     |-> [i \in 1 .. 10 |-> 0],
      accumulatedTradingVolume         |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue          |-> [i \in 1 .. 22 |-> 0],
      finalAskBidTypeCode              |-> [i \in 1 .. 1 |-> 0],
      tenLevels                        |-> [i \in 1 .. 10 |-> ZeroTenLevels2],
      askTotalVolume                   |-> [i \in 1 .. 9 |-> 0],
      bidTotalVolume                   |-> [i \in 1 .. 9 |-> 0],
      askPriceValidCounts              |-> [i \in 1 .. 5 |-> 0],
      bidPriceValidCounts              |-> [i \in 1 .. 5 |-> 0],
      estimatedTradingPrice            |-> [i \in 1 .. 9 |-> 0],
      estimatedTradingVolume           |-> [i \in 1 .. 9 |-> 0],
      endKeyword                       |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Snapshot Ten Levels Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesSnapshotTenLevelsMessage ==
    { ZeroDerivativesSnapshotTenLevelsMessage }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.upperLimitPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.lowerLimitPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.tradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.nearbyMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.distantMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.openingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.todaysHigh = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.todaysLow = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.openInterest = one] : one \in Sample(10) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.finalAskBidTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.tenLevels = one] : one \in SlotsTenLevels2 }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.askTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.bidTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.askPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.bidPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesSnapshotTenLevelsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Order Filled Message: 168 bytes                             *)
(***************************************************************************)

DerivativesOrderFilledMessage ==
    [ messageSequenceNumber            : Sample(8),
      boardId                          : Sample(2),
      sessionId                        : Sample(2),
      isinCode                         : Sample(12),
      aDesignatedNumberForAnIssue      : Sample(6),
      processingTimeOfTradingSystem    : Sample(12),
      tradingPrice                     : Sample(9),
      tradingVolume                    : Sample(9),
      nearbyMonthContractTradingPrice  : Sample(9),
      distantMonthContractTradingPrice : Sample(9),
      openingPrice                     : Sample(9),
      todaysHigh                       : Sample(9),
      todaysLow                        : Sample(9),
      previousPrice                    : Sample(9),
      accumulatedTradingVolume         : Sample(12),
      accumulatedTradingValue          : Sample(22),
      finalAskBidTypeCode              : Sample(1),
      upperLimitOfDynamicPriceRange    : Sample(9),
      lowerLimitOfDynamicPriceRange    : Sample(9),
      endKeyword                       : Sample(1) ]

EncodeDerivativesOrderFilledMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o message.tradingPrice
        \o message.tradingVolume
        \o message.nearbyMonthContractTradingPrice
        \o message.distantMonthContractTradingPrice
        \o message.openingPrice
        \o message.todaysHigh
        \o message.todaysLow
        \o message.previousPrice
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.finalAskBidTypeCode
        \o message.upperLimitOfDynamicPriceRange
        \o message.lowerLimitOfDynamicPriceRange
        \o message.endKeyword

DecodeDerivativesOrderFilledMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET tradingPrice == ReadBytes(processingTimeOfTradingSystem.rest, 9) IN IF ~tradingPrice.ok THEN Fail ELSE
    LET tradingVolume == ReadBytes(tradingPrice.rest, 9) IN IF ~tradingVolume.ok THEN Fail ELSE
    LET nearbyMonthContractTradingPrice == ReadBytes(tradingVolume.rest, 9) IN IF ~nearbyMonthContractTradingPrice.ok THEN Fail ELSE
    LET distantMonthContractTradingPrice == ReadBytes(nearbyMonthContractTradingPrice.rest, 9) IN IF ~distantMonthContractTradingPrice.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(distantMonthContractTradingPrice.rest, 9) IN IF ~openingPrice.ok THEN Fail ELSE
    LET todaysHigh == ReadBytes(openingPrice.rest, 9) IN IF ~todaysHigh.ok THEN Fail ELSE
    LET todaysLow == ReadBytes(todaysHigh.rest, 9) IN IF ~todaysLow.ok THEN Fail ELSE
    LET previousPrice == ReadBytes(todaysLow.rest, 9) IN IF ~previousPrice.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(previousPrice.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET finalAskBidTypeCode == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~finalAskBidTypeCode.ok THEN Fail ELSE
    LET upperLimitOfDynamicPriceRange == ReadBytes(finalAskBidTypeCode.rest, 9) IN IF ~upperLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET lowerLimitOfDynamicPriceRange == ReadBytes(upperLimitOfDynamicPriceRange.rest, 9) IN IF ~lowerLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(lowerLimitOfDynamicPriceRange.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber            |-> messageSequenceNumber.value,
         boardId                          |-> boardId.value,
         sessionId                        |-> sessionId.value,
         isinCode                         |-> isinCode.value,
         aDesignatedNumberForAnIssue      |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem    |-> processingTimeOfTradingSystem.value,
         tradingPrice                     |-> tradingPrice.value,
         tradingVolume                    |-> tradingVolume.value,
         nearbyMonthContractTradingPrice  |-> nearbyMonthContractTradingPrice.value,
         distantMonthContractTradingPrice |-> distantMonthContractTradingPrice.value,
         openingPrice                     |-> openingPrice.value,
         todaysHigh                       |-> todaysHigh.value,
         todaysLow                        |-> todaysLow.value,
         previousPrice                    |-> previousPrice.value,
         accumulatedTradingVolume         |-> accumulatedTradingVolume.value,
         accumulatedTradingValue          |-> accumulatedTradingValue.value,
         finalAskBidTypeCode              |-> finalAskBidTypeCode.value,
         upperLimitOfDynamicPriceRange    |-> upperLimitOfDynamicPriceRange.value,
         lowerLimitOfDynamicPriceRange    |-> lowerLimitOfDynamicPriceRange.value,
         endKeyword                       |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesOrderFilledMessage ==
    [ messageSequenceNumber            |-> [i \in 1 .. 8 |-> 0],
      boardId                          |-> [i \in 1 .. 2 |-> 0],
      sessionId                        |-> [i \in 1 .. 2 |-> 0],
      isinCode                         |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue      |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem    |-> [i \in 1 .. 12 |-> 0],
      tradingPrice                     |-> [i \in 1 .. 9 |-> 0],
      tradingVolume                    |-> [i \in 1 .. 9 |-> 0],
      nearbyMonthContractTradingPrice  |-> [i \in 1 .. 9 |-> 0],
      distantMonthContractTradingPrice |-> [i \in 1 .. 9 |-> 0],
      openingPrice                     |-> [i \in 1 .. 9 |-> 0],
      todaysHigh                       |-> [i \in 1 .. 9 |-> 0],
      todaysLow                        |-> [i \in 1 .. 9 |-> 0],
      previousPrice                    |-> [i \in 1 .. 9 |-> 0],
      accumulatedTradingVolume         |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue          |-> [i \in 1 .. 22 |-> 0],
      finalAskBidTypeCode              |-> [i \in 1 .. 1 |-> 0],
      upperLimitOfDynamicPriceRange    |-> [i \in 1 .. 9 |-> 0],
      lowerLimitOfDynamicPriceRange    |-> [i \in 1 .. 9 |-> 0],
      endKeyword                       |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Order Filled Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesOrderFilledMessage ==
    { ZeroDerivativesOrderFilledMessage }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.tradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.tradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.nearbyMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.distantMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.openingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.todaysHigh = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.todaysLow = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.previousPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.finalAskBidTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.upperLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.lowerLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Five Levels: 46 bytes                                                   *)
(***************************************************************************)

FiveLevels3 ==
    [ askPrice       : Sample(9),
      bidPrice       : Sample(9),
      askVolume      : Sample(9),
      bidVolume      : Sample(9),
      askOrderCounts : Sample(5),
      bidOrderCounts : Sample(5) ]

EncodeFiveLevels3(message) ==
    message.askPrice
        \o message.bidPrice
        \o message.askVolume
        \o message.bidVolume
        \o message.askOrderCounts
        \o message.bidOrderCounts

DecodeFiveLevels3(bytes) ==
    LET askPrice == ReadBytes(bytes, 9) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askPrice.rest, 9) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(bidPrice.rest, 9) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(askVolume.rest, 9) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askOrderCounts == ReadBytes(bidVolume.rest, 5) IN IF ~askOrderCounts.ok THEN Fail ELSE
    LET bidOrderCounts == ReadBytes(askOrderCounts.rest, 5) IN IF ~bidOrderCounts.ok THEN Fail ELSE
    Ok([ askPrice       |-> askPrice.value,
         bidPrice       |-> bidPrice.value,
         askVolume      |-> askVolume.value,
         bidVolume      |-> bidVolume.value,
         askOrderCounts |-> askOrderCounts.value,
         bidOrderCounts |-> bidOrderCounts.value ], bidOrderCounts.rest)

ZeroFiveLevels3 ==
    [ askPrice       |-> [i \in 1 .. 9 |-> 0],
      bidPrice       |-> [i \in 1 .. 9 |-> 0],
      askVolume      |-> [i \in 1 .. 9 |-> 0],
      bidVolume      |-> [i \in 1 .. 9 |-> 0],
      askOrderCounts |-> [i \in 1 .. 5 |-> 0],
      bidOrderCounts |-> [i \in 1 .. 5 |-> 0] ]

(* Five Levels at zero, then each field in turn at the values it is checked at *)
CheckedFiveLevels3 ==
    { ZeroFiveLevels3 }
        \cup { [ZeroFiveLevels3 EXCEPT !.askPrice = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels3 EXCEPT !.bidPrice = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels3 EXCEPT !.askVolume = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels3 EXCEPT !.bidVolume = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels3 EXCEPT !.askOrderCounts = one] : one \in Sample(5) }
        \cup { [ZeroFiveLevels3 EXCEPT !.bidOrderCounts = one] : one \in Sample(5) }

(* A run of Five Levels, written one after another *)
RECURSIVE EncodeFiveLevels3List(_)
EncodeFiveLevels3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFiveLevels3(Head(messages)) \o EncodeFiveLevels3List(Tail(messages))

(* As many Five Levels as the field that counts them says *)
RECURSIVE ReadFiveLevels3List(_, _)
ReadFiveLevels3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFiveLevels3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFiveLevels3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Five Levels of each kind, for the lists that carry them *)
OneFiveLevels3 == { ZeroFiveLevels3 }

(* The 5 slots a run of Five Levels is written as, whatever the field beside it says are in use *)
SlotsFiveLevels3 == { [i \in 1 .. 5 |-> one] : one \in OneFiveLevels3 }

(***************************************************************************)
(* Derivatives Order Filled Plus Quote Five Levels Message                 *)
(***************************************************************************)

DerivativesOrderFilledPlusQuoteFiveLevelsMessage ==
    [ messageSequenceNumber            : Sample(8),
      boardId                          : Sample(2),
      sessionId                        : Sample(2),
      isinCode                         : Sample(12),
      aDesignatedNumberForAnIssue      : Sample(6),
      processingTimeOfTradingSystem    : Sample(12),
      tradingPrice                     : Sample(9),
      tradingVolume                    : Sample(9),
      nearbyMonthContractTradingPrice  : Sample(9),
      distantMonthContractTradingPrice : Sample(9),
      openingPrice                     : Sample(9),
      todaysHigh                       : Sample(9),
      todaysLow                        : Sample(9),
      previousPrice                    : Sample(9),
      accumulatedTradingVolume         : Sample(12),
      accumulatedTradingValue          : Sample(22),
      finalAskBidTypeCode              : Sample(1),
      upperLimitOfDynamicPriceRange    : Sample(9),
      lowerLimitOfDynamicPriceRange    : Sample(9),
      fiveLevels                       : SlotsFiveLevels3,
      askTotalVolume                   : Sample(9),
      bidTotalVolume                   : Sample(9),
      askPriceValidCounts              : Sample(5),
      bidPriceValidCounts              : Sample(5),
      endKeyword                       : Sample(1) ]

EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o message.tradingPrice
        \o message.tradingVolume
        \o message.nearbyMonthContractTradingPrice
        \o message.distantMonthContractTradingPrice
        \o message.openingPrice
        \o message.todaysHigh
        \o message.todaysLow
        \o message.previousPrice
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.finalAskBidTypeCode
        \o message.upperLimitOfDynamicPriceRange
        \o message.lowerLimitOfDynamicPriceRange
        \o EncodeFiveLevels3List(message.fiveLevels)
        \o message.askTotalVolume
        \o message.bidTotalVolume
        \o message.askPriceValidCounts
        \o message.bidPriceValidCounts
        \o message.endKeyword

DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET tradingPrice == ReadBytes(processingTimeOfTradingSystem.rest, 9) IN IF ~tradingPrice.ok THEN Fail ELSE
    LET tradingVolume == ReadBytes(tradingPrice.rest, 9) IN IF ~tradingVolume.ok THEN Fail ELSE
    LET nearbyMonthContractTradingPrice == ReadBytes(tradingVolume.rest, 9) IN IF ~nearbyMonthContractTradingPrice.ok THEN Fail ELSE
    LET distantMonthContractTradingPrice == ReadBytes(nearbyMonthContractTradingPrice.rest, 9) IN IF ~distantMonthContractTradingPrice.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(distantMonthContractTradingPrice.rest, 9) IN IF ~openingPrice.ok THEN Fail ELSE
    LET todaysHigh == ReadBytes(openingPrice.rest, 9) IN IF ~todaysHigh.ok THEN Fail ELSE
    LET todaysLow == ReadBytes(todaysHigh.rest, 9) IN IF ~todaysLow.ok THEN Fail ELSE
    LET previousPrice == ReadBytes(todaysLow.rest, 9) IN IF ~previousPrice.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(previousPrice.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET finalAskBidTypeCode == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~finalAskBidTypeCode.ok THEN Fail ELSE
    LET upperLimitOfDynamicPriceRange == ReadBytes(finalAskBidTypeCode.rest, 9) IN IF ~upperLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET lowerLimitOfDynamicPriceRange == ReadBytes(upperLimitOfDynamicPriceRange.rest, 9) IN IF ~lowerLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET fiveLevels == ReadFiveLevels3List(lowerLimitOfDynamicPriceRange.rest, 5) IN IF ~fiveLevels.ok THEN Fail ELSE
    LET askTotalVolume == ReadBytes(fiveLevels.rest, 9) IN IF ~askTotalVolume.ok THEN Fail ELSE
    LET bidTotalVolume == ReadBytes(askTotalVolume.rest, 9) IN IF ~bidTotalVolume.ok THEN Fail ELSE
    LET askPriceValidCounts == ReadBytes(bidTotalVolume.rest, 5) IN IF ~askPriceValidCounts.ok THEN Fail ELSE
    LET bidPriceValidCounts == ReadBytes(askPriceValidCounts.rest, 5) IN IF ~bidPriceValidCounts.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(bidPriceValidCounts.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber            |-> messageSequenceNumber.value,
         boardId                          |-> boardId.value,
         sessionId                        |-> sessionId.value,
         isinCode                         |-> isinCode.value,
         aDesignatedNumberForAnIssue      |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem    |-> processingTimeOfTradingSystem.value,
         tradingPrice                     |-> tradingPrice.value,
         tradingVolume                    |-> tradingVolume.value,
         nearbyMonthContractTradingPrice  |-> nearbyMonthContractTradingPrice.value,
         distantMonthContractTradingPrice |-> distantMonthContractTradingPrice.value,
         openingPrice                     |-> openingPrice.value,
         todaysHigh                       |-> todaysHigh.value,
         todaysLow                        |-> todaysLow.value,
         previousPrice                    |-> previousPrice.value,
         accumulatedTradingVolume         |-> accumulatedTradingVolume.value,
         accumulatedTradingValue          |-> accumulatedTradingValue.value,
         finalAskBidTypeCode              |-> finalAskBidTypeCode.value,
         upperLimitOfDynamicPriceRange    |-> upperLimitOfDynamicPriceRange.value,
         lowerLimitOfDynamicPriceRange    |-> lowerLimitOfDynamicPriceRange.value,
         fiveLevels                       |-> fiveLevels.value,
         askTotalVolume                   |-> askTotalVolume.value,
         bidTotalVolume                   |-> bidTotalVolume.value,
         askPriceValidCounts              |-> askPriceValidCounts.value,
         bidPriceValidCounts              |-> bidPriceValidCounts.value,
         endKeyword                       |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage ==
    [ messageSequenceNumber            |-> [i \in 1 .. 8 |-> 0],
      boardId                          |-> [i \in 1 .. 2 |-> 0],
      sessionId                        |-> [i \in 1 .. 2 |-> 0],
      isinCode                         |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue      |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem    |-> [i \in 1 .. 12 |-> 0],
      tradingPrice                     |-> [i \in 1 .. 9 |-> 0],
      tradingVolume                    |-> [i \in 1 .. 9 |-> 0],
      nearbyMonthContractTradingPrice  |-> [i \in 1 .. 9 |-> 0],
      distantMonthContractTradingPrice |-> [i \in 1 .. 9 |-> 0],
      openingPrice                     |-> [i \in 1 .. 9 |-> 0],
      todaysHigh                       |-> [i \in 1 .. 9 |-> 0],
      todaysLow                        |-> [i \in 1 .. 9 |-> 0],
      previousPrice                    |-> [i \in 1 .. 9 |-> 0],
      accumulatedTradingVolume         |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue          |-> [i \in 1 .. 22 |-> 0],
      finalAskBidTypeCode              |-> [i \in 1 .. 1 |-> 0],
      upperLimitOfDynamicPriceRange    |-> [i \in 1 .. 9 |-> 0],
      lowerLimitOfDynamicPriceRange    |-> [i \in 1 .. 9 |-> 0],
      fiveLevels                       |-> [i \in 1 .. 5 |-> ZeroFiveLevels3],
      askTotalVolume                   |-> [i \in 1 .. 9 |-> 0],
      bidTotalVolume                   |-> [i \in 1 .. 9 |-> 0],
      askPriceValidCounts              |-> [i \in 1 .. 5 |-> 0],
      bidPriceValidCounts              |-> [i \in 1 .. 5 |-> 0],
      endKeyword                       |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Order Filled Plus Quote Five Levels Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage ==
    { ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.tradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.tradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.nearbyMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.distantMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.openingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.todaysHigh = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.todaysLow = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.previousPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.finalAskBidTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.upperLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.lowerLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.fiveLevels = one] : one \in SlotsFiveLevels3 }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.askTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.bidTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.askPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.bidPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Ten Levels: 46 bytes                                                    *)
(***************************************************************************)

TenLevels3 ==
    [ askPrice       : Sample(9),
      bidPrice       : Sample(9),
      askVolume      : Sample(9),
      bidVolume      : Sample(9),
      askOrderCounts : Sample(5),
      bidOrderCounts : Sample(5) ]

EncodeTenLevels3(message) ==
    message.askPrice
        \o message.bidPrice
        \o message.askVolume
        \o message.bidVolume
        \o message.askOrderCounts
        \o message.bidOrderCounts

DecodeTenLevels3(bytes) ==
    LET askPrice == ReadBytes(bytes, 9) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askPrice.rest, 9) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(bidPrice.rest, 9) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(askVolume.rest, 9) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askOrderCounts == ReadBytes(bidVolume.rest, 5) IN IF ~askOrderCounts.ok THEN Fail ELSE
    LET bidOrderCounts == ReadBytes(askOrderCounts.rest, 5) IN IF ~bidOrderCounts.ok THEN Fail ELSE
    Ok([ askPrice       |-> askPrice.value,
         bidPrice       |-> bidPrice.value,
         askVolume      |-> askVolume.value,
         bidVolume      |-> bidVolume.value,
         askOrderCounts |-> askOrderCounts.value,
         bidOrderCounts |-> bidOrderCounts.value ], bidOrderCounts.rest)

ZeroTenLevels3 ==
    [ askPrice       |-> [i \in 1 .. 9 |-> 0],
      bidPrice       |-> [i \in 1 .. 9 |-> 0],
      askVolume      |-> [i \in 1 .. 9 |-> 0],
      bidVolume      |-> [i \in 1 .. 9 |-> 0],
      askOrderCounts |-> [i \in 1 .. 5 |-> 0],
      bidOrderCounts |-> [i \in 1 .. 5 |-> 0] ]

(* Ten Levels at zero, then each field in turn at the values it is checked at *)
CheckedTenLevels3 ==
    { ZeroTenLevels3 }
        \cup { [ZeroTenLevels3 EXCEPT !.askPrice = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels3 EXCEPT !.bidPrice = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels3 EXCEPT !.askVolume = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels3 EXCEPT !.bidVolume = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels3 EXCEPT !.askOrderCounts = one] : one \in Sample(5) }
        \cup { [ZeroTenLevels3 EXCEPT !.bidOrderCounts = one] : one \in Sample(5) }

(* A run of Ten Levels, written one after another *)
RECURSIVE EncodeTenLevels3List(_)
EncodeTenLevels3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTenLevels3(Head(messages)) \o EncodeTenLevels3List(Tail(messages))

(* As many Ten Levels as the field that counts them says *)
RECURSIVE ReadTenLevels3List(_, _)
ReadTenLevels3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTenLevels3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTenLevels3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ten Levels of each kind, for the lists that carry them *)
OneTenLevels3 == { ZeroTenLevels3 }

(* The 10 slots a run of Ten Levels is written as, whatever the field beside it says are in use *)
SlotsTenLevels3 == { [i \in 1 .. 10 |-> one] : one \in OneTenLevels3 }

(***************************************************************************)
(* Derivatives Order Filled Plus Quote Ten Levels Message                  *)
(***************************************************************************)

DerivativesOrderFilledPlusQuoteTenLevelsMessage ==
    [ messageSequenceNumber            : Sample(8),
      boardId                          : Sample(2),
      sessionId                        : Sample(2),
      isinCode                         : Sample(12),
      aDesignatedNumberForAnIssue      : Sample(6),
      processingTimeOfTradingSystem    : Sample(12),
      tradingPrice                     : Sample(9),
      tradingVolume                    : Sample(9),
      nearbyMonthContractTradingPrice  : Sample(9),
      distantMonthContractTradingPrice : Sample(9),
      openingPrice                     : Sample(9),
      todaysHigh                       : Sample(9),
      todaysLow                        : Sample(9),
      previousPrice                    : Sample(9),
      accumulatedTradingVolume         : Sample(12),
      accumulatedTradingValue          : Sample(22),
      finalAskBidTypeCode              : Sample(1),
      upperLimitOfDynamicPriceRange    : Sample(9),
      lowerLimitOfDynamicPriceRange    : Sample(9),
      tenLevels                        : SlotsTenLevels3,
      askTotalVolume                   : Sample(9),
      bidTotalVolume                   : Sample(9),
      askPriceValidCounts              : Sample(5),
      bidPriceValidCounts              : Sample(5),
      endKeyword                       : Sample(1) ]

EncodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o message.tradingPrice
        \o message.tradingVolume
        \o message.nearbyMonthContractTradingPrice
        \o message.distantMonthContractTradingPrice
        \o message.openingPrice
        \o message.todaysHigh
        \o message.todaysLow
        \o message.previousPrice
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.finalAskBidTypeCode
        \o message.upperLimitOfDynamicPriceRange
        \o message.lowerLimitOfDynamicPriceRange
        \o EncodeTenLevels3List(message.tenLevels)
        \o message.askTotalVolume
        \o message.bidTotalVolume
        \o message.askPriceValidCounts
        \o message.bidPriceValidCounts
        \o message.endKeyword

DecodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET tradingPrice == ReadBytes(processingTimeOfTradingSystem.rest, 9) IN IF ~tradingPrice.ok THEN Fail ELSE
    LET tradingVolume == ReadBytes(tradingPrice.rest, 9) IN IF ~tradingVolume.ok THEN Fail ELSE
    LET nearbyMonthContractTradingPrice == ReadBytes(tradingVolume.rest, 9) IN IF ~nearbyMonthContractTradingPrice.ok THEN Fail ELSE
    LET distantMonthContractTradingPrice == ReadBytes(nearbyMonthContractTradingPrice.rest, 9) IN IF ~distantMonthContractTradingPrice.ok THEN Fail ELSE
    LET openingPrice == ReadBytes(distantMonthContractTradingPrice.rest, 9) IN IF ~openingPrice.ok THEN Fail ELSE
    LET todaysHigh == ReadBytes(openingPrice.rest, 9) IN IF ~todaysHigh.ok THEN Fail ELSE
    LET todaysLow == ReadBytes(todaysHigh.rest, 9) IN IF ~todaysLow.ok THEN Fail ELSE
    LET previousPrice == ReadBytes(todaysLow.rest, 9) IN IF ~previousPrice.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(previousPrice.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET finalAskBidTypeCode == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~finalAskBidTypeCode.ok THEN Fail ELSE
    LET upperLimitOfDynamicPriceRange == ReadBytes(finalAskBidTypeCode.rest, 9) IN IF ~upperLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET lowerLimitOfDynamicPriceRange == ReadBytes(upperLimitOfDynamicPriceRange.rest, 9) IN IF ~lowerLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET tenLevels == ReadTenLevels3List(lowerLimitOfDynamicPriceRange.rest, 10) IN IF ~tenLevels.ok THEN Fail ELSE
    LET askTotalVolume == ReadBytes(tenLevels.rest, 9) IN IF ~askTotalVolume.ok THEN Fail ELSE
    LET bidTotalVolume == ReadBytes(askTotalVolume.rest, 9) IN IF ~bidTotalVolume.ok THEN Fail ELSE
    LET askPriceValidCounts == ReadBytes(bidTotalVolume.rest, 5) IN IF ~askPriceValidCounts.ok THEN Fail ELSE
    LET bidPriceValidCounts == ReadBytes(askPriceValidCounts.rest, 5) IN IF ~bidPriceValidCounts.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(bidPriceValidCounts.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber            |-> messageSequenceNumber.value,
         boardId                          |-> boardId.value,
         sessionId                        |-> sessionId.value,
         isinCode                         |-> isinCode.value,
         aDesignatedNumberForAnIssue      |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem    |-> processingTimeOfTradingSystem.value,
         tradingPrice                     |-> tradingPrice.value,
         tradingVolume                    |-> tradingVolume.value,
         nearbyMonthContractTradingPrice  |-> nearbyMonthContractTradingPrice.value,
         distantMonthContractTradingPrice |-> distantMonthContractTradingPrice.value,
         openingPrice                     |-> openingPrice.value,
         todaysHigh                       |-> todaysHigh.value,
         todaysLow                        |-> todaysLow.value,
         previousPrice                    |-> previousPrice.value,
         accumulatedTradingVolume         |-> accumulatedTradingVolume.value,
         accumulatedTradingValue          |-> accumulatedTradingValue.value,
         finalAskBidTypeCode              |-> finalAskBidTypeCode.value,
         upperLimitOfDynamicPriceRange    |-> upperLimitOfDynamicPriceRange.value,
         lowerLimitOfDynamicPriceRange    |-> lowerLimitOfDynamicPriceRange.value,
         tenLevels                        |-> tenLevels.value,
         askTotalVolume                   |-> askTotalVolume.value,
         bidTotalVolume                   |-> bidTotalVolume.value,
         askPriceValidCounts              |-> askPriceValidCounts.value,
         bidPriceValidCounts              |-> bidPriceValidCounts.value,
         endKeyword                       |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage ==
    [ messageSequenceNumber            |-> [i \in 1 .. 8 |-> 0],
      boardId                          |-> [i \in 1 .. 2 |-> 0],
      sessionId                        |-> [i \in 1 .. 2 |-> 0],
      isinCode                         |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue      |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem    |-> [i \in 1 .. 12 |-> 0],
      tradingPrice                     |-> [i \in 1 .. 9 |-> 0],
      tradingVolume                    |-> [i \in 1 .. 9 |-> 0],
      nearbyMonthContractTradingPrice  |-> [i \in 1 .. 9 |-> 0],
      distantMonthContractTradingPrice |-> [i \in 1 .. 9 |-> 0],
      openingPrice                     |-> [i \in 1 .. 9 |-> 0],
      todaysHigh                       |-> [i \in 1 .. 9 |-> 0],
      todaysLow                        |-> [i \in 1 .. 9 |-> 0],
      previousPrice                    |-> [i \in 1 .. 9 |-> 0],
      accumulatedTradingVolume         |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue          |-> [i \in 1 .. 22 |-> 0],
      finalAskBidTypeCode              |-> [i \in 1 .. 1 |-> 0],
      upperLimitOfDynamicPriceRange    |-> [i \in 1 .. 9 |-> 0],
      lowerLimitOfDynamicPriceRange    |-> [i \in 1 .. 9 |-> 0],
      tenLevels                        |-> [i \in 1 .. 10 |-> ZeroTenLevels3],
      askTotalVolume                   |-> [i \in 1 .. 9 |-> 0],
      bidTotalVolume                   |-> [i \in 1 .. 9 |-> 0],
      askPriceValidCounts              |-> [i \in 1 .. 5 |-> 0],
      bidPriceValidCounts              |-> [i \in 1 .. 5 |-> 0],
      endKeyword                       |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Order Filled Plus Quote Ten Levels Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesOrderFilledPlusQuoteTenLevelsMessage ==
    { ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.tradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.tradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.nearbyMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.distantMonthContractTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.openingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.todaysHigh = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.todaysLow = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.previousPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.finalAskBidTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.upperLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.lowerLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.tenLevels = one] : one \in SlotsTenLevels3 }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.askTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.bidTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.askPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.bidPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Five Levels: 46 bytes                                                   *)
(***************************************************************************)

FiveLevels4 ==
    [ askPrice       : Sample(9),
      bidPrice       : Sample(9),
      askVolume      : Sample(9),
      bidVolume      : Sample(9),
      askOrderCounts : Sample(5),
      bidOrderCounts : Sample(5) ]

EncodeFiveLevels4(message) ==
    message.askPrice
        \o message.bidPrice
        \o message.askVolume
        \o message.bidVolume
        \o message.askOrderCounts
        \o message.bidOrderCounts

DecodeFiveLevels4(bytes) ==
    LET askPrice == ReadBytes(bytes, 9) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askPrice.rest, 9) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(bidPrice.rest, 9) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(askVolume.rest, 9) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askOrderCounts == ReadBytes(bidVolume.rest, 5) IN IF ~askOrderCounts.ok THEN Fail ELSE
    LET bidOrderCounts == ReadBytes(askOrderCounts.rest, 5) IN IF ~bidOrderCounts.ok THEN Fail ELSE
    Ok([ askPrice       |-> askPrice.value,
         bidPrice       |-> bidPrice.value,
         askVolume      |-> askVolume.value,
         bidVolume      |-> bidVolume.value,
         askOrderCounts |-> askOrderCounts.value,
         bidOrderCounts |-> bidOrderCounts.value ], bidOrderCounts.rest)

ZeroFiveLevels4 ==
    [ askPrice       |-> [i \in 1 .. 9 |-> 0],
      bidPrice       |-> [i \in 1 .. 9 |-> 0],
      askVolume      |-> [i \in 1 .. 9 |-> 0],
      bidVolume      |-> [i \in 1 .. 9 |-> 0],
      askOrderCounts |-> [i \in 1 .. 5 |-> 0],
      bidOrderCounts |-> [i \in 1 .. 5 |-> 0] ]

(* Five Levels at zero, then each field in turn at the values it is checked at *)
CheckedFiveLevels4 ==
    { ZeroFiveLevels4 }
        \cup { [ZeroFiveLevels4 EXCEPT !.askPrice = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels4 EXCEPT !.bidPrice = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels4 EXCEPT !.askVolume = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels4 EXCEPT !.bidVolume = one] : one \in Sample(9) }
        \cup { [ZeroFiveLevels4 EXCEPT !.askOrderCounts = one] : one \in Sample(5) }
        \cup { [ZeroFiveLevels4 EXCEPT !.bidOrderCounts = one] : one \in Sample(5) }

(* A run of Five Levels, written one after another *)
RECURSIVE EncodeFiveLevels4List(_)
EncodeFiveLevels4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFiveLevels4(Head(messages)) \o EncodeFiveLevels4List(Tail(messages))

(* As many Five Levels as the field that counts them says *)
RECURSIVE ReadFiveLevels4List(_, _)
ReadFiveLevels4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFiveLevels4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFiveLevels4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Five Levels of each kind, for the lists that carry them *)
OneFiveLevels4 == { ZeroFiveLevels4 }

(* The 5 slots a run of Five Levels is written as, whatever the field beside it says are in use *)
SlotsFiveLevels4 == { [i \in 1 .. 5 |-> one] : one \in OneFiveLevels4 }

(***************************************************************************)
(* Derivatives Market Operation Ts Plus Quote Five Levels Message          *)
(***************************************************************************)

DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ==
    [ messageSequenceNumber         : Sample(8),
      boardId                       : Sample(2),
      sessionId                     : Sample(2),
      isinCode                      : Sample(12),
      aDesignatedNumberForAnIssue   : Sample(6),
      processingTimeOfTradingSystem : Sample(12),
      boardEventId                  : Sample(3),
      startTimeOfABoardEvent        : Sample(9),
      boardEventGroupCode           : Sample(5),
      upperLimitOfDynamicPriceRange : Sample(9),
      lowerLimitOfDynamicPriceRange : Sample(9),
      fiveLevels                    : SlotsFiveLevels4,
      askTotalVolume                : Sample(9),
      bidTotalVolume                : Sample(9),
      askPriceValidCounts           : Sample(5),
      bidPriceValidCounts           : Sample(5),
      estimatedTradingPrice         : Sample(9),
      estimatedTradingVolume        : Sample(9),
      endKeyword                    : Sample(1) ]

EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o message.boardEventId
        \o message.startTimeOfABoardEvent
        \o message.boardEventGroupCode
        \o message.upperLimitOfDynamicPriceRange
        \o message.lowerLimitOfDynamicPriceRange
        \o EncodeFiveLevels4List(message.fiveLevels)
        \o message.askTotalVolume
        \o message.bidTotalVolume
        \o message.askPriceValidCounts
        \o message.bidPriceValidCounts
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.endKeyword

DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET boardEventId == ReadBytes(processingTimeOfTradingSystem.rest, 3) IN IF ~boardEventId.ok THEN Fail ELSE
    LET startTimeOfABoardEvent == ReadBytes(boardEventId.rest, 9) IN IF ~startTimeOfABoardEvent.ok THEN Fail ELSE
    LET boardEventGroupCode == ReadBytes(startTimeOfABoardEvent.rest, 5) IN IF ~boardEventGroupCode.ok THEN Fail ELSE
    LET upperLimitOfDynamicPriceRange == ReadBytes(boardEventGroupCode.rest, 9) IN IF ~upperLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET lowerLimitOfDynamicPriceRange == ReadBytes(upperLimitOfDynamicPriceRange.rest, 9) IN IF ~lowerLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET fiveLevels == ReadFiveLevels4List(lowerLimitOfDynamicPriceRange.rest, 5) IN IF ~fiveLevels.ok THEN Fail ELSE
    LET askTotalVolume == ReadBytes(fiveLevels.rest, 9) IN IF ~askTotalVolume.ok THEN Fail ELSE
    LET bidTotalVolume == ReadBytes(askTotalVolume.rest, 9) IN IF ~bidTotalVolume.ok THEN Fail ELSE
    LET askPriceValidCounts == ReadBytes(bidTotalVolume.rest, 5) IN IF ~askPriceValidCounts.ok THEN Fail ELSE
    LET bidPriceValidCounts == ReadBytes(askPriceValidCounts.rest, 5) IN IF ~bidPriceValidCounts.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(bidPriceValidCounts.rest, 9) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
    LET estimatedTradingVolume == ReadBytes(estimatedTradingPrice.rest, 9) IN IF ~estimatedTradingVolume.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(estimatedTradingVolume.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber         |-> messageSequenceNumber.value,
         boardId                       |-> boardId.value,
         sessionId                     |-> sessionId.value,
         isinCode                      |-> isinCode.value,
         aDesignatedNumberForAnIssue   |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem |-> processingTimeOfTradingSystem.value,
         boardEventId                  |-> boardEventId.value,
         startTimeOfABoardEvent        |-> startTimeOfABoardEvent.value,
         boardEventGroupCode           |-> boardEventGroupCode.value,
         upperLimitOfDynamicPriceRange |-> upperLimitOfDynamicPriceRange.value,
         lowerLimitOfDynamicPriceRange |-> lowerLimitOfDynamicPriceRange.value,
         fiveLevels                    |-> fiveLevels.value,
         askTotalVolume                |-> askTotalVolume.value,
         bidTotalVolume                |-> bidTotalVolume.value,
         askPriceValidCounts           |-> askPriceValidCounts.value,
         bidPriceValidCounts           |-> bidPriceValidCounts.value,
         estimatedTradingPrice         |-> estimatedTradingPrice.value,
         estimatedTradingVolume        |-> estimatedTradingVolume.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ==
    [ messageSequenceNumber         |-> [i \in 1 .. 8 |-> 0],
      boardId                       |-> [i \in 1 .. 2 |-> 0],
      sessionId                     |-> [i \in 1 .. 2 |-> 0],
      isinCode                      |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue   |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem |-> [i \in 1 .. 12 |-> 0],
      boardEventId                  |-> [i \in 1 .. 3 |-> 0],
      startTimeOfABoardEvent        |-> [i \in 1 .. 9 |-> 0],
      boardEventGroupCode           |-> [i \in 1 .. 5 |-> 0],
      upperLimitOfDynamicPriceRange |-> [i \in 1 .. 9 |-> 0],
      lowerLimitOfDynamicPriceRange |-> [i \in 1 .. 9 |-> 0],
      fiveLevels                    |-> [i \in 1 .. 5 |-> ZeroFiveLevels4],
      askTotalVolume                |-> [i \in 1 .. 9 |-> 0],
      bidTotalVolume                |-> [i \in 1 .. 9 |-> 0],
      askPriceValidCounts           |-> [i \in 1 .. 5 |-> 0],
      bidPriceValidCounts           |-> [i \in 1 .. 5 |-> 0],
      estimatedTradingPrice         |-> [i \in 1 .. 9 |-> 0],
      estimatedTradingVolume        |-> [i \in 1 .. 9 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Market Operation Ts Plus Quote Five Levels Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ==
    { ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.boardEventId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.startTimeOfABoardEvent = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.boardEventGroupCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.upperLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.lowerLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.fiveLevels = one] : one \in SlotsFiveLevels4 }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.askTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.bidTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.askPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.bidPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Ten Levels: 46 bytes                                                    *)
(***************************************************************************)

TenLevels4 ==
    [ askPrice       : Sample(9),
      bidPrice       : Sample(9),
      askVolume      : Sample(9),
      bidVolume      : Sample(9),
      askOrderCounts : Sample(5),
      bidOrderCounts : Sample(5) ]

EncodeTenLevels4(message) ==
    message.askPrice
        \o message.bidPrice
        \o message.askVolume
        \o message.bidVolume
        \o message.askOrderCounts
        \o message.bidOrderCounts

DecodeTenLevels4(bytes) ==
    LET askPrice == ReadBytes(bytes, 9) IN IF ~askPrice.ok THEN Fail ELSE
    LET bidPrice == ReadBytes(askPrice.rest, 9) IN IF ~bidPrice.ok THEN Fail ELSE
    LET askVolume == ReadBytes(bidPrice.rest, 9) IN IF ~askVolume.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(askVolume.rest, 9) IN IF ~bidVolume.ok THEN Fail ELSE
    LET askOrderCounts == ReadBytes(bidVolume.rest, 5) IN IF ~askOrderCounts.ok THEN Fail ELSE
    LET bidOrderCounts == ReadBytes(askOrderCounts.rest, 5) IN IF ~bidOrderCounts.ok THEN Fail ELSE
    Ok([ askPrice       |-> askPrice.value,
         bidPrice       |-> bidPrice.value,
         askVolume      |-> askVolume.value,
         bidVolume      |-> bidVolume.value,
         askOrderCounts |-> askOrderCounts.value,
         bidOrderCounts |-> bidOrderCounts.value ], bidOrderCounts.rest)

ZeroTenLevels4 ==
    [ askPrice       |-> [i \in 1 .. 9 |-> 0],
      bidPrice       |-> [i \in 1 .. 9 |-> 0],
      askVolume      |-> [i \in 1 .. 9 |-> 0],
      bidVolume      |-> [i \in 1 .. 9 |-> 0],
      askOrderCounts |-> [i \in 1 .. 5 |-> 0],
      bidOrderCounts |-> [i \in 1 .. 5 |-> 0] ]

(* Ten Levels at zero, then each field in turn at the values it is checked at *)
CheckedTenLevels4 ==
    { ZeroTenLevels4 }
        \cup { [ZeroTenLevels4 EXCEPT !.askPrice = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels4 EXCEPT !.bidPrice = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels4 EXCEPT !.askVolume = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels4 EXCEPT !.bidVolume = one] : one \in Sample(9) }
        \cup { [ZeroTenLevels4 EXCEPT !.askOrderCounts = one] : one \in Sample(5) }
        \cup { [ZeroTenLevels4 EXCEPT !.bidOrderCounts = one] : one \in Sample(5) }

(* A run of Ten Levels, written one after another *)
RECURSIVE EncodeTenLevels4List(_)
EncodeTenLevels4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTenLevels4(Head(messages)) \o EncodeTenLevels4List(Tail(messages))

(* As many Ten Levels as the field that counts them says *)
RECURSIVE ReadTenLevels4List(_, _)
ReadTenLevels4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTenLevels4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTenLevels4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ten Levels of each kind, for the lists that carry them *)
OneTenLevels4 == { ZeroTenLevels4 }

(* The 10 slots a run of Ten Levels is written as, whatever the field beside it says are in use *)
SlotsTenLevels4 == { [i \in 1 .. 10 |-> one] : one \in OneTenLevels4 }

(***************************************************************************)
(* Derivatives Market Operation Ts Plus Quote Ten Levels Message           *)
(***************************************************************************)

DerivativesMarketOperationTsPlusQuoteTenLevelsMessage ==
    [ messageSequenceNumber         : Sample(8),
      boardId                       : Sample(2),
      sessionId                     : Sample(2),
      isinCode                      : Sample(12),
      aDesignatedNumberForAnIssue   : Sample(6),
      processingTimeOfTradingSystem : Sample(12),
      boardEventId                  : Sample(3),
      startTimeOfABoardEvent        : Sample(9),
      boardEventGroupCode           : Sample(5),
      upperLimitOfDynamicPriceRange : Sample(9),
      lowerLimitOfDynamicPriceRange : Sample(9),
      tenLevels                     : SlotsTenLevels4,
      askTotalVolume                : Sample(9),
      bidTotalVolume                : Sample(9),
      askPriceValidCounts           : Sample(5),
      bidPriceValidCounts           : Sample(5),
      estimatedTradingPrice         : Sample(9),
      estimatedTradingVolume        : Sample(9),
      endKeyword                    : Sample(1) ]

EncodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o message.boardEventId
        \o message.startTimeOfABoardEvent
        \o message.boardEventGroupCode
        \o message.upperLimitOfDynamicPriceRange
        \o message.lowerLimitOfDynamicPriceRange
        \o EncodeTenLevels4List(message.tenLevels)
        \o message.askTotalVolume
        \o message.bidTotalVolume
        \o message.askPriceValidCounts
        \o message.bidPriceValidCounts
        \o message.estimatedTradingPrice
        \o message.estimatedTradingVolume
        \o message.endKeyword

DecodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET boardEventId == ReadBytes(processingTimeOfTradingSystem.rest, 3) IN IF ~boardEventId.ok THEN Fail ELSE
    LET startTimeOfABoardEvent == ReadBytes(boardEventId.rest, 9) IN IF ~startTimeOfABoardEvent.ok THEN Fail ELSE
    LET boardEventGroupCode == ReadBytes(startTimeOfABoardEvent.rest, 5) IN IF ~boardEventGroupCode.ok THEN Fail ELSE
    LET upperLimitOfDynamicPriceRange == ReadBytes(boardEventGroupCode.rest, 9) IN IF ~upperLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET lowerLimitOfDynamicPriceRange == ReadBytes(upperLimitOfDynamicPriceRange.rest, 9) IN IF ~lowerLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET tenLevels == ReadTenLevels4List(lowerLimitOfDynamicPriceRange.rest, 10) IN IF ~tenLevels.ok THEN Fail ELSE
    LET askTotalVolume == ReadBytes(tenLevels.rest, 9) IN IF ~askTotalVolume.ok THEN Fail ELSE
    LET bidTotalVolume == ReadBytes(askTotalVolume.rest, 9) IN IF ~bidTotalVolume.ok THEN Fail ELSE
    LET askPriceValidCounts == ReadBytes(bidTotalVolume.rest, 5) IN IF ~askPriceValidCounts.ok THEN Fail ELSE
    LET bidPriceValidCounts == ReadBytes(askPriceValidCounts.rest, 5) IN IF ~bidPriceValidCounts.ok THEN Fail ELSE
    LET estimatedTradingPrice == ReadBytes(bidPriceValidCounts.rest, 9) IN IF ~estimatedTradingPrice.ok THEN Fail ELSE
    LET estimatedTradingVolume == ReadBytes(estimatedTradingPrice.rest, 9) IN IF ~estimatedTradingVolume.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(estimatedTradingVolume.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber         |-> messageSequenceNumber.value,
         boardId                       |-> boardId.value,
         sessionId                     |-> sessionId.value,
         isinCode                      |-> isinCode.value,
         aDesignatedNumberForAnIssue   |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem |-> processingTimeOfTradingSystem.value,
         boardEventId                  |-> boardEventId.value,
         startTimeOfABoardEvent        |-> startTimeOfABoardEvent.value,
         boardEventGroupCode           |-> boardEventGroupCode.value,
         upperLimitOfDynamicPriceRange |-> upperLimitOfDynamicPriceRange.value,
         lowerLimitOfDynamicPriceRange |-> lowerLimitOfDynamicPriceRange.value,
         tenLevels                     |-> tenLevels.value,
         askTotalVolume                |-> askTotalVolume.value,
         bidTotalVolume                |-> bidTotalVolume.value,
         askPriceValidCounts           |-> askPriceValidCounts.value,
         bidPriceValidCounts           |-> bidPriceValidCounts.value,
         estimatedTradingPrice         |-> estimatedTradingPrice.value,
         estimatedTradingVolume        |-> estimatedTradingVolume.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage ==
    [ messageSequenceNumber         |-> [i \in 1 .. 8 |-> 0],
      boardId                       |-> [i \in 1 .. 2 |-> 0],
      sessionId                     |-> [i \in 1 .. 2 |-> 0],
      isinCode                      |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue   |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem |-> [i \in 1 .. 12 |-> 0],
      boardEventId                  |-> [i \in 1 .. 3 |-> 0],
      startTimeOfABoardEvent        |-> [i \in 1 .. 9 |-> 0],
      boardEventGroupCode           |-> [i \in 1 .. 5 |-> 0],
      upperLimitOfDynamicPriceRange |-> [i \in 1 .. 9 |-> 0],
      lowerLimitOfDynamicPriceRange |-> [i \in 1 .. 9 |-> 0],
      tenLevels                     |-> [i \in 1 .. 10 |-> ZeroTenLevels4],
      askTotalVolume                |-> [i \in 1 .. 9 |-> 0],
      bidTotalVolume                |-> [i \in 1 .. 9 |-> 0],
      askPriceValidCounts           |-> [i \in 1 .. 5 |-> 0],
      bidPriceValidCounts           |-> [i \in 1 .. 5 |-> 0],
      estimatedTradingPrice         |-> [i \in 1 .. 9 |-> 0],
      estimatedTradingVolume        |-> [i \in 1 .. 9 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Market Operation Ts Plus Quote Ten Levels Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesMarketOperationTsPlusQuoteTenLevelsMessage ==
    { ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.boardEventId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.startTimeOfABoardEvent = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.boardEventGroupCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.upperLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.lowerLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.tenLevels = one] : one \in SlotsTenLevels4 }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.askTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.bidTotalVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.askPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.bidPriceValidCounts = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.estimatedTradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.estimatedTradingVolume = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Negotiated Trade Message: 56 bytes                          *)
(***************************************************************************)

DerivativesNegotiatedTradeMessage ==
    [ isinCode                      : Sample(12),
      aDesignatedNumberForAnIssue   : Sample(6),
      totalAccumulatedTradingVolume : Sample(15),
      totalAccumulatedTradingValue  : Sample(22),
      endKeyword                    : Sample(1) ]

EncodeDerivativesNegotiatedTradeMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.totalAccumulatedTradingVolume
        \o message.totalAccumulatedTradingValue
        \o message.endKeyword

DecodeDerivativesNegotiatedTradeMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET totalAccumulatedTradingVolume == ReadBytes(aDesignatedNumberForAnIssue.rest, 15) IN IF ~totalAccumulatedTradingVolume.ok THEN Fail ELSE
    LET totalAccumulatedTradingValue == ReadBytes(totalAccumulatedTradingVolume.rest, 22) IN IF ~totalAccumulatedTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(totalAccumulatedTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                      |-> isinCode.value,
         aDesignatedNumberForAnIssue   |-> aDesignatedNumberForAnIssue.value,
         totalAccumulatedTradingVolume |-> totalAccumulatedTradingVolume.value,
         totalAccumulatedTradingValue  |-> totalAccumulatedTradingValue.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesNegotiatedTradeMessage ==
    [ isinCode                      |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue   |-> [i \in 1 .. 6 |-> 0],
      totalAccumulatedTradingVolume |-> [i \in 1 .. 15 |-> 0],
      totalAccumulatedTradingValue  |-> [i \in 1 .. 22 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Negotiated Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesNegotiatedTradeMessage ==
    { ZeroDerivativesNegotiatedTradeMessage }
        \cup { [ZeroDerivativesNegotiatedTradeMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesNegotiatedTradeMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesNegotiatedTradeMessage EXCEPT !.totalAccumulatedTradingVolume = one] : one \in Sample(15) }
        \cup { [ZeroDerivativesNegotiatedTradeMessage EXCEPT !.totalAccumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesNegotiatedTradeMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Market Operation Ts Message: 63 bytes                       *)
(***************************************************************************)

DerivativesMarketOperationTsMessage ==
    [ messageSequenceNumber         : Sample(8),
      boardId                       : Sample(2),
      sessionId                     : Sample(2),
      isinCode                      : Sample(12),
      aDesignatedNumberForAnIssue   : Sample(6),
      processingTimeOfTradingSystem : Sample(12),
      boardEventId                  : Sample(3),
      startTimeOfABoardEvent        : Sample(9),
      boardEventGroupCode           : Sample(5),
      tradingHaltReasonCode         : Sample(3),
      endKeyword                    : Sample(1) ]

EncodeDerivativesMarketOperationTsMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.sessionId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o message.boardEventId
        \o message.startTimeOfABoardEvent
        \o message.boardEventGroupCode
        \o message.tradingHaltReasonCode
        \o message.endKeyword

DecodeDerivativesMarketOperationTsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET sessionId == ReadBytes(boardId.rest, 2) IN IF ~sessionId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(sessionId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET boardEventId == ReadBytes(processingTimeOfTradingSystem.rest, 3) IN IF ~boardEventId.ok THEN Fail ELSE
    LET startTimeOfABoardEvent == ReadBytes(boardEventId.rest, 9) IN IF ~startTimeOfABoardEvent.ok THEN Fail ELSE
    LET boardEventGroupCode == ReadBytes(startTimeOfABoardEvent.rest, 5) IN IF ~boardEventGroupCode.ok THEN Fail ELSE
    LET tradingHaltReasonCode == ReadBytes(boardEventGroupCode.rest, 3) IN IF ~tradingHaltReasonCode.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(tradingHaltReasonCode.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber         |-> messageSequenceNumber.value,
         boardId                       |-> boardId.value,
         sessionId                     |-> sessionId.value,
         isinCode                      |-> isinCode.value,
         aDesignatedNumberForAnIssue   |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem |-> processingTimeOfTradingSystem.value,
         boardEventId                  |-> boardEventId.value,
         startTimeOfABoardEvent        |-> startTimeOfABoardEvent.value,
         boardEventGroupCode           |-> boardEventGroupCode.value,
         tradingHaltReasonCode         |-> tradingHaltReasonCode.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesMarketOperationTsMessage ==
    [ messageSequenceNumber         |-> [i \in 1 .. 8 |-> 0],
      boardId                       |-> [i \in 1 .. 2 |-> 0],
      sessionId                     |-> [i \in 1 .. 2 |-> 0],
      isinCode                      |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue   |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem |-> [i \in 1 .. 12 |-> 0],
      boardEventId                  |-> [i \in 1 .. 3 |-> 0],
      startTimeOfABoardEvent        |-> [i \in 1 .. 9 |-> 0],
      boardEventGroupCode           |-> [i \in 1 .. 5 |-> 0],
      tradingHaltReasonCode         |-> [i \in 1 .. 3 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Market Operation Ts Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesMarketOperationTsMessage ==
    { ZeroDerivativesMarketOperationTsMessage }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.boardEventId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.startTimeOfABoardEvent = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.boardEventGroupCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.tradingHaltReasonCode = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesMarketOperationTsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Issue Closing Message: 73 bytes                             *)
(***************************************************************************)

DerivativesIssueClosingMessage ==
    [ messageSequenceNumber       : Sample(8),
      boardId                     : Sample(2),
      isinCode                    : Sample(12),
      aDesignatedNumberForAnIssue : Sample(6),
      closingPrice                : Sample(9),
      closingPriceTypeCode        : Sample(1),
      accumulatedTradingVolume    : Sample(12),
      accumulatedTradingValue     : Sample(22),
      endKeyword                  : Sample(1) ]

EncodeDerivativesIssueClosingMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.closingPrice
        \o message.closingPriceTypeCode
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.endKeyword

DecodeDerivativesIssueClosingMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(boardId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET closingPrice == ReadBytes(aDesignatedNumberForAnIssue.rest, 9) IN IF ~closingPrice.ok THEN Fail ELSE
    LET closingPriceTypeCode == ReadBytes(closingPrice.rest, 1) IN IF ~closingPriceTypeCode.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(closingPriceTypeCode.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 22) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber       |-> messageSequenceNumber.value,
         boardId                     |-> boardId.value,
         isinCode                    |-> isinCode.value,
         aDesignatedNumberForAnIssue |-> aDesignatedNumberForAnIssue.value,
         closingPrice                |-> closingPrice.value,
         closingPriceTypeCode        |-> closingPriceTypeCode.value,
         accumulatedTradingVolume    |-> accumulatedTradingVolume.value,
         accumulatedTradingValue     |-> accumulatedTradingValue.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesIssueClosingMessage ==
    [ messageSequenceNumber       |-> [i \in 1 .. 8 |-> 0],
      boardId                     |-> [i \in 1 .. 2 |-> 0],
      isinCode                    |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue |-> [i \in 1 .. 6 |-> 0],
      closingPrice                |-> [i \in 1 .. 9 |-> 0],
      closingPriceTypeCode        |-> [i \in 1 .. 1 |-> 0],
      accumulatedTradingVolume    |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue     |-> [i \in 1 .. 22 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Issue Closing Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesIssueClosingMessage ==
    { ZeroDerivativesIssueClosingMessage }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.closingPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.closingPriceTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesIssueClosingMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Market Operation Schedule Message: 78 bytes                 *)
(***************************************************************************)

DerivativesMarketOperationScheduleMessage ==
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

EncodeDerivativesMarketOperationScheduleMessage(message) ==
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

DecodeDerivativesMarketOperationScheduleMessage(bytes) ==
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

ZeroDerivativesMarketOperationScheduleMessage ==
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

(* Derivatives Market Operation Schedule Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesMarketOperationScheduleMessage ==
    { ZeroDerivativesMarketOperationScheduleMessage }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.marketOperationProductId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.boardEventId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.startTimeOfABoardEvent = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.boardEventGroupCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.sessionStartEndCode = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.sessionId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.isinCodeOfACommonStock = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.productId = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.tradingHaltReasonCode = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.tradingHaltTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.stepApplied = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.priceLimitRangeExpansionForBaseIssueTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.expectedTimeOfExpandingPriceLimitRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesMarketOperationScheduleMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Dynamic Upper Lower Limit Message: 60 bytes                 *)
(***************************************************************************)

DerivativesDynamicUpperLowerLimitMessage ==
    [ messageSequenceNumber         : Sample(8),
      boardId                       : Sample(2),
      isinCode                      : Sample(12),
      aDesignatedNumberForAnIssue   : Sample(6),
      processingTimeOfTradingSystem : Sample(12),
      dynamicPriceLimitTypeCode     : Sample(1),
      upperLimitOfDynamicPriceRange : Sample(9),
      lowerLimitOfDynamicPriceRange : Sample(9),
      endKeyword                    : Sample(1) ]

EncodeDerivativesDynamicUpperLowerLimitMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.processingTimeOfTradingSystem
        \o message.dynamicPriceLimitTypeCode
        \o message.upperLimitOfDynamicPriceRange
        \o message.lowerLimitOfDynamicPriceRange
        \o message.endKeyword

DecodeDerivativesDynamicUpperLowerLimitMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(boardId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET processingTimeOfTradingSystem == ReadBytes(aDesignatedNumberForAnIssue.rest, 12) IN IF ~processingTimeOfTradingSystem.ok THEN Fail ELSE
    LET dynamicPriceLimitTypeCode == ReadBytes(processingTimeOfTradingSystem.rest, 1) IN IF ~dynamicPriceLimitTypeCode.ok THEN Fail ELSE
    LET upperLimitOfDynamicPriceRange == ReadBytes(dynamicPriceLimitTypeCode.rest, 9) IN IF ~upperLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET lowerLimitOfDynamicPriceRange == ReadBytes(upperLimitOfDynamicPriceRange.rest, 9) IN IF ~lowerLimitOfDynamicPriceRange.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(lowerLimitOfDynamicPriceRange.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber         |-> messageSequenceNumber.value,
         boardId                       |-> boardId.value,
         isinCode                      |-> isinCode.value,
         aDesignatedNumberForAnIssue   |-> aDesignatedNumberForAnIssue.value,
         processingTimeOfTradingSystem |-> processingTimeOfTradingSystem.value,
         dynamicPriceLimitTypeCode     |-> dynamicPriceLimitTypeCode.value,
         upperLimitOfDynamicPriceRange |-> upperLimitOfDynamicPriceRange.value,
         lowerLimitOfDynamicPriceRange |-> lowerLimitOfDynamicPriceRange.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesDynamicUpperLowerLimitMessage ==
    [ messageSequenceNumber         |-> [i \in 1 .. 8 |-> 0],
      boardId                       |-> [i \in 1 .. 2 |-> 0],
      isinCode                      |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue   |-> [i \in 1 .. 6 |-> 0],
      processingTimeOfTradingSystem |-> [i \in 1 .. 12 |-> 0],
      dynamicPriceLimitTypeCode     |-> [i \in 1 .. 1 |-> 0],
      upperLimitOfDynamicPriceRange |-> [i \in 1 .. 9 |-> 0],
      lowerLimitOfDynamicPriceRange |-> [i \in 1 .. 9 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Dynamic Upper Lower Limit Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesDynamicUpperLowerLimitMessage ==
    { ZeroDerivativesDynamicUpperLowerLimitMessage }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.processingTimeOfTradingSystem = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.dynamicPriceLimitTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.upperLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.lowerLimitOfDynamicPriceRange = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesDynamicUpperLowerLimitMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Price Limit Range Increase Message: 60 bytes                *)
(***************************************************************************)

DerivativesPriceLimitRangeIncreaseMessage ==
    [ messageSequenceNumber         : Sample(8),
      boardId                       : Sample(2),
      isinCode                      : Sample(12),
      aDesignatedNumberForAnIssue   : Sample(6),
      theTimeImposingAPriceLimit    : Sample(9),
      priceLimitExpansionUpperLimit : Sample(2),
      priceLimitExpansionLowerLimit : Sample(2),
      upperLimitPrice               : Sample(9),
      lowerLimitPrice               : Sample(9),
      endKeyword                    : Sample(1) ]

EncodeDerivativesPriceLimitRangeIncreaseMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.theTimeImposingAPriceLimit
        \o message.priceLimitExpansionUpperLimit
        \o message.priceLimitExpansionLowerLimit
        \o message.upperLimitPrice
        \o message.lowerLimitPrice
        \o message.endKeyword

DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(boardId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET theTimeImposingAPriceLimit == ReadBytes(aDesignatedNumberForAnIssue.rest, 9) IN IF ~theTimeImposingAPriceLimit.ok THEN Fail ELSE
    LET priceLimitExpansionUpperLimit == ReadBytes(theTimeImposingAPriceLimit.rest, 2) IN IF ~priceLimitExpansionUpperLimit.ok THEN Fail ELSE
    LET priceLimitExpansionLowerLimit == ReadBytes(priceLimitExpansionUpperLimit.rest, 2) IN IF ~priceLimitExpansionLowerLimit.ok THEN Fail ELSE
    LET upperLimitPrice == ReadBytes(priceLimitExpansionLowerLimit.rest, 9) IN IF ~upperLimitPrice.ok THEN Fail ELSE
    LET lowerLimitPrice == ReadBytes(upperLimitPrice.rest, 9) IN IF ~lowerLimitPrice.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(lowerLimitPrice.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber         |-> messageSequenceNumber.value,
         boardId                       |-> boardId.value,
         isinCode                      |-> isinCode.value,
         aDesignatedNumberForAnIssue   |-> aDesignatedNumberForAnIssue.value,
         theTimeImposingAPriceLimit    |-> theTimeImposingAPriceLimit.value,
         priceLimitExpansionUpperLimit |-> priceLimitExpansionUpperLimit.value,
         priceLimitExpansionLowerLimit |-> priceLimitExpansionLowerLimit.value,
         upperLimitPrice               |-> upperLimitPrice.value,
         lowerLimitPrice               |-> lowerLimitPrice.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesPriceLimitRangeIncreaseMessage ==
    [ messageSequenceNumber         |-> [i \in 1 .. 8 |-> 0],
      boardId                       |-> [i \in 1 .. 2 |-> 0],
      isinCode                      |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue   |-> [i \in 1 .. 6 |-> 0],
      theTimeImposingAPriceLimit    |-> [i \in 1 .. 9 |-> 0],
      priceLimitExpansionUpperLimit |-> [i \in 1 .. 2 |-> 0],
      priceLimitExpansionLowerLimit |-> [i \in 1 .. 2 |-> 0],
      upperLimitPrice               |-> [i \in 1 .. 9 |-> 0],
      lowerLimitPrice               |-> [i \in 1 .. 9 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Price Limit Range Increase Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesPriceLimitRangeIncreaseMessage ==
    { ZeroDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.theTimeImposingAPriceLimit = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.priceLimitExpansionUpperLimit = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.priceLimitExpansionLowerLimit = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.upperLimitPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.lowerLimitPrice = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesPriceLimitRangeIncreaseMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Quantity Allocation Message: 40 bytes                       *)
(***************************************************************************)

DerivativesQuantityAllocationMessage ==
    [ messageSequenceNumber       : Sample(8),
      boardId                     : Sample(2),
      isinCode                    : Sample(12),
      aDesignatedNumberForAnIssue : Sample(6),
      startEndOfAllocation        : Sample(1),
      allocationTypeCode          : Sample(1),
      timeWhenAllocationEnded     : Sample(9),
      endKeyword                  : Sample(1) ]

EncodeDerivativesQuantityAllocationMessage(message) ==
    message.messageSequenceNumber
        \o message.boardId
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.startEndOfAllocation
        \o message.allocationTypeCode
        \o message.timeWhenAllocationEnded
        \o message.endKeyword

DecodeDerivativesQuantityAllocationMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(messageSequenceNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(boardId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET startEndOfAllocation == ReadBytes(aDesignatedNumberForAnIssue.rest, 1) IN IF ~startEndOfAllocation.ok THEN Fail ELSE
    LET allocationTypeCode == ReadBytes(startEndOfAllocation.rest, 1) IN IF ~allocationTypeCode.ok THEN Fail ELSE
    LET timeWhenAllocationEnded == ReadBytes(allocationTypeCode.rest, 9) IN IF ~timeWhenAllocationEnded.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(timeWhenAllocationEnded.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber       |-> messageSequenceNumber.value,
         boardId                     |-> boardId.value,
         isinCode                    |-> isinCode.value,
         aDesignatedNumberForAnIssue |-> aDesignatedNumberForAnIssue.value,
         startEndOfAllocation        |-> startEndOfAllocation.value,
         allocationTypeCode          |-> allocationTypeCode.value,
         timeWhenAllocationEnded     |-> timeWhenAllocationEnded.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesQuantityAllocationMessage ==
    [ messageSequenceNumber       |-> [i \in 1 .. 8 |-> 0],
      boardId                     |-> [i \in 1 .. 2 |-> 0],
      isinCode                    |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue |-> [i \in 1 .. 6 |-> 0],
      startEndOfAllocation        |-> [i \in 1 .. 1 |-> 0],
      allocationTypeCode          |-> [i \in 1 .. 1 |-> 0],
      timeWhenAllocationEnded     |-> [i \in 1 .. 9 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Quantity Allocation Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesQuantityAllocationMessage ==
    { ZeroDerivativesQuantityAllocationMessage }
        \cup { [ZeroDerivativesQuantityAllocationMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesQuantityAllocationMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesQuantityAllocationMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesQuantityAllocationMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesQuantityAllocationMessage EXCEPT !.startEndOfAllocation = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesQuantityAllocationMessage EXCEPT !.allocationTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesQuantityAllocationMessage EXCEPT !.timeWhenAllocationEnded = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesQuantityAllocationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Group Order Acceptance Halt Message: 28 bytes               *)
(***************************************************************************)

DerivativesGroupOrderAcceptanceHaltMessage ==
    [ marketId                 : Sample(3),
      meGroupNumber            : Sample(5),
      boardId                  : Sample(2),
      boardEventId             : Sample(3),
      boardEventGroupCode      : Sample(5),
      boardEventProcessingTime : Sample(9),
      endKeyword               : Sample(1) ]

EncodeDerivativesGroupOrderAcceptanceHaltMessage(message) ==
    message.marketId
        \o message.meGroupNumber
        \o message.boardId
        \o message.boardEventId
        \o message.boardEventGroupCode
        \o message.boardEventProcessingTime
        \o message.endKeyword

DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes) ==
    LET marketId == ReadBytes(bytes, 3) IN IF ~marketId.ok THEN Fail ELSE
    LET meGroupNumber == ReadBytes(marketId.rest, 5) IN IF ~meGroupNumber.ok THEN Fail ELSE
    LET boardId == ReadBytes(meGroupNumber.rest, 2) IN IF ~boardId.ok THEN Fail ELSE
    LET boardEventId == ReadBytes(boardId.rest, 3) IN IF ~boardEventId.ok THEN Fail ELSE
    LET boardEventGroupCode == ReadBytes(boardEventId.rest, 5) IN IF ~boardEventGroupCode.ok THEN Fail ELSE
    LET boardEventProcessingTime == ReadBytes(boardEventGroupCode.rest, 9) IN IF ~boardEventProcessingTime.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(boardEventProcessingTime.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ marketId                 |-> marketId.value,
         meGroupNumber            |-> meGroupNumber.value,
         boardId                  |-> boardId.value,
         boardEventId             |-> boardEventId.value,
         boardEventGroupCode      |-> boardEventGroupCode.value,
         boardEventProcessingTime |-> boardEventProcessingTime.value,
         endKeyword               |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesGroupOrderAcceptanceHaltMessage ==
    [ marketId                 |-> [i \in 1 .. 3 |-> 0],
      meGroupNumber            |-> [i \in 1 .. 5 |-> 0],
      boardId                  |-> [i \in 1 .. 2 |-> 0],
      boardEventId             |-> [i \in 1 .. 3 |-> 0],
      boardEventGroupCode      |-> [i \in 1 .. 5 |-> 0],
      boardEventProcessingTime |-> [i \in 1 .. 9 |-> 0],
      endKeyword               |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Group Order Acceptance Halt Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesGroupOrderAcceptanceHaltMessage ==
    { ZeroDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [ZeroDerivativesGroupOrderAcceptanceHaltMessage EXCEPT !.marketId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesGroupOrderAcceptanceHaltMessage EXCEPT !.meGroupNumber = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesGroupOrderAcceptanceHaltMessage EXCEPT !.boardId = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesGroupOrderAcceptanceHaltMessage EXCEPT !.boardEventId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesGroupOrderAcceptanceHaltMessage EXCEPT !.boardEventGroupCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesGroupOrderAcceptanceHaltMessage EXCEPT !.boardEventProcessingTime = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesGroupOrderAcceptanceHaltMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Batch Data Message: 1313 bytes                              *)
(***************************************************************************)

DerivativesBatchDataMessage ==
    [ messageSequenceNumber                                  : Sample(8),
      totalNumberOfInstrumentsOfTheContract                  : Sample(6),
      businessDate                                           : Sample(8),
      isinCode                                               : Sample(12),
      aDesignatedNumberForAnIssue                            : Sample(6),
      futuresOptionsTypeCode                                 : Sample(1),
      productId                                              : Sample(11),
      abbreviatedIssueCode                                   : Sample(9),
      issueName                                              : Sample(80),
      abbreviatedIssueName                                   : Sample(40),
      englishIssueName                                       : Sample(80),
      abbreviatedIssueNameInEn                               : Sample(40),
      marketOperationProductId                               : Sample(3),
      listingDate                                            : Sample(8),
      delistingDate                                          : Sample(8),
      spreadTypeCode                                         : Sample(1),
      paymentMethods                                         : Sample(1),
      directionOfPriceLimitExpansionTypeCode                 : Sample(1),
      finalStageOfPriceLimitExpansion                        : Sample(3),
      upperPriceLimit1StStage                                : Sample(11),
      upperPriceLimit2NdStage                                : Sample(11),
      upperPriceLimit3RdStage                                : Sample(11),
      lowerPriceLimit1StStage                                : Sample(11),
      lowerPriceLimit2NdStage                                : Sample(11),
      lowerPriceLimit3RdStage                                : Sample(11),
      basePrice                                              : Sample(11),
      underlyingAssetId                                      : Sample(3),
      rightsExecutionTypeCode                                : Sample(1),
      spreadCompositionCode                                  : Sample(2),
      spreadIssueIsin1                                       : Sample(12),
      spreadIssueIsin2                                       : Sample(12),
      lastTradingDate                                        : Sample(8),
      lastPaymentDate                                        : Sample(8),
      sequenceNumberForDeliveryMonth                         : Sample(3),
      expirationDate                                         : Sample(8),
      exercisePrice                                          : Sample(18),
      basePriceAdjustmentTypeCode                            : Sample(1),
      tradingUnit                                            : Sample(22),
      tradingMultiplier                                      : Sample(22),
      typeOfLiquidityProvidingLp                             : Sample(1),
      listingTypeCode                                        : Sample(1),
      atm                                                    : Sample(11),
      adjustmentReasonCode                                   : Sample(2),
      isinOfUnderlyingAsset                                  : Sample(12),
      closingPriceOfUnderlyingAsset                          : Sample(11),
      remainingDays                                          : Sample(8),
      adjustedBasePrice                                      : Sample(18),
      basePriceTypeCode                                      : Sample(2),
      basePriceForTradingTypeCode                            : Sample(1),
      previousDaysAdjustedClosingPrice                       : Sample(18),
      blockTradingTypeCode                                   : Sample(1),
      previousDaysBpmm                                       : Sample(23),
      basePriceOfClearingMarginsTypeCode                     : Sample(2),
      theoreticalSettlementPrice                             : Sample(16),
      baseTheoreticalPrice                                   : Sample(16),
      previousDaysSettlementPrice                            : Sample(18),
      tradingHalt                                            : Sample(1),
      futuresCircuitBreakersUpperLimitPrice                  : Sample(11),
      futuresCircuitBreakersLowerLimitPrice                  : Sample(11),
      exercisePriceForDisplayingNotForTrading                : Sample(18),
      atmTypeCode                                            : Sample(1),
      lastTradingDay                                         : Sample(1),
      dividendValueForSettlementPrice                        : Sample(16),
      yesterdaysClosingPrice                                 : Sample(11),
      yesterdaysClosingPriceTypeCode                         : Sample(1),
      previousDaysOpeningPrice                               : Sample(11),
      previousDaysHighPrice                                  : Sample(11),
      previousDaysLowPrice                                   : Sample(11),
      theFirstTradingDate                                    : Sample(8),
      theLastTradingTime                                     : Sample(9),
      settlementPriceTypeCode                                : Sample(2),
      disparateRatio                                         : Sample(13),
      previousDaysOpenInterest                               : Sample(12),
      previousDaysBestAsk                                    : Sample(11),
      previousDaysBestBid                                    : Sample(11),
      impliedVolatility                                      : Sample(11),
      theHighestPremiumOfTheLifetime                         : Sample(11),
      theLowestPremiumOfTheLifetime                          : Sample(11),
      theHighestPremiumInAYear                               : Sample(11),
      theLowestPremiumInAYear                                : Sample(11),
      theDateOfTheHighestPremiumOfTheLifetime                : Sample(8),
      theDateOfTheLowestPremiumOfTheLifetime                 : Sample(8),
      theDateOfTheHighestPremiumInAYear                      : Sample(8),
      theDateOfTheLowestPremiumInAYear                       : Sample(8),
      numberOfListingDaysPerYear                             : Sample(8),
      numberOfTradingDaysPerMonth                            : Sample(8),
      numberOfTradingDaysPerYear                             : Sample(8),
      numberOfPreviousDaysTrading                            : Sample(15),
      yesterdaysAccumulatedTradingAmount                     : Sample(12),
      yesterdaysAccumulatedTradingValue                      : Sample(22),
      previousDaysTotalAccumulatedTradingVolume              : Sample(15),
      previousDaysTotalAccumulatedTradingValue               : Sample(22),
      interestRate                                           : Sample(11),
      openInterestLimitQuantity                              : Sample(15),
      underlyingAssetProductId                               : Sample(4),
      offsetRateOfAssetGroup                                 : Sample(11),
      limitOrderPermissionTypeCode                           : Sample(5),
      marketPriceOrderPermissionTypeCode                     : Sample(5),
      conditionedOrderPermissionTypeCode                     : Sample(5),
      bestFavorableOrderPermissionTypeCode                   : Sample(5),
      efpTradingItem                                         : Sample(1),
      flexTradingItem                                        : Sample(1),
      efpTradingVolume                                       : Sample(12),
      efpTradingValue                                        : Sample(22),
      marketHolidays                                         : Sample(1),
      limitationOfDynamicPrice                               : Sample(1),
      gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue : Sample(11),
      gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue : Sample(11),
      underlyingAssetMarketId                                : Sample(3),
      upperLimitQuantity                                     : Sample(23),
      lowerLimitQuantity                                     : Sample(23),
      upperLimitQuantityForBlockTrade                        : Sample(23),
      lowerLimitQuantityForBlockTrade                        : Sample(23),
      baseProductId                                          : Sample(11),
      subsidiaryProductId                                    : Sample(11),
      numberOfIssuesForBaseProduct                           : Sample(6),
      numberOfIssuesForSubsidiaryProduct                     : Sample(6),
      settlementWeek                                         : Sample(2),
      suspendedStocks                                        : Sample(1),
      designationDateForSuspendedStocks                      : Sample(8),
      endKeyword                                             : Sample(1) ]

EncodeDerivativesBatchDataMessage(message) ==
    message.messageSequenceNumber
        \o message.totalNumberOfInstrumentsOfTheContract
        \o message.businessDate
        \o message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.futuresOptionsTypeCode
        \o message.productId
        \o message.abbreviatedIssueCode
        \o message.issueName
        \o message.abbreviatedIssueName
        \o message.englishIssueName
        \o message.abbreviatedIssueNameInEn
        \o message.marketOperationProductId
        \o message.listingDate
        \o message.delistingDate
        \o message.spreadTypeCode
        \o message.paymentMethods
        \o message.directionOfPriceLimitExpansionTypeCode
        \o message.finalStageOfPriceLimitExpansion
        \o message.upperPriceLimit1StStage
        \o message.upperPriceLimit2NdStage
        \o message.upperPriceLimit3RdStage
        \o message.lowerPriceLimit1StStage
        \o message.lowerPriceLimit2NdStage
        \o message.lowerPriceLimit3RdStage
        \o message.basePrice
        \o message.underlyingAssetId
        \o message.rightsExecutionTypeCode
        \o message.spreadCompositionCode
        \o message.spreadIssueIsin1
        \o message.spreadIssueIsin2
        \o message.lastTradingDate
        \o message.lastPaymentDate
        \o message.sequenceNumberForDeliveryMonth
        \o message.expirationDate
        \o message.exercisePrice
        \o message.basePriceAdjustmentTypeCode
        \o message.tradingUnit
        \o message.tradingMultiplier
        \o message.typeOfLiquidityProvidingLp
        \o message.listingTypeCode
        \o message.atm
        \o message.adjustmentReasonCode
        \o message.isinOfUnderlyingAsset
        \o message.closingPriceOfUnderlyingAsset
        \o message.remainingDays
        \o message.adjustedBasePrice
        \o message.basePriceTypeCode
        \o message.basePriceForTradingTypeCode
        \o message.previousDaysAdjustedClosingPrice
        \o message.blockTradingTypeCode
        \o message.previousDaysBpmm
        \o message.basePriceOfClearingMarginsTypeCode
        \o message.theoreticalSettlementPrice
        \o message.baseTheoreticalPrice
        \o message.previousDaysSettlementPrice
        \o message.tradingHalt
        \o message.futuresCircuitBreakersUpperLimitPrice
        \o message.futuresCircuitBreakersLowerLimitPrice
        \o message.exercisePriceForDisplayingNotForTrading
        \o message.atmTypeCode
        \o message.lastTradingDay
        \o message.dividendValueForSettlementPrice
        \o message.yesterdaysClosingPrice
        \o message.yesterdaysClosingPriceTypeCode
        \o message.previousDaysOpeningPrice
        \o message.previousDaysHighPrice
        \o message.previousDaysLowPrice
        \o message.theFirstTradingDate
        \o message.theLastTradingTime
        \o message.settlementPriceTypeCode
        \o message.disparateRatio
        \o message.previousDaysOpenInterest
        \o message.previousDaysBestAsk
        \o message.previousDaysBestBid
        \o message.impliedVolatility
        \o message.theHighestPremiumOfTheLifetime
        \o message.theLowestPremiumOfTheLifetime
        \o message.theHighestPremiumInAYear
        \o message.theLowestPremiumInAYear
        \o message.theDateOfTheHighestPremiumOfTheLifetime
        \o message.theDateOfTheLowestPremiumOfTheLifetime
        \o message.theDateOfTheHighestPremiumInAYear
        \o message.theDateOfTheLowestPremiumInAYear
        \o message.numberOfListingDaysPerYear
        \o message.numberOfTradingDaysPerMonth
        \o message.numberOfTradingDaysPerYear
        \o message.numberOfPreviousDaysTrading
        \o message.yesterdaysAccumulatedTradingAmount
        \o message.yesterdaysAccumulatedTradingValue
        \o message.previousDaysTotalAccumulatedTradingVolume
        \o message.previousDaysTotalAccumulatedTradingValue
        \o message.interestRate
        \o message.openInterestLimitQuantity
        \o message.underlyingAssetProductId
        \o message.offsetRateOfAssetGroup
        \o message.limitOrderPermissionTypeCode
        \o message.marketPriceOrderPermissionTypeCode
        \o message.conditionedOrderPermissionTypeCode
        \o message.bestFavorableOrderPermissionTypeCode
        \o message.efpTradingItem
        \o message.flexTradingItem
        \o message.efpTradingVolume
        \o message.efpTradingValue
        \o message.marketHolidays
        \o message.limitationOfDynamicPrice
        \o message.gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue
        \o message.gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue
        \o message.underlyingAssetMarketId
        \o message.upperLimitQuantity
        \o message.lowerLimitQuantity
        \o message.upperLimitQuantityForBlockTrade
        \o message.lowerLimitQuantityForBlockTrade
        \o message.baseProductId
        \o message.subsidiaryProductId
        \o message.numberOfIssuesForBaseProduct
        \o message.numberOfIssuesForSubsidiaryProduct
        \o message.settlementWeek
        \o message.suspendedStocks
        \o message.designationDateForSuspendedStocks
        \o message.endKeyword

DecodeDerivativesBatchDataMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET totalNumberOfInstrumentsOfTheContract == ReadBytes(messageSequenceNumber.rest, 6) IN IF ~totalNumberOfInstrumentsOfTheContract.ok THEN Fail ELSE
    LET businessDate == ReadBytes(totalNumberOfInstrumentsOfTheContract.rest, 8) IN IF ~businessDate.ok THEN Fail ELSE
    LET isinCode == ReadBytes(businessDate.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET futuresOptionsTypeCode == ReadBytes(aDesignatedNumberForAnIssue.rest, 1) IN IF ~futuresOptionsTypeCode.ok THEN Fail ELSE
    LET productId == ReadBytes(futuresOptionsTypeCode.rest, 11) IN IF ~productId.ok THEN Fail ELSE
    LET abbreviatedIssueCode == ReadBytes(productId.rest, 9) IN IF ~abbreviatedIssueCode.ok THEN Fail ELSE
    LET issueName == ReadBytes(abbreviatedIssueCode.rest, 80) IN IF ~issueName.ok THEN Fail ELSE
    LET abbreviatedIssueName == ReadBytes(issueName.rest, 40) IN IF ~abbreviatedIssueName.ok THEN Fail ELSE
    LET englishIssueName == ReadBytes(abbreviatedIssueName.rest, 80) IN IF ~englishIssueName.ok THEN Fail ELSE
    LET abbreviatedIssueNameInEn == ReadBytes(englishIssueName.rest, 40) IN IF ~abbreviatedIssueNameInEn.ok THEN Fail ELSE
    LET marketOperationProductId == ReadBytes(abbreviatedIssueNameInEn.rest, 3) IN IF ~marketOperationProductId.ok THEN Fail ELSE
    LET listingDate == ReadBytes(marketOperationProductId.rest, 8) IN IF ~listingDate.ok THEN Fail ELSE
    LET delistingDate == ReadBytes(listingDate.rest, 8) IN IF ~delistingDate.ok THEN Fail ELSE
    LET spreadTypeCode == ReadBytes(delistingDate.rest, 1) IN IF ~spreadTypeCode.ok THEN Fail ELSE
    LET paymentMethods == ReadBytes(spreadTypeCode.rest, 1) IN IF ~paymentMethods.ok THEN Fail ELSE
    LET directionOfPriceLimitExpansionTypeCode == ReadBytes(paymentMethods.rest, 1) IN IF ~directionOfPriceLimitExpansionTypeCode.ok THEN Fail ELSE
    LET finalStageOfPriceLimitExpansion == ReadBytes(directionOfPriceLimitExpansionTypeCode.rest, 3) IN IF ~finalStageOfPriceLimitExpansion.ok THEN Fail ELSE
    LET upperPriceLimit1StStage == ReadBytes(finalStageOfPriceLimitExpansion.rest, 11) IN IF ~upperPriceLimit1StStage.ok THEN Fail ELSE
    LET upperPriceLimit2NdStage == ReadBytes(upperPriceLimit1StStage.rest, 11) IN IF ~upperPriceLimit2NdStage.ok THEN Fail ELSE
    LET upperPriceLimit3RdStage == ReadBytes(upperPriceLimit2NdStage.rest, 11) IN IF ~upperPriceLimit3RdStage.ok THEN Fail ELSE
    LET lowerPriceLimit1StStage == ReadBytes(upperPriceLimit3RdStage.rest, 11) IN IF ~lowerPriceLimit1StStage.ok THEN Fail ELSE
    LET lowerPriceLimit2NdStage == ReadBytes(lowerPriceLimit1StStage.rest, 11) IN IF ~lowerPriceLimit2NdStage.ok THEN Fail ELSE
    LET lowerPriceLimit3RdStage == ReadBytes(lowerPriceLimit2NdStage.rest, 11) IN IF ~lowerPriceLimit3RdStage.ok THEN Fail ELSE
    LET basePrice == ReadBytes(lowerPriceLimit3RdStage.rest, 11) IN IF ~basePrice.ok THEN Fail ELSE
    LET underlyingAssetId == ReadBytes(basePrice.rest, 3) IN IF ~underlyingAssetId.ok THEN Fail ELSE
    LET rightsExecutionTypeCode == ReadBytes(underlyingAssetId.rest, 1) IN IF ~rightsExecutionTypeCode.ok THEN Fail ELSE
    LET spreadCompositionCode == ReadBytes(rightsExecutionTypeCode.rest, 2) IN IF ~spreadCompositionCode.ok THEN Fail ELSE
    LET spreadIssueIsin1 == ReadBytes(spreadCompositionCode.rest, 12) IN IF ~spreadIssueIsin1.ok THEN Fail ELSE
    LET spreadIssueIsin2 == ReadBytes(spreadIssueIsin1.rest, 12) IN IF ~spreadIssueIsin2.ok THEN Fail ELSE
    LET lastTradingDate == ReadBytes(spreadIssueIsin2.rest, 8) IN IF ~lastTradingDate.ok THEN Fail ELSE
    LET lastPaymentDate == ReadBytes(lastTradingDate.rest, 8) IN IF ~lastPaymentDate.ok THEN Fail ELSE
    LET sequenceNumberForDeliveryMonth == ReadBytes(lastPaymentDate.rest, 3) IN IF ~sequenceNumberForDeliveryMonth.ok THEN Fail ELSE
    LET expirationDate == ReadBytes(sequenceNumberForDeliveryMonth.rest, 8) IN IF ~expirationDate.ok THEN Fail ELSE
    LET exercisePrice == ReadBytes(expirationDate.rest, 18) IN IF ~exercisePrice.ok THEN Fail ELSE
    LET basePriceAdjustmentTypeCode == ReadBytes(exercisePrice.rest, 1) IN IF ~basePriceAdjustmentTypeCode.ok THEN Fail ELSE
    LET tradingUnit == ReadBytes(basePriceAdjustmentTypeCode.rest, 22) IN IF ~tradingUnit.ok THEN Fail ELSE
    LET tradingMultiplier == ReadBytes(tradingUnit.rest, 22) IN IF ~tradingMultiplier.ok THEN Fail ELSE
    LET typeOfLiquidityProvidingLp == ReadBytes(tradingMultiplier.rest, 1) IN IF ~typeOfLiquidityProvidingLp.ok THEN Fail ELSE
    LET listingTypeCode == ReadBytes(typeOfLiquidityProvidingLp.rest, 1) IN IF ~listingTypeCode.ok THEN Fail ELSE
    LET atm == ReadBytes(listingTypeCode.rest, 11) IN IF ~atm.ok THEN Fail ELSE
    LET adjustmentReasonCode == ReadBytes(atm.rest, 2) IN IF ~adjustmentReasonCode.ok THEN Fail ELSE
    LET isinOfUnderlyingAsset == ReadBytes(adjustmentReasonCode.rest, 12) IN IF ~isinOfUnderlyingAsset.ok THEN Fail ELSE
    LET closingPriceOfUnderlyingAsset == ReadBytes(isinOfUnderlyingAsset.rest, 11) IN IF ~closingPriceOfUnderlyingAsset.ok THEN Fail ELSE
    LET remainingDays == ReadBytes(closingPriceOfUnderlyingAsset.rest, 8) IN IF ~remainingDays.ok THEN Fail ELSE
    LET adjustedBasePrice == ReadBytes(remainingDays.rest, 18) IN IF ~adjustedBasePrice.ok THEN Fail ELSE
    LET basePriceTypeCode == ReadBytes(adjustedBasePrice.rest, 2) IN IF ~basePriceTypeCode.ok THEN Fail ELSE
    LET basePriceForTradingTypeCode == ReadBytes(basePriceTypeCode.rest, 1) IN IF ~basePriceForTradingTypeCode.ok THEN Fail ELSE
    LET previousDaysAdjustedClosingPrice == ReadBytes(basePriceForTradingTypeCode.rest, 18) IN IF ~previousDaysAdjustedClosingPrice.ok THEN Fail ELSE
    LET blockTradingTypeCode == ReadBytes(previousDaysAdjustedClosingPrice.rest, 1) IN IF ~blockTradingTypeCode.ok THEN Fail ELSE
    LET previousDaysBpmm == ReadBytes(blockTradingTypeCode.rest, 23) IN IF ~previousDaysBpmm.ok THEN Fail ELSE
    LET basePriceOfClearingMarginsTypeCode == ReadBytes(previousDaysBpmm.rest, 2) IN IF ~basePriceOfClearingMarginsTypeCode.ok THEN Fail ELSE
    LET theoreticalSettlementPrice == ReadBytes(basePriceOfClearingMarginsTypeCode.rest, 16) IN IF ~theoreticalSettlementPrice.ok THEN Fail ELSE
    LET baseTheoreticalPrice == ReadBytes(theoreticalSettlementPrice.rest, 16) IN IF ~baseTheoreticalPrice.ok THEN Fail ELSE
    LET previousDaysSettlementPrice == ReadBytes(baseTheoreticalPrice.rest, 18) IN IF ~previousDaysSettlementPrice.ok THEN Fail ELSE
    LET tradingHalt == ReadBytes(previousDaysSettlementPrice.rest, 1) IN IF ~tradingHalt.ok THEN Fail ELSE
    LET futuresCircuitBreakersUpperLimitPrice == ReadBytes(tradingHalt.rest, 11) IN IF ~futuresCircuitBreakersUpperLimitPrice.ok THEN Fail ELSE
    LET futuresCircuitBreakersLowerLimitPrice == ReadBytes(futuresCircuitBreakersUpperLimitPrice.rest, 11) IN IF ~futuresCircuitBreakersLowerLimitPrice.ok THEN Fail ELSE
    LET exercisePriceForDisplayingNotForTrading == ReadBytes(futuresCircuitBreakersLowerLimitPrice.rest, 18) IN IF ~exercisePriceForDisplayingNotForTrading.ok THEN Fail ELSE
    LET atmTypeCode == ReadBytes(exercisePriceForDisplayingNotForTrading.rest, 1) IN IF ~atmTypeCode.ok THEN Fail ELSE
    LET lastTradingDay == ReadBytes(atmTypeCode.rest, 1) IN IF ~lastTradingDay.ok THEN Fail ELSE
    LET dividendValueForSettlementPrice == ReadBytes(lastTradingDay.rest, 16) IN IF ~dividendValueForSettlementPrice.ok THEN Fail ELSE
    LET yesterdaysClosingPrice == ReadBytes(dividendValueForSettlementPrice.rest, 11) IN IF ~yesterdaysClosingPrice.ok THEN Fail ELSE
    LET yesterdaysClosingPriceTypeCode == ReadBytes(yesterdaysClosingPrice.rest, 1) IN IF ~yesterdaysClosingPriceTypeCode.ok THEN Fail ELSE
    LET previousDaysOpeningPrice == ReadBytes(yesterdaysClosingPriceTypeCode.rest, 11) IN IF ~previousDaysOpeningPrice.ok THEN Fail ELSE
    LET previousDaysHighPrice == ReadBytes(previousDaysOpeningPrice.rest, 11) IN IF ~previousDaysHighPrice.ok THEN Fail ELSE
    LET previousDaysLowPrice == ReadBytes(previousDaysHighPrice.rest, 11) IN IF ~previousDaysLowPrice.ok THEN Fail ELSE
    LET theFirstTradingDate == ReadBytes(previousDaysLowPrice.rest, 8) IN IF ~theFirstTradingDate.ok THEN Fail ELSE
    LET theLastTradingTime == ReadBytes(theFirstTradingDate.rest, 9) IN IF ~theLastTradingTime.ok THEN Fail ELSE
    LET settlementPriceTypeCode == ReadBytes(theLastTradingTime.rest, 2) IN IF ~settlementPriceTypeCode.ok THEN Fail ELSE
    LET disparateRatio == ReadBytes(settlementPriceTypeCode.rest, 13) IN IF ~disparateRatio.ok THEN Fail ELSE
    LET previousDaysOpenInterest == ReadBytes(disparateRatio.rest, 12) IN IF ~previousDaysOpenInterest.ok THEN Fail ELSE
    LET previousDaysBestAsk == ReadBytes(previousDaysOpenInterest.rest, 11) IN IF ~previousDaysBestAsk.ok THEN Fail ELSE
    LET previousDaysBestBid == ReadBytes(previousDaysBestAsk.rest, 11) IN IF ~previousDaysBestBid.ok THEN Fail ELSE
    LET impliedVolatility == ReadBytes(previousDaysBestBid.rest, 11) IN IF ~impliedVolatility.ok THEN Fail ELSE
    LET theHighestPremiumOfTheLifetime == ReadBytes(impliedVolatility.rest, 11) IN IF ~theHighestPremiumOfTheLifetime.ok THEN Fail ELSE
    LET theLowestPremiumOfTheLifetime == ReadBytes(theHighestPremiumOfTheLifetime.rest, 11) IN IF ~theLowestPremiumOfTheLifetime.ok THEN Fail ELSE
    LET theHighestPremiumInAYear == ReadBytes(theLowestPremiumOfTheLifetime.rest, 11) IN IF ~theHighestPremiumInAYear.ok THEN Fail ELSE
    LET theLowestPremiumInAYear == ReadBytes(theHighestPremiumInAYear.rest, 11) IN IF ~theLowestPremiumInAYear.ok THEN Fail ELSE
    LET theDateOfTheHighestPremiumOfTheLifetime == ReadBytes(theLowestPremiumInAYear.rest, 8) IN IF ~theDateOfTheHighestPremiumOfTheLifetime.ok THEN Fail ELSE
    LET theDateOfTheLowestPremiumOfTheLifetime == ReadBytes(theDateOfTheHighestPremiumOfTheLifetime.rest, 8) IN IF ~theDateOfTheLowestPremiumOfTheLifetime.ok THEN Fail ELSE
    LET theDateOfTheHighestPremiumInAYear == ReadBytes(theDateOfTheLowestPremiumOfTheLifetime.rest, 8) IN IF ~theDateOfTheHighestPremiumInAYear.ok THEN Fail ELSE
    LET theDateOfTheLowestPremiumInAYear == ReadBytes(theDateOfTheHighestPremiumInAYear.rest, 8) IN IF ~theDateOfTheLowestPremiumInAYear.ok THEN Fail ELSE
    LET numberOfListingDaysPerYear == ReadBytes(theDateOfTheLowestPremiumInAYear.rest, 8) IN IF ~numberOfListingDaysPerYear.ok THEN Fail ELSE
    LET numberOfTradingDaysPerMonth == ReadBytes(numberOfListingDaysPerYear.rest, 8) IN IF ~numberOfTradingDaysPerMonth.ok THEN Fail ELSE
    LET numberOfTradingDaysPerYear == ReadBytes(numberOfTradingDaysPerMonth.rest, 8) IN IF ~numberOfTradingDaysPerYear.ok THEN Fail ELSE
    LET numberOfPreviousDaysTrading == ReadBytes(numberOfTradingDaysPerYear.rest, 15) IN IF ~numberOfPreviousDaysTrading.ok THEN Fail ELSE
    LET yesterdaysAccumulatedTradingAmount == ReadBytes(numberOfPreviousDaysTrading.rest, 12) IN IF ~yesterdaysAccumulatedTradingAmount.ok THEN Fail ELSE
    LET yesterdaysAccumulatedTradingValue == ReadBytes(yesterdaysAccumulatedTradingAmount.rest, 22) IN IF ~yesterdaysAccumulatedTradingValue.ok THEN Fail ELSE
    LET previousDaysTotalAccumulatedTradingVolume == ReadBytes(yesterdaysAccumulatedTradingValue.rest, 15) IN IF ~previousDaysTotalAccumulatedTradingVolume.ok THEN Fail ELSE
    LET previousDaysTotalAccumulatedTradingValue == ReadBytes(previousDaysTotalAccumulatedTradingVolume.rest, 22) IN IF ~previousDaysTotalAccumulatedTradingValue.ok THEN Fail ELSE
    LET interestRate == ReadBytes(previousDaysTotalAccumulatedTradingValue.rest, 11) IN IF ~interestRate.ok THEN Fail ELSE
    LET openInterestLimitQuantity == ReadBytes(interestRate.rest, 15) IN IF ~openInterestLimitQuantity.ok THEN Fail ELSE
    LET underlyingAssetProductId == ReadBytes(openInterestLimitQuantity.rest, 4) IN IF ~underlyingAssetProductId.ok THEN Fail ELSE
    LET offsetRateOfAssetGroup == ReadBytes(underlyingAssetProductId.rest, 11) IN IF ~offsetRateOfAssetGroup.ok THEN Fail ELSE
    LET limitOrderPermissionTypeCode == ReadBytes(offsetRateOfAssetGroup.rest, 5) IN IF ~limitOrderPermissionTypeCode.ok THEN Fail ELSE
    LET marketPriceOrderPermissionTypeCode == ReadBytes(limitOrderPermissionTypeCode.rest, 5) IN IF ~marketPriceOrderPermissionTypeCode.ok THEN Fail ELSE
    LET conditionedOrderPermissionTypeCode == ReadBytes(marketPriceOrderPermissionTypeCode.rest, 5) IN IF ~conditionedOrderPermissionTypeCode.ok THEN Fail ELSE
    LET bestFavorableOrderPermissionTypeCode == ReadBytes(conditionedOrderPermissionTypeCode.rest, 5) IN IF ~bestFavorableOrderPermissionTypeCode.ok THEN Fail ELSE
    LET efpTradingItem == ReadBytes(bestFavorableOrderPermissionTypeCode.rest, 1) IN IF ~efpTradingItem.ok THEN Fail ELSE
    LET flexTradingItem == ReadBytes(efpTradingItem.rest, 1) IN IF ~flexTradingItem.ok THEN Fail ELSE
    LET efpTradingVolume == ReadBytes(flexTradingItem.rest, 12) IN IF ~efpTradingVolume.ok THEN Fail ELSE
    LET efpTradingValue == ReadBytes(efpTradingVolume.rest, 22) IN IF ~efpTradingValue.ok THEN Fail ELSE
    LET marketHolidays == ReadBytes(efpTradingValue.rest, 1) IN IF ~marketHolidays.ok THEN Fail ELSE
    LET limitationOfDynamicPrice == ReadBytes(marketHolidays.rest, 1) IN IF ~limitationOfDynamicPrice.ok THEN Fail ELSE
    LET gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue == ReadBytes(limitationOfDynamicPrice.rest, 11) IN IF ~gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue.ok THEN Fail ELSE
    LET gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue == ReadBytes(gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue.rest, 11) IN IF ~gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue.ok THEN Fail ELSE
    LET underlyingAssetMarketId == ReadBytes(gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue.rest, 3) IN IF ~underlyingAssetMarketId.ok THEN Fail ELSE
    LET upperLimitQuantity == ReadBytes(underlyingAssetMarketId.rest, 23) IN IF ~upperLimitQuantity.ok THEN Fail ELSE
    LET lowerLimitQuantity == ReadBytes(upperLimitQuantity.rest, 23) IN IF ~lowerLimitQuantity.ok THEN Fail ELSE
    LET upperLimitQuantityForBlockTrade == ReadBytes(lowerLimitQuantity.rest, 23) IN IF ~upperLimitQuantityForBlockTrade.ok THEN Fail ELSE
    LET lowerLimitQuantityForBlockTrade == ReadBytes(upperLimitQuantityForBlockTrade.rest, 23) IN IF ~lowerLimitQuantityForBlockTrade.ok THEN Fail ELSE
    LET baseProductId == ReadBytes(lowerLimitQuantityForBlockTrade.rest, 11) IN IF ~baseProductId.ok THEN Fail ELSE
    LET subsidiaryProductId == ReadBytes(baseProductId.rest, 11) IN IF ~subsidiaryProductId.ok THEN Fail ELSE
    LET numberOfIssuesForBaseProduct == ReadBytes(subsidiaryProductId.rest, 6) IN IF ~numberOfIssuesForBaseProduct.ok THEN Fail ELSE
    LET numberOfIssuesForSubsidiaryProduct == ReadBytes(numberOfIssuesForBaseProduct.rest, 6) IN IF ~numberOfIssuesForSubsidiaryProduct.ok THEN Fail ELSE
    LET settlementWeek == ReadBytes(numberOfIssuesForSubsidiaryProduct.rest, 2) IN IF ~settlementWeek.ok THEN Fail ELSE
    LET suspendedStocks == ReadBytes(settlementWeek.rest, 1) IN IF ~suspendedStocks.ok THEN Fail ELSE
    LET designationDateForSuspendedStocks == ReadBytes(suspendedStocks.rest, 8) IN IF ~designationDateForSuspendedStocks.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(designationDateForSuspendedStocks.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber                                  |-> messageSequenceNumber.value,
         totalNumberOfInstrumentsOfTheContract                  |-> totalNumberOfInstrumentsOfTheContract.value,
         businessDate                                           |-> businessDate.value,
         isinCode                                               |-> isinCode.value,
         aDesignatedNumberForAnIssue                            |-> aDesignatedNumberForAnIssue.value,
         futuresOptionsTypeCode                                 |-> futuresOptionsTypeCode.value,
         productId                                              |-> productId.value,
         abbreviatedIssueCode                                   |-> abbreviatedIssueCode.value,
         issueName                                              |-> issueName.value,
         abbreviatedIssueName                                   |-> abbreviatedIssueName.value,
         englishIssueName                                       |-> englishIssueName.value,
         abbreviatedIssueNameInEn                               |-> abbreviatedIssueNameInEn.value,
         marketOperationProductId                               |-> marketOperationProductId.value,
         listingDate                                            |-> listingDate.value,
         delistingDate                                          |-> delistingDate.value,
         spreadTypeCode                                         |-> spreadTypeCode.value,
         paymentMethods                                         |-> paymentMethods.value,
         directionOfPriceLimitExpansionTypeCode                 |-> directionOfPriceLimitExpansionTypeCode.value,
         finalStageOfPriceLimitExpansion                        |-> finalStageOfPriceLimitExpansion.value,
         upperPriceLimit1StStage                                |-> upperPriceLimit1StStage.value,
         upperPriceLimit2NdStage                                |-> upperPriceLimit2NdStage.value,
         upperPriceLimit3RdStage                                |-> upperPriceLimit3RdStage.value,
         lowerPriceLimit1StStage                                |-> lowerPriceLimit1StStage.value,
         lowerPriceLimit2NdStage                                |-> lowerPriceLimit2NdStage.value,
         lowerPriceLimit3RdStage                                |-> lowerPriceLimit3RdStage.value,
         basePrice                                              |-> basePrice.value,
         underlyingAssetId                                      |-> underlyingAssetId.value,
         rightsExecutionTypeCode                                |-> rightsExecutionTypeCode.value,
         spreadCompositionCode                                  |-> spreadCompositionCode.value,
         spreadIssueIsin1                                       |-> spreadIssueIsin1.value,
         spreadIssueIsin2                                       |-> spreadIssueIsin2.value,
         lastTradingDate                                        |-> lastTradingDate.value,
         lastPaymentDate                                        |-> lastPaymentDate.value,
         sequenceNumberForDeliveryMonth                         |-> sequenceNumberForDeliveryMonth.value,
         expirationDate                                         |-> expirationDate.value,
         exercisePrice                                          |-> exercisePrice.value,
         basePriceAdjustmentTypeCode                            |-> basePriceAdjustmentTypeCode.value,
         tradingUnit                                            |-> tradingUnit.value,
         tradingMultiplier                                      |-> tradingMultiplier.value,
         typeOfLiquidityProvidingLp                             |-> typeOfLiquidityProvidingLp.value,
         listingTypeCode                                        |-> listingTypeCode.value,
         atm                                                    |-> atm.value,
         adjustmentReasonCode                                   |-> adjustmentReasonCode.value,
         isinOfUnderlyingAsset                                  |-> isinOfUnderlyingAsset.value,
         closingPriceOfUnderlyingAsset                          |-> closingPriceOfUnderlyingAsset.value,
         remainingDays                                          |-> remainingDays.value,
         adjustedBasePrice                                      |-> adjustedBasePrice.value,
         basePriceTypeCode                                      |-> basePriceTypeCode.value,
         basePriceForTradingTypeCode                            |-> basePriceForTradingTypeCode.value,
         previousDaysAdjustedClosingPrice                       |-> previousDaysAdjustedClosingPrice.value,
         blockTradingTypeCode                                   |-> blockTradingTypeCode.value,
         previousDaysBpmm                                       |-> previousDaysBpmm.value,
         basePriceOfClearingMarginsTypeCode                     |-> basePriceOfClearingMarginsTypeCode.value,
         theoreticalSettlementPrice                             |-> theoreticalSettlementPrice.value,
         baseTheoreticalPrice                                   |-> baseTheoreticalPrice.value,
         previousDaysSettlementPrice                            |-> previousDaysSettlementPrice.value,
         tradingHalt                                            |-> tradingHalt.value,
         futuresCircuitBreakersUpperLimitPrice                  |-> futuresCircuitBreakersUpperLimitPrice.value,
         futuresCircuitBreakersLowerLimitPrice                  |-> futuresCircuitBreakersLowerLimitPrice.value,
         exercisePriceForDisplayingNotForTrading                |-> exercisePriceForDisplayingNotForTrading.value,
         atmTypeCode                                            |-> atmTypeCode.value,
         lastTradingDay                                         |-> lastTradingDay.value,
         dividendValueForSettlementPrice                        |-> dividendValueForSettlementPrice.value,
         yesterdaysClosingPrice                                 |-> yesterdaysClosingPrice.value,
         yesterdaysClosingPriceTypeCode                         |-> yesterdaysClosingPriceTypeCode.value,
         previousDaysOpeningPrice                               |-> previousDaysOpeningPrice.value,
         previousDaysHighPrice                                  |-> previousDaysHighPrice.value,
         previousDaysLowPrice                                   |-> previousDaysLowPrice.value,
         theFirstTradingDate                                    |-> theFirstTradingDate.value,
         theLastTradingTime                                     |-> theLastTradingTime.value,
         settlementPriceTypeCode                                |-> settlementPriceTypeCode.value,
         disparateRatio                                         |-> disparateRatio.value,
         previousDaysOpenInterest                               |-> previousDaysOpenInterest.value,
         previousDaysBestAsk                                    |-> previousDaysBestAsk.value,
         previousDaysBestBid                                    |-> previousDaysBestBid.value,
         impliedVolatility                                      |-> impliedVolatility.value,
         theHighestPremiumOfTheLifetime                         |-> theHighestPremiumOfTheLifetime.value,
         theLowestPremiumOfTheLifetime                          |-> theLowestPremiumOfTheLifetime.value,
         theHighestPremiumInAYear                               |-> theHighestPremiumInAYear.value,
         theLowestPremiumInAYear                                |-> theLowestPremiumInAYear.value,
         theDateOfTheHighestPremiumOfTheLifetime                |-> theDateOfTheHighestPremiumOfTheLifetime.value,
         theDateOfTheLowestPremiumOfTheLifetime                 |-> theDateOfTheLowestPremiumOfTheLifetime.value,
         theDateOfTheHighestPremiumInAYear                      |-> theDateOfTheHighestPremiumInAYear.value,
         theDateOfTheLowestPremiumInAYear                       |-> theDateOfTheLowestPremiumInAYear.value,
         numberOfListingDaysPerYear                             |-> numberOfListingDaysPerYear.value,
         numberOfTradingDaysPerMonth                            |-> numberOfTradingDaysPerMonth.value,
         numberOfTradingDaysPerYear                             |-> numberOfTradingDaysPerYear.value,
         numberOfPreviousDaysTrading                            |-> numberOfPreviousDaysTrading.value,
         yesterdaysAccumulatedTradingAmount                     |-> yesterdaysAccumulatedTradingAmount.value,
         yesterdaysAccumulatedTradingValue                      |-> yesterdaysAccumulatedTradingValue.value,
         previousDaysTotalAccumulatedTradingVolume              |-> previousDaysTotalAccumulatedTradingVolume.value,
         previousDaysTotalAccumulatedTradingValue               |-> previousDaysTotalAccumulatedTradingValue.value,
         interestRate                                           |-> interestRate.value,
         openInterestLimitQuantity                              |-> openInterestLimitQuantity.value,
         underlyingAssetProductId                               |-> underlyingAssetProductId.value,
         offsetRateOfAssetGroup                                 |-> offsetRateOfAssetGroup.value,
         limitOrderPermissionTypeCode                           |-> limitOrderPermissionTypeCode.value,
         marketPriceOrderPermissionTypeCode                     |-> marketPriceOrderPermissionTypeCode.value,
         conditionedOrderPermissionTypeCode                     |-> conditionedOrderPermissionTypeCode.value,
         bestFavorableOrderPermissionTypeCode                   |-> bestFavorableOrderPermissionTypeCode.value,
         efpTradingItem                                         |-> efpTradingItem.value,
         flexTradingItem                                        |-> flexTradingItem.value,
         efpTradingVolume                                       |-> efpTradingVolume.value,
         efpTradingValue                                        |-> efpTradingValue.value,
         marketHolidays                                         |-> marketHolidays.value,
         limitationOfDynamicPrice                               |-> limitationOfDynamicPrice.value,
         gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue |-> gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue.value,
         gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue |-> gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue.value,
         underlyingAssetMarketId                                |-> underlyingAssetMarketId.value,
         upperLimitQuantity                                     |-> upperLimitQuantity.value,
         lowerLimitQuantity                                     |-> lowerLimitQuantity.value,
         upperLimitQuantityForBlockTrade                        |-> upperLimitQuantityForBlockTrade.value,
         lowerLimitQuantityForBlockTrade                        |-> lowerLimitQuantityForBlockTrade.value,
         baseProductId                                          |-> baseProductId.value,
         subsidiaryProductId                                    |-> subsidiaryProductId.value,
         numberOfIssuesForBaseProduct                           |-> numberOfIssuesForBaseProduct.value,
         numberOfIssuesForSubsidiaryProduct                     |-> numberOfIssuesForSubsidiaryProduct.value,
         settlementWeek                                         |-> settlementWeek.value,
         suspendedStocks                                        |-> suspendedStocks.value,
         designationDateForSuspendedStocks                      |-> designationDateForSuspendedStocks.value,
         endKeyword                                             |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesBatchDataMessage ==
    [ messageSequenceNumber                                  |-> [i \in 1 .. 8 |-> 0],
      totalNumberOfInstrumentsOfTheContract                  |-> [i \in 1 .. 6 |-> 0],
      businessDate                                           |-> [i \in 1 .. 8 |-> 0],
      isinCode                                               |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue                            |-> [i \in 1 .. 6 |-> 0],
      futuresOptionsTypeCode                                 |-> [i \in 1 .. 1 |-> 0],
      productId                                              |-> [i \in 1 .. 11 |-> 0],
      abbreviatedIssueCode                                   |-> [i \in 1 .. 9 |-> 0],
      issueName                                              |-> [i \in 1 .. 80 |-> 0],
      abbreviatedIssueName                                   |-> [i \in 1 .. 40 |-> 0],
      englishIssueName                                       |-> [i \in 1 .. 80 |-> 0],
      abbreviatedIssueNameInEn                               |-> [i \in 1 .. 40 |-> 0],
      marketOperationProductId                               |-> [i \in 1 .. 3 |-> 0],
      listingDate                                            |-> [i \in 1 .. 8 |-> 0],
      delistingDate                                          |-> [i \in 1 .. 8 |-> 0],
      spreadTypeCode                                         |-> [i \in 1 .. 1 |-> 0],
      paymentMethods                                         |-> [i \in 1 .. 1 |-> 0],
      directionOfPriceLimitExpansionTypeCode                 |-> [i \in 1 .. 1 |-> 0],
      finalStageOfPriceLimitExpansion                        |-> [i \in 1 .. 3 |-> 0],
      upperPriceLimit1StStage                                |-> [i \in 1 .. 11 |-> 0],
      upperPriceLimit2NdStage                                |-> [i \in 1 .. 11 |-> 0],
      upperPriceLimit3RdStage                                |-> [i \in 1 .. 11 |-> 0],
      lowerPriceLimit1StStage                                |-> [i \in 1 .. 11 |-> 0],
      lowerPriceLimit2NdStage                                |-> [i \in 1 .. 11 |-> 0],
      lowerPriceLimit3RdStage                                |-> [i \in 1 .. 11 |-> 0],
      basePrice                                              |-> [i \in 1 .. 11 |-> 0],
      underlyingAssetId                                      |-> [i \in 1 .. 3 |-> 0],
      rightsExecutionTypeCode                                |-> [i \in 1 .. 1 |-> 0],
      spreadCompositionCode                                  |-> [i \in 1 .. 2 |-> 0],
      spreadIssueIsin1                                       |-> [i \in 1 .. 12 |-> 0],
      spreadIssueIsin2                                       |-> [i \in 1 .. 12 |-> 0],
      lastTradingDate                                        |-> [i \in 1 .. 8 |-> 0],
      lastPaymentDate                                        |-> [i \in 1 .. 8 |-> 0],
      sequenceNumberForDeliveryMonth                         |-> [i \in 1 .. 3 |-> 0],
      expirationDate                                         |-> [i \in 1 .. 8 |-> 0],
      exercisePrice                                          |-> [i \in 1 .. 18 |-> 0],
      basePriceAdjustmentTypeCode                            |-> [i \in 1 .. 1 |-> 0],
      tradingUnit                                            |-> [i \in 1 .. 22 |-> 0],
      tradingMultiplier                                      |-> [i \in 1 .. 22 |-> 0],
      typeOfLiquidityProvidingLp                             |-> [i \in 1 .. 1 |-> 0],
      listingTypeCode                                        |-> [i \in 1 .. 1 |-> 0],
      atm                                                    |-> [i \in 1 .. 11 |-> 0],
      adjustmentReasonCode                                   |-> [i \in 1 .. 2 |-> 0],
      isinOfUnderlyingAsset                                  |-> [i \in 1 .. 12 |-> 0],
      closingPriceOfUnderlyingAsset                          |-> [i \in 1 .. 11 |-> 0],
      remainingDays                                          |-> [i \in 1 .. 8 |-> 0],
      adjustedBasePrice                                      |-> [i \in 1 .. 18 |-> 0],
      basePriceTypeCode                                      |-> [i \in 1 .. 2 |-> 0],
      basePriceForTradingTypeCode                            |-> [i \in 1 .. 1 |-> 0],
      previousDaysAdjustedClosingPrice                       |-> [i \in 1 .. 18 |-> 0],
      blockTradingTypeCode                                   |-> [i \in 1 .. 1 |-> 0],
      previousDaysBpmm                                       |-> [i \in 1 .. 23 |-> 0],
      basePriceOfClearingMarginsTypeCode                     |-> [i \in 1 .. 2 |-> 0],
      theoreticalSettlementPrice                             |-> [i \in 1 .. 16 |-> 0],
      baseTheoreticalPrice                                   |-> [i \in 1 .. 16 |-> 0],
      previousDaysSettlementPrice                            |-> [i \in 1 .. 18 |-> 0],
      tradingHalt                                            |-> [i \in 1 .. 1 |-> 0],
      futuresCircuitBreakersUpperLimitPrice                  |-> [i \in 1 .. 11 |-> 0],
      futuresCircuitBreakersLowerLimitPrice                  |-> [i \in 1 .. 11 |-> 0],
      exercisePriceForDisplayingNotForTrading                |-> [i \in 1 .. 18 |-> 0],
      atmTypeCode                                            |-> [i \in 1 .. 1 |-> 0],
      lastTradingDay                                         |-> [i \in 1 .. 1 |-> 0],
      dividendValueForSettlementPrice                        |-> [i \in 1 .. 16 |-> 0],
      yesterdaysClosingPrice                                 |-> [i \in 1 .. 11 |-> 0],
      yesterdaysClosingPriceTypeCode                         |-> [i \in 1 .. 1 |-> 0],
      previousDaysOpeningPrice                               |-> [i \in 1 .. 11 |-> 0],
      previousDaysHighPrice                                  |-> [i \in 1 .. 11 |-> 0],
      previousDaysLowPrice                                   |-> [i \in 1 .. 11 |-> 0],
      theFirstTradingDate                                    |-> [i \in 1 .. 8 |-> 0],
      theLastTradingTime                                     |-> [i \in 1 .. 9 |-> 0],
      settlementPriceTypeCode                                |-> [i \in 1 .. 2 |-> 0],
      disparateRatio                                         |-> [i \in 1 .. 13 |-> 0],
      previousDaysOpenInterest                               |-> [i \in 1 .. 12 |-> 0],
      previousDaysBestAsk                                    |-> [i \in 1 .. 11 |-> 0],
      previousDaysBestBid                                    |-> [i \in 1 .. 11 |-> 0],
      impliedVolatility                                      |-> [i \in 1 .. 11 |-> 0],
      theHighestPremiumOfTheLifetime                         |-> [i \in 1 .. 11 |-> 0],
      theLowestPremiumOfTheLifetime                          |-> [i \in 1 .. 11 |-> 0],
      theHighestPremiumInAYear                               |-> [i \in 1 .. 11 |-> 0],
      theLowestPremiumInAYear                                |-> [i \in 1 .. 11 |-> 0],
      theDateOfTheHighestPremiumOfTheLifetime                |-> [i \in 1 .. 8 |-> 0],
      theDateOfTheLowestPremiumOfTheLifetime                 |-> [i \in 1 .. 8 |-> 0],
      theDateOfTheHighestPremiumInAYear                      |-> [i \in 1 .. 8 |-> 0],
      theDateOfTheLowestPremiumInAYear                       |-> [i \in 1 .. 8 |-> 0],
      numberOfListingDaysPerYear                             |-> [i \in 1 .. 8 |-> 0],
      numberOfTradingDaysPerMonth                            |-> [i \in 1 .. 8 |-> 0],
      numberOfTradingDaysPerYear                             |-> [i \in 1 .. 8 |-> 0],
      numberOfPreviousDaysTrading                            |-> [i \in 1 .. 15 |-> 0],
      yesterdaysAccumulatedTradingAmount                     |-> [i \in 1 .. 12 |-> 0],
      yesterdaysAccumulatedTradingValue                      |-> [i \in 1 .. 22 |-> 0],
      previousDaysTotalAccumulatedTradingVolume              |-> [i \in 1 .. 15 |-> 0],
      previousDaysTotalAccumulatedTradingValue               |-> [i \in 1 .. 22 |-> 0],
      interestRate                                           |-> [i \in 1 .. 11 |-> 0],
      openInterestLimitQuantity                              |-> [i \in 1 .. 15 |-> 0],
      underlyingAssetProductId                               |-> [i \in 1 .. 4 |-> 0],
      offsetRateOfAssetGroup                                 |-> [i \in 1 .. 11 |-> 0],
      limitOrderPermissionTypeCode                           |-> [i \in 1 .. 5 |-> 0],
      marketPriceOrderPermissionTypeCode                     |-> [i \in 1 .. 5 |-> 0],
      conditionedOrderPermissionTypeCode                     |-> [i \in 1 .. 5 |-> 0],
      bestFavorableOrderPermissionTypeCode                   |-> [i \in 1 .. 5 |-> 0],
      efpTradingItem                                         |-> [i \in 1 .. 1 |-> 0],
      flexTradingItem                                        |-> [i \in 1 .. 1 |-> 0],
      efpTradingVolume                                       |-> [i \in 1 .. 12 |-> 0],
      efpTradingValue                                        |-> [i \in 1 .. 22 |-> 0],
      marketHolidays                                         |-> [i \in 1 .. 1 |-> 0],
      limitationOfDynamicPrice                               |-> [i \in 1 .. 1 |-> 0],
      gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue |-> [i \in 1 .. 11 |-> 0],
      gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue |-> [i \in 1 .. 11 |-> 0],
      underlyingAssetMarketId                                |-> [i \in 1 .. 3 |-> 0],
      upperLimitQuantity                                     |-> [i \in 1 .. 23 |-> 0],
      lowerLimitQuantity                                     |-> [i \in 1 .. 23 |-> 0],
      upperLimitQuantityForBlockTrade                        |-> [i \in 1 .. 23 |-> 0],
      lowerLimitQuantityForBlockTrade                        |-> [i \in 1 .. 23 |-> 0],
      baseProductId                                          |-> [i \in 1 .. 11 |-> 0],
      subsidiaryProductId                                    |-> [i \in 1 .. 11 |-> 0],
      numberOfIssuesForBaseProduct                           |-> [i \in 1 .. 6 |-> 0],
      numberOfIssuesForSubsidiaryProduct                     |-> [i \in 1 .. 6 |-> 0],
      settlementWeek                                         |-> [i \in 1 .. 2 |-> 0],
      suspendedStocks                                        |-> [i \in 1 .. 1 |-> 0],
      designationDateForSuspendedStocks                      |-> [i \in 1 .. 8 |-> 0],
      endKeyword                                             |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Batch Data Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesBatchDataMessage ==
    { ZeroDerivativesBatchDataMessage }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.totalNumberOfInstrumentsOfTheContract = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.businessDate = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.futuresOptionsTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.productId = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.abbreviatedIssueCode = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.issueName = one] : one \in Sample(80) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.abbreviatedIssueName = one] : one \in Sample(40) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.englishIssueName = one] : one \in Sample(80) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.abbreviatedIssueNameInEn = one] : one \in Sample(40) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.marketOperationProductId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.listingDate = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.delistingDate = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.spreadTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.paymentMethods = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.directionOfPriceLimitExpansionTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.finalStageOfPriceLimitExpansion = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.upperPriceLimit1StStage = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.upperPriceLimit2NdStage = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.upperPriceLimit3RdStage = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.lowerPriceLimit1StStage = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.lowerPriceLimit2NdStage = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.lowerPriceLimit3RdStage = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.basePrice = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.underlyingAssetId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.rightsExecutionTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.spreadCompositionCode = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.spreadIssueIsin1 = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.spreadIssueIsin2 = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.lastTradingDate = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.lastPaymentDate = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.sequenceNumberForDeliveryMonth = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.expirationDate = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.exercisePrice = one] : one \in Sample(18) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.basePriceAdjustmentTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.tradingUnit = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.tradingMultiplier = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.typeOfLiquidityProvidingLp = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.listingTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.atm = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.adjustmentReasonCode = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.isinOfUnderlyingAsset = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.closingPriceOfUnderlyingAsset = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.remainingDays = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.adjustedBasePrice = one] : one \in Sample(18) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.basePriceTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.basePriceForTradingTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysAdjustedClosingPrice = one] : one \in Sample(18) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.blockTradingTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysBpmm = one] : one \in Sample(23) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.basePriceOfClearingMarginsTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theoreticalSettlementPrice = one] : one \in Sample(16) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.baseTheoreticalPrice = one] : one \in Sample(16) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysSettlementPrice = one] : one \in Sample(18) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.tradingHalt = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.futuresCircuitBreakersUpperLimitPrice = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.futuresCircuitBreakersLowerLimitPrice = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.exercisePriceForDisplayingNotForTrading = one] : one \in Sample(18) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.atmTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.lastTradingDay = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.dividendValueForSettlementPrice = one] : one \in Sample(16) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.yesterdaysClosingPrice = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.yesterdaysClosingPriceTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysOpeningPrice = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysHighPrice = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysLowPrice = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theFirstTradingDate = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theLastTradingTime = one] : one \in Sample(9) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.settlementPriceTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.disparateRatio = one] : one \in Sample(13) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysOpenInterest = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysBestAsk = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysBestBid = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.impliedVolatility = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theHighestPremiumOfTheLifetime = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theLowestPremiumOfTheLifetime = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theHighestPremiumInAYear = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theLowestPremiumInAYear = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theDateOfTheHighestPremiumOfTheLifetime = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theDateOfTheLowestPremiumOfTheLifetime = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theDateOfTheHighestPremiumInAYear = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.theDateOfTheLowestPremiumInAYear = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.numberOfListingDaysPerYear = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.numberOfTradingDaysPerMonth = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.numberOfTradingDaysPerYear = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.numberOfPreviousDaysTrading = one] : one \in Sample(15) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.yesterdaysAccumulatedTradingAmount = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.yesterdaysAccumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysTotalAccumulatedTradingVolume = one] : one \in Sample(15) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.previousDaysTotalAccumulatedTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.interestRate = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.openInterestLimitQuantity = one] : one \in Sample(15) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.underlyingAssetProductId = one] : one \in Sample(4) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.offsetRateOfAssetGroup = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.limitOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.marketPriceOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.conditionedOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.bestFavorableOrderPermissionTypeCode = one] : one \in Sample(5) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.efpTradingItem = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.flexTradingItem = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.efpTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.efpTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.marketHolidays = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.limitationOfDynamicPrice = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.underlyingAssetMarketId = one] : one \in Sample(3) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.upperLimitQuantity = one] : one \in Sample(23) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.lowerLimitQuantity = one] : one \in Sample(23) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.upperLimitQuantityForBlockTrade = one] : one \in Sample(23) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.lowerLimitQuantityForBlockTrade = one] : one \in Sample(23) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.baseProductId = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.subsidiaryProductId = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.numberOfIssuesForBaseProduct = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.numberOfIssuesForSubsidiaryProduct = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.settlementWeek = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.suspendedStocks = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.designationDateForSuspendedStocks = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesBatchDataMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Equity Derivatives Adjustment Details Message: 151 bytes                *)
(***************************************************************************)

EquityDerivativesAdjustmentDetailsMessage ==
    [ messageSequenceNumber                                          : Sample(8),
      businessDate                                                   : Sample(8),
      isinCode                                                       : Sample(12),
      denominatorCoefficientOfAdjustment                             : Sample(18),
      numeratorAdjustmentOfCoefficient                               : Sample(18),
      tradingMultiplierBeforeAdjustment                              : Sample(22),
      tradingMultiplierAfterAdjustmentEquityOptions10                : Sample(22),
      exercisePriceBeforeAdjustment                                  : Sample(18),
      exercisePriceAfterAdjustment                                   : Sample(18),
      adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted : Sample(6),
      endKeyword                                                     : Sample(1) ]

EncodeEquityDerivativesAdjustmentDetailsMessage(message) ==
    message.messageSequenceNumber
        \o message.businessDate
        \o message.isinCode
        \o message.denominatorCoefficientOfAdjustment
        \o message.numeratorAdjustmentOfCoefficient
        \o message.tradingMultiplierBeforeAdjustment
        \o message.tradingMultiplierAfterAdjustmentEquityOptions10
        \o message.exercisePriceBeforeAdjustment
        \o message.exercisePriceAfterAdjustment
        \o message.adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted
        \o message.endKeyword

DecodeEquityDerivativesAdjustmentDetailsMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET businessDate == ReadBytes(messageSequenceNumber.rest, 8) IN IF ~businessDate.ok THEN Fail ELSE
    LET isinCode == ReadBytes(businessDate.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET denominatorCoefficientOfAdjustment == ReadBytes(isinCode.rest, 18) IN IF ~denominatorCoefficientOfAdjustment.ok THEN Fail ELSE
    LET numeratorAdjustmentOfCoefficient == ReadBytes(denominatorCoefficientOfAdjustment.rest, 18) IN IF ~numeratorAdjustmentOfCoefficient.ok THEN Fail ELSE
    LET tradingMultiplierBeforeAdjustment == ReadBytes(numeratorAdjustmentOfCoefficient.rest, 22) IN IF ~tradingMultiplierBeforeAdjustment.ok THEN Fail ELSE
    LET tradingMultiplierAfterAdjustmentEquityOptions10 == ReadBytes(tradingMultiplierBeforeAdjustment.rest, 22) IN IF ~tradingMultiplierAfterAdjustmentEquityOptions10.ok THEN Fail ELSE
    LET exercisePriceBeforeAdjustment == ReadBytes(tradingMultiplierAfterAdjustmentEquityOptions10.rest, 18) IN IF ~exercisePriceBeforeAdjustment.ok THEN Fail ELSE
    LET exercisePriceAfterAdjustment == ReadBytes(exercisePriceBeforeAdjustment.rest, 18) IN IF ~exercisePriceAfterAdjustment.ok THEN Fail ELSE
    LET adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted == ReadBytes(exercisePriceAfterAdjustment.rest, 6) IN IF ~adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber                                          |-> messageSequenceNumber.value,
         businessDate                                                   |-> businessDate.value,
         isinCode                                                       |-> isinCode.value,
         denominatorCoefficientOfAdjustment                             |-> denominatorCoefficientOfAdjustment.value,
         numeratorAdjustmentOfCoefficient                               |-> numeratorAdjustmentOfCoefficient.value,
         tradingMultiplierBeforeAdjustment                              |-> tradingMultiplierBeforeAdjustment.value,
         tradingMultiplierAfterAdjustmentEquityOptions10                |-> tradingMultiplierAfterAdjustmentEquityOptions10.value,
         exercisePriceBeforeAdjustment                                  |-> exercisePriceBeforeAdjustment.value,
         exercisePriceAfterAdjustment                                   |-> exercisePriceAfterAdjustment.value,
         adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted |-> adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted.value,
         endKeyword                                                     |-> endKeyword.value ], endKeyword.rest)

ZeroEquityDerivativesAdjustmentDetailsMessage ==
    [ messageSequenceNumber                                          |-> [i \in 1 .. 8 |-> 0],
      businessDate                                                   |-> [i \in 1 .. 8 |-> 0],
      isinCode                                                       |-> [i \in 1 .. 12 |-> 0],
      denominatorCoefficientOfAdjustment                             |-> [i \in 1 .. 18 |-> 0],
      numeratorAdjustmentOfCoefficient                               |-> [i \in 1 .. 18 |-> 0],
      tradingMultiplierBeforeAdjustment                              |-> [i \in 1 .. 22 |-> 0],
      tradingMultiplierAfterAdjustmentEquityOptions10                |-> [i \in 1 .. 22 |-> 0],
      exercisePriceBeforeAdjustment                                  |-> [i \in 1 .. 18 |-> 0],
      exercisePriceAfterAdjustment                                   |-> [i \in 1 .. 18 |-> 0],
      adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted |-> [i \in 1 .. 6 |-> 0],
      endKeyword                                                     |-> [i \in 1 .. 1 |-> 0] ]

(* Equity Derivatives Adjustment Details Message at zero, then each field in turn at the values it is checked at *)
CheckedEquityDerivativesAdjustmentDetailsMessage ==
    { ZeroEquityDerivativesAdjustmentDetailsMessage }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.businessDate = one] : one \in Sample(8) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.denominatorCoefficientOfAdjustment = one] : one \in Sample(18) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.numeratorAdjustmentOfCoefficient = one] : one \in Sample(18) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.tradingMultiplierBeforeAdjustment = one] : one \in Sample(22) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.tradingMultiplierAfterAdjustmentEquityOptions10 = one] : one \in Sample(22) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.exercisePriceBeforeAdjustment = one] : one \in Sample(18) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.exercisePriceAfterAdjustment = one] : one \in Sample(18) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted = one] : one \in Sample(6) }
        \cup { [ZeroEquityDerivativesAdjustmentDetailsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Commodity Futures Settlement Reference Ktb Message: 66 bytes            *)
(***************************************************************************)

CommodityFuturesSettlementReferenceKtbMessage ==
    [ messageSequenceNumber     : Sample(8),
      applicationDate           : Sample(8),
      underlyingAssetId         : Sample(3),
      ktbIsin                   : Sample(12),
      isinOfBaseIssueForPayment : Sample(12),
      conversionFactor          : Sample(22),
      endKeyword                : Sample(1) ]

EncodeCommodityFuturesSettlementReferenceKtbMessage(message) ==
    message.messageSequenceNumber
        \o message.applicationDate
        \o message.underlyingAssetId
        \o message.ktbIsin
        \o message.isinOfBaseIssueForPayment
        \o message.conversionFactor
        \o message.endKeyword

DecodeCommodityFuturesSettlementReferenceKtbMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET applicationDate == ReadBytes(messageSequenceNumber.rest, 8) IN IF ~applicationDate.ok THEN Fail ELSE
    LET underlyingAssetId == ReadBytes(applicationDate.rest, 3) IN IF ~underlyingAssetId.ok THEN Fail ELSE
    LET ktbIsin == ReadBytes(underlyingAssetId.rest, 12) IN IF ~ktbIsin.ok THEN Fail ELSE
    LET isinOfBaseIssueForPayment == ReadBytes(ktbIsin.rest, 12) IN IF ~isinOfBaseIssueForPayment.ok THEN Fail ELSE
    LET conversionFactor == ReadBytes(isinOfBaseIssueForPayment.rest, 22) IN IF ~conversionFactor.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(conversionFactor.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber     |-> messageSequenceNumber.value,
         applicationDate           |-> applicationDate.value,
         underlyingAssetId         |-> underlyingAssetId.value,
         ktbIsin                   |-> ktbIsin.value,
         isinOfBaseIssueForPayment |-> isinOfBaseIssueForPayment.value,
         conversionFactor          |-> conversionFactor.value,
         endKeyword                |-> endKeyword.value ], endKeyword.rest)

ZeroCommodityFuturesSettlementReferenceKtbMessage ==
    [ messageSequenceNumber     |-> [i \in 1 .. 8 |-> 0],
      applicationDate           |-> [i \in 1 .. 8 |-> 0],
      underlyingAssetId         |-> [i \in 1 .. 3 |-> 0],
      ktbIsin                   |-> [i \in 1 .. 12 |-> 0],
      isinOfBaseIssueForPayment |-> [i \in 1 .. 12 |-> 0],
      conversionFactor          |-> [i \in 1 .. 22 |-> 0],
      endKeyword                |-> [i \in 1 .. 1 |-> 0] ]

(* Commodity Futures Settlement Reference Ktb Message at zero, then each field in turn at the values it is checked at *)
CheckedCommodityFuturesSettlementReferenceKtbMessage ==
    { ZeroCommodityFuturesSettlementReferenceKtbMessage }
        \cup { [ZeroCommodityFuturesSettlementReferenceKtbMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroCommodityFuturesSettlementReferenceKtbMessage EXCEPT !.applicationDate = one] : one \in Sample(8) }
        \cup { [ZeroCommodityFuturesSettlementReferenceKtbMessage EXCEPT !.underlyingAssetId = one] : one \in Sample(3) }
        \cup { [ZeroCommodityFuturesSettlementReferenceKtbMessage EXCEPT !.ktbIsin = one] : one \in Sample(12) }
        \cup { [ZeroCommodityFuturesSettlementReferenceKtbMessage EXCEPT !.isinOfBaseIssueForPayment = one] : one \in Sample(12) }
        \cup { [ZeroCommodityFuturesSettlementReferenceKtbMessage EXCEPT !.conversionFactor = one] : one \in Sample(22) }
        \cup { [ZeroCommodityFuturesSettlementReferenceKtbMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Investor Activities Message: 161 bytes                      *)
(***************************************************************************)

DerivativesInvestorActivitiesMessage ==
    [ date                      : Sample(8),
      calculationTimeActivities : Sample(6),
      transactionStatusTypeCode : Sample(2),
      productId                 : Sample(11),
      futuresOptionsTypeCode    : Sample(1),
      investorCode              : Sample(4),
      bidTradingVolume          : Sample(10),
      askTradingVolume          : Sample(10),
      bidTradingValue           : Sample(22),
      askTradingValue           : Sample(22),
      spreadBidTradingVolume    : Sample(10),
      spreadAskTradingVolume    : Sample(10),
      spreadBidTradingValue     : Sample(22),
      spreadAskTradingValue     : Sample(22),
      endKeyword                : Sample(1) ]

EncodeDerivativesInvestorActivitiesMessage(message) ==
    message.date
        \o message.calculationTimeActivities
        \o message.transactionStatusTypeCode
        \o message.productId
        \o message.futuresOptionsTypeCode
        \o message.investorCode
        \o message.bidTradingVolume
        \o message.askTradingVolume
        \o message.bidTradingValue
        \o message.askTradingValue
        \o message.spreadBidTradingVolume
        \o message.spreadAskTradingVolume
        \o message.spreadBidTradingValue
        \o message.spreadAskTradingValue
        \o message.endKeyword

DecodeDerivativesInvestorActivitiesMessage(bytes) ==
    LET date == ReadBytes(bytes, 8) IN IF ~date.ok THEN Fail ELSE
    LET calculationTimeActivities == ReadBytes(date.rest, 6) IN IF ~calculationTimeActivities.ok THEN Fail ELSE
    LET transactionStatusTypeCode == ReadBytes(calculationTimeActivities.rest, 2) IN IF ~transactionStatusTypeCode.ok THEN Fail ELSE
    LET productId == ReadBytes(transactionStatusTypeCode.rest, 11) IN IF ~productId.ok THEN Fail ELSE
    LET futuresOptionsTypeCode == ReadBytes(productId.rest, 1) IN IF ~futuresOptionsTypeCode.ok THEN Fail ELSE
    LET investorCode == ReadBytes(futuresOptionsTypeCode.rest, 4) IN IF ~investorCode.ok THEN Fail ELSE
    LET bidTradingVolume == ReadBytes(investorCode.rest, 10) IN IF ~bidTradingVolume.ok THEN Fail ELSE
    LET askTradingVolume == ReadBytes(bidTradingVolume.rest, 10) IN IF ~askTradingVolume.ok THEN Fail ELSE
    LET bidTradingValue == ReadBytes(askTradingVolume.rest, 22) IN IF ~bidTradingValue.ok THEN Fail ELSE
    LET askTradingValue == ReadBytes(bidTradingValue.rest, 22) IN IF ~askTradingValue.ok THEN Fail ELSE
    LET spreadBidTradingVolume == ReadBytes(askTradingValue.rest, 10) IN IF ~spreadBidTradingVolume.ok THEN Fail ELSE
    LET spreadAskTradingVolume == ReadBytes(spreadBidTradingVolume.rest, 10) IN IF ~spreadAskTradingVolume.ok THEN Fail ELSE
    LET spreadBidTradingValue == ReadBytes(spreadAskTradingVolume.rest, 22) IN IF ~spreadBidTradingValue.ok THEN Fail ELSE
    LET spreadAskTradingValue == ReadBytes(spreadBidTradingValue.rest, 22) IN IF ~spreadAskTradingValue.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(spreadAskTradingValue.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ date                      |-> date.value,
         calculationTimeActivities |-> calculationTimeActivities.value,
         transactionStatusTypeCode |-> transactionStatusTypeCode.value,
         productId                 |-> productId.value,
         futuresOptionsTypeCode    |-> futuresOptionsTypeCode.value,
         investorCode              |-> investorCode.value,
         bidTradingVolume          |-> bidTradingVolume.value,
         askTradingVolume          |-> askTradingVolume.value,
         bidTradingValue           |-> bidTradingValue.value,
         askTradingValue           |-> askTradingValue.value,
         spreadBidTradingVolume    |-> spreadBidTradingVolume.value,
         spreadAskTradingVolume    |-> spreadAskTradingVolume.value,
         spreadBidTradingValue     |-> spreadBidTradingValue.value,
         spreadAskTradingValue     |-> spreadAskTradingValue.value,
         endKeyword                |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesInvestorActivitiesMessage ==
    [ date                      |-> [i \in 1 .. 8 |-> 0],
      calculationTimeActivities |-> [i \in 1 .. 6 |-> 0],
      transactionStatusTypeCode |-> [i \in 1 .. 2 |-> 0],
      productId                 |-> [i \in 1 .. 11 |-> 0],
      futuresOptionsTypeCode    |-> [i \in 1 .. 1 |-> 0],
      investorCode              |-> [i \in 1 .. 4 |-> 0],
      bidTradingVolume          |-> [i \in 1 .. 10 |-> 0],
      askTradingVolume          |-> [i \in 1 .. 10 |-> 0],
      bidTradingValue           |-> [i \in 1 .. 22 |-> 0],
      askTradingValue           |-> [i \in 1 .. 22 |-> 0],
      spreadBidTradingVolume    |-> [i \in 1 .. 10 |-> 0],
      spreadAskTradingVolume    |-> [i \in 1 .. 10 |-> 0],
      spreadBidTradingValue     |-> [i \in 1 .. 22 |-> 0],
      spreadAskTradingValue     |-> [i \in 1 .. 22 |-> 0],
      endKeyword                |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Investor Activities Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesInvestorActivitiesMessage ==
    { ZeroDerivativesInvestorActivitiesMessage }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.calculationTimeActivities = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.transactionStatusTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.productId = one] : one \in Sample(11) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.futuresOptionsTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.investorCode = one] : one \in Sample(4) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.bidTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.askTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.bidTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.askTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.spreadBidTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.spreadAskTradingVolume = one] : one \in Sample(10) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.spreadBidTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.spreadAskTradingValue = one] : one \in Sample(22) }
        \cup { [ZeroDerivativesInvestorActivitiesMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Derivatives Open Interest Message: 39 bytes                             *)
(***************************************************************************)

DerivativesOpenInterestMessage ==
    [ isinCode                    : Sample(12),
      aDesignatedNumberForAnIssue : Sample(6),
      openInterestTypeCode        : Sample(2),
      tradingDate                 : Sample(8),
      openInterest                : Sample(10),
      endKeyword                  : Sample(1) ]

EncodeDerivativesOpenInterestMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.openInterestTypeCode
        \o message.tradingDate
        \o message.openInterest
        \o message.endKeyword

DecodeDerivativesOpenInterestMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET openInterestTypeCode == ReadBytes(aDesignatedNumberForAnIssue.rest, 2) IN IF ~openInterestTypeCode.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(openInterestTypeCode.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET openInterest == ReadBytes(tradingDate.rest, 10) IN IF ~openInterest.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(openInterest.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                    |-> isinCode.value,
         aDesignatedNumberForAnIssue |-> aDesignatedNumberForAnIssue.value,
         openInterestTypeCode        |-> openInterestTypeCode.value,
         tradingDate                 |-> tradingDate.value,
         openInterest                |-> openInterest.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroDerivativesOpenInterestMessage ==
    [ isinCode                    |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue |-> [i \in 1 .. 6 |-> 0],
      openInterestTypeCode        |-> [i \in 1 .. 2 |-> 0],
      tradingDate                 |-> [i \in 1 .. 8 |-> 0],
      openInterest                |-> [i \in 1 .. 10 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Derivatives Open Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedDerivativesOpenInterestMessage ==
    { ZeroDerivativesOpenInterestMessage }
        \cup { [ZeroDerivativesOpenInterestMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroDerivativesOpenInterestMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroDerivativesOpenInterestMessage EXCEPT !.openInterestTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroDerivativesOpenInterestMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroDerivativesOpenInterestMessage EXCEPT !.openInterest = one] : one \in Sample(10) }
        \cup { [ZeroDerivativesOpenInterestMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Futures Settled Price Message: 58 bytes                                 *)
(***************************************************************************)

FuturesSettledPriceMessage ==
    [ isinCode                    : Sample(12),
      aDesignatedNumberForAnIssue : Sample(6),
      settlementPrice             : Sample(18),
      settlementPriceTypeCode     : Sample(2),
      theLastSettlementPrice      : Sample(18),
      lastSettlementPriceTypeCode : Sample(1),
      endKeyword                  : Sample(1) ]

EncodeFuturesSettledPriceMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.settlementPrice
        \o message.settlementPriceTypeCode
        \o message.theLastSettlementPrice
        \o message.lastSettlementPriceTypeCode
        \o message.endKeyword

DecodeFuturesSettledPriceMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET settlementPrice == ReadBytes(aDesignatedNumberForAnIssue.rest, 18) IN IF ~settlementPrice.ok THEN Fail ELSE
    LET settlementPriceTypeCode == ReadBytes(settlementPrice.rest, 2) IN IF ~settlementPriceTypeCode.ok THEN Fail ELSE
    LET theLastSettlementPrice == ReadBytes(settlementPriceTypeCode.rest, 18) IN IF ~theLastSettlementPrice.ok THEN Fail ELSE
    LET lastSettlementPriceTypeCode == ReadBytes(theLastSettlementPrice.rest, 1) IN IF ~lastSettlementPriceTypeCode.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(lastSettlementPriceTypeCode.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                    |-> isinCode.value,
         aDesignatedNumberForAnIssue |-> aDesignatedNumberForAnIssue.value,
         settlementPrice             |-> settlementPrice.value,
         settlementPriceTypeCode     |-> settlementPriceTypeCode.value,
         theLastSettlementPrice      |-> theLastSettlementPrice.value,
         lastSettlementPriceTypeCode |-> lastSettlementPriceTypeCode.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroFuturesSettledPriceMessage ==
    [ isinCode                    |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue |-> [i \in 1 .. 6 |-> 0],
      settlementPrice             |-> [i \in 1 .. 18 |-> 0],
      settlementPriceTypeCode     |-> [i \in 1 .. 2 |-> 0],
      theLastSettlementPrice      |-> [i \in 1 .. 18 |-> 0],
      lastSettlementPriceTypeCode |-> [i \in 1 .. 1 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Futures Settled Price Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesSettledPriceMessage ==
    { ZeroFuturesSettledPriceMessage }
        \cup { [ZeroFuturesSettledPriceMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroFuturesSettledPriceMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroFuturesSettledPriceMessage EXCEPT !.settlementPrice = one] : one \in Sample(18) }
        \cup { [ZeroFuturesSettledPriceMessage EXCEPT !.settlementPriceTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroFuturesSettledPriceMessage EXCEPT !.theLastSettlementPrice = one] : one \in Sample(18) }
        \cup { [ZeroFuturesSettledPriceMessage EXCEPT !.lastSettlementPriceTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroFuturesSettledPriceMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Options Base Price Of Clearing Margins Message: 58 bytes                *)
(***************************************************************************)

OptionsBasePriceOfClearingMarginsMessage ==
    [ isinCode                                         : Sample(12),
      aDesignatedNumberForAnIssue                      : Sample(6),
      basePriceOfClearingMargins                       : Sample(18),
      basePriceOfClearingMarginsTypeCode               : Sample(2),
      settlementPriceAfterExercisingAnOption           : Sample(18),
      typeCodeOfSettlementPriceAfterExercisingAnOption : Sample(1),
      endKeyword                                       : Sample(1) ]

EncodeOptionsBasePriceOfClearingMarginsMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.basePriceOfClearingMargins
        \o message.basePriceOfClearingMarginsTypeCode
        \o message.settlementPriceAfterExercisingAnOption
        \o message.typeCodeOfSettlementPriceAfterExercisingAnOption
        \o message.endKeyword

DecodeOptionsBasePriceOfClearingMarginsMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET basePriceOfClearingMargins == ReadBytes(aDesignatedNumberForAnIssue.rest, 18) IN IF ~basePriceOfClearingMargins.ok THEN Fail ELSE
    LET basePriceOfClearingMarginsTypeCode == ReadBytes(basePriceOfClearingMargins.rest, 2) IN IF ~basePriceOfClearingMarginsTypeCode.ok THEN Fail ELSE
    LET settlementPriceAfterExercisingAnOption == ReadBytes(basePriceOfClearingMarginsTypeCode.rest, 18) IN IF ~settlementPriceAfterExercisingAnOption.ok THEN Fail ELSE
    LET typeCodeOfSettlementPriceAfterExercisingAnOption == ReadBytes(settlementPriceAfterExercisingAnOption.rest, 1) IN IF ~typeCodeOfSettlementPriceAfterExercisingAnOption.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(typeCodeOfSettlementPriceAfterExercisingAnOption.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                                         |-> isinCode.value,
         aDesignatedNumberForAnIssue                      |-> aDesignatedNumberForAnIssue.value,
         basePriceOfClearingMargins                       |-> basePriceOfClearingMargins.value,
         basePriceOfClearingMarginsTypeCode               |-> basePriceOfClearingMarginsTypeCode.value,
         settlementPriceAfterExercisingAnOption           |-> settlementPriceAfterExercisingAnOption.value,
         typeCodeOfSettlementPriceAfterExercisingAnOption |-> typeCodeOfSettlementPriceAfterExercisingAnOption.value,
         endKeyword                                       |-> endKeyword.value ], endKeyword.rest)

ZeroOptionsBasePriceOfClearingMarginsMessage ==
    [ isinCode                                         |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue                      |-> [i \in 1 .. 6 |-> 0],
      basePriceOfClearingMargins                       |-> [i \in 1 .. 18 |-> 0],
      basePriceOfClearingMarginsTypeCode               |-> [i \in 1 .. 2 |-> 0],
      settlementPriceAfterExercisingAnOption           |-> [i \in 1 .. 18 |-> 0],
      typeCodeOfSettlementPriceAfterExercisingAnOption |-> [i \in 1 .. 1 |-> 0],
      endKeyword                                       |-> [i \in 1 .. 1 |-> 0] ]

(* Options Base Price Of Clearing Margins Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsBasePriceOfClearingMarginsMessage ==
    { ZeroOptionsBasePriceOfClearingMarginsMessage }
        \cup { [ZeroOptionsBasePriceOfClearingMarginsMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroOptionsBasePriceOfClearingMarginsMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroOptionsBasePriceOfClearingMarginsMessage EXCEPT !.basePriceOfClearingMargins = one] : one \in Sample(18) }
        \cup { [ZeroOptionsBasePriceOfClearingMarginsMessage EXCEPT !.basePriceOfClearingMarginsTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroOptionsBasePriceOfClearingMarginsMessage EXCEPT !.settlementPriceAfterExercisingAnOption = one] : one \in Sample(18) }
        \cup { [ZeroOptionsBasePriceOfClearingMarginsMessage EXCEPT !.typeCodeOfSettlementPriceAfterExercisingAnOption = one] : one \in Sample(1) }
        \cup { [ZeroOptionsBasePriceOfClearingMarginsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Options Implied Volatility Message: 45 bytes                            *)
(***************************************************************************)

OptionsImpliedVolatilityMessage ==
    [ callAveragedImpliedVolatility   : Sample(11),
      putAveragedImpliedVolatility    : Sample(11),
      representativeImpliedVolatility : Sample(11),
      historicalVolatility90Days      : Sample(11),
      endKeyword                      : Sample(1) ]

EncodeOptionsImpliedVolatilityMessage(message) ==
    message.callAveragedImpliedVolatility
        \o message.putAveragedImpliedVolatility
        \o message.representativeImpliedVolatility
        \o message.historicalVolatility90Days
        \o message.endKeyword

DecodeOptionsImpliedVolatilityMessage(bytes) ==
    LET callAveragedImpliedVolatility == ReadBytes(bytes, 11) IN IF ~callAveragedImpliedVolatility.ok THEN Fail ELSE
    LET putAveragedImpliedVolatility == ReadBytes(callAveragedImpliedVolatility.rest, 11) IN IF ~putAveragedImpliedVolatility.ok THEN Fail ELSE
    LET representativeImpliedVolatility == ReadBytes(putAveragedImpliedVolatility.rest, 11) IN IF ~representativeImpliedVolatility.ok THEN Fail ELSE
    LET historicalVolatility90Days == ReadBytes(representativeImpliedVolatility.rest, 11) IN IF ~historicalVolatility90Days.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(historicalVolatility90Days.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ callAveragedImpliedVolatility   |-> callAveragedImpliedVolatility.value,
         putAveragedImpliedVolatility    |-> putAveragedImpliedVolatility.value,
         representativeImpliedVolatility |-> representativeImpliedVolatility.value,
         historicalVolatility90Days      |-> historicalVolatility90Days.value,
         endKeyword                      |-> endKeyword.value ], endKeyword.rest)

ZeroOptionsImpliedVolatilityMessage ==
    [ callAveragedImpliedVolatility   |-> [i \in 1 .. 11 |-> 0],
      putAveragedImpliedVolatility    |-> [i \in 1 .. 11 |-> 0],
      representativeImpliedVolatility |-> [i \in 1 .. 11 |-> 0],
      historicalVolatility90Days      |-> [i \in 1 .. 11 |-> 0],
      endKeyword                      |-> [i \in 1 .. 1 |-> 0] ]

(* Options Implied Volatility Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsImpliedVolatilityMessage ==
    { ZeroOptionsImpliedVolatilityMessage }
        \cup { [ZeroOptionsImpliedVolatilityMessage EXCEPT !.callAveragedImpliedVolatility = one] : one \in Sample(11) }
        \cup { [ZeroOptionsImpliedVolatilityMessage EXCEPT !.putAveragedImpliedVolatility = one] : one \in Sample(11) }
        \cup { [ZeroOptionsImpliedVolatilityMessage EXCEPT !.representativeImpliedVolatility = one] : one \in Sample(11) }
        \cup { [ZeroOptionsImpliedVolatilityMessage EXCEPT !.historicalVolatility90Days = one] : one \in Sample(11) }
        \cup { [ZeroOptionsImpliedVolatilityMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Options Sensitivity Message: 140 bytes                                  *)
(***************************************************************************)

OptionsSensitivityMessage ==
    [ isinCode                    : Sample(12),
      aDesignatedNumberForAnIssue : Sample(6),
      calculatingDate             : Sample(8),
      calculationTimeSensitivity  : Sample(9),
      impliedVolatilityTypeCode   : Sample(1),
      underlyingAssetId           : Sample(3),
      sensitivityDelta            : Sample(20),
      sensitivityTheta            : Sample(20),
      sensitivityVega             : Sample(20),
      sensitivityGamma            : Sample(20),
      sensitivityRho              : Sample(20),
      endKeyword                  : Sample(1) ]

EncodeOptionsSensitivityMessage(message) ==
    message.isinCode
        \o message.aDesignatedNumberForAnIssue
        \o message.calculatingDate
        \o message.calculationTimeSensitivity
        \o message.impliedVolatilityTypeCode
        \o message.underlyingAssetId
        \o message.sensitivityDelta
        \o message.sensitivityTheta
        \o message.sensitivityVega
        \o message.sensitivityGamma
        \o message.sensitivityRho
        \o message.endKeyword

DecodeOptionsSensitivityMessage(bytes) ==
    LET isinCode == ReadBytes(bytes, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET aDesignatedNumberForAnIssue == ReadBytes(isinCode.rest, 6) IN IF ~aDesignatedNumberForAnIssue.ok THEN Fail ELSE
    LET calculatingDate == ReadBytes(aDesignatedNumberForAnIssue.rest, 8) IN IF ~calculatingDate.ok THEN Fail ELSE
    LET calculationTimeSensitivity == ReadBytes(calculatingDate.rest, 9) IN IF ~calculationTimeSensitivity.ok THEN Fail ELSE
    LET impliedVolatilityTypeCode == ReadBytes(calculationTimeSensitivity.rest, 1) IN IF ~impliedVolatilityTypeCode.ok THEN Fail ELSE
    LET underlyingAssetId == ReadBytes(impliedVolatilityTypeCode.rest, 3) IN IF ~underlyingAssetId.ok THEN Fail ELSE
    LET sensitivityDelta == ReadBytes(underlyingAssetId.rest, 20) IN IF ~sensitivityDelta.ok THEN Fail ELSE
    LET sensitivityTheta == ReadBytes(sensitivityDelta.rest, 20) IN IF ~sensitivityTheta.ok THEN Fail ELSE
    LET sensitivityVega == ReadBytes(sensitivityTheta.rest, 20) IN IF ~sensitivityVega.ok THEN Fail ELSE
    LET sensitivityGamma == ReadBytes(sensitivityVega.rest, 20) IN IF ~sensitivityGamma.ok THEN Fail ELSE
    LET sensitivityRho == ReadBytes(sensitivityGamma.rest, 20) IN IF ~sensitivityRho.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(sensitivityRho.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinCode                    |-> isinCode.value,
         aDesignatedNumberForAnIssue |-> aDesignatedNumberForAnIssue.value,
         calculatingDate             |-> calculatingDate.value,
         calculationTimeSensitivity  |-> calculationTimeSensitivity.value,
         impliedVolatilityTypeCode   |-> impliedVolatilityTypeCode.value,
         underlyingAssetId           |-> underlyingAssetId.value,
         sensitivityDelta            |-> sensitivityDelta.value,
         sensitivityTheta            |-> sensitivityTheta.value,
         sensitivityVega             |-> sensitivityVega.value,
         sensitivityGamma            |-> sensitivityGamma.value,
         sensitivityRho              |-> sensitivityRho.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroOptionsSensitivityMessage ==
    [ isinCode                    |-> [i \in 1 .. 12 |-> 0],
      aDesignatedNumberForAnIssue |-> [i \in 1 .. 6 |-> 0],
      calculatingDate             |-> [i \in 1 .. 8 |-> 0],
      calculationTimeSensitivity  |-> [i \in 1 .. 9 |-> 0],
      impliedVolatilityTypeCode   |-> [i \in 1 .. 1 |-> 0],
      underlyingAssetId           |-> [i \in 1 .. 3 |-> 0],
      sensitivityDelta            |-> [i \in 1 .. 20 |-> 0],
      sensitivityTheta            |-> [i \in 1 .. 20 |-> 0],
      sensitivityVega             |-> [i \in 1 .. 20 |-> 0],
      sensitivityGamma            |-> [i \in 1 .. 20 |-> 0],
      sensitivityRho              |-> [i \in 1 .. 20 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Options Sensitivity Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionsSensitivityMessage ==
    { ZeroOptionsSensitivityMessage }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.aDesignatedNumberForAnIssue = one] : one \in Sample(6) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.calculatingDate = one] : one \in Sample(8) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.calculationTimeSensitivity = one] : one \in Sample(9) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.impliedVolatilityTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.underlyingAssetId = one] : one \in Sample(3) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.sensitivityDelta = one] : one \in Sample(20) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.sensitivityTheta = one] : one \in Sample(20) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.sensitivityVega = one] : one \in Sample(20) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.sensitivityGamma = one] : one \in Sample(20) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.sensitivityRho = one] : one \in Sample(20) }
        \cup { [ZeroOptionsSensitivityMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Commodity Futures Spot Settlement Reference Message: 55 bytes           *)
(***************************************************************************)

CommodityFuturesSpotSettlementReferenceMessage ==
    [ bisAnnouncementDate         : Sample(8),
      bisAnnouncementTime         : Sample(6),
      underlyingAssetId           : Sample(3),
      bisYieldRatio               : Sample(9),
      isinOfBaseIssueForPayment   : Sample(12),
      ktbIsin                     : Sample(12),
      bisTimeOfInputtingYieldRate : Sample(4),
      endKeyword                  : Sample(1) ]

EncodeCommodityFuturesSpotSettlementReferenceMessage(message) ==
    message.bisAnnouncementDate
        \o message.bisAnnouncementTime
        \o message.underlyingAssetId
        \o message.bisYieldRatio
        \o message.isinOfBaseIssueForPayment
        \o message.ktbIsin
        \o message.bisTimeOfInputtingYieldRate
        \o message.endKeyword

DecodeCommodityFuturesSpotSettlementReferenceMessage(bytes) ==
    LET bisAnnouncementDate == ReadBytes(bytes, 8) IN IF ~bisAnnouncementDate.ok THEN Fail ELSE
    LET bisAnnouncementTime == ReadBytes(bisAnnouncementDate.rest, 6) IN IF ~bisAnnouncementTime.ok THEN Fail ELSE
    LET underlyingAssetId == ReadBytes(bisAnnouncementTime.rest, 3) IN IF ~underlyingAssetId.ok THEN Fail ELSE
    LET bisYieldRatio == ReadBytes(underlyingAssetId.rest, 9) IN IF ~bisYieldRatio.ok THEN Fail ELSE
    LET isinOfBaseIssueForPayment == ReadBytes(bisYieldRatio.rest, 12) IN IF ~isinOfBaseIssueForPayment.ok THEN Fail ELSE
    LET ktbIsin == ReadBytes(isinOfBaseIssueForPayment.rest, 12) IN IF ~ktbIsin.ok THEN Fail ELSE
    LET bisTimeOfInputtingYieldRate == ReadBytes(ktbIsin.rest, 4) IN IF ~bisTimeOfInputtingYieldRate.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(bisTimeOfInputtingYieldRate.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ bisAnnouncementDate         |-> bisAnnouncementDate.value,
         bisAnnouncementTime         |-> bisAnnouncementTime.value,
         underlyingAssetId           |-> underlyingAssetId.value,
         bisYieldRatio               |-> bisYieldRatio.value,
         isinOfBaseIssueForPayment   |-> isinOfBaseIssueForPayment.value,
         ktbIsin                     |-> ktbIsin.value,
         bisTimeOfInputtingYieldRate |-> bisTimeOfInputtingYieldRate.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroCommodityFuturesSpotSettlementReferenceMessage ==
    [ bisAnnouncementDate         |-> [i \in 1 .. 8 |-> 0],
      bisAnnouncementTime         |-> [i \in 1 .. 6 |-> 0],
      underlyingAssetId           |-> [i \in 1 .. 3 |-> 0],
      bisYieldRatio               |-> [i \in 1 .. 9 |-> 0],
      isinOfBaseIssueForPayment   |-> [i \in 1 .. 12 |-> 0],
      ktbIsin                     |-> [i \in 1 .. 12 |-> 0],
      bisTimeOfInputtingYieldRate |-> [i \in 1 .. 4 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Commodity Futures Spot Settlement Reference Message at zero, then each field in turn at the values it is checked at *)
CheckedCommodityFuturesSpotSettlementReferenceMessage ==
    { ZeroCommodityFuturesSpotSettlementReferenceMessage }
        \cup { [ZeroCommodityFuturesSpotSettlementReferenceMessage EXCEPT !.bisAnnouncementDate = one] : one \in Sample(8) }
        \cup { [ZeroCommodityFuturesSpotSettlementReferenceMessage EXCEPT !.bisAnnouncementTime = one] : one \in Sample(6) }
        \cup { [ZeroCommodityFuturesSpotSettlementReferenceMessage EXCEPT !.underlyingAssetId = one] : one \in Sample(3) }
        \cup { [ZeroCommodityFuturesSpotSettlementReferenceMessage EXCEPT !.bisYieldRatio = one] : one \in Sample(9) }
        \cup { [ZeroCommodityFuturesSpotSettlementReferenceMessage EXCEPT !.isinOfBaseIssueForPayment = one] : one \in Sample(12) }
        \cup { [ZeroCommodityFuturesSpotSettlementReferenceMessage EXCEPT !.ktbIsin = one] : one \in Sample(12) }
        \cup { [ZeroCommodityFuturesSpotSettlementReferenceMessage EXCEPT !.bisTimeOfInputtingYieldRate = one] : one \in Sample(4) }
        \cup { [ZeroCommodityFuturesSpotSettlementReferenceMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Daily Disclosed Rfr Message: 82 bytes                                   *)
(***************************************************************************)

DailyDisclosedRfrMessage ==
    [ baseDate            : Sample(8),
      disclosureType      : Sample(2),
      disclosureDate      : Sample(14),
      rfr                 : Sample(9),
      indexedInterestRate : Sample(12),
      interestRate30Day   : Sample(12),
      interestRate90Day   : Sample(12),
      interestRate180Day  : Sample(12),
      endKeyword          : Sample(1) ]

EncodeDailyDisclosedRfrMessage(message) ==
    message.baseDate
        \o message.disclosureType
        \o message.disclosureDate
        \o message.rfr
        \o message.indexedInterestRate
        \o message.interestRate30Day
        \o message.interestRate90Day
        \o message.interestRate180Day
        \o message.endKeyword

DecodeDailyDisclosedRfrMessage(bytes) ==
    LET baseDate == ReadBytes(bytes, 8) IN IF ~baseDate.ok THEN Fail ELSE
    LET disclosureType == ReadBytes(baseDate.rest, 2) IN IF ~disclosureType.ok THEN Fail ELSE
    LET disclosureDate == ReadBytes(disclosureType.rest, 14) IN IF ~disclosureDate.ok THEN Fail ELSE
    LET rfr == ReadBytes(disclosureDate.rest, 9) IN IF ~rfr.ok THEN Fail ELSE
    LET indexedInterestRate == ReadBytes(rfr.rest, 12) IN IF ~indexedInterestRate.ok THEN Fail ELSE
    LET interestRate30Day == ReadBytes(indexedInterestRate.rest, 12) IN IF ~interestRate30Day.ok THEN Fail ELSE
    LET interestRate90Day == ReadBytes(interestRate30Day.rest, 12) IN IF ~interestRate90Day.ok THEN Fail ELSE
    LET interestRate180Day == ReadBytes(interestRate90Day.rest, 12) IN IF ~interestRate180Day.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(interestRate180Day.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ baseDate            |-> baseDate.value,
         disclosureType      |-> disclosureType.value,
         disclosureDate      |-> disclosureDate.value,
         rfr                 |-> rfr.value,
         indexedInterestRate |-> indexedInterestRate.value,
         interestRate30Day   |-> interestRate30Day.value,
         interestRate90Day   |-> interestRate90Day.value,
         interestRate180Day  |-> interestRate180Day.value,
         endKeyword          |-> endKeyword.value ], endKeyword.rest)

ZeroDailyDisclosedRfrMessage ==
    [ baseDate            |-> [i \in 1 .. 8 |-> 0],
      disclosureType      |-> [i \in 1 .. 2 |-> 0],
      disclosureDate      |-> [i \in 1 .. 14 |-> 0],
      rfr                 |-> [i \in 1 .. 9 |-> 0],
      indexedInterestRate |-> [i \in 1 .. 12 |-> 0],
      interestRate30Day   |-> [i \in 1 .. 12 |-> 0],
      interestRate90Day   |-> [i \in 1 .. 12 |-> 0],
      interestRate180Day  |-> [i \in 1 .. 12 |-> 0],
      endKeyword          |-> [i \in 1 .. 1 |-> 0] ]

(* Daily Disclosed Rfr Message at zero, then each field in turn at the values it is checked at *)
CheckedDailyDisclosedRfrMessage ==
    { ZeroDailyDisclosedRfrMessage }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.baseDate = one] : one \in Sample(8) }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.disclosureType = one] : one \in Sample(2) }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.disclosureDate = one] : one \in Sample(14) }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.rfr = one] : one \in Sample(9) }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.indexedInterestRate = one] : one \in Sample(12) }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.interestRate30Day = one] : one \in Sample(12) }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.interestRate90Day = one] : one \in Sample(12) }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.interestRate180Day = one] : one \in Sample(12) }
        \cup { [ZeroDailyDisclosedRfrMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Tr Code                                            *)
(***************************************************************************)

PollingDataMessageCode == <<73, 50, 48, 48, 48>>  \* "I2000"
DerivativesQuoteFiveLevelsMessageCode == <<66, 54, 48, 49, 70>>  \* "B601F"
DerivativesQuoteFiveLevelsMessageCode2 == <<66, 54, 48, 50, 70>>  \* "B602F"
DerivativesQuoteFiveLevelsMessageCode3 == <<66, 54, 48, 51, 70>>  \* "B603F"
DerivativesQuoteFiveLevelsMessageCode4 == <<66, 54, 48, 54, 70>>  \* "B606F"
DerivativesQuoteFiveLevelsMessageCode5 == <<66, 54, 48, 55, 70>>  \* "B607F"
DerivativesQuoteFiveLevelsMessageCode6 == <<66, 54, 48, 56, 70>>  \* "B608F"
DerivativesQuoteFiveLevelsMessageCode7 == <<66, 54, 48, 57, 70>>  \* "B609F"
DerivativesQuoteFiveLevelsMessageCode8 == <<66, 54, 49, 48, 70>>  \* "B610F"
DerivativesQuoteFiveLevelsMessageCode9 == <<66, 54, 49, 49, 70>>  \* "B611F"
DerivativesQuoteFiveLevelsMessageCode10 == <<66, 54, 49, 50, 70>>  \* "B612F"
DerivativesQuoteFiveLevelsMessageCode11 == <<66, 54, 49, 51, 70>>  \* "B613F"
DerivativesQuoteFiveLevelsMessageCode12 == <<66, 54, 49, 53, 70>>  \* "B615F"
DerivativesQuoteFiveLevelsMessageCode13 == <<66, 54, 49, 54, 70>>  \* "B616F"
DerivativesQuoteFiveLevelsMessageCode14 == <<66, 54, 49, 55, 70>>  \* "B617F"
DerivativesQuoteTenLevelsMessageCode == <<66, 54, 48, 52, 70>>  \* "B604F"
DerivativesQuoteTenLevelsMessageCode2 == <<66, 54, 48, 53, 70>>  \* "B605F"
DerivativesQuoteTenLevelsMessageCode3 == <<66, 54, 49, 56, 70>>  \* "B618F"
DerivativesSnapshotFiveLevelsMessageCode == <<66, 50, 48, 49, 70>>  \* "B201F"
DerivativesSnapshotFiveLevelsMessageCode2 == <<66, 50, 48, 50, 70>>  \* "B202F"
DerivativesSnapshotFiveLevelsMessageCode3 == <<66, 50, 48, 51, 70>>  \* "B203F"
DerivativesSnapshotFiveLevelsMessageCode4 == <<66, 50, 48, 54, 70>>  \* "B206F"
DerivativesSnapshotFiveLevelsMessageCode5 == <<66, 50, 48, 55, 70>>  \* "B207F"
DerivativesSnapshotFiveLevelsMessageCode6 == <<66, 50, 48, 56, 70>>  \* "B208F"
DerivativesSnapshotFiveLevelsMessageCode7 == <<66, 50, 48, 57, 70>>  \* "B209F"
DerivativesSnapshotFiveLevelsMessageCode8 == <<66, 50, 49, 48, 70>>  \* "B210F"
DerivativesSnapshotFiveLevelsMessageCode9 == <<66, 50, 49, 49, 70>>  \* "B211F"
DerivativesSnapshotFiveLevelsMessageCode10 == <<66, 50, 49, 50, 70>>  \* "B212F"
DerivativesSnapshotFiveLevelsMessageCode11 == <<66, 50, 49, 51, 70>>  \* "B213F"
DerivativesSnapshotFiveLevelsMessageCode12 == <<66, 50, 49, 53, 70>>  \* "B215F"
DerivativesSnapshotFiveLevelsMessageCode13 == <<66, 50, 49, 54, 70>>  \* "B216F"
DerivativesSnapshotFiveLevelsMessageCode14 == <<66, 50, 49, 55, 70>>  \* "B217F"
DerivativesSnapshotTenLevelsMessageCode == <<66, 50, 48, 52, 70>>  \* "B204F"
DerivativesSnapshotTenLevelsMessageCode2 == <<66, 50, 48, 53, 70>>  \* "B205F"
DerivativesSnapshotTenLevelsMessageCode3 == <<66, 50, 49, 56, 70>>  \* "B218F"
DerivativesOrderFilledMessageCode == <<65, 51, 48, 49, 70>>  \* "A301F"
DerivativesOrderFilledMessageCode2 == <<65, 51, 48, 50, 70>>  \* "A302F"
DerivativesOrderFilledMessageCode3 == <<65, 51, 48, 51, 70>>  \* "A303F"
DerivativesOrderFilledMessageCode4 == <<65, 51, 48, 52, 70>>  \* "A304F"
DerivativesOrderFilledMessageCode5 == <<65, 51, 48, 53, 70>>  \* "A305F"
DerivativesOrderFilledMessageCode6 == <<65, 51, 48, 54, 70>>  \* "A306F"
DerivativesOrderFilledMessageCode7 == <<65, 51, 48, 55, 70>>  \* "A307F"
DerivativesOrderFilledMessageCode8 == <<65, 51, 48, 56, 70>>  \* "A308F"
DerivativesOrderFilledMessageCode9 == <<65, 51, 48, 57, 70>>  \* "A309F"
DerivativesOrderFilledMessageCode10 == <<65, 51, 49, 48, 70>>  \* "A310F"
DerivativesOrderFilledMessageCode11 == <<65, 51, 49, 49, 70>>  \* "A311F"
DerivativesOrderFilledMessageCode12 == <<65, 51, 49, 50, 70>>  \* "A312F"
DerivativesOrderFilledMessageCode13 == <<65, 51, 49, 51, 70>>  \* "A313F"
DerivativesOrderFilledMessageCode14 == <<65, 51, 49, 53, 70>>  \* "A315F"
DerivativesOrderFilledMessageCode15 == <<65, 51, 49, 54, 70>>  \* "A316F"
DerivativesOrderFilledMessageCode16 == <<65, 51, 49, 55, 70>>  \* "A317F"
DerivativesOrderFilledMessageCode17 == <<65, 51, 49, 56, 70>>  \* "A318F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode == <<71, 55, 48, 49, 70>>  \* "G701F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode2 == <<71, 55, 48, 50, 70>>  \* "G702F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode3 == <<71, 55, 48, 51, 70>>  \* "G703F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode4 == <<71, 55, 48, 54, 70>>  \* "G706F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode5 == <<71, 55, 48, 55, 70>>  \* "G707F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode6 == <<71, 55, 48, 56, 70>>  \* "G708F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode7 == <<71, 55, 48, 57, 70>>  \* "G709F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode8 == <<71, 55, 49, 48, 70>>  \* "G710F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode9 == <<71, 55, 49, 49, 70>>  \* "G711F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode10 == <<71, 55, 49, 50, 70>>  \* "G712F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode11 == <<71, 55, 49, 51, 70>>  \* "G713F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode12 == <<71, 55, 49, 53, 70>>  \* "G715F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode13 == <<71, 55, 49, 54, 70>>  \* "G716F"
DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode14 == <<71, 55, 49, 55, 70>>  \* "G717F"
DerivativesOrderFilledPlusQuoteTenLevelsMessageCode == <<71, 55, 48, 52, 70>>  \* "G704F"
DerivativesOrderFilledPlusQuoteTenLevelsMessageCode2 == <<71, 55, 48, 53, 70>>  \* "G705F"
DerivativesOrderFilledPlusQuoteTenLevelsMessageCode3 == <<71, 55, 49, 56, 70>>  \* "G718F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode == <<82, 49, 48, 49, 70>>  \* "R101F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode2 == <<82, 49, 48, 50, 70>>  \* "R102F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode3 == <<82, 49, 48, 51, 70>>  \* "R103F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode4 == <<82, 49, 48, 54, 70>>  \* "R106F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode5 == <<82, 49, 48, 55, 70>>  \* "R107F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode6 == <<82, 49, 48, 56, 70>>  \* "R108F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode7 == <<82, 49, 48, 57, 70>>  \* "R109F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode8 == <<82, 49, 49, 48, 70>>  \* "R110F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode9 == <<82, 49, 49, 49, 70>>  \* "R111F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode10 == <<82, 49, 49, 50, 70>>  \* "R112F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode11 == <<82, 49, 49, 51, 70>>  \* "R113F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode12 == <<82, 49, 49, 53, 70>>  \* "R115F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode13 == <<82, 49, 49, 54, 70>>  \* "R116F"
DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode14 == <<82, 49, 49, 55, 70>>  \* "R117F"
DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode == <<82, 49, 48, 52, 70>>  \* "R104F"
DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode2 == <<82, 49, 48, 53, 70>>  \* "R105F"
DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode3 == <<82, 49, 49, 56, 70>>  \* "R118F"
DerivativesNegotiatedTradeMessageCode == <<67, 52, 48, 49, 70>>  \* "C401F"
DerivativesNegotiatedTradeMessageCode2 == <<67, 52, 48, 50, 70>>  \* "C402F"
DerivativesNegotiatedTradeMessageCode3 == <<67, 52, 48, 51, 70>>  \* "C403F"
DerivativesNegotiatedTradeMessageCode4 == <<67, 52, 48, 52, 70>>  \* "C404F"
DerivativesNegotiatedTradeMessageCode5 == <<67, 52, 48, 53, 70>>  \* "C405F"
DerivativesNegotiatedTradeMessageCode6 == <<67, 52, 48, 54, 70>>  \* "C406F"
DerivativesNegotiatedTradeMessageCode7 == <<67, 52, 48, 55, 70>>  \* "C407F"
DerivativesNegotiatedTradeMessageCode8 == <<67, 52, 48, 56, 70>>  \* "C408F"
DerivativesNegotiatedTradeMessageCode9 == <<67, 52, 48, 57, 70>>  \* "C409F"
DerivativesNegotiatedTradeMessageCode10 == <<67, 52, 49, 48, 70>>  \* "C410F"
DerivativesNegotiatedTradeMessageCode11 == <<67, 52, 49, 49, 70>>  \* "C411F"
DerivativesNegotiatedTradeMessageCode12 == <<67, 52, 49, 50, 70>>  \* "C412F"
DerivativesNegotiatedTradeMessageCode13 == <<67, 52, 49, 51, 70>>  \* "C413F"
DerivativesNegotiatedTradeMessageCode14 == <<67, 52, 49, 53, 70>>  \* "C415F"
DerivativesNegotiatedTradeMessageCode15 == <<67, 52, 49, 54, 70>>  \* "C416F"
DerivativesNegotiatedTradeMessageCode16 == <<67, 52, 49, 55, 70>>  \* "C417F"
DerivativesNegotiatedTradeMessageCode17 == <<67, 52, 49, 56, 70>>  \* "C418F"
DerivativesMarketOperationTsMessageCode == <<65, 55, 48, 49, 83>>  \* "A701S"
DerivativesMarketOperationTsMessageCode2 == <<65, 55, 48, 50, 83>>  \* "A702S"
DerivativesMarketOperationTsMessageCode3 == <<65, 55, 48, 51, 83>>  \* "A703S"
DerivativesMarketOperationTsMessageCode4 == <<65, 55, 48, 52, 83>>  \* "A704S"
DerivativesMarketOperationTsMessageCode5 == <<65, 55, 48, 53, 83>>  \* "A705S"
DerivativesMarketOperationTsMessageCode6 == <<65, 55, 48, 49, 81>>  \* "A701Q"
DerivativesMarketOperationTsMessageCode7 == <<65, 55, 48, 49, 88>>  \* "A701X"
DerivativesMarketOperationTsMessageCode8 == <<65, 55, 48, 49, 66>>  \* "A701B"
DerivativesMarketOperationTsMessageCode9 == <<65, 55, 48, 49, 77>>  \* "A701M"
DerivativesMarketOperationTsMessageCode10 == <<65, 55, 48, 49, 75>>  \* "A701K"
DerivativesMarketOperationTsMessageCode11 == <<65, 55, 48, 49, 82>>  \* "A701R"
DerivativesMarketOperationTsMessageCode12 == <<65, 55, 48, 49, 70>>  \* "A701F"
DerivativesMarketOperationTsMessageCode13 == <<65, 55, 48, 50, 70>>  \* "A702F"
DerivativesMarketOperationTsMessageCode14 == <<65, 55, 48, 51, 70>>  \* "A703F"
DerivativesMarketOperationTsMessageCode15 == <<65, 55, 48, 52, 70>>  \* "A704F"
DerivativesMarketOperationTsMessageCode16 == <<65, 55, 48, 53, 70>>  \* "A705F"
DerivativesMarketOperationTsMessageCode17 == <<65, 55, 48, 54, 70>>  \* "A706F"
DerivativesMarketOperationTsMessageCode18 == <<65, 55, 48, 55, 70>>  \* "A707F"
DerivativesMarketOperationTsMessageCode19 == <<65, 55, 48, 56, 70>>  \* "A708F"
DerivativesMarketOperationTsMessageCode20 == <<65, 55, 48, 57, 70>>  \* "A709F"
DerivativesMarketOperationTsMessageCode21 == <<65, 55, 49, 48, 70>>  \* "A710F"
DerivativesMarketOperationTsMessageCode22 == <<65, 55, 49, 49, 70>>  \* "A711F"
DerivativesMarketOperationTsMessageCode23 == <<65, 55, 49, 50, 70>>  \* "A712F"
DerivativesMarketOperationTsMessageCode24 == <<65, 55, 49, 51, 70>>  \* "A713F"
DerivativesMarketOperationTsMessageCode25 == <<65, 55, 49, 53, 70>>  \* "A715F"
DerivativesMarketOperationTsMessageCode26 == <<65, 55, 49, 54, 70>>  \* "A716F"
DerivativesMarketOperationTsMessageCode27 == <<65, 55, 49, 55, 70>>  \* "A717F"
DerivativesMarketOperationTsMessageCode28 == <<65, 55, 49, 56, 70>>  \* "A718F"
DerivativesMarketOperationTsMessageCode29 == <<65, 55, 48, 49, 71>>  \* "A701G"
DerivativesMarketOperationTsMessageCode30 == <<65, 55, 48, 49, 69>>  \* "A701E"
DerivativesIssueClosingMessageCode == <<65, 54, 48, 49, 70>>  \* "A601F"
DerivativesIssueClosingMessageCode2 == <<65, 54, 48, 50, 70>>  \* "A602F"
DerivativesIssueClosingMessageCode3 == <<65, 54, 48, 51, 70>>  \* "A603F"
DerivativesIssueClosingMessageCode4 == <<65, 54, 48, 52, 70>>  \* "A604F"
DerivativesIssueClosingMessageCode5 == <<65, 54, 48, 53, 70>>  \* "A605F"
DerivativesIssueClosingMessageCode6 == <<65, 54, 48, 54, 70>>  \* "A606F"
DerivativesIssueClosingMessageCode7 == <<65, 54, 48, 55, 70>>  \* "A607F"
DerivativesIssueClosingMessageCode8 == <<65, 54, 48, 56, 70>>  \* "A608F"
DerivativesIssueClosingMessageCode9 == <<65, 54, 48, 57, 70>>  \* "A609F"
DerivativesIssueClosingMessageCode10 == <<65, 54, 49, 48, 70>>  \* "A610F"
DerivativesIssueClosingMessageCode11 == <<65, 54, 49, 49, 70>>  \* "A611F"
DerivativesIssueClosingMessageCode12 == <<65, 54, 49, 50, 70>>  \* "A612F"
DerivativesIssueClosingMessageCode13 == <<65, 54, 49, 51, 70>>  \* "A613F"
DerivativesIssueClosingMessageCode14 == <<65, 54, 49, 53, 70>>  \* "A615F"
DerivativesIssueClosingMessageCode15 == <<65, 54, 49, 54, 70>>  \* "A616F"
DerivativesIssueClosingMessageCode16 == <<65, 54, 49, 55, 70>>  \* "A617F"
DerivativesIssueClosingMessageCode17 == <<65, 54, 49, 56, 70>>  \* "A618F"
DerivativesMarketOperationScheduleMessageCode == <<77, 52, 48, 49, 83>>  \* "M401S"
DerivativesMarketOperationScheduleMessageCode2 == <<77, 52, 48, 50, 83>>  \* "M402S"
DerivativesMarketOperationScheduleMessageCode3 == <<77, 52, 48, 51, 83>>  \* "M403S"
DerivativesMarketOperationScheduleMessageCode4 == <<77, 52, 48, 52, 83>>  \* "M404S"
DerivativesMarketOperationScheduleMessageCode5 == <<77, 52, 48, 53, 83>>  \* "M405S"
DerivativesMarketOperationScheduleMessageCode6 == <<77, 52, 48, 49, 81>>  \* "M401Q"
DerivativesMarketOperationScheduleMessageCode7 == <<77, 52, 48, 49, 88>>  \* "M401X"
DerivativesMarketOperationScheduleMessageCode8 == <<77, 52, 48, 49, 66>>  \* "M401B"
DerivativesMarketOperationScheduleMessageCode9 == <<77, 52, 48, 49, 77>>  \* "M401M"
DerivativesMarketOperationScheduleMessageCode10 == <<77, 52, 48, 49, 75>>  \* "M401K"
DerivativesMarketOperationScheduleMessageCode11 == <<77, 52, 48, 49, 82>>  \* "M401R"
DerivativesMarketOperationScheduleMessageCode12 == <<77, 52, 48, 49, 70>>  \* "M401F"
DerivativesMarketOperationScheduleMessageCode13 == <<77, 52, 48, 50, 70>>  \* "M402F"
DerivativesMarketOperationScheduleMessageCode14 == <<77, 52, 48, 51, 70>>  \* "M403F"
DerivativesMarketOperationScheduleMessageCode15 == <<77, 52, 48, 52, 70>>  \* "M404F"
DerivativesMarketOperationScheduleMessageCode16 == <<77, 52, 48, 53, 70>>  \* "M405F"
DerivativesMarketOperationScheduleMessageCode17 == <<77, 52, 48, 54, 70>>  \* "M406F"
DerivativesMarketOperationScheduleMessageCode18 == <<77, 52, 48, 55, 70>>  \* "M407F"
DerivativesMarketOperationScheduleMessageCode19 == <<77, 52, 48, 56, 70>>  \* "M408F"
DerivativesMarketOperationScheduleMessageCode20 == <<77, 52, 48, 57, 70>>  \* "M409F"
DerivativesMarketOperationScheduleMessageCode21 == <<77, 52, 49, 48, 70>>  \* "M410F"
DerivativesMarketOperationScheduleMessageCode22 == <<77, 52, 49, 49, 70>>  \* "M411F"
DerivativesMarketOperationScheduleMessageCode23 == <<77, 52, 49, 50, 70>>  \* "M412F"
DerivativesMarketOperationScheduleMessageCode24 == <<77, 52, 49, 51, 70>>  \* "M413F"
DerivativesMarketOperationScheduleMessageCode25 == <<77, 52, 49, 53, 70>>  \* "M415F"
DerivativesMarketOperationScheduleMessageCode26 == <<77, 52, 49, 54, 70>>  \* "M416F"
DerivativesMarketOperationScheduleMessageCode27 == <<77, 52, 49, 55, 70>>  \* "M417F"
DerivativesMarketOperationScheduleMessageCode28 == <<77, 52, 49, 56, 70>>  \* "M418F"
DerivativesMarketOperationScheduleMessageCode29 == <<77, 52, 48, 49, 71>>  \* "M401G"
DerivativesMarketOperationScheduleMessageCode30 == <<77, 52, 48, 49, 69>>  \* "M401E"
DerivativesDynamicUpperLowerLimitMessageCode == <<81, 50, 48, 49, 70>>  \* "Q201F"
DerivativesDynamicUpperLowerLimitMessageCode2 == <<81, 50, 48, 50, 70>>  \* "Q202F"
DerivativesDynamicUpperLowerLimitMessageCode3 == <<81, 50, 48, 51, 70>>  \* "Q203F"
DerivativesDynamicUpperLowerLimitMessageCode4 == <<81, 50, 48, 52, 70>>  \* "Q204F"
DerivativesDynamicUpperLowerLimitMessageCode5 == <<81, 50, 48, 54, 70>>  \* "Q206F"
DerivativesDynamicUpperLowerLimitMessageCode6 == <<81, 50, 48, 56, 70>>  \* "Q208F"
DerivativesDynamicUpperLowerLimitMessageCode7 == <<81, 50, 48, 57, 70>>  \* "Q209F"
DerivativesDynamicUpperLowerLimitMessageCode8 == <<81, 50, 49, 48, 70>>  \* "Q210F"
DerivativesDynamicUpperLowerLimitMessageCode9 == <<81, 50, 49, 49, 70>>  \* "Q211F"
DerivativesDynamicUpperLowerLimitMessageCode10 == <<81, 50, 49, 50, 70>>  \* "Q212F"
DerivativesDynamicUpperLowerLimitMessageCode11 == <<81, 50, 49, 54, 70>>  \* "Q216F"
DerivativesDynamicUpperLowerLimitMessageCode12 == <<81, 50, 49, 55, 70>>  \* "Q217F"
DerivativesPriceLimitRangeIncreaseMessageCode == <<86, 49, 48, 49, 70>>  \* "V101F"
DerivativesPriceLimitRangeIncreaseMessageCode2 == <<86, 49, 48, 50, 70>>  \* "V102F"
DerivativesPriceLimitRangeIncreaseMessageCode3 == <<86, 49, 48, 51, 70>>  \* "V103F"
DerivativesPriceLimitRangeIncreaseMessageCode4 == <<86, 49, 48, 52, 70>>  \* "V104F"
DerivativesPriceLimitRangeIncreaseMessageCode5 == <<86, 49, 48, 53, 70>>  \* "V105F"
DerivativesPriceLimitRangeIncreaseMessageCode6 == <<86, 49, 48, 56, 70>>  \* "V108F"
DerivativesPriceLimitRangeIncreaseMessageCode7 == <<86, 49, 48, 57, 70>>  \* "V109F"
DerivativesPriceLimitRangeIncreaseMessageCode8 == <<86, 49, 49, 49, 70>>  \* "V111F"
DerivativesPriceLimitRangeIncreaseMessageCode9 == <<86, 49, 49, 50, 70>>  \* "V112F"
DerivativesPriceLimitRangeIncreaseMessageCode10 == <<86, 49, 49, 51, 70>>  \* "V113F"
DerivativesPriceLimitRangeIncreaseMessageCode11 == <<86, 49, 49, 53, 70>>  \* "V115F"
DerivativesPriceLimitRangeIncreaseMessageCode12 == <<86, 49, 49, 54, 70>>  \* "V116F"
DerivativesPriceLimitRangeIncreaseMessageCode13 == <<86, 49, 49, 55, 70>>  \* "V117F"
DerivativesPriceLimitRangeIncreaseMessageCode14 == <<86, 49, 49, 56, 70>>  \* "V118F"
DerivativesQuantityAllocationMessageCode == <<79, 54, 48, 49, 83>>  \* "O601S"
DerivativesQuantityAllocationMessageCode2 == <<79, 54, 48, 51, 83>>  \* "O603S"
DerivativesQuantityAllocationMessageCode3 == <<79, 54, 48, 52, 83>>  \* "O604S"
DerivativesQuantityAllocationMessageCode4 == <<79, 54, 48, 53, 83>>  \* "O605S"
DerivativesQuantityAllocationMessageCode5 == <<79, 54, 48, 49, 81>>  \* "O601Q"
DerivativesQuantityAllocationMessageCode6 == <<79, 54, 48, 49, 88>>  \* "O601X"
DerivativesQuantityAllocationMessageCode7 == <<79, 54, 48, 49, 70>>  \* "O601F"
DerivativesQuantityAllocationMessageCode8 == <<79, 54, 48, 50, 70>>  \* "O602F"
DerivativesQuantityAllocationMessageCode9 == <<79, 54, 48, 51, 70>>  \* "O603F"
DerivativesQuantityAllocationMessageCode10 == <<79, 54, 48, 52, 70>>  \* "O604F"
DerivativesQuantityAllocationMessageCode11 == <<79, 54, 48, 53, 70>>  \* "O605F"
DerivativesQuantityAllocationMessageCode12 == <<79, 54, 48, 54, 70>>  \* "O606F"
DerivativesQuantityAllocationMessageCode13 == <<79, 54, 48, 55, 70>>  \* "O607F"
DerivativesQuantityAllocationMessageCode14 == <<79, 54, 48, 56, 70>>  \* "O608F"
DerivativesQuantityAllocationMessageCode15 == <<79, 54, 48, 57, 70>>  \* "O609F"
DerivativesQuantityAllocationMessageCode16 == <<79, 54, 49, 48, 70>>  \* "O610F"
DerivativesQuantityAllocationMessageCode17 == <<79, 54, 49, 49, 70>>  \* "O611F"
DerivativesQuantityAllocationMessageCode18 == <<79, 54, 49, 50, 70>>  \* "O612F"
DerivativesQuantityAllocationMessageCode19 == <<79, 54, 49, 51, 70>>  \* "O613F"
DerivativesQuantityAllocationMessageCode20 == <<79, 54, 49, 53, 70>>  \* "O615F"
DerivativesQuantityAllocationMessageCode21 == <<79, 54, 49, 54, 70>>  \* "O616F"
DerivativesQuantityAllocationMessageCode22 == <<79, 54, 49, 55, 70>>  \* "O617F"
DerivativesQuantityAllocationMessageCode23 == <<79, 54, 49, 56, 70>>  \* "O618F"
DerivativesGroupOrderAcceptanceHaltMessageCode == <<73, 70, 48, 49, 83>>  \* "IF01S"
DerivativesGroupOrderAcceptanceHaltMessageCode2 == <<73, 70, 48, 50, 83>>  \* "IF02S"
DerivativesGroupOrderAcceptanceHaltMessageCode3 == <<73, 70, 48, 51, 83>>  \* "IF03S"
DerivativesGroupOrderAcceptanceHaltMessageCode4 == <<73, 70, 48, 52, 83>>  \* "IF04S"
DerivativesGroupOrderAcceptanceHaltMessageCode5 == <<73, 70, 48, 53, 83>>  \* "IF05S"
DerivativesGroupOrderAcceptanceHaltMessageCode6 == <<73, 70, 48, 49, 81>>  \* "IF01Q"
DerivativesGroupOrderAcceptanceHaltMessageCode7 == <<73, 70, 48, 49, 70>>  \* "IF01F"
DerivativesGroupOrderAcceptanceHaltMessageCode8 == <<73, 70, 48, 50, 70>>  \* "IF02F"
DerivativesGroupOrderAcceptanceHaltMessageCode9 == <<73, 70, 48, 51, 70>>  \* "IF03F"
DerivativesGroupOrderAcceptanceHaltMessageCode10 == <<73, 70, 48, 52, 70>>  \* "IF04F"
DerivativesGroupOrderAcceptanceHaltMessageCode11 == <<73, 70, 48, 53, 70>>  \* "IF05F"
DerivativesGroupOrderAcceptanceHaltMessageCode12 == <<73, 70, 48, 54, 70>>  \* "IF06F"
DerivativesGroupOrderAcceptanceHaltMessageCode13 == <<73, 70, 48, 55, 70>>  \* "IF07F"
DerivativesGroupOrderAcceptanceHaltMessageCode14 == <<73, 70, 48, 56, 70>>  \* "IF08F"
DerivativesGroupOrderAcceptanceHaltMessageCode15 == <<73, 70, 48, 57, 70>>  \* "IF09F"
DerivativesGroupOrderAcceptanceHaltMessageCode16 == <<73, 70, 49, 48, 70>>  \* "IF10F"
DerivativesGroupOrderAcceptanceHaltMessageCode17 == <<73, 70, 49, 49, 70>>  \* "IF11F"
DerivativesGroupOrderAcceptanceHaltMessageCode18 == <<73, 70, 49, 50, 70>>  \* "IF12F"
DerivativesGroupOrderAcceptanceHaltMessageCode19 == <<73, 70, 49, 51, 70>>  \* "IF13F"
DerivativesGroupOrderAcceptanceHaltMessageCode20 == <<73, 70, 49, 53, 70>>  \* "IF15F"
DerivativesGroupOrderAcceptanceHaltMessageCode21 == <<73, 70, 49, 54, 70>>  \* "IF16F"
DerivativesGroupOrderAcceptanceHaltMessageCode22 == <<73, 70, 49, 55, 70>>  \* "IF17F"
DerivativesGroupOrderAcceptanceHaltMessageCode23 == <<73, 70, 49, 56, 70>>  \* "IF18F"
DerivativesBatchDataMessageCode == <<65, 48, 48, 49, 70>>  \* "A001F"
DerivativesBatchDataMessageCode2 == <<65, 48, 48, 50, 70>>  \* "A002F"
DerivativesBatchDataMessageCode3 == <<65, 48, 48, 51, 70>>  \* "A003F"
DerivativesBatchDataMessageCode4 == <<65, 48, 48, 52, 70>>  \* "A004F"
DerivativesBatchDataMessageCode5 == <<65, 48, 48, 53, 70>>  \* "A005F"
DerivativesBatchDataMessageCode6 == <<65, 48, 48, 54, 70>>  \* "A006F"
DerivativesBatchDataMessageCode7 == <<65, 48, 48, 55, 70>>  \* "A007F"
DerivativesBatchDataMessageCode8 == <<65, 48, 48, 56, 70>>  \* "A008F"
DerivativesBatchDataMessageCode9 == <<65, 48, 48, 57, 70>>  \* "A009F"
DerivativesBatchDataMessageCode10 == <<65, 48, 49, 48, 70>>  \* "A010F"
DerivativesBatchDataMessageCode11 == <<65, 48, 49, 49, 70>>  \* "A011F"
DerivativesBatchDataMessageCode12 == <<65, 48, 49, 50, 70>>  \* "A012F"
DerivativesBatchDataMessageCode13 == <<65, 48, 49, 51, 70>>  \* "A013F"
DerivativesBatchDataMessageCode14 == <<65, 48, 49, 53, 70>>  \* "A015F"
DerivativesBatchDataMessageCode15 == <<65, 48, 49, 54, 70>>  \* "A016F"
DerivativesBatchDataMessageCode16 == <<65, 48, 49, 55, 70>>  \* "A017F"
DerivativesBatchDataMessageCode17 == <<65, 48, 49, 56, 70>>  \* "A018F"
EquityDerivativesAdjustmentDetailsMessageCode == <<72, 52, 48, 52, 70>>  \* "H404F"
EquityDerivativesAdjustmentDetailsMessageCode2 == <<72, 52, 48, 53, 70>>  \* "H405F"
EquityDerivativesAdjustmentDetailsMessageCode3 == <<72, 52, 49, 56, 70>>  \* "H418F"
CommodityFuturesSettlementReferenceKtbMessageCode == <<72, 54, 48, 54, 70>>  \* "H606F"
DerivativesInvestorActivitiesMessageCode == <<72, 49, 48, 49, 70>>  \* "H101F"
DerivativesInvestorActivitiesMessageCode2 == <<72, 49, 48, 50, 70>>  \* "H102F"
DerivativesInvestorActivitiesMessageCode3 == <<72, 49, 48, 51, 70>>  \* "H103F"
DerivativesInvestorActivitiesMessageCode4 == <<72, 49, 48, 52, 70>>  \* "H104F"
DerivativesInvestorActivitiesMessageCode5 == <<72, 49, 48, 53, 70>>  \* "H105F"
DerivativesInvestorActivitiesMessageCode6 == <<72, 49, 48, 54, 70>>  \* "H106F"
DerivativesInvestorActivitiesMessageCode7 == <<72, 49, 48, 55, 70>>  \* "H107F"
DerivativesInvestorActivitiesMessageCode8 == <<72, 49, 48, 56, 70>>  \* "H108F"
DerivativesInvestorActivitiesMessageCode9 == <<72, 49, 48, 57, 70>>  \* "H109F"
DerivativesInvestorActivitiesMessageCode10 == <<72, 49, 49, 48, 70>>  \* "H110F"
DerivativesInvestorActivitiesMessageCode11 == <<72, 49, 49, 49, 70>>  \* "H111F"
DerivativesInvestorActivitiesMessageCode12 == <<72, 49, 49, 50, 70>>  \* "H112F"
DerivativesInvestorActivitiesMessageCode13 == <<72, 49, 49, 51, 70>>  \* "H113F"
DerivativesInvestorActivitiesMessageCode14 == <<72, 49, 49, 53, 70>>  \* "H115F"
DerivativesInvestorActivitiesMessageCode15 == <<72, 49, 49, 54, 70>>  \* "H116F"
DerivativesInvestorActivitiesMessageCode16 == <<72, 49, 49, 55, 70>>  \* "H117F"
DerivativesInvestorActivitiesMessageCode17 == <<72, 49, 49, 56, 70>>  \* "H118F"
DerivativesOpenInterestMessageCode == <<72, 50, 48, 49, 70>>  \* "H201F"
DerivativesOpenInterestMessageCode2 == <<72, 50, 48, 50, 70>>  \* "H202F"
DerivativesOpenInterestMessageCode3 == <<72, 50, 48, 51, 70>>  \* "H203F"
DerivativesOpenInterestMessageCode4 == <<72, 50, 48, 52, 70>>  \* "H204F"
DerivativesOpenInterestMessageCode5 == <<72, 50, 48, 53, 70>>  \* "H205F"
DerivativesOpenInterestMessageCode6 == <<72, 50, 48, 54, 70>>  \* "H206F"
DerivativesOpenInterestMessageCode7 == <<72, 50, 48, 55, 70>>  \* "H207F"
DerivativesOpenInterestMessageCode8 == <<72, 50, 48, 56, 70>>  \* "H208F"
DerivativesOpenInterestMessageCode9 == <<72, 50, 48, 57, 70>>  \* "H209F"
DerivativesOpenInterestMessageCode10 == <<72, 50, 49, 48, 70>>  \* "H210F"
DerivativesOpenInterestMessageCode11 == <<72, 50, 49, 49, 70>>  \* "H211F"
DerivativesOpenInterestMessageCode12 == <<72, 50, 49, 50, 70>>  \* "H212F"
DerivativesOpenInterestMessageCode13 == <<72, 50, 49, 51, 70>>  \* "H213F"
DerivativesOpenInterestMessageCode14 == <<72, 50, 49, 53, 70>>  \* "H215F"
DerivativesOpenInterestMessageCode15 == <<72, 50, 49, 54, 70>>  \* "H216F"
DerivativesOpenInterestMessageCode16 == <<72, 50, 49, 55, 70>>  \* "H217F"
DerivativesOpenInterestMessageCode17 == <<72, 50, 49, 56, 70>>  \* "H218F"
FuturesSettledPriceMessageCode == <<72, 51, 48, 49, 70>>  \* "H301F"
FuturesSettledPriceMessageCode2 == <<72, 51, 48, 50, 70>>  \* "H302F"
FuturesSettledPriceMessageCode3 == <<72, 51, 48, 52, 70>>  \* "H304F"
FuturesSettledPriceMessageCode4 == <<72, 51, 48, 54, 70>>  \* "H306F"
FuturesSettledPriceMessageCode5 == <<72, 51, 48, 56, 70>>  \* "H308F"
FuturesSettledPriceMessageCode6 == <<72, 51, 48, 57, 70>>  \* "H309F"
FuturesSettledPriceMessageCode7 == <<72, 51, 49, 48, 70>>  \* "H310F"
FuturesSettledPriceMessageCode8 == <<72, 51, 49, 49, 70>>  \* "H311F"
FuturesSettledPriceMessageCode9 == <<72, 51, 49, 51, 70>>  \* "H313F"
OptionsBasePriceOfClearingMarginsMessageCode == <<73, 68, 48, 51, 70>>  \* "ID03F"
OptionsBasePriceOfClearingMarginsMessageCode2 == <<73, 68, 48, 53, 70>>  \* "ID05F"
OptionsBasePriceOfClearingMarginsMessageCode3 == <<73, 68, 48, 55, 70>>  \* "ID07F"
OptionsBasePriceOfClearingMarginsMessageCode4 == <<73, 68, 49, 50, 70>>  \* "ID12F"
OptionsBasePriceOfClearingMarginsMessageCode5 == <<73, 68, 49, 53, 70>>  \* "ID15F"
OptionsBasePriceOfClearingMarginsMessageCode6 == <<73, 68, 49, 54, 70>>  \* "ID16F"
OptionsBasePriceOfClearingMarginsMessageCode7 == <<73, 68, 49, 55, 70>>  \* "ID17F"
OptionsBasePriceOfClearingMarginsMessageCode8 == <<73, 68, 49, 56, 70>>  \* "ID18F"
OptionsImpliedVolatilityMessageCode == <<80, 49, 48, 51, 70>>  \* "P103F"
OptionsImpliedVolatilityMessageCode2 == <<80, 49, 49, 50, 70>>  \* "P112F"
OptionsImpliedVolatilityMessageCode3 == <<80, 49, 49, 53, 70>>  \* "P115F"
OptionsImpliedVolatilityMessageCode4 == <<80, 49, 49, 54, 70>>  \* "P116F"
OptionsImpliedVolatilityMessageCode5 == <<80, 49, 49, 55, 70>>  \* "P117F"
OptionsSensitivityMessageCode == <<78, 55, 48, 51, 70>>  \* "N703F"
OptionsSensitivityMessageCode2 == <<78, 55, 48, 53, 70>>  \* "N705F"
OptionsSensitivityMessageCode3 == <<78, 55, 48, 55, 70>>  \* "N707F"
OptionsSensitivityMessageCode4 == <<78, 55, 49, 50, 70>>  \* "N712F"
OptionsSensitivityMessageCode5 == <<78, 55, 49, 53, 70>>  \* "N715F"
OptionsSensitivityMessageCode6 == <<78, 55, 49, 54, 70>>  \* "N716F"
OptionsSensitivityMessageCode7 == <<78, 55, 49, 55, 70>>  \* "N717F"
OptionsSensitivityMessageCode8 == <<78, 55, 49, 56, 70>>  \* "N718F"
CommodityFuturesSpotSettlementReferenceMessageCode == <<72, 53, 48, 54, 70>>  \* "H506F"
CommodityFuturesSpotSettlementReferenceMessageCode2 == <<72, 53, 57, 57, 70>>  \* "H599F"
DailyDisclosedRfrMessageCode == <<72, 65, 48, 54, 70>>  \* "HA06F"

Payload ==
    [ tag : {PollingDataMessageCode}, body : PollingDataMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode2}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode3}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode4}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode5}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode6}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode7}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode8}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode9}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode10}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode11}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode12}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode13}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteFiveLevelsMessageCode14}, body : DerivativesQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesQuoteTenLevelsMessageCode}, body : DerivativesQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesQuoteTenLevelsMessageCode2}, body : DerivativesQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesQuoteTenLevelsMessageCode3}, body : DerivativesQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode2}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode3}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode4}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode5}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode6}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode7}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode8}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode9}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode10}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode11}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode12}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode13}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotFiveLevelsMessageCode14}, body : DerivativesSnapshotFiveLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotTenLevelsMessageCode}, body : DerivativesSnapshotTenLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotTenLevelsMessageCode2}, body : DerivativesSnapshotTenLevelsMessage ]
        \cup [ tag : {DerivativesSnapshotTenLevelsMessageCode3}, body : DerivativesSnapshotTenLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode2}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode3}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode4}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode5}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode6}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode7}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode8}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode9}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode10}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode11}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode12}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode13}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode14}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode15}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode16}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledMessageCode17}, body : DerivativesOrderFilledMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode2}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode3}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode4}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode5}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode6}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode7}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode8}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode9}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode10}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode11}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode12}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode13}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode14}, body : DerivativesOrderFilledPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteTenLevelsMessageCode}, body : DerivativesOrderFilledPlusQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteTenLevelsMessageCode2}, body : DerivativesOrderFilledPlusQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesOrderFilledPlusQuoteTenLevelsMessageCode3}, body : DerivativesOrderFilledPlusQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode2}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode3}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode4}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode5}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode6}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode7}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode8}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode9}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode10}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode11}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode12}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode13}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode14}, body : DerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode}, body : DerivativesMarketOperationTsPlusQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode2}, body : DerivativesMarketOperationTsPlusQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode3}, body : DerivativesMarketOperationTsPlusQuoteTenLevelsMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode2}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode3}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode4}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode5}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode6}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode7}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode8}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode9}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode10}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode11}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode12}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode13}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode14}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode15}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode16}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesNegotiatedTradeMessageCode17}, body : DerivativesNegotiatedTradeMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode2}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode3}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode4}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode5}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode6}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode7}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode8}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode9}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode10}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode11}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode12}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode13}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode14}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode15}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode16}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode17}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode18}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode19}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode20}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode21}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode22}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode23}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode24}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode25}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode26}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode27}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode28}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode29}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesMarketOperationTsMessageCode30}, body : DerivativesMarketOperationTsMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode2}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode3}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode4}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode5}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode6}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode7}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode8}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode9}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode10}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode11}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode12}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode13}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode14}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode15}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode16}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesIssueClosingMessageCode17}, body : DerivativesIssueClosingMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode2}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode3}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode4}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode5}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode6}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode7}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode8}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode9}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode10}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode11}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode12}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode13}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode14}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode15}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode16}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode17}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode18}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode19}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode20}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode21}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode22}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode23}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode24}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode25}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode26}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode27}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode28}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode29}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesMarketOperationScheduleMessageCode30}, body : DerivativesMarketOperationScheduleMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode2}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode3}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode4}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode5}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode6}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode7}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode8}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode9}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode10}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode11}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesDynamicUpperLowerLimitMessageCode12}, body : DerivativesDynamicUpperLowerLimitMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode2}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode3}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode4}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode5}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode6}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode7}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode8}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode9}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode10}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode11}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode12}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode13}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesPriceLimitRangeIncreaseMessageCode14}, body : DerivativesPriceLimitRangeIncreaseMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode2}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode3}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode4}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode5}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode6}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode7}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode8}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode9}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode10}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode11}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode12}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode13}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode14}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode15}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode16}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode17}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode18}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode19}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode20}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode21}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode22}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesQuantityAllocationMessageCode23}, body : DerivativesQuantityAllocationMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode2}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode3}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode4}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode5}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode6}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode7}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode8}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode9}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode10}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode11}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode12}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode13}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode14}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode15}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode16}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode17}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode18}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode19}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode20}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode21}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode22}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesGroupOrderAcceptanceHaltMessageCode23}, body : DerivativesGroupOrderAcceptanceHaltMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode2}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode3}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode4}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode5}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode6}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode7}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode8}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode9}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode10}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode11}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode12}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode13}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode14}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode15}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode16}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {DerivativesBatchDataMessageCode17}, body : DerivativesBatchDataMessage ]
        \cup [ tag : {EquityDerivativesAdjustmentDetailsMessageCode}, body : EquityDerivativesAdjustmentDetailsMessage ]
        \cup [ tag : {EquityDerivativesAdjustmentDetailsMessageCode2}, body : EquityDerivativesAdjustmentDetailsMessage ]
        \cup [ tag : {EquityDerivativesAdjustmentDetailsMessageCode3}, body : EquityDerivativesAdjustmentDetailsMessage ]
        \cup [ tag : {CommodityFuturesSettlementReferenceKtbMessageCode}, body : CommodityFuturesSettlementReferenceKtbMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode2}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode3}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode4}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode5}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode6}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode7}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode8}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode9}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode10}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode11}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode12}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode13}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode14}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode15}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode16}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesInvestorActivitiesMessageCode17}, body : DerivativesInvestorActivitiesMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode2}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode3}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode4}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode5}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode6}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode7}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode8}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode9}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode10}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode11}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode12}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode13}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode14}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode15}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode16}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {DerivativesOpenInterestMessageCode17}, body : DerivativesOpenInterestMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode2}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode3}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode4}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode5}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode6}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode7}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode8}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {FuturesSettledPriceMessageCode9}, body : FuturesSettledPriceMessage ]
        \cup [ tag : {OptionsBasePriceOfClearingMarginsMessageCode}, body : OptionsBasePriceOfClearingMarginsMessage ]
        \cup [ tag : {OptionsBasePriceOfClearingMarginsMessageCode2}, body : OptionsBasePriceOfClearingMarginsMessage ]
        \cup [ tag : {OptionsBasePriceOfClearingMarginsMessageCode3}, body : OptionsBasePriceOfClearingMarginsMessage ]
        \cup [ tag : {OptionsBasePriceOfClearingMarginsMessageCode4}, body : OptionsBasePriceOfClearingMarginsMessage ]
        \cup [ tag : {OptionsBasePriceOfClearingMarginsMessageCode5}, body : OptionsBasePriceOfClearingMarginsMessage ]
        \cup [ tag : {OptionsBasePriceOfClearingMarginsMessageCode6}, body : OptionsBasePriceOfClearingMarginsMessage ]
        \cup [ tag : {OptionsBasePriceOfClearingMarginsMessageCode7}, body : OptionsBasePriceOfClearingMarginsMessage ]
        \cup [ tag : {OptionsBasePriceOfClearingMarginsMessageCode8}, body : OptionsBasePriceOfClearingMarginsMessage ]
        \cup [ tag : {OptionsImpliedVolatilityMessageCode}, body : OptionsImpliedVolatilityMessage ]
        \cup [ tag : {OptionsImpliedVolatilityMessageCode2}, body : OptionsImpliedVolatilityMessage ]
        \cup [ tag : {OptionsImpliedVolatilityMessageCode3}, body : OptionsImpliedVolatilityMessage ]
        \cup [ tag : {OptionsImpliedVolatilityMessageCode4}, body : OptionsImpliedVolatilityMessage ]
        \cup [ tag : {OptionsImpliedVolatilityMessageCode5}, body : OptionsImpliedVolatilityMessage ]
        \cup [ tag : {OptionsSensitivityMessageCode}, body : OptionsSensitivityMessage ]
        \cup [ tag : {OptionsSensitivityMessageCode2}, body : OptionsSensitivityMessage ]
        \cup [ tag : {OptionsSensitivityMessageCode3}, body : OptionsSensitivityMessage ]
        \cup [ tag : {OptionsSensitivityMessageCode4}, body : OptionsSensitivityMessage ]
        \cup [ tag : {OptionsSensitivityMessageCode5}, body : OptionsSensitivityMessage ]
        \cup [ tag : {OptionsSensitivityMessageCode6}, body : OptionsSensitivityMessage ]
        \cup [ tag : {OptionsSensitivityMessageCode7}, body : OptionsSensitivityMessage ]
        \cup [ tag : {OptionsSensitivityMessageCode8}, body : OptionsSensitivityMessage ]
        \cup [ tag : {CommodityFuturesSpotSettlementReferenceMessageCode}, body : CommodityFuturesSpotSettlementReferenceMessage ]
        \cup [ tag : {CommodityFuturesSpotSettlementReferenceMessageCode2}, body : CommodityFuturesSpotSettlementReferenceMessage ]
        \cup [ tag : {DailyDisclosedRfrMessageCode}, body : DailyDisclosedRfrMessage ]

EncodePayload(message) ==
    CASE message.tag = PollingDataMessageCode -> EncodePollingDataMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode2 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode3 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode4 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode5 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode6 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode7 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode8 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode9 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode10 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode11 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode12 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode13 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteFiveLevelsMessageCode14 -> EncodeDerivativesQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteTenLevelsMessageCode -> EncodeDerivativesQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteTenLevelsMessageCode2 -> EncodeDerivativesQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesQuoteTenLevelsMessageCode3 -> EncodeDerivativesQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode2 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode3 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode4 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode5 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode6 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode7 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode8 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode9 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode10 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode11 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode12 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode13 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotFiveLevelsMessageCode14 -> EncodeDerivativesSnapshotFiveLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotTenLevelsMessageCode -> EncodeDerivativesSnapshotTenLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotTenLevelsMessageCode2 -> EncodeDerivativesSnapshotTenLevelsMessage(message.body)
      [] message.tag = DerivativesSnapshotTenLevelsMessageCode3 -> EncodeDerivativesSnapshotTenLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode2 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode3 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode4 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode5 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode6 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode7 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode8 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode9 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode10 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode11 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode12 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode13 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode14 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode15 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode16 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledMessageCode17 -> EncodeDerivativesOrderFilledMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode2 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode3 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode4 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode5 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode6 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode7 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode8 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode9 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode10 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode11 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode12 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode13 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode14 -> EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteTenLevelsMessageCode -> EncodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteTenLevelsMessageCode2 -> EncodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesOrderFilledPlusQuoteTenLevelsMessageCode3 -> EncodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode2 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode3 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode4 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode5 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode6 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode7 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode8 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode9 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode10 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode11 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode12 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode13 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode14 -> EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode -> EncodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode2 -> EncodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode3 -> EncodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode2 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode3 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode4 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode5 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode6 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode7 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode8 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode9 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode10 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode11 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode12 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode13 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode14 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode15 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode16 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesNegotiatedTradeMessageCode17 -> EncodeDerivativesNegotiatedTradeMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode2 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode3 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode4 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode5 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode6 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode7 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode8 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode9 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode10 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode11 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode12 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode13 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode14 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode15 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode16 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode17 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode18 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode19 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode20 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode21 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode22 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode23 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode24 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode25 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode26 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode27 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode28 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode29 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesMarketOperationTsMessageCode30 -> EncodeDerivativesMarketOperationTsMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode2 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode3 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode4 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode5 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode6 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode7 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode8 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode9 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode10 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode11 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode12 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode13 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode14 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode15 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode16 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesIssueClosingMessageCode17 -> EncodeDerivativesIssueClosingMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode2 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode3 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode4 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode5 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode6 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode7 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode8 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode9 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode10 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode11 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode12 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode13 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode14 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode15 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode16 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode17 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode18 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode19 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode20 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode21 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode22 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode23 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode24 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode25 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode26 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode27 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode28 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode29 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesMarketOperationScheduleMessageCode30 -> EncodeDerivativesMarketOperationScheduleMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode2 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode3 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode4 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode5 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode6 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode7 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode8 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode9 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode10 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode11 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesDynamicUpperLowerLimitMessageCode12 -> EncodeDerivativesDynamicUpperLowerLimitMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode2 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode3 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode4 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode5 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode6 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode7 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode8 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode9 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode10 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode11 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode12 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode13 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesPriceLimitRangeIncreaseMessageCode14 -> EncodeDerivativesPriceLimitRangeIncreaseMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode2 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode3 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode4 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode5 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode6 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode7 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode8 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode9 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode10 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode11 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode12 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode13 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode14 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode15 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode16 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode17 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode18 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode19 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode20 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode21 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode22 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesQuantityAllocationMessageCode23 -> EncodeDerivativesQuantityAllocationMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode2 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode3 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode4 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode5 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode6 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode7 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode8 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode9 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode10 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode11 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode12 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode13 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode14 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode15 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode16 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode17 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode18 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode19 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode20 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode21 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode22 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesGroupOrderAcceptanceHaltMessageCode23 -> EncodeDerivativesGroupOrderAcceptanceHaltMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode2 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode3 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode4 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode5 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode6 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode7 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode8 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode9 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode10 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode11 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode12 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode13 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode14 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode15 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode16 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = DerivativesBatchDataMessageCode17 -> EncodeDerivativesBatchDataMessage(message.body)
      [] message.tag = EquityDerivativesAdjustmentDetailsMessageCode -> EncodeEquityDerivativesAdjustmentDetailsMessage(message.body)
      [] message.tag = EquityDerivativesAdjustmentDetailsMessageCode2 -> EncodeEquityDerivativesAdjustmentDetailsMessage(message.body)
      [] message.tag = EquityDerivativesAdjustmentDetailsMessageCode3 -> EncodeEquityDerivativesAdjustmentDetailsMessage(message.body)
      [] message.tag = CommodityFuturesSettlementReferenceKtbMessageCode -> EncodeCommodityFuturesSettlementReferenceKtbMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode2 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode3 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode4 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode5 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode6 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode7 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode8 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode9 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode10 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode11 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode12 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode13 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode14 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode15 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode16 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesInvestorActivitiesMessageCode17 -> EncodeDerivativesInvestorActivitiesMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode2 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode3 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode4 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode5 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode6 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode7 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode8 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode9 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode10 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode11 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode12 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode13 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode14 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode15 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode16 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = DerivativesOpenInterestMessageCode17 -> EncodeDerivativesOpenInterestMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode2 -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode3 -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode4 -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode5 -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode6 -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode7 -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode8 -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = FuturesSettledPriceMessageCode9 -> EncodeFuturesSettledPriceMessage(message.body)
      [] message.tag = OptionsBasePriceOfClearingMarginsMessageCode -> EncodeOptionsBasePriceOfClearingMarginsMessage(message.body)
      [] message.tag = OptionsBasePriceOfClearingMarginsMessageCode2 -> EncodeOptionsBasePriceOfClearingMarginsMessage(message.body)
      [] message.tag = OptionsBasePriceOfClearingMarginsMessageCode3 -> EncodeOptionsBasePriceOfClearingMarginsMessage(message.body)
      [] message.tag = OptionsBasePriceOfClearingMarginsMessageCode4 -> EncodeOptionsBasePriceOfClearingMarginsMessage(message.body)
      [] message.tag = OptionsBasePriceOfClearingMarginsMessageCode5 -> EncodeOptionsBasePriceOfClearingMarginsMessage(message.body)
      [] message.tag = OptionsBasePriceOfClearingMarginsMessageCode6 -> EncodeOptionsBasePriceOfClearingMarginsMessage(message.body)
      [] message.tag = OptionsBasePriceOfClearingMarginsMessageCode7 -> EncodeOptionsBasePriceOfClearingMarginsMessage(message.body)
      [] message.tag = OptionsBasePriceOfClearingMarginsMessageCode8 -> EncodeOptionsBasePriceOfClearingMarginsMessage(message.body)
      [] message.tag = OptionsImpliedVolatilityMessageCode -> EncodeOptionsImpliedVolatilityMessage(message.body)
      [] message.tag = OptionsImpliedVolatilityMessageCode2 -> EncodeOptionsImpliedVolatilityMessage(message.body)
      [] message.tag = OptionsImpliedVolatilityMessageCode3 -> EncodeOptionsImpliedVolatilityMessage(message.body)
      [] message.tag = OptionsImpliedVolatilityMessageCode4 -> EncodeOptionsImpliedVolatilityMessage(message.body)
      [] message.tag = OptionsImpliedVolatilityMessageCode5 -> EncodeOptionsImpliedVolatilityMessage(message.body)
      [] message.tag = OptionsSensitivityMessageCode -> EncodeOptionsSensitivityMessage(message.body)
      [] message.tag = OptionsSensitivityMessageCode2 -> EncodeOptionsSensitivityMessage(message.body)
      [] message.tag = OptionsSensitivityMessageCode3 -> EncodeOptionsSensitivityMessage(message.body)
      [] message.tag = OptionsSensitivityMessageCode4 -> EncodeOptionsSensitivityMessage(message.body)
      [] message.tag = OptionsSensitivityMessageCode5 -> EncodeOptionsSensitivityMessage(message.body)
      [] message.tag = OptionsSensitivityMessageCode6 -> EncodeOptionsSensitivityMessage(message.body)
      [] message.tag = OptionsSensitivityMessageCode7 -> EncodeOptionsSensitivityMessage(message.body)
      [] message.tag = OptionsSensitivityMessageCode8 -> EncodeOptionsSensitivityMessage(message.body)
      [] message.tag = CommodityFuturesSpotSettlementReferenceMessageCode -> EncodeCommodityFuturesSpotSettlementReferenceMessage(message.body)
      [] message.tag = CommodityFuturesSpotSettlementReferenceMessageCode2 -> EncodeCommodityFuturesSpotSettlementReferenceMessage(message.body)
      [] message.tag = DailyDisclosedRfrMessageCode -> EncodeDailyDisclosedRfrMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = PollingDataMessageCode -> DecodePollingDataMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode2 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode3 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode4 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode5 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode6 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode7 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode8 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode9 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode10 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode11 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode12 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode13 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteFiveLevelsMessageCode14 -> DecodeDerivativesQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesQuoteTenLevelsMessageCode -> DecodeDerivativesQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesQuoteTenLevelsMessageCode2 -> DecodeDerivativesQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesQuoteTenLevelsMessageCode3 -> DecodeDerivativesQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode2 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode3 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode4 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode5 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode6 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode7 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode8 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode9 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode10 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode11 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode12 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode13 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotFiveLevelsMessageCode14 -> DecodeDerivativesSnapshotFiveLevelsMessage(bytes)
              [] tag = DerivativesSnapshotTenLevelsMessageCode -> DecodeDerivativesSnapshotTenLevelsMessage(bytes)
              [] tag = DerivativesSnapshotTenLevelsMessageCode2 -> DecodeDerivativesSnapshotTenLevelsMessage(bytes)
              [] tag = DerivativesSnapshotTenLevelsMessageCode3 -> DecodeDerivativesSnapshotTenLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode2 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode3 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode4 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode5 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode6 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode7 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode8 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode9 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode10 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode11 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode12 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode13 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode14 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode15 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode16 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledMessageCode17 -> DecodeDerivativesOrderFilledMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode2 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode3 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode4 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode5 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode6 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode7 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode8 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode9 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode10 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode11 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode12 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode13 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode14 -> DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteTenLevelsMessageCode -> DecodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteTenLevelsMessageCode2 -> DecodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesOrderFilledPlusQuoteTenLevelsMessageCode3 -> DecodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode2 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode3 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode4 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode5 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode6 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode7 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode8 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode9 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode10 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode11 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode12 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode13 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode14 -> DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode -> DecodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode2 -> DecodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode3 -> DecodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode2 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode3 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode4 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode5 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode6 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode7 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode8 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode9 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode10 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode11 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode12 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode13 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode14 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode15 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode16 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesNegotiatedTradeMessageCode17 -> DecodeDerivativesNegotiatedTradeMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode2 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode3 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode4 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode5 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode6 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode7 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode8 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode9 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode10 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode11 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode12 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode13 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode14 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode15 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode16 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode17 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode18 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode19 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode20 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode21 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode22 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode23 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode24 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode25 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode26 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode27 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode28 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode29 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesMarketOperationTsMessageCode30 -> DecodeDerivativesMarketOperationTsMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode2 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode3 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode4 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode5 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode6 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode7 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode8 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode9 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode10 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode11 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode12 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode13 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode14 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode15 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode16 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesIssueClosingMessageCode17 -> DecodeDerivativesIssueClosingMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode2 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode3 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode4 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode5 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode6 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode7 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode8 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode9 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode10 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode11 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode12 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode13 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode14 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode15 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode16 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode17 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode18 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode19 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode20 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode21 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode22 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode23 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode24 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode25 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode26 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode27 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode28 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode29 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesMarketOperationScheduleMessageCode30 -> DecodeDerivativesMarketOperationScheduleMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode2 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode3 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode4 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode5 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode6 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode7 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode8 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode9 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode10 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode11 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesDynamicUpperLowerLimitMessageCode12 -> DecodeDerivativesDynamicUpperLowerLimitMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode2 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode3 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode4 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode5 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode6 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode7 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode8 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode9 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode10 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode11 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode12 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode13 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesPriceLimitRangeIncreaseMessageCode14 -> DecodeDerivativesPriceLimitRangeIncreaseMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode2 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode3 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode4 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode5 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode6 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode7 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode8 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode9 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode10 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode11 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode12 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode13 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode14 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode15 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode16 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode17 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode18 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode19 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode20 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode21 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode22 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesQuantityAllocationMessageCode23 -> DecodeDerivativesQuantityAllocationMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode2 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode3 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode4 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode5 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode6 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode7 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode8 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode9 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode10 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode11 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode12 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode13 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode14 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode15 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode16 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode17 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode18 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode19 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode20 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode21 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode22 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesGroupOrderAcceptanceHaltMessageCode23 -> DecodeDerivativesGroupOrderAcceptanceHaltMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode2 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode3 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode4 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode5 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode6 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode7 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode8 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode9 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode10 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode11 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode12 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode13 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode14 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode15 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode16 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = DerivativesBatchDataMessageCode17 -> DecodeDerivativesBatchDataMessage(bytes)
              [] tag = EquityDerivativesAdjustmentDetailsMessageCode -> DecodeEquityDerivativesAdjustmentDetailsMessage(bytes)
              [] tag = EquityDerivativesAdjustmentDetailsMessageCode2 -> DecodeEquityDerivativesAdjustmentDetailsMessage(bytes)
              [] tag = EquityDerivativesAdjustmentDetailsMessageCode3 -> DecodeEquityDerivativesAdjustmentDetailsMessage(bytes)
              [] tag = CommodityFuturesSettlementReferenceKtbMessageCode -> DecodeCommodityFuturesSettlementReferenceKtbMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode2 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode3 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode4 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode5 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode6 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode7 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode8 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode9 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode10 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode11 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode12 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode13 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode14 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode15 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode16 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesInvestorActivitiesMessageCode17 -> DecodeDerivativesInvestorActivitiesMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode2 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode3 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode4 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode5 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode6 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode7 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode8 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode9 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode10 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode11 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode12 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode13 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode14 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode15 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode16 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = DerivativesOpenInterestMessageCode17 -> DecodeDerivativesOpenInterestMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode2 -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode3 -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode4 -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode5 -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode6 -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode7 -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode8 -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = FuturesSettledPriceMessageCode9 -> DecodeFuturesSettledPriceMessage(bytes)
              [] tag = OptionsBasePriceOfClearingMarginsMessageCode -> DecodeOptionsBasePriceOfClearingMarginsMessage(bytes)
              [] tag = OptionsBasePriceOfClearingMarginsMessageCode2 -> DecodeOptionsBasePriceOfClearingMarginsMessage(bytes)
              [] tag = OptionsBasePriceOfClearingMarginsMessageCode3 -> DecodeOptionsBasePriceOfClearingMarginsMessage(bytes)
              [] tag = OptionsBasePriceOfClearingMarginsMessageCode4 -> DecodeOptionsBasePriceOfClearingMarginsMessage(bytes)
              [] tag = OptionsBasePriceOfClearingMarginsMessageCode5 -> DecodeOptionsBasePriceOfClearingMarginsMessage(bytes)
              [] tag = OptionsBasePriceOfClearingMarginsMessageCode6 -> DecodeOptionsBasePriceOfClearingMarginsMessage(bytes)
              [] tag = OptionsBasePriceOfClearingMarginsMessageCode7 -> DecodeOptionsBasePriceOfClearingMarginsMessage(bytes)
              [] tag = OptionsBasePriceOfClearingMarginsMessageCode8 -> DecodeOptionsBasePriceOfClearingMarginsMessage(bytes)
              [] tag = OptionsImpliedVolatilityMessageCode -> DecodeOptionsImpliedVolatilityMessage(bytes)
              [] tag = OptionsImpliedVolatilityMessageCode2 -> DecodeOptionsImpliedVolatilityMessage(bytes)
              [] tag = OptionsImpliedVolatilityMessageCode3 -> DecodeOptionsImpliedVolatilityMessage(bytes)
              [] tag = OptionsImpliedVolatilityMessageCode4 -> DecodeOptionsImpliedVolatilityMessage(bytes)
              [] tag = OptionsImpliedVolatilityMessageCode5 -> DecodeOptionsImpliedVolatilityMessage(bytes)
              [] tag = OptionsSensitivityMessageCode -> DecodeOptionsSensitivityMessage(bytes)
              [] tag = OptionsSensitivityMessageCode2 -> DecodeOptionsSensitivityMessage(bytes)
              [] tag = OptionsSensitivityMessageCode3 -> DecodeOptionsSensitivityMessage(bytes)
              [] tag = OptionsSensitivityMessageCode4 -> DecodeOptionsSensitivityMessage(bytes)
              [] tag = OptionsSensitivityMessageCode5 -> DecodeOptionsSensitivityMessage(bytes)
              [] tag = OptionsSensitivityMessageCode6 -> DecodeOptionsSensitivityMessage(bytes)
              [] tag = OptionsSensitivityMessageCode7 -> DecodeOptionsSensitivityMessage(bytes)
              [] tag = OptionsSensitivityMessageCode8 -> DecodeOptionsSensitivityMessage(bytes)
              [] tag = CommodityFuturesSpotSettlementReferenceMessageCode -> DecodeCommodityFuturesSpotSettlementReferenceMessage(bytes)
              [] tag = CommodityFuturesSpotSettlementReferenceMessageCode2 -> DecodeCommodityFuturesSpotSettlementReferenceMessage(bytes)
              [] tag = DailyDisclosedRfrMessageCode -> DecodeDailyDisclosedRfrMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> PollingDataMessageCode, body |-> ZeroPollingDataMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> PollingDataMessageCode, body |-> one] : one \in CheckedPollingDataMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode2, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode3, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode4, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode5, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode6, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode7, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode8, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode9, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode10, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode11, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode12, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode13, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteFiveLevelsMessageCode14, body |-> one] : one \in CheckedDerivativesQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesQuoteTenLevelsMessageCode, body |-> one] : one \in CheckedDerivativesQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesQuoteTenLevelsMessageCode2, body |-> one] : one \in CheckedDerivativesQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesQuoteTenLevelsMessageCode3, body |-> one] : one \in CheckedDerivativesQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode2, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode3, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode4, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode5, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode6, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode7, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode8, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode9, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode10, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode11, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode12, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode13, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotFiveLevelsMessageCode14, body |-> one] : one \in CheckedDerivativesSnapshotFiveLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotTenLevelsMessageCode, body |-> one] : one \in CheckedDerivativesSnapshotTenLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotTenLevelsMessageCode2, body |-> one] : one \in CheckedDerivativesSnapshotTenLevelsMessage }
        \cup { [tag |-> DerivativesSnapshotTenLevelsMessageCode3, body |-> one] : one \in CheckedDerivativesSnapshotTenLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode2, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode3, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode4, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode5, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode6, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode7, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode8, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode9, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode10, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode11, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode12, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode13, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode14, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode15, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode16, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledMessageCode17, body |-> one] : one \in CheckedDerivativesOrderFilledMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode2, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode3, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode4, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode5, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode6, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode7, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode8, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode9, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode10, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode11, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode12, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode13, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode14, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode2, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode3, body |-> one] : one \in CheckedDerivativesOrderFilledPlusQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode2, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode3, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode4, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode5, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode6, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode7, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode8, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode9, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode10, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode11, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode12, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode13, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode14, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode2, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode3, body |-> one] : one \in CheckedDerivativesMarketOperationTsPlusQuoteTenLevelsMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode2, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode3, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode4, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode5, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode6, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode7, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode8, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode9, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode10, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode11, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode12, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode13, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode14, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode15, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode16, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesNegotiatedTradeMessageCode17, body |-> one] : one \in CheckedDerivativesNegotiatedTradeMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode2, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode3, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode4, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode5, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode6, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode7, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode8, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode9, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode10, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode11, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode12, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode13, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode14, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode15, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode16, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode17, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode18, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode19, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode20, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode21, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode22, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode23, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode24, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode25, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode26, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode27, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode28, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode29, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesMarketOperationTsMessageCode30, body |-> one] : one \in CheckedDerivativesMarketOperationTsMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode2, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode3, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode4, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode5, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode6, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode7, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode8, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode9, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode10, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode11, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode12, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode13, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode14, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode15, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode16, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesIssueClosingMessageCode17, body |-> one] : one \in CheckedDerivativesIssueClosingMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode2, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode3, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode4, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode5, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode6, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode7, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode8, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode9, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode10, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode11, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode12, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode13, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode14, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode15, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode16, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode17, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode18, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode19, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode20, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode21, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode22, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode23, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode24, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode25, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode26, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode27, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode28, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode29, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesMarketOperationScheduleMessageCode30, body |-> one] : one \in CheckedDerivativesMarketOperationScheduleMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode2, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode3, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode4, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode5, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode6, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode7, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode8, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode9, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode10, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode11, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesDynamicUpperLowerLimitMessageCode12, body |-> one] : one \in CheckedDerivativesDynamicUpperLowerLimitMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode2, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode3, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode4, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode5, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode6, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode7, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode8, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode9, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode10, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode11, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode12, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode13, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode14, body |-> one] : one \in CheckedDerivativesPriceLimitRangeIncreaseMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode2, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode3, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode4, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode5, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode6, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode7, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode8, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode9, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode10, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode11, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode12, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode13, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode14, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode15, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode16, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode17, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode18, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode19, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode20, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode21, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode22, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesQuantityAllocationMessageCode23, body |-> one] : one \in CheckedDerivativesQuantityAllocationMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode2, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode3, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode4, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode5, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode6, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode7, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode8, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode9, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode10, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode11, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode12, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode13, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode14, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode15, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode16, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode17, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode18, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode19, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode20, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode21, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode22, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode23, body |-> one] : one \in CheckedDerivativesGroupOrderAcceptanceHaltMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode2, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode3, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode4, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode5, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode6, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode7, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode8, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode9, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode10, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode11, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode12, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode13, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode14, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode15, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode16, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> DerivativesBatchDataMessageCode17, body |-> one] : one \in CheckedDerivativesBatchDataMessage }
        \cup { [tag |-> EquityDerivativesAdjustmentDetailsMessageCode, body |-> one] : one \in CheckedEquityDerivativesAdjustmentDetailsMessage }
        \cup { [tag |-> EquityDerivativesAdjustmentDetailsMessageCode2, body |-> one] : one \in CheckedEquityDerivativesAdjustmentDetailsMessage }
        \cup { [tag |-> EquityDerivativesAdjustmentDetailsMessageCode3, body |-> one] : one \in CheckedEquityDerivativesAdjustmentDetailsMessage }
        \cup { [tag |-> CommodityFuturesSettlementReferenceKtbMessageCode, body |-> one] : one \in CheckedCommodityFuturesSettlementReferenceKtbMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode2, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode3, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode4, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode5, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode6, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode7, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode8, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode9, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode10, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode11, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode12, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode13, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode14, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode15, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode16, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesInvestorActivitiesMessageCode17, body |-> one] : one \in CheckedDerivativesInvestorActivitiesMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode2, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode3, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode4, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode5, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode6, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode7, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode8, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode9, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode10, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode11, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode12, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode13, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode14, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode15, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode16, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> DerivativesOpenInterestMessageCode17, body |-> one] : one \in CheckedDerivativesOpenInterestMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode2, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode3, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode4, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode5, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode6, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode7, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode8, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> FuturesSettledPriceMessageCode9, body |-> one] : one \in CheckedFuturesSettledPriceMessage }
        \cup { [tag |-> OptionsBasePriceOfClearingMarginsMessageCode, body |-> one] : one \in CheckedOptionsBasePriceOfClearingMarginsMessage }
        \cup { [tag |-> OptionsBasePriceOfClearingMarginsMessageCode2, body |-> one] : one \in CheckedOptionsBasePriceOfClearingMarginsMessage }
        \cup { [tag |-> OptionsBasePriceOfClearingMarginsMessageCode3, body |-> one] : one \in CheckedOptionsBasePriceOfClearingMarginsMessage }
        \cup { [tag |-> OptionsBasePriceOfClearingMarginsMessageCode4, body |-> one] : one \in CheckedOptionsBasePriceOfClearingMarginsMessage }
        \cup { [tag |-> OptionsBasePriceOfClearingMarginsMessageCode5, body |-> one] : one \in CheckedOptionsBasePriceOfClearingMarginsMessage }
        \cup { [tag |-> OptionsBasePriceOfClearingMarginsMessageCode6, body |-> one] : one \in CheckedOptionsBasePriceOfClearingMarginsMessage }
        \cup { [tag |-> OptionsBasePriceOfClearingMarginsMessageCode7, body |-> one] : one \in CheckedOptionsBasePriceOfClearingMarginsMessage }
        \cup { [tag |-> OptionsBasePriceOfClearingMarginsMessageCode8, body |-> one] : one \in CheckedOptionsBasePriceOfClearingMarginsMessage }
        \cup { [tag |-> OptionsImpliedVolatilityMessageCode, body |-> one] : one \in CheckedOptionsImpliedVolatilityMessage }
        \cup { [tag |-> OptionsImpliedVolatilityMessageCode2, body |-> one] : one \in CheckedOptionsImpliedVolatilityMessage }
        \cup { [tag |-> OptionsImpliedVolatilityMessageCode3, body |-> one] : one \in CheckedOptionsImpliedVolatilityMessage }
        \cup { [tag |-> OptionsImpliedVolatilityMessageCode4, body |-> one] : one \in CheckedOptionsImpliedVolatilityMessage }
        \cup { [tag |-> OptionsImpliedVolatilityMessageCode5, body |-> one] : one \in CheckedOptionsImpliedVolatilityMessage }
        \cup { [tag |-> OptionsSensitivityMessageCode, body |-> one] : one \in CheckedOptionsSensitivityMessage }
        \cup { [tag |-> OptionsSensitivityMessageCode2, body |-> one] : one \in CheckedOptionsSensitivityMessage }
        \cup { [tag |-> OptionsSensitivityMessageCode3, body |-> one] : one \in CheckedOptionsSensitivityMessage }
        \cup { [tag |-> OptionsSensitivityMessageCode4, body |-> one] : one \in CheckedOptionsSensitivityMessage }
        \cup { [tag |-> OptionsSensitivityMessageCode5, body |-> one] : one \in CheckedOptionsSensitivityMessage }
        \cup { [tag |-> OptionsSensitivityMessageCode6, body |-> one] : one \in CheckedOptionsSensitivityMessage }
        \cup { [tag |-> OptionsSensitivityMessageCode7, body |-> one] : one \in CheckedOptionsSensitivityMessage }
        \cup { [tag |-> OptionsSensitivityMessageCode8, body |-> one] : one \in CheckedOptionsSensitivityMessage }
        \cup { [tag |-> CommodityFuturesSpotSettlementReferenceMessageCode, body |-> one] : one \in CheckedCommodityFuturesSpotSettlementReferenceMessage }
        \cup { [tag |-> CommodityFuturesSpotSettlementReferenceMessageCode2, body |-> one] : one \in CheckedCommodityFuturesSpotSettlementReferenceMessage }
        \cup { [tag |-> DailyDisclosedRfrMessageCode, body |-> one] : one \in CheckedDailyDisclosedRfrMessage }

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
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode2, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode3, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode4, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode5, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode6, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode7, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode8, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode9, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode10, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode11, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode12, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode13, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteFiveLevelsMessageCode14, body |-> ZeroDerivativesQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteTenLevelsMessageCode, body |-> ZeroDerivativesQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteTenLevelsMessageCode2, body |-> ZeroDerivativesQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuoteTenLevelsMessageCode3, body |-> ZeroDerivativesQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode2, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode3, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode4, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode5, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode6, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode7, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode8, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode9, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode10, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode11, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode12, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode13, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotFiveLevelsMessageCode14, body |-> ZeroDerivativesSnapshotFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotTenLevelsMessageCode, body |-> ZeroDerivativesSnapshotTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotTenLevelsMessageCode2, body |-> ZeroDerivativesSnapshotTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesSnapshotTenLevelsMessageCode3, body |-> ZeroDerivativesSnapshotTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode2, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode3, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode4, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode5, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode6, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode7, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode8, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode9, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode10, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode11, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode12, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode13, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode14, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode15, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode16, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledMessageCode17, body |-> ZeroDerivativesOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode2, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode3, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode4, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode5, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode6, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode7, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode8, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode9, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode10, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode11, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode12, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode13, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode14, body |-> ZeroDerivativesOrderFilledPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode, body |-> ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode2, body |-> ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode3, body |-> ZeroDerivativesOrderFilledPlusQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode2, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode3, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode4, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode5, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode6, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode7, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode8, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode9, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode10, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode11, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode12, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode13, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode14, body |-> ZeroDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode, body |-> ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode2, body |-> ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode3, body |-> ZeroDerivativesMarketOperationTsPlusQuoteTenLevelsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode2, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode3, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode4, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode5, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode6, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode7, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode8, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode9, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode10, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode11, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode12, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode13, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode14, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode15, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode16, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesNegotiatedTradeMessageCode17, body |-> ZeroDerivativesNegotiatedTradeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode2, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode3, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode4, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode5, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode6, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode7, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode8, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode9, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode10, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode11, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode12, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode13, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode14, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode15, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode16, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode17, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode18, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode19, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode20, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode21, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode22, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode23, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode24, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode25, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode26, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode27, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode28, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode29, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationTsMessageCode30, body |-> ZeroDerivativesMarketOperationTsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode2, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode3, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode4, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode5, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode6, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode7, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode8, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode9, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode10, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode11, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode12, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode13, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode14, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode15, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode16, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesIssueClosingMessageCode17, body |-> ZeroDerivativesIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode2, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode3, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode4, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode5, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode6, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode7, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode8, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode9, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode10, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode11, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode12, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode13, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode14, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode15, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode16, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode17, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode18, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode19, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode20, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode21, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode22, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode23, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode24, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode25, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode26, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode27, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode28, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode29, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesMarketOperationScheduleMessageCode30, body |-> ZeroDerivativesMarketOperationScheduleMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode2, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode3, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode4, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode5, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode6, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode7, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode8, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode9, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode10, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode11, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesDynamicUpperLowerLimitMessageCode12, body |-> ZeroDerivativesDynamicUpperLowerLimitMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode2, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode3, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode4, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode5, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode6, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode7, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode8, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode9, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode10, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode11, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode12, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode13, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode14, body |-> ZeroDerivativesPriceLimitRangeIncreaseMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode2, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode3, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode4, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode5, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode6, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode7, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode8, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode9, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode10, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode11, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode12, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode13, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode14, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode15, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode16, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode17, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode18, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode19, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode20, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode21, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode22, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesQuantityAllocationMessageCode23, body |-> ZeroDerivativesQuantityAllocationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode2, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode3, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode4, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode5, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode6, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode7, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode8, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode9, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode10, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode11, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode12, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode13, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode14, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode15, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode16, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode17, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode18, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode19, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode20, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode21, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode22, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode23, body |-> ZeroDerivativesGroupOrderAcceptanceHaltMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode2, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode3, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode4, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode5, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode6, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode7, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode8, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode9, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode10, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode11, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode12, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode13, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode14, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode15, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode16, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesBatchDataMessageCode17, body |-> ZeroDerivativesBatchDataMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquityDerivativesAdjustmentDetailsMessageCode, body |-> ZeroEquityDerivativesAdjustmentDetailsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquityDerivativesAdjustmentDetailsMessageCode2, body |-> ZeroEquityDerivativesAdjustmentDetailsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EquityDerivativesAdjustmentDetailsMessageCode3, body |-> ZeroEquityDerivativesAdjustmentDetailsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> CommodityFuturesSettlementReferenceKtbMessageCode, body |-> ZeroCommodityFuturesSettlementReferenceKtbMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode2, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode3, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode4, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode5, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode6, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode7, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode8, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode9, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode10, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode11, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode12, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode13, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode14, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode15, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode16, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesInvestorActivitiesMessageCode17, body |-> ZeroDerivativesInvestorActivitiesMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode2, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode3, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode4, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode5, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode6, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode7, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode8, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode9, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode10, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode11, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode12, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode13, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode14, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode15, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode16, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DerivativesOpenInterestMessageCode17, body |-> ZeroDerivativesOpenInterestMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode2, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode3, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode4, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode5, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode6, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode7, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode8, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> FuturesSettledPriceMessageCode9, body |-> ZeroFuturesSettledPriceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsBasePriceOfClearingMarginsMessageCode, body |-> ZeroOptionsBasePriceOfClearingMarginsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsBasePriceOfClearingMarginsMessageCode2, body |-> ZeroOptionsBasePriceOfClearingMarginsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsBasePriceOfClearingMarginsMessageCode3, body |-> ZeroOptionsBasePriceOfClearingMarginsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsBasePriceOfClearingMarginsMessageCode4, body |-> ZeroOptionsBasePriceOfClearingMarginsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsBasePriceOfClearingMarginsMessageCode5, body |-> ZeroOptionsBasePriceOfClearingMarginsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsBasePriceOfClearingMarginsMessageCode6, body |-> ZeroOptionsBasePriceOfClearingMarginsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsBasePriceOfClearingMarginsMessageCode7, body |-> ZeroOptionsBasePriceOfClearingMarginsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsBasePriceOfClearingMarginsMessageCode8, body |-> ZeroOptionsBasePriceOfClearingMarginsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsImpliedVolatilityMessageCode, body |-> ZeroOptionsImpliedVolatilityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsImpliedVolatilityMessageCode2, body |-> ZeroOptionsImpliedVolatilityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsImpliedVolatilityMessageCode3, body |-> ZeroOptionsImpliedVolatilityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsImpliedVolatilityMessageCode4, body |-> ZeroOptionsImpliedVolatilityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsImpliedVolatilityMessageCode5, body |-> ZeroOptionsImpliedVolatilityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsSensitivityMessageCode, body |-> ZeroOptionsSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsSensitivityMessageCode2, body |-> ZeroOptionsSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsSensitivityMessageCode3, body |-> ZeroOptionsSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsSensitivityMessageCode4, body |-> ZeroOptionsSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsSensitivityMessageCode5, body |-> ZeroOptionsSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsSensitivityMessageCode6, body |-> ZeroOptionsSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsSensitivityMessageCode7, body |-> ZeroOptionsSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OptionsSensitivityMessageCode8, body |-> ZeroOptionsSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> CommodityFuturesSpotSettlementReferenceMessageCode, body |-> ZeroCommodityFuturesSpotSettlementReferenceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> CommodityFuturesSpotSettlementReferenceMessageCode2, body |-> ZeroCommodityFuturesSpotSettlementReferenceMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DailyDisclosedRfrMessageCode, body |-> ZeroDailyDisclosedRfrMessage]] }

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

(* Every Five Levels decodes back to what was encoded, and leaves nothing over *)
RoundTripFiveLevels ==
    \A message \in CheckedFiveLevels :
        LET read == DecodeFiveLevels(EncodeFiveLevels(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Quote Five Levels Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesQuoteFiveLevelsMessage ==
    \A message \in CheckedDerivativesQuoteFiveLevelsMessage :
        LET read == DecodeDerivativesQuoteFiveLevelsMessage(EncodeDerivativesQuoteFiveLevelsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ten Levels decodes back to what was encoded, and leaves nothing over *)
RoundTripTenLevels ==
    \A message \in CheckedTenLevels :
        LET read == DecodeTenLevels(EncodeTenLevels(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Quote Ten Levels Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesQuoteTenLevelsMessage ==
    \A message \in CheckedDerivativesQuoteTenLevelsMessage :
        LET read == DecodeDerivativesQuoteTenLevelsMessage(EncodeDerivativesQuoteTenLevelsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Five Levels decodes back to what was encoded, and leaves nothing over *)
RoundTripFiveLevels2 ==
    \A message \in CheckedFiveLevels2 :
        LET read == DecodeFiveLevels2(EncodeFiveLevels2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Snapshot Five Levels Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesSnapshotFiveLevelsMessage ==
    \A message \in CheckedDerivativesSnapshotFiveLevelsMessage :
        LET read == DecodeDerivativesSnapshotFiveLevelsMessage(EncodeDerivativesSnapshotFiveLevelsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ten Levels decodes back to what was encoded, and leaves nothing over *)
RoundTripTenLevels2 ==
    \A message \in CheckedTenLevels2 :
        LET read == DecodeTenLevels2(EncodeTenLevels2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Snapshot Ten Levels Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesSnapshotTenLevelsMessage ==
    \A message \in CheckedDerivativesSnapshotTenLevelsMessage :
        LET read == DecodeDerivativesSnapshotTenLevelsMessage(EncodeDerivativesSnapshotTenLevelsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Order Filled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesOrderFilledMessage ==
    \A message \in CheckedDerivativesOrderFilledMessage :
        LET read == DecodeDerivativesOrderFilledMessage(EncodeDerivativesOrderFilledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Five Levels decodes back to what was encoded, and leaves nothing over *)
RoundTripFiveLevels3 ==
    \A message \in CheckedFiveLevels3 :
        LET read == DecodeFiveLevels3(EncodeFiveLevels3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Order Filled Plus Quote Five Levels Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesOrderFilledPlusQuoteFiveLevelsMessage ==
    \A message \in CheckedDerivativesOrderFilledPlusQuoteFiveLevelsMessage :
        LET read == DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ten Levels decodes back to what was encoded, and leaves nothing over *)
RoundTripTenLevels3 ==
    \A message \in CheckedTenLevels3 :
        LET read == DecodeTenLevels3(EncodeTenLevels3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Order Filled Plus Quote Ten Levels Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesOrderFilledPlusQuoteTenLevelsMessage ==
    \A message \in CheckedDerivativesOrderFilledPlusQuoteTenLevelsMessage :
        LET read == DecodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(EncodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Five Levels decodes back to what was encoded, and leaves nothing over *)
RoundTripFiveLevels4 ==
    \A message \in CheckedFiveLevels4 :
        LET read == DecodeFiveLevels4(EncodeFiveLevels4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Market Operation Ts Plus Quote Five Levels Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ==
    \A message \in CheckedDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage :
        LET read == DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ten Levels decodes back to what was encoded, and leaves nothing over *)
RoundTripTenLevels4 ==
    \A message \in CheckedTenLevels4 :
        LET read == DecodeTenLevels4(EncodeTenLevels4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Market Operation Ts Plus Quote Ten Levels Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesMarketOperationTsPlusQuoteTenLevelsMessage ==
    \A message \in CheckedDerivativesMarketOperationTsPlusQuoteTenLevelsMessage :
        LET read == DecodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(EncodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Negotiated Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesNegotiatedTradeMessage ==
    \A message \in CheckedDerivativesNegotiatedTradeMessage :
        LET read == DecodeDerivativesNegotiatedTradeMessage(EncodeDerivativesNegotiatedTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Market Operation Ts Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesMarketOperationTsMessage ==
    \A message \in CheckedDerivativesMarketOperationTsMessage :
        LET read == DecodeDerivativesMarketOperationTsMessage(EncodeDerivativesMarketOperationTsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Issue Closing Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesIssueClosingMessage ==
    \A message \in CheckedDerivativesIssueClosingMessage :
        LET read == DecodeDerivativesIssueClosingMessage(EncodeDerivativesIssueClosingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Market Operation Schedule Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesMarketOperationScheduleMessage ==
    \A message \in CheckedDerivativesMarketOperationScheduleMessage :
        LET read == DecodeDerivativesMarketOperationScheduleMessage(EncodeDerivativesMarketOperationScheduleMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Dynamic Upper Lower Limit Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesDynamicUpperLowerLimitMessage ==
    \A message \in CheckedDerivativesDynamicUpperLowerLimitMessage :
        LET read == DecodeDerivativesDynamicUpperLowerLimitMessage(EncodeDerivativesDynamicUpperLowerLimitMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Price Limit Range Increase Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesPriceLimitRangeIncreaseMessage ==
    \A message \in CheckedDerivativesPriceLimitRangeIncreaseMessage :
        LET read == DecodeDerivativesPriceLimitRangeIncreaseMessage(EncodeDerivativesPriceLimitRangeIncreaseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Quantity Allocation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesQuantityAllocationMessage ==
    \A message \in CheckedDerivativesQuantityAllocationMessage :
        LET read == DecodeDerivativesQuantityAllocationMessage(EncodeDerivativesQuantityAllocationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Group Order Acceptance Halt Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesGroupOrderAcceptanceHaltMessage ==
    \A message \in CheckedDerivativesGroupOrderAcceptanceHaltMessage :
        LET read == DecodeDerivativesGroupOrderAcceptanceHaltMessage(EncodeDerivativesGroupOrderAcceptanceHaltMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Batch Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesBatchDataMessage ==
    \A message \in CheckedDerivativesBatchDataMessage :
        LET read == DecodeDerivativesBatchDataMessage(EncodeDerivativesBatchDataMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Equity Derivatives Adjustment Details Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEquityDerivativesAdjustmentDetailsMessage ==
    \A message \in CheckedEquityDerivativesAdjustmentDetailsMessage :
        LET read == DecodeEquityDerivativesAdjustmentDetailsMessage(EncodeEquityDerivativesAdjustmentDetailsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Futures Settlement Reference Ktb Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommodityFuturesSettlementReferenceKtbMessage ==
    \A message \in CheckedCommodityFuturesSettlementReferenceKtbMessage :
        LET read == DecodeCommodityFuturesSettlementReferenceKtbMessage(EncodeCommodityFuturesSettlementReferenceKtbMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Investor Activities Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesInvestorActivitiesMessage ==
    \A message \in CheckedDerivativesInvestorActivitiesMessage :
        LET read == DecodeDerivativesInvestorActivitiesMessage(EncodeDerivativesInvestorActivitiesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Derivatives Open Interest Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDerivativesOpenInterestMessage ==
    \A message \in CheckedDerivativesOpenInterestMessage :
        LET read == DecodeDerivativesOpenInterestMessage(EncodeDerivativesOpenInterestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Settled Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesSettledPriceMessage ==
    \A message \in CheckedFuturesSettledPriceMessage :
        LET read == DecodeFuturesSettledPriceMessage(EncodeFuturesSettledPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Options Base Price Of Clearing Margins Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionsBasePriceOfClearingMarginsMessage ==
    \A message \in CheckedOptionsBasePriceOfClearingMarginsMessage :
        LET read == DecodeOptionsBasePriceOfClearingMarginsMessage(EncodeOptionsBasePriceOfClearingMarginsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Options Implied Volatility Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionsImpliedVolatilityMessage ==
    \A message \in CheckedOptionsImpliedVolatilityMessage :
        LET read == DecodeOptionsImpliedVolatilityMessage(EncodeOptionsImpliedVolatilityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Options Sensitivity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionsSensitivityMessage ==
    \A message \in CheckedOptionsSensitivityMessage :
        LET read == DecodeOptionsSensitivityMessage(EncodeOptionsSensitivityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Futures Spot Settlement Reference Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommodityFuturesSpotSettlementReferenceMessage ==
    \A message \in CheckedCommodityFuturesSpotSettlementReferenceMessage :
        LET read == DecodeCommodityFuturesSpotSettlementReferenceMessage(EncodeCommodityFuturesSpotSettlementReferenceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Daily Disclosed Rfr Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDailyDisclosedRfrMessage ==
    \A message \in CheckedDailyDisclosedRfrMessage :
        LET read == DecodeDailyDisclosedRfrMessage(EncodeDailyDisclosedRfrMessage(message))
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

(* A Payload is selected by the Tr Code it is written under *)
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

(* Five Levels laid out: what each field holds, and the bytes the model sends it as *)
LaidFiveLevels ==
    << [ value |-> [ askPrice       |-> Placed(1, 9),
                     bidPrice       |-> Placed(10, 9),
                     askVolume      |-> Placed(19, 9),
                     bidVolume      |-> Placed(28, 9),
                     askOrderCounts |-> Placed(37, 5),
                     bidOrderCounts |-> Placed(42, 5) ],
         sent  |-> Placed(1, 46) ] >>

(* Five Levels writes every byte where the model places it, and reads it from there *)
LayoutFiveLevels ==
    \A at \in DOMAIN LaidFiveLevels :
        LET laid == LaidFiveLevels[at]
            read == DecodeFiveLevels(laid.sent)
        IN  /\ EncodeFiveLevels(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Quote Five Levels Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesQuoteFiveLevelsMessage ==
    LET first ==
            [ messageSequenceNumber         |-> Placed(1, 8),
              boardId                       |-> Placed(9, 2),
              sessionId                     |-> Placed(11, 2),
              isinCode                      |-> Placed(13, 12),
              aDesignatedNumberForAnIssue   |-> Placed(25, 6),
              processingTimeOfTradingSystem |-> Placed(31, 12),
              fiveLevels                    |-> <<LaidFiveLevels[1].value, LaidFiveLevels[1].value, LaidFiveLevels[1].value, LaidFiveLevels[1].value, LaidFiveLevels[1].value>>,
              askTotalVolume                |-> Placed(273, 9),
              bidTotalVolume                |-> Placed(282, 9),
              askPriceValidCounts           |-> Placed(291, 5),
              bidPriceValidCounts           |-> Placed(296, 5),
              estimatedTradingPrice         |-> Placed(301, 9),
              estimatedTradingVolume        |-> Placed(310, 9),
              endKeyword                    |-> Placed(319, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 42) \o LaidFiveLevels[1].sent \o LaidFiveLevels[1].sent \o LaidFiveLevels[1].sent \o LaidFiveLevels[1].sent \o LaidFiveLevels[1].sent \o Placed(273, 47) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssue = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.askTotalVolume = Paged(273, 9), !.bidTotalVolume = Paged(282, 9), !.askPriceValidCounts = Paged(291, 5), !.bidPriceValidCounts = Paged(296, 5), !.estimatedTradingPrice = Paged(301, 9), !.estimatedTradingVolume = Paged(310, 9), !.endKeyword = Paged(319, 1)],
         sent  |-> Paged(1, 42) \o LaidFiveLevels[1].sent \o LaidFiveLevels[1].sent \o LaidFiveLevels[1].sent \o LaidFiveLevels[1].sent \o LaidFiveLevels[1].sent \o Paged(273, 47) ] >>

(* Derivatives Quote Five Levels Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesQuoteFiveLevelsMessage ==
    \A at \in DOMAIN LaidDerivativesQuoteFiveLevelsMessage :
        LET laid == LaidDerivativesQuoteFiveLevelsMessage[at]
            read == DecodeDerivativesQuoteFiveLevelsMessage(laid.sent)
        IN  /\ EncodeDerivativesQuoteFiveLevelsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ten Levels laid out: what each field holds, and the bytes the model sends it as *)
LaidTenLevels ==
    << [ value |-> [ askPrice       |-> Placed(1, 9),
                     bidPrice       |-> Placed(10, 9),
                     askVolume      |-> Placed(19, 9),
                     bidVolume      |-> Placed(28, 9),
                     askOrderCounts |-> Placed(37, 5),
                     bidOrderCounts |-> Placed(42, 5) ],
         sent  |-> Placed(1, 46) ] >>

(* Ten Levels writes every byte where the model places it, and reads it from there *)
LayoutTenLevels ==
    \A at \in DOMAIN LaidTenLevels :
        LET laid == LaidTenLevels[at]
            read == DecodeTenLevels(laid.sent)
        IN  /\ EncodeTenLevels(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Quote Ten Levels Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesQuoteTenLevelsMessage ==
    LET first ==
            [ messageSequenceNumber         |-> Placed(1, 8),
              boardId                       |-> Placed(9, 2),
              sessionId                     |-> Placed(11, 2),
              isinCode                      |-> Placed(13, 12),
              aDesignatedNumberForAnIssue   |-> Placed(25, 6),
              processingTimeOfTradingSystem |-> Placed(31, 12),
              tenLevels                     |-> <<LaidTenLevels[1].value, LaidTenLevels[1].value, LaidTenLevels[1].value, LaidTenLevels[1].value, LaidTenLevels[1].value, LaidTenLevels[1].value, LaidTenLevels[1].value, LaidTenLevels[1].value, LaidTenLevels[1].value, LaidTenLevels[1].value>>,
              askTotalVolume                |-> Placed(503, 9),
              bidTotalVolume                |-> Placed(512, 9),
              askPriceValidCounts           |-> Placed(521, 5),
              bidPriceValidCounts           |-> Placed(526, 5),
              estimatedTradingPrice         |-> Placed(531, 9),
              estimatedTradingVolume        |-> Placed(540, 9),
              endKeyword                    |-> Placed(549, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 42) \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o Placed(503, 47) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssue = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.askTotalVolume = Paged(503, 9), !.bidTotalVolume = Paged(512, 9), !.askPriceValidCounts = Paged(521, 5), !.bidPriceValidCounts = Paged(526, 5), !.estimatedTradingPrice = Paged(531, 9), !.estimatedTradingVolume = Paged(540, 9), !.endKeyword = Paged(549, 1)],
         sent  |-> Paged(1, 42) \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o LaidTenLevels[1].sent \o Paged(503, 47) ] >>

(* Derivatives Quote Ten Levels Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesQuoteTenLevelsMessage ==
    \A at \in DOMAIN LaidDerivativesQuoteTenLevelsMessage :
        LET laid == LaidDerivativesQuoteTenLevelsMessage[at]
            read == DecodeDerivativesQuoteTenLevelsMessage(laid.sent)
        IN  /\ EncodeDerivativesQuoteTenLevelsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Five Levels laid out: what each field holds, and the bytes the model sends it as *)
LaidFiveLevels2 ==
    << [ value |-> [ askPrice       |-> Placed(1, 9),
                     bidPrice       |-> Placed(10, 9),
                     askVolume      |-> Placed(19, 9),
                     bidVolume      |-> Placed(28, 9),
                     askOrderCounts |-> Placed(37, 5),
                     bidOrderCounts |-> Placed(42, 5) ],
         sent  |-> Placed(1, 46) ] >>

(* Five Levels writes every byte where the model places it, and reads it from there *)
LayoutFiveLevels2 ==
    \A at \in DOMAIN LaidFiveLevels2 :
        LET laid == LaidFiveLevels2[at]
            read == DecodeFiveLevels2(laid.sent)
        IN  /\ EncodeFiveLevels2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Snapshot Five Levels Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesSnapshotFiveLevelsMessage ==
    LET first ==
            [ boardId                          |-> Placed(1, 2),
              sessionId                        |-> Placed(3, 2),
              isinCode                         |-> Placed(5, 12),
              aDesignatedNumberForAnIssue      |-> Placed(17, 6),
              upperLimitPrice                  |-> Placed(23, 9),
              lowerLimitPrice                  |-> Placed(32, 9),
              tradingPrice                     |-> Placed(41, 9),
              nearbyMonthContractTradingPrice  |-> Placed(50, 9),
              distantMonthContractTradingPrice |-> Placed(59, 9),
              openingPrice                     |-> Placed(68, 9),
              todaysHigh                       |-> Placed(77, 9),
              todaysLow                        |-> Placed(86, 9),
              openInterest                     |-> Placed(95, 10),
              accumulatedTradingVolume         |-> Placed(105, 12),
              accumulatedTradingValue          |-> Placed(117, 22),
              finalAskBidTypeCode              |-> Placed(139, 1),
              fiveLevels                       |-> <<LaidFiveLevels2[1].value, LaidFiveLevels2[1].value, LaidFiveLevels2[1].value, LaidFiveLevels2[1].value, LaidFiveLevels2[1].value>>,
              askTotalVolume                   |-> Placed(370, 9),
              bidTotalVolume                   |-> Placed(379, 9),
              askPriceValidCounts              |-> Placed(388, 5),
              bidPriceValidCounts              |-> Placed(393, 5),
              estimatedTradingPrice            |-> Placed(398, 9),
              estimatedTradingVolume           |-> Placed(407, 9),
              endKeyword                       |-> Placed(416, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 139) \o LaidFiveLevels2[1].sent \o LaidFiveLevels2[1].sent \o LaidFiveLevels2[1].sent \o LaidFiveLevels2[1].sent \o LaidFiveLevels2[1].sent \o Placed(370, 47) ],
       [ value |-> [first EXCEPT !.boardId = Paged(1, 2), !.sessionId = Paged(3, 2), !.isinCode = Paged(5, 12), !.aDesignatedNumberForAnIssue = Paged(17, 6), !.upperLimitPrice = Paged(23, 9), !.lowerLimitPrice = Paged(32, 9), !.tradingPrice = Paged(41, 9), !.nearbyMonthContractTradingPrice = Paged(50, 9), !.distantMonthContractTradingPrice = Paged(59, 9), !.openingPrice = Paged(68, 9), !.todaysHigh = Paged(77, 9), !.todaysLow = Paged(86, 9), !.openInterest = Paged(95, 10), !.accumulatedTradingVolume = Paged(105, 12), !.accumulatedTradingValue = Paged(117, 22), !.finalAskBidTypeCode = Paged(139, 1), !.askTotalVolume = Paged(370, 9), !.bidTotalVolume = Paged(379, 9), !.askPriceValidCounts = Paged(388, 5), !.bidPriceValidCounts = Paged(393, 5), !.estimatedTradingPrice = Paged(398, 9), !.estimatedTradingVolume = Paged(407, 9), !.endKeyword = Paged(416, 1)],
         sent  |-> Paged(1, 139) \o LaidFiveLevels2[1].sent \o LaidFiveLevels2[1].sent \o LaidFiveLevels2[1].sent \o LaidFiveLevels2[1].sent \o LaidFiveLevels2[1].sent \o Paged(370, 47) ] >>

(* Derivatives Snapshot Five Levels Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesSnapshotFiveLevelsMessage ==
    \A at \in DOMAIN LaidDerivativesSnapshotFiveLevelsMessage :
        LET laid == LaidDerivativesSnapshotFiveLevelsMessage[at]
            read == DecodeDerivativesSnapshotFiveLevelsMessage(laid.sent)
        IN  /\ EncodeDerivativesSnapshotFiveLevelsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ten Levels laid out: what each field holds, and the bytes the model sends it as *)
LaidTenLevels2 ==
    << [ value |-> [ askPrice       |-> Placed(1, 9),
                     bidPrice       |-> Placed(10, 9),
                     askVolume      |-> Placed(19, 9),
                     bidVolume      |-> Placed(28, 9),
                     askOrderCounts |-> Placed(37, 5),
                     bidOrderCounts |-> Placed(42, 5) ],
         sent  |-> Placed(1, 46) ] >>

(* Ten Levels writes every byte where the model places it, and reads it from there *)
LayoutTenLevels2 ==
    \A at \in DOMAIN LaidTenLevels2 :
        LET laid == LaidTenLevels2[at]
            read == DecodeTenLevels2(laid.sent)
        IN  /\ EncodeTenLevels2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Snapshot Ten Levels Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesSnapshotTenLevelsMessage ==
    LET first ==
            [ boardId                          |-> Placed(1, 2),
              sessionId                        |-> Placed(3, 2),
              isinCode                         |-> Placed(5, 12),
              aDesignatedNumberForAnIssue      |-> Placed(17, 6),
              upperLimitPrice                  |-> Placed(23, 9),
              lowerLimitPrice                  |-> Placed(32, 9),
              tradingPrice                     |-> Placed(41, 9),
              nearbyMonthContractTradingPrice  |-> Placed(50, 9),
              distantMonthContractTradingPrice |-> Placed(59, 9),
              openingPrice                     |-> Placed(68, 9),
              todaysHigh                       |-> Placed(77, 9),
              todaysLow                        |-> Placed(86, 9),
              openInterest                     |-> Placed(95, 10),
              accumulatedTradingVolume         |-> Placed(105, 12),
              accumulatedTradingValue          |-> Placed(117, 22),
              finalAskBidTypeCode              |-> Placed(139, 1),
              tenLevels                        |-> <<LaidTenLevels2[1].value, LaidTenLevels2[1].value, LaidTenLevels2[1].value, LaidTenLevels2[1].value, LaidTenLevels2[1].value, LaidTenLevels2[1].value, LaidTenLevels2[1].value, LaidTenLevels2[1].value, LaidTenLevels2[1].value, LaidTenLevels2[1].value>>,
              askTotalVolume                   |-> Placed(600, 9),
              bidTotalVolume                   |-> Placed(609, 9),
              askPriceValidCounts              |-> Placed(618, 5),
              bidPriceValidCounts              |-> Placed(623, 5),
              estimatedTradingPrice            |-> Placed(628, 9),
              estimatedTradingVolume           |-> Placed(637, 9),
              endKeyword                       |-> Placed(646, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 139) \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o Placed(600, 47) ],
       [ value |-> [first EXCEPT !.boardId = Paged(1, 2), !.sessionId = Paged(3, 2), !.isinCode = Paged(5, 12), !.aDesignatedNumberForAnIssue = Paged(17, 6), !.upperLimitPrice = Paged(23, 9), !.lowerLimitPrice = Paged(32, 9), !.tradingPrice = Paged(41, 9), !.nearbyMonthContractTradingPrice = Paged(50, 9), !.distantMonthContractTradingPrice = Paged(59, 9), !.openingPrice = Paged(68, 9), !.todaysHigh = Paged(77, 9), !.todaysLow = Paged(86, 9), !.openInterest = Paged(95, 10), !.accumulatedTradingVolume = Paged(105, 12), !.accumulatedTradingValue = Paged(117, 22), !.finalAskBidTypeCode = Paged(139, 1), !.askTotalVolume = Paged(600, 9), !.bidTotalVolume = Paged(609, 9), !.askPriceValidCounts = Paged(618, 5), !.bidPriceValidCounts = Paged(623, 5), !.estimatedTradingPrice = Paged(628, 9), !.estimatedTradingVolume = Paged(637, 9), !.endKeyword = Paged(646, 1)],
         sent  |-> Paged(1, 139) \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o LaidTenLevels2[1].sent \o Paged(600, 47) ] >>

(* Derivatives Snapshot Ten Levels Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesSnapshotTenLevelsMessage ==
    \A at \in DOMAIN LaidDerivativesSnapshotTenLevelsMessage :
        LET laid == LaidDerivativesSnapshotTenLevelsMessage[at]
            read == DecodeDerivativesSnapshotTenLevelsMessage(laid.sent)
        IN  /\ EncodeDerivativesSnapshotTenLevelsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Order Filled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesOrderFilledMessage ==
    << [ value |-> [ messageSequenceNumber            |-> Placed(1, 8),
                     boardId                          |-> Placed(9, 2),
                     sessionId                        |-> Placed(11, 2),
                     isinCode                         |-> Placed(13, 12),
                     aDesignatedNumberForAnIssue      |-> Placed(25, 6),
                     processingTimeOfTradingSystem    |-> Placed(31, 12),
                     tradingPrice                     |-> Placed(43, 9),
                     tradingVolume                    |-> Placed(52, 9),
                     nearbyMonthContractTradingPrice  |-> Placed(61, 9),
                     distantMonthContractTradingPrice |-> Placed(70, 9),
                     openingPrice                     |-> Placed(79, 9),
                     todaysHigh                       |-> Placed(88, 9),
                     todaysLow                        |-> Placed(97, 9),
                     previousPrice                    |-> Placed(106, 9),
                     accumulatedTradingVolume         |-> Placed(115, 12),
                     accumulatedTradingValue          |-> Placed(127, 22),
                     finalAskBidTypeCode              |-> Placed(149, 1),
                     upperLimitOfDynamicPriceRange    |-> Placed(150, 9),
                     lowerLimitOfDynamicPriceRange    |-> Placed(159, 9),
                     endKeyword                       |-> Placed(168, 1) ],
         sent  |-> Placed(1, 168) ] >>

(* Derivatives Order Filled Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesOrderFilledMessage ==
    \A at \in DOMAIN LaidDerivativesOrderFilledMessage :
        LET laid == LaidDerivativesOrderFilledMessage[at]
            read == DecodeDerivativesOrderFilledMessage(laid.sent)
        IN  /\ EncodeDerivativesOrderFilledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Five Levels laid out: what each field holds, and the bytes the model sends it as *)
LaidFiveLevels3 ==
    << [ value |-> [ askPrice       |-> Placed(1, 9),
                     bidPrice       |-> Placed(10, 9),
                     askVolume      |-> Placed(19, 9),
                     bidVolume      |-> Placed(28, 9),
                     askOrderCounts |-> Placed(37, 5),
                     bidOrderCounts |-> Placed(42, 5) ],
         sent  |-> Placed(1, 46) ] >>

(* Five Levels writes every byte where the model places it, and reads it from there *)
LayoutFiveLevels3 ==
    \A at \in DOMAIN LaidFiveLevels3 :
        LET laid == LaidFiveLevels3[at]
            read == DecodeFiveLevels3(laid.sent)
        IN  /\ EncodeFiveLevels3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Order Filled Plus Quote Five Levels Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage ==
    LET first ==
            [ messageSequenceNumber            |-> Placed(1, 8),
              boardId                          |-> Placed(9, 2),
              sessionId                        |-> Placed(11, 2),
              isinCode                         |-> Placed(13, 12),
              aDesignatedNumberForAnIssue      |-> Placed(25, 6),
              processingTimeOfTradingSystem    |-> Placed(31, 12),
              tradingPrice                     |-> Placed(43, 9),
              tradingVolume                    |-> Placed(52, 9),
              nearbyMonthContractTradingPrice  |-> Placed(61, 9),
              distantMonthContractTradingPrice |-> Placed(70, 9),
              openingPrice                     |-> Placed(79, 9),
              todaysHigh                       |-> Placed(88, 9),
              todaysLow                        |-> Placed(97, 9),
              previousPrice                    |-> Placed(106, 9),
              accumulatedTradingVolume         |-> Placed(115, 12),
              accumulatedTradingValue          |-> Placed(127, 22),
              finalAskBidTypeCode              |-> Placed(149, 1),
              upperLimitOfDynamicPriceRange    |-> Placed(150, 9),
              lowerLimitOfDynamicPriceRange    |-> Placed(159, 9),
              fiveLevels                       |-> <<LaidFiveLevels3[1].value, LaidFiveLevels3[1].value, LaidFiveLevels3[1].value, LaidFiveLevels3[1].value, LaidFiveLevels3[1].value>>,
              askTotalVolume                   |-> Placed(398, 9),
              bidTotalVolume                   |-> Placed(407, 9),
              askPriceValidCounts              |-> Placed(416, 5),
              bidPriceValidCounts              |-> Placed(421, 5),
              endKeyword                       |-> Placed(426, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 167) \o LaidFiveLevels3[1].sent \o LaidFiveLevels3[1].sent \o LaidFiveLevels3[1].sent \o LaidFiveLevels3[1].sent \o LaidFiveLevels3[1].sent \o Placed(398, 29) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssue = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.tradingPrice = Paged(43, 9), !.tradingVolume = Paged(52, 9), !.nearbyMonthContractTradingPrice = Paged(61, 9), !.distantMonthContractTradingPrice = Paged(70, 9), !.openingPrice = Paged(79, 9), !.todaysHigh = Paged(88, 9), !.todaysLow = Paged(97, 9), !.previousPrice = Paged(106, 9), !.accumulatedTradingVolume = Paged(115, 12), !.accumulatedTradingValue = Paged(127, 22), !.finalAskBidTypeCode = Paged(149, 1), !.upperLimitOfDynamicPriceRange = Paged(150, 9), !.lowerLimitOfDynamicPriceRange = Paged(159, 9), !.askTotalVolume = Paged(398, 9), !.bidTotalVolume = Paged(407, 9), !.askPriceValidCounts = Paged(416, 5), !.bidPriceValidCounts = Paged(421, 5), !.endKeyword = Paged(426, 1)],
         sent  |-> Paged(1, 167) \o LaidFiveLevels3[1].sent \o LaidFiveLevels3[1].sent \o LaidFiveLevels3[1].sent \o LaidFiveLevels3[1].sent \o LaidFiveLevels3[1].sent \o Paged(398, 29) ] >>

(* Derivatives Order Filled Plus Quote Five Levels Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesOrderFilledPlusQuoteFiveLevelsMessage ==
    \A at \in DOMAIN LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage :
        LET laid == LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[at]
            read == DecodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(laid.sent)
        IN  /\ EncodeDerivativesOrderFilledPlusQuoteFiveLevelsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ten Levels laid out: what each field holds, and the bytes the model sends it as *)
LaidTenLevels3 ==
    << [ value |-> [ askPrice       |-> Placed(1, 9),
                     bidPrice       |-> Placed(10, 9),
                     askVolume      |-> Placed(19, 9),
                     bidVolume      |-> Placed(28, 9),
                     askOrderCounts |-> Placed(37, 5),
                     bidOrderCounts |-> Placed(42, 5) ],
         sent  |-> Placed(1, 46) ] >>

(* Ten Levels writes every byte where the model places it, and reads it from there *)
LayoutTenLevels3 ==
    \A at \in DOMAIN LaidTenLevels3 :
        LET laid == LaidTenLevels3[at]
            read == DecodeTenLevels3(laid.sent)
        IN  /\ EncodeTenLevels3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Order Filled Plus Quote Ten Levels Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage ==
    LET first ==
            [ messageSequenceNumber            |-> Placed(1, 8),
              boardId                          |-> Placed(9, 2),
              sessionId                        |-> Placed(11, 2),
              isinCode                         |-> Placed(13, 12),
              aDesignatedNumberForAnIssue      |-> Placed(25, 6),
              processingTimeOfTradingSystem    |-> Placed(31, 12),
              tradingPrice                     |-> Placed(43, 9),
              tradingVolume                    |-> Placed(52, 9),
              nearbyMonthContractTradingPrice  |-> Placed(61, 9),
              distantMonthContractTradingPrice |-> Placed(70, 9),
              openingPrice                     |-> Placed(79, 9),
              todaysHigh                       |-> Placed(88, 9),
              todaysLow                        |-> Placed(97, 9),
              previousPrice                    |-> Placed(106, 9),
              accumulatedTradingVolume         |-> Placed(115, 12),
              accumulatedTradingValue          |-> Placed(127, 22),
              finalAskBidTypeCode              |-> Placed(149, 1),
              upperLimitOfDynamicPriceRange    |-> Placed(150, 9),
              lowerLimitOfDynamicPriceRange    |-> Placed(159, 9),
              tenLevels                        |-> <<LaidTenLevels3[1].value, LaidTenLevels3[1].value, LaidTenLevels3[1].value, LaidTenLevels3[1].value, LaidTenLevels3[1].value, LaidTenLevels3[1].value, LaidTenLevels3[1].value, LaidTenLevels3[1].value, LaidTenLevels3[1].value, LaidTenLevels3[1].value>>,
              askTotalVolume                   |-> Placed(628, 9),
              bidTotalVolume                   |-> Placed(637, 9),
              askPriceValidCounts              |-> Placed(646, 5),
              bidPriceValidCounts              |-> Placed(651, 5),
              endKeyword                       |-> Placed(656, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 167) \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o Placed(628, 29) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssue = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.tradingPrice = Paged(43, 9), !.tradingVolume = Paged(52, 9), !.nearbyMonthContractTradingPrice = Paged(61, 9), !.distantMonthContractTradingPrice = Paged(70, 9), !.openingPrice = Paged(79, 9), !.todaysHigh = Paged(88, 9), !.todaysLow = Paged(97, 9), !.previousPrice = Paged(106, 9), !.accumulatedTradingVolume = Paged(115, 12), !.accumulatedTradingValue = Paged(127, 22), !.finalAskBidTypeCode = Paged(149, 1), !.upperLimitOfDynamicPriceRange = Paged(150, 9), !.lowerLimitOfDynamicPriceRange = Paged(159, 9), !.askTotalVolume = Paged(628, 9), !.bidTotalVolume = Paged(637, 9), !.askPriceValidCounts = Paged(646, 5), !.bidPriceValidCounts = Paged(651, 5), !.endKeyword = Paged(656, 1)],
         sent  |-> Paged(1, 167) \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o LaidTenLevels3[1].sent \o Paged(628, 29) ] >>

(* Derivatives Order Filled Plus Quote Ten Levels Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesOrderFilledPlusQuoteTenLevelsMessage ==
    \A at \in DOMAIN LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage :
        LET laid == LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage[at]
            read == DecodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(laid.sent)
        IN  /\ EncodeDerivativesOrderFilledPlusQuoteTenLevelsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Five Levels laid out: what each field holds, and the bytes the model sends it as *)
LaidFiveLevels4 ==
    << [ value |-> [ askPrice       |-> Placed(1, 9),
                     bidPrice       |-> Placed(10, 9),
                     askVolume      |-> Placed(19, 9),
                     bidVolume      |-> Placed(28, 9),
                     askOrderCounts |-> Placed(37, 5),
                     bidOrderCounts |-> Placed(42, 5) ],
         sent  |-> Placed(1, 46) ] >>

(* Five Levels writes every byte where the model places it, and reads it from there *)
LayoutFiveLevels4 ==
    \A at \in DOMAIN LaidFiveLevels4 :
        LET laid == LaidFiveLevels4[at]
            read == DecodeFiveLevels4(laid.sent)
        IN  /\ EncodeFiveLevels4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Market Operation Ts Plus Quote Five Levels Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ==
    LET first ==
            [ messageSequenceNumber         |-> Placed(1, 8),
              boardId                       |-> Placed(9, 2),
              sessionId                     |-> Placed(11, 2),
              isinCode                      |-> Placed(13, 12),
              aDesignatedNumberForAnIssue   |-> Placed(25, 6),
              processingTimeOfTradingSystem |-> Placed(31, 12),
              boardEventId                  |-> Placed(43, 3),
              startTimeOfABoardEvent        |-> Placed(46, 9),
              boardEventGroupCode           |-> Placed(55, 5),
              upperLimitOfDynamicPriceRange |-> Placed(60, 9),
              lowerLimitOfDynamicPriceRange |-> Placed(69, 9),
              fiveLevels                    |-> <<LaidFiveLevels4[1].value, LaidFiveLevels4[1].value, LaidFiveLevels4[1].value, LaidFiveLevels4[1].value, LaidFiveLevels4[1].value>>,
              askTotalVolume                |-> Placed(308, 9),
              bidTotalVolume                |-> Placed(317, 9),
              askPriceValidCounts           |-> Placed(326, 5),
              bidPriceValidCounts           |-> Placed(331, 5),
              estimatedTradingPrice         |-> Placed(336, 9),
              estimatedTradingVolume        |-> Placed(345, 9),
              endKeyword                    |-> Placed(354, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 77) \o LaidFiveLevels4[1].sent \o LaidFiveLevels4[1].sent \o LaidFiveLevels4[1].sent \o LaidFiveLevels4[1].sent \o LaidFiveLevels4[1].sent \o Placed(308, 47) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssue = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.boardEventId = Paged(43, 3), !.startTimeOfABoardEvent = Paged(46, 9), !.boardEventGroupCode = Paged(55, 5), !.upperLimitOfDynamicPriceRange = Paged(60, 9), !.lowerLimitOfDynamicPriceRange = Paged(69, 9), !.askTotalVolume = Paged(308, 9), !.bidTotalVolume = Paged(317, 9), !.askPriceValidCounts = Paged(326, 5), !.bidPriceValidCounts = Paged(331, 5), !.estimatedTradingPrice = Paged(336, 9), !.estimatedTradingVolume = Paged(345, 9), !.endKeyword = Paged(354, 1)],
         sent  |-> Paged(1, 77) \o LaidFiveLevels4[1].sent \o LaidFiveLevels4[1].sent \o LaidFiveLevels4[1].sent \o LaidFiveLevels4[1].sent \o LaidFiveLevels4[1].sent \o Paged(308, 47) ] >>

(* Derivatives Market Operation Ts Plus Quote Five Levels Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage ==
    \A at \in DOMAIN LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage :
        LET laid == LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[at]
            read == DecodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(laid.sent)
        IN  /\ EncodeDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ten Levels laid out: what each field holds, and the bytes the model sends it as *)
LaidTenLevels4 ==
    << [ value |-> [ askPrice       |-> Placed(1, 9),
                     bidPrice       |-> Placed(10, 9),
                     askVolume      |-> Placed(19, 9),
                     bidVolume      |-> Placed(28, 9),
                     askOrderCounts |-> Placed(37, 5),
                     bidOrderCounts |-> Placed(42, 5) ],
         sent  |-> Placed(1, 46) ] >>

(* Ten Levels writes every byte where the model places it, and reads it from there *)
LayoutTenLevels4 ==
    \A at \in DOMAIN LaidTenLevels4 :
        LET laid == LaidTenLevels4[at]
            read == DecodeTenLevels4(laid.sent)
        IN  /\ EncodeTenLevels4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Market Operation Ts Plus Quote Ten Levels Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage ==
    LET first ==
            [ messageSequenceNumber         |-> Placed(1, 8),
              boardId                       |-> Placed(9, 2),
              sessionId                     |-> Placed(11, 2),
              isinCode                      |-> Placed(13, 12),
              aDesignatedNumberForAnIssue   |-> Placed(25, 6),
              processingTimeOfTradingSystem |-> Placed(31, 12),
              boardEventId                  |-> Placed(43, 3),
              startTimeOfABoardEvent        |-> Placed(46, 9),
              boardEventGroupCode           |-> Placed(55, 5),
              upperLimitOfDynamicPriceRange |-> Placed(60, 9),
              lowerLimitOfDynamicPriceRange |-> Placed(69, 9),
              tenLevels                     |-> <<LaidTenLevels4[1].value, LaidTenLevels4[1].value, LaidTenLevels4[1].value, LaidTenLevels4[1].value, LaidTenLevels4[1].value, LaidTenLevels4[1].value, LaidTenLevels4[1].value, LaidTenLevels4[1].value, LaidTenLevels4[1].value, LaidTenLevels4[1].value>>,
              askTotalVolume                |-> Placed(538, 9),
              bidTotalVolume                |-> Placed(547, 9),
              askPriceValidCounts           |-> Placed(556, 5),
              bidPriceValidCounts           |-> Placed(561, 5),
              estimatedTradingPrice         |-> Placed(566, 9),
              estimatedTradingVolume        |-> Placed(575, 9),
              endKeyword                    |-> Placed(584, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 77) \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o Placed(538, 47) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.boardId = Paged(9, 2), !.sessionId = Paged(11, 2), !.isinCode = Paged(13, 12), !.aDesignatedNumberForAnIssue = Paged(25, 6), !.processingTimeOfTradingSystem = Paged(31, 12), !.boardEventId = Paged(43, 3), !.startTimeOfABoardEvent = Paged(46, 9), !.boardEventGroupCode = Paged(55, 5), !.upperLimitOfDynamicPriceRange = Paged(60, 9), !.lowerLimitOfDynamicPriceRange = Paged(69, 9), !.askTotalVolume = Paged(538, 9), !.bidTotalVolume = Paged(547, 9), !.askPriceValidCounts = Paged(556, 5), !.bidPriceValidCounts = Paged(561, 5), !.estimatedTradingPrice = Paged(566, 9), !.estimatedTradingVolume = Paged(575, 9), !.endKeyword = Paged(584, 1)],
         sent  |-> Paged(1, 77) \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o LaidTenLevels4[1].sent \o Paged(538, 47) ] >>

(* Derivatives Market Operation Ts Plus Quote Ten Levels Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesMarketOperationTsPlusQuoteTenLevelsMessage ==
    \A at \in DOMAIN LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage :
        LET laid == LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage[at]
            read == DecodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(laid.sent)
        IN  /\ EncodeDerivativesMarketOperationTsPlusQuoteTenLevelsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Negotiated Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesNegotiatedTradeMessage ==
    << [ value |-> [ isinCode                      |-> Placed(1, 12),
                     aDesignatedNumberForAnIssue   |-> Placed(13, 6),
                     totalAccumulatedTradingVolume |-> Placed(19, 15),
                     totalAccumulatedTradingValue  |-> Placed(34, 22),
                     endKeyword                    |-> Placed(56, 1) ],
         sent  |-> Placed(1, 56) ] >>

(* Derivatives Negotiated Trade Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesNegotiatedTradeMessage ==
    \A at \in DOMAIN LaidDerivativesNegotiatedTradeMessage :
        LET laid == LaidDerivativesNegotiatedTradeMessage[at]
            read == DecodeDerivativesNegotiatedTradeMessage(laid.sent)
        IN  /\ EncodeDerivativesNegotiatedTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Market Operation Ts Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesMarketOperationTsMessage ==
    << [ value |-> [ messageSequenceNumber         |-> Placed(1, 8),
                     boardId                       |-> Placed(9, 2),
                     sessionId                     |-> Placed(11, 2),
                     isinCode                      |-> Placed(13, 12),
                     aDesignatedNumberForAnIssue   |-> Placed(25, 6),
                     processingTimeOfTradingSystem |-> Placed(31, 12),
                     boardEventId                  |-> Placed(43, 3),
                     startTimeOfABoardEvent        |-> Placed(46, 9),
                     boardEventGroupCode           |-> Placed(55, 5),
                     tradingHaltReasonCode         |-> Placed(60, 3),
                     endKeyword                    |-> Placed(63, 1) ],
         sent  |-> Placed(1, 63) ] >>

(* Derivatives Market Operation Ts Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesMarketOperationTsMessage ==
    \A at \in DOMAIN LaidDerivativesMarketOperationTsMessage :
        LET laid == LaidDerivativesMarketOperationTsMessage[at]
            read == DecodeDerivativesMarketOperationTsMessage(laid.sent)
        IN  /\ EncodeDerivativesMarketOperationTsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Issue Closing Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesIssueClosingMessage ==
    << [ value |-> [ messageSequenceNumber       |-> Placed(1, 8),
                     boardId                     |-> Placed(9, 2),
                     isinCode                    |-> Placed(11, 12),
                     aDesignatedNumberForAnIssue |-> Placed(23, 6),
                     closingPrice                |-> Placed(29, 9),
                     closingPriceTypeCode        |-> Placed(38, 1),
                     accumulatedTradingVolume    |-> Placed(39, 12),
                     accumulatedTradingValue     |-> Placed(51, 22),
                     endKeyword                  |-> Placed(73, 1) ],
         sent  |-> Placed(1, 73) ] >>

(* Derivatives Issue Closing Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesIssueClosingMessage ==
    \A at \in DOMAIN LaidDerivativesIssueClosingMessage :
        LET laid == LaidDerivativesIssueClosingMessage[at]
            read == DecodeDerivativesIssueClosingMessage(laid.sent)
        IN  /\ EncodeDerivativesIssueClosingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Market Operation Schedule Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesMarketOperationScheduleMessage ==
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

(* Derivatives Market Operation Schedule Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesMarketOperationScheduleMessage ==
    \A at \in DOMAIN LaidDerivativesMarketOperationScheduleMessage :
        LET laid == LaidDerivativesMarketOperationScheduleMessage[at]
            read == DecodeDerivativesMarketOperationScheduleMessage(laid.sent)
        IN  /\ EncodeDerivativesMarketOperationScheduleMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Dynamic Upper Lower Limit Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesDynamicUpperLowerLimitMessage ==
    << [ value |-> [ messageSequenceNumber         |-> Placed(1, 8),
                     boardId                       |-> Placed(9, 2),
                     isinCode                      |-> Placed(11, 12),
                     aDesignatedNumberForAnIssue   |-> Placed(23, 6),
                     processingTimeOfTradingSystem |-> Placed(29, 12),
                     dynamicPriceLimitTypeCode     |-> Placed(41, 1),
                     upperLimitOfDynamicPriceRange |-> Placed(42, 9),
                     lowerLimitOfDynamicPriceRange |-> Placed(51, 9),
                     endKeyword                    |-> Placed(60, 1) ],
         sent  |-> Placed(1, 60) ] >>

(* Derivatives Dynamic Upper Lower Limit Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesDynamicUpperLowerLimitMessage ==
    \A at \in DOMAIN LaidDerivativesDynamicUpperLowerLimitMessage :
        LET laid == LaidDerivativesDynamicUpperLowerLimitMessage[at]
            read == DecodeDerivativesDynamicUpperLowerLimitMessage(laid.sent)
        IN  /\ EncodeDerivativesDynamicUpperLowerLimitMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Price Limit Range Increase Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesPriceLimitRangeIncreaseMessage ==
    << [ value |-> [ messageSequenceNumber         |-> Placed(1, 8),
                     boardId                       |-> Placed(9, 2),
                     isinCode                      |-> Placed(11, 12),
                     aDesignatedNumberForAnIssue   |-> Placed(23, 6),
                     theTimeImposingAPriceLimit    |-> Placed(29, 9),
                     priceLimitExpansionUpperLimit |-> Placed(38, 2),
                     priceLimitExpansionLowerLimit |-> Placed(40, 2),
                     upperLimitPrice               |-> Placed(42, 9),
                     lowerLimitPrice               |-> Placed(51, 9),
                     endKeyword                    |-> Placed(60, 1) ],
         sent  |-> Placed(1, 60) ] >>

(* Derivatives Price Limit Range Increase Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesPriceLimitRangeIncreaseMessage ==
    \A at \in DOMAIN LaidDerivativesPriceLimitRangeIncreaseMessage :
        LET laid == LaidDerivativesPriceLimitRangeIncreaseMessage[at]
            read == DecodeDerivativesPriceLimitRangeIncreaseMessage(laid.sent)
        IN  /\ EncodeDerivativesPriceLimitRangeIncreaseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Quantity Allocation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesQuantityAllocationMessage ==
    << [ value |-> [ messageSequenceNumber       |-> Placed(1, 8),
                     boardId                     |-> Placed(9, 2),
                     isinCode                    |-> Placed(11, 12),
                     aDesignatedNumberForAnIssue |-> Placed(23, 6),
                     startEndOfAllocation        |-> Placed(29, 1),
                     allocationTypeCode          |-> Placed(30, 1),
                     timeWhenAllocationEnded     |-> Placed(31, 9),
                     endKeyword                  |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Derivatives Quantity Allocation Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesQuantityAllocationMessage ==
    \A at \in DOMAIN LaidDerivativesQuantityAllocationMessage :
        LET laid == LaidDerivativesQuantityAllocationMessage[at]
            read == DecodeDerivativesQuantityAllocationMessage(laid.sent)
        IN  /\ EncodeDerivativesQuantityAllocationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Group Order Acceptance Halt Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesGroupOrderAcceptanceHaltMessage ==
    << [ value |-> [ marketId                 |-> Placed(1, 3),
                     meGroupNumber            |-> Placed(4, 5),
                     boardId                  |-> Placed(9, 2),
                     boardEventId             |-> Placed(11, 3),
                     boardEventGroupCode      |-> Placed(14, 5),
                     boardEventProcessingTime |-> Placed(19, 9),
                     endKeyword               |-> Placed(28, 1) ],
         sent  |-> Placed(1, 28) ] >>

(* Derivatives Group Order Acceptance Halt Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesGroupOrderAcceptanceHaltMessage ==
    \A at \in DOMAIN LaidDerivativesGroupOrderAcceptanceHaltMessage :
        LET laid == LaidDerivativesGroupOrderAcceptanceHaltMessage[at]
            read == DecodeDerivativesGroupOrderAcceptanceHaltMessage(laid.sent)
        IN  /\ EncodeDerivativesGroupOrderAcceptanceHaltMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Batch Data Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesBatchDataMessage ==
    LET first ==
            [ messageSequenceNumber                                  |-> Placed(1, 8),
              totalNumberOfInstrumentsOfTheContract                  |-> Placed(9, 6),
              businessDate                                           |-> Placed(15, 8),
              isinCode                                               |-> Placed(23, 12),
              aDesignatedNumberForAnIssue                            |-> Placed(35, 6),
              futuresOptionsTypeCode                                 |-> Placed(41, 1),
              productId                                              |-> Placed(42, 11),
              abbreviatedIssueCode                                   |-> Placed(53, 9),
              issueName                                              |-> Placed(62, 80),
              abbreviatedIssueName                                   |-> Placed(142, 40),
              englishIssueName                                       |-> Placed(182, 80),
              abbreviatedIssueNameInEn                               |-> Placed(262, 40),
              marketOperationProductId                               |-> Placed(302, 3),
              listingDate                                            |-> Placed(305, 8),
              delistingDate                                          |-> Placed(313, 8),
              spreadTypeCode                                         |-> Placed(321, 1),
              paymentMethods                                         |-> Placed(322, 1),
              directionOfPriceLimitExpansionTypeCode                 |-> Placed(323, 1),
              finalStageOfPriceLimitExpansion                        |-> Placed(324, 3),
              upperPriceLimit1StStage                                |-> Placed(327, 11),
              upperPriceLimit2NdStage                                |-> Placed(338, 11),
              upperPriceLimit3RdStage                                |-> Placed(349, 11),
              lowerPriceLimit1StStage                                |-> Placed(360, 11),
              lowerPriceLimit2NdStage                                |-> Placed(371, 11),
              lowerPriceLimit3RdStage                                |-> Placed(382, 11),
              basePrice                                              |-> Placed(393, 11),
              underlyingAssetId                                      |-> Placed(404, 3),
              rightsExecutionTypeCode                                |-> Placed(407, 1),
              spreadCompositionCode                                  |-> Placed(408, 2),
              spreadIssueIsin1                                       |-> Placed(410, 12),
              spreadIssueIsin2                                       |-> Placed(422, 12),
              lastTradingDate                                        |-> Placed(434, 8),
              lastPaymentDate                                        |-> Placed(442, 8),
              sequenceNumberForDeliveryMonth                         |-> Placed(450, 3),
              expirationDate                                         |-> Placed(453, 8),
              exercisePrice                                          |-> Placed(461, 18),
              basePriceAdjustmentTypeCode                            |-> Placed(479, 1),
              tradingUnit                                            |-> Placed(480, 22),
              tradingMultiplier                                      |-> Placed(502, 22),
              typeOfLiquidityProvidingLp                             |-> Placed(524, 1),
              listingTypeCode                                        |-> Placed(525, 1),
              atm                                                    |-> Placed(526, 11),
              adjustmentReasonCode                                   |-> Placed(537, 2),
              isinOfUnderlyingAsset                                  |-> Placed(539, 12),
              closingPriceOfUnderlyingAsset                          |-> Placed(551, 11),
              remainingDays                                          |-> Placed(562, 8),
              adjustedBasePrice                                      |-> Placed(570, 18),
              basePriceTypeCode                                      |-> Placed(588, 2),
              basePriceForTradingTypeCode                            |-> Placed(590, 1),
              previousDaysAdjustedClosingPrice                       |-> Placed(591, 18),
              blockTradingTypeCode                                   |-> Placed(609, 1),
              previousDaysBpmm                                       |-> Placed(610, 23),
              basePriceOfClearingMarginsTypeCode                     |-> Placed(633, 2),
              theoreticalSettlementPrice                             |-> Placed(635, 16),
              baseTheoreticalPrice                                   |-> Placed(651, 16),
              previousDaysSettlementPrice                            |-> Placed(667, 18),
              tradingHalt                                            |-> Placed(685, 1),
              futuresCircuitBreakersUpperLimitPrice                  |-> Placed(686, 11),
              futuresCircuitBreakersLowerLimitPrice                  |-> Placed(697, 11),
              exercisePriceForDisplayingNotForTrading                |-> Placed(708, 18),
              atmTypeCode                                            |-> Placed(726, 1),
              lastTradingDay                                         |-> Placed(727, 1),
              dividendValueForSettlementPrice                        |-> Placed(728, 16),
              yesterdaysClosingPrice                                 |-> Placed(744, 11),
              yesterdaysClosingPriceTypeCode                         |-> Placed(755, 1),
              previousDaysOpeningPrice                               |-> Placed(756, 11),
              previousDaysHighPrice                                  |-> Placed(767, 11),
              previousDaysLowPrice                                   |-> Placed(778, 11),
              theFirstTradingDate                                    |-> Placed(789, 8),
              theLastTradingTime                                     |-> Placed(797, 9),
              settlementPriceTypeCode                                |-> Placed(806, 2),
              disparateRatio                                         |-> Placed(808, 13),
              previousDaysOpenInterest                               |-> Placed(821, 12),
              previousDaysBestAsk                                    |-> Placed(833, 11),
              previousDaysBestBid                                    |-> Placed(844, 11),
              impliedVolatility                                      |-> Placed(855, 11),
              theHighestPremiumOfTheLifetime                         |-> Placed(866, 11),
              theLowestPremiumOfTheLifetime                          |-> Placed(877, 11),
              theHighestPremiumInAYear                               |-> Placed(888, 11),
              theLowestPremiumInAYear                                |-> Placed(899, 11),
              theDateOfTheHighestPremiumOfTheLifetime                |-> Placed(910, 8),
              theDateOfTheLowestPremiumOfTheLifetime                 |-> Placed(918, 8),
              theDateOfTheHighestPremiumInAYear                      |-> Placed(926, 8),
              theDateOfTheLowestPremiumInAYear                       |-> Placed(934, 8),
              numberOfListingDaysPerYear                             |-> Placed(942, 8),
              numberOfTradingDaysPerMonth                            |-> Placed(950, 8),
              numberOfTradingDaysPerYear                             |-> Placed(958, 8),
              numberOfPreviousDaysTrading                            |-> Placed(966, 15),
              yesterdaysAccumulatedTradingAmount                     |-> Placed(981, 12),
              yesterdaysAccumulatedTradingValue                      |-> Placed(993, 22),
              previousDaysTotalAccumulatedTradingVolume              |-> Placed(1015, 15),
              previousDaysTotalAccumulatedTradingValue               |-> Placed(1030, 22),
              interestRate                                           |-> Placed(1052, 11),
              openInterestLimitQuantity                              |-> Placed(1063, 15),
              underlyingAssetProductId                               |-> Placed(1078, 4),
              offsetRateOfAssetGroup                                 |-> Placed(1082, 11),
              limitOrderPermissionTypeCode                           |-> Placed(1093, 5),
              marketPriceOrderPermissionTypeCode                     |-> Placed(1098, 5),
              conditionedOrderPermissionTypeCode                     |-> Placed(1103, 5),
              bestFavorableOrderPermissionTypeCode                   |-> Placed(1108, 5),
              efpTradingItem                                         |-> Placed(1113, 1),
              flexTradingItem                                        |-> Placed(1114, 1),
              efpTradingVolume                                       |-> Placed(1115, 12),
              efpTradingValue                                        |-> Placed(1127, 22),
              marketHolidays                                         |-> Placed(1149, 1),
              limitationOfDynamicPrice                               |-> Placed(1150, 1),
              gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue |-> Placed(1151, 11),
              gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue |-> Placed(1162, 11),
              underlyingAssetMarketId                                |-> Placed(1173, 3),
              upperLimitQuantity                                     |-> Placed(1176, 23),
              lowerLimitQuantity                                     |-> Placed(1199, 23),
              upperLimitQuantityForBlockTrade                        |-> Placed(1222, 23),
              lowerLimitQuantityForBlockTrade                        |-> Placed(1245, 23),
              baseProductId                                          |-> Placed(1268, 11),
              subsidiaryProductId                                    |-> Placed(1279, 11),
              numberOfIssuesForBaseProduct                           |-> Placed(1290, 6),
              numberOfIssuesForSubsidiaryProduct                     |-> Placed(1296, 6),
              settlementWeek                                         |-> Placed(1302, 2),
              suspendedStocks                                        |-> Placed(1304, 1),
              designationDateForSuspendedStocks                      |-> Placed(1305, 8),
              endKeyword                                             |-> Placed(1313, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1313) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.totalNumberOfInstrumentsOfTheContract = Paged(9, 6), !.businessDate = Paged(15, 8), !.isinCode = Paged(23, 12), !.aDesignatedNumberForAnIssue = Paged(35, 6), !.futuresOptionsTypeCode = Paged(41, 1), !.productId = Paged(42, 11), !.abbreviatedIssueCode = Paged(53, 9), !.issueName = Paged(62, 80), !.abbreviatedIssueName = Paged(142, 40), !.englishIssueName = Paged(182, 80), !.abbreviatedIssueNameInEn = Paged(262, 40), !.marketOperationProductId = Paged(302, 3), !.listingDate = Paged(305, 8), !.delistingDate = Paged(313, 8), !.spreadTypeCode = Paged(321, 1), !.paymentMethods = Paged(322, 1), !.directionOfPriceLimitExpansionTypeCode = Paged(323, 1), !.finalStageOfPriceLimitExpansion = Paged(324, 3), !.upperPriceLimit1StStage = Paged(327, 11), !.upperPriceLimit2NdStage = Paged(338, 11), !.upperPriceLimit3RdStage = Paged(349, 11), !.lowerPriceLimit1StStage = Paged(360, 11), !.lowerPriceLimit2NdStage = Paged(371, 11), !.lowerPriceLimit3RdStage = Paged(382, 11), !.basePrice = Paged(393, 11), !.underlyingAssetId = Paged(404, 3), !.rightsExecutionTypeCode = Paged(407, 1), !.spreadCompositionCode = Paged(408, 2), !.spreadIssueIsin1 = Paged(410, 12), !.spreadIssueIsin2 = Paged(422, 12), !.lastTradingDate = Paged(434, 8), !.lastPaymentDate = Paged(442, 8), !.sequenceNumberForDeliveryMonth = Paged(450, 3), !.expirationDate = Paged(453, 8), !.exercisePrice = Paged(461, 18), !.basePriceAdjustmentTypeCode = Paged(479, 1), !.tradingUnit = Paged(480, 22), !.tradingMultiplier = Paged(502, 22), !.typeOfLiquidityProvidingLp = Paged(524, 1), !.listingTypeCode = Paged(525, 1), !.atm = Paged(526, 11), !.adjustmentReasonCode = Paged(537, 2), !.isinOfUnderlyingAsset = Paged(539, 12), !.closingPriceOfUnderlyingAsset = Paged(551, 11), !.remainingDays = Paged(562, 8), !.adjustedBasePrice = Paged(570, 18), !.basePriceTypeCode = Paged(588, 2), !.basePriceForTradingTypeCode = Paged(590, 1), !.previousDaysAdjustedClosingPrice = Paged(591, 18), !.blockTradingTypeCode = Paged(609, 1), !.previousDaysBpmm = Paged(610, 23), !.basePriceOfClearingMarginsTypeCode = Paged(633, 2), !.theoreticalSettlementPrice = Paged(635, 16), !.baseTheoreticalPrice = Paged(651, 16), !.previousDaysSettlementPrice = Paged(667, 18), !.tradingHalt = Paged(685, 1), !.futuresCircuitBreakersUpperLimitPrice = Paged(686, 11), !.futuresCircuitBreakersLowerLimitPrice = Paged(697, 11), !.exercisePriceForDisplayingNotForTrading = Paged(708, 18), !.atmTypeCode = Paged(726, 1), !.lastTradingDay = Paged(727, 1), !.dividendValueForSettlementPrice = Paged(728, 16), !.yesterdaysClosingPrice = Paged(744, 11), !.yesterdaysClosingPriceTypeCode = Paged(755, 1), !.previousDaysOpeningPrice = Paged(756, 11), !.previousDaysHighPrice = Paged(767, 11), !.previousDaysLowPrice = Paged(778, 11), !.theFirstTradingDate = Paged(789, 8), !.theLastTradingTime = Paged(797, 9), !.settlementPriceTypeCode = Paged(806, 2), !.disparateRatio = Paged(808, 13), !.previousDaysOpenInterest = Paged(821, 12), !.previousDaysBestAsk = Paged(833, 11), !.previousDaysBestBid = Paged(844, 11), !.impliedVolatility = Paged(855, 11), !.theHighestPremiumOfTheLifetime = Paged(866, 11), !.theLowestPremiumOfTheLifetime = Paged(877, 11), !.theHighestPremiumInAYear = Paged(888, 11), !.theLowestPremiumInAYear = Paged(899, 11), !.theDateOfTheHighestPremiumOfTheLifetime = Paged(910, 8), !.theDateOfTheLowestPremiumOfTheLifetime = Paged(918, 8), !.theDateOfTheHighestPremiumInAYear = Paged(926, 8), !.theDateOfTheLowestPremiumInAYear = Paged(934, 8), !.numberOfListingDaysPerYear = Paged(942, 8), !.numberOfTradingDaysPerMonth = Paged(950, 8), !.numberOfTradingDaysPerYear = Paged(958, 8), !.numberOfPreviousDaysTrading = Paged(966, 15), !.yesterdaysAccumulatedTradingAmount = Paged(981, 12), !.yesterdaysAccumulatedTradingValue = Paged(993, 22), !.previousDaysTotalAccumulatedTradingVolume = Paged(1015, 15), !.previousDaysTotalAccumulatedTradingValue = Paged(1030, 22), !.interestRate = Paged(1052, 11), !.openInterestLimitQuantity = Paged(1063, 15), !.underlyingAssetProductId = Paged(1078, 4), !.offsetRateOfAssetGroup = Paged(1082, 11), !.limitOrderPermissionTypeCode = Paged(1093, 5), !.marketPriceOrderPermissionTypeCode = Paged(1098, 5), !.conditionedOrderPermissionTypeCode = Paged(1103, 5), !.bestFavorableOrderPermissionTypeCode = Paged(1108, 5), !.efpTradingItem = Paged(1113, 1), !.flexTradingItem = Paged(1114, 1), !.efpTradingVolume = Paged(1115, 12), !.efpTradingValue = Paged(1127, 22), !.marketHolidays = Paged(1149, 1), !.limitationOfDynamicPrice = Paged(1150, 1), !.gapBetweenUpperLimitPriceOfDynamicPriceAndTradingValue = Paged(1151, 11), !.gapBetweenLowerLimitPriceOfDynamicPriceAndTradingValue = Paged(1162, 11), !.underlyingAssetMarketId = Paged(1173, 3), !.upperLimitQuantity = Paged(1176, 23), !.lowerLimitQuantity = Paged(1199, 23), !.upperLimitQuantityForBlockTrade = Paged(1222, 23), !.lowerLimitQuantityForBlockTrade = Paged(1245, 23), !.baseProductId = Paged(1268, 11), !.subsidiaryProductId = Paged(1279, 11), !.numberOfIssuesForBaseProduct = Paged(1290, 6), !.numberOfIssuesForSubsidiaryProduct = Paged(1296, 6), !.settlementWeek = Paged(1302, 2), !.suspendedStocks = Paged(1304, 1), !.designationDateForSuspendedStocks = Paged(1305, 8), !.endKeyword = Paged(1313, 1)],
         sent  |-> Paged(1, 1313) ] >>

(* Derivatives Batch Data Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesBatchDataMessage ==
    \A at \in DOMAIN LaidDerivativesBatchDataMessage :
        LET laid == LaidDerivativesBatchDataMessage[at]
            read == DecodeDerivativesBatchDataMessage(laid.sent)
        IN  /\ EncodeDerivativesBatchDataMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Equity Derivatives Adjustment Details Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEquityDerivativesAdjustmentDetailsMessage ==
    << [ value |-> [ messageSequenceNumber                                          |-> Placed(1, 8),
                     businessDate                                                   |-> Placed(9, 8),
                     isinCode                                                       |-> Placed(17, 12),
                     denominatorCoefficientOfAdjustment                             |-> Placed(29, 18),
                     numeratorAdjustmentOfCoefficient                               |-> Placed(47, 18),
                     tradingMultiplierBeforeAdjustment                              |-> Placed(65, 22),
                     tradingMultiplierAfterAdjustmentEquityOptions10                |-> Placed(87, 22),
                     exercisePriceBeforeAdjustment                                  |-> Placed(109, 18),
                     exercisePriceAfterAdjustment                                   |-> Placed(127, 18),
                     adjustmentCoefficientOfOpenIntetestVolumesThatHaveBeenAdjusted |-> Placed(145, 6),
                     endKeyword                                                     |-> Placed(151, 1) ],
         sent  |-> Placed(1, 151) ] >>

(* Equity Derivatives Adjustment Details Message writes every byte where the model places it, and reads it from there *)
LayoutEquityDerivativesAdjustmentDetailsMessage ==
    \A at \in DOMAIN LaidEquityDerivativesAdjustmentDetailsMessage :
        LET laid == LaidEquityDerivativesAdjustmentDetailsMessage[at]
            read == DecodeEquityDerivativesAdjustmentDetailsMessage(laid.sent)
        IN  /\ EncodeEquityDerivativesAdjustmentDetailsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Futures Settlement Reference Ktb Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommodityFuturesSettlementReferenceKtbMessage ==
    << [ value |-> [ messageSequenceNumber     |-> Placed(1, 8),
                     applicationDate           |-> Placed(9, 8),
                     underlyingAssetId         |-> Placed(17, 3),
                     ktbIsin                   |-> Placed(20, 12),
                     isinOfBaseIssueForPayment |-> Placed(32, 12),
                     conversionFactor          |-> Placed(44, 22),
                     endKeyword                |-> Placed(66, 1) ],
         sent  |-> Placed(1, 66) ] >>

(* Commodity Futures Settlement Reference Ktb Message writes every byte where the model places it, and reads it from there *)
LayoutCommodityFuturesSettlementReferenceKtbMessage ==
    \A at \in DOMAIN LaidCommodityFuturesSettlementReferenceKtbMessage :
        LET laid == LaidCommodityFuturesSettlementReferenceKtbMessage[at]
            read == DecodeCommodityFuturesSettlementReferenceKtbMessage(laid.sent)
        IN  /\ EncodeCommodityFuturesSettlementReferenceKtbMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Investor Activities Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesInvestorActivitiesMessage ==
    << [ value |-> [ date                      |-> Placed(1, 8),
                     calculationTimeActivities |-> Placed(9, 6),
                     transactionStatusTypeCode |-> Placed(15, 2),
                     productId                 |-> Placed(17, 11),
                     futuresOptionsTypeCode    |-> Placed(28, 1),
                     investorCode              |-> Placed(29, 4),
                     bidTradingVolume          |-> Placed(33, 10),
                     askTradingVolume          |-> Placed(43, 10),
                     bidTradingValue           |-> Placed(53, 22),
                     askTradingValue           |-> Placed(75, 22),
                     spreadBidTradingVolume    |-> Placed(97, 10),
                     spreadAskTradingVolume    |-> Placed(107, 10),
                     spreadBidTradingValue     |-> Placed(117, 22),
                     spreadAskTradingValue     |-> Placed(139, 22),
                     endKeyword                |-> Placed(161, 1) ],
         sent  |-> Placed(1, 161) ] >>

(* Derivatives Investor Activities Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesInvestorActivitiesMessage ==
    \A at \in DOMAIN LaidDerivativesInvestorActivitiesMessage :
        LET laid == LaidDerivativesInvestorActivitiesMessage[at]
            read == DecodeDerivativesInvestorActivitiesMessage(laid.sent)
        IN  /\ EncodeDerivativesInvestorActivitiesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Derivatives Open Interest Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDerivativesOpenInterestMessage ==
    << [ value |-> [ isinCode                    |-> Placed(1, 12),
                     aDesignatedNumberForAnIssue |-> Placed(13, 6),
                     openInterestTypeCode        |-> Placed(19, 2),
                     tradingDate                 |-> Placed(21, 8),
                     openInterest                |-> Placed(29, 10),
                     endKeyword                  |-> Placed(39, 1) ],
         sent  |-> Placed(1, 39) ] >>

(* Derivatives Open Interest Message writes every byte where the model places it, and reads it from there *)
LayoutDerivativesOpenInterestMessage ==
    \A at \in DOMAIN LaidDerivativesOpenInterestMessage :
        LET laid == LaidDerivativesOpenInterestMessage[at]
            read == DecodeDerivativesOpenInterestMessage(laid.sent)
        IN  /\ EncodeDerivativesOpenInterestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Settled Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesSettledPriceMessage ==
    << [ value |-> [ isinCode                    |-> Placed(1, 12),
                     aDesignatedNumberForAnIssue |-> Placed(13, 6),
                     settlementPrice             |-> Placed(19, 18),
                     settlementPriceTypeCode     |-> Placed(37, 2),
                     theLastSettlementPrice      |-> Placed(39, 18),
                     lastSettlementPriceTypeCode |-> Placed(57, 1),
                     endKeyword                  |-> Placed(58, 1) ],
         sent  |-> Placed(1, 58) ] >>

(* Futures Settled Price Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesSettledPriceMessage ==
    \A at \in DOMAIN LaidFuturesSettledPriceMessage :
        LET laid == LaidFuturesSettledPriceMessage[at]
            read == DecodeFuturesSettledPriceMessage(laid.sent)
        IN  /\ EncodeFuturesSettledPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Base Price Of Clearing Margins Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsBasePriceOfClearingMarginsMessage ==
    << [ value |-> [ isinCode                                         |-> Placed(1, 12),
                     aDesignatedNumberForAnIssue                      |-> Placed(13, 6),
                     basePriceOfClearingMargins                       |-> Placed(19, 18),
                     basePriceOfClearingMarginsTypeCode               |-> Placed(37, 2),
                     settlementPriceAfterExercisingAnOption           |-> Placed(39, 18),
                     typeCodeOfSettlementPriceAfterExercisingAnOption |-> Placed(57, 1),
                     endKeyword                                       |-> Placed(58, 1) ],
         sent  |-> Placed(1, 58) ] >>

(* Options Base Price Of Clearing Margins Message writes every byte where the model places it, and reads it from there *)
LayoutOptionsBasePriceOfClearingMarginsMessage ==
    \A at \in DOMAIN LaidOptionsBasePriceOfClearingMarginsMessage :
        LET laid == LaidOptionsBasePriceOfClearingMarginsMessage[at]
            read == DecodeOptionsBasePriceOfClearingMarginsMessage(laid.sent)
        IN  /\ EncodeOptionsBasePriceOfClearingMarginsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Implied Volatility Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsImpliedVolatilityMessage ==
    << [ value |-> [ callAveragedImpliedVolatility   |-> Placed(1, 11),
                     putAveragedImpliedVolatility    |-> Placed(12, 11),
                     representativeImpliedVolatility |-> Placed(23, 11),
                     historicalVolatility90Days      |-> Placed(34, 11),
                     endKeyword                      |-> Placed(45, 1) ],
         sent  |-> Placed(1, 45) ] >>

(* Options Implied Volatility Message writes every byte where the model places it, and reads it from there *)
LayoutOptionsImpliedVolatilityMessage ==
    \A at \in DOMAIN LaidOptionsImpliedVolatilityMessage :
        LET laid == LaidOptionsImpliedVolatilityMessage[at]
            read == DecodeOptionsImpliedVolatilityMessage(laid.sent)
        IN  /\ EncodeOptionsImpliedVolatilityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Options Sensitivity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionsSensitivityMessage ==
    << [ value |-> [ isinCode                    |-> Placed(1, 12),
                     aDesignatedNumberForAnIssue |-> Placed(13, 6),
                     calculatingDate             |-> Placed(19, 8),
                     calculationTimeSensitivity  |-> Placed(27, 9),
                     impliedVolatilityTypeCode   |-> Placed(36, 1),
                     underlyingAssetId           |-> Placed(37, 3),
                     sensitivityDelta            |-> Placed(40, 20),
                     sensitivityTheta            |-> Placed(60, 20),
                     sensitivityVega             |-> Placed(80, 20),
                     sensitivityGamma            |-> Placed(100, 20),
                     sensitivityRho              |-> Placed(120, 20),
                     endKeyword                  |-> Placed(140, 1) ],
         sent  |-> Placed(1, 140) ] >>

(* Options Sensitivity Message writes every byte where the model places it, and reads it from there *)
LayoutOptionsSensitivityMessage ==
    \A at \in DOMAIN LaidOptionsSensitivityMessage :
        LET laid == LaidOptionsSensitivityMessage[at]
            read == DecodeOptionsSensitivityMessage(laid.sent)
        IN  /\ EncodeOptionsSensitivityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Futures Spot Settlement Reference Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommodityFuturesSpotSettlementReferenceMessage ==
    << [ value |-> [ bisAnnouncementDate         |-> Placed(1, 8),
                     bisAnnouncementTime         |-> Placed(9, 6),
                     underlyingAssetId           |-> Placed(15, 3),
                     bisYieldRatio               |-> Placed(18, 9),
                     isinOfBaseIssueForPayment   |-> Placed(27, 12),
                     ktbIsin                     |-> Placed(39, 12),
                     bisTimeOfInputtingYieldRate |-> Placed(51, 4),
                     endKeyword                  |-> Placed(55, 1) ],
         sent  |-> Placed(1, 55) ] >>

(* Commodity Futures Spot Settlement Reference Message writes every byte where the model places it, and reads it from there *)
LayoutCommodityFuturesSpotSettlementReferenceMessage ==
    \A at \in DOMAIN LaidCommodityFuturesSpotSettlementReferenceMessage :
        LET laid == LaidCommodityFuturesSpotSettlementReferenceMessage[at]
            read == DecodeCommodityFuturesSpotSettlementReferenceMessage(laid.sent)
        IN  /\ EncodeCommodityFuturesSpotSettlementReferenceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Daily Disclosed Rfr Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDailyDisclosedRfrMessage ==
    << [ value |-> [ baseDate            |-> Placed(1, 8),
                     disclosureType      |-> Placed(9, 2),
                     disclosureDate      |-> Placed(11, 14),
                     rfr                 |-> Placed(25, 9),
                     indexedInterestRate |-> Placed(34, 12),
                     interestRate30Day   |-> Placed(46, 12),
                     interestRate90Day   |-> Placed(58, 12),
                     interestRate180Day  |-> Placed(70, 12),
                     endKeyword          |-> Placed(82, 1) ],
         sent  |-> Placed(1, 82) ] >>

(* Daily Disclosed Rfr Message writes every byte where the model places it, and reads it from there *)
LayoutDailyDisclosedRfrMessage ==
    \A at \in DOMAIN LaidDailyDisclosedRfrMessage :
        LET laid == LaidDailyDisclosedRfrMessage[at]
            read == DecodeDailyDisclosedRfrMessage(laid.sent)
        IN  /\ EncodeDailyDisclosedRfrMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ payload |-> [tag |-> PollingDataMessageCode, body |-> LaidPollingDataMessage[1].value] ],
         sent  |-> <<73, 50, 48, 48, 48>> \o LaidPollingDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 49, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode2, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 50, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode3, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 51, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode4, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 54, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode5, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 55, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode6, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 56, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode7, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 57, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode8, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 49, 48, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode9, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 49, 49, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode10, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 49, 50, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode11, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 49, 51, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode12, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 49, 53, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode13, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 49, 54, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteFiveLevelsMessageCode14, body |-> LaidDerivativesQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 49, 55, 70>> \o LaidDerivativesQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteTenLevelsMessageCode, body |-> LaidDerivativesQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 52, 70>> \o LaidDerivativesQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteTenLevelsMessageCode2, body |-> LaidDerivativesQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 48, 53, 70>> \o LaidDerivativesQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuoteTenLevelsMessageCode3, body |-> LaidDerivativesQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<66, 54, 49, 56, 70>> \o LaidDerivativesQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 49, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode2, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 50, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode3, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 51, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode4, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 54, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode5, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 55, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode6, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 56, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode7, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 57, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode8, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 49, 48, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode9, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 49, 49, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode10, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 49, 50, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode11, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 49, 51, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode12, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 49, 53, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode13, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 49, 54, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotFiveLevelsMessageCode14, body |-> LaidDerivativesSnapshotFiveLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 49, 55, 70>> \o LaidDerivativesSnapshotFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotTenLevelsMessageCode, body |-> LaidDerivativesSnapshotTenLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 52, 70>> \o LaidDerivativesSnapshotTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotTenLevelsMessageCode2, body |-> LaidDerivativesSnapshotTenLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 48, 53, 70>> \o LaidDerivativesSnapshotTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesSnapshotTenLevelsMessageCode3, body |-> LaidDerivativesSnapshotTenLevelsMessage[1].value] ],
         sent  |-> <<66, 50, 49, 56, 70>> \o LaidDerivativesSnapshotTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 49, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode2, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 50, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode3, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 51, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode4, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 52, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode5, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 53, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode6, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 54, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode7, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 55, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode8, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 56, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode9, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 57, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode10, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 49, 48, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode11, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 49, 49, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode12, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 49, 50, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode13, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 49, 51, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode14, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 49, 53, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode15, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 49, 54, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode16, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 49, 55, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledMessageCode17, body |-> LaidDerivativesOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 49, 56, 70>> \o LaidDerivativesOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 49, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode2, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 50, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode3, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 51, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode4, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 54, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode5, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 55, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode6, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 56, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode7, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 57, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode8, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 49, 48, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode9, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 49, 49, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode10, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 49, 50, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode11, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 49, 51, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode12, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 49, 53, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode13, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 49, 54, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteFiveLevelsMessageCode14, body |-> LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 49, 55, 70>> \o LaidDerivativesOrderFilledPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode, body |-> LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 52, 70>> \o LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode2, body |-> LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 48, 53, 70>> \o LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOrderFilledPlusQuoteTenLevelsMessageCode3, body |-> LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<71, 55, 49, 56, 70>> \o LaidDerivativesOrderFilledPlusQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 49, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode2, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 50, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode3, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 51, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode4, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 54, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode5, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 55, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode6, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 56, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode7, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 57, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode8, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 49, 48, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode9, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 49, 49, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode10, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 49, 50, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode11, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 49, 51, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode12, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 49, 53, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode13, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 49, 54, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteFiveLevelsMessageCode14, body |-> LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 49, 55, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteFiveLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode, body |-> LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 52, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode2, body |-> LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 48, 53, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsPlusQuoteTenLevelsMessageCode3, body |-> LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage[1].value] ],
         sent  |-> <<82, 49, 49, 56, 70>> \o LaidDerivativesMarketOperationTsPlusQuoteTenLevelsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 49, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode2, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 50, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode3, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 51, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode4, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 52, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode5, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 53, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode6, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 54, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode7, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 55, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode8, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 56, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode9, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 48, 57, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode10, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 49, 48, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode11, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 49, 49, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode12, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 49, 50, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode13, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 49, 51, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode14, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 49, 53, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode15, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 49, 54, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode16, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 49, 55, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesNegotiatedTradeMessageCode17, body |-> LaidDerivativesNegotiatedTradeMessage[1].value] ],
         sent  |-> <<67, 52, 49, 56, 70>> \o LaidDerivativesNegotiatedTradeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 83>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode2, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 50, 83>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode3, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 51, 83>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode4, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 52, 83>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode5, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 53, 83>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode6, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 81>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode7, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 88>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode8, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 66>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode9, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 77>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode10, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 75>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode11, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 82>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode12, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode13, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 50, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode14, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 51, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode15, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 52, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode16, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 53, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode17, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 54, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode18, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 55, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode19, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 56, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode20, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 57, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode21, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 49, 48, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode22, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 49, 49, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode23, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 49, 50, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode24, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 49, 51, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode25, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 49, 53, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode26, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 49, 54, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode27, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 49, 55, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode28, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 49, 56, 70>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode29, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 71>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationTsMessageCode30, body |-> LaidDerivativesMarketOperationTsMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 69>> \o LaidDerivativesMarketOperationTsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 49, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode2, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 50, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode3, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 51, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode4, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 52, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode5, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 53, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode6, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 54, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode7, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 55, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode8, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 56, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode9, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 57, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode10, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 49, 48, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode11, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 49, 49, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode12, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 49, 50, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode13, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 49, 51, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode14, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 49, 53, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode15, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 49, 54, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode16, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 49, 55, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesIssueClosingMessageCode17, body |-> LaidDerivativesIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 49, 56, 70>> \o LaidDerivativesIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 83>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode2, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 50, 83>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode3, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 51, 83>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode4, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 52, 83>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode5, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 53, 83>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode6, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 81>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode7, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 88>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode8, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 66>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode9, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 77>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode10, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 75>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode11, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 82>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode12, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode13, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 50, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode14, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 51, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode15, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 52, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode16, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 53, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode17, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 54, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode18, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 55, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode19, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 56, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode20, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 57, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode21, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 49, 48, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode22, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 49, 49, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode23, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 49, 50, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode24, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 49, 51, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode25, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 49, 53, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode26, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 49, 54, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode27, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 49, 55, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode28, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 49, 56, 70>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode29, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 71>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesMarketOperationScheduleMessageCode30, body |-> LaidDerivativesMarketOperationScheduleMessage[1].value] ],
         sent  |-> <<77, 52, 48, 49, 69>> \o LaidDerivativesMarketOperationScheduleMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 48, 49, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode2, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 48, 50, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode3, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 48, 51, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode4, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 48, 52, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode5, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 48, 54, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode6, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 48, 56, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode7, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 48, 57, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode8, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 49, 48, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode9, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 49, 49, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode10, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 49, 50, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode11, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 49, 54, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesDynamicUpperLowerLimitMessageCode12, body |-> LaidDerivativesDynamicUpperLowerLimitMessage[1].value] ],
         sent  |-> <<81, 50, 49, 55, 70>> \o LaidDerivativesDynamicUpperLowerLimitMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 48, 49, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode2, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 48, 50, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode3, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 48, 51, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode4, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 48, 52, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode5, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 48, 53, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode6, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 48, 56, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode7, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 48, 57, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode8, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 49, 49, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode9, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 49, 50, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode10, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 49, 51, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode11, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 49, 53, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode12, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 49, 54, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode13, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 49, 55, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesPriceLimitRangeIncreaseMessageCode14, body |-> LaidDerivativesPriceLimitRangeIncreaseMessage[1].value] ],
         sent  |-> <<86, 49, 49, 56, 70>> \o LaidDerivativesPriceLimitRangeIncreaseMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 49, 83>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode2, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 51, 83>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode3, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 52, 83>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode4, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 53, 83>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode5, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 49, 81>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode6, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 49, 88>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode7, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 49, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode8, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 50, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode9, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 51, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode10, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 52, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode11, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 53, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode12, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 54, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode13, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 55, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode14, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 56, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode15, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 48, 57, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode16, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 49, 48, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode17, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 49, 49, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode18, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 49, 50, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode19, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 49, 51, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode20, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 49, 53, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode21, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 49, 54, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode22, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 49, 55, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesQuantityAllocationMessageCode23, body |-> LaidDerivativesQuantityAllocationMessage[1].value] ],
         sent  |-> <<79, 54, 49, 56, 70>> \o LaidDerivativesQuantityAllocationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 49, 83>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode2, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 50, 83>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode3, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 51, 83>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode4, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 52, 83>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode5, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 53, 83>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode6, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 49, 81>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode7, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 49, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode8, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 50, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode9, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 51, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode10, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 52, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode11, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 53, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode12, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 54, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode13, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 55, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode14, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 56, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode15, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 48, 57, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode16, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 49, 48, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode17, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 49, 49, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode18, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 49, 50, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode19, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 49, 51, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode20, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 49, 53, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode21, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 49, 54, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode22, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 49, 55, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesGroupOrderAcceptanceHaltMessageCode23, body |-> LaidDerivativesGroupOrderAcceptanceHaltMessage[1].value] ],
         sent  |-> <<73, 70, 49, 56, 70>> \o LaidDerivativesGroupOrderAcceptanceHaltMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 49, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode2, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 50, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode3, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 51, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode4, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 52, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode5, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 53, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode6, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 54, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode7, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 55, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode8, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 56, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode9, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 48, 57, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode10, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 49, 48, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode11, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 49, 49, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode12, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 49, 50, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode13, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 49, 51, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode14, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 49, 53, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode15, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 49, 54, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode16, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 49, 55, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesBatchDataMessageCode17, body |-> LaidDerivativesBatchDataMessage[1].value] ],
         sent  |-> <<65, 48, 49, 56, 70>> \o LaidDerivativesBatchDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquityDerivativesAdjustmentDetailsMessageCode, body |-> LaidEquityDerivativesAdjustmentDetailsMessage[1].value] ],
         sent  |-> <<72, 52, 48, 52, 70>> \o LaidEquityDerivativesAdjustmentDetailsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquityDerivativesAdjustmentDetailsMessageCode2, body |-> LaidEquityDerivativesAdjustmentDetailsMessage[1].value] ],
         sent  |-> <<72, 52, 48, 53, 70>> \o LaidEquityDerivativesAdjustmentDetailsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EquityDerivativesAdjustmentDetailsMessageCode3, body |-> LaidEquityDerivativesAdjustmentDetailsMessage[1].value] ],
         sent  |-> <<72, 52, 49, 56, 70>> \o LaidEquityDerivativesAdjustmentDetailsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommodityFuturesSettlementReferenceKtbMessageCode, body |-> LaidCommodityFuturesSettlementReferenceKtbMessage[1].value] ],
         sent  |-> <<72, 54, 48, 54, 70>> \o LaidCommodityFuturesSettlementReferenceKtbMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 49, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode2, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 50, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode3, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 51, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode4, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 52, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode5, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 53, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode6, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 54, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode7, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 55, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode8, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 56, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode9, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 48, 57, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode10, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 49, 48, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode11, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 49, 49, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode12, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 49, 50, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode13, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 49, 51, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode14, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 49, 53, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode15, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 49, 54, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode16, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 49, 55, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesInvestorActivitiesMessageCode17, body |-> LaidDerivativesInvestorActivitiesMessage[1].value] ],
         sent  |-> <<72, 49, 49, 56, 70>> \o LaidDerivativesInvestorActivitiesMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 49, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode2, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 50, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode3, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 51, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode4, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 52, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode5, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 53, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode6, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 54, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode7, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 55, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode8, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 56, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode9, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 48, 57, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode10, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 49, 48, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode11, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 49, 49, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode12, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 49, 50, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode13, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 49, 51, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode14, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 49, 53, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode15, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 49, 54, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode16, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 49, 55, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DerivativesOpenInterestMessageCode17, body |-> LaidDerivativesOpenInterestMessage[1].value] ],
         sent  |-> <<72, 50, 49, 56, 70>> \o LaidDerivativesOpenInterestMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 48, 49, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode2, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 48, 50, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode3, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 48, 52, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode4, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 48, 54, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode5, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 48, 56, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode6, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 48, 57, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode7, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 49, 48, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode8, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 49, 49, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> FuturesSettledPriceMessageCode9, body |-> LaidFuturesSettledPriceMessage[1].value] ],
         sent  |-> <<72, 51, 49, 51, 70>> \o LaidFuturesSettledPriceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsBasePriceOfClearingMarginsMessageCode, body |-> LaidOptionsBasePriceOfClearingMarginsMessage[1].value] ],
         sent  |-> <<73, 68, 48, 51, 70>> \o LaidOptionsBasePriceOfClearingMarginsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsBasePriceOfClearingMarginsMessageCode2, body |-> LaidOptionsBasePriceOfClearingMarginsMessage[1].value] ],
         sent  |-> <<73, 68, 48, 53, 70>> \o LaidOptionsBasePriceOfClearingMarginsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsBasePriceOfClearingMarginsMessageCode3, body |-> LaidOptionsBasePriceOfClearingMarginsMessage[1].value] ],
         sent  |-> <<73, 68, 48, 55, 70>> \o LaidOptionsBasePriceOfClearingMarginsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsBasePriceOfClearingMarginsMessageCode4, body |-> LaidOptionsBasePriceOfClearingMarginsMessage[1].value] ],
         sent  |-> <<73, 68, 49, 50, 70>> \o LaidOptionsBasePriceOfClearingMarginsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsBasePriceOfClearingMarginsMessageCode5, body |-> LaidOptionsBasePriceOfClearingMarginsMessage[1].value] ],
         sent  |-> <<73, 68, 49, 53, 70>> \o LaidOptionsBasePriceOfClearingMarginsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsBasePriceOfClearingMarginsMessageCode6, body |-> LaidOptionsBasePriceOfClearingMarginsMessage[1].value] ],
         sent  |-> <<73, 68, 49, 54, 70>> \o LaidOptionsBasePriceOfClearingMarginsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsBasePriceOfClearingMarginsMessageCode7, body |-> LaidOptionsBasePriceOfClearingMarginsMessage[1].value] ],
         sent  |-> <<73, 68, 49, 55, 70>> \o LaidOptionsBasePriceOfClearingMarginsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsBasePriceOfClearingMarginsMessageCode8, body |-> LaidOptionsBasePriceOfClearingMarginsMessage[1].value] ],
         sent  |-> <<73, 68, 49, 56, 70>> \o LaidOptionsBasePriceOfClearingMarginsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsImpliedVolatilityMessageCode, body |-> LaidOptionsImpliedVolatilityMessage[1].value] ],
         sent  |-> <<80, 49, 48, 51, 70>> \o LaidOptionsImpliedVolatilityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsImpliedVolatilityMessageCode2, body |-> LaidOptionsImpliedVolatilityMessage[1].value] ],
         sent  |-> <<80, 49, 49, 50, 70>> \o LaidOptionsImpliedVolatilityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsImpliedVolatilityMessageCode3, body |-> LaidOptionsImpliedVolatilityMessage[1].value] ],
         sent  |-> <<80, 49, 49, 53, 70>> \o LaidOptionsImpliedVolatilityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsImpliedVolatilityMessageCode4, body |-> LaidOptionsImpliedVolatilityMessage[1].value] ],
         sent  |-> <<80, 49, 49, 54, 70>> \o LaidOptionsImpliedVolatilityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsImpliedVolatilityMessageCode5, body |-> LaidOptionsImpliedVolatilityMessage[1].value] ],
         sent  |-> <<80, 49, 49, 55, 70>> \o LaidOptionsImpliedVolatilityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsSensitivityMessageCode, body |-> LaidOptionsSensitivityMessage[1].value] ],
         sent  |-> <<78, 55, 48, 51, 70>> \o LaidOptionsSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsSensitivityMessageCode2, body |-> LaidOptionsSensitivityMessage[1].value] ],
         sent  |-> <<78, 55, 48, 53, 70>> \o LaidOptionsSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsSensitivityMessageCode3, body |-> LaidOptionsSensitivityMessage[1].value] ],
         sent  |-> <<78, 55, 48, 55, 70>> \o LaidOptionsSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsSensitivityMessageCode4, body |-> LaidOptionsSensitivityMessage[1].value] ],
         sent  |-> <<78, 55, 49, 50, 70>> \o LaidOptionsSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsSensitivityMessageCode5, body |-> LaidOptionsSensitivityMessage[1].value] ],
         sent  |-> <<78, 55, 49, 53, 70>> \o LaidOptionsSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsSensitivityMessageCode6, body |-> LaidOptionsSensitivityMessage[1].value] ],
         sent  |-> <<78, 55, 49, 54, 70>> \o LaidOptionsSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsSensitivityMessageCode7, body |-> LaidOptionsSensitivityMessage[1].value] ],
         sent  |-> <<78, 55, 49, 55, 70>> \o LaidOptionsSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OptionsSensitivityMessageCode8, body |-> LaidOptionsSensitivityMessage[1].value] ],
         sent  |-> <<78, 55, 49, 56, 70>> \o LaidOptionsSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommodityFuturesSpotSettlementReferenceMessageCode, body |-> LaidCommodityFuturesSpotSettlementReferenceMessage[1].value] ],
         sent  |-> <<72, 53, 48, 54, 70>> \o LaidCommodityFuturesSpotSettlementReferenceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommodityFuturesSpotSettlementReferenceMessageCode2, body |-> LaidCommodityFuturesSpotSettlementReferenceMessage[1].value] ],
         sent  |-> <<72, 53, 57, 57, 70>> \o LaidCommodityFuturesSpotSettlementReferenceMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DailyDisclosedRfrMessageCode, body |-> LaidDailyDisclosedRfrMessage[1].value] ],
         sent  |-> <<72, 65, 48, 54, 70>> \o LaidDailyDisclosedRfrMessage[1].sent ] >>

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

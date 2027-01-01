-------------- MODULE Koscom_MdcsRealtime_IndexProduct2_v1_39 --------------
(***************************************************************************)
(* Koscom Co., Ltd. MDCS Realtime Index Product 2 v1.39                    *)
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
    [ currentTime : Sample(4),
      endKeyword  : Sample(1) ]

EncodePollingDataMessage(message) ==
    message.currentTime
        \o message.endKeyword

DecodePollingDataMessage(bytes) ==
    LET currentTime == ReadBytes(bytes, 4) IN IF ~currentTime.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(currentTime.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ currentTime |-> currentTime.value,
         endKeyword  |-> endKeyword.value ], endKeyword.rest)

ZeroPollingDataMessage ==
    [ currentTime |-> [i \in 1 .. 4 |-> 0],
      endKeyword  |-> [i \in 1 .. 1 |-> 0] ]

(* Polling Data Message at zero, then each field in turn at the values it is checked at *)
CheckedPollingDataMessage ==
    { ZeroPollingDataMessage }
        \cup { [ZeroPollingDataMessage EXCEPT !.currentTime = one] : one \in Sample(4) }
        \cup { [ZeroPollingDataMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Krx Index Message: 72 bytes                                             *)
(***************************************************************************)

KrxIndexMessage ==
    [ indexId                              : Sample(6),
      isinCode                             : Sample(12),
      calculationTime                      : Sample(6),
      index                                : Sample(9),
      indexChangeSignAgainstThePreviousDay : Sample(1),
      indexChangeAgainstThePreviousDay     : Sample(9),
      accumulatedTradingVolume             : Sample(12),
      accumulatedTradingValue              : Sample(12),
      filler4                              : Sample(4),
      endKeyword                           : Sample(1) ]

EncodeKrxIndexMessage(message) ==
    message.indexId
        \o message.isinCode
        \o message.calculationTime
        \o message.index
        \o message.indexChangeSignAgainstThePreviousDay
        \o message.indexChangeAgainstThePreviousDay
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.filler4
        \o message.endKeyword

DecodeKrxIndexMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(indexId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET calculationTime == ReadBytes(isinCode.rest, 6) IN IF ~calculationTime.ok THEN Fail ELSE
    LET index == ReadBytes(calculationTime.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET indexChangeSignAgainstThePreviousDay == ReadBytes(index.rest, 1) IN IF ~indexChangeSignAgainstThePreviousDay.ok THEN Fail ELSE
    LET indexChangeAgainstThePreviousDay == ReadBytes(indexChangeSignAgainstThePreviousDay.rest, 9) IN IF ~indexChangeAgainstThePreviousDay.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(indexChangeAgainstThePreviousDay.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 12) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET filler4 == ReadBytes(accumulatedTradingValue.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId                              |-> indexId.value,
         isinCode                             |-> isinCode.value,
         calculationTime                      |-> calculationTime.value,
         index                                |-> index.value,
         indexChangeSignAgainstThePreviousDay |-> indexChangeSignAgainstThePreviousDay.value,
         indexChangeAgainstThePreviousDay     |-> indexChangeAgainstThePreviousDay.value,
         accumulatedTradingVolume             |-> accumulatedTradingVolume.value,
         accumulatedTradingValue              |-> accumulatedTradingValue.value,
         filler4                              |-> filler4.value,
         endKeyword                           |-> endKeyword.value ], endKeyword.rest)

ZeroKrxIndexMessage ==
    [ indexId                              |-> [i \in 1 .. 6 |-> 0],
      isinCode                             |-> [i \in 1 .. 12 |-> 0],
      calculationTime                      |-> [i \in 1 .. 6 |-> 0],
      index                                |-> [i \in 1 .. 9 |-> 0],
      indexChangeSignAgainstThePreviousDay |-> [i \in 1 .. 1 |-> 0],
      indexChangeAgainstThePreviousDay     |-> [i \in 1 .. 9 |-> 0],
      accumulatedTradingVolume             |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue              |-> [i \in 1 .. 12 |-> 0],
      filler4                              |-> [i \in 1 .. 4 |-> 0],
      endKeyword                           |-> [i \in 1 .. 1 |-> 0] ]

(* Krx Index Message at zero, then each field in turn at the values it is checked at *)
CheckedKrxIndexMessage ==
    { ZeroKrxIndexMessage }
        \cup { [ZeroKrxIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.calculationTime = one] : one \in Sample(6) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.indexChangeSignAgainstThePreviousDay = one] : one \in Sample(1) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.indexChangeAgainstThePreviousDay = one] : one \in Sample(9) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(12) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroKrxIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Krx Estimated Index Message: 72 bytes                                   *)
(***************************************************************************)

KrxEstimatedIndexMessage ==
    [ indexId                              : Sample(6),
      isinCode                             : Sample(12),
      calculationTime                      : Sample(6),
      index                                : Sample(9),
      indexChangeSignAgainstThePreviousDay : Sample(1),
      indexChangeAgainstThePreviousDay     : Sample(9),
      accumulatedTradingVolume             : Sample(12),
      accumulatedTradingValue              : Sample(12),
      filler4                              : Sample(4),
      endKeyword                           : Sample(1) ]

EncodeKrxEstimatedIndexMessage(message) ==
    message.indexId
        \o message.isinCode
        \o message.calculationTime
        \o message.index
        \o message.indexChangeSignAgainstThePreviousDay
        \o message.indexChangeAgainstThePreviousDay
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.filler4
        \o message.endKeyword

DecodeKrxEstimatedIndexMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(indexId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET calculationTime == ReadBytes(isinCode.rest, 6) IN IF ~calculationTime.ok THEN Fail ELSE
    LET index == ReadBytes(calculationTime.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET indexChangeSignAgainstThePreviousDay == ReadBytes(index.rest, 1) IN IF ~indexChangeSignAgainstThePreviousDay.ok THEN Fail ELSE
    LET indexChangeAgainstThePreviousDay == ReadBytes(indexChangeSignAgainstThePreviousDay.rest, 9) IN IF ~indexChangeAgainstThePreviousDay.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(indexChangeAgainstThePreviousDay.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 12) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET filler4 == ReadBytes(accumulatedTradingValue.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId                              |-> indexId.value,
         isinCode                             |-> isinCode.value,
         calculationTime                      |-> calculationTime.value,
         index                                |-> index.value,
         indexChangeSignAgainstThePreviousDay |-> indexChangeSignAgainstThePreviousDay.value,
         indexChangeAgainstThePreviousDay     |-> indexChangeAgainstThePreviousDay.value,
         accumulatedTradingVolume             |-> accumulatedTradingVolume.value,
         accumulatedTradingValue              |-> accumulatedTradingValue.value,
         filler4                              |-> filler4.value,
         endKeyword                           |-> endKeyword.value ], endKeyword.rest)

ZeroKrxEstimatedIndexMessage ==
    [ indexId                              |-> [i \in 1 .. 6 |-> 0],
      isinCode                             |-> [i \in 1 .. 12 |-> 0],
      calculationTime                      |-> [i \in 1 .. 6 |-> 0],
      index                                |-> [i \in 1 .. 9 |-> 0],
      indexChangeSignAgainstThePreviousDay |-> [i \in 1 .. 1 |-> 0],
      indexChangeAgainstThePreviousDay     |-> [i \in 1 .. 9 |-> 0],
      accumulatedTradingVolume             |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue              |-> [i \in 1 .. 12 |-> 0],
      filler4                              |-> [i \in 1 .. 4 |-> 0],
      endKeyword                           |-> [i \in 1 .. 1 |-> 0] ]

(* Krx Estimated Index Message at zero, then each field in turn at the values it is checked at *)
CheckedKrxEstimatedIndexMessage ==
    { ZeroKrxEstimatedIndexMessage }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.calculationTime = one] : one \in Sample(6) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.indexChangeSignAgainstThePreviousDay = one] : one \in Sample(1) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.indexChangeAgainstThePreviousDay = one] : one \in Sample(9) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.accumulatedTradingValue = one] : one \in Sample(12) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroKrxEstimatedIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Global Index Message: 59 bytes                                          *)
(***************************************************************************)

GlobalIndexMessage ==
    [ indexId                              : Sample(6),
      isinCode                             : Sample(12),
      businessDate                         : Sample(8),
      calculationTime                      : Sample(6),
      index                                : Sample(9),
      indexChangeSignAgainstThePreviousDay : Sample(1),
      indexChangeAgainstThePreviousDay     : Sample(9),
      currencyCode                         : Sample(3),
      filler4                              : Sample(4),
      endKeyword                           : Sample(1) ]

EncodeGlobalIndexMessage(message) ==
    message.indexId
        \o message.isinCode
        \o message.businessDate
        \o message.calculationTime
        \o message.index
        \o message.indexChangeSignAgainstThePreviousDay
        \o message.indexChangeAgainstThePreviousDay
        \o message.currencyCode
        \o message.filler4
        \o message.endKeyword

DecodeGlobalIndexMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(indexId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET businessDate == ReadBytes(isinCode.rest, 8) IN IF ~businessDate.ok THEN Fail ELSE
    LET calculationTime == ReadBytes(businessDate.rest, 6) IN IF ~calculationTime.ok THEN Fail ELSE
    LET index == ReadBytes(calculationTime.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET indexChangeSignAgainstThePreviousDay == ReadBytes(index.rest, 1) IN IF ~indexChangeSignAgainstThePreviousDay.ok THEN Fail ELSE
    LET indexChangeAgainstThePreviousDay == ReadBytes(indexChangeSignAgainstThePreviousDay.rest, 9) IN IF ~indexChangeAgainstThePreviousDay.ok THEN Fail ELSE
    LET currencyCode == ReadBytes(indexChangeAgainstThePreviousDay.rest, 3) IN IF ~currencyCode.ok THEN Fail ELSE
    LET filler4 == ReadBytes(currencyCode.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId                              |-> indexId.value,
         isinCode                             |-> isinCode.value,
         businessDate                         |-> businessDate.value,
         calculationTime                      |-> calculationTime.value,
         index                                |-> index.value,
         indexChangeSignAgainstThePreviousDay |-> indexChangeSignAgainstThePreviousDay.value,
         indexChangeAgainstThePreviousDay     |-> indexChangeAgainstThePreviousDay.value,
         currencyCode                         |-> currencyCode.value,
         filler4                              |-> filler4.value,
         endKeyword                           |-> endKeyword.value ], endKeyword.rest)

ZeroGlobalIndexMessage ==
    [ indexId                              |-> [i \in 1 .. 6 |-> 0],
      isinCode                             |-> [i \in 1 .. 12 |-> 0],
      businessDate                         |-> [i \in 1 .. 8 |-> 0],
      calculationTime                      |-> [i \in 1 .. 6 |-> 0],
      index                                |-> [i \in 1 .. 9 |-> 0],
      indexChangeSignAgainstThePreviousDay |-> [i \in 1 .. 1 |-> 0],
      indexChangeAgainstThePreviousDay     |-> [i \in 1 .. 9 |-> 0],
      currencyCode                         |-> [i \in 1 .. 3 |-> 0],
      filler4                              |-> [i \in 1 .. 4 |-> 0],
      endKeyword                           |-> [i \in 1 .. 1 |-> 0] ]

(* Global Index Message at zero, then each field in turn at the values it is checked at *)
CheckedGlobalIndexMessage ==
    { ZeroGlobalIndexMessage }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.businessDate = one] : one \in Sample(8) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.calculationTime = one] : one \in Sample(6) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.indexChangeSignAgainstThePreviousDay = one] : one \in Sample(1) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.indexChangeAgainstThePreviousDay = one] : one \in Sample(9) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.currencyCode = one] : one \in Sample(3) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroGlobalIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Prime Index Message: 177 bytes                                     *)
(***************************************************************************)

BondPrimeIndexMessage ==
    [ calculatingDate                                : Sample(8),
      calculatingTime                                : Sample(8),
      groupCode                                      : Sample(5),
      maturityCode                                   : Sample(3),
      cleanPriceIndexKrx                             : Sample(16),
      totalEarningsIndex                             : Sample(16),
      cleanPriceIndexWeight                          : Sample(16),
      totalEarningsIndexWeight                       : Sample(16),
      weightOfCleanIndexValueForIntegrityIndexWeight : Sample(16),
      weightOfSumIndexValueForIntegrityIndexWeight   : Sample(16),
      averageDuration                                : Sample(16),
      averageConvexity                               : Sample(16),
      averageYld                                     : Sample(16),
      transmissionTime                               : Sample(8),
      endKeyword                                     : Sample(1) ]

EncodeBondPrimeIndexMessage(message) ==
    message.calculatingDate
        \o message.calculatingTime
        \o message.groupCode
        \o message.maturityCode
        \o message.cleanPriceIndexKrx
        \o message.totalEarningsIndex
        \o message.cleanPriceIndexWeight
        \o message.totalEarningsIndexWeight
        \o message.weightOfCleanIndexValueForIntegrityIndexWeight
        \o message.weightOfSumIndexValueForIntegrityIndexWeight
        \o message.averageDuration
        \o message.averageConvexity
        \o message.averageYld
        \o message.transmissionTime
        \o message.endKeyword

DecodeBondPrimeIndexMessage(bytes) ==
    LET calculatingDate == ReadBytes(bytes, 8) IN IF ~calculatingDate.ok THEN Fail ELSE
    LET calculatingTime == ReadBytes(calculatingDate.rest, 8) IN IF ~calculatingTime.ok THEN Fail ELSE
    LET groupCode == ReadBytes(calculatingTime.rest, 5) IN IF ~groupCode.ok THEN Fail ELSE
    LET maturityCode == ReadBytes(groupCode.rest, 3) IN IF ~maturityCode.ok THEN Fail ELSE
    LET cleanPriceIndexKrx == ReadBytes(maturityCode.rest, 16) IN IF ~cleanPriceIndexKrx.ok THEN Fail ELSE
    LET totalEarningsIndex == ReadBytes(cleanPriceIndexKrx.rest, 16) IN IF ~totalEarningsIndex.ok THEN Fail ELSE
    LET cleanPriceIndexWeight == ReadBytes(totalEarningsIndex.rest, 16) IN IF ~cleanPriceIndexWeight.ok THEN Fail ELSE
    LET totalEarningsIndexWeight == ReadBytes(cleanPriceIndexWeight.rest, 16) IN IF ~totalEarningsIndexWeight.ok THEN Fail ELSE
    LET weightOfCleanIndexValueForIntegrityIndexWeight == ReadBytes(totalEarningsIndexWeight.rest, 16) IN IF ~weightOfCleanIndexValueForIntegrityIndexWeight.ok THEN Fail ELSE
    LET weightOfSumIndexValueForIntegrityIndexWeight == ReadBytes(weightOfCleanIndexValueForIntegrityIndexWeight.rest, 16) IN IF ~weightOfSumIndexValueForIntegrityIndexWeight.ok THEN Fail ELSE
    LET averageDuration == ReadBytes(weightOfSumIndexValueForIntegrityIndexWeight.rest, 16) IN IF ~averageDuration.ok THEN Fail ELSE
    LET averageConvexity == ReadBytes(averageDuration.rest, 16) IN IF ~averageConvexity.ok THEN Fail ELSE
    LET averageYld == ReadBytes(averageConvexity.rest, 16) IN IF ~averageYld.ok THEN Fail ELSE
    LET transmissionTime == ReadBytes(averageYld.rest, 8) IN IF ~transmissionTime.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(transmissionTime.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ calculatingDate                                |-> calculatingDate.value,
         calculatingTime                                |-> calculatingTime.value,
         groupCode                                      |-> groupCode.value,
         maturityCode                                   |-> maturityCode.value,
         cleanPriceIndexKrx                             |-> cleanPriceIndexKrx.value,
         totalEarningsIndex                             |-> totalEarningsIndex.value,
         cleanPriceIndexWeight                          |-> cleanPriceIndexWeight.value,
         totalEarningsIndexWeight                       |-> totalEarningsIndexWeight.value,
         weightOfCleanIndexValueForIntegrityIndexWeight |-> weightOfCleanIndexValueForIntegrityIndexWeight.value,
         weightOfSumIndexValueForIntegrityIndexWeight   |-> weightOfSumIndexValueForIntegrityIndexWeight.value,
         averageDuration                                |-> averageDuration.value,
         averageConvexity                               |-> averageConvexity.value,
         averageYld                                     |-> averageYld.value,
         transmissionTime                               |-> transmissionTime.value,
         endKeyword                                     |-> endKeyword.value ], endKeyword.rest)

ZeroBondPrimeIndexMessage ==
    [ calculatingDate                                |-> [i \in 1 .. 8 |-> 0],
      calculatingTime                                |-> [i \in 1 .. 8 |-> 0],
      groupCode                                      |-> [i \in 1 .. 5 |-> 0],
      maturityCode                                   |-> [i \in 1 .. 3 |-> 0],
      cleanPriceIndexKrx                             |-> [i \in 1 .. 16 |-> 0],
      totalEarningsIndex                             |-> [i \in 1 .. 16 |-> 0],
      cleanPriceIndexWeight                          |-> [i \in 1 .. 16 |-> 0],
      totalEarningsIndexWeight                       |-> [i \in 1 .. 16 |-> 0],
      weightOfCleanIndexValueForIntegrityIndexWeight |-> [i \in 1 .. 16 |-> 0],
      weightOfSumIndexValueForIntegrityIndexWeight   |-> [i \in 1 .. 16 |-> 0],
      averageDuration                                |-> [i \in 1 .. 16 |-> 0],
      averageConvexity                               |-> [i \in 1 .. 16 |-> 0],
      averageYld                                     |-> [i \in 1 .. 16 |-> 0],
      transmissionTime                               |-> [i \in 1 .. 8 |-> 0],
      endKeyword                                     |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Prime Index Message at zero, then each field in turn at the values it is checked at *)
CheckedBondPrimeIndexMessage ==
    { ZeroBondPrimeIndexMessage }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.calculatingDate = one] : one \in Sample(8) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.calculatingTime = one] : one \in Sample(8) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.groupCode = one] : one \in Sample(5) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.maturityCode = one] : one \in Sample(3) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.cleanPriceIndexKrx = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.totalEarningsIndex = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.cleanPriceIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.totalEarningsIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.weightOfCleanIndexValueForIntegrityIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.weightOfSumIndexValueForIntegrityIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.averageDuration = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.averageConvexity = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.averageYld = one] : one \in Sample(16) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.transmissionTime = one] : one \in Sample(8) }
        \cup { [ZeroBondPrimeIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Ktb Index Message: 114 bytes                                       *)
(***************************************************************************)

BondKtbIndexMessage ==
    [ bondIndexId              : Sample(6),
      baseDate                 : Sample(8),
      baseTime                 : Sample(6),
      totalProfitIndex         : Sample(11),
      cleanPriceIndexKtb       : Sample(11),
      marketPriceIndexKtb      : Sample(11),
      callReinvestmentIndexKtb : Sample(11),
      zeroReinvestmentIndexKtb : Sample(11),
      futuresBasisPrice        : Sample(10),
      duration                 : Sample(7),
      convexity                : Sample(7),
      averageYtm               : Sample(7),
      averageForwardYtm        : Sample(7),
      endKeyword               : Sample(1) ]

EncodeBondKtbIndexMessage(message) ==
    message.bondIndexId
        \o message.baseDate
        \o message.baseTime
        \o message.totalProfitIndex
        \o message.cleanPriceIndexKtb
        \o message.marketPriceIndexKtb
        \o message.callReinvestmentIndexKtb
        \o message.zeroReinvestmentIndexKtb
        \o message.futuresBasisPrice
        \o message.duration
        \o message.convexity
        \o message.averageYtm
        \o message.averageForwardYtm
        \o message.endKeyword

DecodeBondKtbIndexMessage(bytes) ==
    LET bondIndexId == ReadBytes(bytes, 6) IN IF ~bondIndexId.ok THEN Fail ELSE
    LET baseDate == ReadBytes(bondIndexId.rest, 8) IN IF ~baseDate.ok THEN Fail ELSE
    LET baseTime == ReadBytes(baseDate.rest, 6) IN IF ~baseTime.ok THEN Fail ELSE
    LET totalProfitIndex == ReadBytes(baseTime.rest, 11) IN IF ~totalProfitIndex.ok THEN Fail ELSE
    LET cleanPriceIndexKtb == ReadBytes(totalProfitIndex.rest, 11) IN IF ~cleanPriceIndexKtb.ok THEN Fail ELSE
    LET marketPriceIndexKtb == ReadBytes(cleanPriceIndexKtb.rest, 11) IN IF ~marketPriceIndexKtb.ok THEN Fail ELSE
    LET callReinvestmentIndexKtb == ReadBytes(marketPriceIndexKtb.rest, 11) IN IF ~callReinvestmentIndexKtb.ok THEN Fail ELSE
    LET zeroReinvestmentIndexKtb == ReadBytes(callReinvestmentIndexKtb.rest, 11) IN IF ~zeroReinvestmentIndexKtb.ok THEN Fail ELSE
    LET futuresBasisPrice == ReadBytes(zeroReinvestmentIndexKtb.rest, 10) IN IF ~futuresBasisPrice.ok THEN Fail ELSE
    LET duration == ReadBytes(futuresBasisPrice.rest, 7) IN IF ~duration.ok THEN Fail ELSE
    LET convexity == ReadBytes(duration.rest, 7) IN IF ~convexity.ok THEN Fail ELSE
    LET averageYtm == ReadBytes(convexity.rest, 7) IN IF ~averageYtm.ok THEN Fail ELSE
    LET averageForwardYtm == ReadBytes(averageYtm.rest, 7) IN IF ~averageForwardYtm.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(averageForwardYtm.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ bondIndexId              |-> bondIndexId.value,
         baseDate                 |-> baseDate.value,
         baseTime                 |-> baseTime.value,
         totalProfitIndex         |-> totalProfitIndex.value,
         cleanPriceIndexKtb       |-> cleanPriceIndexKtb.value,
         marketPriceIndexKtb      |-> marketPriceIndexKtb.value,
         callReinvestmentIndexKtb |-> callReinvestmentIndexKtb.value,
         zeroReinvestmentIndexKtb |-> zeroReinvestmentIndexKtb.value,
         futuresBasisPrice        |-> futuresBasisPrice.value,
         duration                 |-> duration.value,
         convexity                |-> convexity.value,
         averageYtm               |-> averageYtm.value,
         averageForwardYtm        |-> averageForwardYtm.value,
         endKeyword               |-> endKeyword.value ], endKeyword.rest)

ZeroBondKtbIndexMessage ==
    [ bondIndexId              |-> [i \in 1 .. 6 |-> 0],
      baseDate                 |-> [i \in 1 .. 8 |-> 0],
      baseTime                 |-> [i \in 1 .. 6 |-> 0],
      totalProfitIndex         |-> [i \in 1 .. 11 |-> 0],
      cleanPriceIndexKtb       |-> [i \in 1 .. 11 |-> 0],
      marketPriceIndexKtb      |-> [i \in 1 .. 11 |-> 0],
      callReinvestmentIndexKtb |-> [i \in 1 .. 11 |-> 0],
      zeroReinvestmentIndexKtb |-> [i \in 1 .. 11 |-> 0],
      futuresBasisPrice        |-> [i \in 1 .. 10 |-> 0],
      duration                 |-> [i \in 1 .. 7 |-> 0],
      convexity                |-> [i \in 1 .. 7 |-> 0],
      averageYtm               |-> [i \in 1 .. 7 |-> 0],
      averageForwardYtm        |-> [i \in 1 .. 7 |-> 0],
      endKeyword               |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Ktb Index Message at zero, then each field in turn at the values it is checked at *)
CheckedBondKtbIndexMessage ==
    { ZeroBondKtbIndexMessage }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.bondIndexId = one] : one \in Sample(6) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.baseDate = one] : one \in Sample(8) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.baseTime = one] : one \in Sample(6) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.totalProfitIndex = one] : one \in Sample(11) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.cleanPriceIndexKtb = one] : one \in Sample(11) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.marketPriceIndexKtb = one] : one \in Sample(11) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.callReinvestmentIndexKtb = one] : one \in Sample(11) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.zeroReinvestmentIndexKtb = one] : one \in Sample(11) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.futuresBasisPrice = one] : one \in Sample(10) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.duration = one] : one \in Sample(7) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.convexity = one] : one \in Sample(7) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.averageYtm = one] : one \in Sample(7) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.averageForwardYtm = one] : one \in Sample(7) }
        \cup { [ZeroBondKtbIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Ktb Index Term Structure Message: 61 bytes                         *)
(***************************************************************************)

BondKtbIndexTermStructureMessage ==
    [ bondIndexId      : Sample(6),
      baseDate         : Sample(8),
      baseTime         : Sample(6),
      isinCode         : Sample(12),
      basisPrice       : Sample(10),
      cleanPrice       : Sample(10),
      averageYtm       : Sample(7),
      indexConstituent : Sample(1),
      endKeyword       : Sample(1) ]

EncodeBondKtbIndexTermStructureMessage(message) ==
    message.bondIndexId
        \o message.baseDate
        \o message.baseTime
        \o message.isinCode
        \o message.basisPrice
        \o message.cleanPrice
        \o message.averageYtm
        \o message.indexConstituent
        \o message.endKeyword

DecodeBondKtbIndexTermStructureMessage(bytes) ==
    LET bondIndexId == ReadBytes(bytes, 6) IN IF ~bondIndexId.ok THEN Fail ELSE
    LET baseDate == ReadBytes(bondIndexId.rest, 8) IN IF ~baseDate.ok THEN Fail ELSE
    LET baseTime == ReadBytes(baseDate.rest, 6) IN IF ~baseTime.ok THEN Fail ELSE
    LET isinCode == ReadBytes(baseTime.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET basisPrice == ReadBytes(isinCode.rest, 10) IN IF ~basisPrice.ok THEN Fail ELSE
    LET cleanPrice == ReadBytes(basisPrice.rest, 10) IN IF ~cleanPrice.ok THEN Fail ELSE
    LET averageYtm == ReadBytes(cleanPrice.rest, 7) IN IF ~averageYtm.ok THEN Fail ELSE
    LET indexConstituent == ReadBytes(averageYtm.rest, 1) IN IF ~indexConstituent.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(indexConstituent.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ bondIndexId      |-> bondIndexId.value,
         baseDate         |-> baseDate.value,
         baseTime         |-> baseTime.value,
         isinCode         |-> isinCode.value,
         basisPrice       |-> basisPrice.value,
         cleanPrice       |-> cleanPrice.value,
         averageYtm       |-> averageYtm.value,
         indexConstituent |-> indexConstituent.value,
         endKeyword       |-> endKeyword.value ], endKeyword.rest)

ZeroBondKtbIndexTermStructureMessage ==
    [ bondIndexId      |-> [i \in 1 .. 6 |-> 0],
      baseDate         |-> [i \in 1 .. 8 |-> 0],
      baseTime         |-> [i \in 1 .. 6 |-> 0],
      isinCode         |-> [i \in 1 .. 12 |-> 0],
      basisPrice       |-> [i \in 1 .. 10 |-> 0],
      cleanPrice       |-> [i \in 1 .. 10 |-> 0],
      averageYtm       |-> [i \in 1 .. 7 |-> 0],
      indexConstituent |-> [i \in 1 .. 1 |-> 0],
      endKeyword       |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Ktb Index Term Structure Message at zero, then each field in turn at the values it is checked at *)
CheckedBondKtbIndexTermStructureMessage ==
    { ZeroBondKtbIndexTermStructureMessage }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.bondIndexId = one] : one \in Sample(6) }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.baseDate = one] : one \in Sample(8) }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.baseTime = one] : one \in Sample(6) }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.basisPrice = one] : one \in Sample(10) }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.cleanPrice = one] : one \in Sample(10) }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.averageYtm = one] : one \in Sample(7) }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.indexConstituent = one] : one \in Sample(1) }
        \cup { [ZeroBondKtbIndexTermStructureMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Index Krx Message: 518 bytes                                       *)
(***************************************************************************)

BondIndexKrxMessage ==
    [ messageSequenceNumber                                     : Sample(8),
      calculatingDate                                           : Sample(8),
      indexId                                                   : Sample(6),
      cleanPriceIndexKrx                                        : Sample(16),
      totalEarningsIndex                                        : Sample(16),
      marketPriceIndexKrx                                       : Sample(16),
      zeroReinvestmentIndexKrx                                  : Sample(16),
      callReinvestmentIndexKrx                                  : Sample(16),
      cleanPriceIndexWeight                                     : Sample(16),
      totalEarningsIndexWeight                                  : Sample(16),
      marketPriceIndexWeight                                    : Sample(16),
      zeroReInvestmentIndexWeight                               : Sample(16),
      callReInvestmentIndexWeight                               : Sample(16),
      weightOfCleanIndexValueForIntegrityIndexWeight            : Sample(16),
      weightOfSumIndexValueForIntegrityIndexWeight              : Sample(16),
      weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight : Sample(16),
      weightOfCallReInvestmentIndexValueForIntegrityIndexWeight : Sample(16),
      averageDuration                                           : Sample(16),
      averageConvexity                                          : Sample(16),
      averageYld                                                : Sample(16),
      averageCouponPrice                                        : Sample(16),
      averageRemainingMaturityPrice                             : Sample(16),
      averageCurrentYield                                       : Sample(16),
      averageSpreadSign                                         : Sample(1),
      averageSpread                                             : Sample(16),
      indexNumberOfSecurities                                   : Sample(8),
      issuedAmount                                              : Sample(20),
      issuedAmountWeight                                        : Sample(16),
      indexMarketCapitalization                                 : Sample(20),
      marketCapitalizationWeight                                : Sample(16),
      accumulatedCash                                           : Sample(26),
      cashInflow                                                : Sample(26),
      reinvestCallCash                                          : Sample(26),
      endKeyword                                                : Sample(1) ]

EncodeBondIndexKrxMessage(message) ==
    message.messageSequenceNumber
        \o message.calculatingDate
        \o message.indexId
        \o message.cleanPriceIndexKrx
        \o message.totalEarningsIndex
        \o message.marketPriceIndexKrx
        \o message.zeroReinvestmentIndexKrx
        \o message.callReinvestmentIndexKrx
        \o message.cleanPriceIndexWeight
        \o message.totalEarningsIndexWeight
        \o message.marketPriceIndexWeight
        \o message.zeroReInvestmentIndexWeight
        \o message.callReInvestmentIndexWeight
        \o message.weightOfCleanIndexValueForIntegrityIndexWeight
        \o message.weightOfSumIndexValueForIntegrityIndexWeight
        \o message.weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight
        \o message.weightOfCallReInvestmentIndexValueForIntegrityIndexWeight
        \o message.averageDuration
        \o message.averageConvexity
        \o message.averageYld
        \o message.averageCouponPrice
        \o message.averageRemainingMaturityPrice
        \o message.averageCurrentYield
        \o message.averageSpreadSign
        \o message.averageSpread
        \o message.indexNumberOfSecurities
        \o message.issuedAmount
        \o message.issuedAmountWeight
        \o message.indexMarketCapitalization
        \o message.marketCapitalizationWeight
        \o message.accumulatedCash
        \o message.cashInflow
        \o message.reinvestCallCash
        \o message.endKeyword

DecodeBondIndexKrxMessage(bytes) ==
    LET messageSequenceNumber == ReadBytes(bytes, 8) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET calculatingDate == ReadBytes(messageSequenceNumber.rest, 8) IN IF ~calculatingDate.ok THEN Fail ELSE
    LET indexId == ReadBytes(calculatingDate.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET cleanPriceIndexKrx == ReadBytes(indexId.rest, 16) IN IF ~cleanPriceIndexKrx.ok THEN Fail ELSE
    LET totalEarningsIndex == ReadBytes(cleanPriceIndexKrx.rest, 16) IN IF ~totalEarningsIndex.ok THEN Fail ELSE
    LET marketPriceIndexKrx == ReadBytes(totalEarningsIndex.rest, 16) IN IF ~marketPriceIndexKrx.ok THEN Fail ELSE
    LET zeroReinvestmentIndexKrx == ReadBytes(marketPriceIndexKrx.rest, 16) IN IF ~zeroReinvestmentIndexKrx.ok THEN Fail ELSE
    LET callReinvestmentIndexKrx == ReadBytes(zeroReinvestmentIndexKrx.rest, 16) IN IF ~callReinvestmentIndexKrx.ok THEN Fail ELSE
    LET cleanPriceIndexWeight == ReadBytes(callReinvestmentIndexKrx.rest, 16) IN IF ~cleanPriceIndexWeight.ok THEN Fail ELSE
    LET totalEarningsIndexWeight == ReadBytes(cleanPriceIndexWeight.rest, 16) IN IF ~totalEarningsIndexWeight.ok THEN Fail ELSE
    LET marketPriceIndexWeight == ReadBytes(totalEarningsIndexWeight.rest, 16) IN IF ~marketPriceIndexWeight.ok THEN Fail ELSE
    LET zeroReInvestmentIndexWeight == ReadBytes(marketPriceIndexWeight.rest, 16) IN IF ~zeroReInvestmentIndexWeight.ok THEN Fail ELSE
    LET callReInvestmentIndexWeight == ReadBytes(zeroReInvestmentIndexWeight.rest, 16) IN IF ~callReInvestmentIndexWeight.ok THEN Fail ELSE
    LET weightOfCleanIndexValueForIntegrityIndexWeight == ReadBytes(callReInvestmentIndexWeight.rest, 16) IN IF ~weightOfCleanIndexValueForIntegrityIndexWeight.ok THEN Fail ELSE
    LET weightOfSumIndexValueForIntegrityIndexWeight == ReadBytes(weightOfCleanIndexValueForIntegrityIndexWeight.rest, 16) IN IF ~weightOfSumIndexValueForIntegrityIndexWeight.ok THEN Fail ELSE
    LET weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight == ReadBytes(weightOfSumIndexValueForIntegrityIndexWeight.rest, 16) IN IF ~weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight.ok THEN Fail ELSE
    LET weightOfCallReInvestmentIndexValueForIntegrityIndexWeight == ReadBytes(weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight.rest, 16) IN IF ~weightOfCallReInvestmentIndexValueForIntegrityIndexWeight.ok THEN Fail ELSE
    LET averageDuration == ReadBytes(weightOfCallReInvestmentIndexValueForIntegrityIndexWeight.rest, 16) IN IF ~averageDuration.ok THEN Fail ELSE
    LET averageConvexity == ReadBytes(averageDuration.rest, 16) IN IF ~averageConvexity.ok THEN Fail ELSE
    LET averageYld == ReadBytes(averageConvexity.rest, 16) IN IF ~averageYld.ok THEN Fail ELSE
    LET averageCouponPrice == ReadBytes(averageYld.rest, 16) IN IF ~averageCouponPrice.ok THEN Fail ELSE
    LET averageRemainingMaturityPrice == ReadBytes(averageCouponPrice.rest, 16) IN IF ~averageRemainingMaturityPrice.ok THEN Fail ELSE
    LET averageCurrentYield == ReadBytes(averageRemainingMaturityPrice.rest, 16) IN IF ~averageCurrentYield.ok THEN Fail ELSE
    LET averageSpreadSign == ReadBytes(averageCurrentYield.rest, 1) IN IF ~averageSpreadSign.ok THEN Fail ELSE
    LET averageSpread == ReadBytes(averageSpreadSign.rest, 16) IN IF ~averageSpread.ok THEN Fail ELSE
    LET indexNumberOfSecurities == ReadBytes(averageSpread.rest, 8) IN IF ~indexNumberOfSecurities.ok THEN Fail ELSE
    LET issuedAmount == ReadBytes(indexNumberOfSecurities.rest, 20) IN IF ~issuedAmount.ok THEN Fail ELSE
    LET issuedAmountWeight == ReadBytes(issuedAmount.rest, 16) IN IF ~issuedAmountWeight.ok THEN Fail ELSE
    LET indexMarketCapitalization == ReadBytes(issuedAmountWeight.rest, 20) IN IF ~indexMarketCapitalization.ok THEN Fail ELSE
    LET marketCapitalizationWeight == ReadBytes(indexMarketCapitalization.rest, 16) IN IF ~marketCapitalizationWeight.ok THEN Fail ELSE
    LET accumulatedCash == ReadBytes(marketCapitalizationWeight.rest, 26) IN IF ~accumulatedCash.ok THEN Fail ELSE
    LET cashInflow == ReadBytes(accumulatedCash.rest, 26) IN IF ~cashInflow.ok THEN Fail ELSE
    LET reinvestCallCash == ReadBytes(cashInflow.rest, 26) IN IF ~reinvestCallCash.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(reinvestCallCash.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumber                                     |-> messageSequenceNumber.value,
         calculatingDate                                           |-> calculatingDate.value,
         indexId                                                   |-> indexId.value,
         cleanPriceIndexKrx                                        |-> cleanPriceIndexKrx.value,
         totalEarningsIndex                                        |-> totalEarningsIndex.value,
         marketPriceIndexKrx                                       |-> marketPriceIndexKrx.value,
         zeroReinvestmentIndexKrx                                  |-> zeroReinvestmentIndexKrx.value,
         callReinvestmentIndexKrx                                  |-> callReinvestmentIndexKrx.value,
         cleanPriceIndexWeight                                     |-> cleanPriceIndexWeight.value,
         totalEarningsIndexWeight                                  |-> totalEarningsIndexWeight.value,
         marketPriceIndexWeight                                    |-> marketPriceIndexWeight.value,
         zeroReInvestmentIndexWeight                               |-> zeroReInvestmentIndexWeight.value,
         callReInvestmentIndexWeight                               |-> callReInvestmentIndexWeight.value,
         weightOfCleanIndexValueForIntegrityIndexWeight            |-> weightOfCleanIndexValueForIntegrityIndexWeight.value,
         weightOfSumIndexValueForIntegrityIndexWeight              |-> weightOfSumIndexValueForIntegrityIndexWeight.value,
         weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight |-> weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight.value,
         weightOfCallReInvestmentIndexValueForIntegrityIndexWeight |-> weightOfCallReInvestmentIndexValueForIntegrityIndexWeight.value,
         averageDuration                                           |-> averageDuration.value,
         averageConvexity                                          |-> averageConvexity.value,
         averageYld                                                |-> averageYld.value,
         averageCouponPrice                                        |-> averageCouponPrice.value,
         averageRemainingMaturityPrice                             |-> averageRemainingMaturityPrice.value,
         averageCurrentYield                                       |-> averageCurrentYield.value,
         averageSpreadSign                                         |-> averageSpreadSign.value,
         averageSpread                                             |-> averageSpread.value,
         indexNumberOfSecurities                                   |-> indexNumberOfSecurities.value,
         issuedAmount                                              |-> issuedAmount.value,
         issuedAmountWeight                                        |-> issuedAmountWeight.value,
         indexMarketCapitalization                                 |-> indexMarketCapitalization.value,
         marketCapitalizationWeight                                |-> marketCapitalizationWeight.value,
         accumulatedCash                                           |-> accumulatedCash.value,
         cashInflow                                                |-> cashInflow.value,
         reinvestCallCash                                          |-> reinvestCallCash.value,
         endKeyword                                                |-> endKeyword.value ], endKeyword.rest)

ZeroBondIndexKrxMessage ==
    [ messageSequenceNumber                                     |-> [i \in 1 .. 8 |-> 0],
      calculatingDate                                           |-> [i \in 1 .. 8 |-> 0],
      indexId                                                   |-> [i \in 1 .. 6 |-> 0],
      cleanPriceIndexKrx                                        |-> [i \in 1 .. 16 |-> 0],
      totalEarningsIndex                                        |-> [i \in 1 .. 16 |-> 0],
      marketPriceIndexKrx                                       |-> [i \in 1 .. 16 |-> 0],
      zeroReinvestmentIndexKrx                                  |-> [i \in 1 .. 16 |-> 0],
      callReinvestmentIndexKrx                                  |-> [i \in 1 .. 16 |-> 0],
      cleanPriceIndexWeight                                     |-> [i \in 1 .. 16 |-> 0],
      totalEarningsIndexWeight                                  |-> [i \in 1 .. 16 |-> 0],
      marketPriceIndexWeight                                    |-> [i \in 1 .. 16 |-> 0],
      zeroReInvestmentIndexWeight                               |-> [i \in 1 .. 16 |-> 0],
      callReInvestmentIndexWeight                               |-> [i \in 1 .. 16 |-> 0],
      weightOfCleanIndexValueForIntegrityIndexWeight            |-> [i \in 1 .. 16 |-> 0],
      weightOfSumIndexValueForIntegrityIndexWeight              |-> [i \in 1 .. 16 |-> 0],
      weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight |-> [i \in 1 .. 16 |-> 0],
      weightOfCallReInvestmentIndexValueForIntegrityIndexWeight |-> [i \in 1 .. 16 |-> 0],
      averageDuration                                           |-> [i \in 1 .. 16 |-> 0],
      averageConvexity                                          |-> [i \in 1 .. 16 |-> 0],
      averageYld                                                |-> [i \in 1 .. 16 |-> 0],
      averageCouponPrice                                        |-> [i \in 1 .. 16 |-> 0],
      averageRemainingMaturityPrice                             |-> [i \in 1 .. 16 |-> 0],
      averageCurrentYield                                       |-> [i \in 1 .. 16 |-> 0],
      averageSpreadSign                                         |-> [i \in 1 .. 1 |-> 0],
      averageSpread                                             |-> [i \in 1 .. 16 |-> 0],
      indexNumberOfSecurities                                   |-> [i \in 1 .. 8 |-> 0],
      issuedAmount                                              |-> [i \in 1 .. 20 |-> 0],
      issuedAmountWeight                                        |-> [i \in 1 .. 16 |-> 0],
      indexMarketCapitalization                                 |-> [i \in 1 .. 20 |-> 0],
      marketCapitalizationWeight                                |-> [i \in 1 .. 16 |-> 0],
      accumulatedCash                                           |-> [i \in 1 .. 26 |-> 0],
      cashInflow                                                |-> [i \in 1 .. 26 |-> 0],
      reinvestCallCash                                          |-> [i \in 1 .. 26 |-> 0],
      endKeyword                                                |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Index Krx Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIndexKrxMessage ==
    { ZeroBondIndexKrxMessage }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.messageSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.calculatingDate = one] : one \in Sample(8) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.cleanPriceIndexKrx = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.totalEarningsIndex = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.marketPriceIndexKrx = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.zeroReinvestmentIndexKrx = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.callReinvestmentIndexKrx = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.cleanPriceIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.totalEarningsIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.marketPriceIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.zeroReInvestmentIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.callReInvestmentIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.weightOfCleanIndexValueForIntegrityIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.weightOfSumIndexValueForIntegrityIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.weightOfCallReInvestmentIndexValueForIntegrityIndexWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.averageDuration = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.averageConvexity = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.averageYld = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.averageCouponPrice = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.averageRemainingMaturityPrice = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.averageCurrentYield = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.averageSpreadSign = one] : one \in Sample(1) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.averageSpread = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.indexNumberOfSecurities = one] : one \in Sample(8) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.issuedAmount = one] : one \in Sample(20) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.issuedAmountWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.indexMarketCapitalization = one] : one \in Sample(20) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.marketCapitalizationWeight = one] : one \in Sample(16) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.accumulatedCash = one] : one \in Sample(26) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.cashInflow = one] : one \in Sample(26) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.reinvestCallCash = one] : one \in Sample(26) }
        \cup { [ZeroBondIndexKrxMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreign Partnership Index 1 Message: 39 bytes                           *)
(***************************************************************************)

ForeignPartnershipIndex1Message ==
    [ indexId              : Sample(6),
      isinCode             : Sample(12),
      calculationTime      : Sample(6),
      index                : Sample(9),
      closingPriceTypeCode : Sample(1),
      filler4              : Sample(4),
      endKeyword           : Sample(1) ]

EncodeForeignPartnershipIndex1Message(message) ==
    message.indexId
        \o message.isinCode
        \o message.calculationTime
        \o message.index
        \o message.closingPriceTypeCode
        \o message.filler4
        \o message.endKeyword

DecodeForeignPartnershipIndex1Message(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(indexId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET calculationTime == ReadBytes(isinCode.rest, 6) IN IF ~calculationTime.ok THEN Fail ELSE
    LET index == ReadBytes(calculationTime.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET closingPriceTypeCode == ReadBytes(index.rest, 1) IN IF ~closingPriceTypeCode.ok THEN Fail ELSE
    LET filler4 == ReadBytes(closingPriceTypeCode.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId              |-> indexId.value,
         isinCode             |-> isinCode.value,
         calculationTime      |-> calculationTime.value,
         index                |-> index.value,
         closingPriceTypeCode |-> closingPriceTypeCode.value,
         filler4              |-> filler4.value,
         endKeyword           |-> endKeyword.value ], endKeyword.rest)

ZeroForeignPartnershipIndex1Message ==
    [ indexId              |-> [i \in 1 .. 6 |-> 0],
      isinCode             |-> [i \in 1 .. 12 |-> 0],
      calculationTime      |-> [i \in 1 .. 6 |-> 0],
      index                |-> [i \in 1 .. 9 |-> 0],
      closingPriceTypeCode |-> [i \in 1 .. 1 |-> 0],
      filler4              |-> [i \in 1 .. 4 |-> 0],
      endKeyword           |-> [i \in 1 .. 1 |-> 0] ]

(* Foreign Partnership Index 1 Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignPartnershipIndex1Message ==
    { ZeroForeignPartnershipIndex1Message }
        \cup { [ZeroForeignPartnershipIndex1Message EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroForeignPartnershipIndex1Message EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroForeignPartnershipIndex1Message EXCEPT !.calculationTime = one] : one \in Sample(6) }
        \cup { [ZeroForeignPartnershipIndex1Message EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroForeignPartnershipIndex1Message EXCEPT !.closingPriceTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroForeignPartnershipIndex1Message EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroForeignPartnershipIndex1Message EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreign Partnership Index 2 Message: 73 bytes                           *)
(***************************************************************************)

ForeignPartnershipIndex2Message ==
    [ indexId                              : Sample(6),
      isinCode                             : Sample(12),
      calculationTime                      : Sample(6),
      index                                : Sample(9),
      indexChangeSignAgainstThePreviousDay : Sample(1),
      indexChangeAgainstThePreviousDay     : Sample(9),
      accumulatedTradingVolume             : Sample(12),
      accumulatedTradingValue              : Sample(12),
      closingPriceTypeCode                 : Sample(1),
      filler4                              : Sample(4),
      endKeyword                           : Sample(1) ]

EncodeForeignPartnershipIndex2Message(message) ==
    message.indexId
        \o message.isinCode
        \o message.calculationTime
        \o message.index
        \o message.indexChangeSignAgainstThePreviousDay
        \o message.indexChangeAgainstThePreviousDay
        \o message.accumulatedTradingVolume
        \o message.accumulatedTradingValue
        \o message.closingPriceTypeCode
        \o message.filler4
        \o message.endKeyword

DecodeForeignPartnershipIndex2Message(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(indexId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET calculationTime == ReadBytes(isinCode.rest, 6) IN IF ~calculationTime.ok THEN Fail ELSE
    LET index == ReadBytes(calculationTime.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET indexChangeSignAgainstThePreviousDay == ReadBytes(index.rest, 1) IN IF ~indexChangeSignAgainstThePreviousDay.ok THEN Fail ELSE
    LET indexChangeAgainstThePreviousDay == ReadBytes(indexChangeSignAgainstThePreviousDay.rest, 9) IN IF ~indexChangeAgainstThePreviousDay.ok THEN Fail ELSE
    LET accumulatedTradingVolume == ReadBytes(indexChangeAgainstThePreviousDay.rest, 12) IN IF ~accumulatedTradingVolume.ok THEN Fail ELSE
    LET accumulatedTradingValue == ReadBytes(accumulatedTradingVolume.rest, 12) IN IF ~accumulatedTradingValue.ok THEN Fail ELSE
    LET closingPriceTypeCode == ReadBytes(accumulatedTradingValue.rest, 1) IN IF ~closingPriceTypeCode.ok THEN Fail ELSE
    LET filler4 == ReadBytes(closingPriceTypeCode.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId                              |-> indexId.value,
         isinCode                             |-> isinCode.value,
         calculationTime                      |-> calculationTime.value,
         index                                |-> index.value,
         indexChangeSignAgainstThePreviousDay |-> indexChangeSignAgainstThePreviousDay.value,
         indexChangeAgainstThePreviousDay     |-> indexChangeAgainstThePreviousDay.value,
         accumulatedTradingVolume             |-> accumulatedTradingVolume.value,
         accumulatedTradingValue              |-> accumulatedTradingValue.value,
         closingPriceTypeCode                 |-> closingPriceTypeCode.value,
         filler4                              |-> filler4.value,
         endKeyword                           |-> endKeyword.value ], endKeyword.rest)

ZeroForeignPartnershipIndex2Message ==
    [ indexId                              |-> [i \in 1 .. 6 |-> 0],
      isinCode                             |-> [i \in 1 .. 12 |-> 0],
      calculationTime                      |-> [i \in 1 .. 6 |-> 0],
      index                                |-> [i \in 1 .. 9 |-> 0],
      indexChangeSignAgainstThePreviousDay |-> [i \in 1 .. 1 |-> 0],
      indexChangeAgainstThePreviousDay     |-> [i \in 1 .. 9 |-> 0],
      accumulatedTradingVolume             |-> [i \in 1 .. 12 |-> 0],
      accumulatedTradingValue              |-> [i \in 1 .. 12 |-> 0],
      closingPriceTypeCode                 |-> [i \in 1 .. 1 |-> 0],
      filler4                              |-> [i \in 1 .. 4 |-> 0],
      endKeyword                           |-> [i \in 1 .. 1 |-> 0] ]

(* Foreign Partnership Index 2 Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignPartnershipIndex2Message ==
    { ZeroForeignPartnershipIndex2Message }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.calculationTime = one] : one \in Sample(6) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.indexChangeSignAgainstThePreviousDay = one] : one \in Sample(1) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.indexChangeAgainstThePreviousDay = one] : one \in Sample(9) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.accumulatedTradingVolume = one] : one \in Sample(12) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.accumulatedTradingValue = one] : one \in Sample(12) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.closingPriceTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroForeignPartnershipIndex2Message EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreign Partnership Index 1 Holiday Message: 49 bytes                   *)
(***************************************************************************)

ForeignPartnershipIndex1HolidayMessage ==
    [ batchDate            : Sample(8),
      businessDate         : Sample(8),
      indexId              : Sample(6),
      isinCode             : Sample(12),
      index                : Sample(9),
      closingPriceTypeCode : Sample(1),
      filler4              : Sample(4),
      endKeyword           : Sample(1) ]

EncodeForeignPartnershipIndex1HolidayMessage(message) ==
    message.batchDate
        \o message.businessDate
        \o message.indexId
        \o message.isinCode
        \o message.index
        \o message.closingPriceTypeCode
        \o message.filler4
        \o message.endKeyword

DecodeForeignPartnershipIndex1HolidayMessage(bytes) ==
    LET batchDate == ReadBytes(bytes, 8) IN IF ~batchDate.ok THEN Fail ELSE
    LET businessDate == ReadBytes(batchDate.rest, 8) IN IF ~businessDate.ok THEN Fail ELSE
    LET indexId == ReadBytes(businessDate.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isinCode == ReadBytes(indexId.rest, 12) IN IF ~isinCode.ok THEN Fail ELSE
    LET index == ReadBytes(isinCode.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET closingPriceTypeCode == ReadBytes(index.rest, 1) IN IF ~closingPriceTypeCode.ok THEN Fail ELSE
    LET filler4 == ReadBytes(closingPriceTypeCode.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ batchDate            |-> batchDate.value,
         businessDate         |-> businessDate.value,
         indexId              |-> indexId.value,
         isinCode             |-> isinCode.value,
         index                |-> index.value,
         closingPriceTypeCode |-> closingPriceTypeCode.value,
         filler4              |-> filler4.value,
         endKeyword           |-> endKeyword.value ], endKeyword.rest)

ZeroForeignPartnershipIndex1HolidayMessage ==
    [ batchDate            |-> [i \in 1 .. 8 |-> 0],
      businessDate         |-> [i \in 1 .. 8 |-> 0],
      indexId              |-> [i \in 1 .. 6 |-> 0],
      isinCode             |-> [i \in 1 .. 12 |-> 0],
      index                |-> [i \in 1 .. 9 |-> 0],
      closingPriceTypeCode |-> [i \in 1 .. 1 |-> 0],
      filler4              |-> [i \in 1 .. 4 |-> 0],
      endKeyword           |-> [i \in 1 .. 1 |-> 0] ]

(* Foreign Partnership Index 1 Holiday Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignPartnershipIndex1HolidayMessage ==
    { ZeroForeignPartnershipIndex1HolidayMessage }
        \cup { [ZeroForeignPartnershipIndex1HolidayMessage EXCEPT !.batchDate = one] : one \in Sample(8) }
        \cup { [ZeroForeignPartnershipIndex1HolidayMessage EXCEPT !.businessDate = one] : one \in Sample(8) }
        \cup { [ZeroForeignPartnershipIndex1HolidayMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroForeignPartnershipIndex1HolidayMessage EXCEPT !.isinCode = one] : one \in Sample(12) }
        \cup { [ZeroForeignPartnershipIndex1HolidayMessage EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroForeignPartnershipIndex1HolidayMessage EXCEPT !.closingPriceTypeCode = one] : one \in Sample(1) }
        \cup { [ZeroForeignPartnershipIndex1HolidayMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroForeignPartnershipIndex1HolidayMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Krx Us Treasury Bond 10 Y Index Message: 151 bytes                      *)
(***************************************************************************)

KrxUsTreasuryBond10YIndexMessage ==
    [ messageSequenceNumberTreasury : Sample(8),
      calculatingDate               : Sample(8),
      indexId                       : Sample(6),
      totalEarningsIndex            : Sample(16),
      cleanPriceIndex               : Sample(16),
      marketPriceIndex              : Sample(16),
      averageDuration               : Sample(16),
      averageConvexity              : Sample(16),
      averageYld                    : Sample(16),
      averageCouponPrice            : Sample(16),
      averageRemainingMaturityPrice : Sample(16),
      endKeyword                    : Sample(1) ]

EncodeKrxUsTreasuryBond10YIndexMessage(message) ==
    message.messageSequenceNumberTreasury
        \o message.calculatingDate
        \o message.indexId
        \o message.totalEarningsIndex
        \o message.cleanPriceIndex
        \o message.marketPriceIndex
        \o message.averageDuration
        \o message.averageConvexity
        \o message.averageYld
        \o message.averageCouponPrice
        \o message.averageRemainingMaturityPrice
        \o message.endKeyword

DecodeKrxUsTreasuryBond10YIndexMessage(bytes) ==
    LET messageSequenceNumberTreasury == ReadBytes(bytes, 8) IN IF ~messageSequenceNumberTreasury.ok THEN Fail ELSE
    LET calculatingDate == ReadBytes(messageSequenceNumberTreasury.rest, 8) IN IF ~calculatingDate.ok THEN Fail ELSE
    LET indexId == ReadBytes(calculatingDate.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET totalEarningsIndex == ReadBytes(indexId.rest, 16) IN IF ~totalEarningsIndex.ok THEN Fail ELSE
    LET cleanPriceIndex == ReadBytes(totalEarningsIndex.rest, 16) IN IF ~cleanPriceIndex.ok THEN Fail ELSE
    LET marketPriceIndex == ReadBytes(cleanPriceIndex.rest, 16) IN IF ~marketPriceIndex.ok THEN Fail ELSE
    LET averageDuration == ReadBytes(marketPriceIndex.rest, 16) IN IF ~averageDuration.ok THEN Fail ELSE
    LET averageConvexity == ReadBytes(averageDuration.rest, 16) IN IF ~averageConvexity.ok THEN Fail ELSE
    LET averageYld == ReadBytes(averageConvexity.rest, 16) IN IF ~averageYld.ok THEN Fail ELSE
    LET averageCouponPrice == ReadBytes(averageYld.rest, 16) IN IF ~averageCouponPrice.ok THEN Fail ELSE
    LET averageRemainingMaturityPrice == ReadBytes(averageCouponPrice.rest, 16) IN IF ~averageRemainingMaturityPrice.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(averageRemainingMaturityPrice.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ messageSequenceNumberTreasury |-> messageSequenceNumberTreasury.value,
         calculatingDate               |-> calculatingDate.value,
         indexId                       |-> indexId.value,
         totalEarningsIndex            |-> totalEarningsIndex.value,
         cleanPriceIndex               |-> cleanPriceIndex.value,
         marketPriceIndex              |-> marketPriceIndex.value,
         averageDuration               |-> averageDuration.value,
         averageConvexity              |-> averageConvexity.value,
         averageYld                    |-> averageYld.value,
         averageCouponPrice            |-> averageCouponPrice.value,
         averageRemainingMaturityPrice |-> averageRemainingMaturityPrice.value,
         endKeyword                    |-> endKeyword.value ], endKeyword.rest)

ZeroKrxUsTreasuryBond10YIndexMessage ==
    [ messageSequenceNumberTreasury |-> [i \in 1 .. 8 |-> 0],
      calculatingDate               |-> [i \in 1 .. 8 |-> 0],
      indexId                       |-> [i \in 1 .. 6 |-> 0],
      totalEarningsIndex            |-> [i \in 1 .. 16 |-> 0],
      cleanPriceIndex               |-> [i \in 1 .. 16 |-> 0],
      marketPriceIndex              |-> [i \in 1 .. 16 |-> 0],
      averageDuration               |-> [i \in 1 .. 16 |-> 0],
      averageConvexity              |-> [i \in 1 .. 16 |-> 0],
      averageYld                    |-> [i \in 1 .. 16 |-> 0],
      averageCouponPrice            |-> [i \in 1 .. 16 |-> 0],
      averageRemainingMaturityPrice |-> [i \in 1 .. 16 |-> 0],
      endKeyword                    |-> [i \in 1 .. 1 |-> 0] ]

(* Krx Us Treasury Bond 10 Y Index Message at zero, then each field in turn at the values it is checked at *)
CheckedKrxUsTreasuryBond10YIndexMessage ==
    { ZeroKrxUsTreasuryBond10YIndexMessage }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.messageSequenceNumberTreasury = one] : one \in Sample(8) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.calculatingDate = one] : one \in Sample(8) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.totalEarningsIndex = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.cleanPriceIndex = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.marketPriceIndex = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.averageDuration = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.averageConvexity = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.averageYld = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.averageCouponPrice = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.averageRemainingMaturityPrice = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Krx Us Treasury Bond 10 Y Index Constituent Message: 685 bytes          *)
(***************************************************************************)

KrxUsTreasuryBond10YIndexConstituentMessage ==
    [ sequenceNumber                 : Sample(11),
      date                           : Sample(8),
      indexCode                      : Sample(12),
      indexId                        : Sample(6),
      indexName                      : Sample(80),
      indexNameInEn                  : Sample(80),
      issueIsin                      : Sample(12),
      issueName                      : Sample(40),
      issuerName                     : Sample(80),
      issueDate                      : Sample(8),
      maturityDate                   : Sample(8),
      remainingExpiration            : Sample(22),
      faceYield                      : Sample(14),
      interestCalculationCycle       : Sample(4),
      currencyCode                   : Sample(3),
      creditGrade                    : Sample(4),
      sectorClass                    : Sample(8),
      valuationBaseDate              : Sample(8),
      todayCleanPrice                : Sample(16),
      todayPrice                     : Sample(16),
      todayWeight                    : Sample(13),
      todayYtmMarketValue            : Sample(13),
      todayBondAccruedInterest       : Sample(16),
      todayOccurrenceCash            : Sample(26),
      todayDuration                  : Sample(17),
      todayConvexity                 : Sample(17),
      lastValuationBaseDate          : Sample(8),
      previousDayCleanPrice          : Sample(16),
      previousDayPrice               : Sample(16),
      previousDayWeight              : Sample(13),
      previousDayYtmMarketValue      : Sample(13),
      previousDayBondAccruedInterest : Sample(16),
      previousDayOccurrenceCash      : Sample(26),
      previousDayDuration            : Sample(17),
      previousDayConvexity           : Sample(17),
      endKeyword                     : Sample(1) ]

EncodeKrxUsTreasuryBond10YIndexConstituentMessage(message) ==
    message.sequenceNumber
        \o message.date
        \o message.indexCode
        \o message.indexId
        \o message.indexName
        \o message.indexNameInEn
        \o message.issueIsin
        \o message.issueName
        \o message.issuerName
        \o message.issueDate
        \o message.maturityDate
        \o message.remainingExpiration
        \o message.faceYield
        \o message.interestCalculationCycle
        \o message.currencyCode
        \o message.creditGrade
        \o message.sectorClass
        \o message.valuationBaseDate
        \o message.todayCleanPrice
        \o message.todayPrice
        \o message.todayWeight
        \o message.todayYtmMarketValue
        \o message.todayBondAccruedInterest
        \o message.todayOccurrenceCash
        \o message.todayDuration
        \o message.todayConvexity
        \o message.lastValuationBaseDate
        \o message.previousDayCleanPrice
        \o message.previousDayPrice
        \o message.previousDayWeight
        \o message.previousDayYtmMarketValue
        \o message.previousDayBondAccruedInterest
        \o message.previousDayOccurrenceCash
        \o message.previousDayDuration
        \o message.previousDayConvexity
        \o message.endKeyword

DecodeKrxUsTreasuryBond10YIndexConstituentMessage(bytes) ==
    LET sequenceNumber == ReadBytes(bytes, 11) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET date == ReadBytes(sequenceNumber.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET indexCode == ReadBytes(date.rest, 12) IN IF ~indexCode.ok THEN Fail ELSE
    LET indexId == ReadBytes(indexCode.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET indexName == ReadBytes(indexId.rest, 80) IN IF ~indexName.ok THEN Fail ELSE
    LET indexNameInEn == ReadBytes(indexName.rest, 80) IN IF ~indexNameInEn.ok THEN Fail ELSE
    LET issueIsin == ReadBytes(indexNameInEn.rest, 12) IN IF ~issueIsin.ok THEN Fail ELSE
    LET issueName == ReadBytes(issueIsin.rest, 40) IN IF ~issueName.ok THEN Fail ELSE
    LET issuerName == ReadBytes(issueName.rest, 80) IN IF ~issuerName.ok THEN Fail ELSE
    LET issueDate == ReadBytes(issuerName.rest, 8) IN IF ~issueDate.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(issueDate.rest, 8) IN IF ~maturityDate.ok THEN Fail ELSE
    LET remainingExpiration == ReadBytes(maturityDate.rest, 22) IN IF ~remainingExpiration.ok THEN Fail ELSE
    LET faceYield == ReadBytes(remainingExpiration.rest, 14) IN IF ~faceYield.ok THEN Fail ELSE
    LET interestCalculationCycle == ReadBytes(faceYield.rest, 4) IN IF ~interestCalculationCycle.ok THEN Fail ELSE
    LET currencyCode == ReadBytes(interestCalculationCycle.rest, 3) IN IF ~currencyCode.ok THEN Fail ELSE
    LET creditGrade == ReadBytes(currencyCode.rest, 4) IN IF ~creditGrade.ok THEN Fail ELSE
    LET sectorClass == ReadBytes(creditGrade.rest, 8) IN IF ~sectorClass.ok THEN Fail ELSE
    LET valuationBaseDate == ReadBytes(sectorClass.rest, 8) IN IF ~valuationBaseDate.ok THEN Fail ELSE
    LET todayCleanPrice == ReadBytes(valuationBaseDate.rest, 16) IN IF ~todayCleanPrice.ok THEN Fail ELSE
    LET todayPrice == ReadBytes(todayCleanPrice.rest, 16) IN IF ~todayPrice.ok THEN Fail ELSE
    LET todayWeight == ReadBytes(todayPrice.rest, 13) IN IF ~todayWeight.ok THEN Fail ELSE
    LET todayYtmMarketValue == ReadBytes(todayWeight.rest, 13) IN IF ~todayYtmMarketValue.ok THEN Fail ELSE
    LET todayBondAccruedInterest == ReadBytes(todayYtmMarketValue.rest, 16) IN IF ~todayBondAccruedInterest.ok THEN Fail ELSE
    LET todayOccurrenceCash == ReadBytes(todayBondAccruedInterest.rest, 26) IN IF ~todayOccurrenceCash.ok THEN Fail ELSE
    LET todayDuration == ReadBytes(todayOccurrenceCash.rest, 17) IN IF ~todayDuration.ok THEN Fail ELSE
    LET todayConvexity == ReadBytes(todayDuration.rest, 17) IN IF ~todayConvexity.ok THEN Fail ELSE
    LET lastValuationBaseDate == ReadBytes(todayConvexity.rest, 8) IN IF ~lastValuationBaseDate.ok THEN Fail ELSE
    LET previousDayCleanPrice == ReadBytes(lastValuationBaseDate.rest, 16) IN IF ~previousDayCleanPrice.ok THEN Fail ELSE
    LET previousDayPrice == ReadBytes(previousDayCleanPrice.rest, 16) IN IF ~previousDayPrice.ok THEN Fail ELSE
    LET previousDayWeight == ReadBytes(previousDayPrice.rest, 13) IN IF ~previousDayWeight.ok THEN Fail ELSE
    LET previousDayYtmMarketValue == ReadBytes(previousDayWeight.rest, 13) IN IF ~previousDayYtmMarketValue.ok THEN Fail ELSE
    LET previousDayBondAccruedInterest == ReadBytes(previousDayYtmMarketValue.rest, 16) IN IF ~previousDayBondAccruedInterest.ok THEN Fail ELSE
    LET previousDayOccurrenceCash == ReadBytes(previousDayBondAccruedInterest.rest, 26) IN IF ~previousDayOccurrenceCash.ok THEN Fail ELSE
    LET previousDayDuration == ReadBytes(previousDayOccurrenceCash.rest, 17) IN IF ~previousDayDuration.ok THEN Fail ELSE
    LET previousDayConvexity == ReadBytes(previousDayDuration.rest, 17) IN IF ~previousDayConvexity.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(previousDayConvexity.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ sequenceNumber                 |-> sequenceNumber.value,
         date                           |-> date.value,
         indexCode                      |-> indexCode.value,
         indexId                        |-> indexId.value,
         indexName                      |-> indexName.value,
         indexNameInEn                  |-> indexNameInEn.value,
         issueIsin                      |-> issueIsin.value,
         issueName                      |-> issueName.value,
         issuerName                     |-> issuerName.value,
         issueDate                      |-> issueDate.value,
         maturityDate                   |-> maturityDate.value,
         remainingExpiration            |-> remainingExpiration.value,
         faceYield                      |-> faceYield.value,
         interestCalculationCycle       |-> interestCalculationCycle.value,
         currencyCode                   |-> currencyCode.value,
         creditGrade                    |-> creditGrade.value,
         sectorClass                    |-> sectorClass.value,
         valuationBaseDate              |-> valuationBaseDate.value,
         todayCleanPrice                |-> todayCleanPrice.value,
         todayPrice                     |-> todayPrice.value,
         todayWeight                    |-> todayWeight.value,
         todayYtmMarketValue            |-> todayYtmMarketValue.value,
         todayBondAccruedInterest       |-> todayBondAccruedInterest.value,
         todayOccurrenceCash            |-> todayOccurrenceCash.value,
         todayDuration                  |-> todayDuration.value,
         todayConvexity                 |-> todayConvexity.value,
         lastValuationBaseDate          |-> lastValuationBaseDate.value,
         previousDayCleanPrice          |-> previousDayCleanPrice.value,
         previousDayPrice               |-> previousDayPrice.value,
         previousDayWeight              |-> previousDayWeight.value,
         previousDayYtmMarketValue      |-> previousDayYtmMarketValue.value,
         previousDayBondAccruedInterest |-> previousDayBondAccruedInterest.value,
         previousDayOccurrenceCash      |-> previousDayOccurrenceCash.value,
         previousDayDuration            |-> previousDayDuration.value,
         previousDayConvexity           |-> previousDayConvexity.value,
         endKeyword                     |-> endKeyword.value ], endKeyword.rest)

ZeroKrxUsTreasuryBond10YIndexConstituentMessage ==
    [ sequenceNumber                 |-> [i \in 1 .. 11 |-> 0],
      date                           |-> [i \in 1 .. 8 |-> 0],
      indexCode                      |-> [i \in 1 .. 12 |-> 0],
      indexId                        |-> [i \in 1 .. 6 |-> 0],
      indexName                      |-> [i \in 1 .. 80 |-> 0],
      indexNameInEn                  |-> [i \in 1 .. 80 |-> 0],
      issueIsin                      |-> [i \in 1 .. 12 |-> 0],
      issueName                      |-> [i \in 1 .. 40 |-> 0],
      issuerName                     |-> [i \in 1 .. 80 |-> 0],
      issueDate                      |-> [i \in 1 .. 8 |-> 0],
      maturityDate                   |-> [i \in 1 .. 8 |-> 0],
      remainingExpiration            |-> [i \in 1 .. 22 |-> 0],
      faceYield                      |-> [i \in 1 .. 14 |-> 0],
      interestCalculationCycle       |-> [i \in 1 .. 4 |-> 0],
      currencyCode                   |-> [i \in 1 .. 3 |-> 0],
      creditGrade                    |-> [i \in 1 .. 4 |-> 0],
      sectorClass                    |-> [i \in 1 .. 8 |-> 0],
      valuationBaseDate              |-> [i \in 1 .. 8 |-> 0],
      todayCleanPrice                |-> [i \in 1 .. 16 |-> 0],
      todayPrice                     |-> [i \in 1 .. 16 |-> 0],
      todayWeight                    |-> [i \in 1 .. 13 |-> 0],
      todayYtmMarketValue            |-> [i \in 1 .. 13 |-> 0],
      todayBondAccruedInterest       |-> [i \in 1 .. 16 |-> 0],
      todayOccurrenceCash            |-> [i \in 1 .. 26 |-> 0],
      todayDuration                  |-> [i \in 1 .. 17 |-> 0],
      todayConvexity                 |-> [i \in 1 .. 17 |-> 0],
      lastValuationBaseDate          |-> [i \in 1 .. 8 |-> 0],
      previousDayCleanPrice          |-> [i \in 1 .. 16 |-> 0],
      previousDayPrice               |-> [i \in 1 .. 16 |-> 0],
      previousDayWeight              |-> [i \in 1 .. 13 |-> 0],
      previousDayYtmMarketValue      |-> [i \in 1 .. 13 |-> 0],
      previousDayBondAccruedInterest |-> [i \in 1 .. 16 |-> 0],
      previousDayOccurrenceCash      |-> [i \in 1 .. 26 |-> 0],
      previousDayDuration            |-> [i \in 1 .. 17 |-> 0],
      previousDayConvexity           |-> [i \in 1 .. 17 |-> 0],
      endKeyword                     |-> [i \in 1 .. 1 |-> 0] ]

(* Krx Us Treasury Bond 10 Y Index Constituent Message at zero, then each field in turn at the values it is checked at *)
CheckedKrxUsTreasuryBond10YIndexConstituentMessage ==
    { ZeroKrxUsTreasuryBond10YIndexConstituentMessage }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.sequenceNumber = one] : one \in Sample(11) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.indexCode = one] : one \in Sample(12) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.indexName = one] : one \in Sample(80) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.indexNameInEn = one] : one \in Sample(80) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.issueIsin = one] : one \in Sample(12) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.issueName = one] : one \in Sample(40) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.issuerName = one] : one \in Sample(80) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.issueDate = one] : one \in Sample(8) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.maturityDate = one] : one \in Sample(8) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.remainingExpiration = one] : one \in Sample(22) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.faceYield = one] : one \in Sample(14) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.interestCalculationCycle = one] : one \in Sample(4) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.currencyCode = one] : one \in Sample(3) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.creditGrade = one] : one \in Sample(4) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.sectorClass = one] : one \in Sample(8) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.valuationBaseDate = one] : one \in Sample(8) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.todayCleanPrice = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.todayPrice = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.todayWeight = one] : one \in Sample(13) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.todayYtmMarketValue = one] : one \in Sample(13) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.todayBondAccruedInterest = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.todayOccurrenceCash = one] : one \in Sample(26) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.todayDuration = one] : one \in Sample(17) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.todayConvexity = one] : one \in Sample(17) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.lastValuationBaseDate = one] : one \in Sample(8) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.previousDayCleanPrice = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.previousDayPrice = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.previousDayWeight = one] : one \in Sample(13) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.previousDayYtmMarketValue = one] : one \in Sample(13) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.previousDayBondAccruedInterest = one] : one \in Sample(16) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.previousDayOccurrenceCash = one] : one \in Sample(26) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.previousDayDuration = one] : one \in Sample(17) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.previousDayConvexity = one] : one \in Sample(17) }
        \cup { [ZeroKrxUsTreasuryBond10YIndexConstituentMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Payload, selected by Tr Code                                            *)
(***************************************************************************)

PollingDataMessageCode == <<73, 50, 48, 48, 48>>  \* "I2000"
KrxIndexMessageCode == <<73, 65, 48, 48, 48>>  \* "IA000"
KrxEstimatedIndexMessageCode == <<73, 66, 48, 48, 48>>  \* "IB000"
GlobalIndexMessageCode == <<74, 50, 48, 48, 48>>  \* "J2000"
BondPrimeIndexMessageCode == <<74, 52, 48, 48, 48>>  \* "J4000"
BondKtbIndexMessageCode == <<75, 49, 48, 48, 48>>  \* "K1000"
BondKtbIndexTermStructureMessageCode == <<75, 56, 48, 48, 48>>  \* "K8000"
BondIndexKrxMessageCode == <<73, 71, 48, 48, 48>>  \* "IG000"
ForeignPartnershipIndex1MessageCode == <<90, 53, 48, 48, 48>>  \* "Z5000"
ForeignPartnershipIndex2MessageCode == <<90, 54, 48, 48, 48>>  \* "Z6000"
ForeignPartnershipIndex1HolidayMessageCode == <<90, 52, 48, 48, 48>>  \* "Z4000"
KrxUsTreasuryBond10YIndexMessageCode == <<73, 72, 48, 48, 48>>  \* "IH000"
KrxUsTreasuryBond10YIndexConstituentMessageCode == <<73, 73, 48, 48, 48>>  \* "II000"

Payload ==
    [ tag : {PollingDataMessageCode}, body : PollingDataMessage ]
        \cup [ tag : {KrxIndexMessageCode}, body : KrxIndexMessage ]
        \cup [ tag : {KrxEstimatedIndexMessageCode}, body : KrxEstimatedIndexMessage ]
        \cup [ tag : {GlobalIndexMessageCode}, body : GlobalIndexMessage ]
        \cup [ tag : {BondPrimeIndexMessageCode}, body : BondPrimeIndexMessage ]
        \cup [ tag : {BondKtbIndexMessageCode}, body : BondKtbIndexMessage ]
        \cup [ tag : {BondKtbIndexTermStructureMessageCode}, body : BondKtbIndexTermStructureMessage ]
        \cup [ tag : {BondIndexKrxMessageCode}, body : BondIndexKrxMessage ]
        \cup [ tag : {ForeignPartnershipIndex1MessageCode}, body : ForeignPartnershipIndex1Message ]
        \cup [ tag : {ForeignPartnershipIndex2MessageCode}, body : ForeignPartnershipIndex2Message ]
        \cup [ tag : {ForeignPartnershipIndex1HolidayMessageCode}, body : ForeignPartnershipIndex1HolidayMessage ]
        \cup [ tag : {KrxUsTreasuryBond10YIndexMessageCode}, body : KrxUsTreasuryBond10YIndexMessage ]
        \cup [ tag : {KrxUsTreasuryBond10YIndexConstituentMessageCode}, body : KrxUsTreasuryBond10YIndexConstituentMessage ]

EncodePayload(message) ==
    CASE message.tag = PollingDataMessageCode -> EncodePollingDataMessage(message.body)
      [] message.tag = KrxIndexMessageCode -> EncodeKrxIndexMessage(message.body)
      [] message.tag = KrxEstimatedIndexMessageCode -> EncodeKrxEstimatedIndexMessage(message.body)
      [] message.tag = GlobalIndexMessageCode -> EncodeGlobalIndexMessage(message.body)
      [] message.tag = BondPrimeIndexMessageCode -> EncodeBondPrimeIndexMessage(message.body)
      [] message.tag = BondKtbIndexMessageCode -> EncodeBondKtbIndexMessage(message.body)
      [] message.tag = BondKtbIndexTermStructureMessageCode -> EncodeBondKtbIndexTermStructureMessage(message.body)
      [] message.tag = BondIndexKrxMessageCode -> EncodeBondIndexKrxMessage(message.body)
      [] message.tag = ForeignPartnershipIndex1MessageCode -> EncodeForeignPartnershipIndex1Message(message.body)
      [] message.tag = ForeignPartnershipIndex2MessageCode -> EncodeForeignPartnershipIndex2Message(message.body)
      [] message.tag = ForeignPartnershipIndex1HolidayMessageCode -> EncodeForeignPartnershipIndex1HolidayMessage(message.body)
      [] message.tag = KrxUsTreasuryBond10YIndexMessageCode -> EncodeKrxUsTreasuryBond10YIndexMessage(message.body)
      [] message.tag = KrxUsTreasuryBond10YIndexConstituentMessageCode -> EncodeKrxUsTreasuryBond10YIndexConstituentMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = PollingDataMessageCode -> DecodePollingDataMessage(bytes)
              [] tag = KrxIndexMessageCode -> DecodeKrxIndexMessage(bytes)
              [] tag = KrxEstimatedIndexMessageCode -> DecodeKrxEstimatedIndexMessage(bytes)
              [] tag = GlobalIndexMessageCode -> DecodeGlobalIndexMessage(bytes)
              [] tag = BondPrimeIndexMessageCode -> DecodeBondPrimeIndexMessage(bytes)
              [] tag = BondKtbIndexMessageCode -> DecodeBondKtbIndexMessage(bytes)
              [] tag = BondKtbIndexTermStructureMessageCode -> DecodeBondKtbIndexTermStructureMessage(bytes)
              [] tag = BondIndexKrxMessageCode -> DecodeBondIndexKrxMessage(bytes)
              [] tag = ForeignPartnershipIndex1MessageCode -> DecodeForeignPartnershipIndex1Message(bytes)
              [] tag = ForeignPartnershipIndex2MessageCode -> DecodeForeignPartnershipIndex2Message(bytes)
              [] tag = ForeignPartnershipIndex1HolidayMessageCode -> DecodeForeignPartnershipIndex1HolidayMessage(bytes)
              [] tag = KrxUsTreasuryBond10YIndexMessageCode -> DecodeKrxUsTreasuryBond10YIndexMessage(bytes)
              [] tag = KrxUsTreasuryBond10YIndexConstituentMessageCode -> DecodeKrxUsTreasuryBond10YIndexConstituentMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> PollingDataMessageCode, body |-> ZeroPollingDataMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> PollingDataMessageCode, body |-> one] : one \in CheckedPollingDataMessage }
        \cup { [tag |-> KrxIndexMessageCode, body |-> one] : one \in CheckedKrxIndexMessage }
        \cup { [tag |-> KrxEstimatedIndexMessageCode, body |-> one] : one \in CheckedKrxEstimatedIndexMessage }
        \cup { [tag |-> GlobalIndexMessageCode, body |-> one] : one \in CheckedGlobalIndexMessage }
        \cup { [tag |-> BondPrimeIndexMessageCode, body |-> one] : one \in CheckedBondPrimeIndexMessage }
        \cup { [tag |-> BondKtbIndexMessageCode, body |-> one] : one \in CheckedBondKtbIndexMessage }
        \cup { [tag |-> BondKtbIndexTermStructureMessageCode, body |-> one] : one \in CheckedBondKtbIndexTermStructureMessage }
        \cup { [tag |-> BondIndexKrxMessageCode, body |-> one] : one \in CheckedBondIndexKrxMessage }
        \cup { [tag |-> ForeignPartnershipIndex1MessageCode, body |-> one] : one \in CheckedForeignPartnershipIndex1Message }
        \cup { [tag |-> ForeignPartnershipIndex2MessageCode, body |-> one] : one \in CheckedForeignPartnershipIndex2Message }
        \cup { [tag |-> ForeignPartnershipIndex1HolidayMessageCode, body |-> one] : one \in CheckedForeignPartnershipIndex1HolidayMessage }
        \cup { [tag |-> KrxUsTreasuryBond10YIndexMessageCode, body |-> one] : one \in CheckedKrxUsTreasuryBond10YIndexMessage }
        \cup { [tag |-> KrxUsTreasuryBond10YIndexConstituentMessageCode, body |-> one] : one \in CheckedKrxUsTreasuryBond10YIndexConstituentMessage }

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
      [ZeroPacket EXCEPT !.payload = [tag |-> KrxIndexMessageCode, body |-> ZeroKrxIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KrxEstimatedIndexMessageCode, body |-> ZeroKrxEstimatedIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> GlobalIndexMessageCode, body |-> ZeroGlobalIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BondPrimeIndexMessageCode, body |-> ZeroBondPrimeIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BondKtbIndexMessageCode, body |-> ZeroBondKtbIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BondKtbIndexTermStructureMessageCode, body |-> ZeroBondKtbIndexTermStructureMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BondIndexKrxMessageCode, body |-> ZeroBondIndexKrxMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignPartnershipIndex1MessageCode, body |-> ZeroForeignPartnershipIndex1Message]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignPartnershipIndex2MessageCode, body |-> ZeroForeignPartnershipIndex2Message]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignPartnershipIndex1HolidayMessageCode, body |-> ZeroForeignPartnershipIndex1HolidayMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KrxUsTreasuryBond10YIndexMessageCode, body |-> ZeroKrxUsTreasuryBond10YIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KrxUsTreasuryBond10YIndexConstituentMessageCode, body |-> ZeroKrxUsTreasuryBond10YIndexConstituentMessage]] }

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

(* Every Krx Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKrxIndexMessage ==
    \A message \in CheckedKrxIndexMessage :
        LET read == DecodeKrxIndexMessage(EncodeKrxIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Krx Estimated Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKrxEstimatedIndexMessage ==
    \A message \in CheckedKrxEstimatedIndexMessage :
        LET read == DecodeKrxEstimatedIndexMessage(EncodeKrxEstimatedIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Global Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGlobalIndexMessage ==
    \A message \in CheckedGlobalIndexMessage :
        LET read == DecodeGlobalIndexMessage(EncodeGlobalIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Prime Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondPrimeIndexMessage ==
    \A message \in CheckedBondPrimeIndexMessage :
        LET read == DecodeBondPrimeIndexMessage(EncodeBondPrimeIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Ktb Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondKtbIndexMessage ==
    \A message \in CheckedBondKtbIndexMessage :
        LET read == DecodeBondKtbIndexMessage(EncodeBondKtbIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Ktb Index Term Structure Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondKtbIndexTermStructureMessage ==
    \A message \in CheckedBondKtbIndexTermStructureMessage :
        LET read == DecodeBondKtbIndexTermStructureMessage(EncodeBondKtbIndexTermStructureMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Index Krx Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIndexKrxMessage ==
    \A message \in CheckedBondIndexKrxMessage :
        LET read == DecodeBondIndexKrxMessage(EncodeBondIndexKrxMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreign Partnership Index 1 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignPartnershipIndex1Message ==
    \A message \in CheckedForeignPartnershipIndex1Message :
        LET read == DecodeForeignPartnershipIndex1Message(EncodeForeignPartnershipIndex1Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreign Partnership Index 2 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignPartnershipIndex2Message ==
    \A message \in CheckedForeignPartnershipIndex2Message :
        LET read == DecodeForeignPartnershipIndex2Message(EncodeForeignPartnershipIndex2Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreign Partnership Index 1 Holiday Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignPartnershipIndex1HolidayMessage ==
    \A message \in CheckedForeignPartnershipIndex1HolidayMessage :
        LET read == DecodeForeignPartnershipIndex1HolidayMessage(EncodeForeignPartnershipIndex1HolidayMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Krx Us Treasury Bond 10 Y Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKrxUsTreasuryBond10YIndexMessage ==
    \A message \in CheckedKrxUsTreasuryBond10YIndexMessage :
        LET read == DecodeKrxUsTreasuryBond10YIndexMessage(EncodeKrxUsTreasuryBond10YIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Krx Us Treasury Bond 10 Y Index Constituent Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKrxUsTreasuryBond10YIndexConstituentMessage ==
    \A message \in CheckedKrxUsTreasuryBond10YIndexConstituentMessage :
        LET read == DecodeKrxUsTreasuryBond10YIndexConstituentMessage(EncodeKrxUsTreasuryBond10YIndexConstituentMessage(message))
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
    << [ value |-> [ currentTime |-> Placed(1, 4),
                     endKeyword  |-> Placed(5, 1) ],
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

(* Krx Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKrxIndexMessage ==
    << [ value |-> [ indexId                              |-> Placed(1, 6),
                     isinCode                             |-> Placed(7, 12),
                     calculationTime                      |-> Placed(19, 6),
                     index                                |-> Placed(25, 9),
                     indexChangeSignAgainstThePreviousDay |-> Placed(34, 1),
                     indexChangeAgainstThePreviousDay     |-> Placed(35, 9),
                     accumulatedTradingVolume             |-> Placed(44, 12),
                     accumulatedTradingValue              |-> Placed(56, 12),
                     filler4                              |-> Placed(68, 4),
                     endKeyword                           |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Krx Index Message writes every byte where the model places it, and reads it from there *)
LayoutKrxIndexMessage ==
    \A at \in DOMAIN LaidKrxIndexMessage :
        LET laid == LaidKrxIndexMessage[at]
            read == DecodeKrxIndexMessage(laid.sent)
        IN  /\ EncodeKrxIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Krx Estimated Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKrxEstimatedIndexMessage ==
    << [ value |-> [ indexId                              |-> Placed(1, 6),
                     isinCode                             |-> Placed(7, 12),
                     calculationTime                      |-> Placed(19, 6),
                     index                                |-> Placed(25, 9),
                     indexChangeSignAgainstThePreviousDay |-> Placed(34, 1),
                     indexChangeAgainstThePreviousDay     |-> Placed(35, 9),
                     accumulatedTradingVolume             |-> Placed(44, 12),
                     accumulatedTradingValue              |-> Placed(56, 12),
                     filler4                              |-> Placed(68, 4),
                     endKeyword                           |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Krx Estimated Index Message writes every byte where the model places it, and reads it from there *)
LayoutKrxEstimatedIndexMessage ==
    \A at \in DOMAIN LaidKrxEstimatedIndexMessage :
        LET laid == LaidKrxEstimatedIndexMessage[at]
            read == DecodeKrxEstimatedIndexMessage(laid.sent)
        IN  /\ EncodeKrxEstimatedIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Global Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGlobalIndexMessage ==
    << [ value |-> [ indexId                              |-> Placed(1, 6),
                     isinCode                             |-> Placed(7, 12),
                     businessDate                         |-> Placed(19, 8),
                     calculationTime                      |-> Placed(27, 6),
                     index                                |-> Placed(33, 9),
                     indexChangeSignAgainstThePreviousDay |-> Placed(42, 1),
                     indexChangeAgainstThePreviousDay     |-> Placed(43, 9),
                     currencyCode                         |-> Placed(52, 3),
                     filler4                              |-> Placed(55, 4),
                     endKeyword                           |-> Placed(59, 1) ],
         sent  |-> Placed(1, 59) ] >>

(* Global Index Message writes every byte where the model places it, and reads it from there *)
LayoutGlobalIndexMessage ==
    \A at \in DOMAIN LaidGlobalIndexMessage :
        LET laid == LaidGlobalIndexMessage[at]
            read == DecodeGlobalIndexMessage(laid.sent)
        IN  /\ EncodeGlobalIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Prime Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondPrimeIndexMessage ==
    << [ value |-> [ calculatingDate                                |-> Placed(1, 8),
                     calculatingTime                                |-> Placed(9, 8),
                     groupCode                                      |-> Placed(17, 5),
                     maturityCode                                   |-> Placed(22, 3),
                     cleanPriceIndexKrx                             |-> Placed(25, 16),
                     totalEarningsIndex                             |-> Placed(41, 16),
                     cleanPriceIndexWeight                          |-> Placed(57, 16),
                     totalEarningsIndexWeight                       |-> Placed(73, 16),
                     weightOfCleanIndexValueForIntegrityIndexWeight |-> Placed(89, 16),
                     weightOfSumIndexValueForIntegrityIndexWeight   |-> Placed(105, 16),
                     averageDuration                                |-> Placed(121, 16),
                     averageConvexity                               |-> Placed(137, 16),
                     averageYld                                     |-> Placed(153, 16),
                     transmissionTime                               |-> Placed(169, 8),
                     endKeyword                                     |-> Placed(177, 1) ],
         sent  |-> Placed(1, 177) ] >>

(* Bond Prime Index Message writes every byte where the model places it, and reads it from there *)
LayoutBondPrimeIndexMessage ==
    \A at \in DOMAIN LaidBondPrimeIndexMessage :
        LET laid == LaidBondPrimeIndexMessage[at]
            read == DecodeBondPrimeIndexMessage(laid.sent)
        IN  /\ EncodeBondPrimeIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Ktb Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondKtbIndexMessage ==
    << [ value |-> [ bondIndexId              |-> Placed(1, 6),
                     baseDate                 |-> Placed(7, 8),
                     baseTime                 |-> Placed(15, 6),
                     totalProfitIndex         |-> Placed(21, 11),
                     cleanPriceIndexKtb       |-> Placed(32, 11),
                     marketPriceIndexKtb      |-> Placed(43, 11),
                     callReinvestmentIndexKtb |-> Placed(54, 11),
                     zeroReinvestmentIndexKtb |-> Placed(65, 11),
                     futuresBasisPrice        |-> Placed(76, 10),
                     duration                 |-> Placed(86, 7),
                     convexity                |-> Placed(93, 7),
                     averageYtm               |-> Placed(100, 7),
                     averageForwardYtm        |-> Placed(107, 7),
                     endKeyword               |-> Placed(114, 1) ],
         sent  |-> Placed(1, 114) ] >>

(* Bond Ktb Index Message writes every byte where the model places it, and reads it from there *)
LayoutBondKtbIndexMessage ==
    \A at \in DOMAIN LaidBondKtbIndexMessage :
        LET laid == LaidBondKtbIndexMessage[at]
            read == DecodeBondKtbIndexMessage(laid.sent)
        IN  /\ EncodeBondKtbIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Ktb Index Term Structure Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondKtbIndexTermStructureMessage ==
    << [ value |-> [ bondIndexId      |-> Placed(1, 6),
                     baseDate         |-> Placed(7, 8),
                     baseTime         |-> Placed(15, 6),
                     isinCode         |-> Placed(21, 12),
                     basisPrice       |-> Placed(33, 10),
                     cleanPrice       |-> Placed(43, 10),
                     averageYtm       |-> Placed(53, 7),
                     indexConstituent |-> Placed(60, 1),
                     endKeyword       |-> Placed(61, 1) ],
         sent  |-> Placed(1, 61) ] >>

(* Bond Ktb Index Term Structure Message writes every byte where the model places it, and reads it from there *)
LayoutBondKtbIndexTermStructureMessage ==
    \A at \in DOMAIN LaidBondKtbIndexTermStructureMessage :
        LET laid == LaidBondKtbIndexTermStructureMessage[at]
            read == DecodeBondKtbIndexTermStructureMessage(laid.sent)
        IN  /\ EncodeBondKtbIndexTermStructureMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Index Krx Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIndexKrxMessage ==
    LET first ==
            [ messageSequenceNumber                                     |-> Placed(1, 8),
              calculatingDate                                           |-> Placed(9, 8),
              indexId                                                   |-> Placed(17, 6),
              cleanPriceIndexKrx                                        |-> Placed(23, 16),
              totalEarningsIndex                                        |-> Placed(39, 16),
              marketPriceIndexKrx                                       |-> Placed(55, 16),
              zeroReinvestmentIndexKrx                                  |-> Placed(71, 16),
              callReinvestmentIndexKrx                                  |-> Placed(87, 16),
              cleanPriceIndexWeight                                     |-> Placed(103, 16),
              totalEarningsIndexWeight                                  |-> Placed(119, 16),
              marketPriceIndexWeight                                    |-> Placed(135, 16),
              zeroReInvestmentIndexWeight                               |-> Placed(151, 16),
              callReInvestmentIndexWeight                               |-> Placed(167, 16),
              weightOfCleanIndexValueForIntegrityIndexWeight            |-> Placed(183, 16),
              weightOfSumIndexValueForIntegrityIndexWeight              |-> Placed(199, 16),
              weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight |-> Placed(215, 16),
              weightOfCallReInvestmentIndexValueForIntegrityIndexWeight |-> Placed(231, 16),
              averageDuration                                           |-> Placed(247, 16),
              averageConvexity                                          |-> Placed(263, 16),
              averageYld                                                |-> Placed(279, 16),
              averageCouponPrice                                        |-> Placed(295, 16),
              averageRemainingMaturityPrice                             |-> Placed(311, 16),
              averageCurrentYield                                       |-> Placed(327, 16),
              averageSpreadSign                                         |-> Placed(343, 1),
              averageSpread                                             |-> Placed(344, 16),
              indexNumberOfSecurities                                   |-> Placed(360, 8),
              issuedAmount                                              |-> Placed(368, 20),
              issuedAmountWeight                                        |-> Placed(388, 16),
              indexMarketCapitalization                                 |-> Placed(404, 20),
              marketCapitalizationWeight                                |-> Placed(424, 16),
              accumulatedCash                                           |-> Placed(440, 26),
              cashInflow                                                |-> Placed(466, 26),
              reinvestCallCash                                          |-> Placed(492, 26),
              endKeyword                                                |-> Placed(518, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 518) ],
       [ value |-> [first EXCEPT !.messageSequenceNumber = Paged(1, 8), !.calculatingDate = Paged(9, 8), !.indexId = Paged(17, 6), !.cleanPriceIndexKrx = Paged(23, 16), !.totalEarningsIndex = Paged(39, 16), !.marketPriceIndexKrx = Paged(55, 16), !.zeroReinvestmentIndexKrx = Paged(71, 16), !.callReinvestmentIndexKrx = Paged(87, 16), !.cleanPriceIndexWeight = Paged(103, 16), !.totalEarningsIndexWeight = Paged(119, 16), !.marketPriceIndexWeight = Paged(135, 16), !.zeroReInvestmentIndexWeight = Paged(151, 16), !.callReInvestmentIndexWeight = Paged(167, 16), !.weightOfCleanIndexValueForIntegrityIndexWeight = Paged(183, 16), !.weightOfSumIndexValueForIntegrityIndexWeight = Paged(199, 16), !.weightOfZeroReInvestmentIndexValueForIntegrityIndexWeight = Paged(215, 16), !.weightOfCallReInvestmentIndexValueForIntegrityIndexWeight = Paged(231, 16), !.averageDuration = Paged(247, 16), !.averageConvexity = Paged(263, 16), !.averageYld = Paged(279, 16), !.averageCouponPrice = Paged(295, 16), !.averageRemainingMaturityPrice = Paged(311, 16), !.averageCurrentYield = Paged(327, 16), !.averageSpreadSign = Paged(343, 1), !.averageSpread = Paged(344, 16), !.indexNumberOfSecurities = Paged(360, 8), !.issuedAmount = Paged(368, 20), !.issuedAmountWeight = Paged(388, 16), !.indexMarketCapitalization = Paged(404, 20), !.marketCapitalizationWeight = Paged(424, 16), !.accumulatedCash = Paged(440, 26), !.cashInflow = Paged(466, 26), !.reinvestCallCash = Paged(492, 26), !.endKeyword = Paged(518, 1)],
         sent  |-> Paged(1, 518) ] >>

(* Bond Index Krx Message writes every byte where the model places it, and reads it from there *)
LayoutBondIndexKrxMessage ==
    \A at \in DOMAIN LaidBondIndexKrxMessage :
        LET laid == LaidBondIndexKrxMessage[at]
            read == DecodeBondIndexKrxMessage(laid.sent)
        IN  /\ EncodeBondIndexKrxMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreign Partnership Index 1 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignPartnershipIndex1Message ==
    << [ value |-> [ indexId              |-> Placed(1, 6),
                     isinCode             |-> Placed(7, 12),
                     calculationTime      |-> Placed(19, 6),
                     index                |-> Placed(25, 9),
                     closingPriceTypeCode |-> Placed(34, 1),
                     filler4              |-> Placed(35, 4),
                     endKeyword           |-> Placed(39, 1) ],
         sent  |-> Placed(1, 39) ] >>

(* Foreign Partnership Index 1 Message writes every byte where the model places it, and reads it from there *)
LayoutForeignPartnershipIndex1Message ==
    \A at \in DOMAIN LaidForeignPartnershipIndex1Message :
        LET laid == LaidForeignPartnershipIndex1Message[at]
            read == DecodeForeignPartnershipIndex1Message(laid.sent)
        IN  /\ EncodeForeignPartnershipIndex1Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreign Partnership Index 2 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignPartnershipIndex2Message ==
    << [ value |-> [ indexId                              |-> Placed(1, 6),
                     isinCode                             |-> Placed(7, 12),
                     calculationTime                      |-> Placed(19, 6),
                     index                                |-> Placed(25, 9),
                     indexChangeSignAgainstThePreviousDay |-> Placed(34, 1),
                     indexChangeAgainstThePreviousDay     |-> Placed(35, 9),
                     accumulatedTradingVolume             |-> Placed(44, 12),
                     accumulatedTradingValue              |-> Placed(56, 12),
                     closingPriceTypeCode                 |-> Placed(68, 1),
                     filler4                              |-> Placed(69, 4),
                     endKeyword                           |-> Placed(73, 1) ],
         sent  |-> Placed(1, 73) ] >>

(* Foreign Partnership Index 2 Message writes every byte where the model places it, and reads it from there *)
LayoutForeignPartnershipIndex2Message ==
    \A at \in DOMAIN LaidForeignPartnershipIndex2Message :
        LET laid == LaidForeignPartnershipIndex2Message[at]
            read == DecodeForeignPartnershipIndex2Message(laid.sent)
        IN  /\ EncodeForeignPartnershipIndex2Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreign Partnership Index 1 Holiday Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignPartnershipIndex1HolidayMessage ==
    << [ value |-> [ batchDate            |-> Placed(1, 8),
                     businessDate         |-> Placed(9, 8),
                     indexId              |-> Placed(17, 6),
                     isinCode             |-> Placed(23, 12),
                     index                |-> Placed(35, 9),
                     closingPriceTypeCode |-> Placed(44, 1),
                     filler4              |-> Placed(45, 4),
                     endKeyword           |-> Placed(49, 1) ],
         sent  |-> Placed(1, 49) ] >>

(* Foreign Partnership Index 1 Holiday Message writes every byte where the model places it, and reads it from there *)
LayoutForeignPartnershipIndex1HolidayMessage ==
    \A at \in DOMAIN LaidForeignPartnershipIndex1HolidayMessage :
        LET laid == LaidForeignPartnershipIndex1HolidayMessage[at]
            read == DecodeForeignPartnershipIndex1HolidayMessage(laid.sent)
        IN  /\ EncodeForeignPartnershipIndex1HolidayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Krx Us Treasury Bond 10 Y Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKrxUsTreasuryBond10YIndexMessage ==
    << [ value |-> [ messageSequenceNumberTreasury |-> Placed(1, 8),
                     calculatingDate               |-> Placed(9, 8),
                     indexId                       |-> Placed(17, 6),
                     totalEarningsIndex            |-> Placed(23, 16),
                     cleanPriceIndex               |-> Placed(39, 16),
                     marketPriceIndex              |-> Placed(55, 16),
                     averageDuration               |-> Placed(71, 16),
                     averageConvexity              |-> Placed(87, 16),
                     averageYld                    |-> Placed(103, 16),
                     averageCouponPrice            |-> Placed(119, 16),
                     averageRemainingMaturityPrice |-> Placed(135, 16),
                     endKeyword                    |-> Placed(151, 1) ],
         sent  |-> Placed(1, 151) ] >>

(* Krx Us Treasury Bond 10 Y Index Message writes every byte where the model places it, and reads it from there *)
LayoutKrxUsTreasuryBond10YIndexMessage ==
    \A at \in DOMAIN LaidKrxUsTreasuryBond10YIndexMessage :
        LET laid == LaidKrxUsTreasuryBond10YIndexMessage[at]
            read == DecodeKrxUsTreasuryBond10YIndexMessage(laid.sent)
        IN  /\ EncodeKrxUsTreasuryBond10YIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Krx Us Treasury Bond 10 Y Index Constituent Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKrxUsTreasuryBond10YIndexConstituentMessage ==
    LET first ==
            [ sequenceNumber                 |-> Placed(1, 11),
              date                           |-> Placed(12, 8),
              indexCode                      |-> Placed(20, 12),
              indexId                        |-> Placed(32, 6),
              indexName                      |-> Placed(38, 80),
              indexNameInEn                  |-> Placed(118, 80),
              issueIsin                      |-> Placed(198, 12),
              issueName                      |-> Placed(210, 40),
              issuerName                     |-> Placed(250, 80),
              issueDate                      |-> Placed(330, 8),
              maturityDate                   |-> Placed(338, 8),
              remainingExpiration            |-> Placed(346, 22),
              faceYield                      |-> Placed(368, 14),
              interestCalculationCycle       |-> Placed(382, 4),
              currencyCode                   |-> Placed(386, 3),
              creditGrade                    |-> Placed(389, 4),
              sectorClass                    |-> Placed(393, 8),
              valuationBaseDate              |-> Placed(401, 8),
              todayCleanPrice                |-> Placed(409, 16),
              todayPrice                     |-> Placed(425, 16),
              todayWeight                    |-> Placed(441, 13),
              todayYtmMarketValue            |-> Placed(454, 13),
              todayBondAccruedInterest       |-> Placed(467, 16),
              todayOccurrenceCash            |-> Placed(483, 26),
              todayDuration                  |-> Placed(509, 17),
              todayConvexity                 |-> Placed(526, 17),
              lastValuationBaseDate          |-> Placed(543, 8),
              previousDayCleanPrice          |-> Placed(551, 16),
              previousDayPrice               |-> Placed(567, 16),
              previousDayWeight              |-> Placed(583, 13),
              previousDayYtmMarketValue      |-> Placed(596, 13),
              previousDayBondAccruedInterest |-> Placed(609, 16),
              previousDayOccurrenceCash      |-> Placed(625, 26),
              previousDayDuration            |-> Placed(651, 17),
              previousDayConvexity           |-> Placed(668, 17),
              endKeyword                     |-> Placed(685, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 685) ],
       [ value |-> [first EXCEPT !.sequenceNumber = Paged(1, 11), !.date = Paged(12, 8), !.indexCode = Paged(20, 12), !.indexId = Paged(32, 6), !.indexName = Paged(38, 80), !.indexNameInEn = Paged(118, 80), !.issueIsin = Paged(198, 12), !.issueName = Paged(210, 40), !.issuerName = Paged(250, 80), !.issueDate = Paged(330, 8), !.maturityDate = Paged(338, 8), !.remainingExpiration = Paged(346, 22), !.faceYield = Paged(368, 14), !.interestCalculationCycle = Paged(382, 4), !.currencyCode = Paged(386, 3), !.creditGrade = Paged(389, 4), !.sectorClass = Paged(393, 8), !.valuationBaseDate = Paged(401, 8), !.todayCleanPrice = Paged(409, 16), !.todayPrice = Paged(425, 16), !.todayWeight = Paged(441, 13), !.todayYtmMarketValue = Paged(454, 13), !.todayBondAccruedInterest = Paged(467, 16), !.todayOccurrenceCash = Paged(483, 26), !.todayDuration = Paged(509, 17), !.todayConvexity = Paged(526, 17), !.lastValuationBaseDate = Paged(543, 8), !.previousDayCleanPrice = Paged(551, 16), !.previousDayPrice = Paged(567, 16), !.previousDayWeight = Paged(583, 13), !.previousDayYtmMarketValue = Paged(596, 13), !.previousDayBondAccruedInterest = Paged(609, 16), !.previousDayOccurrenceCash = Paged(625, 26), !.previousDayDuration = Paged(651, 17), !.previousDayConvexity = Paged(668, 17), !.endKeyword = Paged(685, 1)],
         sent  |-> Paged(1, 685) ] >>

(* Krx Us Treasury Bond 10 Y Index Constituent Message writes every byte where the model places it, and reads it from there *)
LayoutKrxUsTreasuryBond10YIndexConstituentMessage ==
    \A at \in DOMAIN LaidKrxUsTreasuryBond10YIndexConstituentMessage :
        LET laid == LaidKrxUsTreasuryBond10YIndexConstituentMessage[at]
            read == DecodeKrxUsTreasuryBond10YIndexConstituentMessage(laid.sent)
        IN  /\ EncodeKrxUsTreasuryBond10YIndexConstituentMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ payload |-> [tag |-> PollingDataMessageCode, body |-> LaidPollingDataMessage[1].value] ],
         sent  |-> <<73, 50, 48, 48, 48>> \o LaidPollingDataMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KrxIndexMessageCode, body |-> LaidKrxIndexMessage[1].value] ],
         sent  |-> <<73, 65, 48, 48, 48>> \o LaidKrxIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KrxEstimatedIndexMessageCode, body |-> LaidKrxEstimatedIndexMessage[1].value] ],
         sent  |-> <<73, 66, 48, 48, 48>> \o LaidKrxEstimatedIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> GlobalIndexMessageCode, body |-> LaidGlobalIndexMessage[1].value] ],
         sent  |-> <<74, 50, 48, 48, 48>> \o LaidGlobalIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BondPrimeIndexMessageCode, body |-> LaidBondPrimeIndexMessage[1].value] ],
         sent  |-> <<74, 52, 48, 48, 48>> \o LaidBondPrimeIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BondKtbIndexMessageCode, body |-> LaidBondKtbIndexMessage[1].value] ],
         sent  |-> <<75, 49, 48, 48, 48>> \o LaidBondKtbIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BondKtbIndexTermStructureMessageCode, body |-> LaidBondKtbIndexTermStructureMessage[1].value] ],
         sent  |-> <<75, 56, 48, 48, 48>> \o LaidBondKtbIndexTermStructureMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BondIndexKrxMessageCode, body |-> LaidBondIndexKrxMessage[1].value] ],
         sent  |-> <<73, 71, 48, 48, 48>> \o LaidBondIndexKrxMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignPartnershipIndex1MessageCode, body |-> LaidForeignPartnershipIndex1Message[1].value] ],
         sent  |-> <<90, 53, 48, 48, 48>> \o LaidForeignPartnershipIndex1Message[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignPartnershipIndex2MessageCode, body |-> LaidForeignPartnershipIndex2Message[1].value] ],
         sent  |-> <<90, 54, 48, 48, 48>> \o LaidForeignPartnershipIndex2Message[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignPartnershipIndex1HolidayMessageCode, body |-> LaidForeignPartnershipIndex1HolidayMessage[1].value] ],
         sent  |-> <<90, 52, 48, 48, 48>> \o LaidForeignPartnershipIndex1HolidayMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KrxUsTreasuryBond10YIndexMessageCode, body |-> LaidKrxUsTreasuryBond10YIndexMessage[1].value] ],
         sent  |-> <<73, 72, 48, 48, 48>> \o LaidKrxUsTreasuryBond10YIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KrxUsTreasuryBond10YIndexConstituentMessageCode, body |-> LaidKrxUsTreasuryBond10YIndexConstituentMessage[1].value] ],
         sent  |-> <<73, 73, 48, 48, 48>> \o LaidKrxUsTreasuryBond10YIndexConstituentMessage[1].sent ] >>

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

----------------- MODULE Koscom_MdcsRealtime_Koscom_v1_21 ------------------
(***************************************************************************)
(* Koscom Co., Ltd. MDCS Realtime Koscom v1.21                             *)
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
(* Note: Implied Volatility Entry is written as 50 slots, however many of  *)
(* them the count beside it says are in use.                               *)
(*                                                                         *)
(* Note: Bid Quote Level is written as 5 slots, however many of them the   *)
(* count beside it says are in use.                                        *)
(*                                                                         *)
(* Note: Ask Quote Level is written as 5 slots, however many of them the   *)
(* count beside it says are in use.                                        *)
(*                                                                         *)
(* Note: Settlement Date Entry is written as 8 slots, however many of them *)
(* the count beside it says are in use.                                    *)
(*                                                                         *)
(* Note: Forward Rate is written as 4 slots, however many of them the      *)
(* count beside it says are in use.                                        *)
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
(* K Otc Issue Closing Message: 35 bytes                                   *)
(***************************************************************************)

KOtcIssueClosingMessage ==
    [ isin              : Sample(12),
      dataSeqNumber     : Sample(8),
      closingPrice      : Sample(9),
      quotationCategory : Sample(1),
      filler4           : Sample(4),
      endKeyword        : Sample(1) ]

EncodeKOtcIssueClosingMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.closingPrice
        \o message.quotationCategory
        \o message.filler4
        \o message.endKeyword

DecodeKOtcIssueClosingMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET closingPrice == ReadBytes(dataSeqNumber.rest, 9) IN IF ~closingPrice.ok THEN Fail ELSE
    LET quotationCategory == ReadBytes(closingPrice.rest, 1) IN IF ~quotationCategory.ok THEN Fail ELSE
    LET filler4 == ReadBytes(quotationCategory.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin              |-> isin.value,
         dataSeqNumber     |-> dataSeqNumber.value,
         closingPrice      |-> closingPrice.value,
         quotationCategory |-> quotationCategory.value,
         filler4           |-> filler4.value,
         endKeyword        |-> endKeyword.value ], endKeyword.rest)

ZeroKOtcIssueClosingMessage ==
    [ isin              |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber     |-> [i \in 1 .. 8 |-> 0],
      closingPrice      |-> [i \in 1 .. 9 |-> 0],
      quotationCategory |-> [i \in 1 .. 1 |-> 0],
      filler4           |-> [i \in 1 .. 4 |-> 0],
      endKeyword        |-> [i \in 1 .. 1 |-> 0] ]

(* K Otc Issue Closing Message at zero, then each field in turn at the values it is checked at *)
CheckedKOtcIssueClosingMessage ==
    { ZeroKOtcIssueClosingMessage }
        \cup { [ZeroKOtcIssueClosingMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroKOtcIssueClosingMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueClosingMessage EXCEPT !.closingPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueClosingMessage EXCEPT !.quotationCategory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueClosingMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroKOtcIssueClosingMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* K Otc Market Operation Message: 25 bytes                                *)
(***************************************************************************)

KOtcMarketOperationMessage ==
    [ isin          : Sample(12),
      dataSeqNumber : Sample(8),
      type          : Sample(1),
      reason        : Sample(2),
      filler1       : Sample(1),
      endKeyword    : Sample(1) ]

EncodeKOtcMarketOperationMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.type
        \o message.reason
        \o message.filler1
        \o message.endKeyword

DecodeKOtcMarketOperationMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET type == ReadBytes(dataSeqNumber.rest, 1) IN IF ~type.ok THEN Fail ELSE
    LET reason == ReadBytes(type.rest, 2) IN IF ~reason.ok THEN Fail ELSE
    LET filler1 == ReadBytes(reason.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler1.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin          |-> isin.value,
         dataSeqNumber |-> dataSeqNumber.value,
         type          |-> type.value,
         reason        |-> reason.value,
         filler1       |-> filler1.value,
         endKeyword    |-> endKeyword.value ], endKeyword.rest)

ZeroKOtcMarketOperationMessage ==
    [ isin          |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber |-> [i \in 1 .. 8 |-> 0],
      type          |-> [i \in 1 .. 1 |-> 0],
      reason        |-> [i \in 1 .. 2 |-> 0],
      filler1       |-> [i \in 1 .. 1 |-> 0],
      endKeyword    |-> [i \in 1 .. 1 |-> 0] ]

(* K Otc Market Operation Message at zero, then each field in turn at the values it is checked at *)
CheckedKOtcMarketOperationMessage ==
    { ZeroKOtcMarketOperationMessage }
        \cup { [ZeroKOtcMarketOperationMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroKOtcMarketOperationMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroKOtcMarketOperationMessage EXCEPT !.type = one] : one \in Sample(1) }
        \cup { [ZeroKOtcMarketOperationMessage EXCEPT !.reason = one] : one \in Sample(2) }
        \cup { [ZeroKOtcMarketOperationMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroKOtcMarketOperationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* K Otc Market Action Message: 95 bytes                                   *)
(***************************************************************************)

KOtcMarketActionMessage ==
    [ isinNullable                : Sample(12),
      dataType                    : Sample(2),
      changeDate                  : Sample(8),
      changeTime                  : Sample(8),
      basisPriceBeforeAction      : Sample(9),
      upperLimitPriceBeforeAction : Sample(9),
      lowerLimitPriceBeforeAction : Sample(9),
      basisPriceAfterAction       : Sample(9),
      upperLimitPriceAfterAction  : Sample(9),
      lowerLimitPriceAfterAction  : Sample(9),
      filler10                    : Sample(10),
      endKeyword                  : Sample(1) ]

EncodeKOtcMarketActionMessage(message) ==
    message.isinNullable
        \o message.dataType
        \o message.changeDate
        \o message.changeTime
        \o message.basisPriceBeforeAction
        \o message.upperLimitPriceBeforeAction
        \o message.lowerLimitPriceBeforeAction
        \o message.basisPriceAfterAction
        \o message.upperLimitPriceAfterAction
        \o message.lowerLimitPriceAfterAction
        \o message.filler10
        \o message.endKeyword

DecodeKOtcMarketActionMessage(bytes) ==
    LET isinNullable == ReadBytes(bytes, 12) IN IF ~isinNullable.ok THEN Fail ELSE
    LET dataType == ReadBytes(isinNullable.rest, 2) IN IF ~dataType.ok THEN Fail ELSE
    LET changeDate == ReadBytes(dataType.rest, 8) IN IF ~changeDate.ok THEN Fail ELSE
    LET changeTime == ReadBytes(changeDate.rest, 8) IN IF ~changeTime.ok THEN Fail ELSE
    LET basisPriceBeforeAction == ReadBytes(changeTime.rest, 9) IN IF ~basisPriceBeforeAction.ok THEN Fail ELSE
    LET upperLimitPriceBeforeAction == ReadBytes(basisPriceBeforeAction.rest, 9) IN IF ~upperLimitPriceBeforeAction.ok THEN Fail ELSE
    LET lowerLimitPriceBeforeAction == ReadBytes(upperLimitPriceBeforeAction.rest, 9) IN IF ~lowerLimitPriceBeforeAction.ok THEN Fail ELSE
    LET basisPriceAfterAction == ReadBytes(lowerLimitPriceBeforeAction.rest, 9) IN IF ~basisPriceAfterAction.ok THEN Fail ELSE
    LET upperLimitPriceAfterAction == ReadBytes(basisPriceAfterAction.rest, 9) IN IF ~upperLimitPriceAfterAction.ok THEN Fail ELSE
    LET lowerLimitPriceAfterAction == ReadBytes(upperLimitPriceAfterAction.rest, 9) IN IF ~lowerLimitPriceAfterAction.ok THEN Fail ELSE
    LET filler10 == ReadBytes(lowerLimitPriceAfterAction.rest, 10) IN IF ~filler10.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler10.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isinNullable                |-> isinNullable.value,
         dataType                    |-> dataType.value,
         changeDate                  |-> changeDate.value,
         changeTime                  |-> changeTime.value,
         basisPriceBeforeAction      |-> basisPriceBeforeAction.value,
         upperLimitPriceBeforeAction |-> upperLimitPriceBeforeAction.value,
         lowerLimitPriceBeforeAction |-> lowerLimitPriceBeforeAction.value,
         basisPriceAfterAction       |-> basisPriceAfterAction.value,
         upperLimitPriceAfterAction  |-> upperLimitPriceAfterAction.value,
         lowerLimitPriceAfterAction  |-> lowerLimitPriceAfterAction.value,
         filler10                    |-> filler10.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroKOtcMarketActionMessage ==
    [ isinNullable                |-> [i \in 1 .. 12 |-> 0],
      dataType                    |-> [i \in 1 .. 2 |-> 0],
      changeDate                  |-> [i \in 1 .. 8 |-> 0],
      changeTime                  |-> [i \in 1 .. 8 |-> 0],
      basisPriceBeforeAction      |-> [i \in 1 .. 9 |-> 0],
      upperLimitPriceBeforeAction |-> [i \in 1 .. 9 |-> 0],
      lowerLimitPriceBeforeAction |-> [i \in 1 .. 9 |-> 0],
      basisPriceAfterAction       |-> [i \in 1 .. 9 |-> 0],
      upperLimitPriceAfterAction  |-> [i \in 1 .. 9 |-> 0],
      lowerLimitPriceAfterAction  |-> [i \in 1 .. 9 |-> 0],
      filler10                    |-> [i \in 1 .. 10 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* K Otc Market Action Message at zero, then each field in turn at the values it is checked at *)
CheckedKOtcMarketActionMessage ==
    { ZeroKOtcMarketActionMessage }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.isinNullable = one] : one \in Sample(12) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.dataType = one] : one \in Sample(2) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.changeDate = one] : one \in Sample(8) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.changeTime = one] : one \in Sample(8) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.basisPriceBeforeAction = one] : one \in Sample(9) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.upperLimitPriceBeforeAction = one] : one \in Sample(9) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.lowerLimitPriceBeforeAction = one] : one \in Sample(9) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.basisPriceAfterAction = one] : one \in Sample(9) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.upperLimitPriceAfterAction = one] : one \in Sample(9) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.lowerLimitPriceAfterAction = one] : one \in Sample(9) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.filler10 = one] : one \in Sample(10) }
        \cup { [ZeroKOtcMarketActionMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* K Otc Quote Message: 195 bytes                                          *)
(***************************************************************************)

KOtcQuoteMessage ==
    [ isin                                         : Sample(12),
      dataSeqNumber                                : Sample(8),
      processType                                  : Sample(1),
      quoteNumber                                  : Sample(6),
      originalQuoteNumber                          : Sample(6),
      originalQuotePrice                           : Sample(9),
      bidaskType                                   : Sample(1),
      price                                        : Sample(9),
      quantity                                     : Sample(10),
      subscriptionTime                             : Sample(6),
      totalRemainingQuantityOfAsk                  : Sample(10),
      totalRemainingQuantityOfBid                  : Sample(10),
      askBestOrder                                 : Sample(9),
      remainingQuantityOfAskBestOrder              : Sample(10),
      bidBestOrder                                 : Sample(9),
      remainingQuantityOfBidBestOrder              : Sample(10),
      priceCompareRemainingQuantityOfOrder         : Sample(10),
      originalPriceCompareRemainingQuantityOfOrder : Sample(10),
      securitiesCompanyNumber                      : Sample(3),
      branchName                                   : Sample(12),
      filler33                                     : Sample(33),
      endKeyword                                   : Sample(1) ]

EncodeKOtcQuoteMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.processType
        \o message.quoteNumber
        \o message.originalQuoteNumber
        \o message.originalQuotePrice
        \o message.bidaskType
        \o message.price
        \o message.quantity
        \o message.subscriptionTime
        \o message.totalRemainingQuantityOfAsk
        \o message.totalRemainingQuantityOfBid
        \o message.askBestOrder
        \o message.remainingQuantityOfAskBestOrder
        \o message.bidBestOrder
        \o message.remainingQuantityOfBidBestOrder
        \o message.priceCompareRemainingQuantityOfOrder
        \o message.originalPriceCompareRemainingQuantityOfOrder
        \o message.securitiesCompanyNumber
        \o message.branchName
        \o message.filler33
        \o message.endKeyword

DecodeKOtcQuoteMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET processType == ReadBytes(dataSeqNumber.rest, 1) IN IF ~processType.ok THEN Fail ELSE
    LET quoteNumber == ReadBytes(processType.rest, 6) IN IF ~quoteNumber.ok THEN Fail ELSE
    LET originalQuoteNumber == ReadBytes(quoteNumber.rest, 6) IN IF ~originalQuoteNumber.ok THEN Fail ELSE
    LET originalQuotePrice == ReadBytes(originalQuoteNumber.rest, 9) IN IF ~originalQuotePrice.ok THEN Fail ELSE
    LET bidaskType == ReadBytes(originalQuotePrice.rest, 1) IN IF ~bidaskType.ok THEN Fail ELSE
    LET price == ReadBytes(bidaskType.rest, 9) IN IF ~price.ok THEN Fail ELSE
    LET quantity == ReadBytes(price.rest, 10) IN IF ~quantity.ok THEN Fail ELSE
    LET subscriptionTime == ReadBytes(quantity.rest, 6) IN IF ~subscriptionTime.ok THEN Fail ELSE
    LET totalRemainingQuantityOfAsk == ReadBytes(subscriptionTime.rest, 10) IN IF ~totalRemainingQuantityOfAsk.ok THEN Fail ELSE
    LET totalRemainingQuantityOfBid == ReadBytes(totalRemainingQuantityOfAsk.rest, 10) IN IF ~totalRemainingQuantityOfBid.ok THEN Fail ELSE
    LET askBestOrder == ReadBytes(totalRemainingQuantityOfBid.rest, 9) IN IF ~askBestOrder.ok THEN Fail ELSE
    LET remainingQuantityOfAskBestOrder == ReadBytes(askBestOrder.rest, 10) IN IF ~remainingQuantityOfAskBestOrder.ok THEN Fail ELSE
    LET bidBestOrder == ReadBytes(remainingQuantityOfAskBestOrder.rest, 9) IN IF ~bidBestOrder.ok THEN Fail ELSE
    LET remainingQuantityOfBidBestOrder == ReadBytes(bidBestOrder.rest, 10) IN IF ~remainingQuantityOfBidBestOrder.ok THEN Fail ELSE
    LET priceCompareRemainingQuantityOfOrder == ReadBytes(remainingQuantityOfBidBestOrder.rest, 10) IN IF ~priceCompareRemainingQuantityOfOrder.ok THEN Fail ELSE
    LET originalPriceCompareRemainingQuantityOfOrder == ReadBytes(priceCompareRemainingQuantityOfOrder.rest, 10) IN IF ~originalPriceCompareRemainingQuantityOfOrder.ok THEN Fail ELSE
    LET securitiesCompanyNumber == ReadBytes(originalPriceCompareRemainingQuantityOfOrder.rest, 3) IN IF ~securitiesCompanyNumber.ok THEN Fail ELSE
    LET branchName == ReadBytes(securitiesCompanyNumber.rest, 12) IN IF ~branchName.ok THEN Fail ELSE
    LET filler33 == ReadBytes(branchName.rest, 33) IN IF ~filler33.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler33.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                         |-> isin.value,
         dataSeqNumber                                |-> dataSeqNumber.value,
         processType                                  |-> processType.value,
         quoteNumber                                  |-> quoteNumber.value,
         originalQuoteNumber                          |-> originalQuoteNumber.value,
         originalQuotePrice                           |-> originalQuotePrice.value,
         bidaskType                                   |-> bidaskType.value,
         price                                        |-> price.value,
         quantity                                     |-> quantity.value,
         subscriptionTime                             |-> subscriptionTime.value,
         totalRemainingQuantityOfAsk                  |-> totalRemainingQuantityOfAsk.value,
         totalRemainingQuantityOfBid                  |-> totalRemainingQuantityOfBid.value,
         askBestOrder                                 |-> askBestOrder.value,
         remainingQuantityOfAskBestOrder              |-> remainingQuantityOfAskBestOrder.value,
         bidBestOrder                                 |-> bidBestOrder.value,
         remainingQuantityOfBidBestOrder              |-> remainingQuantityOfBidBestOrder.value,
         priceCompareRemainingQuantityOfOrder         |-> priceCompareRemainingQuantityOfOrder.value,
         originalPriceCompareRemainingQuantityOfOrder |-> originalPriceCompareRemainingQuantityOfOrder.value,
         securitiesCompanyNumber                      |-> securitiesCompanyNumber.value,
         branchName                                   |-> branchName.value,
         filler33                                     |-> filler33.value,
         endKeyword                                   |-> endKeyword.value ], endKeyword.rest)

ZeroKOtcQuoteMessage ==
    [ isin                                         |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber                                |-> [i \in 1 .. 8 |-> 0],
      processType                                  |-> [i \in 1 .. 1 |-> 0],
      quoteNumber                                  |-> [i \in 1 .. 6 |-> 0],
      originalQuoteNumber                          |-> [i \in 1 .. 6 |-> 0],
      originalQuotePrice                           |-> [i \in 1 .. 9 |-> 0],
      bidaskType                                   |-> [i \in 1 .. 1 |-> 0],
      price                                        |-> [i \in 1 .. 9 |-> 0],
      quantity                                     |-> [i \in 1 .. 10 |-> 0],
      subscriptionTime                             |-> [i \in 1 .. 6 |-> 0],
      totalRemainingQuantityOfAsk                  |-> [i \in 1 .. 10 |-> 0],
      totalRemainingQuantityOfBid                  |-> [i \in 1 .. 10 |-> 0],
      askBestOrder                                 |-> [i \in 1 .. 9 |-> 0],
      remainingQuantityOfAskBestOrder              |-> [i \in 1 .. 10 |-> 0],
      bidBestOrder                                 |-> [i \in 1 .. 9 |-> 0],
      remainingQuantityOfBidBestOrder              |-> [i \in 1 .. 10 |-> 0],
      priceCompareRemainingQuantityOfOrder         |-> [i \in 1 .. 10 |-> 0],
      originalPriceCompareRemainingQuantityOfOrder |-> [i \in 1 .. 10 |-> 0],
      securitiesCompanyNumber                      |-> [i \in 1 .. 3 |-> 0],
      branchName                                   |-> [i \in 1 .. 12 |-> 0],
      filler33                                     |-> [i \in 1 .. 33 |-> 0],
      endKeyword                                   |-> [i \in 1 .. 1 |-> 0] ]

(* K Otc Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedKOtcQuoteMessage ==
    { ZeroKOtcQuoteMessage }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.processType = one] : one \in Sample(1) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.quoteNumber = one] : one \in Sample(6) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.originalQuoteNumber = one] : one \in Sample(6) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.originalQuotePrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.bidaskType = one] : one \in Sample(1) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.price = one] : one \in Sample(9) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.quantity = one] : one \in Sample(10) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.subscriptionTime = one] : one \in Sample(6) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.totalRemainingQuantityOfAsk = one] : one \in Sample(10) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.totalRemainingQuantityOfBid = one] : one \in Sample(10) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.askBestOrder = one] : one \in Sample(9) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.remainingQuantityOfAskBestOrder = one] : one \in Sample(10) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.bidBestOrder = one] : one \in Sample(9) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.remainingQuantityOfBidBestOrder = one] : one \in Sample(10) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.priceCompareRemainingQuantityOfOrder = one] : one \in Sample(10) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.originalPriceCompareRemainingQuantityOfOrder = one] : one \in Sample(10) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.securitiesCompanyNumber = one] : one \in Sample(3) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.branchName = one] : one \in Sample(12) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.filler33 = one] : one \in Sample(33) }
        \cup { [ZeroKOtcQuoteMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* K Otc Order Filled Message: 245 bytes                                   *)
(***************************************************************************)

KOtcOrderFilledMessage ==
    [ isin                                      : Sample(12),
      dataSeqNumber                             : Sample(8),
      tradingNumber                             : Sample(6),
      tradingPrice                              : Sample(9),
      tradingVolumeShort                        : Sample(10),
      tradingTime                               : Sample(6),
      askQuoteNumber                            : Sample(6),
      bidQuoteNumber                            : Sample(6),
      highPrice                                 : Sample(9),
      lowPrice                                  : Sample(9),
      weightedAverageStockPrice                 : Sample(9),
      totalTradingAccumulatedVolume             : Sample(12),
      totalTradingAccumulatedValue              : Sample(14),
      totalRemainingQuantityOfAsk               : Sample(10),
      totalRemainingQuantityOfBid               : Sample(10),
      bestAskOrder                              : Sample(9),
      remainingQuantityOfBestAskOrder           : Sample(10),
      bestBidOrder                              : Sample(9),
      remainingQuantityOfBestBidOrder           : Sample(10),
      comparedToPreviousDayType                 : Sample(1),
      comparedToPreviousDay                     : Sample(9),
      tradingPriceCompareRemainingQuantityOfAsk : Sample(10),
      tradingPriceCompareRemainingQuantityOfBid : Sample(10),
      filler40                                  : Sample(40),
      endKeyword                                : Sample(1) ]

EncodeKOtcOrderFilledMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.tradingNumber
        \o message.tradingPrice
        \o message.tradingVolumeShort
        \o message.tradingTime
        \o message.askQuoteNumber
        \o message.bidQuoteNumber
        \o message.highPrice
        \o message.lowPrice
        \o message.weightedAverageStockPrice
        \o message.totalTradingAccumulatedVolume
        \o message.totalTradingAccumulatedValue
        \o message.totalRemainingQuantityOfAsk
        \o message.totalRemainingQuantityOfBid
        \o message.bestAskOrder
        \o message.remainingQuantityOfBestAskOrder
        \o message.bestBidOrder
        \o message.remainingQuantityOfBestBidOrder
        \o message.comparedToPreviousDayType
        \o message.comparedToPreviousDay
        \o message.tradingPriceCompareRemainingQuantityOfAsk
        \o message.tradingPriceCompareRemainingQuantityOfBid
        \o message.filler40
        \o message.endKeyword

DecodeKOtcOrderFilledMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET tradingNumber == ReadBytes(dataSeqNumber.rest, 6) IN IF ~tradingNumber.ok THEN Fail ELSE
    LET tradingPrice == ReadBytes(tradingNumber.rest, 9) IN IF ~tradingPrice.ok THEN Fail ELSE
    LET tradingVolumeShort == ReadBytes(tradingPrice.rest, 10) IN IF ~tradingVolumeShort.ok THEN Fail ELSE
    LET tradingTime == ReadBytes(tradingVolumeShort.rest, 6) IN IF ~tradingTime.ok THEN Fail ELSE
    LET askQuoteNumber == ReadBytes(tradingTime.rest, 6) IN IF ~askQuoteNumber.ok THEN Fail ELSE
    LET bidQuoteNumber == ReadBytes(askQuoteNumber.rest, 6) IN IF ~bidQuoteNumber.ok THEN Fail ELSE
    LET highPrice == ReadBytes(bidQuoteNumber.rest, 9) IN IF ~highPrice.ok THEN Fail ELSE
    LET lowPrice == ReadBytes(highPrice.rest, 9) IN IF ~lowPrice.ok THEN Fail ELSE
    LET weightedAverageStockPrice == ReadBytes(lowPrice.rest, 9) IN IF ~weightedAverageStockPrice.ok THEN Fail ELSE
    LET totalTradingAccumulatedVolume == ReadBytes(weightedAverageStockPrice.rest, 12) IN IF ~totalTradingAccumulatedVolume.ok THEN Fail ELSE
    LET totalTradingAccumulatedValue == ReadBytes(totalTradingAccumulatedVolume.rest, 14) IN IF ~totalTradingAccumulatedValue.ok THEN Fail ELSE
    LET totalRemainingQuantityOfAsk == ReadBytes(totalTradingAccumulatedValue.rest, 10) IN IF ~totalRemainingQuantityOfAsk.ok THEN Fail ELSE
    LET totalRemainingQuantityOfBid == ReadBytes(totalRemainingQuantityOfAsk.rest, 10) IN IF ~totalRemainingQuantityOfBid.ok THEN Fail ELSE
    LET bestAskOrder == ReadBytes(totalRemainingQuantityOfBid.rest, 9) IN IF ~bestAskOrder.ok THEN Fail ELSE
    LET remainingQuantityOfBestAskOrder == ReadBytes(bestAskOrder.rest, 10) IN IF ~remainingQuantityOfBestAskOrder.ok THEN Fail ELSE
    LET bestBidOrder == ReadBytes(remainingQuantityOfBestAskOrder.rest, 9) IN IF ~bestBidOrder.ok THEN Fail ELSE
    LET remainingQuantityOfBestBidOrder == ReadBytes(bestBidOrder.rest, 10) IN IF ~remainingQuantityOfBestBidOrder.ok THEN Fail ELSE
    LET comparedToPreviousDayType == ReadBytes(remainingQuantityOfBestBidOrder.rest, 1) IN IF ~comparedToPreviousDayType.ok THEN Fail ELSE
    LET comparedToPreviousDay == ReadBytes(comparedToPreviousDayType.rest, 9) IN IF ~comparedToPreviousDay.ok THEN Fail ELSE
    LET tradingPriceCompareRemainingQuantityOfAsk == ReadBytes(comparedToPreviousDay.rest, 10) IN IF ~tradingPriceCompareRemainingQuantityOfAsk.ok THEN Fail ELSE
    LET tradingPriceCompareRemainingQuantityOfBid == ReadBytes(tradingPriceCompareRemainingQuantityOfAsk.rest, 10) IN IF ~tradingPriceCompareRemainingQuantityOfBid.ok THEN Fail ELSE
    LET filler40 == ReadBytes(tradingPriceCompareRemainingQuantityOfBid.rest, 40) IN IF ~filler40.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler40.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                      |-> isin.value,
         dataSeqNumber                             |-> dataSeqNumber.value,
         tradingNumber                             |-> tradingNumber.value,
         tradingPrice                              |-> tradingPrice.value,
         tradingVolumeShort                        |-> tradingVolumeShort.value,
         tradingTime                               |-> tradingTime.value,
         askQuoteNumber                            |-> askQuoteNumber.value,
         bidQuoteNumber                            |-> bidQuoteNumber.value,
         highPrice                                 |-> highPrice.value,
         lowPrice                                  |-> lowPrice.value,
         weightedAverageStockPrice                 |-> weightedAverageStockPrice.value,
         totalTradingAccumulatedVolume             |-> totalTradingAccumulatedVolume.value,
         totalTradingAccumulatedValue              |-> totalTradingAccumulatedValue.value,
         totalRemainingQuantityOfAsk               |-> totalRemainingQuantityOfAsk.value,
         totalRemainingQuantityOfBid               |-> totalRemainingQuantityOfBid.value,
         bestAskOrder                              |-> bestAskOrder.value,
         remainingQuantityOfBestAskOrder           |-> remainingQuantityOfBestAskOrder.value,
         bestBidOrder                              |-> bestBidOrder.value,
         remainingQuantityOfBestBidOrder           |-> remainingQuantityOfBestBidOrder.value,
         comparedToPreviousDayType                 |-> comparedToPreviousDayType.value,
         comparedToPreviousDay                     |-> comparedToPreviousDay.value,
         tradingPriceCompareRemainingQuantityOfAsk |-> tradingPriceCompareRemainingQuantityOfAsk.value,
         tradingPriceCompareRemainingQuantityOfBid |-> tradingPriceCompareRemainingQuantityOfBid.value,
         filler40                                  |-> filler40.value,
         endKeyword                                |-> endKeyword.value ], endKeyword.rest)

ZeroKOtcOrderFilledMessage ==
    [ isin                                      |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber                             |-> [i \in 1 .. 8 |-> 0],
      tradingNumber                             |-> [i \in 1 .. 6 |-> 0],
      tradingPrice                              |-> [i \in 1 .. 9 |-> 0],
      tradingVolumeShort                        |-> [i \in 1 .. 10 |-> 0],
      tradingTime                               |-> [i \in 1 .. 6 |-> 0],
      askQuoteNumber                            |-> [i \in 1 .. 6 |-> 0],
      bidQuoteNumber                            |-> [i \in 1 .. 6 |-> 0],
      highPrice                                 |-> [i \in 1 .. 9 |-> 0],
      lowPrice                                  |-> [i \in 1 .. 9 |-> 0],
      weightedAverageStockPrice                 |-> [i \in 1 .. 9 |-> 0],
      totalTradingAccumulatedVolume             |-> [i \in 1 .. 12 |-> 0],
      totalTradingAccumulatedValue              |-> [i \in 1 .. 14 |-> 0],
      totalRemainingQuantityOfAsk               |-> [i \in 1 .. 10 |-> 0],
      totalRemainingQuantityOfBid               |-> [i \in 1 .. 10 |-> 0],
      bestAskOrder                              |-> [i \in 1 .. 9 |-> 0],
      remainingQuantityOfBestAskOrder           |-> [i \in 1 .. 10 |-> 0],
      bestBidOrder                              |-> [i \in 1 .. 9 |-> 0],
      remainingQuantityOfBestBidOrder           |-> [i \in 1 .. 10 |-> 0],
      comparedToPreviousDayType                 |-> [i \in 1 .. 1 |-> 0],
      comparedToPreviousDay                     |-> [i \in 1 .. 9 |-> 0],
      tradingPriceCompareRemainingQuantityOfAsk |-> [i \in 1 .. 10 |-> 0],
      tradingPriceCompareRemainingQuantityOfBid |-> [i \in 1 .. 10 |-> 0],
      filler40                                  |-> [i \in 1 .. 40 |-> 0],
      endKeyword                                |-> [i \in 1 .. 1 |-> 0] ]

(* K Otc Order Filled Message at zero, then each field in turn at the values it is checked at *)
CheckedKOtcOrderFilledMessage ==
    { ZeroKOtcOrderFilledMessage }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.tradingNumber = one] : one \in Sample(6) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.tradingPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.tradingVolumeShort = one] : one \in Sample(10) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.tradingTime = one] : one \in Sample(6) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.askQuoteNumber = one] : one \in Sample(6) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.bidQuoteNumber = one] : one \in Sample(6) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.highPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.lowPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.weightedAverageStockPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.totalTradingAccumulatedVolume = one] : one \in Sample(12) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.totalTradingAccumulatedValue = one] : one \in Sample(14) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.totalRemainingQuantityOfAsk = one] : one \in Sample(10) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.totalRemainingQuantityOfBid = one] : one \in Sample(10) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.bestAskOrder = one] : one \in Sample(9) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.remainingQuantityOfBestAskOrder = one] : one \in Sample(10) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.bestBidOrder = one] : one \in Sample(9) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.remainingQuantityOfBestBidOrder = one] : one \in Sample(10) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.comparedToPreviousDayType = one] : one \in Sample(1) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.comparedToPreviousDay = one] : one \in Sample(9) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.tradingPriceCompareRemainingQuantityOfAsk = one] : one \in Sample(10) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.tradingPriceCompareRemainingQuantityOfBid = one] : one \in Sample(10) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.filler40 = one] : one \in Sample(40) }
        \cup { [ZeroKOtcOrderFilledMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* K Otc Issue Batch Message: 895 bytes                                    *)
(***************************************************************************)

KOtcIssueBatchMessage ==
    [ issueCode                                                               : Sample(12),
      seqNumber                                                               : Sample(8),
      shortenCode                                                             : Sample(9),
      processDate                                                             : Sample(8),
      koreanIssueName                                                         : Sample(80),
      shortenEnglishName                                                      : Sample(40),
      englishIssuename                                                        : Sample(80),
      issueNameshortenKoreanName                                              : Sample(40),
      issueSeqNumber                                                          : Sample(5),
      issueType                                                               : Sample(1),
      smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct : Sample(1),
      standardIndustryBusinessCode                                            : Sample(7),
      tradingBasisPrice                                                       : Sample(9),
      previousClosingPrice                                                    : Sample(9),
      previousWeightedAverageStockprice                                       : Sample(9),
      issuedSecuritiesNumber                                                  : Sample(15),
      parValue                                                                : Sample(9),
      accountingClosingMonth                                                  : Sample(2),
      accountingClosingType                                                   : Sample(1),
      per                                                                     : Sample(6),
      eps                                                                     : Sample(9),
      tradingHaltYn                                                           : Sample(1),
      tradingHaltReason                                                       : Sample(2),
      offType                                                                 : Sample(1),
      registeredApplicant                                                     : Sample(40),
      tradingStartDate                                                        : Sample(8),
      liftCategory                                                            : Sample(1),
      midYearHighestPrice                                                     : Sample(9),
      midYearLowestPrice                                                      : Sample(9),
      midYearHighestDate                                                      : Sample(4),
      midYearLowestDate                                                       : Sample(4),
      yearAccumulationTradingQuantity                                         : Sample(17),
      yearAccumulationTradingAmount                                           : Sample(18),
      publicOfferingType                                                      : Sample(1),
      publicOfferingPrice                                                     : Sample(9),
      sectionType                                                             : Sample(1),
      exchangeDelistingHistory                                                : Sample(1),
      previousTradingAmount                                                   : Sample(14),
      upperLimitPrice                                                         : Sample(9),
      lowerLimitPrice                                                         : Sample(9),
      unfaithfulDisclosure                                                    : Sample(1),
      unfaithfulDisclosureDesignatedDate1                                     : Sample(8),
      unfaithfulDisclosureExpiryDate1                                         : Sample(8),
      unfaithfulDisclosureDesignatedDate2                                     : Sample(8),
      unfaithfulDisclosureExpiryDate2                                         : Sample(8),
      unfaithfulDisclosureDesignatedDate3                                     : Sample(8),
      unfaithfulDisclosureExpiryDate3                                         : Sample(8),
      unfaithfulDisclosureDesignatedDate4                                     : Sample(8),
      unfaithfulDisclosureExpiryDate4                                         : Sample(8),
      unfaithfulDisclosureDesignatedDate5                                     : Sample(8),
      unfaithfulDisclosureExpiryDate5                                         : Sample(8),
      investmentWarningYn                                                     : Sample(1),
      investmentWarningReasonCode1                                            : Sample(2),
      investmentWarningDesignationDate1                                       : Sample(8),
      investmentWarningReasonCode2                                            : Sample(2),
      investmentWarningDesignationDate2                                       : Sample(8),
      investmentWarningReasonCode3                                            : Sample(2),
      investmentWarningDesignationDate3                                       : Sample(8),
      investmentWarningReasonCode4                                            : Sample(2),
      investmentWarningDesignationDate4                                       : Sample(8),
      investmentWarningReasonCode5                                            : Sample(2),
      investmentWarningDesignationDate5                                       : Sample(8),
      investmentWarningReasonCode6                                            : Sample(2),
      investmentWarningDesignationDate6                                       : Sample(8),
      investmentWarningReasonCode7                                            : Sample(2),
      investmentWarningDesignationDate7                                       : Sample(8),
      investmentWarningReasonCode8                                            : Sample(2),
      investmentWarningDesignationDate8                                       : Sample(8),
      investmentWarningReasonCode9                                            : Sample(2),
      investmentWarningDesignationDate9                                       : Sample(8),
      investmentWarningReasonCode10                                           : Sample(2),
      investmentWarningDesignationDate10                                      : Sample(8),
      investmentWarningReasonCode11                                           : Sample(2),
      investmentWarningDesignationDate11                                      : Sample(8),
      investmentWarningReasonCode12                                           : Sample(2),
      investmentWarningDesignationDate12                                      : Sample(8),
      investmentWarningReasonCode13                                           : Sample(2),
      investmentWarningDesignationDate13                                      : Sample(8),
      investmentWarningReasonCode14                                           : Sample(2),
      investmentWarningDesignationDate14                                      : Sample(8),
      investmentWarningReasonCode15                                           : Sample(2),
      investmentWarningDesignationDate15                                      : Sample(8),
      filler1                                                                 : Sample(1),
      marketCapitalizationScale                                               : Sample(1),
      indexBusinessLarge                                                      : Sample(2),
      indexBusinessMedium                                                     : Sample(2),
      indexBusinessSmall                                                      : Sample(3),
      ventureCategory                                                         : Sample(1),
      quotationCategory                                                       : Sample(1),
      clearOffAllowance                                                       : Sample(1),
      marketAlertTypeCode                                                     : Sample(2),
      filler130                                                               : Sample(130),
      endKeyword                                                              : Sample(1) ]

EncodeKOtcIssueBatchMessage(message) ==
    message.issueCode
        \o message.seqNumber
        \o message.shortenCode
        \o message.processDate
        \o message.koreanIssueName
        \o message.shortenEnglishName
        \o message.englishIssuename
        \o message.issueNameshortenKoreanName
        \o message.issueSeqNumber
        \o message.issueType
        \o message.smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct
        \o message.standardIndustryBusinessCode
        \o message.tradingBasisPrice
        \o message.previousClosingPrice
        \o message.previousWeightedAverageStockprice
        \o message.issuedSecuritiesNumber
        \o message.parValue
        \o message.accountingClosingMonth
        \o message.accountingClosingType
        \o message.per
        \o message.eps
        \o message.tradingHaltYn
        \o message.tradingHaltReason
        \o message.offType
        \o message.registeredApplicant
        \o message.tradingStartDate
        \o message.liftCategory
        \o message.midYearHighestPrice
        \o message.midYearLowestPrice
        \o message.midYearHighestDate
        \o message.midYearLowestDate
        \o message.yearAccumulationTradingQuantity
        \o message.yearAccumulationTradingAmount
        \o message.publicOfferingType
        \o message.publicOfferingPrice
        \o message.sectionType
        \o message.exchangeDelistingHistory
        \o message.previousTradingAmount
        \o message.upperLimitPrice
        \o message.lowerLimitPrice
        \o message.unfaithfulDisclosure
        \o message.unfaithfulDisclosureDesignatedDate1
        \o message.unfaithfulDisclosureExpiryDate1
        \o message.unfaithfulDisclosureDesignatedDate2
        \o message.unfaithfulDisclosureExpiryDate2
        \o message.unfaithfulDisclosureDesignatedDate3
        \o message.unfaithfulDisclosureExpiryDate3
        \o message.unfaithfulDisclosureDesignatedDate4
        \o message.unfaithfulDisclosureExpiryDate4
        \o message.unfaithfulDisclosureDesignatedDate5
        \o message.unfaithfulDisclosureExpiryDate5
        \o message.investmentWarningYn
        \o message.investmentWarningReasonCode1
        \o message.investmentWarningDesignationDate1
        \o message.investmentWarningReasonCode2
        \o message.investmentWarningDesignationDate2
        \o message.investmentWarningReasonCode3
        \o message.investmentWarningDesignationDate3
        \o message.investmentWarningReasonCode4
        \o message.investmentWarningDesignationDate4
        \o message.investmentWarningReasonCode5
        \o message.investmentWarningDesignationDate5
        \o message.investmentWarningReasonCode6
        \o message.investmentWarningDesignationDate6
        \o message.investmentWarningReasonCode7
        \o message.investmentWarningDesignationDate7
        \o message.investmentWarningReasonCode8
        \o message.investmentWarningDesignationDate8
        \o message.investmentWarningReasonCode9
        \o message.investmentWarningDesignationDate9
        \o message.investmentWarningReasonCode10
        \o message.investmentWarningDesignationDate10
        \o message.investmentWarningReasonCode11
        \o message.investmentWarningDesignationDate11
        \o message.investmentWarningReasonCode12
        \o message.investmentWarningDesignationDate12
        \o message.investmentWarningReasonCode13
        \o message.investmentWarningDesignationDate13
        \o message.investmentWarningReasonCode14
        \o message.investmentWarningDesignationDate14
        \o message.investmentWarningReasonCode15
        \o message.investmentWarningDesignationDate15
        \o message.filler1
        \o message.marketCapitalizationScale
        \o message.indexBusinessLarge
        \o message.indexBusinessMedium
        \o message.indexBusinessSmall
        \o message.ventureCategory
        \o message.quotationCategory
        \o message.clearOffAllowance
        \o message.marketAlertTypeCode
        \o message.filler130
        \o message.endKeyword

DecodeKOtcIssueBatchMessage(bytes) ==
    LET issueCode == ReadBytes(bytes, 12) IN IF ~issueCode.ok THEN Fail ELSE
    LET seqNumber == ReadBytes(issueCode.rest, 8) IN IF ~seqNumber.ok THEN Fail ELSE
    LET shortenCode == ReadBytes(seqNumber.rest, 9) IN IF ~shortenCode.ok THEN Fail ELSE
    LET processDate == ReadBytes(shortenCode.rest, 8) IN IF ~processDate.ok THEN Fail ELSE
    LET koreanIssueName == ReadBytes(processDate.rest, 80) IN IF ~koreanIssueName.ok THEN Fail ELSE
    LET shortenEnglishName == ReadBytes(koreanIssueName.rest, 40) IN IF ~shortenEnglishName.ok THEN Fail ELSE
    LET englishIssuename == ReadBytes(shortenEnglishName.rest, 80) IN IF ~englishIssuename.ok THEN Fail ELSE
    LET issueNameshortenKoreanName == ReadBytes(englishIssuename.rest, 40) IN IF ~issueNameshortenKoreanName.ok THEN Fail ELSE
    LET issueSeqNumber == ReadBytes(issueNameshortenKoreanName.rest, 5) IN IF ~issueSeqNumber.ok THEN Fail ELSE
    LET issueType == ReadBytes(issueSeqNumber.rest, 1) IN IF ~issueType.ok THEN Fail ELSE
    LET smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct == ReadBytes(issueType.rest, 1) IN IF ~smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct.ok THEN Fail ELSE
    LET standardIndustryBusinessCode == ReadBytes(smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct.rest, 7) IN IF ~standardIndustryBusinessCode.ok THEN Fail ELSE
    LET tradingBasisPrice == ReadBytes(standardIndustryBusinessCode.rest, 9) IN IF ~tradingBasisPrice.ok THEN Fail ELSE
    LET previousClosingPrice == ReadBytes(tradingBasisPrice.rest, 9) IN IF ~previousClosingPrice.ok THEN Fail ELSE
    LET previousWeightedAverageStockprice == ReadBytes(previousClosingPrice.rest, 9) IN IF ~previousWeightedAverageStockprice.ok THEN Fail ELSE
    LET issuedSecuritiesNumber == ReadBytes(previousWeightedAverageStockprice.rest, 15) IN IF ~issuedSecuritiesNumber.ok THEN Fail ELSE
    LET parValue == ReadBytes(issuedSecuritiesNumber.rest, 9) IN IF ~parValue.ok THEN Fail ELSE
    LET accountingClosingMonth == ReadBytes(parValue.rest, 2) IN IF ~accountingClosingMonth.ok THEN Fail ELSE
    LET accountingClosingType == ReadBytes(accountingClosingMonth.rest, 1) IN IF ~accountingClosingType.ok THEN Fail ELSE
    LET per == ReadBytes(accountingClosingType.rest, 6) IN IF ~per.ok THEN Fail ELSE
    LET eps == ReadBytes(per.rest, 9) IN IF ~eps.ok THEN Fail ELSE
    LET tradingHaltYn == ReadBytes(eps.rest, 1) IN IF ~tradingHaltYn.ok THEN Fail ELSE
    LET tradingHaltReason == ReadBytes(tradingHaltYn.rest, 2) IN IF ~tradingHaltReason.ok THEN Fail ELSE
    LET offType == ReadBytes(tradingHaltReason.rest, 1) IN IF ~offType.ok THEN Fail ELSE
    LET registeredApplicant == ReadBytes(offType.rest, 40) IN IF ~registeredApplicant.ok THEN Fail ELSE
    LET tradingStartDate == ReadBytes(registeredApplicant.rest, 8) IN IF ~tradingStartDate.ok THEN Fail ELSE
    LET liftCategory == ReadBytes(tradingStartDate.rest, 1) IN IF ~liftCategory.ok THEN Fail ELSE
    LET midYearHighestPrice == ReadBytes(liftCategory.rest, 9) IN IF ~midYearHighestPrice.ok THEN Fail ELSE
    LET midYearLowestPrice == ReadBytes(midYearHighestPrice.rest, 9) IN IF ~midYearLowestPrice.ok THEN Fail ELSE
    LET midYearHighestDate == ReadBytes(midYearLowestPrice.rest, 4) IN IF ~midYearHighestDate.ok THEN Fail ELSE
    LET midYearLowestDate == ReadBytes(midYearHighestDate.rest, 4) IN IF ~midYearLowestDate.ok THEN Fail ELSE
    LET yearAccumulationTradingQuantity == ReadBytes(midYearLowestDate.rest, 17) IN IF ~yearAccumulationTradingQuantity.ok THEN Fail ELSE
    LET yearAccumulationTradingAmount == ReadBytes(yearAccumulationTradingQuantity.rest, 18) IN IF ~yearAccumulationTradingAmount.ok THEN Fail ELSE
    LET publicOfferingType == ReadBytes(yearAccumulationTradingAmount.rest, 1) IN IF ~publicOfferingType.ok THEN Fail ELSE
    LET publicOfferingPrice == ReadBytes(publicOfferingType.rest, 9) IN IF ~publicOfferingPrice.ok THEN Fail ELSE
    LET sectionType == ReadBytes(publicOfferingPrice.rest, 1) IN IF ~sectionType.ok THEN Fail ELSE
    LET exchangeDelistingHistory == ReadBytes(sectionType.rest, 1) IN IF ~exchangeDelistingHistory.ok THEN Fail ELSE
    LET previousTradingAmount == ReadBytes(exchangeDelistingHistory.rest, 14) IN IF ~previousTradingAmount.ok THEN Fail ELSE
    LET upperLimitPrice == ReadBytes(previousTradingAmount.rest, 9) IN IF ~upperLimitPrice.ok THEN Fail ELSE
    LET lowerLimitPrice == ReadBytes(upperLimitPrice.rest, 9) IN IF ~lowerLimitPrice.ok THEN Fail ELSE
    LET unfaithfulDisclosure == ReadBytes(lowerLimitPrice.rest, 1) IN IF ~unfaithfulDisclosure.ok THEN Fail ELSE
    LET unfaithfulDisclosureDesignatedDate1 == ReadBytes(unfaithfulDisclosure.rest, 8) IN IF ~unfaithfulDisclosureDesignatedDate1.ok THEN Fail ELSE
    LET unfaithfulDisclosureExpiryDate1 == ReadBytes(unfaithfulDisclosureDesignatedDate1.rest, 8) IN IF ~unfaithfulDisclosureExpiryDate1.ok THEN Fail ELSE
    LET unfaithfulDisclosureDesignatedDate2 == ReadBytes(unfaithfulDisclosureExpiryDate1.rest, 8) IN IF ~unfaithfulDisclosureDesignatedDate2.ok THEN Fail ELSE
    LET unfaithfulDisclosureExpiryDate2 == ReadBytes(unfaithfulDisclosureDesignatedDate2.rest, 8) IN IF ~unfaithfulDisclosureExpiryDate2.ok THEN Fail ELSE
    LET unfaithfulDisclosureDesignatedDate3 == ReadBytes(unfaithfulDisclosureExpiryDate2.rest, 8) IN IF ~unfaithfulDisclosureDesignatedDate3.ok THEN Fail ELSE
    LET unfaithfulDisclosureExpiryDate3 == ReadBytes(unfaithfulDisclosureDesignatedDate3.rest, 8) IN IF ~unfaithfulDisclosureExpiryDate3.ok THEN Fail ELSE
    LET unfaithfulDisclosureDesignatedDate4 == ReadBytes(unfaithfulDisclosureExpiryDate3.rest, 8) IN IF ~unfaithfulDisclosureDesignatedDate4.ok THEN Fail ELSE
    LET unfaithfulDisclosureExpiryDate4 == ReadBytes(unfaithfulDisclosureDesignatedDate4.rest, 8) IN IF ~unfaithfulDisclosureExpiryDate4.ok THEN Fail ELSE
    LET unfaithfulDisclosureDesignatedDate5 == ReadBytes(unfaithfulDisclosureExpiryDate4.rest, 8) IN IF ~unfaithfulDisclosureDesignatedDate5.ok THEN Fail ELSE
    LET unfaithfulDisclosureExpiryDate5 == ReadBytes(unfaithfulDisclosureDesignatedDate5.rest, 8) IN IF ~unfaithfulDisclosureExpiryDate5.ok THEN Fail ELSE
    LET investmentWarningYn == ReadBytes(unfaithfulDisclosureExpiryDate5.rest, 1) IN IF ~investmentWarningYn.ok THEN Fail ELSE
    LET investmentWarningReasonCode1 == ReadBytes(investmentWarningYn.rest, 2) IN IF ~investmentWarningReasonCode1.ok THEN Fail ELSE
    LET investmentWarningDesignationDate1 == ReadBytes(investmentWarningReasonCode1.rest, 8) IN IF ~investmentWarningDesignationDate1.ok THEN Fail ELSE
    LET investmentWarningReasonCode2 == ReadBytes(investmentWarningDesignationDate1.rest, 2) IN IF ~investmentWarningReasonCode2.ok THEN Fail ELSE
    LET investmentWarningDesignationDate2 == ReadBytes(investmentWarningReasonCode2.rest, 8) IN IF ~investmentWarningDesignationDate2.ok THEN Fail ELSE
    LET investmentWarningReasonCode3 == ReadBytes(investmentWarningDesignationDate2.rest, 2) IN IF ~investmentWarningReasonCode3.ok THEN Fail ELSE
    LET investmentWarningDesignationDate3 == ReadBytes(investmentWarningReasonCode3.rest, 8) IN IF ~investmentWarningDesignationDate3.ok THEN Fail ELSE
    LET investmentWarningReasonCode4 == ReadBytes(investmentWarningDesignationDate3.rest, 2) IN IF ~investmentWarningReasonCode4.ok THEN Fail ELSE
    LET investmentWarningDesignationDate4 == ReadBytes(investmentWarningReasonCode4.rest, 8) IN IF ~investmentWarningDesignationDate4.ok THEN Fail ELSE
    LET investmentWarningReasonCode5 == ReadBytes(investmentWarningDesignationDate4.rest, 2) IN IF ~investmentWarningReasonCode5.ok THEN Fail ELSE
    LET investmentWarningDesignationDate5 == ReadBytes(investmentWarningReasonCode5.rest, 8) IN IF ~investmentWarningDesignationDate5.ok THEN Fail ELSE
    LET investmentWarningReasonCode6 == ReadBytes(investmentWarningDesignationDate5.rest, 2) IN IF ~investmentWarningReasonCode6.ok THEN Fail ELSE
    LET investmentWarningDesignationDate6 == ReadBytes(investmentWarningReasonCode6.rest, 8) IN IF ~investmentWarningDesignationDate6.ok THEN Fail ELSE
    LET investmentWarningReasonCode7 == ReadBytes(investmentWarningDesignationDate6.rest, 2) IN IF ~investmentWarningReasonCode7.ok THEN Fail ELSE
    LET investmentWarningDesignationDate7 == ReadBytes(investmentWarningReasonCode7.rest, 8) IN IF ~investmentWarningDesignationDate7.ok THEN Fail ELSE
    LET investmentWarningReasonCode8 == ReadBytes(investmentWarningDesignationDate7.rest, 2) IN IF ~investmentWarningReasonCode8.ok THEN Fail ELSE
    LET investmentWarningDesignationDate8 == ReadBytes(investmentWarningReasonCode8.rest, 8) IN IF ~investmentWarningDesignationDate8.ok THEN Fail ELSE
    LET investmentWarningReasonCode9 == ReadBytes(investmentWarningDesignationDate8.rest, 2) IN IF ~investmentWarningReasonCode9.ok THEN Fail ELSE
    LET investmentWarningDesignationDate9 == ReadBytes(investmentWarningReasonCode9.rest, 8) IN IF ~investmentWarningDesignationDate9.ok THEN Fail ELSE
    LET investmentWarningReasonCode10 == ReadBytes(investmentWarningDesignationDate9.rest, 2) IN IF ~investmentWarningReasonCode10.ok THEN Fail ELSE
    LET investmentWarningDesignationDate10 == ReadBytes(investmentWarningReasonCode10.rest, 8) IN IF ~investmentWarningDesignationDate10.ok THEN Fail ELSE
    LET investmentWarningReasonCode11 == ReadBytes(investmentWarningDesignationDate10.rest, 2) IN IF ~investmentWarningReasonCode11.ok THEN Fail ELSE
    LET investmentWarningDesignationDate11 == ReadBytes(investmentWarningReasonCode11.rest, 8) IN IF ~investmentWarningDesignationDate11.ok THEN Fail ELSE
    LET investmentWarningReasonCode12 == ReadBytes(investmentWarningDesignationDate11.rest, 2) IN IF ~investmentWarningReasonCode12.ok THEN Fail ELSE
    LET investmentWarningDesignationDate12 == ReadBytes(investmentWarningReasonCode12.rest, 8) IN IF ~investmentWarningDesignationDate12.ok THEN Fail ELSE
    LET investmentWarningReasonCode13 == ReadBytes(investmentWarningDesignationDate12.rest, 2) IN IF ~investmentWarningReasonCode13.ok THEN Fail ELSE
    LET investmentWarningDesignationDate13 == ReadBytes(investmentWarningReasonCode13.rest, 8) IN IF ~investmentWarningDesignationDate13.ok THEN Fail ELSE
    LET investmentWarningReasonCode14 == ReadBytes(investmentWarningDesignationDate13.rest, 2) IN IF ~investmentWarningReasonCode14.ok THEN Fail ELSE
    LET investmentWarningDesignationDate14 == ReadBytes(investmentWarningReasonCode14.rest, 8) IN IF ~investmentWarningDesignationDate14.ok THEN Fail ELSE
    LET investmentWarningReasonCode15 == ReadBytes(investmentWarningDesignationDate14.rest, 2) IN IF ~investmentWarningReasonCode15.ok THEN Fail ELSE
    LET investmentWarningDesignationDate15 == ReadBytes(investmentWarningReasonCode15.rest, 8) IN IF ~investmentWarningDesignationDate15.ok THEN Fail ELSE
    LET filler1 == ReadBytes(investmentWarningDesignationDate15.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET marketCapitalizationScale == ReadBytes(filler1.rest, 1) IN IF ~marketCapitalizationScale.ok THEN Fail ELSE
    LET indexBusinessLarge == ReadBytes(marketCapitalizationScale.rest, 2) IN IF ~indexBusinessLarge.ok THEN Fail ELSE
    LET indexBusinessMedium == ReadBytes(indexBusinessLarge.rest, 2) IN IF ~indexBusinessMedium.ok THEN Fail ELSE
    LET indexBusinessSmall == ReadBytes(indexBusinessMedium.rest, 3) IN IF ~indexBusinessSmall.ok THEN Fail ELSE
    LET ventureCategory == ReadBytes(indexBusinessSmall.rest, 1) IN IF ~ventureCategory.ok THEN Fail ELSE
    LET quotationCategory == ReadBytes(ventureCategory.rest, 1) IN IF ~quotationCategory.ok THEN Fail ELSE
    LET clearOffAllowance == ReadBytes(quotationCategory.rest, 1) IN IF ~clearOffAllowance.ok THEN Fail ELSE
    LET marketAlertTypeCode == ReadBytes(clearOffAllowance.rest, 2) IN IF ~marketAlertTypeCode.ok THEN Fail ELSE
    LET filler130 == ReadBytes(marketAlertTypeCode.rest, 130) IN IF ~filler130.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler130.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ issueCode                                                               |-> issueCode.value,
         seqNumber                                                               |-> seqNumber.value,
         shortenCode                                                             |-> shortenCode.value,
         processDate                                                             |-> processDate.value,
         koreanIssueName                                                         |-> koreanIssueName.value,
         shortenEnglishName                                                      |-> shortenEnglishName.value,
         englishIssuename                                                        |-> englishIssuename.value,
         issueNameshortenKoreanName                                              |-> issueNameshortenKoreanName.value,
         issueSeqNumber                                                          |-> issueSeqNumber.value,
         issueType                                                               |-> issueType.value,
         smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct |-> smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct.value,
         standardIndustryBusinessCode                                            |-> standardIndustryBusinessCode.value,
         tradingBasisPrice                                                       |-> tradingBasisPrice.value,
         previousClosingPrice                                                    |-> previousClosingPrice.value,
         previousWeightedAverageStockprice                                       |-> previousWeightedAverageStockprice.value,
         issuedSecuritiesNumber                                                  |-> issuedSecuritiesNumber.value,
         parValue                                                                |-> parValue.value,
         accountingClosingMonth                                                  |-> accountingClosingMonth.value,
         accountingClosingType                                                   |-> accountingClosingType.value,
         per                                                                     |-> per.value,
         eps                                                                     |-> eps.value,
         tradingHaltYn                                                           |-> tradingHaltYn.value,
         tradingHaltReason                                                       |-> tradingHaltReason.value,
         offType                                                                 |-> offType.value,
         registeredApplicant                                                     |-> registeredApplicant.value,
         tradingStartDate                                                        |-> tradingStartDate.value,
         liftCategory                                                            |-> liftCategory.value,
         midYearHighestPrice                                                     |-> midYearHighestPrice.value,
         midYearLowestPrice                                                      |-> midYearLowestPrice.value,
         midYearHighestDate                                                      |-> midYearHighestDate.value,
         midYearLowestDate                                                       |-> midYearLowestDate.value,
         yearAccumulationTradingQuantity                                         |-> yearAccumulationTradingQuantity.value,
         yearAccumulationTradingAmount                                           |-> yearAccumulationTradingAmount.value,
         publicOfferingType                                                      |-> publicOfferingType.value,
         publicOfferingPrice                                                     |-> publicOfferingPrice.value,
         sectionType                                                             |-> sectionType.value,
         exchangeDelistingHistory                                                |-> exchangeDelistingHistory.value,
         previousTradingAmount                                                   |-> previousTradingAmount.value,
         upperLimitPrice                                                         |-> upperLimitPrice.value,
         lowerLimitPrice                                                         |-> lowerLimitPrice.value,
         unfaithfulDisclosure                                                    |-> unfaithfulDisclosure.value,
         unfaithfulDisclosureDesignatedDate1                                     |-> unfaithfulDisclosureDesignatedDate1.value,
         unfaithfulDisclosureExpiryDate1                                         |-> unfaithfulDisclosureExpiryDate1.value,
         unfaithfulDisclosureDesignatedDate2                                     |-> unfaithfulDisclosureDesignatedDate2.value,
         unfaithfulDisclosureExpiryDate2                                         |-> unfaithfulDisclosureExpiryDate2.value,
         unfaithfulDisclosureDesignatedDate3                                     |-> unfaithfulDisclosureDesignatedDate3.value,
         unfaithfulDisclosureExpiryDate3                                         |-> unfaithfulDisclosureExpiryDate3.value,
         unfaithfulDisclosureDesignatedDate4                                     |-> unfaithfulDisclosureDesignatedDate4.value,
         unfaithfulDisclosureExpiryDate4                                         |-> unfaithfulDisclosureExpiryDate4.value,
         unfaithfulDisclosureDesignatedDate5                                     |-> unfaithfulDisclosureDesignatedDate5.value,
         unfaithfulDisclosureExpiryDate5                                         |-> unfaithfulDisclosureExpiryDate5.value,
         investmentWarningYn                                                     |-> investmentWarningYn.value,
         investmentWarningReasonCode1                                            |-> investmentWarningReasonCode1.value,
         investmentWarningDesignationDate1                                       |-> investmentWarningDesignationDate1.value,
         investmentWarningReasonCode2                                            |-> investmentWarningReasonCode2.value,
         investmentWarningDesignationDate2                                       |-> investmentWarningDesignationDate2.value,
         investmentWarningReasonCode3                                            |-> investmentWarningReasonCode3.value,
         investmentWarningDesignationDate3                                       |-> investmentWarningDesignationDate3.value,
         investmentWarningReasonCode4                                            |-> investmentWarningReasonCode4.value,
         investmentWarningDesignationDate4                                       |-> investmentWarningDesignationDate4.value,
         investmentWarningReasonCode5                                            |-> investmentWarningReasonCode5.value,
         investmentWarningDesignationDate5                                       |-> investmentWarningDesignationDate5.value,
         investmentWarningReasonCode6                                            |-> investmentWarningReasonCode6.value,
         investmentWarningDesignationDate6                                       |-> investmentWarningDesignationDate6.value,
         investmentWarningReasonCode7                                            |-> investmentWarningReasonCode7.value,
         investmentWarningDesignationDate7                                       |-> investmentWarningDesignationDate7.value,
         investmentWarningReasonCode8                                            |-> investmentWarningReasonCode8.value,
         investmentWarningDesignationDate8                                       |-> investmentWarningDesignationDate8.value,
         investmentWarningReasonCode9                                            |-> investmentWarningReasonCode9.value,
         investmentWarningDesignationDate9                                       |-> investmentWarningDesignationDate9.value,
         investmentWarningReasonCode10                                           |-> investmentWarningReasonCode10.value,
         investmentWarningDesignationDate10                                      |-> investmentWarningDesignationDate10.value,
         investmentWarningReasonCode11                                           |-> investmentWarningReasonCode11.value,
         investmentWarningDesignationDate11                                      |-> investmentWarningDesignationDate11.value,
         investmentWarningReasonCode12                                           |-> investmentWarningReasonCode12.value,
         investmentWarningDesignationDate12                                      |-> investmentWarningDesignationDate12.value,
         investmentWarningReasonCode13                                           |-> investmentWarningReasonCode13.value,
         investmentWarningDesignationDate13                                      |-> investmentWarningDesignationDate13.value,
         investmentWarningReasonCode14                                           |-> investmentWarningReasonCode14.value,
         investmentWarningDesignationDate14                                      |-> investmentWarningDesignationDate14.value,
         investmentWarningReasonCode15                                           |-> investmentWarningReasonCode15.value,
         investmentWarningDesignationDate15                                      |-> investmentWarningDesignationDate15.value,
         filler1                                                                 |-> filler1.value,
         marketCapitalizationScale                                               |-> marketCapitalizationScale.value,
         indexBusinessLarge                                                      |-> indexBusinessLarge.value,
         indexBusinessMedium                                                     |-> indexBusinessMedium.value,
         indexBusinessSmall                                                      |-> indexBusinessSmall.value,
         ventureCategory                                                         |-> ventureCategory.value,
         quotationCategory                                                       |-> quotationCategory.value,
         clearOffAllowance                                                       |-> clearOffAllowance.value,
         marketAlertTypeCode                                                     |-> marketAlertTypeCode.value,
         filler130                                                               |-> filler130.value,
         endKeyword                                                              |-> endKeyword.value ], endKeyword.rest)

ZeroKOtcIssueBatchMessage ==
    [ issueCode                                                               |-> [i \in 1 .. 12 |-> 0],
      seqNumber                                                               |-> [i \in 1 .. 8 |-> 0],
      shortenCode                                                             |-> [i \in 1 .. 9 |-> 0],
      processDate                                                             |-> [i \in 1 .. 8 |-> 0],
      koreanIssueName                                                         |-> [i \in 1 .. 80 |-> 0],
      shortenEnglishName                                                      |-> [i \in 1 .. 40 |-> 0],
      englishIssuename                                                        |-> [i \in 1 .. 80 |-> 0],
      issueNameshortenKoreanName                                              |-> [i \in 1 .. 40 |-> 0],
      issueSeqNumber                                                          |-> [i \in 1 .. 5 |-> 0],
      issueType                                                               |-> [i \in 1 .. 1 |-> 0],
      smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct |-> [i \in 1 .. 1 |-> 0],
      standardIndustryBusinessCode                                            |-> [i \in 1 .. 7 |-> 0],
      tradingBasisPrice                                                       |-> [i \in 1 .. 9 |-> 0],
      previousClosingPrice                                                    |-> [i \in 1 .. 9 |-> 0],
      previousWeightedAverageStockprice                                       |-> [i \in 1 .. 9 |-> 0],
      issuedSecuritiesNumber                                                  |-> [i \in 1 .. 15 |-> 0],
      parValue                                                                |-> [i \in 1 .. 9 |-> 0],
      accountingClosingMonth                                                  |-> [i \in 1 .. 2 |-> 0],
      accountingClosingType                                                   |-> [i \in 1 .. 1 |-> 0],
      per                                                                     |-> [i \in 1 .. 6 |-> 0],
      eps                                                                     |-> [i \in 1 .. 9 |-> 0],
      tradingHaltYn                                                           |-> [i \in 1 .. 1 |-> 0],
      tradingHaltReason                                                       |-> [i \in 1 .. 2 |-> 0],
      offType                                                                 |-> [i \in 1 .. 1 |-> 0],
      registeredApplicant                                                     |-> [i \in 1 .. 40 |-> 0],
      tradingStartDate                                                        |-> [i \in 1 .. 8 |-> 0],
      liftCategory                                                            |-> [i \in 1 .. 1 |-> 0],
      midYearHighestPrice                                                     |-> [i \in 1 .. 9 |-> 0],
      midYearLowestPrice                                                      |-> [i \in 1 .. 9 |-> 0],
      midYearHighestDate                                                      |-> [i \in 1 .. 4 |-> 0],
      midYearLowestDate                                                       |-> [i \in 1 .. 4 |-> 0],
      yearAccumulationTradingQuantity                                         |-> [i \in 1 .. 17 |-> 0],
      yearAccumulationTradingAmount                                           |-> [i \in 1 .. 18 |-> 0],
      publicOfferingType                                                      |-> [i \in 1 .. 1 |-> 0],
      publicOfferingPrice                                                     |-> [i \in 1 .. 9 |-> 0],
      sectionType                                                             |-> [i \in 1 .. 1 |-> 0],
      exchangeDelistingHistory                                                |-> [i \in 1 .. 1 |-> 0],
      previousTradingAmount                                                   |-> [i \in 1 .. 14 |-> 0],
      upperLimitPrice                                                         |-> [i \in 1 .. 9 |-> 0],
      lowerLimitPrice                                                         |-> [i \in 1 .. 9 |-> 0],
      unfaithfulDisclosure                                                    |-> [i \in 1 .. 1 |-> 0],
      unfaithfulDisclosureDesignatedDate1                                     |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureExpiryDate1                                         |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureDesignatedDate2                                     |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureExpiryDate2                                         |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureDesignatedDate3                                     |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureExpiryDate3                                         |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureDesignatedDate4                                     |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureExpiryDate4                                         |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureDesignatedDate5                                     |-> [i \in 1 .. 8 |-> 0],
      unfaithfulDisclosureExpiryDate5                                         |-> [i \in 1 .. 8 |-> 0],
      investmentWarningYn                                                     |-> [i \in 1 .. 1 |-> 0],
      investmentWarningReasonCode1                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate1                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode2                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate2                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode3                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate3                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode4                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate4                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode5                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate5                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode6                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate6                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode7                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate7                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode8                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate8                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode9                                            |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate9                                       |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode10                                           |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate10                                      |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode11                                           |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate11                                      |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode12                                           |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate12                                      |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode13                                           |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate13                                      |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode14                                           |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate14                                      |-> [i \in 1 .. 8 |-> 0],
      investmentWarningReasonCode15                                           |-> [i \in 1 .. 2 |-> 0],
      investmentWarningDesignationDate15                                      |-> [i \in 1 .. 8 |-> 0],
      filler1                                                                 |-> [i \in 1 .. 1 |-> 0],
      marketCapitalizationScale                                               |-> [i \in 1 .. 1 |-> 0],
      indexBusinessLarge                                                      |-> [i \in 1 .. 2 |-> 0],
      indexBusinessMedium                                                     |-> [i \in 1 .. 2 |-> 0],
      indexBusinessSmall                                                      |-> [i \in 1 .. 3 |-> 0],
      ventureCategory                                                         |-> [i \in 1 .. 1 |-> 0],
      quotationCategory                                                       |-> [i \in 1 .. 1 |-> 0],
      clearOffAllowance                                                       |-> [i \in 1 .. 1 |-> 0],
      marketAlertTypeCode                                                     |-> [i \in 1 .. 2 |-> 0],
      filler130                                                               |-> [i \in 1 .. 130 |-> 0],
      endKeyword                                                              |-> [i \in 1 .. 1 |-> 0] ]

(* K Otc Issue Batch Message at zero, then each field in turn at the values it is checked at *)
CheckedKOtcIssueBatchMessage ==
    { ZeroKOtcIssueBatchMessage }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.issueCode = one] : one \in Sample(12) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.seqNumber = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.shortenCode = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.processDate = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.koreanIssueName = one] : one \in Sample(80) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.shortenEnglishName = one] : one \in Sample(40) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.englishIssuename = one] : one \in Sample(80) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.issueNameshortenKoreanName = one] : one \in Sample(40) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.issueSeqNumber = one] : one \in Sample(5) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.issueType = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.standardIndustryBusinessCode = one] : one \in Sample(7) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.tradingBasisPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.previousClosingPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.previousWeightedAverageStockprice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.issuedSecuritiesNumber = one] : one \in Sample(15) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.parValue = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.accountingClosingMonth = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.accountingClosingType = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.per = one] : one \in Sample(6) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.eps = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.tradingHaltYn = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.tradingHaltReason = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.offType = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.registeredApplicant = one] : one \in Sample(40) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.tradingStartDate = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.liftCategory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.midYearHighestPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.midYearLowestPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.midYearHighestDate = one] : one \in Sample(4) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.midYearLowestDate = one] : one \in Sample(4) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.yearAccumulationTradingQuantity = one] : one \in Sample(17) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.yearAccumulationTradingAmount = one] : one \in Sample(18) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.publicOfferingType = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.publicOfferingPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.sectionType = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.exchangeDelistingHistory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.previousTradingAmount = one] : one \in Sample(14) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.upperLimitPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.lowerLimitPrice = one] : one \in Sample(9) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosure = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureDesignatedDate1 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureExpiryDate1 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureDesignatedDate2 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureExpiryDate2 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureDesignatedDate3 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureExpiryDate3 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureDesignatedDate4 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureExpiryDate4 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureDesignatedDate5 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.unfaithfulDisclosureExpiryDate5 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningYn = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode1 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate1 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode2 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate2 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode3 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate3 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode4 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate4 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode5 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate5 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode6 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate6 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode7 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate7 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode8 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate8 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode9 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate9 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode10 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate10 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode11 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate11 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode12 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate12 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode13 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate13 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode14 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate14 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningReasonCode15 = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.investmentWarningDesignationDate15 = one] : one \in Sample(8) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.marketCapitalizationScale = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.indexBusinessLarge = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.indexBusinessMedium = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.indexBusinessSmall = one] : one \in Sample(3) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.ventureCategory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.quotationCategory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.clearOffAllowance = one] : one \in Sample(1) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.marketAlertTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.filler130 = one] : one \in Sample(130) }
        \cup { [ZeroKOtcIssueBatchMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* K Otc Public Disclosure Batch Message: 1361 bytes                       *)
(***************************************************************************)

KOtcPublicDisclosureBatchMessage ==
    [ isin                               : Sample(12),
      publicInformationIsin              : Sample(6),
      publicInformationTotalPageSeqIndex : Sample(5),
      publicInformationPerPageIsin       : Sample(5),
      publicInformationDate              : Sample(8),
      transmissionDate                   : Sample(8),
      announcementMarketCategory         : Sample(1),
      typeName                           : Sample(40),
      process                            : Sample(1),
      disclosureReason                   : Sample(5),
      koreanEnglishCategory              : Sample(1),
      announcementTitle                  : Sample(264),
      announcementDetail                 : Sample(1000),
      listingStatus                      : Sample(1),
      announcementContentsListedStatus   : Sample(1),
      securityCodeNumber                 : Sample(2),
      endKeyword                         : Sample(1) ]

EncodeKOtcPublicDisclosureBatchMessage(message) ==
    message.isin
        \o message.publicInformationIsin
        \o message.publicInformationTotalPageSeqIndex
        \o message.publicInformationPerPageIsin
        \o message.publicInformationDate
        \o message.transmissionDate
        \o message.announcementMarketCategory
        \o message.typeName
        \o message.process
        \o message.disclosureReason
        \o message.koreanEnglishCategory
        \o message.announcementTitle
        \o message.announcementDetail
        \o message.listingStatus
        \o message.announcementContentsListedStatus
        \o message.securityCodeNumber
        \o message.endKeyword

DecodeKOtcPublicDisclosureBatchMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET publicInformationIsin == ReadBytes(isin.rest, 6) IN IF ~publicInformationIsin.ok THEN Fail ELSE
    LET publicInformationTotalPageSeqIndex == ReadBytes(publicInformationIsin.rest, 5) IN IF ~publicInformationTotalPageSeqIndex.ok THEN Fail ELSE
    LET publicInformationPerPageIsin == ReadBytes(publicInformationTotalPageSeqIndex.rest, 5) IN IF ~publicInformationPerPageIsin.ok THEN Fail ELSE
    LET publicInformationDate == ReadBytes(publicInformationPerPageIsin.rest, 8) IN IF ~publicInformationDate.ok THEN Fail ELSE
    LET transmissionDate == ReadBytes(publicInformationDate.rest, 8) IN IF ~transmissionDate.ok THEN Fail ELSE
    LET announcementMarketCategory == ReadBytes(transmissionDate.rest, 1) IN IF ~announcementMarketCategory.ok THEN Fail ELSE
    LET typeName == ReadBytes(announcementMarketCategory.rest, 40) IN IF ~typeName.ok THEN Fail ELSE
    LET process == ReadBytes(typeName.rest, 1) IN IF ~process.ok THEN Fail ELSE
    LET disclosureReason == ReadBytes(process.rest, 5) IN IF ~disclosureReason.ok THEN Fail ELSE
    LET koreanEnglishCategory == ReadBytes(disclosureReason.rest, 1) IN IF ~koreanEnglishCategory.ok THEN Fail ELSE
    LET announcementTitle == ReadBytes(koreanEnglishCategory.rest, 264) IN IF ~announcementTitle.ok THEN Fail ELSE
    LET announcementDetail == ReadBytes(announcementTitle.rest, 1000) IN IF ~announcementDetail.ok THEN Fail ELSE
    LET listingStatus == ReadBytes(announcementDetail.rest, 1) IN IF ~listingStatus.ok THEN Fail ELSE
    LET announcementContentsListedStatus == ReadBytes(listingStatus.rest, 1) IN IF ~announcementContentsListedStatus.ok THEN Fail ELSE
    LET securityCodeNumber == ReadBytes(announcementContentsListedStatus.rest, 2) IN IF ~securityCodeNumber.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(securityCodeNumber.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                               |-> isin.value,
         publicInformationIsin              |-> publicInformationIsin.value,
         publicInformationTotalPageSeqIndex |-> publicInformationTotalPageSeqIndex.value,
         publicInformationPerPageIsin       |-> publicInformationPerPageIsin.value,
         publicInformationDate              |-> publicInformationDate.value,
         transmissionDate                   |-> transmissionDate.value,
         announcementMarketCategory         |-> announcementMarketCategory.value,
         typeName                           |-> typeName.value,
         process                            |-> process.value,
         disclosureReason                   |-> disclosureReason.value,
         koreanEnglishCategory              |-> koreanEnglishCategory.value,
         announcementTitle                  |-> announcementTitle.value,
         announcementDetail                 |-> announcementDetail.value,
         listingStatus                      |-> listingStatus.value,
         announcementContentsListedStatus   |-> announcementContentsListedStatus.value,
         securityCodeNumber                 |-> securityCodeNumber.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroKOtcPublicDisclosureBatchMessage ==
    [ isin                               |-> [i \in 1 .. 12 |-> 0],
      publicInformationIsin              |-> [i \in 1 .. 6 |-> 0],
      publicInformationTotalPageSeqIndex |-> [i \in 1 .. 5 |-> 0],
      publicInformationPerPageIsin       |-> [i \in 1 .. 5 |-> 0],
      publicInformationDate              |-> [i \in 1 .. 8 |-> 0],
      transmissionDate                   |-> [i \in 1 .. 8 |-> 0],
      announcementMarketCategory         |-> [i \in 1 .. 1 |-> 0],
      typeName                           |-> [i \in 1 .. 40 |-> 0],
      process                            |-> [i \in 1 .. 1 |-> 0],
      disclosureReason                   |-> [i \in 1 .. 5 |-> 0],
      koreanEnglishCategory              |-> [i \in 1 .. 1 |-> 0],
      announcementTitle                  |-> [i \in 1 .. 264 |-> 0],
      announcementDetail                 |-> [i \in 1 .. 1000 |-> 0],
      listingStatus                      |-> [i \in 1 .. 1 |-> 0],
      announcementContentsListedStatus   |-> [i \in 1 .. 1 |-> 0],
      securityCodeNumber                 |-> [i \in 1 .. 2 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* K Otc Public Disclosure Batch Message at zero, then each field in turn at the values it is checked at *)
CheckedKOtcPublicDisclosureBatchMessage ==
    { ZeroKOtcPublicDisclosureBatchMessage }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.publicInformationIsin = one] : one \in Sample(6) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.publicInformationTotalPageSeqIndex = one] : one \in Sample(5) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.publicInformationPerPageIsin = one] : one \in Sample(5) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.publicInformationDate = one] : one \in Sample(8) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.transmissionDate = one] : one \in Sample(8) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.announcementMarketCategory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.typeName = one] : one \in Sample(40) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.process = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.disclosureReason = one] : one \in Sample(5) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.koreanEnglishCategory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.announcementTitle = one] : one \in Sample(264) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.announcementDetail = one] : one \in Sample(1000) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.listingStatus = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.announcementContentsListedStatus = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.securityCodeNumber = one] : one \in Sample(2) }
        \cup { [ZeroKOtcPublicDisclosureBatchMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* K Otc Public Disclosure Message: 1361 bytes                             *)
(***************************************************************************)

KOtcPublicDisclosureMessage ==
    [ isin                               : Sample(12),
      publicInformationIsin              : Sample(6),
      publicInformationTotalPageSeqIndex : Sample(5),
      publicInformationPerPageIsin       : Sample(5),
      publicInformationDate              : Sample(8),
      transmissionDate                   : Sample(8),
      announcementMarketCategory         : Sample(1),
      typeName                           : Sample(40),
      process                            : Sample(1),
      disclosureReason                   : Sample(5),
      koreanEnglishCategory              : Sample(1),
      announcementTitle                  : Sample(264),
      announcementDetail                 : Sample(1000),
      listingStatus                      : Sample(1),
      announcementContentsListedStatus   : Sample(1),
      securityCodeNumber                 : Sample(2),
      endKeyword                         : Sample(1) ]

EncodeKOtcPublicDisclosureMessage(message) ==
    message.isin
        \o message.publicInformationIsin
        \o message.publicInformationTotalPageSeqIndex
        \o message.publicInformationPerPageIsin
        \o message.publicInformationDate
        \o message.transmissionDate
        \o message.announcementMarketCategory
        \o message.typeName
        \o message.process
        \o message.disclosureReason
        \o message.koreanEnglishCategory
        \o message.announcementTitle
        \o message.announcementDetail
        \o message.listingStatus
        \o message.announcementContentsListedStatus
        \o message.securityCodeNumber
        \o message.endKeyword

DecodeKOtcPublicDisclosureMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET publicInformationIsin == ReadBytes(isin.rest, 6) IN IF ~publicInformationIsin.ok THEN Fail ELSE
    LET publicInformationTotalPageSeqIndex == ReadBytes(publicInformationIsin.rest, 5) IN IF ~publicInformationTotalPageSeqIndex.ok THEN Fail ELSE
    LET publicInformationPerPageIsin == ReadBytes(publicInformationTotalPageSeqIndex.rest, 5) IN IF ~publicInformationPerPageIsin.ok THEN Fail ELSE
    LET publicInformationDate == ReadBytes(publicInformationPerPageIsin.rest, 8) IN IF ~publicInformationDate.ok THEN Fail ELSE
    LET transmissionDate == ReadBytes(publicInformationDate.rest, 8) IN IF ~transmissionDate.ok THEN Fail ELSE
    LET announcementMarketCategory == ReadBytes(transmissionDate.rest, 1) IN IF ~announcementMarketCategory.ok THEN Fail ELSE
    LET typeName == ReadBytes(announcementMarketCategory.rest, 40) IN IF ~typeName.ok THEN Fail ELSE
    LET process == ReadBytes(typeName.rest, 1) IN IF ~process.ok THEN Fail ELSE
    LET disclosureReason == ReadBytes(process.rest, 5) IN IF ~disclosureReason.ok THEN Fail ELSE
    LET koreanEnglishCategory == ReadBytes(disclosureReason.rest, 1) IN IF ~koreanEnglishCategory.ok THEN Fail ELSE
    LET announcementTitle == ReadBytes(koreanEnglishCategory.rest, 264) IN IF ~announcementTitle.ok THEN Fail ELSE
    LET announcementDetail == ReadBytes(announcementTitle.rest, 1000) IN IF ~announcementDetail.ok THEN Fail ELSE
    LET listingStatus == ReadBytes(announcementDetail.rest, 1) IN IF ~listingStatus.ok THEN Fail ELSE
    LET announcementContentsListedStatus == ReadBytes(listingStatus.rest, 1) IN IF ~announcementContentsListedStatus.ok THEN Fail ELSE
    LET securityCodeNumber == ReadBytes(announcementContentsListedStatus.rest, 2) IN IF ~securityCodeNumber.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(securityCodeNumber.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                               |-> isin.value,
         publicInformationIsin              |-> publicInformationIsin.value,
         publicInformationTotalPageSeqIndex |-> publicInformationTotalPageSeqIndex.value,
         publicInformationPerPageIsin       |-> publicInformationPerPageIsin.value,
         publicInformationDate              |-> publicInformationDate.value,
         transmissionDate                   |-> transmissionDate.value,
         announcementMarketCategory         |-> announcementMarketCategory.value,
         typeName                           |-> typeName.value,
         process                            |-> process.value,
         disclosureReason                   |-> disclosureReason.value,
         koreanEnglishCategory              |-> koreanEnglishCategory.value,
         announcementTitle                  |-> announcementTitle.value,
         announcementDetail                 |-> announcementDetail.value,
         listingStatus                      |-> listingStatus.value,
         announcementContentsListedStatus   |-> announcementContentsListedStatus.value,
         securityCodeNumber                 |-> securityCodeNumber.value,
         endKeyword                         |-> endKeyword.value ], endKeyword.rest)

ZeroKOtcPublicDisclosureMessage ==
    [ isin                               |-> [i \in 1 .. 12 |-> 0],
      publicInformationIsin              |-> [i \in 1 .. 6 |-> 0],
      publicInformationTotalPageSeqIndex |-> [i \in 1 .. 5 |-> 0],
      publicInformationPerPageIsin       |-> [i \in 1 .. 5 |-> 0],
      publicInformationDate              |-> [i \in 1 .. 8 |-> 0],
      transmissionDate                   |-> [i \in 1 .. 8 |-> 0],
      announcementMarketCategory         |-> [i \in 1 .. 1 |-> 0],
      typeName                           |-> [i \in 1 .. 40 |-> 0],
      process                            |-> [i \in 1 .. 1 |-> 0],
      disclosureReason                   |-> [i \in 1 .. 5 |-> 0],
      koreanEnglishCategory              |-> [i \in 1 .. 1 |-> 0],
      announcementTitle                  |-> [i \in 1 .. 264 |-> 0],
      announcementDetail                 |-> [i \in 1 .. 1000 |-> 0],
      listingStatus                      |-> [i \in 1 .. 1 |-> 0],
      announcementContentsListedStatus   |-> [i \in 1 .. 1 |-> 0],
      securityCodeNumber                 |-> [i \in 1 .. 2 |-> 0],
      endKeyword                         |-> [i \in 1 .. 1 |-> 0] ]

(* K Otc Public Disclosure Message at zero, then each field in turn at the values it is checked at *)
CheckedKOtcPublicDisclosureMessage ==
    { ZeroKOtcPublicDisclosureMessage }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.publicInformationIsin = one] : one \in Sample(6) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.publicInformationTotalPageSeqIndex = one] : one \in Sample(5) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.publicInformationPerPageIsin = one] : one \in Sample(5) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.publicInformationDate = one] : one \in Sample(8) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.transmissionDate = one] : one \in Sample(8) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.announcementMarketCategory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.typeName = one] : one \in Sample(40) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.process = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.disclosureReason = one] : one \in Sample(5) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.koreanEnglishCategory = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.announcementTitle = one] : one \in Sample(264) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.announcementDetail = one] : one \in Sample(1000) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.listingStatus = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.announcementContentsListedStatus = one] : one \in Sample(1) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.securityCodeNumber = one] : one \in Sample(2) }
        \cup { [ZeroKOtcPublicDisclosureMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Otc Bond Traded Info Message: 105 bytes                                 *)
(***************************************************************************)

OtcBondTradedInfoMessage ==
    [ isin                       : Sample(12),
      subcategory                : Sample(2),
      tradingDate                : Sample(8),
      registeredTime             : Sample(6),
      processCategory            : Sample(1),
      registeredNumber           : Sample(8),
      originallyRegisteredNumber : Sample(8),
      tradingTypeCategory        : Sample(1),
      volume                     : Sample(16),
      pretaxUnitPrice            : Sample(8),
      pretaxYield                : Sample(8),
      settlementDateOtc          : Sample(8),
      marketBaseRate             : Sample(8),
      fxCategory                 : Sample(1),
      basedFx                    : Sample(8),
      tradingCategory            : Sample(1),
      endKeyword                 : Sample(1) ]

EncodeOtcBondTradedInfoMessage(message) ==
    message.isin
        \o message.subcategory
        \o message.tradingDate
        \o message.registeredTime
        \o message.processCategory
        \o message.registeredNumber
        \o message.originallyRegisteredNumber
        \o message.tradingTypeCategory
        \o message.volume
        \o message.pretaxUnitPrice
        \o message.pretaxYield
        \o message.settlementDateOtc
        \o message.marketBaseRate
        \o message.fxCategory
        \o message.basedFx
        \o message.tradingCategory
        \o message.endKeyword

DecodeOtcBondTradedInfoMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET subcategory == ReadBytes(isin.rest, 2) IN IF ~subcategory.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(subcategory.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET registeredTime == ReadBytes(tradingDate.rest, 6) IN IF ~registeredTime.ok THEN Fail ELSE
    LET processCategory == ReadBytes(registeredTime.rest, 1) IN IF ~processCategory.ok THEN Fail ELSE
    LET registeredNumber == ReadBytes(processCategory.rest, 8) IN IF ~registeredNumber.ok THEN Fail ELSE
    LET originallyRegisteredNumber == ReadBytes(registeredNumber.rest, 8) IN IF ~originallyRegisteredNumber.ok THEN Fail ELSE
    LET tradingTypeCategory == ReadBytes(originallyRegisteredNumber.rest, 1) IN IF ~tradingTypeCategory.ok THEN Fail ELSE
    LET volume == ReadBytes(tradingTypeCategory.rest, 16) IN IF ~volume.ok THEN Fail ELSE
    LET pretaxUnitPrice == ReadBytes(volume.rest, 8) IN IF ~pretaxUnitPrice.ok THEN Fail ELSE
    LET pretaxYield == ReadBytes(pretaxUnitPrice.rest, 8) IN IF ~pretaxYield.ok THEN Fail ELSE
    LET settlementDateOtc == ReadBytes(pretaxYield.rest, 8) IN IF ~settlementDateOtc.ok THEN Fail ELSE
    LET marketBaseRate == ReadBytes(settlementDateOtc.rest, 8) IN IF ~marketBaseRate.ok THEN Fail ELSE
    LET fxCategory == ReadBytes(marketBaseRate.rest, 1) IN IF ~fxCategory.ok THEN Fail ELSE
    LET basedFx == ReadBytes(fxCategory.rest, 8) IN IF ~basedFx.ok THEN Fail ELSE
    LET tradingCategory == ReadBytes(basedFx.rest, 1) IN IF ~tradingCategory.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(tradingCategory.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                       |-> isin.value,
         subcategory                |-> subcategory.value,
         tradingDate                |-> tradingDate.value,
         registeredTime             |-> registeredTime.value,
         processCategory            |-> processCategory.value,
         registeredNumber           |-> registeredNumber.value,
         originallyRegisteredNumber |-> originallyRegisteredNumber.value,
         tradingTypeCategory        |-> tradingTypeCategory.value,
         volume                     |-> volume.value,
         pretaxUnitPrice            |-> pretaxUnitPrice.value,
         pretaxYield                |-> pretaxYield.value,
         settlementDateOtc          |-> settlementDateOtc.value,
         marketBaseRate             |-> marketBaseRate.value,
         fxCategory                 |-> fxCategory.value,
         basedFx                    |-> basedFx.value,
         tradingCategory            |-> tradingCategory.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroOtcBondTradedInfoMessage ==
    [ isin                       |-> [i \in 1 .. 12 |-> 0],
      subcategory                |-> [i \in 1 .. 2 |-> 0],
      tradingDate                |-> [i \in 1 .. 8 |-> 0],
      registeredTime             |-> [i \in 1 .. 6 |-> 0],
      processCategory            |-> [i \in 1 .. 1 |-> 0],
      registeredNumber           |-> [i \in 1 .. 8 |-> 0],
      originallyRegisteredNumber |-> [i \in 1 .. 8 |-> 0],
      tradingTypeCategory        |-> [i \in 1 .. 1 |-> 0],
      volume                     |-> [i \in 1 .. 16 |-> 0],
      pretaxUnitPrice            |-> [i \in 1 .. 8 |-> 0],
      pretaxYield                |-> [i \in 1 .. 8 |-> 0],
      settlementDateOtc          |-> [i \in 1 .. 8 |-> 0],
      marketBaseRate             |-> [i \in 1 .. 8 |-> 0],
      fxCategory                 |-> [i \in 1 .. 1 |-> 0],
      basedFx                    |-> [i \in 1 .. 8 |-> 0],
      tradingCategory            |-> [i \in 1 .. 1 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Otc Bond Traded Info Message at zero, then each field in turn at the values it is checked at *)
CheckedOtcBondTradedInfoMessage ==
    { ZeroOtcBondTradedInfoMessage }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.subcategory = one] : one \in Sample(2) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.registeredTime = one] : one \in Sample(6) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.processCategory = one] : one \in Sample(1) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.registeredNumber = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.originallyRegisteredNumber = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.tradingTypeCategory = one] : one \in Sample(1) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.volume = one] : one \in Sample(16) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.pretaxUnitPrice = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.pretaxYield = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.settlementDateOtc = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.marketBaseRate = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.fxCategory = one] : one \in Sample(1) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.basedFx = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.tradingCategory = one] : one \in Sample(1) }
        \cup { [ZeroOtcBondTradedInfoMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Otc Bond Trades Per Institution Message: 105 bytes                      *)
(***************************************************************************)

OtcBondTradesPerInstitutionMessage ==
    [ dataProcessCategory         : Sample(1),
      date                        : Sample(8),
      institutionCode             : Sample(4),
      bondTypeCode                : Sample(4),
      askYieldInstitution         : Sample(8),
      askTradingVolumeInstitution : Sample(15),
      askTradingValueInstitution  : Sample(15),
      bidYieldInstitution         : Sample(8),
      bidTradingVolumeInstitution : Sample(15),
      bidTradingValueInstitution  : Sample(15),
      filler11                    : Sample(11),
      endKeyword                  : Sample(1) ]

EncodeOtcBondTradesPerInstitutionMessage(message) ==
    message.dataProcessCategory
        \o message.date
        \o message.institutionCode
        \o message.bondTypeCode
        \o message.askYieldInstitution
        \o message.askTradingVolumeInstitution
        \o message.askTradingValueInstitution
        \o message.bidYieldInstitution
        \o message.bidTradingVolumeInstitution
        \o message.bidTradingValueInstitution
        \o message.filler11
        \o message.endKeyword

DecodeOtcBondTradesPerInstitutionMessage(bytes) ==
    LET dataProcessCategory == ReadBytes(bytes, 1) IN IF ~dataProcessCategory.ok THEN Fail ELSE
    LET date == ReadBytes(dataProcessCategory.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET institutionCode == ReadBytes(date.rest, 4) IN IF ~institutionCode.ok THEN Fail ELSE
    LET bondTypeCode == ReadBytes(institutionCode.rest, 4) IN IF ~bondTypeCode.ok THEN Fail ELSE
    LET askYieldInstitution == ReadBytes(bondTypeCode.rest, 8) IN IF ~askYieldInstitution.ok THEN Fail ELSE
    LET askTradingVolumeInstitution == ReadBytes(askYieldInstitution.rest, 15) IN IF ~askTradingVolumeInstitution.ok THEN Fail ELSE
    LET askTradingValueInstitution == ReadBytes(askTradingVolumeInstitution.rest, 15) IN IF ~askTradingValueInstitution.ok THEN Fail ELSE
    LET bidYieldInstitution == ReadBytes(askTradingValueInstitution.rest, 8) IN IF ~bidYieldInstitution.ok THEN Fail ELSE
    LET bidTradingVolumeInstitution == ReadBytes(bidYieldInstitution.rest, 15) IN IF ~bidTradingVolumeInstitution.ok THEN Fail ELSE
    LET bidTradingValueInstitution == ReadBytes(bidTradingVolumeInstitution.rest, 15) IN IF ~bidTradingValueInstitution.ok THEN Fail ELSE
    LET filler11 == ReadBytes(bidTradingValueInstitution.rest, 11) IN IF ~filler11.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler11.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ dataProcessCategory         |-> dataProcessCategory.value,
         date                        |-> date.value,
         institutionCode             |-> institutionCode.value,
         bondTypeCode                |-> bondTypeCode.value,
         askYieldInstitution         |-> askYieldInstitution.value,
         askTradingVolumeInstitution |-> askTradingVolumeInstitution.value,
         askTradingValueInstitution  |-> askTradingValueInstitution.value,
         bidYieldInstitution         |-> bidYieldInstitution.value,
         bidTradingVolumeInstitution |-> bidTradingVolumeInstitution.value,
         bidTradingValueInstitution  |-> bidTradingValueInstitution.value,
         filler11                    |-> filler11.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroOtcBondTradesPerInstitutionMessage ==
    [ dataProcessCategory         |-> [i \in 1 .. 1 |-> 0],
      date                        |-> [i \in 1 .. 8 |-> 0],
      institutionCode             |-> [i \in 1 .. 4 |-> 0],
      bondTypeCode                |-> [i \in 1 .. 4 |-> 0],
      askYieldInstitution         |-> [i \in 1 .. 8 |-> 0],
      askTradingVolumeInstitution |-> [i \in 1 .. 15 |-> 0],
      askTradingValueInstitution  |-> [i \in 1 .. 15 |-> 0],
      bidYieldInstitution         |-> [i \in 1 .. 8 |-> 0],
      bidTradingVolumeInstitution |-> [i \in 1 .. 15 |-> 0],
      bidTradingValueInstitution  |-> [i \in 1 .. 15 |-> 0],
      filler11                    |-> [i \in 1 .. 11 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Otc Bond Trades Per Institution Message at zero, then each field in turn at the values it is checked at *)
CheckedOtcBondTradesPerInstitutionMessage ==
    { ZeroOtcBondTradesPerInstitutionMessage }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.dataProcessCategory = one] : one \in Sample(1) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.institutionCode = one] : one \in Sample(4) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.bondTypeCode = one] : one \in Sample(4) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.askYieldInstitution = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.askTradingVolumeInstitution = one] : one \in Sample(15) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.askTradingValueInstitution = one] : one \in Sample(15) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.bidYieldInstitution = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.bidTradingVolumeInstitution = one] : one \in Sample(15) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.bidTradingValueInstitution = one] : one \in Sample(15) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.filler11 = one] : one \in Sample(11) }
        \cup { [ZeroOtcBondTradesPerInstitutionMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Otc Bond Types Per Investor Message: 135 bytes                          *)
(***************************************************************************)

OtcBondTypesPerInvestorMessage ==
    [ isin                     : Sample(12),
      sequenceNumber           : Sample(8),
      tradingDate              : Sample(8),
      investorCategory         : Sample(4),
      askYieldInvestor         : Sample(10),
      bidYieldInvestor         : Sample(10),
      askTradingVolumeInvestor : Sample(20),
      bidTradingVolumeInvestor : Sample(20),
      askTradingValueInvestor  : Sample(20),
      bidTradingValueInvestor  : Sample(20),
      filler2                  : Sample(2),
      endKeyword               : Sample(1) ]

EncodeOtcBondTypesPerInvestorMessage(message) ==
    message.isin
        \o message.sequenceNumber
        \o message.tradingDate
        \o message.investorCategory
        \o message.askYieldInvestor
        \o message.bidYieldInvestor
        \o message.askTradingVolumeInvestor
        \o message.bidTradingVolumeInvestor
        \o message.askTradingValueInvestor
        \o message.bidTradingValueInvestor
        \o message.filler2
        \o message.endKeyword

DecodeOtcBondTypesPerInvestorMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(isin.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(sequenceNumber.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET investorCategory == ReadBytes(tradingDate.rest, 4) IN IF ~investorCategory.ok THEN Fail ELSE
    LET askYieldInvestor == ReadBytes(investorCategory.rest, 10) IN IF ~askYieldInvestor.ok THEN Fail ELSE
    LET bidYieldInvestor == ReadBytes(askYieldInvestor.rest, 10) IN IF ~bidYieldInvestor.ok THEN Fail ELSE
    LET askTradingVolumeInvestor == ReadBytes(bidYieldInvestor.rest, 20) IN IF ~askTradingVolumeInvestor.ok THEN Fail ELSE
    LET bidTradingVolumeInvestor == ReadBytes(askTradingVolumeInvestor.rest, 20) IN IF ~bidTradingVolumeInvestor.ok THEN Fail ELSE
    LET askTradingValueInvestor == ReadBytes(bidTradingVolumeInvestor.rest, 20) IN IF ~askTradingValueInvestor.ok THEN Fail ELSE
    LET bidTradingValueInvestor == ReadBytes(askTradingValueInvestor.rest, 20) IN IF ~bidTradingValueInvestor.ok THEN Fail ELSE
    LET filler2 == ReadBytes(bidTradingValueInvestor.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler2.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                     |-> isin.value,
         sequenceNumber           |-> sequenceNumber.value,
         tradingDate              |-> tradingDate.value,
         investorCategory         |-> investorCategory.value,
         askYieldInvestor         |-> askYieldInvestor.value,
         bidYieldInvestor         |-> bidYieldInvestor.value,
         askTradingVolumeInvestor |-> askTradingVolumeInvestor.value,
         bidTradingVolumeInvestor |-> bidTradingVolumeInvestor.value,
         askTradingValueInvestor  |-> askTradingValueInvestor.value,
         bidTradingValueInvestor  |-> bidTradingValueInvestor.value,
         filler2                  |-> filler2.value,
         endKeyword               |-> endKeyword.value ], endKeyword.rest)

ZeroOtcBondTypesPerInvestorMessage ==
    [ isin                     |-> [i \in 1 .. 12 |-> 0],
      sequenceNumber           |-> [i \in 1 .. 8 |-> 0],
      tradingDate              |-> [i \in 1 .. 8 |-> 0],
      investorCategory         |-> [i \in 1 .. 4 |-> 0],
      askYieldInvestor         |-> [i \in 1 .. 10 |-> 0],
      bidYieldInvestor         |-> [i \in 1 .. 10 |-> 0],
      askTradingVolumeInvestor |-> [i \in 1 .. 20 |-> 0],
      bidTradingVolumeInvestor |-> [i \in 1 .. 20 |-> 0],
      askTradingValueInvestor  |-> [i \in 1 .. 20 |-> 0],
      bidTradingValueInvestor  |-> [i \in 1 .. 20 |-> 0],
      filler2                  |-> [i \in 1 .. 2 |-> 0],
      endKeyword               |-> [i \in 1 .. 1 |-> 0] ]

(* Otc Bond Types Per Investor Message at zero, then each field in turn at the values it is checked at *)
CheckedOtcBondTypesPerInvestorMessage ==
    { ZeroOtcBondTypesPerInvestorMessage }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.investorCategory = one] : one \in Sample(4) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.askYieldInvestor = one] : one \in Sample(10) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.bidYieldInvestor = one] : one \in Sample(10) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.askTradingVolumeInvestor = one] : one \in Sample(20) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.bidTradingVolumeInvestor = one] : one \in Sample(20) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.askTradingValueInvestor = one] : one \in Sample(20) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.bidTradingValueInvestor = one] : one \in Sample(20) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroOtcBondTypesPerInvestorMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* K Bond Message: 145 bytes                                               *)
(***************************************************************************)

KBondMessage ==
    [ isin                      : Sample(12),
      dataSmallCategory         : Sample(2),
      dataSourceType            : Sample(1),
      sequenceNumber            : Sample(8),
      originalSequenceNumber    : Sample(8),
      replacementType           : Sample(1),
      previousIsinOfReplacement : Sample(8),
      inputDate                 : Sample(8),
      quotesOfferTime           : Sample(6),
      bondTypeName              : Sample(40),
      changeCategory            : Sample(1),
      marketDataType            : Sample(1),
      profitRateQuotesTrading   : Sample(8),
      priceQuotesTrading        : Sample(8),
      contractCategory          : Sample(1),
      quotesAmount              : Sample(16),
      contractDate              : Sample(2),
      settlementDateKBond       : Sample(2),
      filler11                  : Sample(11),
      endKeyword                : Sample(1) ]

EncodeKBondMessage(message) ==
    message.isin
        \o message.dataSmallCategory
        \o message.dataSourceType
        \o message.sequenceNumber
        \o message.originalSequenceNumber
        \o message.replacementType
        \o message.previousIsinOfReplacement
        \o message.inputDate
        \o message.quotesOfferTime
        \o message.bondTypeName
        \o message.changeCategory
        \o message.marketDataType
        \o message.profitRateQuotesTrading
        \o message.priceQuotesTrading
        \o message.contractCategory
        \o message.quotesAmount
        \o message.contractDate
        \o message.settlementDateKBond
        \o message.filler11
        \o message.endKeyword

DecodeKBondMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSmallCategory == ReadBytes(isin.rest, 2) IN IF ~dataSmallCategory.ok THEN Fail ELSE
    LET dataSourceType == ReadBytes(dataSmallCategory.rest, 1) IN IF ~dataSourceType.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(dataSourceType.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET originalSequenceNumber == ReadBytes(sequenceNumber.rest, 8) IN IF ~originalSequenceNumber.ok THEN Fail ELSE
    LET replacementType == ReadBytes(originalSequenceNumber.rest, 1) IN IF ~replacementType.ok THEN Fail ELSE
    LET previousIsinOfReplacement == ReadBytes(replacementType.rest, 8) IN IF ~previousIsinOfReplacement.ok THEN Fail ELSE
    LET inputDate == ReadBytes(previousIsinOfReplacement.rest, 8) IN IF ~inputDate.ok THEN Fail ELSE
    LET quotesOfferTime == ReadBytes(inputDate.rest, 6) IN IF ~quotesOfferTime.ok THEN Fail ELSE
    LET bondTypeName == ReadBytes(quotesOfferTime.rest, 40) IN IF ~bondTypeName.ok THEN Fail ELSE
    LET changeCategory == ReadBytes(bondTypeName.rest, 1) IN IF ~changeCategory.ok THEN Fail ELSE
    LET marketDataType == ReadBytes(changeCategory.rest, 1) IN IF ~marketDataType.ok THEN Fail ELSE
    LET profitRateQuotesTrading == ReadBytes(marketDataType.rest, 8) IN IF ~profitRateQuotesTrading.ok THEN Fail ELSE
    LET priceQuotesTrading == ReadBytes(profitRateQuotesTrading.rest, 8) IN IF ~priceQuotesTrading.ok THEN Fail ELSE
    LET contractCategory == ReadBytes(priceQuotesTrading.rest, 1) IN IF ~contractCategory.ok THEN Fail ELSE
    LET quotesAmount == ReadBytes(contractCategory.rest, 16) IN IF ~quotesAmount.ok THEN Fail ELSE
    LET contractDate == ReadBytes(quotesAmount.rest, 2) IN IF ~contractDate.ok THEN Fail ELSE
    LET settlementDateKBond == ReadBytes(contractDate.rest, 2) IN IF ~settlementDateKBond.ok THEN Fail ELSE
    LET filler11 == ReadBytes(settlementDateKBond.rest, 11) IN IF ~filler11.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler11.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                      |-> isin.value,
         dataSmallCategory         |-> dataSmallCategory.value,
         dataSourceType            |-> dataSourceType.value,
         sequenceNumber            |-> sequenceNumber.value,
         originalSequenceNumber    |-> originalSequenceNumber.value,
         replacementType           |-> replacementType.value,
         previousIsinOfReplacement |-> previousIsinOfReplacement.value,
         inputDate                 |-> inputDate.value,
         quotesOfferTime           |-> quotesOfferTime.value,
         bondTypeName              |-> bondTypeName.value,
         changeCategory            |-> changeCategory.value,
         marketDataType            |-> marketDataType.value,
         profitRateQuotesTrading   |-> profitRateQuotesTrading.value,
         priceQuotesTrading        |-> priceQuotesTrading.value,
         contractCategory          |-> contractCategory.value,
         quotesAmount              |-> quotesAmount.value,
         contractDate              |-> contractDate.value,
         settlementDateKBond       |-> settlementDateKBond.value,
         filler11                  |-> filler11.value,
         endKeyword                |-> endKeyword.value ], endKeyword.rest)

ZeroKBondMessage ==
    [ isin                      |-> [i \in 1 .. 12 |-> 0],
      dataSmallCategory         |-> [i \in 1 .. 2 |-> 0],
      dataSourceType            |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber            |-> [i \in 1 .. 8 |-> 0],
      originalSequenceNumber    |-> [i \in 1 .. 8 |-> 0],
      replacementType           |-> [i \in 1 .. 1 |-> 0],
      previousIsinOfReplacement |-> [i \in 1 .. 8 |-> 0],
      inputDate                 |-> [i \in 1 .. 8 |-> 0],
      quotesOfferTime           |-> [i \in 1 .. 6 |-> 0],
      bondTypeName              |-> [i \in 1 .. 40 |-> 0],
      changeCategory            |-> [i \in 1 .. 1 |-> 0],
      marketDataType            |-> [i \in 1 .. 1 |-> 0],
      profitRateQuotesTrading   |-> [i \in 1 .. 8 |-> 0],
      priceQuotesTrading        |-> [i \in 1 .. 8 |-> 0],
      contractCategory          |-> [i \in 1 .. 1 |-> 0],
      quotesAmount              |-> [i \in 1 .. 16 |-> 0],
      contractDate              |-> [i \in 1 .. 2 |-> 0],
      settlementDateKBond       |-> [i \in 1 .. 2 |-> 0],
      filler11                  |-> [i \in 1 .. 11 |-> 0],
      endKeyword                |-> [i \in 1 .. 1 |-> 0] ]

(* K Bond Message at zero, then each field in turn at the values it is checked at *)
CheckedKBondMessage ==
    { ZeroKBondMessage }
        \cup { [ZeroKBondMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroKBondMessage EXCEPT !.dataSmallCategory = one] : one \in Sample(2) }
        \cup { [ZeroKBondMessage EXCEPT !.dataSourceType = one] : one \in Sample(1) }
        \cup { [ZeroKBondMessage EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroKBondMessage EXCEPT !.originalSequenceNumber = one] : one \in Sample(8) }
        \cup { [ZeroKBondMessage EXCEPT !.replacementType = one] : one \in Sample(1) }
        \cup { [ZeroKBondMessage EXCEPT !.previousIsinOfReplacement = one] : one \in Sample(8) }
        \cup { [ZeroKBondMessage EXCEPT !.inputDate = one] : one \in Sample(8) }
        \cup { [ZeroKBondMessage EXCEPT !.quotesOfferTime = one] : one \in Sample(6) }
        \cup { [ZeroKBondMessage EXCEPT !.bondTypeName = one] : one \in Sample(40) }
        \cup { [ZeroKBondMessage EXCEPT !.changeCategory = one] : one \in Sample(1) }
        \cup { [ZeroKBondMessage EXCEPT !.marketDataType = one] : one \in Sample(1) }
        \cup { [ZeroKBondMessage EXCEPT !.profitRateQuotesTrading = one] : one \in Sample(8) }
        \cup { [ZeroKBondMessage EXCEPT !.priceQuotesTrading = one] : one \in Sample(8) }
        \cup { [ZeroKBondMessage EXCEPT !.contractCategory = one] : one \in Sample(1) }
        \cup { [ZeroKBondMessage EXCEPT !.quotesAmount = one] : one \in Sample(16) }
        \cup { [ZeroKBondMessage EXCEPT !.contractDate = one] : one \in Sample(2) }
        \cup { [ZeroKBondMessage EXCEPT !.settlementDateKBond = one] : one \in Sample(2) }
        \cup { [ZeroKBondMessage EXCEPT !.filler11 = one] : one \in Sample(11) }
        \cup { [ZeroKBondMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Otc Bond Final Quotes Yield Message: 495 bytes                          *)
(***************************************************************************)

OtcBondFinalQuotesYieldMessage ==
    [ filler12               : Sample(12),
      subcategory            : Sample(2),
      disclosureDate         : Sample(8),
      disclosedTime          : Sample(6),
      processCategory        : Sample(1),
      entryNumber            : Sample(4),
      disclosureTypeCategory : Sample(2),
      disclosureIssueCode    : Sample(4),
      yield                  : Sample(9),
      filler446              : Sample(446),
      endKeyword             : Sample(1) ]

EncodeOtcBondFinalQuotesYieldMessage(message) ==
    message.filler12
        \o message.subcategory
        \o message.disclosureDate
        \o message.disclosedTime
        \o message.processCategory
        \o message.entryNumber
        \o message.disclosureTypeCategory
        \o message.disclosureIssueCode
        \o message.yield
        \o message.filler446
        \o message.endKeyword

DecodeOtcBondFinalQuotesYieldMessage(bytes) ==
    LET filler12 == ReadBytes(bytes, 12) IN IF ~filler12.ok THEN Fail ELSE
    LET subcategory == ReadBytes(filler12.rest, 2) IN IF ~subcategory.ok THEN Fail ELSE
    LET disclosureDate == ReadBytes(subcategory.rest, 8) IN IF ~disclosureDate.ok THEN Fail ELSE
    LET disclosedTime == ReadBytes(disclosureDate.rest, 6) IN IF ~disclosedTime.ok THEN Fail ELSE
    LET processCategory == ReadBytes(disclosedTime.rest, 1) IN IF ~processCategory.ok THEN Fail ELSE
    LET entryNumber == ReadBytes(processCategory.rest, 4) IN IF ~entryNumber.ok THEN Fail ELSE
    LET disclosureTypeCategory == ReadBytes(entryNumber.rest, 2) IN IF ~disclosureTypeCategory.ok THEN Fail ELSE
    LET disclosureIssueCode == ReadBytes(disclosureTypeCategory.rest, 4) IN IF ~disclosureIssueCode.ok THEN Fail ELSE
    LET yield == ReadBytes(disclosureIssueCode.rest, 9) IN IF ~yield.ok THEN Fail ELSE
    LET filler446 == ReadBytes(yield.rest, 446) IN IF ~filler446.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler446.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ filler12               |-> filler12.value,
         subcategory            |-> subcategory.value,
         disclosureDate         |-> disclosureDate.value,
         disclosedTime          |-> disclosedTime.value,
         processCategory        |-> processCategory.value,
         entryNumber            |-> entryNumber.value,
         disclosureTypeCategory |-> disclosureTypeCategory.value,
         disclosureIssueCode    |-> disclosureIssueCode.value,
         yield                  |-> yield.value,
         filler446              |-> filler446.value,
         endKeyword             |-> endKeyword.value ], endKeyword.rest)

ZeroOtcBondFinalQuotesYieldMessage ==
    [ filler12               |-> [i \in 1 .. 12 |-> 0],
      subcategory            |-> [i \in 1 .. 2 |-> 0],
      disclosureDate         |-> [i \in 1 .. 8 |-> 0],
      disclosedTime          |-> [i \in 1 .. 6 |-> 0],
      processCategory        |-> [i \in 1 .. 1 |-> 0],
      entryNumber            |-> [i \in 1 .. 4 |-> 0],
      disclosureTypeCategory |-> [i \in 1 .. 2 |-> 0],
      disclosureIssueCode    |-> [i \in 1 .. 4 |-> 0],
      yield                  |-> [i \in 1 .. 9 |-> 0],
      filler446              |-> [i \in 1 .. 446 |-> 0],
      endKeyword             |-> [i \in 1 .. 1 |-> 0] ]

(* Otc Bond Final Quotes Yield Message at zero, then each field in turn at the values it is checked at *)
CheckedOtcBondFinalQuotesYieldMessage ==
    { ZeroOtcBondFinalQuotesYieldMessage }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.filler12 = one] : one \in Sample(12) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.subcategory = one] : one \in Sample(2) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.disclosureDate = one] : one \in Sample(8) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.disclosedTime = one] : one \in Sample(6) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.processCategory = one] : one \in Sample(1) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.entryNumber = one] : one \in Sample(4) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.disclosureTypeCategory = one] : one \in Sample(2) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.disclosureIssueCode = one] : one \in Sample(4) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.yield = one] : one \in Sample(9) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.filler446 = one] : one \in Sample(446) }
        \cup { [ZeroOtcBondFinalQuotesYieldMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Mkf Index Message: 72 bytes                                             *)
(***************************************************************************)

MkfIndexMessage ==
    [ indexId           : Sample(6),
      isin              : Sample(12),
      time              : Sample(6),
      index             : Sample(9),
      sign              : Sample(1),
      comparison        : Sample(9),
      tradingVolumeLong : Sample(12),
      tradingValue      : Sample(12),
      filler4           : Sample(4),
      endKeyword        : Sample(1) ]

EncodeMkfIndexMessage(message) ==
    message.indexId
        \o message.isin
        \o message.time
        \o message.index
        \o message.sign
        \o message.comparison
        \o message.tradingVolumeLong
        \o message.tradingValue
        \o message.filler4
        \o message.endKeyword

DecodeMkfIndexMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isin == ReadBytes(indexId.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET time == ReadBytes(isin.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET index == ReadBytes(time.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET sign == ReadBytes(index.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    LET comparison == ReadBytes(sign.rest, 9) IN IF ~comparison.ok THEN Fail ELSE
    LET tradingVolumeLong == ReadBytes(comparison.rest, 12) IN IF ~tradingVolumeLong.ok THEN Fail ELSE
    LET tradingValue == ReadBytes(tradingVolumeLong.rest, 12) IN IF ~tradingValue.ok THEN Fail ELSE
    LET filler4 == ReadBytes(tradingValue.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId           |-> indexId.value,
         isin              |-> isin.value,
         time              |-> time.value,
         index             |-> index.value,
         sign              |-> sign.value,
         comparison        |-> comparison.value,
         tradingVolumeLong |-> tradingVolumeLong.value,
         tradingValue      |-> tradingValue.value,
         filler4           |-> filler4.value,
         endKeyword        |-> endKeyword.value ], endKeyword.rest)

ZeroMkfIndexMessage ==
    [ indexId           |-> [i \in 1 .. 6 |-> 0],
      isin              |-> [i \in 1 .. 12 |-> 0],
      time              |-> [i \in 1 .. 6 |-> 0],
      index             |-> [i \in 1 .. 9 |-> 0],
      sign              |-> [i \in 1 .. 1 |-> 0],
      comparison        |-> [i \in 1 .. 9 |-> 0],
      tradingVolumeLong |-> [i \in 1 .. 12 |-> 0],
      tradingValue      |-> [i \in 1 .. 12 |-> 0],
      filler4           |-> [i \in 1 .. 4 |-> 0],
      endKeyword        |-> [i \in 1 .. 1 |-> 0] ]

(* Mkf Index Message at zero, then each field in turn at the values it is checked at *)
CheckedMkfIndexMessage ==
    { ZeroMkfIndexMessage }
        \cup { [ZeroMkfIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.sign = one] : one \in Sample(1) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.comparison = one] : one \in Sample(9) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.tradingVolumeLong = one] : one \in Sample(12) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.tradingValue = one] : one \in Sample(12) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroMkfIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Mkf Index Jpy Message: 72 bytes                                         *)
(***************************************************************************)

MkfIndexJpyMessage ==
    [ indexId           : Sample(6),
      isin              : Sample(12),
      time              : Sample(6),
      index             : Sample(9),
      sign              : Sample(1),
      comparison        : Sample(9),
      tradingVolumeLong : Sample(12),
      tradingValue      : Sample(12),
      filler4           : Sample(4),
      endKeyword        : Sample(1) ]

EncodeMkfIndexJpyMessage(message) ==
    message.indexId
        \o message.isin
        \o message.time
        \o message.index
        \o message.sign
        \o message.comparison
        \o message.tradingVolumeLong
        \o message.tradingValue
        \o message.filler4
        \o message.endKeyword

DecodeMkfIndexJpyMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isin == ReadBytes(indexId.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET time == ReadBytes(isin.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET index == ReadBytes(time.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET sign == ReadBytes(index.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    LET comparison == ReadBytes(sign.rest, 9) IN IF ~comparison.ok THEN Fail ELSE
    LET tradingVolumeLong == ReadBytes(comparison.rest, 12) IN IF ~tradingVolumeLong.ok THEN Fail ELSE
    LET tradingValue == ReadBytes(tradingVolumeLong.rest, 12) IN IF ~tradingValue.ok THEN Fail ELSE
    LET filler4 == ReadBytes(tradingValue.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId           |-> indexId.value,
         isin              |-> isin.value,
         time              |-> time.value,
         index             |-> index.value,
         sign              |-> sign.value,
         comparison        |-> comparison.value,
         tradingVolumeLong |-> tradingVolumeLong.value,
         tradingValue      |-> tradingValue.value,
         filler4           |-> filler4.value,
         endKeyword        |-> endKeyword.value ], endKeyword.rest)

ZeroMkfIndexJpyMessage ==
    [ indexId           |-> [i \in 1 .. 6 |-> 0],
      isin              |-> [i \in 1 .. 12 |-> 0],
      time              |-> [i \in 1 .. 6 |-> 0],
      index             |-> [i \in 1 .. 9 |-> 0],
      sign              |-> [i \in 1 .. 1 |-> 0],
      comparison        |-> [i \in 1 .. 9 |-> 0],
      tradingVolumeLong |-> [i \in 1 .. 12 |-> 0],
      tradingValue      |-> [i \in 1 .. 12 |-> 0],
      filler4           |-> [i \in 1 .. 4 |-> 0],
      endKeyword        |-> [i \in 1 .. 1 |-> 0] ]

(* Mkf Index Jpy Message at zero, then each field in turn at the values it is checked at *)
CheckedMkfIndexJpyMessage ==
    { ZeroMkfIndexJpyMessage }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.sign = one] : one \in Sample(1) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.comparison = one] : one \in Sample(9) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.tradingVolumeLong = one] : one \in Sample(12) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.tradingValue = one] : one \in Sample(12) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroMkfIndexJpyMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Wisefn Index Message: 72 bytes                                          *)
(***************************************************************************)

WisefnIndexMessage ==
    [ indexId           : Sample(6),
      isin              : Sample(12),
      time              : Sample(6),
      index             : Sample(9),
      sign              : Sample(1),
      comparison        : Sample(9),
      tradingVolumeLong : Sample(12),
      tradingValue      : Sample(12),
      filler4           : Sample(4),
      endKeyword        : Sample(1) ]

EncodeWisefnIndexMessage(message) ==
    message.indexId
        \o message.isin
        \o message.time
        \o message.index
        \o message.sign
        \o message.comparison
        \o message.tradingVolumeLong
        \o message.tradingValue
        \o message.filler4
        \o message.endKeyword

DecodeWisefnIndexMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isin == ReadBytes(indexId.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET time == ReadBytes(isin.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET index == ReadBytes(time.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET sign == ReadBytes(index.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    LET comparison == ReadBytes(sign.rest, 9) IN IF ~comparison.ok THEN Fail ELSE
    LET tradingVolumeLong == ReadBytes(comparison.rest, 12) IN IF ~tradingVolumeLong.ok THEN Fail ELSE
    LET tradingValue == ReadBytes(tradingVolumeLong.rest, 12) IN IF ~tradingValue.ok THEN Fail ELSE
    LET filler4 == ReadBytes(tradingValue.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId           |-> indexId.value,
         isin              |-> isin.value,
         time              |-> time.value,
         index             |-> index.value,
         sign              |-> sign.value,
         comparison        |-> comparison.value,
         tradingVolumeLong |-> tradingVolumeLong.value,
         tradingValue      |-> tradingValue.value,
         filler4           |-> filler4.value,
         endKeyword        |-> endKeyword.value ], endKeyword.rest)

ZeroWisefnIndexMessage ==
    [ indexId           |-> [i \in 1 .. 6 |-> 0],
      isin              |-> [i \in 1 .. 12 |-> 0],
      time              |-> [i \in 1 .. 6 |-> 0],
      index             |-> [i \in 1 .. 9 |-> 0],
      sign              |-> [i \in 1 .. 1 |-> 0],
      comparison        |-> [i \in 1 .. 9 |-> 0],
      tradingVolumeLong |-> [i \in 1 .. 12 |-> 0],
      tradingValue      |-> [i \in 1 .. 12 |-> 0],
      filler4           |-> [i \in 1 .. 4 |-> 0],
      endKeyword        |-> [i \in 1 .. 1 |-> 0] ]

(* Wisefn Index Message at zero, then each field in turn at the values it is checked at *)
CheckedWisefnIndexMessage ==
    { ZeroWisefnIndexMessage }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.sign = one] : one \in Sample(1) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.comparison = one] : one \in Sample(9) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.tradingVolumeLong = one] : one \in Sample(12) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.tradingValue = one] : one \in Sample(12) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroWisefnIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Kis Index Message: 72 bytes                                             *)
(***************************************************************************)

KisIndexMessage ==
    [ indexId           : Sample(6),
      isin              : Sample(12),
      time              : Sample(6),
      index             : Sample(9),
      sign              : Sample(1),
      comparison        : Sample(9),
      tradingVolumeLong : Sample(12),
      tradingValue      : Sample(12),
      filler4           : Sample(4),
      endKeyword        : Sample(1) ]

EncodeKisIndexMessage(message) ==
    message.indexId
        \o message.isin
        \o message.time
        \o message.index
        \o message.sign
        \o message.comparison
        \o message.tradingVolumeLong
        \o message.tradingValue
        \o message.filler4
        \o message.endKeyword

DecodeKisIndexMessage(bytes) ==
    LET indexId == ReadBytes(bytes, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET isin == ReadBytes(indexId.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET time == ReadBytes(isin.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET index == ReadBytes(time.rest, 9) IN IF ~index.ok THEN Fail ELSE
    LET sign == ReadBytes(index.rest, 1) IN IF ~sign.ok THEN Fail ELSE
    LET comparison == ReadBytes(sign.rest, 9) IN IF ~comparison.ok THEN Fail ELSE
    LET tradingVolumeLong == ReadBytes(comparison.rest, 12) IN IF ~tradingVolumeLong.ok THEN Fail ELSE
    LET tradingValue == ReadBytes(tradingVolumeLong.rest, 12) IN IF ~tradingValue.ok THEN Fail ELSE
    LET filler4 == ReadBytes(tradingValue.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ indexId           |-> indexId.value,
         isin              |-> isin.value,
         time              |-> time.value,
         index             |-> index.value,
         sign              |-> sign.value,
         comparison        |-> comparison.value,
         tradingVolumeLong |-> tradingVolumeLong.value,
         tradingValue      |-> tradingValue.value,
         filler4           |-> filler4.value,
         endKeyword        |-> endKeyword.value ], endKeyword.rest)

ZeroKisIndexMessage ==
    [ indexId           |-> [i \in 1 .. 6 |-> 0],
      isin              |-> [i \in 1 .. 12 |-> 0],
      time              |-> [i \in 1 .. 6 |-> 0],
      index             |-> [i \in 1 .. 9 |-> 0],
      sign              |-> [i \in 1 .. 1 |-> 0],
      comparison        |-> [i \in 1 .. 9 |-> 0],
      tradingVolumeLong |-> [i \in 1 .. 12 |-> 0],
      tradingValue      |-> [i \in 1 .. 12 |-> 0],
      filler4           |-> [i \in 1 .. 4 |-> 0],
      endKeyword        |-> [i \in 1 .. 1 |-> 0] ]

(* Kis Index Message at zero, then each field in turn at the values it is checked at *)
CheckedKisIndexMessage ==
    { ZeroKisIndexMessage }
        \cup { [ZeroKisIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroKisIndexMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroKisIndexMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroKisIndexMessage EXCEPT !.index = one] : one \in Sample(9) }
        \cup { [ZeroKisIndexMessage EXCEPT !.sign = one] : one \in Sample(1) }
        \cup { [ZeroKisIndexMessage EXCEPT !.comparison = one] : one \in Sample(9) }
        \cup { [ZeroKisIndexMessage EXCEPT !.tradingVolumeLong = one] : one \in Sample(12) }
        \cup { [ZeroKisIndexMessage EXCEPT !.tradingValue = one] : one \in Sample(12) }
        \cup { [ZeroKisIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroKisIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Mkf Bond Index Message: 109 bytes                                       *)
(***************************************************************************)

MkfBondIndexMessage ==
    [ filler4                 : Sample(4),
      indexId                 : Sample(6),
      standardDate            : Sample(8),
      standardTime            : Sample(6),
      totalProfitIndex        : Sample(10),
      cleanPriceIndex         : Sample(10),
      marketPriceIndex        : Sample(10),
      callReInvestmentIndex   : Sample(10),
      zeroReInvestmentIndex   : Sample(10),
      futuresBasisPrice       : Sample(9),
      averageDurationNullable : Sample(6),
      averageConvexity        : Sample(6),
      averageYtm              : Sample(6),
      averageForwardYtm       : Sample(6),
      filler1                 : Sample(1),
      endKeyword              : Sample(1) ]

EncodeMkfBondIndexMessage(message) ==
    message.filler4
        \o message.indexId
        \o message.standardDate
        \o message.standardTime
        \o message.totalProfitIndex
        \o message.cleanPriceIndex
        \o message.marketPriceIndex
        \o message.callReInvestmentIndex
        \o message.zeroReInvestmentIndex
        \o message.futuresBasisPrice
        \o message.averageDurationNullable
        \o message.averageConvexity
        \o message.averageYtm
        \o message.averageForwardYtm
        \o message.filler1
        \o message.endKeyword

DecodeMkfBondIndexMessage(bytes) ==
    LET filler4 == ReadBytes(bytes, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET indexId == ReadBytes(filler4.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET standardDate == ReadBytes(indexId.rest, 8) IN IF ~standardDate.ok THEN Fail ELSE
    LET standardTime == ReadBytes(standardDate.rest, 6) IN IF ~standardTime.ok THEN Fail ELSE
    LET totalProfitIndex == ReadBytes(standardTime.rest, 10) IN IF ~totalProfitIndex.ok THEN Fail ELSE
    LET cleanPriceIndex == ReadBytes(totalProfitIndex.rest, 10) IN IF ~cleanPriceIndex.ok THEN Fail ELSE
    LET marketPriceIndex == ReadBytes(cleanPriceIndex.rest, 10) IN IF ~marketPriceIndex.ok THEN Fail ELSE
    LET callReInvestmentIndex == ReadBytes(marketPriceIndex.rest, 10) IN IF ~callReInvestmentIndex.ok THEN Fail ELSE
    LET zeroReInvestmentIndex == ReadBytes(callReInvestmentIndex.rest, 10) IN IF ~zeroReInvestmentIndex.ok THEN Fail ELSE
    LET futuresBasisPrice == ReadBytes(zeroReInvestmentIndex.rest, 9) IN IF ~futuresBasisPrice.ok THEN Fail ELSE
    LET averageDurationNullable == ReadBytes(futuresBasisPrice.rest, 6) IN IF ~averageDurationNullable.ok THEN Fail ELSE
    LET averageConvexity == ReadBytes(averageDurationNullable.rest, 6) IN IF ~averageConvexity.ok THEN Fail ELSE
    LET averageYtm == ReadBytes(averageConvexity.rest, 6) IN IF ~averageYtm.ok THEN Fail ELSE
    LET averageForwardYtm == ReadBytes(averageYtm.rest, 6) IN IF ~averageForwardYtm.ok THEN Fail ELSE
    LET filler1 == ReadBytes(averageForwardYtm.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler1.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ filler4                 |-> filler4.value,
         indexId                 |-> indexId.value,
         standardDate            |-> standardDate.value,
         standardTime            |-> standardTime.value,
         totalProfitIndex        |-> totalProfitIndex.value,
         cleanPriceIndex         |-> cleanPriceIndex.value,
         marketPriceIndex        |-> marketPriceIndex.value,
         callReInvestmentIndex   |-> callReInvestmentIndex.value,
         zeroReInvestmentIndex   |-> zeroReInvestmentIndex.value,
         futuresBasisPrice       |-> futuresBasisPrice.value,
         averageDurationNullable |-> averageDurationNullable.value,
         averageConvexity        |-> averageConvexity.value,
         averageYtm              |-> averageYtm.value,
         averageForwardYtm       |-> averageForwardYtm.value,
         filler1                 |-> filler1.value,
         endKeyword              |-> endKeyword.value ], endKeyword.rest)

ZeroMkfBondIndexMessage ==
    [ filler4                 |-> [i \in 1 .. 4 |-> 0],
      indexId                 |-> [i \in 1 .. 6 |-> 0],
      standardDate            |-> [i \in 1 .. 8 |-> 0],
      standardTime            |-> [i \in 1 .. 6 |-> 0],
      totalProfitIndex        |-> [i \in 1 .. 10 |-> 0],
      cleanPriceIndex         |-> [i \in 1 .. 10 |-> 0],
      marketPriceIndex        |-> [i \in 1 .. 10 |-> 0],
      callReInvestmentIndex   |-> [i \in 1 .. 10 |-> 0],
      zeroReInvestmentIndex   |-> [i \in 1 .. 10 |-> 0],
      futuresBasisPrice       |-> [i \in 1 .. 9 |-> 0],
      averageDurationNullable |-> [i \in 1 .. 6 |-> 0],
      averageConvexity        |-> [i \in 1 .. 6 |-> 0],
      averageYtm              |-> [i \in 1 .. 6 |-> 0],
      averageForwardYtm       |-> [i \in 1 .. 6 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      endKeyword              |-> [i \in 1 .. 1 |-> 0] ]

(* Mkf Bond Index Message at zero, then each field in turn at the values it is checked at *)
CheckedMkfBondIndexMessage ==
    { ZeroMkfBondIndexMessage }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.standardDate = one] : one \in Sample(8) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.standardTime = one] : one \in Sample(6) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.totalProfitIndex = one] : one \in Sample(10) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.cleanPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.marketPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.callReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.zeroReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.futuresBasisPrice = one] : one \in Sample(9) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.averageDurationNullable = one] : one \in Sample(6) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.averageConvexity = one] : one \in Sample(6) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.averageYtm = one] : one \in Sample(6) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.averageForwardYtm = one] : one \in Sample(6) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroMkfBondIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Kis Bond Index Message: 109 bytes                                       *)
(***************************************************************************)

KisBondIndexMessage ==
    [ filler4               : Sample(4),
      indexId               : Sample(6),
      standardDate          : Sample(8),
      standardTime          : Sample(6),
      totalProfitIndex      : Sample(10),
      cleanPriceIndex       : Sample(10),
      marketPriceIndex      : Sample(10),
      callReInvestmentIndex : Sample(10),
      zeroReInvestmentIndex : Sample(10),
      futuresBasisPrice     : Sample(9),
      averageDuration       : Sample(6),
      averageConvexity      : Sample(6),
      averageYtm            : Sample(6),
      averageForwardYtm     : Sample(6),
      filler1               : Sample(1),
      endKeyword            : Sample(1) ]

EncodeKisBondIndexMessage(message) ==
    message.filler4
        \o message.indexId
        \o message.standardDate
        \o message.standardTime
        \o message.totalProfitIndex
        \o message.cleanPriceIndex
        \o message.marketPriceIndex
        \o message.callReInvestmentIndex
        \o message.zeroReInvestmentIndex
        \o message.futuresBasisPrice
        \o message.averageDuration
        \o message.averageConvexity
        \o message.averageYtm
        \o message.averageForwardYtm
        \o message.filler1
        \o message.endKeyword

DecodeKisBondIndexMessage(bytes) ==
    LET filler4 == ReadBytes(bytes, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET indexId == ReadBytes(filler4.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET standardDate == ReadBytes(indexId.rest, 8) IN IF ~standardDate.ok THEN Fail ELSE
    LET standardTime == ReadBytes(standardDate.rest, 6) IN IF ~standardTime.ok THEN Fail ELSE
    LET totalProfitIndex == ReadBytes(standardTime.rest, 10) IN IF ~totalProfitIndex.ok THEN Fail ELSE
    LET cleanPriceIndex == ReadBytes(totalProfitIndex.rest, 10) IN IF ~cleanPriceIndex.ok THEN Fail ELSE
    LET marketPriceIndex == ReadBytes(cleanPriceIndex.rest, 10) IN IF ~marketPriceIndex.ok THEN Fail ELSE
    LET callReInvestmentIndex == ReadBytes(marketPriceIndex.rest, 10) IN IF ~callReInvestmentIndex.ok THEN Fail ELSE
    LET zeroReInvestmentIndex == ReadBytes(callReInvestmentIndex.rest, 10) IN IF ~zeroReInvestmentIndex.ok THEN Fail ELSE
    LET futuresBasisPrice == ReadBytes(zeroReInvestmentIndex.rest, 9) IN IF ~futuresBasisPrice.ok THEN Fail ELSE
    LET averageDuration == ReadBytes(futuresBasisPrice.rest, 6) IN IF ~averageDuration.ok THEN Fail ELSE
    LET averageConvexity == ReadBytes(averageDuration.rest, 6) IN IF ~averageConvexity.ok THEN Fail ELSE
    LET averageYtm == ReadBytes(averageConvexity.rest, 6) IN IF ~averageYtm.ok THEN Fail ELSE
    LET averageForwardYtm == ReadBytes(averageYtm.rest, 6) IN IF ~averageForwardYtm.ok THEN Fail ELSE
    LET filler1 == ReadBytes(averageForwardYtm.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler1.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ filler4               |-> filler4.value,
         indexId               |-> indexId.value,
         standardDate          |-> standardDate.value,
         standardTime          |-> standardTime.value,
         totalProfitIndex      |-> totalProfitIndex.value,
         cleanPriceIndex       |-> cleanPriceIndex.value,
         marketPriceIndex      |-> marketPriceIndex.value,
         callReInvestmentIndex |-> callReInvestmentIndex.value,
         zeroReInvestmentIndex |-> zeroReInvestmentIndex.value,
         futuresBasisPrice     |-> futuresBasisPrice.value,
         averageDuration       |-> averageDuration.value,
         averageConvexity      |-> averageConvexity.value,
         averageYtm            |-> averageYtm.value,
         averageForwardYtm     |-> averageForwardYtm.value,
         filler1               |-> filler1.value,
         endKeyword            |-> endKeyword.value ], endKeyword.rest)

ZeroKisBondIndexMessage ==
    [ filler4               |-> [i \in 1 .. 4 |-> 0],
      indexId               |-> [i \in 1 .. 6 |-> 0],
      standardDate          |-> [i \in 1 .. 8 |-> 0],
      standardTime          |-> [i \in 1 .. 6 |-> 0],
      totalProfitIndex      |-> [i \in 1 .. 10 |-> 0],
      cleanPriceIndex       |-> [i \in 1 .. 10 |-> 0],
      marketPriceIndex      |-> [i \in 1 .. 10 |-> 0],
      callReInvestmentIndex |-> [i \in 1 .. 10 |-> 0],
      zeroReInvestmentIndex |-> [i \in 1 .. 10 |-> 0],
      futuresBasisPrice     |-> [i \in 1 .. 9 |-> 0],
      averageDuration       |-> [i \in 1 .. 6 |-> 0],
      averageConvexity      |-> [i \in 1 .. 6 |-> 0],
      averageYtm            |-> [i \in 1 .. 6 |-> 0],
      averageForwardYtm     |-> [i \in 1 .. 6 |-> 0],
      filler1               |-> [i \in 1 .. 1 |-> 0],
      endKeyword            |-> [i \in 1 .. 1 |-> 0] ]

(* Kis Bond Index Message at zero, then each field in turn at the values it is checked at *)
CheckedKisBondIndexMessage ==
    { ZeroKisBondIndexMessage }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.standardDate = one] : one \in Sample(8) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.standardTime = one] : one \in Sample(6) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.totalProfitIndex = one] : one \in Sample(10) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.cleanPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.marketPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.callReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.zeroReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.futuresBasisPrice = one] : one \in Sample(9) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.averageDuration = one] : one \in Sample(6) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.averageConvexity = one] : one \in Sample(6) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.averageYtm = one] : one \in Sample(6) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.averageForwardYtm = one] : one \in Sample(6) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroKisBondIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Kebi Bond Index Message: 109 bytes                                      *)
(***************************************************************************)

KebiBondIndexMessage ==
    [ filler4                 : Sample(4),
      indexId                 : Sample(6),
      standardDate            : Sample(8),
      standardTime            : Sample(6),
      totalProfitIndex        : Sample(10),
      cleanPriceIndex         : Sample(10),
      marketPriceIndex        : Sample(10),
      callReInvestmentIndex   : Sample(10),
      zeroReInvestmentIndex   : Sample(10),
      futuresBasisPrice       : Sample(9),
      averageDurationNullable : Sample(6),
      averageConvexity        : Sample(6),
      averageYtm              : Sample(6),
      averageForwardYtm       : Sample(6),
      filler1                 : Sample(1),
      endKeyword              : Sample(1) ]

EncodeKebiBondIndexMessage(message) ==
    message.filler4
        \o message.indexId
        \o message.standardDate
        \o message.standardTime
        \o message.totalProfitIndex
        \o message.cleanPriceIndex
        \o message.marketPriceIndex
        \o message.callReInvestmentIndex
        \o message.zeroReInvestmentIndex
        \o message.futuresBasisPrice
        \o message.averageDurationNullable
        \o message.averageConvexity
        \o message.averageYtm
        \o message.averageForwardYtm
        \o message.filler1
        \o message.endKeyword

DecodeKebiBondIndexMessage(bytes) ==
    LET filler4 == ReadBytes(bytes, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET indexId == ReadBytes(filler4.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET standardDate == ReadBytes(indexId.rest, 8) IN IF ~standardDate.ok THEN Fail ELSE
    LET standardTime == ReadBytes(standardDate.rest, 6) IN IF ~standardTime.ok THEN Fail ELSE
    LET totalProfitIndex == ReadBytes(standardTime.rest, 10) IN IF ~totalProfitIndex.ok THEN Fail ELSE
    LET cleanPriceIndex == ReadBytes(totalProfitIndex.rest, 10) IN IF ~cleanPriceIndex.ok THEN Fail ELSE
    LET marketPriceIndex == ReadBytes(cleanPriceIndex.rest, 10) IN IF ~marketPriceIndex.ok THEN Fail ELSE
    LET callReInvestmentIndex == ReadBytes(marketPriceIndex.rest, 10) IN IF ~callReInvestmentIndex.ok THEN Fail ELSE
    LET zeroReInvestmentIndex == ReadBytes(callReInvestmentIndex.rest, 10) IN IF ~zeroReInvestmentIndex.ok THEN Fail ELSE
    LET futuresBasisPrice == ReadBytes(zeroReInvestmentIndex.rest, 9) IN IF ~futuresBasisPrice.ok THEN Fail ELSE
    LET averageDurationNullable == ReadBytes(futuresBasisPrice.rest, 6) IN IF ~averageDurationNullable.ok THEN Fail ELSE
    LET averageConvexity == ReadBytes(averageDurationNullable.rest, 6) IN IF ~averageConvexity.ok THEN Fail ELSE
    LET averageYtm == ReadBytes(averageConvexity.rest, 6) IN IF ~averageYtm.ok THEN Fail ELSE
    LET averageForwardYtm == ReadBytes(averageYtm.rest, 6) IN IF ~averageForwardYtm.ok THEN Fail ELSE
    LET filler1 == ReadBytes(averageForwardYtm.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler1.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ filler4                 |-> filler4.value,
         indexId                 |-> indexId.value,
         standardDate            |-> standardDate.value,
         standardTime            |-> standardTime.value,
         totalProfitIndex        |-> totalProfitIndex.value,
         cleanPriceIndex         |-> cleanPriceIndex.value,
         marketPriceIndex        |-> marketPriceIndex.value,
         callReInvestmentIndex   |-> callReInvestmentIndex.value,
         zeroReInvestmentIndex   |-> zeroReInvestmentIndex.value,
         futuresBasisPrice       |-> futuresBasisPrice.value,
         averageDurationNullable |-> averageDurationNullable.value,
         averageConvexity        |-> averageConvexity.value,
         averageYtm              |-> averageYtm.value,
         averageForwardYtm       |-> averageForwardYtm.value,
         filler1                 |-> filler1.value,
         endKeyword              |-> endKeyword.value ], endKeyword.rest)

ZeroKebiBondIndexMessage ==
    [ filler4                 |-> [i \in 1 .. 4 |-> 0],
      indexId                 |-> [i \in 1 .. 6 |-> 0],
      standardDate            |-> [i \in 1 .. 8 |-> 0],
      standardTime            |-> [i \in 1 .. 6 |-> 0],
      totalProfitIndex        |-> [i \in 1 .. 10 |-> 0],
      cleanPriceIndex         |-> [i \in 1 .. 10 |-> 0],
      marketPriceIndex        |-> [i \in 1 .. 10 |-> 0],
      callReInvestmentIndex   |-> [i \in 1 .. 10 |-> 0],
      zeroReInvestmentIndex   |-> [i \in 1 .. 10 |-> 0],
      futuresBasisPrice       |-> [i \in 1 .. 9 |-> 0],
      averageDurationNullable |-> [i \in 1 .. 6 |-> 0],
      averageConvexity        |-> [i \in 1 .. 6 |-> 0],
      averageYtm              |-> [i \in 1 .. 6 |-> 0],
      averageForwardYtm       |-> [i \in 1 .. 6 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      endKeyword              |-> [i \in 1 .. 1 |-> 0] ]

(* Kebi Bond Index Message at zero, then each field in turn at the values it is checked at *)
CheckedKebiBondIndexMessage ==
    { ZeroKebiBondIndexMessage }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.standardDate = one] : one \in Sample(8) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.standardTime = one] : one \in Sample(6) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.totalProfitIndex = one] : one \in Sample(10) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.cleanPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.marketPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.callReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.zeroReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.futuresBasisPrice = one] : one \in Sample(9) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.averageDurationNullable = one] : one \in Sample(6) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.averageConvexity = one] : one \in Sample(6) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.averageYtm = one] : one \in Sample(6) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.averageForwardYtm = one] : one \in Sample(6) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroKebiBondIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Kabi Bond Index Message: 109 bytes                                      *)
(***************************************************************************)

KabiBondIndexMessage ==
    [ filler4                   : Sample(4),
      indexId                   : Sample(6),
      standardDate              : Sample(8),
      standardTime              : Sample(6),
      totalProfitIndex          : Sample(10),
      cleanPriceIndex           : Sample(10),
      marketPriceIndex          : Sample(10),
      callReInvestmentIndex     : Sample(10),
      zeroReInvestmentIndex     : Sample(10),
      futuresBasisPriceNullable : Sample(9),
      averageDuration           : Sample(6),
      averageConvexity          : Sample(6),
      averageYtm                : Sample(6),
      averageForwardYtmNullable : Sample(6),
      filler1                   : Sample(1),
      endKeyword                : Sample(1) ]

EncodeKabiBondIndexMessage(message) ==
    message.filler4
        \o message.indexId
        \o message.standardDate
        \o message.standardTime
        \o message.totalProfitIndex
        \o message.cleanPriceIndex
        \o message.marketPriceIndex
        \o message.callReInvestmentIndex
        \o message.zeroReInvestmentIndex
        \o message.futuresBasisPriceNullable
        \o message.averageDuration
        \o message.averageConvexity
        \o message.averageYtm
        \o message.averageForwardYtmNullable
        \o message.filler1
        \o message.endKeyword

DecodeKabiBondIndexMessage(bytes) ==
    LET filler4 == ReadBytes(bytes, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET indexId == ReadBytes(filler4.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET standardDate == ReadBytes(indexId.rest, 8) IN IF ~standardDate.ok THEN Fail ELSE
    LET standardTime == ReadBytes(standardDate.rest, 6) IN IF ~standardTime.ok THEN Fail ELSE
    LET totalProfitIndex == ReadBytes(standardTime.rest, 10) IN IF ~totalProfitIndex.ok THEN Fail ELSE
    LET cleanPriceIndex == ReadBytes(totalProfitIndex.rest, 10) IN IF ~cleanPriceIndex.ok THEN Fail ELSE
    LET marketPriceIndex == ReadBytes(cleanPriceIndex.rest, 10) IN IF ~marketPriceIndex.ok THEN Fail ELSE
    LET callReInvestmentIndex == ReadBytes(marketPriceIndex.rest, 10) IN IF ~callReInvestmentIndex.ok THEN Fail ELSE
    LET zeroReInvestmentIndex == ReadBytes(callReInvestmentIndex.rest, 10) IN IF ~zeroReInvestmentIndex.ok THEN Fail ELSE
    LET futuresBasisPriceNullable == ReadBytes(zeroReInvestmentIndex.rest, 9) IN IF ~futuresBasisPriceNullable.ok THEN Fail ELSE
    LET averageDuration == ReadBytes(futuresBasisPriceNullable.rest, 6) IN IF ~averageDuration.ok THEN Fail ELSE
    LET averageConvexity == ReadBytes(averageDuration.rest, 6) IN IF ~averageConvexity.ok THEN Fail ELSE
    LET averageYtm == ReadBytes(averageConvexity.rest, 6) IN IF ~averageYtm.ok THEN Fail ELSE
    LET averageForwardYtmNullable == ReadBytes(averageYtm.rest, 6) IN IF ~averageForwardYtmNullable.ok THEN Fail ELSE
    LET filler1 == ReadBytes(averageForwardYtmNullable.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler1.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ filler4                   |-> filler4.value,
         indexId                   |-> indexId.value,
         standardDate              |-> standardDate.value,
         standardTime              |-> standardTime.value,
         totalProfitIndex          |-> totalProfitIndex.value,
         cleanPriceIndex           |-> cleanPriceIndex.value,
         marketPriceIndex          |-> marketPriceIndex.value,
         callReInvestmentIndex     |-> callReInvestmentIndex.value,
         zeroReInvestmentIndex     |-> zeroReInvestmentIndex.value,
         futuresBasisPriceNullable |-> futuresBasisPriceNullable.value,
         averageDuration           |-> averageDuration.value,
         averageConvexity          |-> averageConvexity.value,
         averageYtm                |-> averageYtm.value,
         averageForwardYtmNullable |-> averageForwardYtmNullable.value,
         filler1                   |-> filler1.value,
         endKeyword                |-> endKeyword.value ], endKeyword.rest)

ZeroKabiBondIndexMessage ==
    [ filler4                   |-> [i \in 1 .. 4 |-> 0],
      indexId                   |-> [i \in 1 .. 6 |-> 0],
      standardDate              |-> [i \in 1 .. 8 |-> 0],
      standardTime              |-> [i \in 1 .. 6 |-> 0],
      totalProfitIndex          |-> [i \in 1 .. 10 |-> 0],
      cleanPriceIndex           |-> [i \in 1 .. 10 |-> 0],
      marketPriceIndex          |-> [i \in 1 .. 10 |-> 0],
      callReInvestmentIndex     |-> [i \in 1 .. 10 |-> 0],
      zeroReInvestmentIndex     |-> [i \in 1 .. 10 |-> 0],
      futuresBasisPriceNullable |-> [i \in 1 .. 9 |-> 0],
      averageDuration           |-> [i \in 1 .. 6 |-> 0],
      averageConvexity          |-> [i \in 1 .. 6 |-> 0],
      averageYtm                |-> [i \in 1 .. 6 |-> 0],
      averageForwardYtmNullable |-> [i \in 1 .. 6 |-> 0],
      filler1                   |-> [i \in 1 .. 1 |-> 0],
      endKeyword                |-> [i \in 1 .. 1 |-> 0] ]

(* Kabi Bond Index Message at zero, then each field in turn at the values it is checked at *)
CheckedKabiBondIndexMessage ==
    { ZeroKabiBondIndexMessage }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.standardDate = one] : one \in Sample(8) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.standardTime = one] : one \in Sample(6) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.totalProfitIndex = one] : one \in Sample(10) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.cleanPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.marketPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.callReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.zeroReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.futuresBasisPriceNullable = one] : one \in Sample(9) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.averageDuration = one] : one \in Sample(6) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.averageConvexity = one] : one \in Sample(6) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.averageYtm = one] : one \in Sample(6) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.averageForwardYtmNullable = one] : one \in Sample(6) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroKabiBondIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Nicepni Bond Index Message: 109 bytes                                   *)
(***************************************************************************)

NicepniBondIndexMessage ==
    [ filler4                 : Sample(4),
      indexId                 : Sample(6),
      standardDate            : Sample(8),
      standardTime            : Sample(6),
      totalProfitIndex        : Sample(10),
      cleanPriceIndex         : Sample(10),
      marketPriceIndex        : Sample(10),
      callReInvestmentIndex   : Sample(10),
      zeroReInvestmentIndex   : Sample(10),
      futuresBasisPrice       : Sample(9),
      averageDurationNullable : Sample(6),
      averageConvexity        : Sample(6),
      averageYtm              : Sample(6),
      averageForwardYtm       : Sample(6),
      filler1                 : Sample(1),
      endKeyword              : Sample(1) ]

EncodeNicepniBondIndexMessage(message) ==
    message.filler4
        \o message.indexId
        \o message.standardDate
        \o message.standardTime
        \o message.totalProfitIndex
        \o message.cleanPriceIndex
        \o message.marketPriceIndex
        \o message.callReInvestmentIndex
        \o message.zeroReInvestmentIndex
        \o message.futuresBasisPrice
        \o message.averageDurationNullable
        \o message.averageConvexity
        \o message.averageYtm
        \o message.averageForwardYtm
        \o message.filler1
        \o message.endKeyword

DecodeNicepniBondIndexMessage(bytes) ==
    LET filler4 == ReadBytes(bytes, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET indexId == ReadBytes(filler4.rest, 6) IN IF ~indexId.ok THEN Fail ELSE
    LET standardDate == ReadBytes(indexId.rest, 8) IN IF ~standardDate.ok THEN Fail ELSE
    LET standardTime == ReadBytes(standardDate.rest, 6) IN IF ~standardTime.ok THEN Fail ELSE
    LET totalProfitIndex == ReadBytes(standardTime.rest, 10) IN IF ~totalProfitIndex.ok THEN Fail ELSE
    LET cleanPriceIndex == ReadBytes(totalProfitIndex.rest, 10) IN IF ~cleanPriceIndex.ok THEN Fail ELSE
    LET marketPriceIndex == ReadBytes(cleanPriceIndex.rest, 10) IN IF ~marketPriceIndex.ok THEN Fail ELSE
    LET callReInvestmentIndex == ReadBytes(marketPriceIndex.rest, 10) IN IF ~callReInvestmentIndex.ok THEN Fail ELSE
    LET zeroReInvestmentIndex == ReadBytes(callReInvestmentIndex.rest, 10) IN IF ~zeroReInvestmentIndex.ok THEN Fail ELSE
    LET futuresBasisPrice == ReadBytes(zeroReInvestmentIndex.rest, 9) IN IF ~futuresBasisPrice.ok THEN Fail ELSE
    LET averageDurationNullable == ReadBytes(futuresBasisPrice.rest, 6) IN IF ~averageDurationNullable.ok THEN Fail ELSE
    LET averageConvexity == ReadBytes(averageDurationNullable.rest, 6) IN IF ~averageConvexity.ok THEN Fail ELSE
    LET averageYtm == ReadBytes(averageConvexity.rest, 6) IN IF ~averageYtm.ok THEN Fail ELSE
    LET averageForwardYtm == ReadBytes(averageYtm.rest, 6) IN IF ~averageForwardYtm.ok THEN Fail ELSE
    LET filler1 == ReadBytes(averageForwardYtm.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler1.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ filler4                 |-> filler4.value,
         indexId                 |-> indexId.value,
         standardDate            |-> standardDate.value,
         standardTime            |-> standardTime.value,
         totalProfitIndex        |-> totalProfitIndex.value,
         cleanPriceIndex         |-> cleanPriceIndex.value,
         marketPriceIndex        |-> marketPriceIndex.value,
         callReInvestmentIndex   |-> callReInvestmentIndex.value,
         zeroReInvestmentIndex   |-> zeroReInvestmentIndex.value,
         futuresBasisPrice       |-> futuresBasisPrice.value,
         averageDurationNullable |-> averageDurationNullable.value,
         averageConvexity        |-> averageConvexity.value,
         averageYtm              |-> averageYtm.value,
         averageForwardYtm       |-> averageForwardYtm.value,
         filler1                 |-> filler1.value,
         endKeyword              |-> endKeyword.value ], endKeyword.rest)

ZeroNicepniBondIndexMessage ==
    [ filler4                 |-> [i \in 1 .. 4 |-> 0],
      indexId                 |-> [i \in 1 .. 6 |-> 0],
      standardDate            |-> [i \in 1 .. 8 |-> 0],
      standardTime            |-> [i \in 1 .. 6 |-> 0],
      totalProfitIndex        |-> [i \in 1 .. 10 |-> 0],
      cleanPriceIndex         |-> [i \in 1 .. 10 |-> 0],
      marketPriceIndex        |-> [i \in 1 .. 10 |-> 0],
      callReInvestmentIndex   |-> [i \in 1 .. 10 |-> 0],
      zeroReInvestmentIndex   |-> [i \in 1 .. 10 |-> 0],
      futuresBasisPrice       |-> [i \in 1 .. 9 |-> 0],
      averageDurationNullable |-> [i \in 1 .. 6 |-> 0],
      averageConvexity        |-> [i \in 1 .. 6 |-> 0],
      averageYtm              |-> [i \in 1 .. 6 |-> 0],
      averageForwardYtm       |-> [i \in 1 .. 6 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      endKeyword              |-> [i \in 1 .. 1 |-> 0] ]

(* Nicepni Bond Index Message at zero, then each field in turn at the values it is checked at *)
CheckedNicepniBondIndexMessage ==
    { ZeroNicepniBondIndexMessage }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.indexId = one] : one \in Sample(6) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.standardDate = one] : one \in Sample(8) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.standardTime = one] : one \in Sample(6) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.totalProfitIndex = one] : one \in Sample(10) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.cleanPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.marketPriceIndex = one] : one \in Sample(10) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.callReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.zeroReInvestmentIndex = one] : one \in Sample(10) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.futuresBasisPrice = one] : one \in Sample(9) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.averageDurationNullable = one] : one \in Sample(6) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.averageConvexity = one] : one \in Sample(6) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.averageYtm = one] : one \in Sample(6) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.averageForwardYtm = one] : one \in Sample(6) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroNicepniBondIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Domestic Etf Inav Message: 65 bytes                                     *)
(***************************************************************************)

DomesticEtfInavMessage ==
    [ isin                 : Sample(12),
      time                 : Sample(6),
      previousNav          : Sample(9),
      duringMarketfinalNav : Sample(9),
      filler28             : Sample(28),
      endKeyword           : Sample(1) ]

EncodeDomesticEtfInavMessage(message) ==
    message.isin
        \o message.time
        \o message.previousNav
        \o message.duringMarketfinalNav
        \o message.filler28
        \o message.endKeyword

DecodeDomesticEtfInavMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET time == ReadBytes(isin.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET previousNav == ReadBytes(time.rest, 9) IN IF ~previousNav.ok THEN Fail ELSE
    LET duringMarketfinalNav == ReadBytes(previousNav.rest, 9) IN IF ~duringMarketfinalNav.ok THEN Fail ELSE
    LET filler28 == ReadBytes(duringMarketfinalNav.rest, 28) IN IF ~filler28.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler28.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                 |-> isin.value,
         time                 |-> time.value,
         previousNav          |-> previousNav.value,
         duringMarketfinalNav |-> duringMarketfinalNav.value,
         filler28             |-> filler28.value,
         endKeyword           |-> endKeyword.value ], endKeyword.rest)

ZeroDomesticEtfInavMessage ==
    [ isin                 |-> [i \in 1 .. 12 |-> 0],
      time                 |-> [i \in 1 .. 6 |-> 0],
      previousNav          |-> [i \in 1 .. 9 |-> 0],
      duringMarketfinalNav |-> [i \in 1 .. 9 |-> 0],
      filler28             |-> [i \in 1 .. 28 |-> 0],
      endKeyword           |-> [i \in 1 .. 1 |-> 0] ]

(* Domestic Etf Inav Message at zero, then each field in turn at the values it is checked at *)
CheckedDomesticEtfInavMessage ==
    { ZeroDomesticEtfInavMessage }
        \cup { [ZeroDomesticEtfInavMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroDomesticEtfInavMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroDomesticEtfInavMessage EXCEPT !.previousNav = one] : one \in Sample(9) }
        \cup { [ZeroDomesticEtfInavMessage EXCEPT !.duringMarketfinalNav = one] : one \in Sample(9) }
        \cup { [ZeroDomesticEtfInavMessage EXCEPT !.filler28 = one] : one \in Sample(28) }
        \cup { [ZeroDomesticEtfInavMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Domestic Etf Estimated Inav Message: 45 bytes                           *)
(***************************************************************************)

DomesticEtfEstimatedInavMessage ==
    [ isin                       : Sample(12),
      time                       : Sample(6),
      previousNav                : Sample(9),
      duringMarketfinalMarketNav : Sample(9),
      filler8                    : Sample(8),
      endKeyword                 : Sample(1) ]

EncodeDomesticEtfEstimatedInavMessage(message) ==
    message.isin
        \o message.time
        \o message.previousNav
        \o message.duringMarketfinalMarketNav
        \o message.filler8
        \o message.endKeyword

DecodeDomesticEtfEstimatedInavMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET time == ReadBytes(isin.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET previousNav == ReadBytes(time.rest, 9) IN IF ~previousNav.ok THEN Fail ELSE
    LET duringMarketfinalMarketNav == ReadBytes(previousNav.rest, 9) IN IF ~duringMarketfinalMarketNav.ok THEN Fail ELSE
    LET filler8 == ReadBytes(duringMarketfinalMarketNav.rest, 8) IN IF ~filler8.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler8.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                       |-> isin.value,
         time                       |-> time.value,
         previousNav                |-> previousNav.value,
         duringMarketfinalMarketNav |-> duringMarketfinalMarketNav.value,
         filler8                    |-> filler8.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroDomesticEtfEstimatedInavMessage ==
    [ isin                       |-> [i \in 1 .. 12 |-> 0],
      time                       |-> [i \in 1 .. 6 |-> 0],
      previousNav                |-> [i \in 1 .. 9 |-> 0],
      duringMarketfinalMarketNav |-> [i \in 1 .. 9 |-> 0],
      filler8                    |-> [i \in 1 .. 8 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Domestic Etf Estimated Inav Message at zero, then each field in turn at the values it is checked at *)
CheckedDomesticEtfEstimatedInavMessage ==
    { ZeroDomesticEtfEstimatedInavMessage }
        \cup { [ZeroDomesticEtfEstimatedInavMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroDomesticEtfEstimatedInavMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroDomesticEtfEstimatedInavMessage EXCEPT !.previousNav = one] : one \in Sample(9) }
        \cup { [ZeroDomesticEtfEstimatedInavMessage EXCEPT !.duringMarketfinalMarketNav = one] : one \in Sample(9) }
        \cup { [ZeroDomesticEtfEstimatedInavMessage EXCEPT !.filler8 = one] : one \in Sample(8) }
        \cup { [ZeroDomesticEtfEstimatedInavMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Global Etf Inav Message: 65 bytes                                       *)
(***************************************************************************)

GlobalEtfInavMessage ==
    [ isin                 : Sample(12),
      time                 : Sample(6),
      previousNav          : Sample(9),
      duringMarketfinalNav : Sample(9),
      filler28             : Sample(28),
      endKeyword           : Sample(1) ]

EncodeGlobalEtfInavMessage(message) ==
    message.isin
        \o message.time
        \o message.previousNav
        \o message.duringMarketfinalNav
        \o message.filler28
        \o message.endKeyword

DecodeGlobalEtfInavMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET time == ReadBytes(isin.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET previousNav == ReadBytes(time.rest, 9) IN IF ~previousNav.ok THEN Fail ELSE
    LET duringMarketfinalNav == ReadBytes(previousNav.rest, 9) IN IF ~duringMarketfinalNav.ok THEN Fail ELSE
    LET filler28 == ReadBytes(duringMarketfinalNav.rest, 28) IN IF ~filler28.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler28.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                 |-> isin.value,
         time                 |-> time.value,
         previousNav          |-> previousNav.value,
         duringMarketfinalNav |-> duringMarketfinalNav.value,
         filler28             |-> filler28.value,
         endKeyword           |-> endKeyword.value ], endKeyword.rest)

ZeroGlobalEtfInavMessage ==
    [ isin                 |-> [i \in 1 .. 12 |-> 0],
      time                 |-> [i \in 1 .. 6 |-> 0],
      previousNav          |-> [i \in 1 .. 9 |-> 0],
      duringMarketfinalNav |-> [i \in 1 .. 9 |-> 0],
      filler28             |-> [i \in 1 .. 28 |-> 0],
      endKeyword           |-> [i \in 1 .. 1 |-> 0] ]

(* Global Etf Inav Message at zero, then each field in turn at the values it is checked at *)
CheckedGlobalEtfInavMessage ==
    { ZeroGlobalEtfInavMessage }
        \cup { [ZeroGlobalEtfInavMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroGlobalEtfInavMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroGlobalEtfInavMessage EXCEPT !.previousNav = one] : one \in Sample(9) }
        \cup { [ZeroGlobalEtfInavMessage EXCEPT !.duringMarketfinalNav = one] : one \in Sample(9) }
        \cup { [ZeroGlobalEtfInavMessage EXCEPT !.filler28 = one] : one \in Sample(28) }
        \cup { [ZeroGlobalEtfInavMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etf Tracking Error Message: 55 bytes                                    *)
(***************************************************************************)

EtfTrackingErrorMessage ==
    [ isin               : Sample(12),
      seqNumber          : Sample(8),
      date               : Sample(8),
      trackingError      : Sample(9),
      disparateRatioSign : Sample(1),
      disparateRatio     : Sample(9),
      filler7            : Sample(7),
      endKeyword         : Sample(1) ]

EncodeEtfTrackingErrorMessage(message) ==
    message.isin
        \o message.seqNumber
        \o message.date
        \o message.trackingError
        \o message.disparateRatioSign
        \o message.disparateRatio
        \o message.filler7
        \o message.endKeyword

DecodeEtfTrackingErrorMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET seqNumber == ReadBytes(isin.rest, 8) IN IF ~seqNumber.ok THEN Fail ELSE
    LET date == ReadBytes(seqNumber.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET trackingError == ReadBytes(date.rest, 9) IN IF ~trackingError.ok THEN Fail ELSE
    LET disparateRatioSign == ReadBytes(trackingError.rest, 1) IN IF ~disparateRatioSign.ok THEN Fail ELSE
    LET disparateRatio == ReadBytes(disparateRatioSign.rest, 9) IN IF ~disparateRatio.ok THEN Fail ELSE
    LET filler7 == ReadBytes(disparateRatio.rest, 7) IN IF ~filler7.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler7.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin               |-> isin.value,
         seqNumber          |-> seqNumber.value,
         date               |-> date.value,
         trackingError      |-> trackingError.value,
         disparateRatioSign |-> disparateRatioSign.value,
         disparateRatio     |-> disparateRatio.value,
         filler7            |-> filler7.value,
         endKeyword         |-> endKeyword.value ], endKeyword.rest)

ZeroEtfTrackingErrorMessage ==
    [ isin               |-> [i \in 1 .. 12 |-> 0],
      seqNumber          |-> [i \in 1 .. 8 |-> 0],
      date               |-> [i \in 1 .. 8 |-> 0],
      trackingError      |-> [i \in 1 .. 9 |-> 0],
      disparateRatioSign |-> [i \in 1 .. 1 |-> 0],
      disparateRatio     |-> [i \in 1 .. 9 |-> 0],
      filler7            |-> [i \in 1 .. 7 |-> 0],
      endKeyword         |-> [i \in 1 .. 1 |-> 0] ]

(* Etf Tracking Error Message at zero, then each field in turn at the values it is checked at *)
CheckedEtfTrackingErrorMessage ==
    { ZeroEtfTrackingErrorMessage }
        \cup { [ZeroEtfTrackingErrorMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtfTrackingErrorMessage EXCEPT !.seqNumber = one] : one \in Sample(8) }
        \cup { [ZeroEtfTrackingErrorMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroEtfTrackingErrorMessage EXCEPT !.trackingError = one] : one \in Sample(9) }
        \cup { [ZeroEtfTrackingErrorMessage EXCEPT !.disparateRatioSign = one] : one \in Sample(1) }
        \cup { [ZeroEtfTrackingErrorMessage EXCEPT !.disparateRatio = one] : one \in Sample(9) }
        \cup { [ZeroEtfTrackingErrorMessage EXCEPT !.filler7 = one] : one \in Sample(7) }
        \cup { [ZeroEtfTrackingErrorMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Global Etf Tracking Error Message: 55 bytes                             *)
(***************************************************************************)

GlobalEtfTrackingErrorMessage ==
    [ isin               : Sample(12),
      seqNumber          : Sample(8),
      date               : Sample(8),
      trackingError      : Sample(9),
      disparateRatioSign : Sample(1),
      disparateRatio     : Sample(9),
      filler7            : Sample(7),
      endKeyword         : Sample(1) ]

EncodeGlobalEtfTrackingErrorMessage(message) ==
    message.isin
        \o message.seqNumber
        \o message.date
        \o message.trackingError
        \o message.disparateRatioSign
        \o message.disparateRatio
        \o message.filler7
        \o message.endKeyword

DecodeGlobalEtfTrackingErrorMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET seqNumber == ReadBytes(isin.rest, 8) IN IF ~seqNumber.ok THEN Fail ELSE
    LET date == ReadBytes(seqNumber.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET trackingError == ReadBytes(date.rest, 9) IN IF ~trackingError.ok THEN Fail ELSE
    LET disparateRatioSign == ReadBytes(trackingError.rest, 1) IN IF ~disparateRatioSign.ok THEN Fail ELSE
    LET disparateRatio == ReadBytes(disparateRatioSign.rest, 9) IN IF ~disparateRatio.ok THEN Fail ELSE
    LET filler7 == ReadBytes(disparateRatio.rest, 7) IN IF ~filler7.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler7.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin               |-> isin.value,
         seqNumber          |-> seqNumber.value,
         date               |-> date.value,
         trackingError      |-> trackingError.value,
         disparateRatioSign |-> disparateRatioSign.value,
         disparateRatio     |-> disparateRatio.value,
         filler7            |-> filler7.value,
         endKeyword         |-> endKeyword.value ], endKeyword.rest)

ZeroGlobalEtfTrackingErrorMessage ==
    [ isin               |-> [i \in 1 .. 12 |-> 0],
      seqNumber          |-> [i \in 1 .. 8 |-> 0],
      date               |-> [i \in 1 .. 8 |-> 0],
      trackingError      |-> [i \in 1 .. 9 |-> 0],
      disparateRatioSign |-> [i \in 1 .. 1 |-> 0],
      disparateRatio     |-> [i \in 1 .. 9 |-> 0],
      filler7            |-> [i \in 1 .. 7 |-> 0],
      endKeyword         |-> [i \in 1 .. 1 |-> 0] ]

(* Global Etf Tracking Error Message at zero, then each field in turn at the values it is checked at *)
CheckedGlobalEtfTrackingErrorMessage ==
    { ZeroGlobalEtfTrackingErrorMessage }
        \cup { [ZeroGlobalEtfTrackingErrorMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroGlobalEtfTrackingErrorMessage EXCEPT !.seqNumber = one] : one \in Sample(8) }
        \cup { [ZeroGlobalEtfTrackingErrorMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroGlobalEtfTrackingErrorMessage EXCEPT !.trackingError = one] : one \in Sample(9) }
        \cup { [ZeroGlobalEtfTrackingErrorMessage EXCEPT !.disparateRatioSign = one] : one \in Sample(1) }
        \cup { [ZeroGlobalEtfTrackingErrorMessage EXCEPT !.disparateRatio = one] : one \in Sample(9) }
        \cup { [ZeroGlobalEtfTrackingErrorMessage EXCEPT !.filler7 = one] : one \in Sample(7) }
        \cup { [ZeroGlobalEtfTrackingErrorMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etp Pdf Message: 155 bytes                                              *)
(***************************************************************************)

EtpPdfMessage ==
    [ isin                                                        : Sample(12),
      dataSeqNumber                                               : Sample(8),
      date                                                        : Sample(8),
      officeConsignmentCompanysRegistrationNumber                 : Sample(3),
      compositionIssueNumber                                      : Sample(4),
      compositionIssueCode                                        : Sample(12),
      cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw : Sample(18),
      compositionIssueMarketType                                  : Sample(1),
      compositionIssueName                                        : Sample(40),
      parValueAmountCashAmountConvertedAmountKrw                  : Sample(18),
      profitDistributionBasisDate                                 : Sample(8),
      appraisedValue                                              : Sample(18),
      filler4                                                     : Sample(4),
      endKeyword                                                  : Sample(1) ]

EncodeEtpPdfMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.date
        \o message.officeConsignmentCompanysRegistrationNumber
        \o message.compositionIssueNumber
        \o message.compositionIssueCode
        \o message.cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw
        \o message.compositionIssueMarketType
        \o message.compositionIssueName
        \o message.parValueAmountCashAmountConvertedAmountKrw
        \o message.profitDistributionBasisDate
        \o message.appraisedValue
        \o message.filler4
        \o message.endKeyword

DecodeEtpPdfMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET date == ReadBytes(dataSeqNumber.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET officeConsignmentCompanysRegistrationNumber == ReadBytes(date.rest, 3) IN IF ~officeConsignmentCompanysRegistrationNumber.ok THEN Fail ELSE
    LET compositionIssueNumber == ReadBytes(officeConsignmentCompanysRegistrationNumber.rest, 4) IN IF ~compositionIssueNumber.ok THEN Fail ELSE
    LET compositionIssueCode == ReadBytes(compositionIssueNumber.rest, 12) IN IF ~compositionIssueCode.ok THEN Fail ELSE
    LET cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw == ReadBytes(compositionIssueCode.rest, 18) IN IF ~cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw.ok THEN Fail ELSE
    LET compositionIssueMarketType == ReadBytes(cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw.rest, 1) IN IF ~compositionIssueMarketType.ok THEN Fail ELSE
    LET compositionIssueName == ReadBytes(compositionIssueMarketType.rest, 40) IN IF ~compositionIssueName.ok THEN Fail ELSE
    LET parValueAmountCashAmountConvertedAmountKrw == ReadBytes(compositionIssueName.rest, 18) IN IF ~parValueAmountCashAmountConvertedAmountKrw.ok THEN Fail ELSE
    LET profitDistributionBasisDate == ReadBytes(parValueAmountCashAmountConvertedAmountKrw.rest, 8) IN IF ~profitDistributionBasisDate.ok THEN Fail ELSE
    LET appraisedValue == ReadBytes(profitDistributionBasisDate.rest, 18) IN IF ~appraisedValue.ok THEN Fail ELSE
    LET filler4 == ReadBytes(appraisedValue.rest, 4) IN IF ~filler4.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler4.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                                        |-> isin.value,
         dataSeqNumber                                               |-> dataSeqNumber.value,
         date                                                        |-> date.value,
         officeConsignmentCompanysRegistrationNumber                 |-> officeConsignmentCompanysRegistrationNumber.value,
         compositionIssueNumber                                      |-> compositionIssueNumber.value,
         compositionIssueCode                                        |-> compositionIssueCode.value,
         cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw |-> cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw.value,
         compositionIssueMarketType                                  |-> compositionIssueMarketType.value,
         compositionIssueName                                        |-> compositionIssueName.value,
         parValueAmountCashAmountConvertedAmountKrw                  |-> parValueAmountCashAmountConvertedAmountKrw.value,
         profitDistributionBasisDate                                 |-> profitDistributionBasisDate.value,
         appraisedValue                                              |-> appraisedValue.value,
         filler4                                                     |-> filler4.value,
         endKeyword                                                  |-> endKeyword.value ], endKeyword.rest)

ZeroEtpPdfMessage ==
    [ isin                                                        |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber                                               |-> [i \in 1 .. 8 |-> 0],
      date                                                        |-> [i \in 1 .. 8 |-> 0],
      officeConsignmentCompanysRegistrationNumber                 |-> [i \in 1 .. 3 |-> 0],
      compositionIssueNumber                                      |-> [i \in 1 .. 4 |-> 0],
      compositionIssueCode                                        |-> [i \in 1 .. 12 |-> 0],
      cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw |-> [i \in 1 .. 18 |-> 0],
      compositionIssueMarketType                                  |-> [i \in 1 .. 1 |-> 0],
      compositionIssueName                                        |-> [i \in 1 .. 40 |-> 0],
      parValueAmountCashAmountConvertedAmountKrw                  |-> [i \in 1 .. 18 |-> 0],
      profitDistributionBasisDate                                 |-> [i \in 1 .. 8 |-> 0],
      appraisedValue                                              |-> [i \in 1 .. 18 |-> 0],
      filler4                                                     |-> [i \in 1 .. 4 |-> 0],
      endKeyword                                                  |-> [i \in 1 .. 1 |-> 0] ]

(* Etp Pdf Message at zero, then each field in turn at the values it is checked at *)
CheckedEtpPdfMessage ==
    { ZeroEtpPdfMessage }
        \cup { [ZeroEtpPdfMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.officeConsignmentCompanysRegistrationNumber = one] : one \in Sample(3) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.compositionIssueNumber = one] : one \in Sample(4) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.compositionIssueCode = one] : one \in Sample(12) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw = one] : one \in Sample(18) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.compositionIssueMarketType = one] : one \in Sample(1) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.compositionIssueName = one] : one \in Sample(40) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.parValueAmountCashAmountConvertedAmountKrw = one] : one \in Sample(18) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.profitDistributionBasisDate = one] : one \in Sample(8) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.appraisedValue = one] : one \in Sample(18) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.filler4 = one] : one \in Sample(4) }
        \cup { [ZeroEtpPdfMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etp Operator Information Message: 125 bytes                             *)
(***************************************************************************)

EtpOperatorInformationMessage ==
    [ isin                                        : Sample(12),
      seqNumber                                   : Sample(8),
      officeConsignmentCompanysRegistrationNumber : Sample(3),
      operatorCode                                : Sample(6),
      operatorAbbreviatedNameKorean               : Sample(50),
      operatorAbbreviatedNameEnglish              : Sample(40),
      filler5                                     : Sample(5),
      endKeyword                                  : Sample(1) ]

EncodeEtpOperatorInformationMessage(message) ==
    message.isin
        \o message.seqNumber
        \o message.officeConsignmentCompanysRegistrationNumber
        \o message.operatorCode
        \o message.operatorAbbreviatedNameKorean
        \o message.operatorAbbreviatedNameEnglish
        \o message.filler5
        \o message.endKeyword

DecodeEtpOperatorInformationMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET seqNumber == ReadBytes(isin.rest, 8) IN IF ~seqNumber.ok THEN Fail ELSE
    LET officeConsignmentCompanysRegistrationNumber == ReadBytes(seqNumber.rest, 3) IN IF ~officeConsignmentCompanysRegistrationNumber.ok THEN Fail ELSE
    LET operatorCode == ReadBytes(officeConsignmentCompanysRegistrationNumber.rest, 6) IN IF ~operatorCode.ok THEN Fail ELSE
    LET operatorAbbreviatedNameKorean == ReadBytes(operatorCode.rest, 50) IN IF ~operatorAbbreviatedNameKorean.ok THEN Fail ELSE
    LET operatorAbbreviatedNameEnglish == ReadBytes(operatorAbbreviatedNameKorean.rest, 40) IN IF ~operatorAbbreviatedNameEnglish.ok THEN Fail ELSE
    LET filler5 == ReadBytes(operatorAbbreviatedNameEnglish.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler5.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                        |-> isin.value,
         seqNumber                                   |-> seqNumber.value,
         officeConsignmentCompanysRegistrationNumber |-> officeConsignmentCompanysRegistrationNumber.value,
         operatorCode                                |-> operatorCode.value,
         operatorAbbreviatedNameKorean               |-> operatorAbbreviatedNameKorean.value,
         operatorAbbreviatedNameEnglish              |-> operatorAbbreviatedNameEnglish.value,
         filler5                                     |-> filler5.value,
         endKeyword                                  |-> endKeyword.value ], endKeyword.rest)

ZeroEtpOperatorInformationMessage ==
    [ isin                                        |-> [i \in 1 .. 12 |-> 0],
      seqNumber                                   |-> [i \in 1 .. 8 |-> 0],
      officeConsignmentCompanysRegistrationNumber |-> [i \in 1 .. 3 |-> 0],
      operatorCode                                |-> [i \in 1 .. 6 |-> 0],
      operatorAbbreviatedNameKorean               |-> [i \in 1 .. 50 |-> 0],
      operatorAbbreviatedNameEnglish              |-> [i \in 1 .. 40 |-> 0],
      filler5                                     |-> [i \in 1 .. 5 |-> 0],
      endKeyword                                  |-> [i \in 1 .. 1 |-> 0] ]

(* Etp Operator Information Message at zero, then each field in turn at the values it is checked at *)
CheckedEtpOperatorInformationMessage ==
    { ZeroEtpOperatorInformationMessage }
        \cup { [ZeroEtpOperatorInformationMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtpOperatorInformationMessage EXCEPT !.seqNumber = one] : one \in Sample(8) }
        \cup { [ZeroEtpOperatorInformationMessage EXCEPT !.officeConsignmentCompanysRegistrationNumber = one] : one \in Sample(3) }
        \cup { [ZeroEtpOperatorInformationMessage EXCEPT !.operatorCode = one] : one \in Sample(6) }
        \cup { [ZeroEtpOperatorInformationMessage EXCEPT !.operatorAbbreviatedNameKorean = one] : one \in Sample(50) }
        \cup { [ZeroEtpOperatorInformationMessage EXCEPT !.operatorAbbreviatedNameEnglish = one] : one \in Sample(40) }
        \cup { [ZeroEtpOperatorInformationMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroEtpOperatorInformationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etp Transfer Agent Batch Message: 245 bytes                             *)
(***************************************************************************)

EtpTransferAgentBatchMessage ==
    [ isin                                                           : Sample(12),
      dataSeqNumber                                                  : Sample(8),
      filler10                                                       : Sample(10),
      etfFlowNetAssetTotalAmount                                     : Sample(15),
      etfForeignNetAssetValueAmount                                  : Sample(15),
      etfNetAssetValueAmount                                         : Sample(9),
      etfForeignFlowNetAssetTotalAmount                              : Sample(15),
      etfForeignNetAssetTotal                                        : Sample(15),
      etfForeignFinalNetAssetValue                                   : Sample(9),
      etfCuQuantity                                                  : Sample(8),
      previousDaysTaxBaseNav                                         : Sample(9),
      previousDaysTaxBaseNavBeforeDividend                           : Sample(9),
      previousDaysCashDividendAmount                                 : Sample(12),
      taxBaseNavAsOfTheDayBeforeThePreviousDay                       : Sample(9),
      previousDaysNonTaxableBasePriceForOverseasStocks               : Sample(9),
      previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks : Sample(9),
      dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks      : Sample(9),
      numberOfFreeFloatingEtfShares                                  : Sample(16),
      filler46                                                       : Sample(46),
      endKeyword                                                     : Sample(1) ]

EncodeEtpTransferAgentBatchMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.filler10
        \o message.etfFlowNetAssetTotalAmount
        \o message.etfForeignNetAssetValueAmount
        \o message.etfNetAssetValueAmount
        \o message.etfForeignFlowNetAssetTotalAmount
        \o message.etfForeignNetAssetTotal
        \o message.etfForeignFinalNetAssetValue
        \o message.etfCuQuantity
        \o message.previousDaysTaxBaseNav
        \o message.previousDaysTaxBaseNavBeforeDividend
        \o message.previousDaysCashDividendAmount
        \o message.taxBaseNavAsOfTheDayBeforeThePreviousDay
        \o message.previousDaysNonTaxableBasePriceForOverseasStocks
        \o message.previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks
        \o message.dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks
        \o message.numberOfFreeFloatingEtfShares
        \o message.filler46
        \o message.endKeyword

DecodeEtpTransferAgentBatchMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET filler10 == ReadBytes(dataSeqNumber.rest, 10) IN IF ~filler10.ok THEN Fail ELSE
    LET etfFlowNetAssetTotalAmount == ReadBytes(filler10.rest, 15) IN IF ~etfFlowNetAssetTotalAmount.ok THEN Fail ELSE
    LET etfForeignNetAssetValueAmount == ReadBytes(etfFlowNetAssetTotalAmount.rest, 15) IN IF ~etfForeignNetAssetValueAmount.ok THEN Fail ELSE
    LET etfNetAssetValueAmount == ReadBytes(etfForeignNetAssetValueAmount.rest, 9) IN IF ~etfNetAssetValueAmount.ok THEN Fail ELSE
    LET etfForeignFlowNetAssetTotalAmount == ReadBytes(etfNetAssetValueAmount.rest, 15) IN IF ~etfForeignFlowNetAssetTotalAmount.ok THEN Fail ELSE
    LET etfForeignNetAssetTotal == ReadBytes(etfForeignFlowNetAssetTotalAmount.rest, 15) IN IF ~etfForeignNetAssetTotal.ok THEN Fail ELSE
    LET etfForeignFinalNetAssetValue == ReadBytes(etfForeignNetAssetTotal.rest, 9) IN IF ~etfForeignFinalNetAssetValue.ok THEN Fail ELSE
    LET etfCuQuantity == ReadBytes(etfForeignFinalNetAssetValue.rest, 8) IN IF ~etfCuQuantity.ok THEN Fail ELSE
    LET previousDaysTaxBaseNav == ReadBytes(etfCuQuantity.rest, 9) IN IF ~previousDaysTaxBaseNav.ok THEN Fail ELSE
    LET previousDaysTaxBaseNavBeforeDividend == ReadBytes(previousDaysTaxBaseNav.rest, 9) IN IF ~previousDaysTaxBaseNavBeforeDividend.ok THEN Fail ELSE
    LET previousDaysCashDividendAmount == ReadBytes(previousDaysTaxBaseNavBeforeDividend.rest, 12) IN IF ~previousDaysCashDividendAmount.ok THEN Fail ELSE
    LET taxBaseNavAsOfTheDayBeforeThePreviousDay == ReadBytes(previousDaysCashDividendAmount.rest, 9) IN IF ~taxBaseNavAsOfTheDayBeforeThePreviousDay.ok THEN Fail ELSE
    LET previousDaysNonTaxableBasePriceForOverseasStocks == ReadBytes(taxBaseNavAsOfTheDayBeforeThePreviousDay.rest, 9) IN IF ~previousDaysNonTaxableBasePriceForOverseasStocks.ok THEN Fail ELSE
    LET previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks == ReadBytes(previousDaysNonTaxableBasePriceForOverseasStocks.rest, 9) IN IF ~previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks.ok THEN Fail ELSE
    LET dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks == ReadBytes(previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks.rest, 9) IN IF ~dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks.ok THEN Fail ELSE
    LET numberOfFreeFloatingEtfShares == ReadBytes(dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks.rest, 16) IN IF ~numberOfFreeFloatingEtfShares.ok THEN Fail ELSE
    LET filler46 == ReadBytes(numberOfFreeFloatingEtfShares.rest, 46) IN IF ~filler46.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler46.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                                           |-> isin.value,
         dataSeqNumber                                                  |-> dataSeqNumber.value,
         filler10                                                       |-> filler10.value,
         etfFlowNetAssetTotalAmount                                     |-> etfFlowNetAssetTotalAmount.value,
         etfForeignNetAssetValueAmount                                  |-> etfForeignNetAssetValueAmount.value,
         etfNetAssetValueAmount                                         |-> etfNetAssetValueAmount.value,
         etfForeignFlowNetAssetTotalAmount                              |-> etfForeignFlowNetAssetTotalAmount.value,
         etfForeignNetAssetTotal                                        |-> etfForeignNetAssetTotal.value,
         etfForeignFinalNetAssetValue                                   |-> etfForeignFinalNetAssetValue.value,
         etfCuQuantity                                                  |-> etfCuQuantity.value,
         previousDaysTaxBaseNav                                         |-> previousDaysTaxBaseNav.value,
         previousDaysTaxBaseNavBeforeDividend                           |-> previousDaysTaxBaseNavBeforeDividend.value,
         previousDaysCashDividendAmount                                 |-> previousDaysCashDividendAmount.value,
         taxBaseNavAsOfTheDayBeforeThePreviousDay                       |-> taxBaseNavAsOfTheDayBeforeThePreviousDay.value,
         previousDaysNonTaxableBasePriceForOverseasStocks               |-> previousDaysNonTaxableBasePriceForOverseasStocks.value,
         previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks |-> previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks.value,
         dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks      |-> dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks.value,
         numberOfFreeFloatingEtfShares                                  |-> numberOfFreeFloatingEtfShares.value,
         filler46                                                       |-> filler46.value,
         endKeyword                                                     |-> endKeyword.value ], endKeyword.rest)

ZeroEtpTransferAgentBatchMessage ==
    [ isin                                                           |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber                                                  |-> [i \in 1 .. 8 |-> 0],
      filler10                                                       |-> [i \in 1 .. 10 |-> 0],
      etfFlowNetAssetTotalAmount                                     |-> [i \in 1 .. 15 |-> 0],
      etfForeignNetAssetValueAmount                                  |-> [i \in 1 .. 15 |-> 0],
      etfNetAssetValueAmount                                         |-> [i \in 1 .. 9 |-> 0],
      etfForeignFlowNetAssetTotalAmount                              |-> [i \in 1 .. 15 |-> 0],
      etfForeignNetAssetTotal                                        |-> [i \in 1 .. 15 |-> 0],
      etfForeignFinalNetAssetValue                                   |-> [i \in 1 .. 9 |-> 0],
      etfCuQuantity                                                  |-> [i \in 1 .. 8 |-> 0],
      previousDaysTaxBaseNav                                         |-> [i \in 1 .. 9 |-> 0],
      previousDaysTaxBaseNavBeforeDividend                           |-> [i \in 1 .. 9 |-> 0],
      previousDaysCashDividendAmount                                 |-> [i \in 1 .. 12 |-> 0],
      taxBaseNavAsOfTheDayBeforeThePreviousDay                       |-> [i \in 1 .. 9 |-> 0],
      previousDaysNonTaxableBasePriceForOverseasStocks               |-> [i \in 1 .. 9 |-> 0],
      previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks |-> [i \in 1 .. 9 |-> 0],
      dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks      |-> [i \in 1 .. 9 |-> 0],
      numberOfFreeFloatingEtfShares                                  |-> [i \in 1 .. 16 |-> 0],
      filler46                                                       |-> [i \in 1 .. 46 |-> 0],
      endKeyword                                                     |-> [i \in 1 .. 1 |-> 0] ]

(* Etp Transfer Agent Batch Message at zero, then each field in turn at the values it is checked at *)
CheckedEtpTransferAgentBatchMessage ==
    { ZeroEtpTransferAgentBatchMessage }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.filler10 = one] : one \in Sample(10) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.etfFlowNetAssetTotalAmount = one] : one \in Sample(15) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.etfForeignNetAssetValueAmount = one] : one \in Sample(15) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.etfNetAssetValueAmount = one] : one \in Sample(9) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.etfForeignFlowNetAssetTotalAmount = one] : one \in Sample(15) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.etfForeignNetAssetTotal = one] : one \in Sample(15) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.etfForeignFinalNetAssetValue = one] : one \in Sample(9) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.etfCuQuantity = one] : one \in Sample(8) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.previousDaysTaxBaseNav = one] : one \in Sample(9) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.previousDaysTaxBaseNavBeforeDividend = one] : one \in Sample(9) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.previousDaysCashDividendAmount = one] : one \in Sample(12) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.taxBaseNavAsOfTheDayBeforeThePreviousDay = one] : one \in Sample(9) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.previousDaysNonTaxableBasePriceForOverseasStocks = one] : one \in Sample(9) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks = one] : one \in Sample(9) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks = one] : one \in Sample(9) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.numberOfFreeFloatingEtfShares = one] : one \in Sample(16) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.filler46 = one] : one \in Sample(46) }
        \cup { [ZeroEtpTransferAgentBatchMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etf Risk Appraisement Message: 195 bytes                                *)
(***************************************************************************)

EtfRiskAppraisementMessage ==
    [ isin                                        : Sample(12),
      dataSeqNumber                               : Sample(8),
      date                                        : Sample(8),
      officeConsignmentCompanysRegistrationNumber : Sample(3),
      nameOfCounterparty                          : Sample(50),
      otcDerivativesType                          : Sample(1),
      netAssetsAmount                             : Sample(15),
      totalDangerExposureAmount                   : Sample(15),
      securityAppraisalAmount                     : Sample(15),
      securityRate                                : Sample(7),
      riskAppraisalAmount                         : Sample(15),
      riskAppraisalAmountRate                     : Sample(7),
      filler38                                    : Sample(38),
      endKeyword                                  : Sample(1) ]

EncodeEtfRiskAppraisementMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.date
        \o message.officeConsignmentCompanysRegistrationNumber
        \o message.nameOfCounterparty
        \o message.otcDerivativesType
        \o message.netAssetsAmount
        \o message.totalDangerExposureAmount
        \o message.securityAppraisalAmount
        \o message.securityRate
        \o message.riskAppraisalAmount
        \o message.riskAppraisalAmountRate
        \o message.filler38
        \o message.endKeyword

DecodeEtfRiskAppraisementMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET date == ReadBytes(dataSeqNumber.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET officeConsignmentCompanysRegistrationNumber == ReadBytes(date.rest, 3) IN IF ~officeConsignmentCompanysRegistrationNumber.ok THEN Fail ELSE
    LET nameOfCounterparty == ReadBytes(officeConsignmentCompanysRegistrationNumber.rest, 50) IN IF ~nameOfCounterparty.ok THEN Fail ELSE
    LET otcDerivativesType == ReadBytes(nameOfCounterparty.rest, 1) IN IF ~otcDerivativesType.ok THEN Fail ELSE
    LET netAssetsAmount == ReadBytes(otcDerivativesType.rest, 15) IN IF ~netAssetsAmount.ok THEN Fail ELSE
    LET totalDangerExposureAmount == ReadBytes(netAssetsAmount.rest, 15) IN IF ~totalDangerExposureAmount.ok THEN Fail ELSE
    LET securityAppraisalAmount == ReadBytes(totalDangerExposureAmount.rest, 15) IN IF ~securityAppraisalAmount.ok THEN Fail ELSE
    LET securityRate == ReadBytes(securityAppraisalAmount.rest, 7) IN IF ~securityRate.ok THEN Fail ELSE
    LET riskAppraisalAmount == ReadBytes(securityRate.rest, 15) IN IF ~riskAppraisalAmount.ok THEN Fail ELSE
    LET riskAppraisalAmountRate == ReadBytes(riskAppraisalAmount.rest, 7) IN IF ~riskAppraisalAmountRate.ok THEN Fail ELSE
    LET filler38 == ReadBytes(riskAppraisalAmountRate.rest, 38) IN IF ~filler38.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler38.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                        |-> isin.value,
         dataSeqNumber                               |-> dataSeqNumber.value,
         date                                        |-> date.value,
         officeConsignmentCompanysRegistrationNumber |-> officeConsignmentCompanysRegistrationNumber.value,
         nameOfCounterparty                          |-> nameOfCounterparty.value,
         otcDerivativesType                          |-> otcDerivativesType.value,
         netAssetsAmount                             |-> netAssetsAmount.value,
         totalDangerExposureAmount                   |-> totalDangerExposureAmount.value,
         securityAppraisalAmount                     |-> securityAppraisalAmount.value,
         securityRate                                |-> securityRate.value,
         riskAppraisalAmount                         |-> riskAppraisalAmount.value,
         riskAppraisalAmountRate                     |-> riskAppraisalAmountRate.value,
         filler38                                    |-> filler38.value,
         endKeyword                                  |-> endKeyword.value ], endKeyword.rest)

ZeroEtfRiskAppraisementMessage ==
    [ isin                                        |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber                               |-> [i \in 1 .. 8 |-> 0],
      date                                        |-> [i \in 1 .. 8 |-> 0],
      officeConsignmentCompanysRegistrationNumber |-> [i \in 1 .. 3 |-> 0],
      nameOfCounterparty                          |-> [i \in 1 .. 50 |-> 0],
      otcDerivativesType                          |-> [i \in 1 .. 1 |-> 0],
      netAssetsAmount                             |-> [i \in 1 .. 15 |-> 0],
      totalDangerExposureAmount                   |-> [i \in 1 .. 15 |-> 0],
      securityAppraisalAmount                     |-> [i \in 1 .. 15 |-> 0],
      securityRate                                |-> [i \in 1 .. 7 |-> 0],
      riskAppraisalAmount                         |-> [i \in 1 .. 15 |-> 0],
      riskAppraisalAmountRate                     |-> [i \in 1 .. 7 |-> 0],
      filler38                                    |-> [i \in 1 .. 38 |-> 0],
      endKeyword                                  |-> [i \in 1 .. 1 |-> 0] ]

(* Etf Risk Appraisement Message at zero, then each field in turn at the values it is checked at *)
CheckedEtfRiskAppraisementMessage ==
    { ZeroEtfRiskAppraisementMessage }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.officeConsignmentCompanysRegistrationNumber = one] : one \in Sample(3) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.nameOfCounterparty = one] : one \in Sample(50) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.otcDerivativesType = one] : one \in Sample(1) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.netAssetsAmount = one] : one \in Sample(15) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.totalDangerExposureAmount = one] : one \in Sample(15) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.securityAppraisalAmount = one] : one \in Sample(15) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.securityRate = one] : one \in Sample(7) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.riskAppraisalAmount = one] : one \in Sample(15) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.riskAppraisalAmountRate = one] : one \in Sample(7) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.filler38 = one] : one \in Sample(38) }
        \cup { [ZeroEtfRiskAppraisementMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Synthetic Etf Constituents Message: 195 bytes                           *)
(***************************************************************************)

SyntheticEtfConstituentsMessage ==
    [ isin                                        : Sample(12),
      dataSeqNumber                               : Sample(8),
      date                                        : Sample(8),
      officeConsignmentCompanysRegistrationNumber : Sample(3),
      compositionConstituentsNumber               : Sample(4),
      compositionConstituentsCode                 : Sample(12),
      compositionConstituentsName                 : Sample(80),
      compositionRatio                            : Sample(7),
      filler60                                    : Sample(60),
      endKeyword                                  : Sample(1) ]

EncodeSyntheticEtfConstituentsMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.date
        \o message.officeConsignmentCompanysRegistrationNumber
        \o message.compositionConstituentsNumber
        \o message.compositionConstituentsCode
        \o message.compositionConstituentsName
        \o message.compositionRatio
        \o message.filler60
        \o message.endKeyword

DecodeSyntheticEtfConstituentsMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET date == ReadBytes(dataSeqNumber.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET officeConsignmentCompanysRegistrationNumber == ReadBytes(date.rest, 3) IN IF ~officeConsignmentCompanysRegistrationNumber.ok THEN Fail ELSE
    LET compositionConstituentsNumber == ReadBytes(officeConsignmentCompanysRegistrationNumber.rest, 4) IN IF ~compositionConstituentsNumber.ok THEN Fail ELSE
    LET compositionConstituentsCode == ReadBytes(compositionConstituentsNumber.rest, 12) IN IF ~compositionConstituentsCode.ok THEN Fail ELSE
    LET compositionConstituentsName == ReadBytes(compositionConstituentsCode.rest, 80) IN IF ~compositionConstituentsName.ok THEN Fail ELSE
    LET compositionRatio == ReadBytes(compositionConstituentsName.rest, 7) IN IF ~compositionRatio.ok THEN Fail ELSE
    LET filler60 == ReadBytes(compositionRatio.rest, 60) IN IF ~filler60.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler60.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                        |-> isin.value,
         dataSeqNumber                               |-> dataSeqNumber.value,
         date                                        |-> date.value,
         officeConsignmentCompanysRegistrationNumber |-> officeConsignmentCompanysRegistrationNumber.value,
         compositionConstituentsNumber               |-> compositionConstituentsNumber.value,
         compositionConstituentsCode                 |-> compositionConstituentsCode.value,
         compositionConstituentsName                 |-> compositionConstituentsName.value,
         compositionRatio                            |-> compositionRatio.value,
         filler60                                    |-> filler60.value,
         endKeyword                                  |-> endKeyword.value ], endKeyword.rest)

ZeroSyntheticEtfConstituentsMessage ==
    [ isin                                        |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber                               |-> [i \in 1 .. 8 |-> 0],
      date                                        |-> [i \in 1 .. 8 |-> 0],
      officeConsignmentCompanysRegistrationNumber |-> [i \in 1 .. 3 |-> 0],
      compositionConstituentsNumber               |-> [i \in 1 .. 4 |-> 0],
      compositionConstituentsCode                 |-> [i \in 1 .. 12 |-> 0],
      compositionConstituentsName                 |-> [i \in 1 .. 80 |-> 0],
      compositionRatio                            |-> [i \in 1 .. 7 |-> 0],
      filler60                                    |-> [i \in 1 .. 60 |-> 0],
      endKeyword                                  |-> [i \in 1 .. 1 |-> 0] ]

(* Synthetic Etf Constituents Message at zero, then each field in turn at the values it is checked at *)
CheckedSyntheticEtfConstituentsMessage ==
    { ZeroSyntheticEtfConstituentsMessage }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.officeConsignmentCompanysRegistrationNumber = one] : one \in Sample(3) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.compositionConstituentsNumber = one] : one \in Sample(4) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.compositionConstituentsCode = one] : one \in Sample(12) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.compositionConstituentsName = one] : one \in Sample(80) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.compositionRatio = one] : one \in Sample(7) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.filler60 = one] : one \in Sample(60) }
        \cup { [ZeroSyntheticEtfConstituentsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Elw Investment Indicator Sensitivity Message: 105 bytes                 *)
(***************************************************************************)

ElwInvestmentIndicatorSensitivityMessage ==
    [ isin                    : Sample(12),
      time                    : Sample(6),
      theoreticalWarrantPrice : Sample(10),
      sensitivityDeltaSign    : Sample(1),
      sensitivityDelta        : Sample(7),
      sensitivityGammaSign    : Sample(1),
      sensitivityGamma        : Sample(7),
      sensitivityThetaSign    : Sample(1),
      sensitivityTheta        : Sample(12),
      sensitivityVegaSign     : Sample(1),
      sensitivityVega         : Sample(12),
      sensitivityRhoSign      : Sample(1),
      sensitivityRho          : Sample(12),
      intrinsicVolatility     : Sample(5),
      prerequisiteCost        : Sample(10),
      filler6                 : Sample(6),
      endKeyword              : Sample(1) ]

EncodeElwInvestmentIndicatorSensitivityMessage(message) ==
    message.isin
        \o message.time
        \o message.theoreticalWarrantPrice
        \o message.sensitivityDeltaSign
        \o message.sensitivityDelta
        \o message.sensitivityGammaSign
        \o message.sensitivityGamma
        \o message.sensitivityThetaSign
        \o message.sensitivityTheta
        \o message.sensitivityVegaSign
        \o message.sensitivityVega
        \o message.sensitivityRhoSign
        \o message.sensitivityRho
        \o message.intrinsicVolatility
        \o message.prerequisiteCost
        \o message.filler6
        \o message.endKeyword

DecodeElwInvestmentIndicatorSensitivityMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET time == ReadBytes(isin.rest, 6) IN IF ~time.ok THEN Fail ELSE
    LET theoreticalWarrantPrice == ReadBytes(time.rest, 10) IN IF ~theoreticalWarrantPrice.ok THEN Fail ELSE
    LET sensitivityDeltaSign == ReadBytes(theoreticalWarrantPrice.rest, 1) IN IF ~sensitivityDeltaSign.ok THEN Fail ELSE
    LET sensitivityDelta == ReadBytes(sensitivityDeltaSign.rest, 7) IN IF ~sensitivityDelta.ok THEN Fail ELSE
    LET sensitivityGammaSign == ReadBytes(sensitivityDelta.rest, 1) IN IF ~sensitivityGammaSign.ok THEN Fail ELSE
    LET sensitivityGamma == ReadBytes(sensitivityGammaSign.rest, 7) IN IF ~sensitivityGamma.ok THEN Fail ELSE
    LET sensitivityThetaSign == ReadBytes(sensitivityGamma.rest, 1) IN IF ~sensitivityThetaSign.ok THEN Fail ELSE
    LET sensitivityTheta == ReadBytes(sensitivityThetaSign.rest, 12) IN IF ~sensitivityTheta.ok THEN Fail ELSE
    LET sensitivityVegaSign == ReadBytes(sensitivityTheta.rest, 1) IN IF ~sensitivityVegaSign.ok THEN Fail ELSE
    LET sensitivityVega == ReadBytes(sensitivityVegaSign.rest, 12) IN IF ~sensitivityVega.ok THEN Fail ELSE
    LET sensitivityRhoSign == ReadBytes(sensitivityVega.rest, 1) IN IF ~sensitivityRhoSign.ok THEN Fail ELSE
    LET sensitivityRho == ReadBytes(sensitivityRhoSign.rest, 12) IN IF ~sensitivityRho.ok THEN Fail ELSE
    LET intrinsicVolatility == ReadBytes(sensitivityRho.rest, 5) IN IF ~intrinsicVolatility.ok THEN Fail ELSE
    LET prerequisiteCost == ReadBytes(intrinsicVolatility.rest, 10) IN IF ~prerequisiteCost.ok THEN Fail ELSE
    LET filler6 == ReadBytes(prerequisiteCost.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler6.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                    |-> isin.value,
         time                    |-> time.value,
         theoreticalWarrantPrice |-> theoreticalWarrantPrice.value,
         sensitivityDeltaSign    |-> sensitivityDeltaSign.value,
         sensitivityDelta        |-> sensitivityDelta.value,
         sensitivityGammaSign    |-> sensitivityGammaSign.value,
         sensitivityGamma        |-> sensitivityGamma.value,
         sensitivityThetaSign    |-> sensitivityThetaSign.value,
         sensitivityTheta        |-> sensitivityTheta.value,
         sensitivityVegaSign     |-> sensitivityVegaSign.value,
         sensitivityVega         |-> sensitivityVega.value,
         sensitivityRhoSign      |-> sensitivityRhoSign.value,
         sensitivityRho          |-> sensitivityRho.value,
         intrinsicVolatility     |-> intrinsicVolatility.value,
         prerequisiteCost        |-> prerequisiteCost.value,
         filler6                 |-> filler6.value,
         endKeyword              |-> endKeyword.value ], endKeyword.rest)

ZeroElwInvestmentIndicatorSensitivityMessage ==
    [ isin                    |-> [i \in 1 .. 12 |-> 0],
      time                    |-> [i \in 1 .. 6 |-> 0],
      theoreticalWarrantPrice |-> [i \in 1 .. 10 |-> 0],
      sensitivityDeltaSign    |-> [i \in 1 .. 1 |-> 0],
      sensitivityDelta        |-> [i \in 1 .. 7 |-> 0],
      sensitivityGammaSign    |-> [i \in 1 .. 1 |-> 0],
      sensitivityGamma        |-> [i \in 1 .. 7 |-> 0],
      sensitivityThetaSign    |-> [i \in 1 .. 1 |-> 0],
      sensitivityTheta        |-> [i \in 1 .. 12 |-> 0],
      sensitivityVegaSign     |-> [i \in 1 .. 1 |-> 0],
      sensitivityVega         |-> [i \in 1 .. 12 |-> 0],
      sensitivityRhoSign      |-> [i \in 1 .. 1 |-> 0],
      sensitivityRho          |-> [i \in 1 .. 12 |-> 0],
      intrinsicVolatility     |-> [i \in 1 .. 5 |-> 0],
      prerequisiteCost        |-> [i \in 1 .. 10 |-> 0],
      filler6                 |-> [i \in 1 .. 6 |-> 0],
      endKeyword              |-> [i \in 1 .. 1 |-> 0] ]

(* Elw Investment Indicator Sensitivity Message at zero, then each field in turn at the values it is checked at *)
CheckedElwInvestmentIndicatorSensitivityMessage ==
    { ZeroElwInvestmentIndicatorSensitivityMessage }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.theoreticalWarrantPrice = one] : one \in Sample(10) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityDeltaSign = one] : one \in Sample(1) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityDelta = one] : one \in Sample(7) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityGammaSign = one] : one \in Sample(1) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityGamma = one] : one \in Sample(7) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityThetaSign = one] : one \in Sample(1) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityTheta = one] : one \in Sample(12) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityVegaSign = one] : one \in Sample(1) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityVega = one] : one \in Sample(12) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityRhoSign = one] : one \in Sample(1) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.sensitivityRho = one] : one \in Sample(12) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.intrinsicVolatility = one] : one \in Sample(5) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.prerequisiteCost = one] : one \in Sample(10) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroElwInvestmentIndicatorSensitivityMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Implied Volatility Entry: 17 bytes                                      *)
(***************************************************************************)

ImpliedVolatilityEntry ==
    [ isin              : Sample(12),
      impliedVolatility : Sample(5) ]

EncodeImpliedVolatilityEntry(message) ==
    message.isin
        \o message.impliedVolatility

DecodeImpliedVolatilityEntry(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET impliedVolatility == ReadBytes(isin.rest, 5) IN IF ~impliedVolatility.ok THEN Fail ELSE
    Ok([ isin              |-> isin.value,
         impliedVolatility |-> impliedVolatility.value ], impliedVolatility.rest)

ZeroImpliedVolatilityEntry ==
    [ isin              |-> [i \in 1 .. 12 |-> 0],
      impliedVolatility |-> [i \in 1 .. 5 |-> 0] ]

(* Implied Volatility Entry at zero, then each field in turn at the values it is checked at *)
CheckedImpliedVolatilityEntry ==
    { ZeroImpliedVolatilityEntry }
        \cup { [ZeroImpliedVolatilityEntry EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroImpliedVolatilityEntry EXCEPT !.impliedVolatility = one] : one \in Sample(5) }

(* A run of Implied Volatility Entry, written one after another *)
RECURSIVE EncodeImpliedVolatilityEntryList(_)
EncodeImpliedVolatilityEntryList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeImpliedVolatilityEntry(Head(messages)) \o EncodeImpliedVolatilityEntryList(Tail(messages))

(* As many Implied Volatility Entry as the field that counts them says *)
RECURSIVE ReadImpliedVolatilityEntryList(_, _)
ReadImpliedVolatilityEntryList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeImpliedVolatilityEntry(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadImpliedVolatilityEntryList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Implied Volatility Entry of each kind, for the lists that carry them *)
OneImpliedVolatilityEntry == { ZeroImpliedVolatilityEntry }

(* The 50 slots a run of Implied Volatility Entry is written as, whatever the field beside it says are in use *)
SlotsImpliedVolatilityEntry == { [i \in 1 .. 50 |-> one] : one \in OneImpliedVolatilityEntry }

(***************************************************************************)
(* Elw Lp Quotes Implied Volatility Message                                *)
(***************************************************************************)

ElwLpQuotesImpliedVolatilityMessage ==
    [ time                   : Sample(6),
      impliedVolatilityEntry : SlotsImpliedVolatilityEntry,
      filler8                : Sample(8),
      endKeyword             : Sample(1) ]

EncodeElwLpQuotesImpliedVolatilityMessage(message) ==
    message.time
        \o EncodeImpliedVolatilityEntryList(message.impliedVolatilityEntry)
        \o message.filler8
        \o message.endKeyword

DecodeElwLpQuotesImpliedVolatilityMessage(bytes) ==
    LET time == ReadBytes(bytes, 6) IN IF ~time.ok THEN Fail ELSE
    LET impliedVolatilityEntry == ReadImpliedVolatilityEntryList(time.rest, 50) IN IF ~impliedVolatilityEntry.ok THEN Fail ELSE
    LET filler8 == ReadBytes(impliedVolatilityEntry.rest, 8) IN IF ~filler8.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler8.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ time                   |-> time.value,
         impliedVolatilityEntry |-> impliedVolatilityEntry.value,
         filler8                |-> filler8.value,
         endKeyword             |-> endKeyword.value ], endKeyword.rest)

ZeroElwLpQuotesImpliedVolatilityMessage ==
    [ time                   |-> [i \in 1 .. 6 |-> 0],
      impliedVolatilityEntry |-> [i \in 1 .. 50 |-> ZeroImpliedVolatilityEntry],
      filler8                |-> [i \in 1 .. 8 |-> 0],
      endKeyword             |-> [i \in 1 .. 1 |-> 0] ]

(* Elw Lp Quotes Implied Volatility Message at zero, then each field in turn at the values it is checked at *)
CheckedElwLpQuotesImpliedVolatilityMessage ==
    { ZeroElwLpQuotesImpliedVolatilityMessage }
        \cup { [ZeroElwLpQuotesImpliedVolatilityMessage EXCEPT !.time = one] : one \in Sample(6) }
        \cup { [ZeroElwLpQuotesImpliedVolatilityMessage EXCEPT !.impliedVolatilityEntry = one] : one \in SlotsImpliedVolatilityEntry }
        \cup { [ZeroElwLpQuotesImpliedVolatilityMessage EXCEPT !.filler8 = one] : one \in Sample(8) }
        \cup { [ZeroElwLpQuotesImpliedVolatilityMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etn Iiv Message: 65 bytes                                               *)
(***************************************************************************)

EtnIivMessage ==
    [ isin                     : Sample(12),
      hours                    : Sample(6),
      previousDaysIv           : Sample(9),
      duringMarketHoursFinalIv : Sample(9),
      filler28                 : Sample(28),
      endKeyword               : Sample(1) ]

EncodeEtnIivMessage(message) ==
    message.isin
        \o message.hours
        \o message.previousDaysIv
        \o message.duringMarketHoursFinalIv
        \o message.filler28
        \o message.endKeyword

DecodeEtnIivMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET hours == ReadBytes(isin.rest, 6) IN IF ~hours.ok THEN Fail ELSE
    LET previousDaysIv == ReadBytes(hours.rest, 9) IN IF ~previousDaysIv.ok THEN Fail ELSE
    LET duringMarketHoursFinalIv == ReadBytes(previousDaysIv.rest, 9) IN IF ~duringMarketHoursFinalIv.ok THEN Fail ELSE
    LET filler28 == ReadBytes(duringMarketHoursFinalIv.rest, 28) IN IF ~filler28.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler28.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                     |-> isin.value,
         hours                    |-> hours.value,
         previousDaysIv           |-> previousDaysIv.value,
         duringMarketHoursFinalIv |-> duringMarketHoursFinalIv.value,
         filler28                 |-> filler28.value,
         endKeyword               |-> endKeyword.value ], endKeyword.rest)

ZeroEtnIivMessage ==
    [ isin                     |-> [i \in 1 .. 12 |-> 0],
      hours                    |-> [i \in 1 .. 6 |-> 0],
      previousDaysIv           |-> [i \in 1 .. 9 |-> 0],
      duringMarketHoursFinalIv |-> [i \in 1 .. 9 |-> 0],
      filler28                 |-> [i \in 1 .. 28 |-> 0],
      endKeyword               |-> [i \in 1 .. 1 |-> 0] ]

(* Etn Iiv Message at zero, then each field in turn at the values it is checked at *)
CheckedEtnIivMessage ==
    { ZeroEtnIivMessage }
        \cup { [ZeroEtnIivMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtnIivMessage EXCEPT !.hours = one] : one \in Sample(6) }
        \cup { [ZeroEtnIivMessage EXCEPT !.previousDaysIv = one] : one \in Sample(9) }
        \cup { [ZeroEtnIivMessage EXCEPT !.duringMarketHoursFinalIv = one] : one \in Sample(9) }
        \cup { [ZeroEtnIivMessage EXCEPT !.filler28 = one] : one \in Sample(28) }
        \cup { [ZeroEtnIivMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etn Disparate Ratio Message: 95 bytes                                   *)
(***************************************************************************)

EtnDisparateRatioMessage ==
    [ isin               : Sample(12),
      seqNumber          : Sample(8),
      date               : Sample(8),
      disparateRatioSign : Sample(1),
      disparateRatio     : Sample(9),
      filler56           : Sample(56),
      endKeyword         : Sample(1) ]

EncodeEtnDisparateRatioMessage(message) ==
    message.isin
        \o message.seqNumber
        \o message.date
        \o message.disparateRatioSign
        \o message.disparateRatio
        \o message.filler56
        \o message.endKeyword

DecodeEtnDisparateRatioMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET seqNumber == ReadBytes(isin.rest, 8) IN IF ~seqNumber.ok THEN Fail ELSE
    LET date == ReadBytes(seqNumber.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET disparateRatioSign == ReadBytes(date.rest, 1) IN IF ~disparateRatioSign.ok THEN Fail ELSE
    LET disparateRatio == ReadBytes(disparateRatioSign.rest, 9) IN IF ~disparateRatio.ok THEN Fail ELSE
    LET filler56 == ReadBytes(disparateRatio.rest, 56) IN IF ~filler56.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler56.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin               |-> isin.value,
         seqNumber          |-> seqNumber.value,
         date               |-> date.value,
         disparateRatioSign |-> disparateRatioSign.value,
         disparateRatio     |-> disparateRatio.value,
         filler56           |-> filler56.value,
         endKeyword         |-> endKeyword.value ], endKeyword.rest)

ZeroEtnDisparateRatioMessage ==
    [ isin               |-> [i \in 1 .. 12 |-> 0],
      seqNumber          |-> [i \in 1 .. 8 |-> 0],
      date               |-> [i \in 1 .. 8 |-> 0],
      disparateRatioSign |-> [i \in 1 .. 1 |-> 0],
      disparateRatio     |-> [i \in 1 .. 9 |-> 0],
      filler56           |-> [i \in 1 .. 56 |-> 0],
      endKeyword         |-> [i \in 1 .. 1 |-> 0] ]

(* Etn Disparate Ratio Message at zero, then each field in turn at the values it is checked at *)
CheckedEtnDisparateRatioMessage ==
    { ZeroEtnDisparateRatioMessage }
        \cup { [ZeroEtnDisparateRatioMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtnDisparateRatioMessage EXCEPT !.seqNumber = one] : one \in Sample(8) }
        \cup { [ZeroEtnDisparateRatioMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroEtnDisparateRatioMessage EXCEPT !.disparateRatioSign = one] : one \in Sample(1) }
        \cup { [ZeroEtnDisparateRatioMessage EXCEPT !.disparateRatio = one] : one \in Sample(9) }
        \cup { [ZeroEtnDisparateRatioMessage EXCEPT !.filler56 = one] : one \in Sample(56) }
        \cup { [ZeroEtnDisparateRatioMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etn Transfer Agent Batch Message: 125 bytes                             *)
(***************************************************************************)

EtnTransferAgentBatchMessage ==
    [ isin                                        : Sample(12),
      seqNumber                                   : Sample(8),
      finalIndexValue                             : Sample(9),
      indexValueInSumOfMoney                      : Sample(15),
      previousDaysTaxableBasicPrice               : Sample(9),
      previousDaysTaxableBasicPriceBeforeDividend : Sample(9),
      previousDaysCashDividendPrice               : Sample(12),
      aDayBeforePreviousDaysTaxableBasicPrice     : Sample(9),
      volatilityFuturesType                       : Sample(2),
      minimumQuantityOfCall                       : Sample(10),
      interestRateOfCall                          : Sample(10),
      expenses                                    : Sample(9),
      filler10                                    : Sample(10),
      endKeyword                                  : Sample(1) ]

EncodeEtnTransferAgentBatchMessage(message) ==
    message.isin
        \o message.seqNumber
        \o message.finalIndexValue
        \o message.indexValueInSumOfMoney
        \o message.previousDaysTaxableBasicPrice
        \o message.previousDaysTaxableBasicPriceBeforeDividend
        \o message.previousDaysCashDividendPrice
        \o message.aDayBeforePreviousDaysTaxableBasicPrice
        \o message.volatilityFuturesType
        \o message.minimumQuantityOfCall
        \o message.interestRateOfCall
        \o message.expenses
        \o message.filler10
        \o message.endKeyword

DecodeEtnTransferAgentBatchMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET seqNumber == ReadBytes(isin.rest, 8) IN IF ~seqNumber.ok THEN Fail ELSE
    LET finalIndexValue == ReadBytes(seqNumber.rest, 9) IN IF ~finalIndexValue.ok THEN Fail ELSE
    LET indexValueInSumOfMoney == ReadBytes(finalIndexValue.rest, 15) IN IF ~indexValueInSumOfMoney.ok THEN Fail ELSE
    LET previousDaysTaxableBasicPrice == ReadBytes(indexValueInSumOfMoney.rest, 9) IN IF ~previousDaysTaxableBasicPrice.ok THEN Fail ELSE
    LET previousDaysTaxableBasicPriceBeforeDividend == ReadBytes(previousDaysTaxableBasicPrice.rest, 9) IN IF ~previousDaysTaxableBasicPriceBeforeDividend.ok THEN Fail ELSE
    LET previousDaysCashDividendPrice == ReadBytes(previousDaysTaxableBasicPriceBeforeDividend.rest, 12) IN IF ~previousDaysCashDividendPrice.ok THEN Fail ELSE
    LET aDayBeforePreviousDaysTaxableBasicPrice == ReadBytes(previousDaysCashDividendPrice.rest, 9) IN IF ~aDayBeforePreviousDaysTaxableBasicPrice.ok THEN Fail ELSE
    LET volatilityFuturesType == ReadBytes(aDayBeforePreviousDaysTaxableBasicPrice.rest, 2) IN IF ~volatilityFuturesType.ok THEN Fail ELSE
    LET minimumQuantityOfCall == ReadBytes(volatilityFuturesType.rest, 10) IN IF ~minimumQuantityOfCall.ok THEN Fail ELSE
    LET interestRateOfCall == ReadBytes(minimumQuantityOfCall.rest, 10) IN IF ~interestRateOfCall.ok THEN Fail ELSE
    LET expenses == ReadBytes(interestRateOfCall.rest, 9) IN IF ~expenses.ok THEN Fail ELSE
    LET filler10 == ReadBytes(expenses.rest, 10) IN IF ~filler10.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler10.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                        |-> isin.value,
         seqNumber                                   |-> seqNumber.value,
         finalIndexValue                             |-> finalIndexValue.value,
         indexValueInSumOfMoney                      |-> indexValueInSumOfMoney.value,
         previousDaysTaxableBasicPrice               |-> previousDaysTaxableBasicPrice.value,
         previousDaysTaxableBasicPriceBeforeDividend |-> previousDaysTaxableBasicPriceBeforeDividend.value,
         previousDaysCashDividendPrice               |-> previousDaysCashDividendPrice.value,
         aDayBeforePreviousDaysTaxableBasicPrice     |-> aDayBeforePreviousDaysTaxableBasicPrice.value,
         volatilityFuturesType                       |-> volatilityFuturesType.value,
         minimumQuantityOfCall                       |-> minimumQuantityOfCall.value,
         interestRateOfCall                          |-> interestRateOfCall.value,
         expenses                                    |-> expenses.value,
         filler10                                    |-> filler10.value,
         endKeyword                                  |-> endKeyword.value ], endKeyword.rest)

ZeroEtnTransferAgentBatchMessage ==
    [ isin                                        |-> [i \in 1 .. 12 |-> 0],
      seqNumber                                   |-> [i \in 1 .. 8 |-> 0],
      finalIndexValue                             |-> [i \in 1 .. 9 |-> 0],
      indexValueInSumOfMoney                      |-> [i \in 1 .. 15 |-> 0],
      previousDaysTaxableBasicPrice               |-> [i \in 1 .. 9 |-> 0],
      previousDaysTaxableBasicPriceBeforeDividend |-> [i \in 1 .. 9 |-> 0],
      previousDaysCashDividendPrice               |-> [i \in 1 .. 12 |-> 0],
      aDayBeforePreviousDaysTaxableBasicPrice     |-> [i \in 1 .. 9 |-> 0],
      volatilityFuturesType                       |-> [i \in 1 .. 2 |-> 0],
      minimumQuantityOfCall                       |-> [i \in 1 .. 10 |-> 0],
      interestRateOfCall                          |-> [i \in 1 .. 10 |-> 0],
      expenses                                    |-> [i \in 1 .. 9 |-> 0],
      filler10                                    |-> [i \in 1 .. 10 |-> 0],
      endKeyword                                  |-> [i \in 1 .. 1 |-> 0] ]

(* Etn Transfer Agent Batch Message at zero, then each field in turn at the values it is checked at *)
CheckedEtnTransferAgentBatchMessage ==
    { ZeroEtnTransferAgentBatchMessage }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.seqNumber = one] : one \in Sample(8) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.finalIndexValue = one] : one \in Sample(9) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.indexValueInSumOfMoney = one] : one \in Sample(15) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.previousDaysTaxableBasicPrice = one] : one \in Sample(9) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.previousDaysTaxableBasicPriceBeforeDividend = one] : one \in Sample(9) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.previousDaysCashDividendPrice = one] : one \in Sample(12) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.aDayBeforePreviousDaysTaxableBasicPrice = one] : one \in Sample(9) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.volatilityFuturesType = one] : one \in Sample(2) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.minimumQuantityOfCall = one] : one \in Sample(10) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.interestRateOfCall = one] : one \in Sample(10) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.expenses = one] : one \in Sample(9) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.filler10 = one] : one \in Sample(10) }
        \cup { [ZeroEtnTransferAgentBatchMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Etn Index Constituents Message: 195 bytes                               *)
(***************************************************************************)

EtnIndexConstituentsMessage ==
    [ isin                                        : Sample(12),
      dataSeqNumber                               : Sample(8),
      date                                        : Sample(8),
      officeConsignmentCompanysRegistrationNumber : Sample(3),
      numberOfCompositionConstituents             : Sample(4),
      compositionConstituentsCode                 : Sample(12),
      nameOfCompositionConstituents               : Sample(80),
      compositionRate                             : Sample(7),
      filler60                                    : Sample(60),
      endKeyword                                  : Sample(1) ]

EncodeEtnIndexConstituentsMessage(message) ==
    message.isin
        \o message.dataSeqNumber
        \o message.date
        \o message.officeConsignmentCompanysRegistrationNumber
        \o message.numberOfCompositionConstituents
        \o message.compositionConstituentsCode
        \o message.nameOfCompositionConstituents
        \o message.compositionRate
        \o message.filler60
        \o message.endKeyword

DecodeEtnIndexConstituentsMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET dataSeqNumber == ReadBytes(isin.rest, 8) IN IF ~dataSeqNumber.ok THEN Fail ELSE
    LET date == ReadBytes(dataSeqNumber.rest, 8) IN IF ~date.ok THEN Fail ELSE
    LET officeConsignmentCompanysRegistrationNumber == ReadBytes(date.rest, 3) IN IF ~officeConsignmentCompanysRegistrationNumber.ok THEN Fail ELSE
    LET numberOfCompositionConstituents == ReadBytes(officeConsignmentCompanysRegistrationNumber.rest, 4) IN IF ~numberOfCompositionConstituents.ok THEN Fail ELSE
    LET compositionConstituentsCode == ReadBytes(numberOfCompositionConstituents.rest, 12) IN IF ~compositionConstituentsCode.ok THEN Fail ELSE
    LET nameOfCompositionConstituents == ReadBytes(compositionConstituentsCode.rest, 80) IN IF ~nameOfCompositionConstituents.ok THEN Fail ELSE
    LET compositionRate == ReadBytes(nameOfCompositionConstituents.rest, 7) IN IF ~compositionRate.ok THEN Fail ELSE
    LET filler60 == ReadBytes(compositionRate.rest, 60) IN IF ~filler60.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler60.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                                        |-> isin.value,
         dataSeqNumber                               |-> dataSeqNumber.value,
         date                                        |-> date.value,
         officeConsignmentCompanysRegistrationNumber |-> officeConsignmentCompanysRegistrationNumber.value,
         numberOfCompositionConstituents             |-> numberOfCompositionConstituents.value,
         compositionConstituentsCode                 |-> compositionConstituentsCode.value,
         nameOfCompositionConstituents               |-> nameOfCompositionConstituents.value,
         compositionRate                             |-> compositionRate.value,
         filler60                                    |-> filler60.value,
         endKeyword                                  |-> endKeyword.value ], endKeyword.rest)

ZeroEtnIndexConstituentsMessage ==
    [ isin                                        |-> [i \in 1 .. 12 |-> 0],
      dataSeqNumber                               |-> [i \in 1 .. 8 |-> 0],
      date                                        |-> [i \in 1 .. 8 |-> 0],
      officeConsignmentCompanysRegistrationNumber |-> [i \in 1 .. 3 |-> 0],
      numberOfCompositionConstituents             |-> [i \in 1 .. 4 |-> 0],
      compositionConstituentsCode                 |-> [i \in 1 .. 12 |-> 0],
      nameOfCompositionConstituents               |-> [i \in 1 .. 80 |-> 0],
      compositionRate                             |-> [i \in 1 .. 7 |-> 0],
      filler60                                    |-> [i \in 1 .. 60 |-> 0],
      endKeyword                                  |-> [i \in 1 .. 1 |-> 0] ]

(* Etn Index Constituents Message at zero, then each field in turn at the values it is checked at *)
CheckedEtnIndexConstituentsMessage ==
    { ZeroEtnIndexConstituentsMessage }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.dataSeqNumber = one] : one \in Sample(8) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.date = one] : one \in Sample(8) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.officeConsignmentCompanysRegistrationNumber = one] : one \in Sample(3) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.numberOfCompositionConstituents = one] : one \in Sample(4) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.compositionConstituentsCode = one] : one \in Sample(12) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.nameOfCompositionConstituents = one] : one \in Sample(80) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.compositionRate = one] : one \in Sample(7) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.filler60 = one] : one \in Sample(60) }
        \cup { [ZeroEtnIndexConstituentsMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Loan Transaction Available Quantity Message: 45 bytes                   *)
(***************************************************************************)

LoanTransactionAvailableQuantityMessage ==
    [ issueCode                : Sample(12),
      businessCode             : Sample(3),
      availableLendingQuantity : Sample(10),
      filler19                 : Sample(19),
      endKeyword               : Sample(1) ]

EncodeLoanTransactionAvailableQuantityMessage(message) ==
    message.issueCode
        \o message.businessCode
        \o message.availableLendingQuantity
        \o message.filler19
        \o message.endKeyword

DecodeLoanTransactionAvailableQuantityMessage(bytes) ==
    LET issueCode == ReadBytes(bytes, 12) IN IF ~issueCode.ok THEN Fail ELSE
    LET businessCode == ReadBytes(issueCode.rest, 3) IN IF ~businessCode.ok THEN Fail ELSE
    LET availableLendingQuantity == ReadBytes(businessCode.rest, 10) IN IF ~availableLendingQuantity.ok THEN Fail ELSE
    LET filler19 == ReadBytes(availableLendingQuantity.rest, 19) IN IF ~filler19.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler19.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ issueCode                |-> issueCode.value,
         businessCode             |-> businessCode.value,
         availableLendingQuantity |-> availableLendingQuantity.value,
         filler19                 |-> filler19.value,
         endKeyword               |-> endKeyword.value ], endKeyword.rest)

ZeroLoanTransactionAvailableQuantityMessage ==
    [ issueCode                |-> [i \in 1 .. 12 |-> 0],
      businessCode             |-> [i \in 1 .. 3 |-> 0],
      availableLendingQuantity |-> [i \in 1 .. 10 |-> 0],
      filler19                 |-> [i \in 1 .. 19 |-> 0],
      endKeyword               |-> [i \in 1 .. 1 |-> 0] ]

(* Loan Transaction Available Quantity Message at zero, then each field in turn at the values it is checked at *)
CheckedLoanTransactionAvailableQuantityMessage ==
    { ZeroLoanTransactionAvailableQuantityMessage }
        \cup { [ZeroLoanTransactionAvailableQuantityMessage EXCEPT !.issueCode = one] : one \in Sample(12) }
        \cup { [ZeroLoanTransactionAvailableQuantityMessage EXCEPT !.businessCode = one] : one \in Sample(3) }
        \cup { [ZeroLoanTransactionAvailableQuantityMessage EXCEPT !.availableLendingQuantity = one] : one \in Sample(10) }
        \cup { [ZeroLoanTransactionAvailableQuantityMessage EXCEPT !.filler19 = one] : one \in Sample(19) }
        \cup { [ZeroLoanTransactionAvailableQuantityMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreigner Investment Information Message: 75 bytes                      *)
(***************************************************************************)

ForeignerInvestmentInformationMessage ==
    [ isin                      : Sample(12),
      seqNumber                 : Sample(8),
      tradingDate               : Sample(8),
      issueLimitRatio           : Sample(5),
      individualLimitRatio      : Sample(5),
      numberOfListedStock       : Sample(15),
      availableQuantityForOrder : Sample(15),
      limitExhaustionType       : Sample(1),
      filler5                   : Sample(5),
      endKeyword                : Sample(1) ]

EncodeForeignerInvestmentInformationMessage(message) ==
    message.isin
        \o message.seqNumber
        \o message.tradingDate
        \o message.issueLimitRatio
        \o message.individualLimitRatio
        \o message.numberOfListedStock
        \o message.availableQuantityForOrder
        \o message.limitExhaustionType
        \o message.filler5
        \o message.endKeyword

DecodeForeignerInvestmentInformationMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET seqNumber == ReadBytes(isin.rest, 8) IN IF ~seqNumber.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(seqNumber.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET issueLimitRatio == ReadBytes(tradingDate.rest, 5) IN IF ~issueLimitRatio.ok THEN Fail ELSE
    LET individualLimitRatio == ReadBytes(issueLimitRatio.rest, 5) IN IF ~individualLimitRatio.ok THEN Fail ELSE
    LET numberOfListedStock == ReadBytes(individualLimitRatio.rest, 15) IN IF ~numberOfListedStock.ok THEN Fail ELSE
    LET availableQuantityForOrder == ReadBytes(numberOfListedStock.rest, 15) IN IF ~availableQuantityForOrder.ok THEN Fail ELSE
    LET limitExhaustionType == ReadBytes(availableQuantityForOrder.rest, 1) IN IF ~limitExhaustionType.ok THEN Fail ELSE
    LET filler5 == ReadBytes(limitExhaustionType.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler5.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                      |-> isin.value,
         seqNumber                 |-> seqNumber.value,
         tradingDate               |-> tradingDate.value,
         issueLimitRatio           |-> issueLimitRatio.value,
         individualLimitRatio      |-> individualLimitRatio.value,
         numberOfListedStock       |-> numberOfListedStock.value,
         availableQuantityForOrder |-> availableQuantityForOrder.value,
         limitExhaustionType       |-> limitExhaustionType.value,
         filler5                   |-> filler5.value,
         endKeyword                |-> endKeyword.value ], endKeyword.rest)

ZeroForeignerInvestmentInformationMessage ==
    [ isin                      |-> [i \in 1 .. 12 |-> 0],
      seqNumber                 |-> [i \in 1 .. 8 |-> 0],
      tradingDate               |-> [i \in 1 .. 8 |-> 0],
      issueLimitRatio           |-> [i \in 1 .. 5 |-> 0],
      individualLimitRatio      |-> [i \in 1 .. 5 |-> 0],
      numberOfListedStock       |-> [i \in 1 .. 15 |-> 0],
      availableQuantityForOrder |-> [i \in 1 .. 15 |-> 0],
      limitExhaustionType       |-> [i \in 1 .. 1 |-> 0],
      filler5                   |-> [i \in 1 .. 5 |-> 0],
      endKeyword                |-> [i \in 1 .. 1 |-> 0] ]

(* Foreigner Investment Information Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignerInvestmentInformationMessage ==
    { ZeroForeignerInvestmentInformationMessage }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.seqNumber = one] : one \in Sample(8) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.issueLimitRatio = one] : one \in Sample(5) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.individualLimitRatio = one] : one \in Sample(5) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.numberOfListedStock = one] : one \in Sample(15) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.availableQuantityForOrder = one] : one \in Sample(15) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.limitExhaustionType = one] : one \in Sample(1) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroForeignerInvestmentInformationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreigner Available Quantity Message: 35 bytes                          *)
(***************************************************************************)

ForeignerAvailableQuantityMessage ==
    [ isin                      : Sample(12),
      availableOrderQuantity    : Sample(15),
      availableQuantityDataType : Sample(2),
      filler5                   : Sample(5),
      endKeyword                : Sample(1) ]

EncodeForeignerAvailableQuantityMessage(message) ==
    message.isin
        \o message.availableOrderQuantity
        \o message.availableQuantityDataType
        \o message.filler5
        \o message.endKeyword

DecodeForeignerAvailableQuantityMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET availableOrderQuantity == ReadBytes(isin.rest, 15) IN IF ~availableOrderQuantity.ok THEN Fail ELSE
    LET availableQuantityDataType == ReadBytes(availableOrderQuantity.rest, 2) IN IF ~availableQuantityDataType.ok THEN Fail ELSE
    LET filler5 == ReadBytes(availableQuantityDataType.rest, 5) IN IF ~filler5.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler5.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                      |-> isin.value,
         availableOrderQuantity    |-> availableOrderQuantity.value,
         availableQuantityDataType |-> availableQuantityDataType.value,
         filler5                   |-> filler5.value,
         endKeyword                |-> endKeyword.value ], endKeyword.rest)

ZeroForeignerAvailableQuantityMessage ==
    [ isin                      |-> [i \in 1 .. 12 |-> 0],
      availableOrderQuantity    |-> [i \in 1 .. 15 |-> 0],
      availableQuantityDataType |-> [i \in 1 .. 2 |-> 0],
      filler5                   |-> [i \in 1 .. 5 |-> 0],
      endKeyword                |-> [i \in 1 .. 1 |-> 0] ]

(* Foreigner Available Quantity Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignerAvailableQuantityMessage ==
    { ZeroForeignerAvailableQuantityMessage }
        \cup { [ZeroForeignerAvailableQuantityMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroForeignerAvailableQuantityMessage EXCEPT !.availableOrderQuantity = one] : one \in Sample(15) }
        \cup { [ZeroForeignerAvailableQuantityMessage EXCEPT !.availableQuantityDataType = one] : one \in Sample(2) }
        \cup { [ZeroForeignerAvailableQuantityMessage EXCEPT !.filler5 = one] : one \in Sample(5) }
        \cup { [ZeroForeignerAvailableQuantityMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreigner Preliminary Order Message: 35 bytes                           *)
(***************************************************************************)

ForeignerPreliminaryOrderMessage ==
    [ isin                        : Sample(12),
      preliminaryOrderDataType    : Sample(2),
      preliminaryOrderProcessType : Sample(1),
      preliminaryOrderDate        : Sample(8),
      preliminaryOrderOpeningTime : Sample(4),
      preliminaryOrderClosingTime : Sample(4),
      filler3                     : Sample(3),
      endKeyword                  : Sample(1) ]

EncodeForeignerPreliminaryOrderMessage(message) ==
    message.isin
        \o message.preliminaryOrderDataType
        \o message.preliminaryOrderProcessType
        \o message.preliminaryOrderDate
        \o message.preliminaryOrderOpeningTime
        \o message.preliminaryOrderClosingTime
        \o message.filler3
        \o message.endKeyword

DecodeForeignerPreliminaryOrderMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET preliminaryOrderDataType == ReadBytes(isin.rest, 2) IN IF ~preliminaryOrderDataType.ok THEN Fail ELSE
    LET preliminaryOrderProcessType == ReadBytes(preliminaryOrderDataType.rest, 1) IN IF ~preliminaryOrderProcessType.ok THEN Fail ELSE
    LET preliminaryOrderDate == ReadBytes(preliminaryOrderProcessType.rest, 8) IN IF ~preliminaryOrderDate.ok THEN Fail ELSE
    LET preliminaryOrderOpeningTime == ReadBytes(preliminaryOrderDate.rest, 4) IN IF ~preliminaryOrderOpeningTime.ok THEN Fail ELSE
    LET preliminaryOrderClosingTime == ReadBytes(preliminaryOrderOpeningTime.rest, 4) IN IF ~preliminaryOrderClosingTime.ok THEN Fail ELSE
    LET filler3 == ReadBytes(preliminaryOrderClosingTime.rest, 3) IN IF ~filler3.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler3.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                        |-> isin.value,
         preliminaryOrderDataType    |-> preliminaryOrderDataType.value,
         preliminaryOrderProcessType |-> preliminaryOrderProcessType.value,
         preliminaryOrderDate        |-> preliminaryOrderDate.value,
         preliminaryOrderOpeningTime |-> preliminaryOrderOpeningTime.value,
         preliminaryOrderClosingTime |-> preliminaryOrderClosingTime.value,
         filler3                     |-> filler3.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroForeignerPreliminaryOrderMessage ==
    [ isin                        |-> [i \in 1 .. 12 |-> 0],
      preliminaryOrderDataType    |-> [i \in 1 .. 2 |-> 0],
      preliminaryOrderProcessType |-> [i \in 1 .. 1 |-> 0],
      preliminaryOrderDate        |-> [i \in 1 .. 8 |-> 0],
      preliminaryOrderOpeningTime |-> [i \in 1 .. 4 |-> 0],
      preliminaryOrderClosingTime |-> [i \in 1 .. 4 |-> 0],
      filler3                     |-> [i \in 1 .. 3 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Foreigner Preliminary Order Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignerPreliminaryOrderMessage ==
    { ZeroForeignerPreliminaryOrderMessage }
        \cup { [ZeroForeignerPreliminaryOrderMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroForeignerPreliminaryOrderMessage EXCEPT !.preliminaryOrderDataType = one] : one \in Sample(2) }
        \cup { [ZeroForeignerPreliminaryOrderMessage EXCEPT !.preliminaryOrderProcessType = one] : one \in Sample(1) }
        \cup { [ZeroForeignerPreliminaryOrderMessage EXCEPT !.preliminaryOrderDate = one] : one \in Sample(8) }
        \cup { [ZeroForeignerPreliminaryOrderMessage EXCEPT !.preliminaryOrderOpeningTime = one] : one \in Sample(4) }
        \cup { [ZeroForeignerPreliminaryOrderMessage EXCEPT !.preliminaryOrderClosingTime = one] : one \in Sample(4) }
        \cup { [ZeroForeignerPreliminaryOrderMessage EXCEPT !.filler3 = one] : one \in Sample(3) }
        \cup { [ZeroForeignerPreliminaryOrderMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreigner Confirmed Data Retransmission Message: 55 bytes               *)
(***************************************************************************)

ForeignerConfirmedDataRetransmissionMessage ==
    [ isin                             : Sample(12),
      issueLimitRatio                  : Sample(5),
      individualLimitRatio             : Sample(5),
      numberOfListedStock              : Sample(15),
      availableQuantityForOrder        : Sample(15),
      retransmittedLimitExhaustionType : Sample(1),
      filler1                          : Sample(1),
      endKeyword                       : Sample(1) ]

EncodeForeignerConfirmedDataRetransmissionMessage(message) ==
    message.isin
        \o message.issueLimitRatio
        \o message.individualLimitRatio
        \o message.numberOfListedStock
        \o message.availableQuantityForOrder
        \o message.retransmittedLimitExhaustionType
        \o message.filler1
        \o message.endKeyword

DecodeForeignerConfirmedDataRetransmissionMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET issueLimitRatio == ReadBytes(isin.rest, 5) IN IF ~issueLimitRatio.ok THEN Fail ELSE
    LET individualLimitRatio == ReadBytes(issueLimitRatio.rest, 5) IN IF ~individualLimitRatio.ok THEN Fail ELSE
    LET numberOfListedStock == ReadBytes(individualLimitRatio.rest, 15) IN IF ~numberOfListedStock.ok THEN Fail ELSE
    LET availableQuantityForOrder == ReadBytes(numberOfListedStock.rest, 15) IN IF ~availableQuantityForOrder.ok THEN Fail ELSE
    LET retransmittedLimitExhaustionType == ReadBytes(availableQuantityForOrder.rest, 1) IN IF ~retransmittedLimitExhaustionType.ok THEN Fail ELSE
    LET filler1 == ReadBytes(retransmittedLimitExhaustionType.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler1.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                             |-> isin.value,
         issueLimitRatio                  |-> issueLimitRatio.value,
         individualLimitRatio             |-> individualLimitRatio.value,
         numberOfListedStock              |-> numberOfListedStock.value,
         availableQuantityForOrder        |-> availableQuantityForOrder.value,
         retransmittedLimitExhaustionType |-> retransmittedLimitExhaustionType.value,
         filler1                          |-> filler1.value,
         endKeyword                       |-> endKeyword.value ], endKeyword.rest)

ZeroForeignerConfirmedDataRetransmissionMessage ==
    [ isin                             |-> [i \in 1 .. 12 |-> 0],
      issueLimitRatio                  |-> [i \in 1 .. 5 |-> 0],
      individualLimitRatio             |-> [i \in 1 .. 5 |-> 0],
      numberOfListedStock              |-> [i \in 1 .. 15 |-> 0],
      availableQuantityForOrder        |-> [i \in 1 .. 15 |-> 0],
      retransmittedLimitExhaustionType |-> [i \in 1 .. 1 |-> 0],
      filler1                          |-> [i \in 1 .. 1 |-> 0],
      endKeyword                       |-> [i \in 1 .. 1 |-> 0] ]

(* Foreigner Confirmed Data Retransmission Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignerConfirmedDataRetransmissionMessage ==
    { ZeroForeignerConfirmedDataRetransmissionMessage }
        \cup { [ZeroForeignerConfirmedDataRetransmissionMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroForeignerConfirmedDataRetransmissionMessage EXCEPT !.issueLimitRatio = one] : one \in Sample(5) }
        \cup { [ZeroForeignerConfirmedDataRetransmissionMessage EXCEPT !.individualLimitRatio = one] : one \in Sample(5) }
        \cup { [ZeroForeignerConfirmedDataRetransmissionMessage EXCEPT !.numberOfListedStock = one] : one \in Sample(15) }
        \cup { [ZeroForeignerConfirmedDataRetransmissionMessage EXCEPT !.availableQuantityForOrder = one] : one \in Sample(15) }
        \cup { [ZeroForeignerConfirmedDataRetransmissionMessage EXCEPT !.retransmittedLimitExhaustionType = one] : one \in Sample(1) }
        \cup { [ZeroForeignerConfirmedDataRetransmissionMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroForeignerConfirmedDataRetransmissionMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreigner Limit Reduction Message: 45 bytes                             *)
(***************************************************************************)

ForeignerLimitReductionMessage ==
    [ isin                   : Sample(12),
      issue                  : Sample(1),
      limitReductionQuantity : Sample(9),
      limitReductionPrice    : Sample(7),
      operationTime          : Sample(8),
      filler7                : Sample(7),
      endKeyword             : Sample(1) ]

EncodeForeignerLimitReductionMessage(message) ==
    message.isin
        \o message.issue
        \o message.limitReductionQuantity
        \o message.limitReductionPrice
        \o message.operationTime
        \o message.filler7
        \o message.endKeyword

DecodeForeignerLimitReductionMessage(bytes) ==
    LET isin == ReadBytes(bytes, 12) IN IF ~isin.ok THEN Fail ELSE
    LET issue == ReadBytes(isin.rest, 1) IN IF ~issue.ok THEN Fail ELSE
    LET limitReductionQuantity == ReadBytes(issue.rest, 9) IN IF ~limitReductionQuantity.ok THEN Fail ELSE
    LET limitReductionPrice == ReadBytes(limitReductionQuantity.rest, 7) IN IF ~limitReductionPrice.ok THEN Fail ELSE
    LET operationTime == ReadBytes(limitReductionPrice.rest, 8) IN IF ~operationTime.ok THEN Fail ELSE
    LET filler7 == ReadBytes(operationTime.rest, 7) IN IF ~filler7.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler7.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ isin                   |-> isin.value,
         issue                  |-> issue.value,
         limitReductionQuantity |-> limitReductionQuantity.value,
         limitReductionPrice    |-> limitReductionPrice.value,
         operationTime          |-> operationTime.value,
         filler7                |-> filler7.value,
         endKeyword             |-> endKeyword.value ], endKeyword.rest)

ZeroForeignerLimitReductionMessage ==
    [ isin                   |-> [i \in 1 .. 12 |-> 0],
      issue                  |-> [i \in 1 .. 1 |-> 0],
      limitReductionQuantity |-> [i \in 1 .. 9 |-> 0],
      limitReductionPrice    |-> [i \in 1 .. 7 |-> 0],
      operationTime          |-> [i \in 1 .. 8 |-> 0],
      filler7                |-> [i \in 1 .. 7 |-> 0],
      endKeyword             |-> [i \in 1 .. 1 |-> 0] ]

(* Foreigner Limit Reduction Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignerLimitReductionMessage ==
    { ZeroForeignerLimitReductionMessage }
        \cup { [ZeroForeignerLimitReductionMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroForeignerLimitReductionMessage EXCEPT !.issue = one] : one \in Sample(1) }
        \cup { [ZeroForeignerLimitReductionMessage EXCEPT !.limitReductionQuantity = one] : one \in Sample(9) }
        \cup { [ZeroForeignerLimitReductionMessage EXCEPT !.limitReductionPrice = one] : one \in Sample(7) }
        \cup { [ZeroForeignerLimitReductionMessage EXCEPT !.operationTime = one] : one \in Sample(8) }
        \cup { [ZeroForeignerLimitReductionMessage EXCEPT !.filler7 = one] : one \in Sample(7) }
        \cup { [ZeroForeignerLimitReductionMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreigner Trading Settlement Message: 95 bytes                          *)
(***************************************************************************)

ForeignerTradingSettlementMessage ==
    [ seqNumberText         : Sample(8),
      tradingSettlementType : Sample(1),
      totalBidQuantity      : Sample(12),
      totalBidAmount        : Sample(15),
      totalAskQuantity      : Sample(12),
      totalAskAmount        : Sample(15),
      netBidQuantitySign    : Sample(1),
      netBidQuantity        : Sample(12),
      netBidAmountSign      : Sample(1),
      netBidAmount          : Sample(15),
      filler2               : Sample(2),
      endKeyword            : Sample(1) ]

EncodeForeignerTradingSettlementMessage(message) ==
    message.seqNumberText
        \o message.tradingSettlementType
        \o message.totalBidQuantity
        \o message.totalBidAmount
        \o message.totalAskQuantity
        \o message.totalAskAmount
        \o message.netBidQuantitySign
        \o message.netBidQuantity
        \o message.netBidAmountSign
        \o message.netBidAmount
        \o message.filler2
        \o message.endKeyword

DecodeForeignerTradingSettlementMessage(bytes) ==
    LET seqNumberText == ReadBytes(bytes, 8) IN IF ~seqNumberText.ok THEN Fail ELSE
    LET tradingSettlementType == ReadBytes(seqNumberText.rest, 1) IN IF ~tradingSettlementType.ok THEN Fail ELSE
    LET totalBidQuantity == ReadBytes(tradingSettlementType.rest, 12) IN IF ~totalBidQuantity.ok THEN Fail ELSE
    LET totalBidAmount == ReadBytes(totalBidQuantity.rest, 15) IN IF ~totalBidAmount.ok THEN Fail ELSE
    LET totalAskQuantity == ReadBytes(totalBidAmount.rest, 12) IN IF ~totalAskQuantity.ok THEN Fail ELSE
    LET totalAskAmount == ReadBytes(totalAskQuantity.rest, 15) IN IF ~totalAskAmount.ok THEN Fail ELSE
    LET netBidQuantitySign == ReadBytes(totalAskAmount.rest, 1) IN IF ~netBidQuantitySign.ok THEN Fail ELSE
    LET netBidQuantity == ReadBytes(netBidQuantitySign.rest, 12) IN IF ~netBidQuantity.ok THEN Fail ELSE
    LET netBidAmountSign == ReadBytes(netBidQuantity.rest, 1) IN IF ~netBidAmountSign.ok THEN Fail ELSE
    LET netBidAmount == ReadBytes(netBidAmountSign.rest, 15) IN IF ~netBidAmount.ok THEN Fail ELSE
    LET filler2 == ReadBytes(netBidAmount.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler2.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ seqNumberText         |-> seqNumberText.value,
         tradingSettlementType |-> tradingSettlementType.value,
         totalBidQuantity      |-> totalBidQuantity.value,
         totalBidAmount        |-> totalBidAmount.value,
         totalAskQuantity      |-> totalAskQuantity.value,
         totalAskAmount        |-> totalAskAmount.value,
         netBidQuantitySign    |-> netBidQuantitySign.value,
         netBidQuantity        |-> netBidQuantity.value,
         netBidAmountSign      |-> netBidAmountSign.value,
         netBidAmount          |-> netBidAmount.value,
         filler2               |-> filler2.value,
         endKeyword            |-> endKeyword.value ], endKeyword.rest)

ZeroForeignerTradingSettlementMessage ==
    [ seqNumberText         |-> [i \in 1 .. 8 |-> 0],
      tradingSettlementType |-> [i \in 1 .. 1 |-> 0],
      totalBidQuantity      |-> [i \in 1 .. 12 |-> 0],
      totalBidAmount        |-> [i \in 1 .. 15 |-> 0],
      totalAskQuantity      |-> [i \in 1 .. 12 |-> 0],
      totalAskAmount        |-> [i \in 1 .. 15 |-> 0],
      netBidQuantitySign    |-> [i \in 1 .. 1 |-> 0],
      netBidQuantity        |-> [i \in 1 .. 12 |-> 0],
      netBidAmountSign      |-> [i \in 1 .. 1 |-> 0],
      netBidAmount          |-> [i \in 1 .. 15 |-> 0],
      filler2               |-> [i \in 1 .. 2 |-> 0],
      endKeyword            |-> [i \in 1 .. 1 |-> 0] ]

(* Foreigner Trading Settlement Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignerTradingSettlementMessage ==
    { ZeroForeignerTradingSettlementMessage }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.seqNumberText = one] : one \in Sample(8) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.tradingSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.totalBidQuantity = one] : one \in Sample(12) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.totalBidAmount = one] : one \in Sample(15) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.totalAskQuantity = one] : one \in Sample(12) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.totalAskAmount = one] : one \in Sample(15) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.netBidQuantitySign = one] : one \in Sample(1) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.netBidQuantity = one] : one \in Sample(12) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.netBidAmountSign = one] : one \in Sample(1) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.netBidAmount = one] : one \in Sample(15) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroForeignerTradingSettlementMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Idb Negotiable Quotes Message: 340 bytes                           *)
(***************************************************************************)

BondIdbNegotiableQuotesMessage ==
    [ transmittingInstitutionCode : Sample(2),
      dataRecords                 : Sample(6),
      tradingDate                 : Sample(8),
      orderNumber                 : Sample(6),
      orderExecutedTime           : Sample(10),
      bondIdbProcessCategory      : Sample(1),
      bondIdbTradingCategory      : Sample(1),
      quotesAnnounced             : Sample(50),
      filler255                   : Sample(255),
      endKeyword                  : Sample(1) ]

EncodeBondIdbNegotiableQuotesMessage(message) ==
    message.transmittingInstitutionCode
        \o message.dataRecords
        \o message.tradingDate
        \o message.orderNumber
        \o message.orderExecutedTime
        \o message.bondIdbProcessCategory
        \o message.bondIdbTradingCategory
        \o message.quotesAnnounced
        \o message.filler255
        \o message.endKeyword

DecodeBondIdbNegotiableQuotesMessage(bytes) ==
    LET transmittingInstitutionCode == ReadBytes(bytes, 2) IN IF ~transmittingInstitutionCode.ok THEN Fail ELSE
    LET dataRecords == ReadBytes(transmittingInstitutionCode.rest, 6) IN IF ~dataRecords.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(dataRecords.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(tradingDate.rest, 6) IN IF ~orderNumber.ok THEN Fail ELSE
    LET orderExecutedTime == ReadBytes(orderNumber.rest, 10) IN IF ~orderExecutedTime.ok THEN Fail ELSE
    LET bondIdbProcessCategory == ReadBytes(orderExecutedTime.rest, 1) IN IF ~bondIdbProcessCategory.ok THEN Fail ELSE
    LET bondIdbTradingCategory == ReadBytes(bondIdbProcessCategory.rest, 1) IN IF ~bondIdbTradingCategory.ok THEN Fail ELSE
    LET quotesAnnounced == ReadBytes(bondIdbTradingCategory.rest, 50) IN IF ~quotesAnnounced.ok THEN Fail ELSE
    LET filler255 == ReadBytes(quotesAnnounced.rest, 255) IN IF ~filler255.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler255.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ transmittingInstitutionCode |-> transmittingInstitutionCode.value,
         dataRecords                 |-> dataRecords.value,
         tradingDate                 |-> tradingDate.value,
         orderNumber                 |-> orderNumber.value,
         orderExecutedTime           |-> orderExecutedTime.value,
         bondIdbProcessCategory      |-> bondIdbProcessCategory.value,
         bondIdbTradingCategory      |-> bondIdbTradingCategory.value,
         quotesAnnounced             |-> quotesAnnounced.value,
         filler255                   |-> filler255.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroBondIdbNegotiableQuotesMessage ==
    [ transmittingInstitutionCode |-> [i \in 1 .. 2 |-> 0],
      dataRecords                 |-> [i \in 1 .. 6 |-> 0],
      tradingDate                 |-> [i \in 1 .. 8 |-> 0],
      orderNumber                 |-> [i \in 1 .. 6 |-> 0],
      orderExecutedTime           |-> [i \in 1 .. 10 |-> 0],
      bondIdbProcessCategory      |-> [i \in 1 .. 1 |-> 0],
      bondIdbTradingCategory      |-> [i \in 1 .. 1 |-> 0],
      quotesAnnounced             |-> [i \in 1 .. 50 |-> 0],
      filler255                   |-> [i \in 1 .. 255 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Idb Negotiable Quotes Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIdbNegotiableQuotesMessage ==
    { ZeroBondIdbNegotiableQuotesMessage }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.transmittingInstitutionCode = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.dataRecords = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.orderNumber = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.orderExecutedTime = one] : one \in Sample(10) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.bondIdbProcessCategory = one] : one \in Sample(1) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.bondIdbTradingCategory = one] : one \in Sample(1) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.quotesAnnounced = one] : one \in Sample(50) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.filler255 = one] : one \in Sample(255) }
        \cup { [ZeroBondIdbNegotiableQuotesMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Idb Market Information Message: 340 bytes                          *)
(***************************************************************************)

BondIdbMarketInformationMessage ==
    [ transmittingInstitutionCode : Sample(2),
      dataRecords                 : Sample(6),
      tradingDate                 : Sample(8),
      isin                        : Sample(12),
      bondIdbType                 : Sample(1),
      clearingCategory            : Sample(1),
      settlementDate              : Sample(8),
      finalClearingTime           : Sample(10),
      openingPriceYield           : Sample(5),
      bondIdbOpeningPrice         : Sample(7),
      highPriceYield              : Sample(5),
      bondIdbHighPrice            : Sample(7),
      lowPriceYield               : Sample(5),
      bondIdbLowPrice             : Sample(7),
      previousDayCloseYield       : Sample(5),
      previousDayClose            : Sample(7),
      finalTradedVolume           : Sample(15),
      finalTradedYield            : Sample(5),
      finalSettlementPrice        : Sample(7),
      finalTradingValue           : Sample(18),
      yieldChange                 : Sample(5),
      changeFromPreviousDay       : Sample(7),
      averageYield                : Sample(5),
      averageUnitPrice            : Sample(7),
      accumRecords                : Sample(4),
      accumTradingVolume          : Sample(15),
      accumTradingValue           : Sample(18),
      filler137                   : Sample(137),
      endKeyword                  : Sample(1) ]

EncodeBondIdbMarketInformationMessage(message) ==
    message.transmittingInstitutionCode
        \o message.dataRecords
        \o message.tradingDate
        \o message.isin
        \o message.bondIdbType
        \o message.clearingCategory
        \o message.settlementDate
        \o message.finalClearingTime
        \o message.openingPriceYield
        \o message.bondIdbOpeningPrice
        \o message.highPriceYield
        \o message.bondIdbHighPrice
        \o message.lowPriceYield
        \o message.bondIdbLowPrice
        \o message.previousDayCloseYield
        \o message.previousDayClose
        \o message.finalTradedVolume
        \o message.finalTradedYield
        \o message.finalSettlementPrice
        \o message.finalTradingValue
        \o message.yieldChange
        \o message.changeFromPreviousDay
        \o message.averageYield
        \o message.averageUnitPrice
        \o message.accumRecords
        \o message.accumTradingVolume
        \o message.accumTradingValue
        \o message.filler137
        \o message.endKeyword

DecodeBondIdbMarketInformationMessage(bytes) ==
    LET transmittingInstitutionCode == ReadBytes(bytes, 2) IN IF ~transmittingInstitutionCode.ok THEN Fail ELSE
    LET dataRecords == ReadBytes(transmittingInstitutionCode.rest, 6) IN IF ~dataRecords.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(dataRecords.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET isin == ReadBytes(tradingDate.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET bondIdbType == ReadBytes(isin.rest, 1) IN IF ~bondIdbType.ok THEN Fail ELSE
    LET clearingCategory == ReadBytes(bondIdbType.rest, 1) IN IF ~clearingCategory.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(clearingCategory.rest, 8) IN IF ~settlementDate.ok THEN Fail ELSE
    LET finalClearingTime == ReadBytes(settlementDate.rest, 10) IN IF ~finalClearingTime.ok THEN Fail ELSE
    LET openingPriceYield == ReadBytes(finalClearingTime.rest, 5) IN IF ~openingPriceYield.ok THEN Fail ELSE
    LET bondIdbOpeningPrice == ReadBytes(openingPriceYield.rest, 7) IN IF ~bondIdbOpeningPrice.ok THEN Fail ELSE
    LET highPriceYield == ReadBytes(bondIdbOpeningPrice.rest, 5) IN IF ~highPriceYield.ok THEN Fail ELSE
    LET bondIdbHighPrice == ReadBytes(highPriceYield.rest, 7) IN IF ~bondIdbHighPrice.ok THEN Fail ELSE
    LET lowPriceYield == ReadBytes(bondIdbHighPrice.rest, 5) IN IF ~lowPriceYield.ok THEN Fail ELSE
    LET bondIdbLowPrice == ReadBytes(lowPriceYield.rest, 7) IN IF ~bondIdbLowPrice.ok THEN Fail ELSE
    LET previousDayCloseYield == ReadBytes(bondIdbLowPrice.rest, 5) IN IF ~previousDayCloseYield.ok THEN Fail ELSE
    LET previousDayClose == ReadBytes(previousDayCloseYield.rest, 7) IN IF ~previousDayClose.ok THEN Fail ELSE
    LET finalTradedVolume == ReadBytes(previousDayClose.rest, 15) IN IF ~finalTradedVolume.ok THEN Fail ELSE
    LET finalTradedYield == ReadBytes(finalTradedVolume.rest, 5) IN IF ~finalTradedYield.ok THEN Fail ELSE
    LET finalSettlementPrice == ReadBytes(finalTradedYield.rest, 7) IN IF ~finalSettlementPrice.ok THEN Fail ELSE
    LET finalTradingValue == ReadBytes(finalSettlementPrice.rest, 18) IN IF ~finalTradingValue.ok THEN Fail ELSE
    LET yieldChange == ReadBytes(finalTradingValue.rest, 5) IN IF ~yieldChange.ok THEN Fail ELSE
    LET changeFromPreviousDay == ReadBytes(yieldChange.rest, 7) IN IF ~changeFromPreviousDay.ok THEN Fail ELSE
    LET averageYield == ReadBytes(changeFromPreviousDay.rest, 5) IN IF ~averageYield.ok THEN Fail ELSE
    LET averageUnitPrice == ReadBytes(averageYield.rest, 7) IN IF ~averageUnitPrice.ok THEN Fail ELSE
    LET accumRecords == ReadBytes(averageUnitPrice.rest, 4) IN IF ~accumRecords.ok THEN Fail ELSE
    LET accumTradingVolume == ReadBytes(accumRecords.rest, 15) IN IF ~accumTradingVolume.ok THEN Fail ELSE
    LET accumTradingValue == ReadBytes(accumTradingVolume.rest, 18) IN IF ~accumTradingValue.ok THEN Fail ELSE
    LET filler137 == ReadBytes(accumTradingValue.rest, 137) IN IF ~filler137.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler137.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ transmittingInstitutionCode |-> transmittingInstitutionCode.value,
         dataRecords                 |-> dataRecords.value,
         tradingDate                 |-> tradingDate.value,
         isin                        |-> isin.value,
         bondIdbType                 |-> bondIdbType.value,
         clearingCategory            |-> clearingCategory.value,
         settlementDate              |-> settlementDate.value,
         finalClearingTime           |-> finalClearingTime.value,
         openingPriceYield           |-> openingPriceYield.value,
         bondIdbOpeningPrice         |-> bondIdbOpeningPrice.value,
         highPriceYield              |-> highPriceYield.value,
         bondIdbHighPrice            |-> bondIdbHighPrice.value,
         lowPriceYield               |-> lowPriceYield.value,
         bondIdbLowPrice             |-> bondIdbLowPrice.value,
         previousDayCloseYield       |-> previousDayCloseYield.value,
         previousDayClose            |-> previousDayClose.value,
         finalTradedVolume           |-> finalTradedVolume.value,
         finalTradedYield            |-> finalTradedYield.value,
         finalSettlementPrice        |-> finalSettlementPrice.value,
         finalTradingValue           |-> finalTradingValue.value,
         yieldChange                 |-> yieldChange.value,
         changeFromPreviousDay       |-> changeFromPreviousDay.value,
         averageYield                |-> averageYield.value,
         averageUnitPrice            |-> averageUnitPrice.value,
         accumRecords                |-> accumRecords.value,
         accumTradingVolume          |-> accumTradingVolume.value,
         accumTradingValue           |-> accumTradingValue.value,
         filler137                   |-> filler137.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroBondIdbMarketInformationMessage ==
    [ transmittingInstitutionCode |-> [i \in 1 .. 2 |-> 0],
      dataRecords                 |-> [i \in 1 .. 6 |-> 0],
      tradingDate                 |-> [i \in 1 .. 8 |-> 0],
      isin                        |-> [i \in 1 .. 12 |-> 0],
      bondIdbType                 |-> [i \in 1 .. 1 |-> 0],
      clearingCategory            |-> [i \in 1 .. 1 |-> 0],
      settlementDate              |-> [i \in 1 .. 8 |-> 0],
      finalClearingTime           |-> [i \in 1 .. 10 |-> 0],
      openingPriceYield           |-> [i \in 1 .. 5 |-> 0],
      bondIdbOpeningPrice         |-> [i \in 1 .. 7 |-> 0],
      highPriceYield              |-> [i \in 1 .. 5 |-> 0],
      bondIdbHighPrice            |-> [i \in 1 .. 7 |-> 0],
      lowPriceYield               |-> [i \in 1 .. 5 |-> 0],
      bondIdbLowPrice             |-> [i \in 1 .. 7 |-> 0],
      previousDayCloseYield       |-> [i \in 1 .. 5 |-> 0],
      previousDayClose            |-> [i \in 1 .. 7 |-> 0],
      finalTradedVolume           |-> [i \in 1 .. 15 |-> 0],
      finalTradedYield            |-> [i \in 1 .. 5 |-> 0],
      finalSettlementPrice        |-> [i \in 1 .. 7 |-> 0],
      finalTradingValue           |-> [i \in 1 .. 18 |-> 0],
      yieldChange                 |-> [i \in 1 .. 5 |-> 0],
      changeFromPreviousDay       |-> [i \in 1 .. 7 |-> 0],
      averageYield                |-> [i \in 1 .. 5 |-> 0],
      averageUnitPrice            |-> [i \in 1 .. 7 |-> 0],
      accumRecords                |-> [i \in 1 .. 4 |-> 0],
      accumTradingVolume          |-> [i \in 1 .. 15 |-> 0],
      accumTradingValue           |-> [i \in 1 .. 18 |-> 0],
      filler137                   |-> [i \in 1 .. 137 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Idb Market Information Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIdbMarketInformationMessage ==
    { ZeroBondIdbMarketInformationMessage }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.transmittingInstitutionCode = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.dataRecords = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.bondIdbType = one] : one \in Sample(1) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.clearingCategory = one] : one \in Sample(1) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.settlementDate = one] : one \in Sample(8) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.finalClearingTime = one] : one \in Sample(10) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.openingPriceYield = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.bondIdbOpeningPrice = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.highPriceYield = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.bondIdbHighPrice = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.lowPriceYield = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.bondIdbLowPrice = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.previousDayCloseYield = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.previousDayClose = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.finalTradedVolume = one] : one \in Sample(15) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.finalTradedYield = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.finalSettlementPrice = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.finalTradingValue = one] : one \in Sample(18) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.yieldChange = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.changeFromPreviousDay = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.averageYield = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.averageUnitPrice = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.accumRecords = one] : one \in Sample(4) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.accumTradingVolume = one] : one \in Sample(15) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.accumTradingValue = one] : one \in Sample(18) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.filler137 = one] : one \in Sample(137) }
        \cup { [ZeroBondIdbMarketInformationMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bid Quote Level: 27 bytes                                               *)
(***************************************************************************)

BidQuoteLevel ==
    [ bidQuotes            : Sample(7),
      bidQuotesYield       : Sample(5),
      bidQuotesOutstanding : Sample(15) ]

EncodeBidQuoteLevel(message) ==
    message.bidQuotes
        \o message.bidQuotesYield
        \o message.bidQuotesOutstanding

DecodeBidQuoteLevel(bytes) ==
    LET bidQuotes == ReadBytes(bytes, 7) IN IF ~bidQuotes.ok THEN Fail ELSE
    LET bidQuotesYield == ReadBytes(bidQuotes.rest, 5) IN IF ~bidQuotesYield.ok THEN Fail ELSE
    LET bidQuotesOutstanding == ReadBytes(bidQuotesYield.rest, 15) IN IF ~bidQuotesOutstanding.ok THEN Fail ELSE
    Ok([ bidQuotes            |-> bidQuotes.value,
         bidQuotesYield       |-> bidQuotesYield.value,
         bidQuotesOutstanding |-> bidQuotesOutstanding.value ], bidQuotesOutstanding.rest)

ZeroBidQuoteLevel ==
    [ bidQuotes            |-> [i \in 1 .. 7 |-> 0],
      bidQuotesYield       |-> [i \in 1 .. 5 |-> 0],
      bidQuotesOutstanding |-> [i \in 1 .. 15 |-> 0] ]

(* Bid Quote Level at zero, then each field in turn at the values it is checked at *)
CheckedBidQuoteLevel ==
    { ZeroBidQuoteLevel }
        \cup { [ZeroBidQuoteLevel EXCEPT !.bidQuotes = one] : one \in Sample(7) }
        \cup { [ZeroBidQuoteLevel EXCEPT !.bidQuotesYield = one] : one \in Sample(5) }
        \cup { [ZeroBidQuoteLevel EXCEPT !.bidQuotesOutstanding = one] : one \in Sample(15) }

(* A run of Bid Quote Level, written one after another *)
RECURSIVE EncodeBidQuoteLevelList(_)
EncodeBidQuoteLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBidQuoteLevel(Head(messages)) \o EncodeBidQuoteLevelList(Tail(messages))

(* As many Bid Quote Level as the field that counts them says *)
RECURSIVE ReadBidQuoteLevelList(_, _)
ReadBidQuoteLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBidQuoteLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBidQuoteLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Bid Quote Level of each kind, for the lists that carry them *)
OneBidQuoteLevel == { ZeroBidQuoteLevel }

(* The 5 slots a run of Bid Quote Level is written as, whatever the field beside it says are in use *)
SlotsBidQuoteLevel == { [i \in 1 .. 5 |-> one] : one \in OneBidQuoteLevel }

(***************************************************************************)
(* Ask Quote Level: 27 bytes                                               *)
(***************************************************************************)

AskQuoteLevel ==
    [ askQuotes            : Sample(7),
      askQuotesYield       : Sample(5),
      askQuotesOutstanding : Sample(15) ]

EncodeAskQuoteLevel(message) ==
    message.askQuotes
        \o message.askQuotesYield
        \o message.askQuotesOutstanding

DecodeAskQuoteLevel(bytes) ==
    LET askQuotes == ReadBytes(bytes, 7) IN IF ~askQuotes.ok THEN Fail ELSE
    LET askQuotesYield == ReadBytes(askQuotes.rest, 5) IN IF ~askQuotesYield.ok THEN Fail ELSE
    LET askQuotesOutstanding == ReadBytes(askQuotesYield.rest, 15) IN IF ~askQuotesOutstanding.ok THEN Fail ELSE
    Ok([ askQuotes            |-> askQuotes.value,
         askQuotesYield       |-> askQuotesYield.value,
         askQuotesOutstanding |-> askQuotesOutstanding.value ], askQuotesOutstanding.rest)

ZeroAskQuoteLevel ==
    [ askQuotes            |-> [i \in 1 .. 7 |-> 0],
      askQuotesYield       |-> [i \in 1 .. 5 |-> 0],
      askQuotesOutstanding |-> [i \in 1 .. 15 |-> 0] ]

(* Ask Quote Level at zero, then each field in turn at the values it is checked at *)
CheckedAskQuoteLevel ==
    { ZeroAskQuoteLevel }
        \cup { [ZeroAskQuoteLevel EXCEPT !.askQuotes = one] : one \in Sample(7) }
        \cup { [ZeroAskQuoteLevel EXCEPT !.askQuotesYield = one] : one \in Sample(5) }
        \cup { [ZeroAskQuoteLevel EXCEPT !.askQuotesOutstanding = one] : one \in Sample(15) }

(* A run of Ask Quote Level, written one after another *)
RECURSIVE EncodeAskQuoteLevelList(_)
EncodeAskQuoteLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeAskQuoteLevel(Head(messages)) \o EncodeAskQuoteLevelList(Tail(messages))

(* As many Ask Quote Level as the field that counts them says *)
RECURSIVE ReadAskQuoteLevelList(_, _)
ReadAskQuoteLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeAskQuoteLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadAskQuoteLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Ask Quote Level of each kind, for the lists that carry them *)
OneAskQuoteLevel == { ZeroAskQuoteLevel }

(* The 5 slots a run of Ask Quote Level is written as, whatever the field beside it says are in use *)
SlotsAskQuoteLevel == { [i \in 1 .. 5 |-> one] : one \in OneAskQuoteLevel }

(***************************************************************************)
(* Bond Idb Quotes Message                                                 *)
(***************************************************************************)

BondIdbQuotesMessage ==
    [ transmittingInstitutionCode : Sample(2),
      dataRecords                 : Sample(6),
      tradingDate                 : Sample(8),
      isin                        : Sample(12),
      clearingCategory            : Sample(1),
      bidQuoteLevel               : SlotsBidQuoteLevel,
      askQuoteLevel               : SlotsAskQuoteLevel,
      bidTotalOutstanding         : Sample(15),
      askTotalOutstanding         : Sample(15),
      filler10                    : Sample(10),
      endKeyword                  : Sample(1) ]

EncodeBondIdbQuotesMessage(message) ==
    message.transmittingInstitutionCode
        \o message.dataRecords
        \o message.tradingDate
        \o message.isin
        \o message.clearingCategory
        \o EncodeBidQuoteLevelList(message.bidQuoteLevel)
        \o EncodeAskQuoteLevelList(message.askQuoteLevel)
        \o message.bidTotalOutstanding
        \o message.askTotalOutstanding
        \o message.filler10
        \o message.endKeyword

DecodeBondIdbQuotesMessage(bytes) ==
    LET transmittingInstitutionCode == ReadBytes(bytes, 2) IN IF ~transmittingInstitutionCode.ok THEN Fail ELSE
    LET dataRecords == ReadBytes(transmittingInstitutionCode.rest, 6) IN IF ~dataRecords.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(dataRecords.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET isin == ReadBytes(tradingDate.rest, 12) IN IF ~isin.ok THEN Fail ELSE
    LET clearingCategory == ReadBytes(isin.rest, 1) IN IF ~clearingCategory.ok THEN Fail ELSE
    LET bidQuoteLevel == ReadBidQuoteLevelList(clearingCategory.rest, 5) IN IF ~bidQuoteLevel.ok THEN Fail ELSE
    LET askQuoteLevel == ReadAskQuoteLevelList(bidQuoteLevel.rest, 5) IN IF ~askQuoteLevel.ok THEN Fail ELSE
    LET bidTotalOutstanding == ReadBytes(askQuoteLevel.rest, 15) IN IF ~bidTotalOutstanding.ok THEN Fail ELSE
    LET askTotalOutstanding == ReadBytes(bidTotalOutstanding.rest, 15) IN IF ~askTotalOutstanding.ok THEN Fail ELSE
    LET filler10 == ReadBytes(askTotalOutstanding.rest, 10) IN IF ~filler10.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler10.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ transmittingInstitutionCode |-> transmittingInstitutionCode.value,
         dataRecords                 |-> dataRecords.value,
         tradingDate                 |-> tradingDate.value,
         isin                        |-> isin.value,
         clearingCategory            |-> clearingCategory.value,
         bidQuoteLevel               |-> bidQuoteLevel.value,
         askQuoteLevel               |-> askQuoteLevel.value,
         bidTotalOutstanding         |-> bidTotalOutstanding.value,
         askTotalOutstanding         |-> askTotalOutstanding.value,
         filler10                    |-> filler10.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroBondIdbQuotesMessage ==
    [ transmittingInstitutionCode |-> [i \in 1 .. 2 |-> 0],
      dataRecords                 |-> [i \in 1 .. 6 |-> 0],
      tradingDate                 |-> [i \in 1 .. 8 |-> 0],
      isin                        |-> [i \in 1 .. 12 |-> 0],
      clearingCategory            |-> [i \in 1 .. 1 |-> 0],
      bidQuoteLevel               |-> [i \in 1 .. 5 |-> ZeroBidQuoteLevel],
      askQuoteLevel               |-> [i \in 1 .. 5 |-> ZeroAskQuoteLevel],
      bidTotalOutstanding         |-> [i \in 1 .. 15 |-> 0],
      askTotalOutstanding         |-> [i \in 1 .. 15 |-> 0],
      filler10                    |-> [i \in 1 .. 10 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Idb Quotes Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIdbQuotesMessage ==
    { ZeroBondIdbQuotesMessage }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.transmittingInstitutionCode = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.dataRecords = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.isin = one] : one \in Sample(12) }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.clearingCategory = one] : one \in Sample(1) }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.bidQuoteLevel = one] : one \in SlotsBidQuoteLevel }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.askQuoteLevel = one] : one \in SlotsAskQuoteLevel }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.bidTotalOutstanding = one] : one \in Sample(15) }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.askTotalOutstanding = one] : one \in Sample(15) }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.filler10 = one] : one \in Sample(10) }
        \cup { [ZeroBondIdbQuotesMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Settlement Date Entry: 9 bytes                                          *)
(***************************************************************************)

SettlementDateEntry ==
    [ settlementType : Sample(1),
      settlementDate : Sample(8) ]

EncodeSettlementDateEntry(message) ==
    message.settlementType
        \o message.settlementDate

DecodeSettlementDateEntry(bytes) ==
    LET settlementType == ReadBytes(bytes, 1) IN IF ~settlementType.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(settlementType.rest, 8) IN IF ~settlementDate.ok THEN Fail ELSE
    Ok([ settlementType |-> settlementType.value,
         settlementDate |-> settlementDate.value ], settlementDate.rest)

ZeroSettlementDateEntry ==
    [ settlementType |-> [i \in 1 .. 1 |-> 0],
      settlementDate |-> [i \in 1 .. 8 |-> 0] ]

(* Settlement Date Entry at zero, then each field in turn at the values it is checked at *)
CheckedSettlementDateEntry ==
    { ZeroSettlementDateEntry }
        \cup { [ZeroSettlementDateEntry EXCEPT !.settlementType = one] : one \in Sample(1) }
        \cup { [ZeroSettlementDateEntry EXCEPT !.settlementDate = one] : one \in Sample(8) }

(* A run of Settlement Date Entry, written one after another *)
RECURSIVE EncodeSettlementDateEntryList(_)
EncodeSettlementDateEntryList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSettlementDateEntry(Head(messages)) \o EncodeSettlementDateEntryList(Tail(messages))

(* As many Settlement Date Entry as the field that counts them says *)
RECURSIVE ReadSettlementDateEntryList(_, _)
ReadSettlementDateEntryList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSettlementDateEntry(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSettlementDateEntryList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Settlement Date Entry of each kind, for the lists that carry them *)
OneSettlementDateEntry == { ZeroSettlementDateEntry }

(* The 8 slots a run of Settlement Date Entry is written as, whatever the field beside it says are in use *)
SlotsSettlementDateEntry == { [i \in 1 .. 8 |-> one] : one \in OneSettlementDateEntry }

(***************************************************************************)
(* Bond Idb Settlement Dates Message                                       *)
(***************************************************************************)

BondIdbSettlementDatesMessage ==
    [ transmittingInstitutionCode    : Sample(2),
      dataRecords                    : Sample(6),
      tradingDate                    : Sample(8),
      numberOfSettlementDateCategory : Sample(2),
      settlementDateEntry            : SlotsSettlementDateEntry,
      filler249                      : Sample(249),
      endKeyword                     : Sample(1) ]

EncodeBondIdbSettlementDatesMessage(message) ==
    message.transmittingInstitutionCode
        \o message.dataRecords
        \o message.tradingDate
        \o message.numberOfSettlementDateCategory
        \o EncodeSettlementDateEntryList(message.settlementDateEntry)
        \o message.filler249
        \o message.endKeyword

DecodeBondIdbSettlementDatesMessage(bytes) ==
    LET transmittingInstitutionCode == ReadBytes(bytes, 2) IN IF ~transmittingInstitutionCode.ok THEN Fail ELSE
    LET dataRecords == ReadBytes(transmittingInstitutionCode.rest, 6) IN IF ~dataRecords.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(dataRecords.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET numberOfSettlementDateCategory == ReadBytes(tradingDate.rest, 2) IN IF ~numberOfSettlementDateCategory.ok THEN Fail ELSE
    LET settlementDateEntry == ReadSettlementDateEntryList(numberOfSettlementDateCategory.rest, 8) IN IF ~settlementDateEntry.ok THEN Fail ELSE
    LET filler249 == ReadBytes(settlementDateEntry.rest, 249) IN IF ~filler249.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler249.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ transmittingInstitutionCode    |-> transmittingInstitutionCode.value,
         dataRecords                    |-> dataRecords.value,
         tradingDate                    |-> tradingDate.value,
         numberOfSettlementDateCategory |-> numberOfSettlementDateCategory.value,
         settlementDateEntry            |-> settlementDateEntry.value,
         filler249                      |-> filler249.value,
         endKeyword                     |-> endKeyword.value ], endKeyword.rest)

ZeroBondIdbSettlementDatesMessage ==
    [ transmittingInstitutionCode    |-> [i \in 1 .. 2 |-> 0],
      dataRecords                    |-> [i \in 1 .. 6 |-> 0],
      tradingDate                    |-> [i \in 1 .. 8 |-> 0],
      numberOfSettlementDateCategory |-> [i \in 1 .. 2 |-> 0],
      settlementDateEntry            |-> [i \in 1 .. 8 |-> ZeroSettlementDateEntry],
      filler249                      |-> [i \in 1 .. 249 |-> 0],
      endKeyword                     |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Idb Settlement Dates Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIdbSettlementDatesMessage ==
    { ZeroBondIdbSettlementDatesMessage }
        \cup { [ZeroBondIdbSettlementDatesMessage EXCEPT !.transmittingInstitutionCode = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbSettlementDatesMessage EXCEPT !.dataRecords = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbSettlementDatesMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroBondIdbSettlementDatesMessage EXCEPT !.numberOfSettlementDateCategory = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbSettlementDatesMessage EXCEPT !.settlementDateEntry = one] : one \in SlotsSettlementDateEntry }
        \cup { [ZeroBondIdbSettlementDatesMessage EXCEPT !.filler249 = one] : one \in Sample(249) }
        \cup { [ZeroBondIdbSettlementDatesMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Idb Order Filled Message: 320 bytes                                *)
(***************************************************************************)

BondIdbOrderFilledMessage ==
    [ transmittingInstitutionCode    : Sample(2),
      dataRecords                    : Sample(6),
      tradingDate                    : Sample(8),
      orderNumber                    : Sample(6),
      bondIdbOrderTime               : Sample(10),
      bondIdbProcessCategory         : Sample(1),
      buyerCategoryCode              : Sample(4),
      sellerCategoryCode             : Sample(4),
      issueCode                      : Sample(12),
      bondIdbQuantity                : Sample(15),
      bondIdbYield                   : Sample(5),
      unitPricecontract              : Sample(7),
      bondIdbTradingPrice            : Sample(18),
      orderSettlementType            : Sample(1),
      settlementDate                 : Sample(8),
      yieldChangeFromPreviousDay     : Sample(5),
      unitPriceChangeFromPreviousDay : Sample(7),
      filler200                      : Sample(200),
      endKeyword                     : Sample(1) ]

EncodeBondIdbOrderFilledMessage(message) ==
    message.transmittingInstitutionCode
        \o message.dataRecords
        \o message.tradingDate
        \o message.orderNumber
        \o message.bondIdbOrderTime
        \o message.bondIdbProcessCategory
        \o message.buyerCategoryCode
        \o message.sellerCategoryCode
        \o message.issueCode
        \o message.bondIdbQuantity
        \o message.bondIdbYield
        \o message.unitPricecontract
        \o message.bondIdbTradingPrice
        \o message.orderSettlementType
        \o message.settlementDate
        \o message.yieldChangeFromPreviousDay
        \o message.unitPriceChangeFromPreviousDay
        \o message.filler200
        \o message.endKeyword

DecodeBondIdbOrderFilledMessage(bytes) ==
    LET transmittingInstitutionCode == ReadBytes(bytes, 2) IN IF ~transmittingInstitutionCode.ok THEN Fail ELSE
    LET dataRecords == ReadBytes(transmittingInstitutionCode.rest, 6) IN IF ~dataRecords.ok THEN Fail ELSE
    LET tradingDate == ReadBytes(dataRecords.rest, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET orderNumber == ReadBytes(tradingDate.rest, 6) IN IF ~orderNumber.ok THEN Fail ELSE
    LET bondIdbOrderTime == ReadBytes(orderNumber.rest, 10) IN IF ~bondIdbOrderTime.ok THEN Fail ELSE
    LET bondIdbProcessCategory == ReadBytes(bondIdbOrderTime.rest, 1) IN IF ~bondIdbProcessCategory.ok THEN Fail ELSE
    LET buyerCategoryCode == ReadBytes(bondIdbProcessCategory.rest, 4) IN IF ~buyerCategoryCode.ok THEN Fail ELSE
    LET sellerCategoryCode == ReadBytes(buyerCategoryCode.rest, 4) IN IF ~sellerCategoryCode.ok THEN Fail ELSE
    LET issueCode == ReadBytes(sellerCategoryCode.rest, 12) IN IF ~issueCode.ok THEN Fail ELSE
    LET bondIdbQuantity == ReadBytes(issueCode.rest, 15) IN IF ~bondIdbQuantity.ok THEN Fail ELSE
    LET bondIdbYield == ReadBytes(bondIdbQuantity.rest, 5) IN IF ~bondIdbYield.ok THEN Fail ELSE
    LET unitPricecontract == ReadBytes(bondIdbYield.rest, 7) IN IF ~unitPricecontract.ok THEN Fail ELSE
    LET bondIdbTradingPrice == ReadBytes(unitPricecontract.rest, 18) IN IF ~bondIdbTradingPrice.ok THEN Fail ELSE
    LET orderSettlementType == ReadBytes(bondIdbTradingPrice.rest, 1) IN IF ~orderSettlementType.ok THEN Fail ELSE
    LET settlementDate == ReadBytes(orderSettlementType.rest, 8) IN IF ~settlementDate.ok THEN Fail ELSE
    LET yieldChangeFromPreviousDay == ReadBytes(settlementDate.rest, 5) IN IF ~yieldChangeFromPreviousDay.ok THEN Fail ELSE
    LET unitPriceChangeFromPreviousDay == ReadBytes(yieldChangeFromPreviousDay.rest, 7) IN IF ~unitPriceChangeFromPreviousDay.ok THEN Fail ELSE
    LET filler200 == ReadBytes(unitPriceChangeFromPreviousDay.rest, 200) IN IF ~filler200.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler200.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ transmittingInstitutionCode    |-> transmittingInstitutionCode.value,
         dataRecords                    |-> dataRecords.value,
         tradingDate                    |-> tradingDate.value,
         orderNumber                    |-> orderNumber.value,
         bondIdbOrderTime               |-> bondIdbOrderTime.value,
         bondIdbProcessCategory         |-> bondIdbProcessCategory.value,
         buyerCategoryCode              |-> buyerCategoryCode.value,
         sellerCategoryCode             |-> sellerCategoryCode.value,
         issueCode                      |-> issueCode.value,
         bondIdbQuantity                |-> bondIdbQuantity.value,
         bondIdbYield                   |-> bondIdbYield.value,
         unitPricecontract              |-> unitPricecontract.value,
         bondIdbTradingPrice            |-> bondIdbTradingPrice.value,
         orderSettlementType            |-> orderSettlementType.value,
         settlementDate                 |-> settlementDate.value,
         yieldChangeFromPreviousDay     |-> yieldChangeFromPreviousDay.value,
         unitPriceChangeFromPreviousDay |-> unitPriceChangeFromPreviousDay.value,
         filler200                      |-> filler200.value,
         endKeyword                     |-> endKeyword.value ], endKeyword.rest)

ZeroBondIdbOrderFilledMessage ==
    [ transmittingInstitutionCode    |-> [i \in 1 .. 2 |-> 0],
      dataRecords                    |-> [i \in 1 .. 6 |-> 0],
      tradingDate                    |-> [i \in 1 .. 8 |-> 0],
      orderNumber                    |-> [i \in 1 .. 6 |-> 0],
      bondIdbOrderTime               |-> [i \in 1 .. 10 |-> 0],
      bondIdbProcessCategory         |-> [i \in 1 .. 1 |-> 0],
      buyerCategoryCode              |-> [i \in 1 .. 4 |-> 0],
      sellerCategoryCode             |-> [i \in 1 .. 4 |-> 0],
      issueCode                      |-> [i \in 1 .. 12 |-> 0],
      bondIdbQuantity                |-> [i \in 1 .. 15 |-> 0],
      bondIdbYield                   |-> [i \in 1 .. 5 |-> 0],
      unitPricecontract              |-> [i \in 1 .. 7 |-> 0],
      bondIdbTradingPrice            |-> [i \in 1 .. 18 |-> 0],
      orderSettlementType            |-> [i \in 1 .. 1 |-> 0],
      settlementDate                 |-> [i \in 1 .. 8 |-> 0],
      yieldChangeFromPreviousDay     |-> [i \in 1 .. 5 |-> 0],
      unitPriceChangeFromPreviousDay |-> [i \in 1 .. 7 |-> 0],
      filler200                      |-> [i \in 1 .. 200 |-> 0],
      endKeyword                     |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Idb Order Filled Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIdbOrderFilledMessage ==
    { ZeroBondIdbOrderFilledMessage }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.transmittingInstitutionCode = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.dataRecords = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.orderNumber = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.bondIdbOrderTime = one] : one \in Sample(10) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.bondIdbProcessCategory = one] : one \in Sample(1) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.buyerCategoryCode = one] : one \in Sample(4) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.sellerCategoryCode = one] : one \in Sample(4) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.issueCode = one] : one \in Sample(12) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.bondIdbQuantity = one] : one \in Sample(15) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.bondIdbYield = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.unitPricecontract = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.bondIdbTradingPrice = one] : one \in Sample(18) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.orderSettlementType = one] : one \in Sample(1) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.settlementDate = one] : one \in Sample(8) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.yieldChangeFromPreviousDay = one] : one \in Sample(5) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.unitPriceChangeFromPreviousDay = one] : one \in Sample(7) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.filler200 = one] : one \in Sample(200) }
        \cup { [ZeroBondIdbOrderFilledMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Idb Open Message: 320 bytes                                        *)
(***************************************************************************)

BondIdbOpenMessage ==
    [ transmittingInstitutionCode : Sample(2),
      dataRecords                 : Sample(6),
      filler311                   : Sample(311),
      endKeyword                  : Sample(1) ]

EncodeBondIdbOpenMessage(message) ==
    message.transmittingInstitutionCode
        \o message.dataRecords
        \o message.filler311
        \o message.endKeyword

DecodeBondIdbOpenMessage(bytes) ==
    LET transmittingInstitutionCode == ReadBytes(bytes, 2) IN IF ~transmittingInstitutionCode.ok THEN Fail ELSE
    LET dataRecords == ReadBytes(transmittingInstitutionCode.rest, 6) IN IF ~dataRecords.ok THEN Fail ELSE
    LET filler311 == ReadBytes(dataRecords.rest, 311) IN IF ~filler311.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler311.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ transmittingInstitutionCode |-> transmittingInstitutionCode.value,
         dataRecords                 |-> dataRecords.value,
         filler311                   |-> filler311.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroBondIdbOpenMessage ==
    [ transmittingInstitutionCode |-> [i \in 1 .. 2 |-> 0],
      dataRecords                 |-> [i \in 1 .. 6 |-> 0],
      filler311                   |-> [i \in 1 .. 311 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Idb Open Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIdbOpenMessage ==
    { ZeroBondIdbOpenMessage }
        \cup { [ZeroBondIdbOpenMessage EXCEPT !.transmittingInstitutionCode = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbOpenMessage EXCEPT !.dataRecords = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbOpenMessage EXCEPT !.filler311 = one] : one \in Sample(311) }
        \cup { [ZeroBondIdbOpenMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Idb Close Message: 320 bytes                                       *)
(***************************************************************************)

BondIdbCloseMessage ==
    [ transmittingInstitutionCode : Sample(2),
      dataRecords                 : Sample(6),
      filler311                   : Sample(311),
      endKeyword                  : Sample(1) ]

EncodeBondIdbCloseMessage(message) ==
    message.transmittingInstitutionCode
        \o message.dataRecords
        \o message.filler311
        \o message.endKeyword

DecodeBondIdbCloseMessage(bytes) ==
    LET transmittingInstitutionCode == ReadBytes(bytes, 2) IN IF ~transmittingInstitutionCode.ok THEN Fail ELSE
    LET dataRecords == ReadBytes(transmittingInstitutionCode.rest, 6) IN IF ~dataRecords.ok THEN Fail ELSE
    LET filler311 == ReadBytes(dataRecords.rest, 311) IN IF ~filler311.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler311.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ transmittingInstitutionCode |-> transmittingInstitutionCode.value,
         dataRecords                 |-> dataRecords.value,
         filler311                   |-> filler311.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroBondIdbCloseMessage ==
    [ transmittingInstitutionCode |-> [i \in 1 .. 2 |-> 0],
      dataRecords                 |-> [i \in 1 .. 6 |-> 0],
      filler311                   |-> [i \in 1 .. 311 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Bond Idb Close Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIdbCloseMessage ==
    { ZeroBondIdbCloseMessage }
        \cup { [ZeroBondIdbCloseMessage EXCEPT !.transmittingInstitutionCode = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbCloseMessage EXCEPT !.dataRecords = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbCloseMessage EXCEPT !.filler311 = one] : one \in Sample(311) }
        \cup { [ZeroBondIdbCloseMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Bond Idb Payload, selected by Status Category                           *)
(***************************************************************************)

BondIdbNegotiableQuotesMessageCode == 5130288  \* "NH0"
BondIdbMarketInformationMessageCode == 5458224  \* "SI0"
BondIdbQuotesMessageCode == 4738864  \* "HO0"
BondIdbSettlementDatesMessageCode == 4478000  \* "DT0"
BondIdbOrderFilledMessageCode == 4409392  \* "CH0"
BondIdbOpenMessageCode == 4343600  \* "BG0"
BondIdbCloseMessageCode == 4539440  \* "ED0"

BondIdbPayload ==
    [ tag : {BondIdbNegotiableQuotesMessageCode}, body : BondIdbNegotiableQuotesMessage ]
        \cup [ tag : {BondIdbMarketInformationMessageCode}, body : BondIdbMarketInformationMessage ]
        \cup [ tag : {BondIdbQuotesMessageCode}, body : BondIdbQuotesMessage ]
        \cup [ tag : {BondIdbSettlementDatesMessageCode}, body : BondIdbSettlementDatesMessage ]
        \cup [ tag : {BondIdbOrderFilledMessageCode}, body : BondIdbOrderFilledMessage ]
        \cup [ tag : {BondIdbOpenMessageCode}, body : BondIdbOpenMessage ]
        \cup [ tag : {BondIdbCloseMessageCode}, body : BondIdbCloseMessage ]

EncodeBondIdbPayload(message) ==
    CASE message.tag = BondIdbNegotiableQuotesMessageCode -> EncodeBondIdbNegotiableQuotesMessage(message.body)
      [] message.tag = BondIdbMarketInformationMessageCode -> EncodeBondIdbMarketInformationMessage(message.body)
      [] message.tag = BondIdbQuotesMessageCode -> EncodeBondIdbQuotesMessage(message.body)
      [] message.tag = BondIdbSettlementDatesMessageCode -> EncodeBondIdbSettlementDatesMessage(message.body)
      [] message.tag = BondIdbOrderFilledMessageCode -> EncodeBondIdbOrderFilledMessage(message.body)
      [] message.tag = BondIdbOpenMessageCode -> EncodeBondIdbOpenMessage(message.body)
      [] message.tag = BondIdbCloseMessageCode -> EncodeBondIdbCloseMessage(message.body)

DecodeBondIdbPayload(tag, bytes) ==
    LET read ==
            CASE tag = BondIdbNegotiableQuotesMessageCode -> DecodeBondIdbNegotiableQuotesMessage(bytes)
              [] tag = BondIdbMarketInformationMessageCode -> DecodeBondIdbMarketInformationMessage(bytes)
              [] tag = BondIdbQuotesMessageCode -> DecodeBondIdbQuotesMessage(bytes)
              [] tag = BondIdbSettlementDatesMessageCode -> DecodeBondIdbSettlementDatesMessage(bytes)
              [] tag = BondIdbOrderFilledMessageCode -> DecodeBondIdbOrderFilledMessage(bytes)
              [] tag = BondIdbOpenMessageCode -> DecodeBondIdbOpenMessage(bytes)
              [] tag = BondIdbCloseMessageCode -> DecodeBondIdbCloseMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBondIdbPayload == [tag |-> BondIdbNegotiableQuotesMessageCode, body |-> ZeroBondIdbNegotiableQuotesMessage]

(* Each Bond Idb Payload in turn, at the values the message it names is checked at *)
CheckedBondIdbPayload ==
    { [tag |-> BondIdbNegotiableQuotesMessageCode, body |-> one] : one \in CheckedBondIdbNegotiableQuotesMessage }
        \cup { [tag |-> BondIdbMarketInformationMessageCode, body |-> one] : one \in CheckedBondIdbMarketInformationMessage }
        \cup { [tag |-> BondIdbQuotesMessageCode, body |-> one] : one \in CheckedBondIdbQuotesMessage }
        \cup { [tag |-> BondIdbSettlementDatesMessageCode, body |-> one] : one \in CheckedBondIdbSettlementDatesMessage }
        \cup { [tag |-> BondIdbOrderFilledMessageCode, body |-> one] : one \in CheckedBondIdbOrderFilledMessage }
        \cup { [tag |-> BondIdbOpenMessageCode, body |-> one] : one \in CheckedBondIdbOpenMessage }
        \cup { [tag |-> BondIdbCloseMessageCode, body |-> one] : one \in CheckedBondIdbCloseMessage }

(***************************************************************************)
(* Bond Idb Message                                                        *)
(***************************************************************************)

BondIdbMessage ==
    [ dataCharacteristics     : Sample(4),
      transmissionSeq         : Sample(6),
      occurrenceRecords       : Sample(2),
      bondIdbSequenceNumber   : Sample(6),
      bondIdbTransmissionTime : Sample(14),
      bondIdbPayload          : BondIdbPayload ]

EncodeBondIdbMessage(message) ==
    message.dataCharacteristics
        \o message.transmissionSeq
        \o message.occurrenceRecords
        \o message.bondIdbSequenceNumber
        \o message.bondIdbTransmissionTime
        \o EncodeUIntBE(message.bondIdbPayload.tag, 3)
        \o EncodeBondIdbPayload(message.bondIdbPayload)

DecodeBondIdbMessage(bytes) ==
    LET dataCharacteristics == ReadBytes(bytes, 4) IN IF ~dataCharacteristics.ok THEN Fail ELSE
    LET transmissionSeq == ReadBytes(dataCharacteristics.rest, 6) IN IF ~transmissionSeq.ok THEN Fail ELSE
    LET occurrenceRecords == ReadBytes(transmissionSeq.rest, 2) IN IF ~occurrenceRecords.ok THEN Fail ELSE
    LET bondIdbSequenceNumber == ReadBytes(occurrenceRecords.rest, 6) IN IF ~bondIdbSequenceNumber.ok THEN Fail ELSE
    LET bondIdbTransmissionTime == ReadBytes(bondIdbSequenceNumber.rest, 14) IN IF ~bondIdbTransmissionTime.ok THEN Fail ELSE
    LET statusCategory == ReadUIntBE(bondIdbTransmissionTime.rest, 3) IN IF ~statusCategory.ok THEN Fail ELSE
    LET bondIdbPayload == DecodeBondIdbPayload(statusCategory.value, statusCategory.rest) IN IF ~bondIdbPayload.ok THEN Fail ELSE
    Ok([ dataCharacteristics     |-> dataCharacteristics.value,
         transmissionSeq         |-> transmissionSeq.value,
         occurrenceRecords       |-> occurrenceRecords.value,
         bondIdbSequenceNumber   |-> bondIdbSequenceNumber.value,
         bondIdbTransmissionTime |-> bondIdbTransmissionTime.value,
         bondIdbPayload          |-> bondIdbPayload.value ], bondIdbPayload.rest)

ZeroBondIdbMessage ==
    [ dataCharacteristics     |-> [i \in 1 .. 4 |-> 0],
      transmissionSeq         |-> [i \in 1 .. 6 |-> 0],
      occurrenceRecords       |-> [i \in 1 .. 2 |-> 0],
      bondIdbSequenceNumber   |-> [i \in 1 .. 6 |-> 0],
      bondIdbTransmissionTime |-> [i \in 1 .. 14 |-> 0],
      bondIdbPayload          |-> ZeroBondIdbPayload ]

(* Bond Idb Message at zero, then each field in turn at the values it is checked at *)
CheckedBondIdbMessage ==
    { ZeroBondIdbMessage }
        \cup { [ZeroBondIdbMessage EXCEPT !.dataCharacteristics = one] : one \in Sample(4) }
        \cup { [ZeroBondIdbMessage EXCEPT !.transmissionSeq = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbMessage EXCEPT !.occurrenceRecords = one] : one \in Sample(2) }
        \cup { [ZeroBondIdbMessage EXCEPT !.bondIdbSequenceNumber = one] : one \in Sample(6) }
        \cup { [ZeroBondIdbMessage EXCEPT !.bondIdbTransmissionTime = one] : one \in Sample(14) }
        \cup { [ZeroBondIdbMessage EXCEPT !.bondIdbPayload = one] : one \in CheckedBondIdbPayload }

(***************************************************************************)
(* Lean Hog Representative Price Index Message: 95 bytes                   *)
(***************************************************************************)

LeanHogRepresentativePriceIndexMessage ==
    [ announcementDatePreviousDay : Sample(8),
      announcementDate2DaysBefore : Sample(8),
      noOfWholesaleMarketCounted  : Sample(2),
      sumOfTradingVolume          : Sample(5),
      totalWeightOfHogsTraded     : Sample(10),
      sumOfTradingValue           : Sample(15),
      representativePrice         : Sample(4),
      filler42                    : Sample(42),
      endKeyword                  : Sample(1) ]

EncodeLeanHogRepresentativePriceIndexMessage(message) ==
    message.announcementDatePreviousDay
        \o message.announcementDate2DaysBefore
        \o message.noOfWholesaleMarketCounted
        \o message.sumOfTradingVolume
        \o message.totalWeightOfHogsTraded
        \o message.sumOfTradingValue
        \o message.representativePrice
        \o message.filler42
        \o message.endKeyword

DecodeLeanHogRepresentativePriceIndexMessage(bytes) ==
    LET announcementDatePreviousDay == ReadBytes(bytes, 8) IN IF ~announcementDatePreviousDay.ok THEN Fail ELSE
    LET announcementDate2DaysBefore == ReadBytes(announcementDatePreviousDay.rest, 8) IN IF ~announcementDate2DaysBefore.ok THEN Fail ELSE
    LET noOfWholesaleMarketCounted == ReadBytes(announcementDate2DaysBefore.rest, 2) IN IF ~noOfWholesaleMarketCounted.ok THEN Fail ELSE
    LET sumOfTradingVolume == ReadBytes(noOfWholesaleMarketCounted.rest, 5) IN IF ~sumOfTradingVolume.ok THEN Fail ELSE
    LET totalWeightOfHogsTraded == ReadBytes(sumOfTradingVolume.rest, 10) IN IF ~totalWeightOfHogsTraded.ok THEN Fail ELSE
    LET sumOfTradingValue == ReadBytes(totalWeightOfHogsTraded.rest, 15) IN IF ~sumOfTradingValue.ok THEN Fail ELSE
    LET representativePrice == ReadBytes(sumOfTradingValue.rest, 4) IN IF ~representativePrice.ok THEN Fail ELSE
    LET filler42 == ReadBytes(representativePrice.rest, 42) IN IF ~filler42.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler42.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ announcementDatePreviousDay |-> announcementDatePreviousDay.value,
         announcementDate2DaysBefore |-> announcementDate2DaysBefore.value,
         noOfWholesaleMarketCounted  |-> noOfWholesaleMarketCounted.value,
         sumOfTradingVolume          |-> sumOfTradingVolume.value,
         totalWeightOfHogsTraded     |-> totalWeightOfHogsTraded.value,
         sumOfTradingValue           |-> sumOfTradingValue.value,
         representativePrice         |-> representativePrice.value,
         filler42                    |-> filler42.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroLeanHogRepresentativePriceIndexMessage ==
    [ announcementDatePreviousDay |-> [i \in 1 .. 8 |-> 0],
      announcementDate2DaysBefore |-> [i \in 1 .. 8 |-> 0],
      noOfWholesaleMarketCounted  |-> [i \in 1 .. 2 |-> 0],
      sumOfTradingVolume          |-> [i \in 1 .. 5 |-> 0],
      totalWeightOfHogsTraded     |-> [i \in 1 .. 10 |-> 0],
      sumOfTradingValue           |-> [i \in 1 .. 15 |-> 0],
      representativePrice         |-> [i \in 1 .. 4 |-> 0],
      filler42                    |-> [i \in 1 .. 42 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Lean Hog Representative Price Index Message at zero, then each field in turn at the values it is checked at *)
CheckedLeanHogRepresentativePriceIndexMessage ==
    { ZeroLeanHogRepresentativePriceIndexMessage }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.announcementDatePreviousDay = one] : one \in Sample(8) }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.announcementDate2DaysBefore = one] : one \in Sample(8) }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.noOfWholesaleMarketCounted = one] : one \in Sample(2) }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.sumOfTradingVolume = one] : one \in Sample(5) }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.totalWeightOfHogsTraded = one] : one \in Sample(10) }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.sumOfTradingValue = one] : one \in Sample(15) }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.representativePrice = one] : one \in Sample(4) }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.filler42 = one] : one \in Sample(42) }
        \cup { [ZeroLeanHogRepresentativePriceIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Lean Hog Real Time Price Index Message: 95 bytes                        *)
(***************************************************************************)

LeanHogRealTimePriceIndexMessage ==
    [ announcementTime            : Sample(4),
      announcementDatePreviousDay : Sample(8),
      announcementDateToday       : Sample(8),
      noOfWholesaleMarketCounted  : Sample(2),
      noOfHogsTraded              : Sample(5),
      totalWeightOfHogsTraded     : Sample(10),
      sumOfTradingValue           : Sample(15),
      spotValue                   : Sample(4),
      filler38                    : Sample(38),
      endKeyword                  : Sample(1) ]

EncodeLeanHogRealTimePriceIndexMessage(message) ==
    message.announcementTime
        \o message.announcementDatePreviousDay
        \o message.announcementDateToday
        \o message.noOfWholesaleMarketCounted
        \o message.noOfHogsTraded
        \o message.totalWeightOfHogsTraded
        \o message.sumOfTradingValue
        \o message.spotValue
        \o message.filler38
        \o message.endKeyword

DecodeLeanHogRealTimePriceIndexMessage(bytes) ==
    LET announcementTime == ReadBytes(bytes, 4) IN IF ~announcementTime.ok THEN Fail ELSE
    LET announcementDatePreviousDay == ReadBytes(announcementTime.rest, 8) IN IF ~announcementDatePreviousDay.ok THEN Fail ELSE
    LET announcementDateToday == ReadBytes(announcementDatePreviousDay.rest, 8) IN IF ~announcementDateToday.ok THEN Fail ELSE
    LET noOfWholesaleMarketCounted == ReadBytes(announcementDateToday.rest, 2) IN IF ~noOfWholesaleMarketCounted.ok THEN Fail ELSE
    LET noOfHogsTraded == ReadBytes(noOfWholesaleMarketCounted.rest, 5) IN IF ~noOfHogsTraded.ok THEN Fail ELSE
    LET totalWeightOfHogsTraded == ReadBytes(noOfHogsTraded.rest, 10) IN IF ~totalWeightOfHogsTraded.ok THEN Fail ELSE
    LET sumOfTradingValue == ReadBytes(totalWeightOfHogsTraded.rest, 15) IN IF ~sumOfTradingValue.ok THEN Fail ELSE
    LET spotValue == ReadBytes(sumOfTradingValue.rest, 4) IN IF ~spotValue.ok THEN Fail ELSE
    LET filler38 == ReadBytes(spotValue.rest, 38) IN IF ~filler38.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler38.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ announcementTime            |-> announcementTime.value,
         announcementDatePreviousDay |-> announcementDatePreviousDay.value,
         announcementDateToday       |-> announcementDateToday.value,
         noOfWholesaleMarketCounted  |-> noOfWholesaleMarketCounted.value,
         noOfHogsTraded              |-> noOfHogsTraded.value,
         totalWeightOfHogsTraded     |-> totalWeightOfHogsTraded.value,
         sumOfTradingValue           |-> sumOfTradingValue.value,
         spotValue                   |-> spotValue.value,
         filler38                    |-> filler38.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroLeanHogRealTimePriceIndexMessage ==
    [ announcementTime            |-> [i \in 1 .. 4 |-> 0],
      announcementDatePreviousDay |-> [i \in 1 .. 8 |-> 0],
      announcementDateToday       |-> [i \in 1 .. 8 |-> 0],
      noOfWholesaleMarketCounted  |-> [i \in 1 .. 2 |-> 0],
      noOfHogsTraded              |-> [i \in 1 .. 5 |-> 0],
      totalWeightOfHogsTraded     |-> [i \in 1 .. 10 |-> 0],
      sumOfTradingValue           |-> [i \in 1 .. 15 |-> 0],
      spotValue                   |-> [i \in 1 .. 4 |-> 0],
      filler38                    |-> [i \in 1 .. 38 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Lean Hog Real Time Price Index Message at zero, then each field in turn at the values it is checked at *)
CheckedLeanHogRealTimePriceIndexMessage ==
    { ZeroLeanHogRealTimePriceIndexMessage }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.announcementTime = one] : one \in Sample(4) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.announcementDatePreviousDay = one] : one \in Sample(8) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.announcementDateToday = one] : one \in Sample(8) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.noOfWholesaleMarketCounted = one] : one \in Sample(2) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.noOfHogsTraded = one] : one \in Sample(5) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.totalWeightOfHogsTraded = one] : one \in Sample(10) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.sumOfTradingValue = one] : one \in Sample(15) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.spotValue = one] : one \in Sample(4) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.filler38 = one] : one \in Sample(38) }
        \cup { [ZeroLeanHogRealTimePriceIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Lean Hog Closing Price Index Message: 95 bytes                          *)
(***************************************************************************)

LeanHogClosingPriceIndexMessage ==
    [ announcementDatePreviousDay : Sample(8),
      announcementDateToday       : Sample(8),
      noOfWholesaleMarketCounted  : Sample(2),
      noOfHogsTraded              : Sample(5),
      totalWeightOfHogsTraded     : Sample(10),
      sumOfTradingValue           : Sample(15),
      leanHogOpeningPrice         : Sample(4),
      highestPrice                : Sample(4),
      lowestPrice                 : Sample(4),
      leanHogClosingPrice         : Sample(4),
      filler30                    : Sample(30),
      endKeyword                  : Sample(1) ]

EncodeLeanHogClosingPriceIndexMessage(message) ==
    message.announcementDatePreviousDay
        \o message.announcementDateToday
        \o message.noOfWholesaleMarketCounted
        \o message.noOfHogsTraded
        \o message.totalWeightOfHogsTraded
        \o message.sumOfTradingValue
        \o message.leanHogOpeningPrice
        \o message.highestPrice
        \o message.lowestPrice
        \o message.leanHogClosingPrice
        \o message.filler30
        \o message.endKeyword

DecodeLeanHogClosingPriceIndexMessage(bytes) ==
    LET announcementDatePreviousDay == ReadBytes(bytes, 8) IN IF ~announcementDatePreviousDay.ok THEN Fail ELSE
    LET announcementDateToday == ReadBytes(announcementDatePreviousDay.rest, 8) IN IF ~announcementDateToday.ok THEN Fail ELSE
    LET noOfWholesaleMarketCounted == ReadBytes(announcementDateToday.rest, 2) IN IF ~noOfWholesaleMarketCounted.ok THEN Fail ELSE
    LET noOfHogsTraded == ReadBytes(noOfWholesaleMarketCounted.rest, 5) IN IF ~noOfHogsTraded.ok THEN Fail ELSE
    LET totalWeightOfHogsTraded == ReadBytes(noOfHogsTraded.rest, 10) IN IF ~totalWeightOfHogsTraded.ok THEN Fail ELSE
    LET sumOfTradingValue == ReadBytes(totalWeightOfHogsTraded.rest, 15) IN IF ~sumOfTradingValue.ok THEN Fail ELSE
    LET leanHogOpeningPrice == ReadBytes(sumOfTradingValue.rest, 4) IN IF ~leanHogOpeningPrice.ok THEN Fail ELSE
    LET highestPrice == ReadBytes(leanHogOpeningPrice.rest, 4) IN IF ~highestPrice.ok THEN Fail ELSE
    LET lowestPrice == ReadBytes(highestPrice.rest, 4) IN IF ~lowestPrice.ok THEN Fail ELSE
    LET leanHogClosingPrice == ReadBytes(lowestPrice.rest, 4) IN IF ~leanHogClosingPrice.ok THEN Fail ELSE
    LET filler30 == ReadBytes(leanHogClosingPrice.rest, 30) IN IF ~filler30.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler30.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ announcementDatePreviousDay |-> announcementDatePreviousDay.value,
         announcementDateToday       |-> announcementDateToday.value,
         noOfWholesaleMarketCounted  |-> noOfWholesaleMarketCounted.value,
         noOfHogsTraded              |-> noOfHogsTraded.value,
         totalWeightOfHogsTraded     |-> totalWeightOfHogsTraded.value,
         sumOfTradingValue           |-> sumOfTradingValue.value,
         leanHogOpeningPrice         |-> leanHogOpeningPrice.value,
         highestPrice                |-> highestPrice.value,
         lowestPrice                 |-> lowestPrice.value,
         leanHogClosingPrice         |-> leanHogClosingPrice.value,
         filler30                    |-> filler30.value,
         endKeyword                  |-> endKeyword.value ], endKeyword.rest)

ZeroLeanHogClosingPriceIndexMessage ==
    [ announcementDatePreviousDay |-> [i \in 1 .. 8 |-> 0],
      announcementDateToday       |-> [i \in 1 .. 8 |-> 0],
      noOfWholesaleMarketCounted  |-> [i \in 1 .. 2 |-> 0],
      noOfHogsTraded              |-> [i \in 1 .. 5 |-> 0],
      totalWeightOfHogsTraded     |-> [i \in 1 .. 10 |-> 0],
      sumOfTradingValue           |-> [i \in 1 .. 15 |-> 0],
      leanHogOpeningPrice         |-> [i \in 1 .. 4 |-> 0],
      highestPrice                |-> [i \in 1 .. 4 |-> 0],
      lowestPrice                 |-> [i \in 1 .. 4 |-> 0],
      leanHogClosingPrice         |-> [i \in 1 .. 4 |-> 0],
      filler30                    |-> [i \in 1 .. 30 |-> 0],
      endKeyword                  |-> [i \in 1 .. 1 |-> 0] ]

(* Lean Hog Closing Price Index Message at zero, then each field in turn at the values it is checked at *)
CheckedLeanHogClosingPriceIndexMessage ==
    { ZeroLeanHogClosingPriceIndexMessage }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.announcementDatePreviousDay = one] : one \in Sample(8) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.announcementDateToday = one] : one \in Sample(8) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.noOfWholesaleMarketCounted = one] : one \in Sample(2) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.noOfHogsTraded = one] : one \in Sample(5) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.totalWeightOfHogsTraded = one] : one \in Sample(10) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.sumOfTradingValue = one] : one \in Sample(15) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.leanHogOpeningPrice = one] : one \in Sample(4) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.highestPrice = one] : one \in Sample(4) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.lowestPrice = one] : one \in Sample(4) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.leanHogClosingPrice = one] : one \in Sample(4) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.filler30 = one] : one \in Sample(30) }
        \cup { [ZeroLeanHogClosingPriceIndexMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Lean Hog Payload, selected by Lean Hog Data Type                        *)
(***************************************************************************)

LeanHogRepresentativePriceIndexMessageCode == 68  \* "D"
LeanHogRealTimePriceIndexMessageCode == 76  \* "L"
LeanHogClosingPriceIndexMessageCode == 69  \* "E"

LeanHogPayload ==
    [ tag : {LeanHogRepresentativePriceIndexMessageCode}, body : LeanHogRepresentativePriceIndexMessage ]
        \cup [ tag : {LeanHogRealTimePriceIndexMessageCode}, body : LeanHogRealTimePriceIndexMessage ]
        \cup [ tag : {LeanHogClosingPriceIndexMessageCode}, body : LeanHogClosingPriceIndexMessage ]

EncodeLeanHogPayload(message) ==
    CASE message.tag = LeanHogRepresentativePriceIndexMessageCode -> EncodeLeanHogRepresentativePriceIndexMessage(message.body)
      [] message.tag = LeanHogRealTimePriceIndexMessageCode -> EncodeLeanHogRealTimePriceIndexMessage(message.body)
      [] message.tag = LeanHogClosingPriceIndexMessageCode -> EncodeLeanHogClosingPriceIndexMessage(message.body)

DecodeLeanHogPayload(tag, bytes) ==
    LET read ==
            CASE tag = LeanHogRepresentativePriceIndexMessageCode -> DecodeLeanHogRepresentativePriceIndexMessage(bytes)
              [] tag = LeanHogRealTimePriceIndexMessageCode -> DecodeLeanHogRealTimePriceIndexMessage(bytes)
              [] tag = LeanHogClosingPriceIndexMessageCode -> DecodeLeanHogClosingPriceIndexMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroLeanHogPayload == [tag |-> LeanHogRepresentativePriceIndexMessageCode, body |-> ZeroLeanHogRepresentativePriceIndexMessage]

(* Each Lean Hog Payload in turn, at the values the message it names is checked at *)
CheckedLeanHogPayload ==
    { [tag |-> LeanHogRepresentativePriceIndexMessageCode, body |-> one] : one \in CheckedLeanHogRepresentativePriceIndexMessage }
        \cup { [tag |-> LeanHogRealTimePriceIndexMessageCode, body |-> one] : one \in CheckedLeanHogRealTimePriceIndexMessage }
        \cup { [tag |-> LeanHogClosingPriceIndexMessageCode, body |-> one] : one \in CheckedLeanHogClosingPriceIndexMessage }

(***************************************************************************)
(* Lean Hog Message                                                        *)
(***************************************************************************)

LeanHogMessage ==
    [ leanHogPayload : LeanHogPayload ]

EncodeLeanHogMessage(message) ==
    EncodeUIntBE(message.leanHogPayload.tag, 1)
        \o EncodeLeanHogPayload(message.leanHogPayload)

DecodeLeanHogMessage(bytes) ==
    LET leanHogDataType == ReadUIntBE(bytes, 1) IN IF ~leanHogDataType.ok THEN Fail ELSE
    LET leanHogPayload == DecodeLeanHogPayload(leanHogDataType.value, leanHogDataType.rest) IN IF ~leanHogPayload.ok THEN Fail ELSE
    Ok([ leanHogPayload |-> leanHogPayload.value ], leanHogPayload.rest)

ZeroLeanHogMessage ==
    [ leanHogPayload |-> ZeroLeanHogPayload ]

(* Lean Hog Message at zero, then each field in turn at the values it is checked at *)
CheckedLeanHogMessage ==
    { ZeroLeanHogMessage }
        \cup { [ZeroLeanHogMessage EXCEPT !.leanHogPayload = one] : one \in CheckedLeanHogPayload }

(***************************************************************************)
(* Commodity Spot Market Message: 66 bytes                                 *)
(***************************************************************************)

CommoditySpotMarketMessage ==
    [ transmissionDate          : Sample(8),
      transmissionTime          : Sample(6),
      baseCurrencyIsoCode       : Sample(3),
      smbsAskQuote              : Sample(6),
      smbsBidQuote              : Sample(6),
      smbsClosingPriceForTheDay : Sample(6),
      smbsOpeningPrice          : Sample(6),
      smbsLowPrice              : Sample(6),
      smbsHighPrice             : Sample(6),
      smbsClearingPrice         : Sample(6),
      smbsTradingTime           : Sample(6),
      endKeyword                : Sample(1) ]

EncodeCommoditySpotMarketMessage(message) ==
    message.transmissionDate
        \o message.transmissionTime
        \o message.baseCurrencyIsoCode
        \o message.smbsAskQuote
        \o message.smbsBidQuote
        \o message.smbsClosingPriceForTheDay
        \o message.smbsOpeningPrice
        \o message.smbsLowPrice
        \o message.smbsHighPrice
        \o message.smbsClearingPrice
        \o message.smbsTradingTime
        \o message.endKeyword

DecodeCommoditySpotMarketMessage(bytes) ==
    LET transmissionDate == ReadBytes(bytes, 8) IN IF ~transmissionDate.ok THEN Fail ELSE
    LET transmissionTime == ReadBytes(transmissionDate.rest, 6) IN IF ~transmissionTime.ok THEN Fail ELSE
    LET baseCurrencyIsoCode == ReadBytes(transmissionTime.rest, 3) IN IF ~baseCurrencyIsoCode.ok THEN Fail ELSE
    LET smbsAskQuote == ReadBytes(baseCurrencyIsoCode.rest, 6) IN IF ~smbsAskQuote.ok THEN Fail ELSE
    LET smbsBidQuote == ReadBytes(smbsAskQuote.rest, 6) IN IF ~smbsBidQuote.ok THEN Fail ELSE
    LET smbsClosingPriceForTheDay == ReadBytes(smbsBidQuote.rest, 6) IN IF ~smbsClosingPriceForTheDay.ok THEN Fail ELSE
    LET smbsOpeningPrice == ReadBytes(smbsClosingPriceForTheDay.rest, 6) IN IF ~smbsOpeningPrice.ok THEN Fail ELSE
    LET smbsLowPrice == ReadBytes(smbsOpeningPrice.rest, 6) IN IF ~smbsLowPrice.ok THEN Fail ELSE
    LET smbsHighPrice == ReadBytes(smbsLowPrice.rest, 6) IN IF ~smbsHighPrice.ok THEN Fail ELSE
    LET smbsClearingPrice == ReadBytes(smbsHighPrice.rest, 6) IN IF ~smbsClearingPrice.ok THEN Fail ELSE
    LET smbsTradingTime == ReadBytes(smbsClearingPrice.rest, 6) IN IF ~smbsTradingTime.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(smbsTradingTime.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ transmissionDate          |-> transmissionDate.value,
         transmissionTime          |-> transmissionTime.value,
         baseCurrencyIsoCode       |-> baseCurrencyIsoCode.value,
         smbsAskQuote              |-> smbsAskQuote.value,
         smbsBidQuote              |-> smbsBidQuote.value,
         smbsClosingPriceForTheDay |-> smbsClosingPriceForTheDay.value,
         smbsOpeningPrice          |-> smbsOpeningPrice.value,
         smbsLowPrice              |-> smbsLowPrice.value,
         smbsHighPrice             |-> smbsHighPrice.value,
         smbsClearingPrice         |-> smbsClearingPrice.value,
         smbsTradingTime           |-> smbsTradingTime.value,
         endKeyword                |-> endKeyword.value ], endKeyword.rest)

ZeroCommoditySpotMarketMessage ==
    [ transmissionDate          |-> [i \in 1 .. 8 |-> 0],
      transmissionTime          |-> [i \in 1 .. 6 |-> 0],
      baseCurrencyIsoCode       |-> [i \in 1 .. 3 |-> 0],
      smbsAskQuote              |-> [i \in 1 .. 6 |-> 0],
      smbsBidQuote              |-> [i \in 1 .. 6 |-> 0],
      smbsClosingPriceForTheDay |-> [i \in 1 .. 6 |-> 0],
      smbsOpeningPrice          |-> [i \in 1 .. 6 |-> 0],
      smbsLowPrice              |-> [i \in 1 .. 6 |-> 0],
      smbsHighPrice             |-> [i \in 1 .. 6 |-> 0],
      smbsClearingPrice         |-> [i \in 1 .. 6 |-> 0],
      smbsTradingTime           |-> [i \in 1 .. 6 |-> 0],
      endKeyword                |-> [i \in 1 .. 1 |-> 0] ]

(* Commodity Spot Market Message at zero, then each field in turn at the values it is checked at *)
CheckedCommoditySpotMarketMessage ==
    { ZeroCommoditySpotMarketMessage }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.transmissionDate = one] : one \in Sample(8) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.transmissionTime = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.baseCurrencyIsoCode = one] : one \in Sample(3) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.smbsAskQuote = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.smbsBidQuote = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.smbsClosingPriceForTheDay = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.smbsOpeningPrice = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.smbsLowPrice = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.smbsHighPrice = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.smbsClearingPrice = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.smbsTradingTime = one] : one \in Sample(6) }
        \cup { [ZeroCommoditySpotMarketMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Hourly Status Message: 71 bytes                                     *)
(***************************************************************************)

UsdHourlyStatusMessage ==
    [ tradingDate      : Sample(8),
      tradingTimeRange : Sample(9),
      smbsLowPrice     : Sample(6),
      smbsHighPrice    : Sample(6),
      volumeSp         : Sample(6),
      filler35         : Sample(35),
      endKeyword       : Sample(1) ]

EncodeUsdHourlyStatusMessage(message) ==
    message.tradingDate
        \o message.tradingTimeRange
        \o message.smbsLowPrice
        \o message.smbsHighPrice
        \o message.volumeSp
        \o message.filler35
        \o message.endKeyword

DecodeUsdHourlyStatusMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET tradingTimeRange == ReadBytes(tradingDate.rest, 9) IN IF ~tradingTimeRange.ok THEN Fail ELSE
    LET smbsLowPrice == ReadBytes(tradingTimeRange.rest, 6) IN IF ~smbsLowPrice.ok THEN Fail ELSE
    LET smbsHighPrice == ReadBytes(smbsLowPrice.rest, 6) IN IF ~smbsHighPrice.ok THEN Fail ELSE
    LET volumeSp == ReadBytes(smbsHighPrice.rest, 6) IN IF ~volumeSp.ok THEN Fail ELSE
    LET filler35 == ReadBytes(volumeSp.rest, 35) IN IF ~filler35.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler35.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate      |-> tradingDate.value,
         tradingTimeRange |-> tradingTimeRange.value,
         smbsLowPrice     |-> smbsLowPrice.value,
         smbsHighPrice    |-> smbsHighPrice.value,
         volumeSp         |-> volumeSp.value,
         filler35         |-> filler35.value,
         endKeyword       |-> endKeyword.value ], endKeyword.rest)

ZeroUsdHourlyStatusMessage ==
    [ tradingDate      |-> [i \in 1 .. 8 |-> 0],
      tradingTimeRange |-> [i \in 1 .. 9 |-> 0],
      smbsLowPrice     |-> [i \in 1 .. 6 |-> 0],
      smbsHighPrice    |-> [i \in 1 .. 6 |-> 0],
      volumeSp         |-> [i \in 1 .. 6 |-> 0],
      filler35         |-> [i \in 1 .. 35 |-> 0],
      endKeyword       |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Hourly Status Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdHourlyStatusMessage ==
    { ZeroUsdHourlyStatusMessage }
        \cup { [ZeroUsdHourlyStatusMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdHourlyStatusMessage EXCEPT !.tradingTimeRange = one] : one \in Sample(9) }
        \cup { [ZeroUsdHourlyStatusMessage EXCEPT !.smbsLowPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyStatusMessage EXCEPT !.smbsHighPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyStatusMessage EXCEPT !.volumeSp = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyStatusMessage EXCEPT !.filler35 = one] : one \in Sample(35) }
        \cup { [ZeroUsdHourlyStatusMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Hourly Status 1530 Message: 71 bytes                                *)
(***************************************************************************)

UsdHourlyStatus1530Message ==
    [ tradingDate      : Sample(8),
      tradingTimeRange : Sample(9),
      smbsLowPrice     : Sample(6),
      smbsHighPrice    : Sample(6),
      volumeSp         : Sample(6),
      filler35         : Sample(35),
      endKeyword       : Sample(1) ]

EncodeUsdHourlyStatus1530Message(message) ==
    message.tradingDate
        \o message.tradingTimeRange
        \o message.smbsLowPrice
        \o message.smbsHighPrice
        \o message.volumeSp
        \o message.filler35
        \o message.endKeyword

DecodeUsdHourlyStatus1530Message(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET tradingTimeRange == ReadBytes(tradingDate.rest, 9) IN IF ~tradingTimeRange.ok THEN Fail ELSE
    LET smbsLowPrice == ReadBytes(tradingTimeRange.rest, 6) IN IF ~smbsLowPrice.ok THEN Fail ELSE
    LET smbsHighPrice == ReadBytes(smbsLowPrice.rest, 6) IN IF ~smbsHighPrice.ok THEN Fail ELSE
    LET volumeSp == ReadBytes(smbsHighPrice.rest, 6) IN IF ~volumeSp.ok THEN Fail ELSE
    LET filler35 == ReadBytes(volumeSp.rest, 35) IN IF ~filler35.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler35.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate      |-> tradingDate.value,
         tradingTimeRange |-> tradingTimeRange.value,
         smbsLowPrice     |-> smbsLowPrice.value,
         smbsHighPrice    |-> smbsHighPrice.value,
         volumeSp         |-> volumeSp.value,
         filler35         |-> filler35.value,
         endKeyword       |-> endKeyword.value ], endKeyword.rest)

ZeroUsdHourlyStatus1530Message ==
    [ tradingDate      |-> [i \in 1 .. 8 |-> 0],
      tradingTimeRange |-> [i \in 1 .. 9 |-> 0],
      smbsLowPrice     |-> [i \in 1 .. 6 |-> 0],
      smbsHighPrice    |-> [i \in 1 .. 6 |-> 0],
      volumeSp         |-> [i \in 1 .. 6 |-> 0],
      filler35         |-> [i \in 1 .. 35 |-> 0],
      endKeyword       |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Hourly Status 1530 Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdHourlyStatus1530Message ==
    { ZeroUsdHourlyStatus1530Message }
        \cup { [ZeroUsdHourlyStatus1530Message EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdHourlyStatus1530Message EXCEPT !.tradingTimeRange = one] : one \in Sample(9) }
        \cup { [ZeroUsdHourlyStatus1530Message EXCEPT !.smbsLowPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyStatus1530Message EXCEPT !.smbsHighPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyStatus1530Message EXCEPT !.volumeSp = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyStatus1530Message EXCEPT !.filler35 = one] : one \in Sample(35) }
        \cup { [ZeroUsdHourlyStatus1530Message EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Daily Price Message: 71 bytes                                       *)
(***************************************************************************)

UsdDailyPriceMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      smbsLowPrice               : Sample(6),
      smbsHighPrice              : Sample(6),
      smbsOpeningPrice           : Sample(6),
      closeRate                  : Sample(6),
      filler28                   : Sample(28),
      endKeyword                 : Sample(1) ]

EncodeUsdDailyPriceMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.smbsLowPrice
        \o message.smbsHighPrice
        \o message.smbsOpeningPrice
        \o message.closeRate
        \o message.filler28
        \o message.endKeyword

DecodeUsdDailyPriceMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET smbsLowPrice == ReadBytes(maturityDateSettlementDate.rest, 6) IN IF ~smbsLowPrice.ok THEN Fail ELSE
    LET smbsHighPrice == ReadBytes(smbsLowPrice.rest, 6) IN IF ~smbsHighPrice.ok THEN Fail ELSE
    LET smbsOpeningPrice == ReadBytes(smbsHighPrice.rest, 6) IN IF ~smbsOpeningPrice.ok THEN Fail ELSE
    LET closeRate == ReadBytes(smbsOpeningPrice.rest, 6) IN IF ~closeRate.ok THEN Fail ELSE
    LET filler28 == ReadBytes(closeRate.rest, 28) IN IF ~filler28.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler28.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         smbsLowPrice               |-> smbsLowPrice.value,
         smbsHighPrice              |-> smbsHighPrice.value,
         smbsOpeningPrice           |-> smbsOpeningPrice.value,
         closeRate                  |-> closeRate.value,
         filler28                   |-> filler28.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroUsdDailyPriceMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      smbsLowPrice               |-> [i \in 1 .. 6 |-> 0],
      smbsHighPrice              |-> [i \in 1 .. 6 |-> 0],
      smbsOpeningPrice           |-> [i \in 1 .. 6 |-> 0],
      closeRate                  |-> [i \in 1 .. 6 |-> 0],
      filler28                   |-> [i \in 1 .. 28 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Daily Price Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdDailyPriceMessage ==
    { ZeroUsdDailyPriceMessage }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.smbsLowPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.smbsHighPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.smbsOpeningPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.closeRate = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.filler28 = one] : one \in Sample(28) }
        \cup { [ZeroUsdDailyPriceMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Daily Price 1530 Message: 71 bytes                                  *)
(***************************************************************************)

UsdDailyPrice1530Message ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      smbsLowPrice               : Sample(6),
      smbsHighPrice              : Sample(6),
      smbsOpeningPrice           : Sample(6),
      rateAt1530                 : Sample(6),
      filler28                   : Sample(28),
      endKeyword                 : Sample(1) ]

EncodeUsdDailyPrice1530Message(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.smbsLowPrice
        \o message.smbsHighPrice
        \o message.smbsOpeningPrice
        \o message.rateAt1530
        \o message.filler28
        \o message.endKeyword

DecodeUsdDailyPrice1530Message(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET smbsLowPrice == ReadBytes(maturityDateSettlementDate.rest, 6) IN IF ~smbsLowPrice.ok THEN Fail ELSE
    LET smbsHighPrice == ReadBytes(smbsLowPrice.rest, 6) IN IF ~smbsHighPrice.ok THEN Fail ELSE
    LET smbsOpeningPrice == ReadBytes(smbsHighPrice.rest, 6) IN IF ~smbsOpeningPrice.ok THEN Fail ELSE
    LET rateAt1530 == ReadBytes(smbsOpeningPrice.rest, 6) IN IF ~rateAt1530.ok THEN Fail ELSE
    LET filler28 == ReadBytes(rateAt1530.rest, 28) IN IF ~filler28.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler28.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         smbsLowPrice               |-> smbsLowPrice.value,
         smbsHighPrice              |-> smbsHighPrice.value,
         smbsOpeningPrice           |-> smbsOpeningPrice.value,
         rateAt1530                 |-> rateAt1530.value,
         filler28                   |-> filler28.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroUsdDailyPrice1530Message ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      smbsLowPrice               |-> [i \in 1 .. 6 |-> 0],
      smbsHighPrice              |-> [i \in 1 .. 6 |-> 0],
      smbsOpeningPrice           |-> [i \in 1 .. 6 |-> 0],
      rateAt1530                 |-> [i \in 1 .. 6 |-> 0],
      filler28                   |-> [i \in 1 .. 28 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Daily Price 1530 Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdDailyPrice1530Message ==
    { ZeroUsdDailyPrice1530Message }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.smbsLowPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.smbsHighPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.smbsOpeningPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.rateAt1530 = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.filler28 = one] : one \in Sample(28) }
        \cup { [ZeroUsdDailyPrice1530Message EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Daily Average Message: 71 bytes                                     *)
(***************************************************************************)

UsdDailyAverageMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      volumeSp                   : Sample(6),
      averageRate                : Sample(7),
      mar                        : Sample(6),
      filler33                   : Sample(33),
      endKeyword                 : Sample(1) ]

EncodeUsdDailyAverageMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.volumeSp
        \o message.averageRate
        \o message.mar
        \o message.filler33
        \o message.endKeyword

DecodeUsdDailyAverageMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET volumeSp == ReadBytes(maturityDateSettlementDate.rest, 6) IN IF ~volumeSp.ok THEN Fail ELSE
    LET averageRate == ReadBytes(volumeSp.rest, 7) IN IF ~averageRate.ok THEN Fail ELSE
    LET mar == ReadBytes(averageRate.rest, 6) IN IF ~mar.ok THEN Fail ELSE
    LET filler33 == ReadBytes(mar.rest, 33) IN IF ~filler33.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler33.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         volumeSp                   |-> volumeSp.value,
         averageRate                |-> averageRate.value,
         mar                        |-> mar.value,
         filler33                   |-> filler33.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroUsdDailyAverageMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      volumeSp                   |-> [i \in 1 .. 6 |-> 0],
      averageRate                |-> [i \in 1 .. 7 |-> 0],
      mar                        |-> [i \in 1 .. 6 |-> 0],
      filler33                   |-> [i \in 1 .. 33 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Daily Average Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdDailyAverageMessage ==
    { ZeroUsdDailyAverageMessage }
        \cup { [ZeroUsdDailyAverageMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdDailyAverageMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroUsdDailyAverageMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdDailyAverageMessage EXCEPT !.volumeSp = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyAverageMessage EXCEPT !.averageRate = one] : one \in Sample(7) }
        \cup { [ZeroUsdDailyAverageMessage EXCEPT !.mar = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyAverageMessage EXCEPT !.filler33 = one] : one \in Sample(33) }
        \cup { [ZeroUsdDailyAverageMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Daily Average 1530 Message: 71 bytes                                *)
(***************************************************************************)

UsdDailyAverage1530Message ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      volumeSp                   : Sample(6),
      averageRate                : Sample(7),
      mar                        : Sample(6),
      filler33                   : Sample(33),
      endKeyword                 : Sample(1) ]

EncodeUsdDailyAverage1530Message(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.volumeSp
        \o message.averageRate
        \o message.mar
        \o message.filler33
        \o message.endKeyword

DecodeUsdDailyAverage1530Message(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET volumeSp == ReadBytes(maturityDateSettlementDate.rest, 6) IN IF ~volumeSp.ok THEN Fail ELSE
    LET averageRate == ReadBytes(volumeSp.rest, 7) IN IF ~averageRate.ok THEN Fail ELSE
    LET mar == ReadBytes(averageRate.rest, 6) IN IF ~mar.ok THEN Fail ELSE
    LET filler33 == ReadBytes(mar.rest, 33) IN IF ~filler33.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler33.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         volumeSp                   |-> volumeSp.value,
         averageRate                |-> averageRate.value,
         mar                        |-> mar.value,
         filler33                   |-> filler33.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroUsdDailyAverage1530Message ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      volumeSp                   |-> [i \in 1 .. 6 |-> 0],
      averageRate                |-> [i \in 1 .. 7 |-> 0],
      mar                        |-> [i \in 1 .. 6 |-> 0],
      filler33                   |-> [i \in 1 .. 33 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Daily Average 1530 Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdDailyAverage1530Message ==
    { ZeroUsdDailyAverage1530Message }
        \cup { [ZeroUsdDailyAverage1530Message EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdDailyAverage1530Message EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroUsdDailyAverage1530Message EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdDailyAverage1530Message EXCEPT !.volumeSp = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyAverage1530Message EXCEPT !.averageRate = one] : one \in Sample(7) }
        \cup { [ZeroUsdDailyAverage1530Message EXCEPT !.mar = one] : one \in Sample(6) }
        \cup { [ZeroUsdDailyAverage1530Message EXCEPT !.filler33 = one] : one \in Sample(33) }
        \cup { [ZeroUsdDailyAverage1530Message EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Cross Rate Message: 71 bytes                                            *)
(***************************************************************************)

CrossRateMessage ==
    [ announcedDate   : Sample(8),
      currencyIsoCode : Sample(3),
      crossRate       : Sample(10),
      exchangeRate    : Sample(7),
      filler42        : Sample(42),
      endKeyword      : Sample(1) ]

EncodeCrossRateMessage(message) ==
    message.announcedDate
        \o message.currencyIsoCode
        \o message.crossRate
        \o message.exchangeRate
        \o message.filler42
        \o message.endKeyword

DecodeCrossRateMessage(bytes) ==
    LET announcedDate == ReadBytes(bytes, 8) IN IF ~announcedDate.ok THEN Fail ELSE
    LET currencyIsoCode == ReadBytes(announcedDate.rest, 3) IN IF ~currencyIsoCode.ok THEN Fail ELSE
    LET crossRate == ReadBytes(currencyIsoCode.rest, 10) IN IF ~crossRate.ok THEN Fail ELSE
    LET exchangeRate == ReadBytes(crossRate.rest, 7) IN IF ~exchangeRate.ok THEN Fail ELSE
    LET filler42 == ReadBytes(exchangeRate.rest, 42) IN IF ~filler42.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler42.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ announcedDate   |-> announcedDate.value,
         currencyIsoCode |-> currencyIsoCode.value,
         crossRate       |-> crossRate.value,
         exchangeRate    |-> exchangeRate.value,
         filler42        |-> filler42.value,
         endKeyword      |-> endKeyword.value ], endKeyword.rest)

ZeroCrossRateMessage ==
    [ announcedDate   |-> [i \in 1 .. 8 |-> 0],
      currencyIsoCode |-> [i \in 1 .. 3 |-> 0],
      crossRate       |-> [i \in 1 .. 10 |-> 0],
      exchangeRate    |-> [i \in 1 .. 7 |-> 0],
      filler42        |-> [i \in 1 .. 42 |-> 0],
      endKeyword      |-> [i \in 1 .. 1 |-> 0] ]

(* Cross Rate Message at zero, then each field in turn at the values it is checked at *)
CheckedCrossRateMessage ==
    { ZeroCrossRateMessage }
        \cup { [ZeroCrossRateMessage EXCEPT !.announcedDate = one] : one \in Sample(8) }
        \cup { [ZeroCrossRateMessage EXCEPT !.currencyIsoCode = one] : one \in Sample(3) }
        \cup { [ZeroCrossRateMessage EXCEPT !.crossRate = one] : one \in Sample(10) }
        \cup { [ZeroCrossRateMessage EXCEPT !.exchangeRate = one] : one \in Sample(7) }
        \cup { [ZeroCrossRateMessage EXCEPT !.filler42 = one] : one \in Sample(42) }
        \cup { [ZeroCrossRateMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Swap Daily Message: 71 bytes                                            *)
(***************************************************************************)

SwapDailyMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      swapLowRate                : Sample(5),
      swapHighRate               : Sample(5),
      swapOpenRate               : Sample(5),
      swapCloseRate              : Sample(5),
      swapAverageRate            : Sample(5),
      swapVolume                 : Sample(6),
      filler21                   : Sample(21),
      endKeyword                 : Sample(1) ]

EncodeSwapDailyMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.swapLowRate
        \o message.swapHighRate
        \o message.swapOpenRate
        \o message.swapCloseRate
        \o message.swapAverageRate
        \o message.swapVolume
        \o message.filler21
        \o message.endKeyword

DecodeSwapDailyMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET swapLowRate == ReadBytes(maturityDateSettlementDate.rest, 5) IN IF ~swapLowRate.ok THEN Fail ELSE
    LET swapHighRate == ReadBytes(swapLowRate.rest, 5) IN IF ~swapHighRate.ok THEN Fail ELSE
    LET swapOpenRate == ReadBytes(swapHighRate.rest, 5) IN IF ~swapOpenRate.ok THEN Fail ELSE
    LET swapCloseRate == ReadBytes(swapOpenRate.rest, 5) IN IF ~swapCloseRate.ok THEN Fail ELSE
    LET swapAverageRate == ReadBytes(swapCloseRate.rest, 5) IN IF ~swapAverageRate.ok THEN Fail ELSE
    LET swapVolume == ReadBytes(swapAverageRate.rest, 6) IN IF ~swapVolume.ok THEN Fail ELSE
    LET filler21 == ReadBytes(swapVolume.rest, 21) IN IF ~filler21.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler21.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         swapLowRate                |-> swapLowRate.value,
         swapHighRate               |-> swapHighRate.value,
         swapOpenRate               |-> swapOpenRate.value,
         swapCloseRate              |-> swapCloseRate.value,
         swapAverageRate            |-> swapAverageRate.value,
         swapVolume                 |-> swapVolume.value,
         filler21                   |-> filler21.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroSwapDailyMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      swapLowRate                |-> [i \in 1 .. 5 |-> 0],
      swapHighRate               |-> [i \in 1 .. 5 |-> 0],
      swapOpenRate               |-> [i \in 1 .. 5 |-> 0],
      swapCloseRate              |-> [i \in 1 .. 5 |-> 0],
      swapAverageRate            |-> [i \in 1 .. 5 |-> 0],
      swapVolume                 |-> [i \in 1 .. 6 |-> 0],
      filler21                   |-> [i \in 1 .. 21 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Daily Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapDailyMessage ==
    { ZeroSwapDailyMessage }
        \cup { [ZeroSwapDailyMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.swapLowRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.swapHighRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.swapOpenRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.swapCloseRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.swapAverageRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.swapVolume = one] : one \in Sample(6) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.filler21 = one] : one \in Sample(21) }
        \cup { [ZeroSwapDailyMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Forward Rate: 9 bytes                                                   *)
(***************************************************************************)

ForwardRate ==
    [ maturityTypeCode : Sample(2),
      exchangeRate     : Sample(7) ]

EncodeForwardRate(message) ==
    message.maturityTypeCode
        \o message.exchangeRate

DecodeForwardRate(bytes) ==
    LET maturityTypeCode == ReadBytes(bytes, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET exchangeRate == ReadBytes(maturityTypeCode.rest, 7) IN IF ~exchangeRate.ok THEN Fail ELSE
    Ok([ maturityTypeCode |-> maturityTypeCode.value,
         exchangeRate     |-> exchangeRate.value ], exchangeRate.rest)

ZeroForwardRate ==
    [ maturityTypeCode |-> [i \in 1 .. 2 |-> 0],
      exchangeRate     |-> [i \in 1 .. 7 |-> 0] ]

(* Forward Rate at zero, then each field in turn at the values it is checked at *)
CheckedForwardRate ==
    { ZeroForwardRate }
        \cup { [ZeroForwardRate EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroForwardRate EXCEPT !.exchangeRate = one] : one \in Sample(7) }

(* A run of Forward Rate, written one after another *)
RECURSIVE EncodeForwardRateList(_)
EncodeForwardRateList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeForwardRate(Head(messages)) \o EncodeForwardRateList(Tail(messages))

(* As many Forward Rate as the field that counts them says *)
RECURSIVE ReadForwardRateList(_, _)
ReadForwardRateList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeForwardRate(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadForwardRateList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Forward Rate of each kind, for the lists that carry them *)
OneForwardRate == { ZeroForwardRate }

(* The 4 slots a run of Forward Rate is written as, whatever the field beside it says are in use *)
SlotsForwardRate == { [i \in 1 .. 4 |-> one] : one \in OneForwardRate }

(***************************************************************************)
(* Forward Rate Message                                                    *)
(***************************************************************************)

ForwardRateMessage ==
    [ announcedDate : Sample(8),
      forwardRate   : SlotsForwardRate,
      filler26      : Sample(26),
      endKeyword    : Sample(1) ]

EncodeForwardRateMessage(message) ==
    message.announcedDate
        \o EncodeForwardRateList(message.forwardRate)
        \o message.filler26
        \o message.endKeyword

DecodeForwardRateMessage(bytes) ==
    LET announcedDate == ReadBytes(bytes, 8) IN IF ~announcedDate.ok THEN Fail ELSE
    LET forwardRate == ReadForwardRateList(announcedDate.rest, 4) IN IF ~forwardRate.ok THEN Fail ELSE
    LET filler26 == ReadBytes(forwardRate.rest, 26) IN IF ~filler26.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler26.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ announcedDate |-> announcedDate.value,
         forwardRate   |-> forwardRate.value,
         filler26      |-> filler26.value,
         endKeyword    |-> endKeyword.value ], endKeyword.rest)

ZeroForwardRateMessage ==
    [ announcedDate |-> [i \in 1 .. 8 |-> 0],
      forwardRate   |-> [i \in 1 .. 4 |-> ZeroForwardRate],
      filler26      |-> [i \in 1 .. 26 |-> 0],
      endKeyword    |-> [i \in 1 .. 1 |-> 0] ]

(* Forward Rate Message at zero, then each field in turn at the values it is checked at *)
CheckedForwardRateMessage ==
    { ZeroForwardRateMessage }
        \cup { [ZeroForwardRateMessage EXCEPT !.announcedDate = one] : one \in Sample(8) }
        \cup { [ZeroForwardRateMessage EXCEPT !.forwardRate = one] : one \in SlotsForwardRate }
        \cup { [ZeroForwardRateMessage EXCEPT !.filler26 = one] : one \in Sample(26) }
        \cup { [ZeroForwardRateMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Forward Rate: 9 bytes                                                   *)
(***************************************************************************)

ForwardRate2 ==
    [ maturityTypeCode : Sample(2),
      exchangeRate     : Sample(7) ]

EncodeForwardRate2(message) ==
    message.maturityTypeCode
        \o message.exchangeRate

DecodeForwardRate2(bytes) ==
    LET maturityTypeCode == ReadBytes(bytes, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET exchangeRate == ReadBytes(maturityTypeCode.rest, 7) IN IF ~exchangeRate.ok THEN Fail ELSE
    Ok([ maturityTypeCode |-> maturityTypeCode.value,
         exchangeRate     |-> exchangeRate.value ], exchangeRate.rest)

ZeroForwardRate2 ==
    [ maturityTypeCode |-> [i \in 1 .. 2 |-> 0],
      exchangeRate     |-> [i \in 1 .. 7 |-> 0] ]

(* Forward Rate at zero, then each field in turn at the values it is checked at *)
CheckedForwardRate2 ==
    { ZeroForwardRate2 }
        \cup { [ZeroForwardRate2 EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroForwardRate2 EXCEPT !.exchangeRate = one] : one \in Sample(7) }

(* A run of Forward Rate, written one after another *)
RECURSIVE EncodeForwardRate2List(_)
EncodeForwardRate2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeForwardRate2(Head(messages)) \o EncodeForwardRate2List(Tail(messages))

(* As many Forward Rate as the field that counts them says *)
RECURSIVE ReadForwardRate2List(_, _)
ReadForwardRate2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeForwardRate2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadForwardRate2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Forward Rate of each kind, for the lists that carry them *)
OneForwardRate2 == { ZeroForwardRate2 }

(* The 4 slots a run of Forward Rate is written as, whatever the field beside it says are in use *)
SlotsForwardRate2 == { [i \in 1 .. 4 |-> one] : one \in OneForwardRate2 }

(***************************************************************************)
(* Forward Rate Swap Point Message                                         *)
(***************************************************************************)

ForwardRateSwapPointMessage ==
    [ announcedDate : Sample(8),
      forwardRate   : SlotsForwardRate2,
      filler26      : Sample(26),
      endKeyword    : Sample(1) ]

EncodeForwardRateSwapPointMessage(message) ==
    message.announcedDate
        \o EncodeForwardRate2List(message.forwardRate)
        \o message.filler26
        \o message.endKeyword

DecodeForwardRateSwapPointMessage(bytes) ==
    LET announcedDate == ReadBytes(bytes, 8) IN IF ~announcedDate.ok THEN Fail ELSE
    LET forwardRate == ReadForwardRate2List(announcedDate.rest, 4) IN IF ~forwardRate.ok THEN Fail ELSE
    LET filler26 == ReadBytes(forwardRate.rest, 26) IN IF ~filler26.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler26.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ announcedDate |-> announcedDate.value,
         forwardRate   |-> forwardRate.value,
         filler26      |-> filler26.value,
         endKeyword    |-> endKeyword.value ], endKeyword.rest)

ZeroForwardRateSwapPointMessage ==
    [ announcedDate |-> [i \in 1 .. 8 |-> 0],
      forwardRate   |-> [i \in 1 .. 4 |-> ZeroForwardRate2],
      filler26      |-> [i \in 1 .. 26 |-> 0],
      endKeyword    |-> [i \in 1 .. 1 |-> 0] ]

(* Forward Rate Swap Point Message at zero, then each field in turn at the values it is checked at *)
CheckedForwardRateSwapPointMessage ==
    { ZeroForwardRateSwapPointMessage }
        \cup { [ZeroForwardRateSwapPointMessage EXCEPT !.announcedDate = one] : one \in Sample(8) }
        \cup { [ZeroForwardRateSwapPointMessage EXCEPT !.forwardRate = one] : one \in SlotsForwardRate2 }
        \cup { [ZeroForwardRateSwapPointMessage EXCEPT !.filler26 = one] : one \in Sample(26) }
        \cup { [ZeroForwardRateSwapPointMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Monthly Average Rate Message: 71 bytes                                  *)
(***************************************************************************)

MonthlyAverageRateMessage ==
    [ announcedDate    : Sample(8),
      baseYearAndMonth : Sample(7),
      exchangeRate     : Sample(7),
      filler48         : Sample(48),
      endKeyword       : Sample(1) ]

EncodeMonthlyAverageRateMessage(message) ==
    message.announcedDate
        \o message.baseYearAndMonth
        \o message.exchangeRate
        \o message.filler48
        \o message.endKeyword

DecodeMonthlyAverageRateMessage(bytes) ==
    LET announcedDate == ReadBytes(bytes, 8) IN IF ~announcedDate.ok THEN Fail ELSE
    LET baseYearAndMonth == ReadBytes(announcedDate.rest, 7) IN IF ~baseYearAndMonth.ok THEN Fail ELSE
    LET exchangeRate == ReadBytes(baseYearAndMonth.rest, 7) IN IF ~exchangeRate.ok THEN Fail ELSE
    LET filler48 == ReadBytes(exchangeRate.rest, 48) IN IF ~filler48.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler48.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ announcedDate    |-> announcedDate.value,
         baseYearAndMonth |-> baseYearAndMonth.value,
         exchangeRate     |-> exchangeRate.value,
         filler48         |-> filler48.value,
         endKeyword       |-> endKeyword.value ], endKeyword.rest)

ZeroMonthlyAverageRateMessage ==
    [ announcedDate    |-> [i \in 1 .. 8 |-> 0],
      baseYearAndMonth |-> [i \in 1 .. 7 |-> 0],
      exchangeRate     |-> [i \in 1 .. 7 |-> 0],
      filler48         |-> [i \in 1 .. 48 |-> 0],
      endKeyword       |-> [i \in 1 .. 1 |-> 0] ]

(* Monthly Average Rate Message at zero, then each field in turn at the values it is checked at *)
CheckedMonthlyAverageRateMessage ==
    { ZeroMonthlyAverageRateMessage }
        \cup { [ZeroMonthlyAverageRateMessage EXCEPT !.announcedDate = one] : one \in Sample(8) }
        \cup { [ZeroMonthlyAverageRateMessage EXCEPT !.baseYearAndMonth = one] : one \in Sample(7) }
        \cup { [ZeroMonthlyAverageRateMessage EXCEPT !.exchangeRate = one] : one \in Sample(7) }
        \cup { [ZeroMonthlyAverageRateMessage EXCEPT !.filler48 = one] : one \in Sample(48) }
        \cup { [ZeroMonthlyAverageRateMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreign Currency Daily Price Message: 71 bytes                          *)
(***************************************************************************)

ForeignCurrencyDailyPriceMessage ==
    [ tradingDate              : Sample(8),
      currencyIsoCode          : Sample(3),
      openRate                 : Sample(8),
      highRate                 : Sample(8),
      lowRate                  : Sample(8),
      foreignCurrencyCloseRate : Sample(8),
      filler27                 : Sample(27),
      endKeyword               : Sample(1) ]

EncodeForeignCurrencyDailyPriceMessage(message) ==
    message.tradingDate
        \o message.currencyIsoCode
        \o message.openRate
        \o message.highRate
        \o message.lowRate
        \o message.foreignCurrencyCloseRate
        \o message.filler27
        \o message.endKeyword

DecodeForeignCurrencyDailyPriceMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET currencyIsoCode == ReadBytes(tradingDate.rest, 3) IN IF ~currencyIsoCode.ok THEN Fail ELSE
    LET openRate == ReadBytes(currencyIsoCode.rest, 8) IN IF ~openRate.ok THEN Fail ELSE
    LET highRate == ReadBytes(openRate.rest, 8) IN IF ~highRate.ok THEN Fail ELSE
    LET lowRate == ReadBytes(highRate.rest, 8) IN IF ~lowRate.ok THEN Fail ELSE
    LET foreignCurrencyCloseRate == ReadBytes(lowRate.rest, 8) IN IF ~foreignCurrencyCloseRate.ok THEN Fail ELSE
    LET filler27 == ReadBytes(foreignCurrencyCloseRate.rest, 27) IN IF ~filler27.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler27.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate              |-> tradingDate.value,
         currencyIsoCode          |-> currencyIsoCode.value,
         openRate                 |-> openRate.value,
         highRate                 |-> highRate.value,
         lowRate                  |-> lowRate.value,
         foreignCurrencyCloseRate |-> foreignCurrencyCloseRate.value,
         filler27                 |-> filler27.value,
         endKeyword               |-> endKeyword.value ], endKeyword.rest)

ZeroForeignCurrencyDailyPriceMessage ==
    [ tradingDate              |-> [i \in 1 .. 8 |-> 0],
      currencyIsoCode          |-> [i \in 1 .. 3 |-> 0],
      openRate                 |-> [i \in 1 .. 8 |-> 0],
      highRate                 |-> [i \in 1 .. 8 |-> 0],
      lowRate                  |-> [i \in 1 .. 8 |-> 0],
      foreignCurrencyCloseRate |-> [i \in 1 .. 8 |-> 0],
      filler27                 |-> [i \in 1 .. 27 |-> 0],
      endKeyword               |-> [i \in 1 .. 1 |-> 0] ]

(* Foreign Currency Daily Price Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignCurrencyDailyPriceMessage ==
    { ZeroForeignCurrencyDailyPriceMessage }
        \cup { [ZeroForeignCurrencyDailyPriceMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyDailyPriceMessage EXCEPT !.currencyIsoCode = one] : one \in Sample(3) }
        \cup { [ZeroForeignCurrencyDailyPriceMessage EXCEPT !.openRate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyDailyPriceMessage EXCEPT !.highRate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyDailyPriceMessage EXCEPT !.lowRate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyDailyPriceMessage EXCEPT !.foreignCurrencyCloseRate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyDailyPriceMessage EXCEPT !.filler27 = one] : one \in Sample(27) }
        \cup { [ZeroForeignCurrencyDailyPriceMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreign Currency Daily Average Message: 71 bytes                        *)
(***************************************************************************)

ForeignCurrencyDailyAverageMessage ==
    [ tradingDate                : Sample(8),
      currencyIsoCode            : Sample(3),
      foreignCurrencyAverageRate : Sample(7),
      onVolume                   : Sample(7),
      totalVolume                : Sample(7),
      libor                      : Sample(7),
      sibor                      : Sample(7),
      filler24                   : Sample(24),
      endKeyword                 : Sample(1) ]

EncodeForeignCurrencyDailyAverageMessage(message) ==
    message.tradingDate
        \o message.currencyIsoCode
        \o message.foreignCurrencyAverageRate
        \o message.onVolume
        \o message.totalVolume
        \o message.libor
        \o message.sibor
        \o message.filler24
        \o message.endKeyword

DecodeForeignCurrencyDailyAverageMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET currencyIsoCode == ReadBytes(tradingDate.rest, 3) IN IF ~currencyIsoCode.ok THEN Fail ELSE
    LET foreignCurrencyAverageRate == ReadBytes(currencyIsoCode.rest, 7) IN IF ~foreignCurrencyAverageRate.ok THEN Fail ELSE
    LET onVolume == ReadBytes(foreignCurrencyAverageRate.rest, 7) IN IF ~onVolume.ok THEN Fail ELSE
    LET totalVolume == ReadBytes(onVolume.rest, 7) IN IF ~totalVolume.ok THEN Fail ELSE
    LET libor == ReadBytes(totalVolume.rest, 7) IN IF ~libor.ok THEN Fail ELSE
    LET sibor == ReadBytes(libor.rest, 7) IN IF ~sibor.ok THEN Fail ELSE
    LET filler24 == ReadBytes(sibor.rest, 24) IN IF ~filler24.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler24.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         currencyIsoCode            |-> currencyIsoCode.value,
         foreignCurrencyAverageRate |-> foreignCurrencyAverageRate.value,
         onVolume                   |-> onVolume.value,
         totalVolume                |-> totalVolume.value,
         libor                      |-> libor.value,
         sibor                      |-> sibor.value,
         filler24                   |-> filler24.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroForeignCurrencyDailyAverageMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      currencyIsoCode            |-> [i \in 1 .. 3 |-> 0],
      foreignCurrencyAverageRate |-> [i \in 1 .. 7 |-> 0],
      onVolume                   |-> [i \in 1 .. 7 |-> 0],
      totalVolume                |-> [i \in 1 .. 7 |-> 0],
      libor                      |-> [i \in 1 .. 7 |-> 0],
      sibor                      |-> [i \in 1 .. 7 |-> 0],
      filler24                   |-> [i \in 1 .. 24 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Foreign Currency Daily Average Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignCurrencyDailyAverageMessage ==
    { ZeroForeignCurrencyDailyAverageMessage }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.currencyIsoCode = one] : one \in Sample(3) }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.foreignCurrencyAverageRate = one] : one \in Sample(7) }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.onVolume = one] : one \in Sample(7) }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.totalVolume = one] : one \in Sample(7) }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.libor = one] : one \in Sample(7) }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.sibor = one] : one \in Sample(7) }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.filler24 = one] : one \in Sample(24) }
        \cup { [ZeroForeignCurrencyDailyAverageMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Commodity Spot Batch Final Message: 71 bytes                            *)
(***************************************************************************)

CommoditySpotBatchFinalMessage ==
    [ finalRecordFill : Sample(70),
      endKeyword      : Sample(1) ]

EncodeCommoditySpotBatchFinalMessage(message) ==
    message.finalRecordFill
        \o message.endKeyword

DecodeCommoditySpotBatchFinalMessage(bytes) ==
    LET finalRecordFill == ReadBytes(bytes, 70) IN IF ~finalRecordFill.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(finalRecordFill.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ finalRecordFill |-> finalRecordFill.value,
         endKeyword      |-> endKeyword.value ], endKeyword.rest)

ZeroCommoditySpotBatchFinalMessage ==
    [ finalRecordFill |-> [i \in 1 .. 70 |-> 0],
      endKeyword      |-> [i \in 1 .. 1 |-> 0] ]

(* Commodity Spot Batch Final Message at zero, then each field in turn at the values it is checked at *)
CheckedCommoditySpotBatchFinalMessage ==
    { ZeroCommoditySpotBatchFinalMessage }
        \cup { [ZeroCommoditySpotBatchFinalMessage EXCEPT !.finalRecordFill = one] : one \in Sample(70) }
        \cup { [ZeroCommoditySpotBatchFinalMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Commodity Spot Batch Payload, selected by Batch Job Code                *)
(***************************************************************************)

UsdHourlyStatusMessageCode == 1178747441  \* "FBB1"
UsdHourlyStatus1530MessageCode == 1178747442  \* "FBB2"
UsdDailyPriceMessageCode == 1178747697  \* "FBC1"
UsdDailyPrice1530MessageCode == 1178747700  \* "FBC4"
UsdDailyAverageMessageCode == 1178747698  \* "FBC2"
UsdDailyAverage1530MessageCode == 1178747701  \* "FBC5"
CrossRateMessageCode == 1178747953  \* "FBD1"
SwapDailyMessageCode == 1178748209  \* "FBE1"
ForwardRateMessageCode == 1178748465  \* "FBF1"
ForwardRateSwapPointMessageCode == 1178748466  \* "FBF2"
MonthlyAverageRateMessageCode == 1178748721  \* "FBG1"
ForeignCurrencyDailyPriceMessageCode == 1128415537  \* "CBA1"
ForeignCurrencyDailyAverageMessageCode == 1128415538  \* "CBA2"
CommoditySpotBatchFinalMessageCode == 960051513  \* "9999"

CommoditySpotBatchPayload ==
    [ tag : {UsdHourlyStatusMessageCode}, body : UsdHourlyStatusMessage ]
        \cup [ tag : {UsdHourlyStatus1530MessageCode}, body : UsdHourlyStatus1530Message ]
        \cup [ tag : {UsdDailyPriceMessageCode}, body : UsdDailyPriceMessage ]
        \cup [ tag : {UsdDailyPrice1530MessageCode}, body : UsdDailyPrice1530Message ]
        \cup [ tag : {UsdDailyAverageMessageCode}, body : UsdDailyAverageMessage ]
        \cup [ tag : {UsdDailyAverage1530MessageCode}, body : UsdDailyAverage1530Message ]
        \cup [ tag : {CrossRateMessageCode}, body : CrossRateMessage ]
        \cup [ tag : {SwapDailyMessageCode}, body : SwapDailyMessage ]
        \cup [ tag : {ForwardRateMessageCode}, body : ForwardRateMessage ]
        \cup [ tag : {ForwardRateSwapPointMessageCode}, body : ForwardRateSwapPointMessage ]
        \cup [ tag : {MonthlyAverageRateMessageCode}, body : MonthlyAverageRateMessage ]
        \cup [ tag : {ForeignCurrencyDailyPriceMessageCode}, body : ForeignCurrencyDailyPriceMessage ]
        \cup [ tag : {ForeignCurrencyDailyAverageMessageCode}, body : ForeignCurrencyDailyAverageMessage ]
        \cup [ tag : {CommoditySpotBatchFinalMessageCode}, body : CommoditySpotBatchFinalMessage ]

EncodeCommoditySpotBatchPayload(message) ==
    CASE message.tag = UsdHourlyStatusMessageCode -> EncodeUsdHourlyStatusMessage(message.body)
      [] message.tag = UsdHourlyStatus1530MessageCode -> EncodeUsdHourlyStatus1530Message(message.body)
      [] message.tag = UsdDailyPriceMessageCode -> EncodeUsdDailyPriceMessage(message.body)
      [] message.tag = UsdDailyPrice1530MessageCode -> EncodeUsdDailyPrice1530Message(message.body)
      [] message.tag = UsdDailyAverageMessageCode -> EncodeUsdDailyAverageMessage(message.body)
      [] message.tag = UsdDailyAverage1530MessageCode -> EncodeUsdDailyAverage1530Message(message.body)
      [] message.tag = CrossRateMessageCode -> EncodeCrossRateMessage(message.body)
      [] message.tag = SwapDailyMessageCode -> EncodeSwapDailyMessage(message.body)
      [] message.tag = ForwardRateMessageCode -> EncodeForwardRateMessage(message.body)
      [] message.tag = ForwardRateSwapPointMessageCode -> EncodeForwardRateSwapPointMessage(message.body)
      [] message.tag = MonthlyAverageRateMessageCode -> EncodeMonthlyAverageRateMessage(message.body)
      [] message.tag = ForeignCurrencyDailyPriceMessageCode -> EncodeForeignCurrencyDailyPriceMessage(message.body)
      [] message.tag = ForeignCurrencyDailyAverageMessageCode -> EncodeForeignCurrencyDailyAverageMessage(message.body)
      [] message.tag = CommoditySpotBatchFinalMessageCode -> EncodeCommoditySpotBatchFinalMessage(message.body)

DecodeCommoditySpotBatchPayload(tag, bytes) ==
    LET read ==
            CASE tag = UsdHourlyStatusMessageCode -> DecodeUsdHourlyStatusMessage(bytes)
              [] tag = UsdHourlyStatus1530MessageCode -> DecodeUsdHourlyStatus1530Message(bytes)
              [] tag = UsdDailyPriceMessageCode -> DecodeUsdDailyPriceMessage(bytes)
              [] tag = UsdDailyPrice1530MessageCode -> DecodeUsdDailyPrice1530Message(bytes)
              [] tag = UsdDailyAverageMessageCode -> DecodeUsdDailyAverageMessage(bytes)
              [] tag = UsdDailyAverage1530MessageCode -> DecodeUsdDailyAverage1530Message(bytes)
              [] tag = CrossRateMessageCode -> DecodeCrossRateMessage(bytes)
              [] tag = SwapDailyMessageCode -> DecodeSwapDailyMessage(bytes)
              [] tag = ForwardRateMessageCode -> DecodeForwardRateMessage(bytes)
              [] tag = ForwardRateSwapPointMessageCode -> DecodeForwardRateSwapPointMessage(bytes)
              [] tag = MonthlyAverageRateMessageCode -> DecodeMonthlyAverageRateMessage(bytes)
              [] tag = ForeignCurrencyDailyPriceMessageCode -> DecodeForeignCurrencyDailyPriceMessage(bytes)
              [] tag = ForeignCurrencyDailyAverageMessageCode -> DecodeForeignCurrencyDailyAverageMessage(bytes)
              [] tag = CommoditySpotBatchFinalMessageCode -> DecodeCommoditySpotBatchFinalMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCommoditySpotBatchPayload == [tag |-> UsdHourlyStatusMessageCode, body |-> ZeroUsdHourlyStatusMessage]

(* Each Commodity Spot Batch Payload in turn, at the values the message it names is checked at *)
CheckedCommoditySpotBatchPayload ==
    { [tag |-> UsdHourlyStatusMessageCode, body |-> one] : one \in CheckedUsdHourlyStatusMessage }
        \cup { [tag |-> UsdHourlyStatus1530MessageCode, body |-> one] : one \in CheckedUsdHourlyStatus1530Message }
        \cup { [tag |-> UsdDailyPriceMessageCode, body |-> one] : one \in CheckedUsdDailyPriceMessage }
        \cup { [tag |-> UsdDailyPrice1530MessageCode, body |-> one] : one \in CheckedUsdDailyPrice1530Message }
        \cup { [tag |-> UsdDailyAverageMessageCode, body |-> one] : one \in CheckedUsdDailyAverageMessage }
        \cup { [tag |-> UsdDailyAverage1530MessageCode, body |-> one] : one \in CheckedUsdDailyAverage1530Message }
        \cup { [tag |-> CrossRateMessageCode, body |-> one] : one \in CheckedCrossRateMessage }
        \cup { [tag |-> SwapDailyMessageCode, body |-> one] : one \in CheckedSwapDailyMessage }
        \cup { [tag |-> ForwardRateMessageCode, body |-> one] : one \in CheckedForwardRateMessage }
        \cup { [tag |-> ForwardRateSwapPointMessageCode, body |-> one] : one \in CheckedForwardRateSwapPointMessage }
        \cup { [tag |-> MonthlyAverageRateMessageCode, body |-> one] : one \in CheckedMonthlyAverageRateMessage }
        \cup { [tag |-> ForeignCurrencyDailyPriceMessageCode, body |-> one] : one \in CheckedForeignCurrencyDailyPriceMessage }
        \cup { [tag |-> ForeignCurrencyDailyAverageMessageCode, body |-> one] : one \in CheckedForeignCurrencyDailyAverageMessage }
        \cup { [tag |-> CommoditySpotBatchFinalMessageCode, body |-> one] : one \in CheckedCommoditySpotBatchFinalMessage }

(***************************************************************************)
(* Commodity Spot Batch Message                                            *)
(***************************************************************************)

CommoditySpotBatchMessage ==
    [ commoditySpotBatchPayload : CommoditySpotBatchPayload ]

EncodeCommoditySpotBatchMessage(message) ==
    EncodeUIntBE(message.commoditySpotBatchPayload.tag, 4)
        \o EncodeCommoditySpotBatchPayload(message.commoditySpotBatchPayload)

DecodeCommoditySpotBatchMessage(bytes) ==
    LET batchJobCode == ReadUIntBE(bytes, 4) IN IF ~batchJobCode.ok THEN Fail ELSE
    LET commoditySpotBatchPayload == DecodeCommoditySpotBatchPayload(batchJobCode.value, batchJobCode.rest) IN IF ~commoditySpotBatchPayload.ok THEN Fail ELSE
    Ok([ commoditySpotBatchPayload |-> commoditySpotBatchPayload.value ], commoditySpotBatchPayload.rest)

ZeroCommoditySpotBatchMessage ==
    [ commoditySpotBatchPayload |-> ZeroCommoditySpotBatchPayload ]

(* Commodity Spot Batch Message at zero, then each field in turn at the values it is checked at *)
CheckedCommoditySpotBatchMessage ==
    { ZeroCommoditySpotBatchMessage }
        \cup { [ZeroCommoditySpotBatchMessage EXCEPT !.commoditySpotBatchPayload = one] : one \in CheckedCommoditySpotBatchPayload }

(***************************************************************************)
(* Usd Hourly Status Real Time Message: 71 bytes                           *)
(***************************************************************************)

UsdHourlyStatusRealTimeMessage ==
    [ tradingDate      : Sample(8),
      tradingTimeRange : Sample(9),
      smbsLowPrice     : Sample(6),
      smbsHighPrice    : Sample(6),
      filler41         : Sample(41),
      endKeyword       : Sample(1) ]

EncodeUsdHourlyStatusRealTimeMessage(message) ==
    message.tradingDate
        \o message.tradingTimeRange
        \o message.smbsLowPrice
        \o message.smbsHighPrice
        \o message.filler41
        \o message.endKeyword

DecodeUsdHourlyStatusRealTimeMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET tradingTimeRange == ReadBytes(tradingDate.rest, 9) IN IF ~tradingTimeRange.ok THEN Fail ELSE
    LET smbsLowPrice == ReadBytes(tradingTimeRange.rest, 6) IN IF ~smbsLowPrice.ok THEN Fail ELSE
    LET smbsHighPrice == ReadBytes(smbsLowPrice.rest, 6) IN IF ~smbsHighPrice.ok THEN Fail ELSE
    LET filler41 == ReadBytes(smbsHighPrice.rest, 41) IN IF ~filler41.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler41.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate      |-> tradingDate.value,
         tradingTimeRange |-> tradingTimeRange.value,
         smbsLowPrice     |-> smbsLowPrice.value,
         smbsHighPrice    |-> smbsHighPrice.value,
         filler41         |-> filler41.value,
         endKeyword       |-> endKeyword.value ], endKeyword.rest)

ZeroUsdHourlyStatusRealTimeMessage ==
    [ tradingDate      |-> [i \in 1 .. 8 |-> 0],
      tradingTimeRange |-> [i \in 1 .. 9 |-> 0],
      smbsLowPrice     |-> [i \in 1 .. 6 |-> 0],
      smbsHighPrice    |-> [i \in 1 .. 6 |-> 0],
      filler41         |-> [i \in 1 .. 41 |-> 0],
      endKeyword       |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Hourly Status Real Time Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdHourlyStatusRealTimeMessage ==
    { ZeroUsdHourlyStatusRealTimeMessage }
        \cup { [ZeroUsdHourlyStatusRealTimeMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdHourlyStatusRealTimeMessage EXCEPT !.tradingTimeRange = one] : one \in Sample(9) }
        \cup { [ZeroUsdHourlyStatusRealTimeMessage EXCEPT !.smbsLowPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyStatusRealTimeMessage EXCEPT !.smbsHighPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyStatusRealTimeMessage EXCEPT !.filler41 = one] : one \in Sample(41) }
        \cup { [ZeroUsdHourlyStatusRealTimeMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Order Status Message: 71 bytes                                      *)
(***************************************************************************)

UsdOrderStatusMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      bidBest                    : Sample(6),
      offerBest                  : Sample(6),
      bidVolume                  : Sample(6),
      offerVolume                : Sample(6),
      previousRate               : Sample(6),
      updateTime                 : Sample(6),
      filler16                   : Sample(16),
      endKeyword                 : Sample(1) ]

EncodeUsdOrderStatusMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.bidBest
        \o message.offerBest
        \o message.bidVolume
        \o message.offerVolume
        \o message.previousRate
        \o message.updateTime
        \o message.filler16
        \o message.endKeyword

DecodeUsdOrderStatusMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET bidBest == ReadBytes(maturityDateSettlementDate.rest, 6) IN IF ~bidBest.ok THEN Fail ELSE
    LET offerBest == ReadBytes(bidBest.rest, 6) IN IF ~offerBest.ok THEN Fail ELSE
    LET bidVolume == ReadBytes(offerBest.rest, 6) IN IF ~bidVolume.ok THEN Fail ELSE
    LET offerVolume == ReadBytes(bidVolume.rest, 6) IN IF ~offerVolume.ok THEN Fail ELSE
    LET previousRate == ReadBytes(offerVolume.rest, 6) IN IF ~previousRate.ok THEN Fail ELSE
    LET updateTime == ReadBytes(previousRate.rest, 6) IN IF ~updateTime.ok THEN Fail ELSE
    LET filler16 == ReadBytes(updateTime.rest, 16) IN IF ~filler16.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler16.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         bidBest                    |-> bidBest.value,
         offerBest                  |-> offerBest.value,
         bidVolume                  |-> bidVolume.value,
         offerVolume                |-> offerVolume.value,
         previousRate               |-> previousRate.value,
         updateTime                 |-> updateTime.value,
         filler16                   |-> filler16.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroUsdOrderStatusMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      bidBest                    |-> [i \in 1 .. 6 |-> 0],
      offerBest                  |-> [i \in 1 .. 6 |-> 0],
      bidVolume                  |-> [i \in 1 .. 6 |-> 0],
      offerVolume                |-> [i \in 1 .. 6 |-> 0],
      previousRate               |-> [i \in 1 .. 6 |-> 0],
      updateTime                 |-> [i \in 1 .. 6 |-> 0],
      filler16                   |-> [i \in 1 .. 16 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Order Status Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdOrderStatusMessage ==
    { ZeroUsdOrderStatusMessage }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.bidBest = one] : one \in Sample(6) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.offerBest = one] : one \in Sample(6) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.bidVolume = one] : one \in Sample(6) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.offerVolume = one] : one \in Sample(6) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.previousRate = one] : one \in Sample(6) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.updateTime = one] : one \in Sample(6) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.filler16 = one] : one \in Sample(16) }
        \cup { [ZeroUsdOrderStatusMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Trade Status Message: 71 bytes                                      *)
(***************************************************************************)

UsdTradeStatusMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      smbsLowPrice               : Sample(6),
      smbsHighPrice              : Sample(6),
      smbsOpeningPrice           : Sample(6),
      closeRate                  : Sample(6),
      executionTime              : Sample(6),
      filler22                   : Sample(22),
      endKeyword                 : Sample(1) ]

EncodeUsdTradeStatusMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.smbsLowPrice
        \o message.smbsHighPrice
        \o message.smbsOpeningPrice
        \o message.closeRate
        \o message.executionTime
        \o message.filler22
        \o message.endKeyword

DecodeUsdTradeStatusMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET smbsLowPrice == ReadBytes(maturityDateSettlementDate.rest, 6) IN IF ~smbsLowPrice.ok THEN Fail ELSE
    LET smbsHighPrice == ReadBytes(smbsLowPrice.rest, 6) IN IF ~smbsHighPrice.ok THEN Fail ELSE
    LET smbsOpeningPrice == ReadBytes(smbsHighPrice.rest, 6) IN IF ~smbsOpeningPrice.ok THEN Fail ELSE
    LET closeRate == ReadBytes(smbsOpeningPrice.rest, 6) IN IF ~closeRate.ok THEN Fail ELSE
    LET executionTime == ReadBytes(closeRate.rest, 6) IN IF ~executionTime.ok THEN Fail ELSE
    LET filler22 == ReadBytes(executionTime.rest, 22) IN IF ~filler22.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler22.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         smbsLowPrice               |-> smbsLowPrice.value,
         smbsHighPrice              |-> smbsHighPrice.value,
         smbsOpeningPrice           |-> smbsOpeningPrice.value,
         closeRate                  |-> closeRate.value,
         executionTime              |-> executionTime.value,
         filler22                   |-> filler22.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroUsdTradeStatusMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      smbsLowPrice               |-> [i \in 1 .. 6 |-> 0],
      smbsHighPrice              |-> [i \in 1 .. 6 |-> 0],
      smbsOpeningPrice           |-> [i \in 1 .. 6 |-> 0],
      closeRate                  |-> [i \in 1 .. 6 |-> 0],
      executionTime              |-> [i \in 1 .. 6 |-> 0],
      filler22                   |-> [i \in 1 .. 22 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Trade Status Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdTradeStatusMessage ==
    { ZeroUsdTradeStatusMessage }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.smbsLowPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.smbsHighPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.smbsOpeningPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.closeRate = one] : one \in Sample(6) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.executionTime = one] : one \in Sample(6) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.filler22 = one] : one \in Sample(22) }
        \cup { [ZeroUsdTradeStatusMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Swap Order Status Message: 71 bytes                                     *)
(***************************************************************************)

SwapOrderStatusMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      swapBidBest                : Sample(5),
      swapOfferBest              : Sample(5),
      swapBidVolume              : Sample(6),
      swapOfferVolume            : Sample(6),
      swapPrevRate               : Sample(5),
      filler25                   : Sample(25),
      endKeyword                 : Sample(1) ]

EncodeSwapOrderStatusMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.swapBidBest
        \o message.swapOfferBest
        \o message.swapBidVolume
        \o message.swapOfferVolume
        \o message.swapPrevRate
        \o message.filler25
        \o message.endKeyword

DecodeSwapOrderStatusMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET swapBidBest == ReadBytes(maturityDateSettlementDate.rest, 5) IN IF ~swapBidBest.ok THEN Fail ELSE
    LET swapOfferBest == ReadBytes(swapBidBest.rest, 5) IN IF ~swapOfferBest.ok THEN Fail ELSE
    LET swapBidVolume == ReadBytes(swapOfferBest.rest, 6) IN IF ~swapBidVolume.ok THEN Fail ELSE
    LET swapOfferVolume == ReadBytes(swapBidVolume.rest, 6) IN IF ~swapOfferVolume.ok THEN Fail ELSE
    LET swapPrevRate == ReadBytes(swapOfferVolume.rest, 5) IN IF ~swapPrevRate.ok THEN Fail ELSE
    LET filler25 == ReadBytes(swapPrevRate.rest, 25) IN IF ~filler25.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler25.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         swapBidBest                |-> swapBidBest.value,
         swapOfferBest              |-> swapOfferBest.value,
         swapBidVolume              |-> swapBidVolume.value,
         swapOfferVolume            |-> swapOfferVolume.value,
         swapPrevRate               |-> swapPrevRate.value,
         filler25                   |-> filler25.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroSwapOrderStatusMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      swapBidBest                |-> [i \in 1 .. 5 |-> 0],
      swapOfferBest              |-> [i \in 1 .. 5 |-> 0],
      swapBidVolume              |-> [i \in 1 .. 6 |-> 0],
      swapOfferVolume            |-> [i \in 1 .. 6 |-> 0],
      swapPrevRate               |-> [i \in 1 .. 5 |-> 0],
      filler25                   |-> [i \in 1 .. 25 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Order Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapOrderStatusMessage ==
    { ZeroSwapOrderStatusMessage }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.swapBidBest = one] : one \in Sample(5) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.swapOfferBest = one] : one \in Sample(5) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.swapBidVolume = one] : one \in Sample(6) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.swapOfferVolume = one] : one \in Sample(6) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.swapPrevRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.filler25 = one] : one \in Sample(25) }
        \cup { [ZeroSwapOrderStatusMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Swap Order Status 0200 Message: 71 bytes                                *)
(***************************************************************************)

SwapOrderStatus0200Message ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      smbsSwapBestOfferAmt       : Sample(5),
      smbsSwapBestBidAmt         : Sample(5),
      smbsSwapBestOfferVol       : Sample(6),
      smbsSwapBestBidVol         : Sample(6),
      smbsSwapPreviousRate       : Sample(5),
      orderTime                  : Sample(6),
      filler19                   : Sample(19),
      endKeyword                 : Sample(1) ]

EncodeSwapOrderStatus0200Message(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.smbsSwapBestOfferAmt
        \o message.smbsSwapBestBidAmt
        \o message.smbsSwapBestOfferVol
        \o message.smbsSwapBestBidVol
        \o message.smbsSwapPreviousRate
        \o message.orderTime
        \o message.filler19
        \o message.endKeyword

DecodeSwapOrderStatus0200Message(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET smbsSwapBestOfferAmt == ReadBytes(maturityDateSettlementDate.rest, 5) IN IF ~smbsSwapBestOfferAmt.ok THEN Fail ELSE
    LET smbsSwapBestBidAmt == ReadBytes(smbsSwapBestOfferAmt.rest, 5) IN IF ~smbsSwapBestBidAmt.ok THEN Fail ELSE
    LET smbsSwapBestOfferVol == ReadBytes(smbsSwapBestBidAmt.rest, 6) IN IF ~smbsSwapBestOfferVol.ok THEN Fail ELSE
    LET smbsSwapBestBidVol == ReadBytes(smbsSwapBestOfferVol.rest, 6) IN IF ~smbsSwapBestBidVol.ok THEN Fail ELSE
    LET smbsSwapPreviousRate == ReadBytes(smbsSwapBestBidVol.rest, 5) IN IF ~smbsSwapPreviousRate.ok THEN Fail ELSE
    LET orderTime == ReadBytes(smbsSwapPreviousRate.rest, 6) IN IF ~orderTime.ok THEN Fail ELSE
    LET filler19 == ReadBytes(orderTime.rest, 19) IN IF ~filler19.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler19.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         smbsSwapBestOfferAmt       |-> smbsSwapBestOfferAmt.value,
         smbsSwapBestBidAmt         |-> smbsSwapBestBidAmt.value,
         smbsSwapBestOfferVol       |-> smbsSwapBestOfferVol.value,
         smbsSwapBestBidVol         |-> smbsSwapBestBidVol.value,
         smbsSwapPreviousRate       |-> smbsSwapPreviousRate.value,
         orderTime                  |-> orderTime.value,
         filler19                   |-> filler19.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroSwapOrderStatus0200Message ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      smbsSwapBestOfferAmt       |-> [i \in 1 .. 5 |-> 0],
      smbsSwapBestBidAmt         |-> [i \in 1 .. 5 |-> 0],
      smbsSwapBestOfferVol       |-> [i \in 1 .. 6 |-> 0],
      smbsSwapBestBidVol         |-> [i \in 1 .. 6 |-> 0],
      smbsSwapPreviousRate       |-> [i \in 1 .. 5 |-> 0],
      orderTime                  |-> [i \in 1 .. 6 |-> 0],
      filler19                   |-> [i \in 1 .. 19 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Order Status 0200 Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapOrderStatus0200Message ==
    { ZeroSwapOrderStatus0200Message }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.smbsSwapBestOfferAmt = one] : one \in Sample(5) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.smbsSwapBestBidAmt = one] : one \in Sample(5) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.smbsSwapBestOfferVol = one] : one \in Sample(6) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.smbsSwapBestBidVol = one] : one \in Sample(6) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.smbsSwapPreviousRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.orderTime = one] : one \in Sample(6) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.filler19 = one] : one \in Sample(19) }
        \cup { [ZeroSwapOrderStatus0200Message EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Swap Trade Status Message: 71 bytes                                     *)
(***************************************************************************)

SwapTradeStatusMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      swapLowRate                : Sample(5),
      swapHighRate               : Sample(5),
      swapOpenRate               : Sample(5),
      swapCloseRate              : Sample(5),
      filler32                   : Sample(32),
      endKeyword                 : Sample(1) ]

EncodeSwapTradeStatusMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.swapLowRate
        \o message.swapHighRate
        \o message.swapOpenRate
        \o message.swapCloseRate
        \o message.filler32
        \o message.endKeyword

DecodeSwapTradeStatusMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET swapLowRate == ReadBytes(maturityDateSettlementDate.rest, 5) IN IF ~swapLowRate.ok THEN Fail ELSE
    LET swapHighRate == ReadBytes(swapLowRate.rest, 5) IN IF ~swapHighRate.ok THEN Fail ELSE
    LET swapOpenRate == ReadBytes(swapHighRate.rest, 5) IN IF ~swapOpenRate.ok THEN Fail ELSE
    LET swapCloseRate == ReadBytes(swapOpenRate.rest, 5) IN IF ~swapCloseRate.ok THEN Fail ELSE
    LET filler32 == ReadBytes(swapCloseRate.rest, 32) IN IF ~filler32.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler32.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         swapLowRate                |-> swapLowRate.value,
         swapHighRate               |-> swapHighRate.value,
         swapOpenRate               |-> swapOpenRate.value,
         swapCloseRate              |-> swapCloseRate.value,
         filler32                   |-> filler32.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroSwapTradeStatusMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      swapLowRate                |-> [i \in 1 .. 5 |-> 0],
      swapHighRate               |-> [i \in 1 .. 5 |-> 0],
      swapOpenRate               |-> [i \in 1 .. 5 |-> 0],
      swapCloseRate              |-> [i \in 1 .. 5 |-> 0],
      filler32                   |-> [i \in 1 .. 32 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Trade Status Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapTradeStatusMessage ==
    { ZeroSwapTradeStatusMessage }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.swapLowRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.swapHighRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.swapOpenRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.swapCloseRate = one] : one \in Sample(5) }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.filler32 = one] : one \in Sample(32) }
        \cup { [ZeroSwapTradeStatusMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Hourly Quote Message: 71 bytes                                      *)
(***************************************************************************)

UsdHourlyQuoteMessage ==
    [ tradingDate      : Sample(8),
      tradingTimeShort : Sample(4),
      smbsAskQuote     : Sample(6),
      smbsBidQuote     : Sample(6),
      filler46         : Sample(46),
      endKeyword       : Sample(1) ]

EncodeUsdHourlyQuoteMessage(message) ==
    message.tradingDate
        \o message.tradingTimeShort
        \o message.smbsAskQuote
        \o message.smbsBidQuote
        \o message.filler46
        \o message.endKeyword

DecodeUsdHourlyQuoteMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET tradingTimeShort == ReadBytes(tradingDate.rest, 4) IN IF ~tradingTimeShort.ok THEN Fail ELSE
    LET smbsAskQuote == ReadBytes(tradingTimeShort.rest, 6) IN IF ~smbsAskQuote.ok THEN Fail ELSE
    LET smbsBidQuote == ReadBytes(smbsAskQuote.rest, 6) IN IF ~smbsBidQuote.ok THEN Fail ELSE
    LET filler46 == ReadBytes(smbsBidQuote.rest, 46) IN IF ~filler46.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler46.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate      |-> tradingDate.value,
         tradingTimeShort |-> tradingTimeShort.value,
         smbsAskQuote     |-> smbsAskQuote.value,
         smbsBidQuote     |-> smbsBidQuote.value,
         filler46         |-> filler46.value,
         endKeyword       |-> endKeyword.value ], endKeyword.rest)

ZeroUsdHourlyQuoteMessage ==
    [ tradingDate      |-> [i \in 1 .. 8 |-> 0],
      tradingTimeShort |-> [i \in 1 .. 4 |-> 0],
      smbsAskQuote     |-> [i \in 1 .. 6 |-> 0],
      smbsBidQuote     |-> [i \in 1 .. 6 |-> 0],
      filler46         |-> [i \in 1 .. 46 |-> 0],
      endKeyword       |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Hourly Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdHourlyQuoteMessage ==
    { ZeroUsdHourlyQuoteMessage }
        \cup { [ZeroUsdHourlyQuoteMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdHourlyQuoteMessage EXCEPT !.tradingTimeShort = one] : one \in Sample(4) }
        \cup { [ZeroUsdHourlyQuoteMessage EXCEPT !.smbsAskQuote = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyQuoteMessage EXCEPT !.smbsBidQuote = one] : one \in Sample(6) }
        \cup { [ZeroUsdHourlyQuoteMessage EXCEPT !.filler46 = one] : one \in Sample(46) }
        \cup { [ZeroUsdHourlyQuoteMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Foreign Currency Order Status Message: 71 bytes                         *)
(***************************************************************************)

ForeignCurrencyOrderStatusMessage ==
    [ tradingDate                : Sample(8),
      currencyIsoCode            : Sample(3),
      maturityTypeCode           : Sample(2),
      bidRate                    : Sample(8),
      offerRate                  : Sample(8),
      foreignCurrencyBidVolume   : Sample(7),
      foreignCurrencyOfferVolume : Sample(7),
      filler27                   : Sample(27),
      endKeyword                 : Sample(1) ]

EncodeForeignCurrencyOrderStatusMessage(message) ==
    message.tradingDate
        \o message.currencyIsoCode
        \o message.maturityTypeCode
        \o message.bidRate
        \o message.offerRate
        \o message.foreignCurrencyBidVolume
        \o message.foreignCurrencyOfferVolume
        \o message.filler27
        \o message.endKeyword

DecodeForeignCurrencyOrderStatusMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET currencyIsoCode == ReadBytes(tradingDate.rest, 3) IN IF ~currencyIsoCode.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(currencyIsoCode.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET bidRate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~bidRate.ok THEN Fail ELSE
    LET offerRate == ReadBytes(bidRate.rest, 8) IN IF ~offerRate.ok THEN Fail ELSE
    LET foreignCurrencyBidVolume == ReadBytes(offerRate.rest, 7) IN IF ~foreignCurrencyBidVolume.ok THEN Fail ELSE
    LET foreignCurrencyOfferVolume == ReadBytes(foreignCurrencyBidVolume.rest, 7) IN IF ~foreignCurrencyOfferVolume.ok THEN Fail ELSE
    LET filler27 == ReadBytes(foreignCurrencyOfferVolume.rest, 27) IN IF ~filler27.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler27.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         currencyIsoCode            |-> currencyIsoCode.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         bidRate                    |-> bidRate.value,
         offerRate                  |-> offerRate.value,
         foreignCurrencyBidVolume   |-> foreignCurrencyBidVolume.value,
         foreignCurrencyOfferVolume |-> foreignCurrencyOfferVolume.value,
         filler27                   |-> filler27.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroForeignCurrencyOrderStatusMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      currencyIsoCode            |-> [i \in 1 .. 3 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      bidRate                    |-> [i \in 1 .. 8 |-> 0],
      offerRate                  |-> [i \in 1 .. 8 |-> 0],
      foreignCurrencyBidVolume   |-> [i \in 1 .. 7 |-> 0],
      foreignCurrencyOfferVolume |-> [i \in 1 .. 7 |-> 0],
      filler27                   |-> [i \in 1 .. 27 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Foreign Currency Order Status Message at zero, then each field in turn at the values it is checked at *)
CheckedForeignCurrencyOrderStatusMessage ==
    { ZeroForeignCurrencyOrderStatusMessage }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.currencyIsoCode = one] : one \in Sample(3) }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.bidRate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.offerRate = one] : one \in Sample(8) }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.foreignCurrencyBidVolume = one] : one \in Sample(7) }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.foreignCurrencyOfferVolume = one] : one \in Sample(7) }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.filler27 = one] : one \in Sample(27) }
        \cup { [ZeroForeignCurrencyOrderStatusMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Customer Rate Message: 71 bytes                                     *)
(***************************************************************************)

UsdCustomerRateMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      nameOfBank                 : Sample(10),
      offerBest                  : Sample(6),
      bidBest                    : Sample(6),
      smbsLowPrice               : Sample(6),
      smbsHighPrice              : Sample(6),
      smbsOpeningPrice           : Sample(6),
      mar                        : Sample(6),
      updateTime                 : Sample(6),
      endKeyword                 : Sample(1) ]

EncodeUsdCustomerRateMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.nameOfBank
        \o message.offerBest
        \o message.bidBest
        \o message.smbsLowPrice
        \o message.smbsHighPrice
        \o message.smbsOpeningPrice
        \o message.mar
        \o message.updateTime
        \o message.endKeyword

DecodeUsdCustomerRateMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET nameOfBank == ReadBytes(maturityDateSettlementDate.rest, 10) IN IF ~nameOfBank.ok THEN Fail ELSE
    LET offerBest == ReadBytes(nameOfBank.rest, 6) IN IF ~offerBest.ok THEN Fail ELSE
    LET bidBest == ReadBytes(offerBest.rest, 6) IN IF ~bidBest.ok THEN Fail ELSE
    LET smbsLowPrice == ReadBytes(bidBest.rest, 6) IN IF ~smbsLowPrice.ok THEN Fail ELSE
    LET smbsHighPrice == ReadBytes(smbsLowPrice.rest, 6) IN IF ~smbsHighPrice.ok THEN Fail ELSE
    LET smbsOpeningPrice == ReadBytes(smbsHighPrice.rest, 6) IN IF ~smbsOpeningPrice.ok THEN Fail ELSE
    LET mar == ReadBytes(smbsOpeningPrice.rest, 6) IN IF ~mar.ok THEN Fail ELSE
    LET updateTime == ReadBytes(mar.rest, 6) IN IF ~updateTime.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(updateTime.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         nameOfBank                 |-> nameOfBank.value,
         offerBest                  |-> offerBest.value,
         bidBest                    |-> bidBest.value,
         smbsLowPrice               |-> smbsLowPrice.value,
         smbsHighPrice              |-> smbsHighPrice.value,
         smbsOpeningPrice           |-> smbsOpeningPrice.value,
         mar                        |-> mar.value,
         updateTime                 |-> updateTime.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroUsdCustomerRateMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      nameOfBank                 |-> [i \in 1 .. 10 |-> 0],
      offerBest                  |-> [i \in 1 .. 6 |-> 0],
      bidBest                    |-> [i \in 1 .. 6 |-> 0],
      smbsLowPrice               |-> [i \in 1 .. 6 |-> 0],
      smbsHighPrice              |-> [i \in 1 .. 6 |-> 0],
      smbsOpeningPrice           |-> [i \in 1 .. 6 |-> 0],
      mar                        |-> [i \in 1 .. 6 |-> 0],
      updateTime                 |-> [i \in 1 .. 6 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Customer Rate Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdCustomerRateMessage ==
    { ZeroUsdCustomerRateMessage }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.nameOfBank = one] : one \in Sample(10) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.offerBest = one] : one \in Sample(6) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.bidBest = one] : one \in Sample(6) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.smbsLowPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.smbsHighPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.smbsOpeningPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.mar = one] : one \in Sample(6) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.updateTime = one] : one \in Sample(6) }
        \cup { [ZeroUsdCustomerRateMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Interbank Clearing Rate Message: 71 bytes                           *)
(***************************************************************************)

UsdInterbankClearingRateMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      tradingTimeShort           : Sample(4),
      smbsClearingPrice          : Sample(6),
      filler42                   : Sample(42),
      endKeyword                 : Sample(1) ]

EncodeUsdInterbankClearingRateMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.tradingTimeShort
        \o message.smbsClearingPrice
        \o message.filler42
        \o message.endKeyword

DecodeUsdInterbankClearingRateMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET tradingTimeShort == ReadBytes(maturityDateSettlementDate.rest, 4) IN IF ~tradingTimeShort.ok THEN Fail ELSE
    LET smbsClearingPrice == ReadBytes(tradingTimeShort.rest, 6) IN IF ~smbsClearingPrice.ok THEN Fail ELSE
    LET filler42 == ReadBytes(smbsClearingPrice.rest, 42) IN IF ~filler42.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler42.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         tradingTimeShort           |-> tradingTimeShort.value,
         smbsClearingPrice          |-> smbsClearingPrice.value,
         filler42                   |-> filler42.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroUsdInterbankClearingRateMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      tradingTimeShort           |-> [i \in 1 .. 4 |-> 0],
      smbsClearingPrice          |-> [i \in 1 .. 6 |-> 0],
      filler42                   |-> [i \in 1 .. 42 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Interbank Clearing Rate Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdInterbankClearingRateMessage ==
    { ZeroUsdInterbankClearingRateMessage }
        \cup { [ZeroUsdInterbankClearingRateMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdInterbankClearingRateMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroUsdInterbankClearingRateMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdInterbankClearingRateMessage EXCEPT !.tradingTimeShort = one] : one \in Sample(4) }
        \cup { [ZeroUsdInterbankClearingRateMessage EXCEPT !.smbsClearingPrice = one] : one \in Sample(6) }
        \cup { [ZeroUsdInterbankClearingRateMessage EXCEPT !.filler42 = one] : one \in Sample(42) }
        \cup { [ZeroUsdInterbankClearingRateMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Cnh Trade Status Message: 71 bytes                                      *)
(***************************************************************************)

CnhTradeStatusMessage ==
    [ tradingDate                : Sample(8),
      maturityTypeCode           : Sample(2),
      maturityDateSettlementDate : Sample(8),
      cnhLowRate                 : Sample(6),
      cnhHighRate                : Sample(6),
      cnhOpenRate                : Sample(6),
      cnhCloseRate               : Sample(6),
      tradingTimeSpot            : Sample(6),
      filler22                   : Sample(22),
      endKeyword                 : Sample(1) ]

EncodeCnhTradeStatusMessage(message) ==
    message.tradingDate
        \o message.maturityTypeCode
        \o message.maturityDateSettlementDate
        \o message.cnhLowRate
        \o message.cnhHighRate
        \o message.cnhOpenRate
        \o message.cnhCloseRate
        \o message.tradingTimeSpot
        \o message.filler22
        \o message.endKeyword

DecodeCnhTradeStatusMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET maturityTypeCode == ReadBytes(tradingDate.rest, 2) IN IF ~maturityTypeCode.ok THEN Fail ELSE
    LET maturityDateSettlementDate == ReadBytes(maturityTypeCode.rest, 8) IN IF ~maturityDateSettlementDate.ok THEN Fail ELSE
    LET cnhLowRate == ReadBytes(maturityDateSettlementDate.rest, 6) IN IF ~cnhLowRate.ok THEN Fail ELSE
    LET cnhHighRate == ReadBytes(cnhLowRate.rest, 6) IN IF ~cnhHighRate.ok THEN Fail ELSE
    LET cnhOpenRate == ReadBytes(cnhHighRate.rest, 6) IN IF ~cnhOpenRate.ok THEN Fail ELSE
    LET cnhCloseRate == ReadBytes(cnhOpenRate.rest, 6) IN IF ~cnhCloseRate.ok THEN Fail ELSE
    LET tradingTimeSpot == ReadBytes(cnhCloseRate.rest, 6) IN IF ~tradingTimeSpot.ok THEN Fail ELSE
    LET filler22 == ReadBytes(tradingTimeSpot.rest, 22) IN IF ~filler22.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler22.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate                |-> tradingDate.value,
         maturityTypeCode           |-> maturityTypeCode.value,
         maturityDateSettlementDate |-> maturityDateSettlementDate.value,
         cnhLowRate                 |-> cnhLowRate.value,
         cnhHighRate                |-> cnhHighRate.value,
         cnhOpenRate                |-> cnhOpenRate.value,
         cnhCloseRate               |-> cnhCloseRate.value,
         tradingTimeSpot            |-> tradingTimeSpot.value,
         filler22                   |-> filler22.value,
         endKeyword                 |-> endKeyword.value ], endKeyword.rest)

ZeroCnhTradeStatusMessage ==
    [ tradingDate                |-> [i \in 1 .. 8 |-> 0],
      maturityTypeCode           |-> [i \in 1 .. 2 |-> 0],
      maturityDateSettlementDate |-> [i \in 1 .. 8 |-> 0],
      cnhLowRate                 |-> [i \in 1 .. 6 |-> 0],
      cnhHighRate                |-> [i \in 1 .. 6 |-> 0],
      cnhOpenRate                |-> [i \in 1 .. 6 |-> 0],
      cnhCloseRate               |-> [i \in 1 .. 6 |-> 0],
      tradingTimeSpot            |-> [i \in 1 .. 6 |-> 0],
      filler22                   |-> [i \in 1 .. 22 |-> 0],
      endKeyword                 |-> [i \in 1 .. 1 |-> 0] ]

(* Cnh Trade Status Message at zero, then each field in turn at the values it is checked at *)
CheckedCnhTradeStatusMessage ==
    { ZeroCnhTradeStatusMessage }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.maturityTypeCode = one] : one \in Sample(2) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.maturityDateSettlementDate = one] : one \in Sample(8) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.cnhLowRate = one] : one \in Sample(6) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.cnhHighRate = one] : one \in Sample(6) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.cnhOpenRate = one] : one \in Sample(6) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.cnhCloseRate = one] : one \in Sample(6) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.tradingTimeSpot = one] : one \in Sample(6) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.filler22 = one] : one \in Sample(22) }
        \cup { [ZeroCnhTradeStatusMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Usd Time Weighted Average Message: 71 bytes                             *)
(***************************************************************************)

UsdTimeWeightedAverageMessage ==
    [ tradingDate     : Sample(8),
      smbsQuoteTime   : Sample(4),
      weightedAverage : Sample(7),
      filler51        : Sample(51),
      endKeyword      : Sample(1) ]

EncodeUsdTimeWeightedAverageMessage(message) ==
    message.tradingDate
        \o message.smbsQuoteTime
        \o message.weightedAverage
        \o message.filler51
        \o message.endKeyword

DecodeUsdTimeWeightedAverageMessage(bytes) ==
    LET tradingDate == ReadBytes(bytes, 8) IN IF ~tradingDate.ok THEN Fail ELSE
    LET smbsQuoteTime == ReadBytes(tradingDate.rest, 4) IN IF ~smbsQuoteTime.ok THEN Fail ELSE
    LET weightedAverage == ReadBytes(smbsQuoteTime.rest, 7) IN IF ~weightedAverage.ok THEN Fail ELSE
    LET filler51 == ReadBytes(weightedAverage.rest, 51) IN IF ~filler51.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(filler51.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ tradingDate     |-> tradingDate.value,
         smbsQuoteTime   |-> smbsQuoteTime.value,
         weightedAverage |-> weightedAverage.value,
         filler51        |-> filler51.value,
         endKeyword      |-> endKeyword.value ], endKeyword.rest)

ZeroUsdTimeWeightedAverageMessage ==
    [ tradingDate     |-> [i \in 1 .. 8 |-> 0],
      smbsQuoteTime   |-> [i \in 1 .. 4 |-> 0],
      weightedAverage |-> [i \in 1 .. 7 |-> 0],
      filler51        |-> [i \in 1 .. 51 |-> 0],
      endKeyword      |-> [i \in 1 .. 1 |-> 0] ]

(* Usd Time Weighted Average Message at zero, then each field in turn at the values it is checked at *)
CheckedUsdTimeWeightedAverageMessage ==
    { ZeroUsdTimeWeightedAverageMessage }
        \cup { [ZeroUsdTimeWeightedAverageMessage EXCEPT !.tradingDate = one] : one \in Sample(8) }
        \cup { [ZeroUsdTimeWeightedAverageMessage EXCEPT !.smbsQuoteTime = one] : one \in Sample(4) }
        \cup { [ZeroUsdTimeWeightedAverageMessage EXCEPT !.weightedAverage = one] : one \in Sample(7) }
        \cup { [ZeroUsdTimeWeightedAverageMessage EXCEPT !.filler51 = one] : one \in Sample(51) }
        \cup { [ZeroUsdTimeWeightedAverageMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Commodity Spot Real Time Final Message: 71 bytes                        *)
(***************************************************************************)

CommoditySpotRealTimeFinalMessage ==
    [ finalRecordFill : Sample(70),
      endKeyword      : Sample(1) ]

EncodeCommoditySpotRealTimeFinalMessage(message) ==
    message.finalRecordFill
        \o message.endKeyword

DecodeCommoditySpotRealTimeFinalMessage(bytes) ==
    LET finalRecordFill == ReadBytes(bytes, 70) IN IF ~finalRecordFill.ok THEN Fail ELSE
    LET endKeyword == ReadBytes(finalRecordFill.rest, 1) IN IF ~endKeyword.ok THEN Fail ELSE
    Ok([ finalRecordFill |-> finalRecordFill.value,
         endKeyword      |-> endKeyword.value ], endKeyword.rest)

ZeroCommoditySpotRealTimeFinalMessage ==
    [ finalRecordFill |-> [i \in 1 .. 70 |-> 0],
      endKeyword      |-> [i \in 1 .. 1 |-> 0] ]

(* Commodity Spot Real Time Final Message at zero, then each field in turn at the values it is checked at *)
CheckedCommoditySpotRealTimeFinalMessage ==
    { ZeroCommoditySpotRealTimeFinalMessage }
        \cup { [ZeroCommoditySpotRealTimeFinalMessage EXCEPT !.finalRecordFill = one] : one \in Sample(70) }
        \cup { [ZeroCommoditySpotRealTimeFinalMessage EXCEPT !.endKeyword = one] : one \in Sample(1) }

(***************************************************************************)
(* Commodity Spot Real Time Payload, selected by Real Time Job Code        *)
(***************************************************************************)

UsdHourlyStatusRealTimeMessageCode == 1179599665  \* "FOC1"
UsdOrderStatusMessageCode == 1179599921  \* "FOD1"
UsdTradeStatusMessageCode == 1179600177  \* "FOE1"
SwapOrderStatusMessageCode == 1179600433  \* "FOF1"
SwapOrderStatus0200MessageCode == 1179600434  \* "FOF2"
SwapTradeStatusMessageCode == 1179600689  \* "FOG1"
UsdHourlyQuoteMessageCode == 1179603249  \* "FOQ1"
ForeignCurrencyOrderStatusMessageCode == 1129267505  \* "COA1"
UsdCustomerRateMessageCode == 1431258161  \* "UOD1"
UsdInterbankClearingRateMessageCode == 1431258417  \* "UOE1"
CnhTradeStatusMessageCode == 1213154609  \* "HOE1"
UsdTimeWeightedAverageMessageCode == 1179604017  \* "FOT1"
CommoditySpotRealTimeFinalMessageCode == 960051513  \* "9999"

CommoditySpotRealTimePayload ==
    [ tag : {UsdHourlyStatusRealTimeMessageCode}, body : UsdHourlyStatusRealTimeMessage ]
        \cup [ tag : {UsdOrderStatusMessageCode}, body : UsdOrderStatusMessage ]
        \cup [ tag : {UsdTradeStatusMessageCode}, body : UsdTradeStatusMessage ]
        \cup [ tag : {SwapOrderStatusMessageCode}, body : SwapOrderStatusMessage ]
        \cup [ tag : {SwapOrderStatus0200MessageCode}, body : SwapOrderStatus0200Message ]
        \cup [ tag : {SwapTradeStatusMessageCode}, body : SwapTradeStatusMessage ]
        \cup [ tag : {UsdHourlyQuoteMessageCode}, body : UsdHourlyQuoteMessage ]
        \cup [ tag : {ForeignCurrencyOrderStatusMessageCode}, body : ForeignCurrencyOrderStatusMessage ]
        \cup [ tag : {UsdCustomerRateMessageCode}, body : UsdCustomerRateMessage ]
        \cup [ tag : {UsdInterbankClearingRateMessageCode}, body : UsdInterbankClearingRateMessage ]
        \cup [ tag : {CnhTradeStatusMessageCode}, body : CnhTradeStatusMessage ]
        \cup [ tag : {UsdTimeWeightedAverageMessageCode}, body : UsdTimeWeightedAverageMessage ]
        \cup [ tag : {CommoditySpotRealTimeFinalMessageCode}, body : CommoditySpotRealTimeFinalMessage ]

EncodeCommoditySpotRealTimePayload(message) ==
    CASE message.tag = UsdHourlyStatusRealTimeMessageCode -> EncodeUsdHourlyStatusRealTimeMessage(message.body)
      [] message.tag = UsdOrderStatusMessageCode -> EncodeUsdOrderStatusMessage(message.body)
      [] message.tag = UsdTradeStatusMessageCode -> EncodeUsdTradeStatusMessage(message.body)
      [] message.tag = SwapOrderStatusMessageCode -> EncodeSwapOrderStatusMessage(message.body)
      [] message.tag = SwapOrderStatus0200MessageCode -> EncodeSwapOrderStatus0200Message(message.body)
      [] message.tag = SwapTradeStatusMessageCode -> EncodeSwapTradeStatusMessage(message.body)
      [] message.tag = UsdHourlyQuoteMessageCode -> EncodeUsdHourlyQuoteMessage(message.body)
      [] message.tag = ForeignCurrencyOrderStatusMessageCode -> EncodeForeignCurrencyOrderStatusMessage(message.body)
      [] message.tag = UsdCustomerRateMessageCode -> EncodeUsdCustomerRateMessage(message.body)
      [] message.tag = UsdInterbankClearingRateMessageCode -> EncodeUsdInterbankClearingRateMessage(message.body)
      [] message.tag = CnhTradeStatusMessageCode -> EncodeCnhTradeStatusMessage(message.body)
      [] message.tag = UsdTimeWeightedAverageMessageCode -> EncodeUsdTimeWeightedAverageMessage(message.body)
      [] message.tag = CommoditySpotRealTimeFinalMessageCode -> EncodeCommoditySpotRealTimeFinalMessage(message.body)

DecodeCommoditySpotRealTimePayload(tag, bytes) ==
    LET read ==
            CASE tag = UsdHourlyStatusRealTimeMessageCode -> DecodeUsdHourlyStatusRealTimeMessage(bytes)
              [] tag = UsdOrderStatusMessageCode -> DecodeUsdOrderStatusMessage(bytes)
              [] tag = UsdTradeStatusMessageCode -> DecodeUsdTradeStatusMessage(bytes)
              [] tag = SwapOrderStatusMessageCode -> DecodeSwapOrderStatusMessage(bytes)
              [] tag = SwapOrderStatus0200MessageCode -> DecodeSwapOrderStatus0200Message(bytes)
              [] tag = SwapTradeStatusMessageCode -> DecodeSwapTradeStatusMessage(bytes)
              [] tag = UsdHourlyQuoteMessageCode -> DecodeUsdHourlyQuoteMessage(bytes)
              [] tag = ForeignCurrencyOrderStatusMessageCode -> DecodeForeignCurrencyOrderStatusMessage(bytes)
              [] tag = UsdCustomerRateMessageCode -> DecodeUsdCustomerRateMessage(bytes)
              [] tag = UsdInterbankClearingRateMessageCode -> DecodeUsdInterbankClearingRateMessage(bytes)
              [] tag = CnhTradeStatusMessageCode -> DecodeCnhTradeStatusMessage(bytes)
              [] tag = UsdTimeWeightedAverageMessageCode -> DecodeUsdTimeWeightedAverageMessage(bytes)
              [] tag = CommoditySpotRealTimeFinalMessageCode -> DecodeCommoditySpotRealTimeFinalMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCommoditySpotRealTimePayload == [tag |-> UsdHourlyStatusRealTimeMessageCode, body |-> ZeroUsdHourlyStatusRealTimeMessage]

(* Each Commodity Spot Real Time Payload in turn, at the values the message it names is checked at *)
CheckedCommoditySpotRealTimePayload ==
    { [tag |-> UsdHourlyStatusRealTimeMessageCode, body |-> one] : one \in CheckedUsdHourlyStatusRealTimeMessage }
        \cup { [tag |-> UsdOrderStatusMessageCode, body |-> one] : one \in CheckedUsdOrderStatusMessage }
        \cup { [tag |-> UsdTradeStatusMessageCode, body |-> one] : one \in CheckedUsdTradeStatusMessage }
        \cup { [tag |-> SwapOrderStatusMessageCode, body |-> one] : one \in CheckedSwapOrderStatusMessage }
        \cup { [tag |-> SwapOrderStatus0200MessageCode, body |-> one] : one \in CheckedSwapOrderStatus0200Message }
        \cup { [tag |-> SwapTradeStatusMessageCode, body |-> one] : one \in CheckedSwapTradeStatusMessage }
        \cup { [tag |-> UsdHourlyQuoteMessageCode, body |-> one] : one \in CheckedUsdHourlyQuoteMessage }
        \cup { [tag |-> ForeignCurrencyOrderStatusMessageCode, body |-> one] : one \in CheckedForeignCurrencyOrderStatusMessage }
        \cup { [tag |-> UsdCustomerRateMessageCode, body |-> one] : one \in CheckedUsdCustomerRateMessage }
        \cup { [tag |-> UsdInterbankClearingRateMessageCode, body |-> one] : one \in CheckedUsdInterbankClearingRateMessage }
        \cup { [tag |-> CnhTradeStatusMessageCode, body |-> one] : one \in CheckedCnhTradeStatusMessage }
        \cup { [tag |-> UsdTimeWeightedAverageMessageCode, body |-> one] : one \in CheckedUsdTimeWeightedAverageMessage }
        \cup { [tag |-> CommoditySpotRealTimeFinalMessageCode, body |-> one] : one \in CheckedCommoditySpotRealTimeFinalMessage }

(***************************************************************************)
(* Commodity Spot Real Time Message                                        *)
(***************************************************************************)

CommoditySpotRealTimeMessage ==
    [ commoditySpotRealTimePayload : CommoditySpotRealTimePayload ]

EncodeCommoditySpotRealTimeMessage(message) ==
    EncodeUIntBE(message.commoditySpotRealTimePayload.tag, 4)
        \o EncodeCommoditySpotRealTimePayload(message.commoditySpotRealTimePayload)

DecodeCommoditySpotRealTimeMessage(bytes) ==
    LET realTimeJobCode == ReadUIntBE(bytes, 4) IN IF ~realTimeJobCode.ok THEN Fail ELSE
    LET commoditySpotRealTimePayload == DecodeCommoditySpotRealTimePayload(realTimeJobCode.value, realTimeJobCode.rest) IN IF ~commoditySpotRealTimePayload.ok THEN Fail ELSE
    Ok([ commoditySpotRealTimePayload |-> commoditySpotRealTimePayload.value ], commoditySpotRealTimePayload.rest)

ZeroCommoditySpotRealTimeMessage ==
    [ commoditySpotRealTimePayload |-> ZeroCommoditySpotRealTimePayload ]

(* Commodity Spot Real Time Message at zero, then each field in turn at the values it is checked at *)
CheckedCommoditySpotRealTimeMessage ==
    { ZeroCommoditySpotRealTimeMessage }
        \cup { [ZeroCommoditySpotRealTimeMessage EXCEPT !.commoditySpotRealTimePayload = one] : one \in CheckedCommoditySpotRealTimePayload }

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
(* Payload, selected by Tr Code                                            *)
(***************************************************************************)

KOtcIssueClosingMessageCode == <<65, 54, 48, 49, 51>>  \* "A6013"
KOtcMarketOperationMessageCode == <<65, 55, 48, 49, 51>>  \* "A7013"
KOtcMarketActionMessageCode == <<71, 53, 48, 49, 51>>  \* "G5013"
KOtcQuoteMessageCode == <<65, 50, 48, 49, 51>>  \* "A2013"
KOtcOrderFilledMessageCode == <<65, 51, 48, 49, 51>>  \* "A3013"
KOtcIssueBatchMessageCode == <<65, 48, 48, 49, 51>>  \* "A0013"
KOtcPublicDisclosureBatchMessageCode == <<69, 57, 48, 49, 51>>  \* "E9013"
KOtcPublicDisclosureMessageCode == <<70, 48, 48, 49, 51>>  \* "F0013"
OtcBondTradedInfoMessageCode == <<74, 54, 48, 55, 55>>  \* "J6077"
OtcBondTradesPerInstitutionMessageCode == <<74, 55, 48, 55, 55>>  \* "J7077"
OtcBondTypesPerInvestorMessageCode == <<67, 49, 48, 55, 55>>  \* "C1077"
KBondMessageCode == <<76, 57, 48, 55, 55>>  \* "L9077"
OtcBondFinalQuotesYieldMessageCode == <<74, 53, 48, 55, 55>>  \* "J5077"
MkfIndexMessageCode == <<69, 50, 48, 48, 48>>  \* "E2000"
MkfIndexJpyMessageCode == <<79, 57, 48, 48, 48>>  \* "O9000"
WisefnIndexMessageCode == <<80, 51, 48, 48, 48>>  \* "P3000"
KisIndexMessageCode == <<66, 80, 48, 48, 48>>  \* "BP000"
MkfBondIndexMessageCode == <<75, 48, 48, 48, 48>>  \* "K0000"
KisBondIndexMessageCode == <<76, 54, 48, 48, 48>>  \* "L6000"
KebiBondIndexMessageCode == <<75, 54, 48, 48, 48>>  \* "K6000"
KabiBondIndexMessageCode == <<81, 54, 48, 48, 48>>  \* "Q6000"
NicepniBondIndexMessageCode == <<67, 69, 48, 48, 48>>  \* "CE000"
DomesticEtfInavMessageCode == <<66, 86, 48, 51, 83>>  \* "BV03S"
DomesticEtfEstimatedInavMessageCode == <<66, 87, 48, 51, 83>>  \* "BW03S"
GlobalEtfInavMessageCode == <<76, 53, 48, 51, 83>>  \* "L503S"
EtfTrackingErrorMessageCode == <<80, 54, 48, 51, 83>>  \* "P603S"
GlobalEtfTrackingErrorMessageCode == <<80, 55, 48, 51, 83>>  \* "P703S"
EtpPdfMessageCode == <<70, 56, 48, 51, 83>>  \* "F803S"
EtpOperatorInformationMessageCode == <<77, 56, 48, 51, 83>>  \* "M803S"
EtpOperatorInformationMessageCode2 == <<77, 56, 48, 53, 83>>  \* "M805S"
EtpOperatorInformationMessageCode3 == <<77, 56, 48, 49, 81>>  \* "M801Q"
EtpTransferAgentBatchMessageCode == <<78, 56, 48, 51, 83>>  \* "N803S"
EtpTransferAgentBatchMessageCode2 == <<78, 56, 48, 53, 83>>  \* "N805S"
EtpTransferAgentBatchMessageCode3 == <<78, 56, 48, 49, 81>>  \* "N801Q"
EtfRiskAppraisementMessageCode == <<81, 52, 48, 51, 83>>  \* "Q403S"
SyntheticEtfConstituentsMessageCode == <<81, 53, 48, 51, 83>>  \* "Q503S"
ElwInvestmentIndicatorSensitivityMessageCode == <<67, 55, 48, 50, 83>>  \* "C702S"
ElwLpQuotesImpliedVolatilityMessageCode == <<78, 51, 48, 50, 83>>  \* "N302S"
EtnIivMessageCode == <<83, 51, 48, 52, 83>>  \* "S304S"
EtnDisparateRatioMessageCode == <<88, 52, 48, 52, 83>>  \* "X404S"
EtnTransferAgentBatchMessageCode == <<83, 49, 48, 52, 83>>  \* "S104S"
EtnIndexConstituentsMessageCode == <<83, 50, 48, 52, 83>>  \* "S204S"
LoanTransactionAvailableQuantityMessageCode == <<67, 67, 48, 48, 48>>  \* "CC000"
ForeignerInvestmentInformationMessageCode == <<70, 49, 48, 49, 83>>  \* "F101S"
ForeignerInvestmentInformationMessageCode2 == <<70, 49, 48, 49, 81>>  \* "F101Q"
ForeignerInvestmentInformationMessageCode3 == <<70, 49, 48, 49, 88>>  \* "F101X"
ForeignerInvestmentInformationMessageCode4 == <<70, 49, 48, 49, 51>>  \* "F1013"
ForeignerInvestmentInformationMessageCode5 == <<70, 49, 48, 48, 66>>  \* "F100B"
ForeignerAvailableQuantityMessageCode == <<70, 50, 48, 49, 83>>  \* "F201S"
ForeignerAvailableQuantityMessageCode2 == <<70, 50, 48, 49, 81>>  \* "F201Q"
ForeignerAvailableQuantityMessageCode3 == <<70, 50, 48, 49, 88>>  \* "F201X"
ForeignerAvailableQuantityMessageCode4 == <<70, 50, 48, 49, 51>>  \* "F2013"
ForeignerAvailableQuantityMessageCode5 == <<70, 50, 48, 48, 66>>  \* "F200B"
ForeignerPreliminaryOrderMessageCode == <<70, 51, 48, 49, 83>>  \* "F301S"
ForeignerPreliminaryOrderMessageCode2 == <<70, 51, 48, 49, 81>>  \* "F301Q"
ForeignerPreliminaryOrderMessageCode3 == <<70, 51, 48, 49, 88>>  \* "F301X"
ForeignerPreliminaryOrderMessageCode4 == <<70, 51, 48, 49, 51>>  \* "F3013"
ForeignerPreliminaryOrderMessageCode5 == <<70, 51, 48, 48, 66>>  \* "F300B"
ForeignerConfirmedDataRetransmissionMessageCode == <<70, 52, 48, 49, 83>>  \* "F401S"
ForeignerConfirmedDataRetransmissionMessageCode2 == <<70, 52, 48, 49, 81>>  \* "F401Q"
ForeignerConfirmedDataRetransmissionMessageCode3 == <<70, 52, 48, 49, 88>>  \* "F401X"
ForeignerConfirmedDataRetransmissionMessageCode4 == <<70, 52, 48, 49, 51>>  \* "F4013"
ForeignerConfirmedDataRetransmissionMessageCode5 == <<70, 52, 48, 48, 66>>  \* "F400B"
ForeignerLimitReductionMessageCode == <<70, 53, 48, 49, 83>>  \* "F501S"
ForeignerLimitReductionMessageCode2 == <<70, 53, 48, 49, 81>>  \* "F501Q"
ForeignerLimitReductionMessageCode3 == <<70, 53, 48, 49, 88>>  \* "F501X"
ForeignerLimitReductionMessageCode4 == <<70, 53, 48, 49, 51>>  \* "F5013"
ForeignerLimitReductionMessageCode5 == <<70, 53, 48, 48, 66>>  \* "F500B"
ForeignerTradingSettlementMessageCode == <<70, 54, 48, 49, 83>>  \* "F601S"
ForeignerTradingSettlementMessageCode2 == <<70, 54, 48, 49, 81>>  \* "F601Q"
ForeignerTradingSettlementMessageCode3 == <<70, 54, 48, 49, 88>>  \* "F601X"
BondIdbMessageCode == <<74, 56, 48, 55, 55>>  \* "J8077"
LeanHogMessageCode == <<72, 56, 48, 48, 48>>  \* "H8000"
CommoditySpotMarketMessageCode == <<72, 57, 48, 54, 70>>  \* "H906F"
CommoditySpotBatchMessageCode == <<73, 48, 48, 54, 70>>  \* "I006F"
CommoditySpotRealTimeMessageCode == <<73, 49, 48, 54, 70>>  \* "I106F"
PollingDataMessageCode == <<73, 50, 48, 48, 48>>  \* "I2000"

Payload ==
    [ tag : {KOtcIssueClosingMessageCode}, body : KOtcIssueClosingMessage ]
        \cup [ tag : {KOtcMarketOperationMessageCode}, body : KOtcMarketOperationMessage ]
        \cup [ tag : {KOtcMarketActionMessageCode}, body : KOtcMarketActionMessage ]
        \cup [ tag : {KOtcQuoteMessageCode}, body : KOtcQuoteMessage ]
        \cup [ tag : {KOtcOrderFilledMessageCode}, body : KOtcOrderFilledMessage ]
        \cup [ tag : {KOtcIssueBatchMessageCode}, body : KOtcIssueBatchMessage ]
        \cup [ tag : {KOtcPublicDisclosureBatchMessageCode}, body : KOtcPublicDisclosureBatchMessage ]
        \cup [ tag : {KOtcPublicDisclosureMessageCode}, body : KOtcPublicDisclosureMessage ]
        \cup [ tag : {OtcBondTradedInfoMessageCode}, body : OtcBondTradedInfoMessage ]
        \cup [ tag : {OtcBondTradesPerInstitutionMessageCode}, body : OtcBondTradesPerInstitutionMessage ]
        \cup [ tag : {OtcBondTypesPerInvestorMessageCode}, body : OtcBondTypesPerInvestorMessage ]
        \cup [ tag : {KBondMessageCode}, body : KBondMessage ]
        \cup [ tag : {OtcBondFinalQuotesYieldMessageCode}, body : OtcBondFinalQuotesYieldMessage ]
        \cup [ tag : {MkfIndexMessageCode}, body : MkfIndexMessage ]
        \cup [ tag : {MkfIndexJpyMessageCode}, body : MkfIndexJpyMessage ]
        \cup [ tag : {WisefnIndexMessageCode}, body : WisefnIndexMessage ]
        \cup [ tag : {KisIndexMessageCode}, body : KisIndexMessage ]
        \cup [ tag : {MkfBondIndexMessageCode}, body : MkfBondIndexMessage ]
        \cup [ tag : {KisBondIndexMessageCode}, body : KisBondIndexMessage ]
        \cup [ tag : {KebiBondIndexMessageCode}, body : KebiBondIndexMessage ]
        \cup [ tag : {KabiBondIndexMessageCode}, body : KabiBondIndexMessage ]
        \cup [ tag : {NicepniBondIndexMessageCode}, body : NicepniBondIndexMessage ]
        \cup [ tag : {DomesticEtfInavMessageCode}, body : DomesticEtfInavMessage ]
        \cup [ tag : {DomesticEtfEstimatedInavMessageCode}, body : DomesticEtfEstimatedInavMessage ]
        \cup [ tag : {GlobalEtfInavMessageCode}, body : GlobalEtfInavMessage ]
        \cup [ tag : {EtfTrackingErrorMessageCode}, body : EtfTrackingErrorMessage ]
        \cup [ tag : {GlobalEtfTrackingErrorMessageCode}, body : GlobalEtfTrackingErrorMessage ]
        \cup [ tag : {EtpPdfMessageCode}, body : EtpPdfMessage ]
        \cup [ tag : {EtpOperatorInformationMessageCode}, body : EtpOperatorInformationMessage ]
        \cup [ tag : {EtpOperatorInformationMessageCode2}, body : EtpOperatorInformationMessage ]
        \cup [ tag : {EtpOperatorInformationMessageCode3}, body : EtpOperatorInformationMessage ]
        \cup [ tag : {EtpTransferAgentBatchMessageCode}, body : EtpTransferAgentBatchMessage ]
        \cup [ tag : {EtpTransferAgentBatchMessageCode2}, body : EtpTransferAgentBatchMessage ]
        \cup [ tag : {EtpTransferAgentBatchMessageCode3}, body : EtpTransferAgentBatchMessage ]
        \cup [ tag : {EtfRiskAppraisementMessageCode}, body : EtfRiskAppraisementMessage ]
        \cup [ tag : {SyntheticEtfConstituentsMessageCode}, body : SyntheticEtfConstituentsMessage ]
        \cup [ tag : {ElwInvestmentIndicatorSensitivityMessageCode}, body : ElwInvestmentIndicatorSensitivityMessage ]
        \cup [ tag : {ElwLpQuotesImpliedVolatilityMessageCode}, body : ElwLpQuotesImpliedVolatilityMessage ]
        \cup [ tag : {EtnIivMessageCode}, body : EtnIivMessage ]
        \cup [ tag : {EtnDisparateRatioMessageCode}, body : EtnDisparateRatioMessage ]
        \cup [ tag : {EtnTransferAgentBatchMessageCode}, body : EtnTransferAgentBatchMessage ]
        \cup [ tag : {EtnIndexConstituentsMessageCode}, body : EtnIndexConstituentsMessage ]
        \cup [ tag : {LoanTransactionAvailableQuantityMessageCode}, body : LoanTransactionAvailableQuantityMessage ]
        \cup [ tag : {ForeignerInvestmentInformationMessageCode}, body : ForeignerInvestmentInformationMessage ]
        \cup [ tag : {ForeignerInvestmentInformationMessageCode2}, body : ForeignerInvestmentInformationMessage ]
        \cup [ tag : {ForeignerInvestmentInformationMessageCode3}, body : ForeignerInvestmentInformationMessage ]
        \cup [ tag : {ForeignerInvestmentInformationMessageCode4}, body : ForeignerInvestmentInformationMessage ]
        \cup [ tag : {ForeignerInvestmentInformationMessageCode5}, body : ForeignerInvestmentInformationMessage ]
        \cup [ tag : {ForeignerAvailableQuantityMessageCode}, body : ForeignerAvailableQuantityMessage ]
        \cup [ tag : {ForeignerAvailableQuantityMessageCode2}, body : ForeignerAvailableQuantityMessage ]
        \cup [ tag : {ForeignerAvailableQuantityMessageCode3}, body : ForeignerAvailableQuantityMessage ]
        \cup [ tag : {ForeignerAvailableQuantityMessageCode4}, body : ForeignerAvailableQuantityMessage ]
        \cup [ tag : {ForeignerAvailableQuantityMessageCode5}, body : ForeignerAvailableQuantityMessage ]
        \cup [ tag : {ForeignerPreliminaryOrderMessageCode}, body : ForeignerPreliminaryOrderMessage ]
        \cup [ tag : {ForeignerPreliminaryOrderMessageCode2}, body : ForeignerPreliminaryOrderMessage ]
        \cup [ tag : {ForeignerPreliminaryOrderMessageCode3}, body : ForeignerPreliminaryOrderMessage ]
        \cup [ tag : {ForeignerPreliminaryOrderMessageCode4}, body : ForeignerPreliminaryOrderMessage ]
        \cup [ tag : {ForeignerPreliminaryOrderMessageCode5}, body : ForeignerPreliminaryOrderMessage ]
        \cup [ tag : {ForeignerConfirmedDataRetransmissionMessageCode}, body : ForeignerConfirmedDataRetransmissionMessage ]
        \cup [ tag : {ForeignerConfirmedDataRetransmissionMessageCode2}, body : ForeignerConfirmedDataRetransmissionMessage ]
        \cup [ tag : {ForeignerConfirmedDataRetransmissionMessageCode3}, body : ForeignerConfirmedDataRetransmissionMessage ]
        \cup [ tag : {ForeignerConfirmedDataRetransmissionMessageCode4}, body : ForeignerConfirmedDataRetransmissionMessage ]
        \cup [ tag : {ForeignerConfirmedDataRetransmissionMessageCode5}, body : ForeignerConfirmedDataRetransmissionMessage ]
        \cup [ tag : {ForeignerLimitReductionMessageCode}, body : ForeignerLimitReductionMessage ]
        \cup [ tag : {ForeignerLimitReductionMessageCode2}, body : ForeignerLimitReductionMessage ]
        \cup [ tag : {ForeignerLimitReductionMessageCode3}, body : ForeignerLimitReductionMessage ]
        \cup [ tag : {ForeignerLimitReductionMessageCode4}, body : ForeignerLimitReductionMessage ]
        \cup [ tag : {ForeignerLimitReductionMessageCode5}, body : ForeignerLimitReductionMessage ]
        \cup [ tag : {ForeignerTradingSettlementMessageCode}, body : ForeignerTradingSettlementMessage ]
        \cup [ tag : {ForeignerTradingSettlementMessageCode2}, body : ForeignerTradingSettlementMessage ]
        \cup [ tag : {ForeignerTradingSettlementMessageCode3}, body : ForeignerTradingSettlementMessage ]
        \cup [ tag : {BondIdbMessageCode}, body : BondIdbMessage ]
        \cup [ tag : {LeanHogMessageCode}, body : LeanHogMessage ]
        \cup [ tag : {CommoditySpotMarketMessageCode}, body : CommoditySpotMarketMessage ]
        \cup [ tag : {CommoditySpotBatchMessageCode}, body : CommoditySpotBatchMessage ]
        \cup [ tag : {CommoditySpotRealTimeMessageCode}, body : CommoditySpotRealTimeMessage ]
        \cup [ tag : {PollingDataMessageCode}, body : PollingDataMessage ]

EncodePayload(message) ==
    CASE message.tag = KOtcIssueClosingMessageCode -> EncodeKOtcIssueClosingMessage(message.body)
      [] message.tag = KOtcMarketOperationMessageCode -> EncodeKOtcMarketOperationMessage(message.body)
      [] message.tag = KOtcMarketActionMessageCode -> EncodeKOtcMarketActionMessage(message.body)
      [] message.tag = KOtcQuoteMessageCode -> EncodeKOtcQuoteMessage(message.body)
      [] message.tag = KOtcOrderFilledMessageCode -> EncodeKOtcOrderFilledMessage(message.body)
      [] message.tag = KOtcIssueBatchMessageCode -> EncodeKOtcIssueBatchMessage(message.body)
      [] message.tag = KOtcPublicDisclosureBatchMessageCode -> EncodeKOtcPublicDisclosureBatchMessage(message.body)
      [] message.tag = KOtcPublicDisclosureMessageCode -> EncodeKOtcPublicDisclosureMessage(message.body)
      [] message.tag = OtcBondTradedInfoMessageCode -> EncodeOtcBondTradedInfoMessage(message.body)
      [] message.tag = OtcBondTradesPerInstitutionMessageCode -> EncodeOtcBondTradesPerInstitutionMessage(message.body)
      [] message.tag = OtcBondTypesPerInvestorMessageCode -> EncodeOtcBondTypesPerInvestorMessage(message.body)
      [] message.tag = KBondMessageCode -> EncodeKBondMessage(message.body)
      [] message.tag = OtcBondFinalQuotesYieldMessageCode -> EncodeOtcBondFinalQuotesYieldMessage(message.body)
      [] message.tag = MkfIndexMessageCode -> EncodeMkfIndexMessage(message.body)
      [] message.tag = MkfIndexJpyMessageCode -> EncodeMkfIndexJpyMessage(message.body)
      [] message.tag = WisefnIndexMessageCode -> EncodeWisefnIndexMessage(message.body)
      [] message.tag = KisIndexMessageCode -> EncodeKisIndexMessage(message.body)
      [] message.tag = MkfBondIndexMessageCode -> EncodeMkfBondIndexMessage(message.body)
      [] message.tag = KisBondIndexMessageCode -> EncodeKisBondIndexMessage(message.body)
      [] message.tag = KebiBondIndexMessageCode -> EncodeKebiBondIndexMessage(message.body)
      [] message.tag = KabiBondIndexMessageCode -> EncodeKabiBondIndexMessage(message.body)
      [] message.tag = NicepniBondIndexMessageCode -> EncodeNicepniBondIndexMessage(message.body)
      [] message.tag = DomesticEtfInavMessageCode -> EncodeDomesticEtfInavMessage(message.body)
      [] message.tag = DomesticEtfEstimatedInavMessageCode -> EncodeDomesticEtfEstimatedInavMessage(message.body)
      [] message.tag = GlobalEtfInavMessageCode -> EncodeGlobalEtfInavMessage(message.body)
      [] message.tag = EtfTrackingErrorMessageCode -> EncodeEtfTrackingErrorMessage(message.body)
      [] message.tag = GlobalEtfTrackingErrorMessageCode -> EncodeGlobalEtfTrackingErrorMessage(message.body)
      [] message.tag = EtpPdfMessageCode -> EncodeEtpPdfMessage(message.body)
      [] message.tag = EtpOperatorInformationMessageCode -> EncodeEtpOperatorInformationMessage(message.body)
      [] message.tag = EtpOperatorInformationMessageCode2 -> EncodeEtpOperatorInformationMessage(message.body)
      [] message.tag = EtpOperatorInformationMessageCode3 -> EncodeEtpOperatorInformationMessage(message.body)
      [] message.tag = EtpTransferAgentBatchMessageCode -> EncodeEtpTransferAgentBatchMessage(message.body)
      [] message.tag = EtpTransferAgentBatchMessageCode2 -> EncodeEtpTransferAgentBatchMessage(message.body)
      [] message.tag = EtpTransferAgentBatchMessageCode3 -> EncodeEtpTransferAgentBatchMessage(message.body)
      [] message.tag = EtfRiskAppraisementMessageCode -> EncodeEtfRiskAppraisementMessage(message.body)
      [] message.tag = SyntheticEtfConstituentsMessageCode -> EncodeSyntheticEtfConstituentsMessage(message.body)
      [] message.tag = ElwInvestmentIndicatorSensitivityMessageCode -> EncodeElwInvestmentIndicatorSensitivityMessage(message.body)
      [] message.tag = ElwLpQuotesImpliedVolatilityMessageCode -> EncodeElwLpQuotesImpliedVolatilityMessage(message.body)
      [] message.tag = EtnIivMessageCode -> EncodeEtnIivMessage(message.body)
      [] message.tag = EtnDisparateRatioMessageCode -> EncodeEtnDisparateRatioMessage(message.body)
      [] message.tag = EtnTransferAgentBatchMessageCode -> EncodeEtnTransferAgentBatchMessage(message.body)
      [] message.tag = EtnIndexConstituentsMessageCode -> EncodeEtnIndexConstituentsMessage(message.body)
      [] message.tag = LoanTransactionAvailableQuantityMessageCode -> EncodeLoanTransactionAvailableQuantityMessage(message.body)
      [] message.tag = ForeignerInvestmentInformationMessageCode -> EncodeForeignerInvestmentInformationMessage(message.body)
      [] message.tag = ForeignerInvestmentInformationMessageCode2 -> EncodeForeignerInvestmentInformationMessage(message.body)
      [] message.tag = ForeignerInvestmentInformationMessageCode3 -> EncodeForeignerInvestmentInformationMessage(message.body)
      [] message.tag = ForeignerInvestmentInformationMessageCode4 -> EncodeForeignerInvestmentInformationMessage(message.body)
      [] message.tag = ForeignerInvestmentInformationMessageCode5 -> EncodeForeignerInvestmentInformationMessage(message.body)
      [] message.tag = ForeignerAvailableQuantityMessageCode -> EncodeForeignerAvailableQuantityMessage(message.body)
      [] message.tag = ForeignerAvailableQuantityMessageCode2 -> EncodeForeignerAvailableQuantityMessage(message.body)
      [] message.tag = ForeignerAvailableQuantityMessageCode3 -> EncodeForeignerAvailableQuantityMessage(message.body)
      [] message.tag = ForeignerAvailableQuantityMessageCode4 -> EncodeForeignerAvailableQuantityMessage(message.body)
      [] message.tag = ForeignerAvailableQuantityMessageCode5 -> EncodeForeignerAvailableQuantityMessage(message.body)
      [] message.tag = ForeignerPreliminaryOrderMessageCode -> EncodeForeignerPreliminaryOrderMessage(message.body)
      [] message.tag = ForeignerPreliminaryOrderMessageCode2 -> EncodeForeignerPreliminaryOrderMessage(message.body)
      [] message.tag = ForeignerPreliminaryOrderMessageCode3 -> EncodeForeignerPreliminaryOrderMessage(message.body)
      [] message.tag = ForeignerPreliminaryOrderMessageCode4 -> EncodeForeignerPreliminaryOrderMessage(message.body)
      [] message.tag = ForeignerPreliminaryOrderMessageCode5 -> EncodeForeignerPreliminaryOrderMessage(message.body)
      [] message.tag = ForeignerConfirmedDataRetransmissionMessageCode -> EncodeForeignerConfirmedDataRetransmissionMessage(message.body)
      [] message.tag = ForeignerConfirmedDataRetransmissionMessageCode2 -> EncodeForeignerConfirmedDataRetransmissionMessage(message.body)
      [] message.tag = ForeignerConfirmedDataRetransmissionMessageCode3 -> EncodeForeignerConfirmedDataRetransmissionMessage(message.body)
      [] message.tag = ForeignerConfirmedDataRetransmissionMessageCode4 -> EncodeForeignerConfirmedDataRetransmissionMessage(message.body)
      [] message.tag = ForeignerConfirmedDataRetransmissionMessageCode5 -> EncodeForeignerConfirmedDataRetransmissionMessage(message.body)
      [] message.tag = ForeignerLimitReductionMessageCode -> EncodeForeignerLimitReductionMessage(message.body)
      [] message.tag = ForeignerLimitReductionMessageCode2 -> EncodeForeignerLimitReductionMessage(message.body)
      [] message.tag = ForeignerLimitReductionMessageCode3 -> EncodeForeignerLimitReductionMessage(message.body)
      [] message.tag = ForeignerLimitReductionMessageCode4 -> EncodeForeignerLimitReductionMessage(message.body)
      [] message.tag = ForeignerLimitReductionMessageCode5 -> EncodeForeignerLimitReductionMessage(message.body)
      [] message.tag = ForeignerTradingSettlementMessageCode -> EncodeForeignerTradingSettlementMessage(message.body)
      [] message.tag = ForeignerTradingSettlementMessageCode2 -> EncodeForeignerTradingSettlementMessage(message.body)
      [] message.tag = ForeignerTradingSettlementMessageCode3 -> EncodeForeignerTradingSettlementMessage(message.body)
      [] message.tag = BondIdbMessageCode -> EncodeBondIdbMessage(message.body)
      [] message.tag = LeanHogMessageCode -> EncodeLeanHogMessage(message.body)
      [] message.tag = CommoditySpotMarketMessageCode -> EncodeCommoditySpotMarketMessage(message.body)
      [] message.tag = CommoditySpotBatchMessageCode -> EncodeCommoditySpotBatchMessage(message.body)
      [] message.tag = CommoditySpotRealTimeMessageCode -> EncodeCommoditySpotRealTimeMessage(message.body)
      [] message.tag = PollingDataMessageCode -> EncodePollingDataMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = KOtcIssueClosingMessageCode -> DecodeKOtcIssueClosingMessage(bytes)
              [] tag = KOtcMarketOperationMessageCode -> DecodeKOtcMarketOperationMessage(bytes)
              [] tag = KOtcMarketActionMessageCode -> DecodeKOtcMarketActionMessage(bytes)
              [] tag = KOtcQuoteMessageCode -> DecodeKOtcQuoteMessage(bytes)
              [] tag = KOtcOrderFilledMessageCode -> DecodeKOtcOrderFilledMessage(bytes)
              [] tag = KOtcIssueBatchMessageCode -> DecodeKOtcIssueBatchMessage(bytes)
              [] tag = KOtcPublicDisclosureBatchMessageCode -> DecodeKOtcPublicDisclosureBatchMessage(bytes)
              [] tag = KOtcPublicDisclosureMessageCode -> DecodeKOtcPublicDisclosureMessage(bytes)
              [] tag = OtcBondTradedInfoMessageCode -> DecodeOtcBondTradedInfoMessage(bytes)
              [] tag = OtcBondTradesPerInstitutionMessageCode -> DecodeOtcBondTradesPerInstitutionMessage(bytes)
              [] tag = OtcBondTypesPerInvestorMessageCode -> DecodeOtcBondTypesPerInvestorMessage(bytes)
              [] tag = KBondMessageCode -> DecodeKBondMessage(bytes)
              [] tag = OtcBondFinalQuotesYieldMessageCode -> DecodeOtcBondFinalQuotesYieldMessage(bytes)
              [] tag = MkfIndexMessageCode -> DecodeMkfIndexMessage(bytes)
              [] tag = MkfIndexJpyMessageCode -> DecodeMkfIndexJpyMessage(bytes)
              [] tag = WisefnIndexMessageCode -> DecodeWisefnIndexMessage(bytes)
              [] tag = KisIndexMessageCode -> DecodeKisIndexMessage(bytes)
              [] tag = MkfBondIndexMessageCode -> DecodeMkfBondIndexMessage(bytes)
              [] tag = KisBondIndexMessageCode -> DecodeKisBondIndexMessage(bytes)
              [] tag = KebiBondIndexMessageCode -> DecodeKebiBondIndexMessage(bytes)
              [] tag = KabiBondIndexMessageCode -> DecodeKabiBondIndexMessage(bytes)
              [] tag = NicepniBondIndexMessageCode -> DecodeNicepniBondIndexMessage(bytes)
              [] tag = DomesticEtfInavMessageCode -> DecodeDomesticEtfInavMessage(bytes)
              [] tag = DomesticEtfEstimatedInavMessageCode -> DecodeDomesticEtfEstimatedInavMessage(bytes)
              [] tag = GlobalEtfInavMessageCode -> DecodeGlobalEtfInavMessage(bytes)
              [] tag = EtfTrackingErrorMessageCode -> DecodeEtfTrackingErrorMessage(bytes)
              [] tag = GlobalEtfTrackingErrorMessageCode -> DecodeGlobalEtfTrackingErrorMessage(bytes)
              [] tag = EtpPdfMessageCode -> DecodeEtpPdfMessage(bytes)
              [] tag = EtpOperatorInformationMessageCode -> DecodeEtpOperatorInformationMessage(bytes)
              [] tag = EtpOperatorInformationMessageCode2 -> DecodeEtpOperatorInformationMessage(bytes)
              [] tag = EtpOperatorInformationMessageCode3 -> DecodeEtpOperatorInformationMessage(bytes)
              [] tag = EtpTransferAgentBatchMessageCode -> DecodeEtpTransferAgentBatchMessage(bytes)
              [] tag = EtpTransferAgentBatchMessageCode2 -> DecodeEtpTransferAgentBatchMessage(bytes)
              [] tag = EtpTransferAgentBatchMessageCode3 -> DecodeEtpTransferAgentBatchMessage(bytes)
              [] tag = EtfRiskAppraisementMessageCode -> DecodeEtfRiskAppraisementMessage(bytes)
              [] tag = SyntheticEtfConstituentsMessageCode -> DecodeSyntheticEtfConstituentsMessage(bytes)
              [] tag = ElwInvestmentIndicatorSensitivityMessageCode -> DecodeElwInvestmentIndicatorSensitivityMessage(bytes)
              [] tag = ElwLpQuotesImpliedVolatilityMessageCode -> DecodeElwLpQuotesImpliedVolatilityMessage(bytes)
              [] tag = EtnIivMessageCode -> DecodeEtnIivMessage(bytes)
              [] tag = EtnDisparateRatioMessageCode -> DecodeEtnDisparateRatioMessage(bytes)
              [] tag = EtnTransferAgentBatchMessageCode -> DecodeEtnTransferAgentBatchMessage(bytes)
              [] tag = EtnIndexConstituentsMessageCode -> DecodeEtnIndexConstituentsMessage(bytes)
              [] tag = LoanTransactionAvailableQuantityMessageCode -> DecodeLoanTransactionAvailableQuantityMessage(bytes)
              [] tag = ForeignerInvestmentInformationMessageCode -> DecodeForeignerInvestmentInformationMessage(bytes)
              [] tag = ForeignerInvestmentInformationMessageCode2 -> DecodeForeignerInvestmentInformationMessage(bytes)
              [] tag = ForeignerInvestmentInformationMessageCode3 -> DecodeForeignerInvestmentInformationMessage(bytes)
              [] tag = ForeignerInvestmentInformationMessageCode4 -> DecodeForeignerInvestmentInformationMessage(bytes)
              [] tag = ForeignerInvestmentInformationMessageCode5 -> DecodeForeignerInvestmentInformationMessage(bytes)
              [] tag = ForeignerAvailableQuantityMessageCode -> DecodeForeignerAvailableQuantityMessage(bytes)
              [] tag = ForeignerAvailableQuantityMessageCode2 -> DecodeForeignerAvailableQuantityMessage(bytes)
              [] tag = ForeignerAvailableQuantityMessageCode3 -> DecodeForeignerAvailableQuantityMessage(bytes)
              [] tag = ForeignerAvailableQuantityMessageCode4 -> DecodeForeignerAvailableQuantityMessage(bytes)
              [] tag = ForeignerAvailableQuantityMessageCode5 -> DecodeForeignerAvailableQuantityMessage(bytes)
              [] tag = ForeignerPreliminaryOrderMessageCode -> DecodeForeignerPreliminaryOrderMessage(bytes)
              [] tag = ForeignerPreliminaryOrderMessageCode2 -> DecodeForeignerPreliminaryOrderMessage(bytes)
              [] tag = ForeignerPreliminaryOrderMessageCode3 -> DecodeForeignerPreliminaryOrderMessage(bytes)
              [] tag = ForeignerPreliminaryOrderMessageCode4 -> DecodeForeignerPreliminaryOrderMessage(bytes)
              [] tag = ForeignerPreliminaryOrderMessageCode5 -> DecodeForeignerPreliminaryOrderMessage(bytes)
              [] tag = ForeignerConfirmedDataRetransmissionMessageCode -> DecodeForeignerConfirmedDataRetransmissionMessage(bytes)
              [] tag = ForeignerConfirmedDataRetransmissionMessageCode2 -> DecodeForeignerConfirmedDataRetransmissionMessage(bytes)
              [] tag = ForeignerConfirmedDataRetransmissionMessageCode3 -> DecodeForeignerConfirmedDataRetransmissionMessage(bytes)
              [] tag = ForeignerConfirmedDataRetransmissionMessageCode4 -> DecodeForeignerConfirmedDataRetransmissionMessage(bytes)
              [] tag = ForeignerConfirmedDataRetransmissionMessageCode5 -> DecodeForeignerConfirmedDataRetransmissionMessage(bytes)
              [] tag = ForeignerLimitReductionMessageCode -> DecodeForeignerLimitReductionMessage(bytes)
              [] tag = ForeignerLimitReductionMessageCode2 -> DecodeForeignerLimitReductionMessage(bytes)
              [] tag = ForeignerLimitReductionMessageCode3 -> DecodeForeignerLimitReductionMessage(bytes)
              [] tag = ForeignerLimitReductionMessageCode4 -> DecodeForeignerLimitReductionMessage(bytes)
              [] tag = ForeignerLimitReductionMessageCode5 -> DecodeForeignerLimitReductionMessage(bytes)
              [] tag = ForeignerTradingSettlementMessageCode -> DecodeForeignerTradingSettlementMessage(bytes)
              [] tag = ForeignerTradingSettlementMessageCode2 -> DecodeForeignerTradingSettlementMessage(bytes)
              [] tag = ForeignerTradingSettlementMessageCode3 -> DecodeForeignerTradingSettlementMessage(bytes)
              [] tag = BondIdbMessageCode -> DecodeBondIdbMessage(bytes)
              [] tag = LeanHogMessageCode -> DecodeLeanHogMessage(bytes)
              [] tag = CommoditySpotMarketMessageCode -> DecodeCommoditySpotMarketMessage(bytes)
              [] tag = CommoditySpotBatchMessageCode -> DecodeCommoditySpotBatchMessage(bytes)
              [] tag = CommoditySpotRealTimeMessageCode -> DecodeCommoditySpotRealTimeMessage(bytes)
              [] tag = PollingDataMessageCode -> DecodePollingDataMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> KOtcIssueClosingMessageCode, body |-> ZeroKOtcIssueClosingMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> KOtcIssueClosingMessageCode, body |-> one] : one \in CheckedKOtcIssueClosingMessage }
        \cup { [tag |-> KOtcMarketOperationMessageCode, body |-> one] : one \in CheckedKOtcMarketOperationMessage }
        \cup { [tag |-> KOtcMarketActionMessageCode, body |-> one] : one \in CheckedKOtcMarketActionMessage }
        \cup { [tag |-> KOtcQuoteMessageCode, body |-> one] : one \in CheckedKOtcQuoteMessage }
        \cup { [tag |-> KOtcOrderFilledMessageCode, body |-> one] : one \in CheckedKOtcOrderFilledMessage }
        \cup { [tag |-> KOtcIssueBatchMessageCode, body |-> one] : one \in CheckedKOtcIssueBatchMessage }
        \cup { [tag |-> KOtcPublicDisclosureBatchMessageCode, body |-> one] : one \in CheckedKOtcPublicDisclosureBatchMessage }
        \cup { [tag |-> KOtcPublicDisclosureMessageCode, body |-> one] : one \in CheckedKOtcPublicDisclosureMessage }
        \cup { [tag |-> OtcBondTradedInfoMessageCode, body |-> one] : one \in CheckedOtcBondTradedInfoMessage }
        \cup { [tag |-> OtcBondTradesPerInstitutionMessageCode, body |-> one] : one \in CheckedOtcBondTradesPerInstitutionMessage }
        \cup { [tag |-> OtcBondTypesPerInvestorMessageCode, body |-> one] : one \in CheckedOtcBondTypesPerInvestorMessage }
        \cup { [tag |-> KBondMessageCode, body |-> one] : one \in CheckedKBondMessage }
        \cup { [tag |-> OtcBondFinalQuotesYieldMessageCode, body |-> one] : one \in CheckedOtcBondFinalQuotesYieldMessage }
        \cup { [tag |-> MkfIndexMessageCode, body |-> one] : one \in CheckedMkfIndexMessage }
        \cup { [tag |-> MkfIndexJpyMessageCode, body |-> one] : one \in CheckedMkfIndexJpyMessage }
        \cup { [tag |-> WisefnIndexMessageCode, body |-> one] : one \in CheckedWisefnIndexMessage }
        \cup { [tag |-> KisIndexMessageCode, body |-> one] : one \in CheckedKisIndexMessage }
        \cup { [tag |-> MkfBondIndexMessageCode, body |-> one] : one \in CheckedMkfBondIndexMessage }
        \cup { [tag |-> KisBondIndexMessageCode, body |-> one] : one \in CheckedKisBondIndexMessage }
        \cup { [tag |-> KebiBondIndexMessageCode, body |-> one] : one \in CheckedKebiBondIndexMessage }
        \cup { [tag |-> KabiBondIndexMessageCode, body |-> one] : one \in CheckedKabiBondIndexMessage }
        \cup { [tag |-> NicepniBondIndexMessageCode, body |-> one] : one \in CheckedNicepniBondIndexMessage }
        \cup { [tag |-> DomesticEtfInavMessageCode, body |-> one] : one \in CheckedDomesticEtfInavMessage }
        \cup { [tag |-> DomesticEtfEstimatedInavMessageCode, body |-> one] : one \in CheckedDomesticEtfEstimatedInavMessage }
        \cup { [tag |-> GlobalEtfInavMessageCode, body |-> one] : one \in CheckedGlobalEtfInavMessage }
        \cup { [tag |-> EtfTrackingErrorMessageCode, body |-> one] : one \in CheckedEtfTrackingErrorMessage }
        \cup { [tag |-> GlobalEtfTrackingErrorMessageCode, body |-> one] : one \in CheckedGlobalEtfTrackingErrorMessage }
        \cup { [tag |-> EtpPdfMessageCode, body |-> one] : one \in CheckedEtpPdfMessage }
        \cup { [tag |-> EtpOperatorInformationMessageCode, body |-> one] : one \in CheckedEtpOperatorInformationMessage }
        \cup { [tag |-> EtpOperatorInformationMessageCode2, body |-> one] : one \in CheckedEtpOperatorInformationMessage }
        \cup { [tag |-> EtpOperatorInformationMessageCode3, body |-> one] : one \in CheckedEtpOperatorInformationMessage }
        \cup { [tag |-> EtpTransferAgentBatchMessageCode, body |-> one] : one \in CheckedEtpTransferAgentBatchMessage }
        \cup { [tag |-> EtpTransferAgentBatchMessageCode2, body |-> one] : one \in CheckedEtpTransferAgentBatchMessage }
        \cup { [tag |-> EtpTransferAgentBatchMessageCode3, body |-> one] : one \in CheckedEtpTransferAgentBatchMessage }
        \cup { [tag |-> EtfRiskAppraisementMessageCode, body |-> one] : one \in CheckedEtfRiskAppraisementMessage }
        \cup { [tag |-> SyntheticEtfConstituentsMessageCode, body |-> one] : one \in CheckedSyntheticEtfConstituentsMessage }
        \cup { [tag |-> ElwInvestmentIndicatorSensitivityMessageCode, body |-> one] : one \in CheckedElwInvestmentIndicatorSensitivityMessage }
        \cup { [tag |-> ElwLpQuotesImpliedVolatilityMessageCode, body |-> one] : one \in CheckedElwLpQuotesImpliedVolatilityMessage }
        \cup { [tag |-> EtnIivMessageCode, body |-> one] : one \in CheckedEtnIivMessage }
        \cup { [tag |-> EtnDisparateRatioMessageCode, body |-> one] : one \in CheckedEtnDisparateRatioMessage }
        \cup { [tag |-> EtnTransferAgentBatchMessageCode, body |-> one] : one \in CheckedEtnTransferAgentBatchMessage }
        \cup { [tag |-> EtnIndexConstituentsMessageCode, body |-> one] : one \in CheckedEtnIndexConstituentsMessage }
        \cup { [tag |-> LoanTransactionAvailableQuantityMessageCode, body |-> one] : one \in CheckedLoanTransactionAvailableQuantityMessage }
        \cup { [tag |-> ForeignerInvestmentInformationMessageCode, body |-> one] : one \in CheckedForeignerInvestmentInformationMessage }
        \cup { [tag |-> ForeignerInvestmentInformationMessageCode2, body |-> one] : one \in CheckedForeignerInvestmentInformationMessage }
        \cup { [tag |-> ForeignerInvestmentInformationMessageCode3, body |-> one] : one \in CheckedForeignerInvestmentInformationMessage }
        \cup { [tag |-> ForeignerInvestmentInformationMessageCode4, body |-> one] : one \in CheckedForeignerInvestmentInformationMessage }
        \cup { [tag |-> ForeignerInvestmentInformationMessageCode5, body |-> one] : one \in CheckedForeignerInvestmentInformationMessage }
        \cup { [tag |-> ForeignerAvailableQuantityMessageCode, body |-> one] : one \in CheckedForeignerAvailableQuantityMessage }
        \cup { [tag |-> ForeignerAvailableQuantityMessageCode2, body |-> one] : one \in CheckedForeignerAvailableQuantityMessage }
        \cup { [tag |-> ForeignerAvailableQuantityMessageCode3, body |-> one] : one \in CheckedForeignerAvailableQuantityMessage }
        \cup { [tag |-> ForeignerAvailableQuantityMessageCode4, body |-> one] : one \in CheckedForeignerAvailableQuantityMessage }
        \cup { [tag |-> ForeignerAvailableQuantityMessageCode5, body |-> one] : one \in CheckedForeignerAvailableQuantityMessage }
        \cup { [tag |-> ForeignerPreliminaryOrderMessageCode, body |-> one] : one \in CheckedForeignerPreliminaryOrderMessage }
        \cup { [tag |-> ForeignerPreliminaryOrderMessageCode2, body |-> one] : one \in CheckedForeignerPreliminaryOrderMessage }
        \cup { [tag |-> ForeignerPreliminaryOrderMessageCode3, body |-> one] : one \in CheckedForeignerPreliminaryOrderMessage }
        \cup { [tag |-> ForeignerPreliminaryOrderMessageCode4, body |-> one] : one \in CheckedForeignerPreliminaryOrderMessage }
        \cup { [tag |-> ForeignerPreliminaryOrderMessageCode5, body |-> one] : one \in CheckedForeignerPreliminaryOrderMessage }
        \cup { [tag |-> ForeignerConfirmedDataRetransmissionMessageCode, body |-> one] : one \in CheckedForeignerConfirmedDataRetransmissionMessage }
        \cup { [tag |-> ForeignerConfirmedDataRetransmissionMessageCode2, body |-> one] : one \in CheckedForeignerConfirmedDataRetransmissionMessage }
        \cup { [tag |-> ForeignerConfirmedDataRetransmissionMessageCode3, body |-> one] : one \in CheckedForeignerConfirmedDataRetransmissionMessage }
        \cup { [tag |-> ForeignerConfirmedDataRetransmissionMessageCode4, body |-> one] : one \in CheckedForeignerConfirmedDataRetransmissionMessage }
        \cup { [tag |-> ForeignerConfirmedDataRetransmissionMessageCode5, body |-> one] : one \in CheckedForeignerConfirmedDataRetransmissionMessage }
        \cup { [tag |-> ForeignerLimitReductionMessageCode, body |-> one] : one \in CheckedForeignerLimitReductionMessage }
        \cup { [tag |-> ForeignerLimitReductionMessageCode2, body |-> one] : one \in CheckedForeignerLimitReductionMessage }
        \cup { [tag |-> ForeignerLimitReductionMessageCode3, body |-> one] : one \in CheckedForeignerLimitReductionMessage }
        \cup { [tag |-> ForeignerLimitReductionMessageCode4, body |-> one] : one \in CheckedForeignerLimitReductionMessage }
        \cup { [tag |-> ForeignerLimitReductionMessageCode5, body |-> one] : one \in CheckedForeignerLimitReductionMessage }
        \cup { [tag |-> ForeignerTradingSettlementMessageCode, body |-> one] : one \in CheckedForeignerTradingSettlementMessage }
        \cup { [tag |-> ForeignerTradingSettlementMessageCode2, body |-> one] : one \in CheckedForeignerTradingSettlementMessage }
        \cup { [tag |-> ForeignerTradingSettlementMessageCode3, body |-> one] : one \in CheckedForeignerTradingSettlementMessage }
        \cup { [tag |-> BondIdbMessageCode, body |-> one] : one \in CheckedBondIdbMessage }
        \cup { [tag |-> LeanHogMessageCode, body |-> one] : one \in CheckedLeanHogMessage }
        \cup { [tag |-> CommoditySpotMarketMessageCode, body |-> one] : one \in CheckedCommoditySpotMarketMessage }
        \cup { [tag |-> CommoditySpotBatchMessageCode, body |-> one] : one \in CheckedCommoditySpotBatchMessage }
        \cup { [tag |-> CommoditySpotRealTimeMessageCode, body |-> one] : one \in CheckedCommoditySpotRealTimeMessage }
        \cup { [tag |-> PollingDataMessageCode, body |-> one] : one \in CheckedPollingDataMessage }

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
    { [ZeroPacket EXCEPT !.payload = [tag |-> KOtcIssueClosingMessageCode, body |-> ZeroKOtcIssueClosingMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KOtcMarketOperationMessageCode, body |-> ZeroKOtcMarketOperationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KOtcMarketActionMessageCode, body |-> ZeroKOtcMarketActionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KOtcQuoteMessageCode, body |-> ZeroKOtcQuoteMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KOtcOrderFilledMessageCode, body |-> ZeroKOtcOrderFilledMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KOtcIssueBatchMessageCode, body |-> ZeroKOtcIssueBatchMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KOtcPublicDisclosureBatchMessageCode, body |-> ZeroKOtcPublicDisclosureBatchMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KOtcPublicDisclosureMessageCode, body |-> ZeroKOtcPublicDisclosureMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OtcBondTradedInfoMessageCode, body |-> ZeroOtcBondTradedInfoMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OtcBondTradesPerInstitutionMessageCode, body |-> ZeroOtcBondTradesPerInstitutionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OtcBondTypesPerInvestorMessageCode, body |-> ZeroOtcBondTypesPerInvestorMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KBondMessageCode, body |-> ZeroKBondMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> OtcBondFinalQuotesYieldMessageCode, body |-> ZeroOtcBondFinalQuotesYieldMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MkfIndexMessageCode, body |-> ZeroMkfIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MkfIndexJpyMessageCode, body |-> ZeroMkfIndexJpyMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> WisefnIndexMessageCode, body |-> ZeroWisefnIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KisIndexMessageCode, body |-> ZeroKisIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> MkfBondIndexMessageCode, body |-> ZeroMkfBondIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KisBondIndexMessageCode, body |-> ZeroKisBondIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KebiBondIndexMessageCode, body |-> ZeroKebiBondIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> KabiBondIndexMessageCode, body |-> ZeroKabiBondIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> NicepniBondIndexMessageCode, body |-> ZeroNicepniBondIndexMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DomesticEtfInavMessageCode, body |-> ZeroDomesticEtfInavMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> DomesticEtfEstimatedInavMessageCode, body |-> ZeroDomesticEtfEstimatedInavMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> GlobalEtfInavMessageCode, body |-> ZeroGlobalEtfInavMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtfTrackingErrorMessageCode, body |-> ZeroEtfTrackingErrorMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> GlobalEtfTrackingErrorMessageCode, body |-> ZeroGlobalEtfTrackingErrorMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtpPdfMessageCode, body |-> ZeroEtpPdfMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtpOperatorInformationMessageCode, body |-> ZeroEtpOperatorInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtpOperatorInformationMessageCode2, body |-> ZeroEtpOperatorInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtpOperatorInformationMessageCode3, body |-> ZeroEtpOperatorInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtpTransferAgentBatchMessageCode, body |-> ZeroEtpTransferAgentBatchMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtpTransferAgentBatchMessageCode2, body |-> ZeroEtpTransferAgentBatchMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtpTransferAgentBatchMessageCode3, body |-> ZeroEtpTransferAgentBatchMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtfRiskAppraisementMessageCode, body |-> ZeroEtfRiskAppraisementMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> SyntheticEtfConstituentsMessageCode, body |-> ZeroSyntheticEtfConstituentsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ElwInvestmentIndicatorSensitivityMessageCode, body |-> ZeroElwInvestmentIndicatorSensitivityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ElwLpQuotesImpliedVolatilityMessageCode, body |-> ZeroElwLpQuotesImpliedVolatilityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtnIivMessageCode, body |-> ZeroEtnIivMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtnDisparateRatioMessageCode, body |-> ZeroEtnDisparateRatioMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtnTransferAgentBatchMessageCode, body |-> ZeroEtnTransferAgentBatchMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> EtnIndexConstituentsMessageCode, body |-> ZeroEtnIndexConstituentsMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> LoanTransactionAvailableQuantityMessageCode, body |-> ZeroLoanTransactionAvailableQuantityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerInvestmentInformationMessageCode, body |-> ZeroForeignerInvestmentInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerInvestmentInformationMessageCode2, body |-> ZeroForeignerInvestmentInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerInvestmentInformationMessageCode3, body |-> ZeroForeignerInvestmentInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerInvestmentInformationMessageCode4, body |-> ZeroForeignerInvestmentInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerInvestmentInformationMessageCode5, body |-> ZeroForeignerInvestmentInformationMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerAvailableQuantityMessageCode, body |-> ZeroForeignerAvailableQuantityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerAvailableQuantityMessageCode2, body |-> ZeroForeignerAvailableQuantityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerAvailableQuantityMessageCode3, body |-> ZeroForeignerAvailableQuantityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerAvailableQuantityMessageCode4, body |-> ZeroForeignerAvailableQuantityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerAvailableQuantityMessageCode5, body |-> ZeroForeignerAvailableQuantityMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerPreliminaryOrderMessageCode, body |-> ZeroForeignerPreliminaryOrderMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerPreliminaryOrderMessageCode2, body |-> ZeroForeignerPreliminaryOrderMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerPreliminaryOrderMessageCode3, body |-> ZeroForeignerPreliminaryOrderMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerPreliminaryOrderMessageCode4, body |-> ZeroForeignerPreliminaryOrderMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerPreliminaryOrderMessageCode5, body |-> ZeroForeignerPreliminaryOrderMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerConfirmedDataRetransmissionMessageCode, body |-> ZeroForeignerConfirmedDataRetransmissionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerConfirmedDataRetransmissionMessageCode2, body |-> ZeroForeignerConfirmedDataRetransmissionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerConfirmedDataRetransmissionMessageCode3, body |-> ZeroForeignerConfirmedDataRetransmissionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerConfirmedDataRetransmissionMessageCode4, body |-> ZeroForeignerConfirmedDataRetransmissionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerConfirmedDataRetransmissionMessageCode5, body |-> ZeroForeignerConfirmedDataRetransmissionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerLimitReductionMessageCode, body |-> ZeroForeignerLimitReductionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerLimitReductionMessageCode2, body |-> ZeroForeignerLimitReductionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerLimitReductionMessageCode3, body |-> ZeroForeignerLimitReductionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerLimitReductionMessageCode4, body |-> ZeroForeignerLimitReductionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerLimitReductionMessageCode5, body |-> ZeroForeignerLimitReductionMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerTradingSettlementMessageCode, body |-> ZeroForeignerTradingSettlementMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerTradingSettlementMessageCode2, body |-> ZeroForeignerTradingSettlementMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> ForeignerTradingSettlementMessageCode3, body |-> ZeroForeignerTradingSettlementMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> BondIdbMessageCode, body |-> ZeroBondIdbMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> LeanHogMessageCode, body |-> ZeroLeanHogMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> CommoditySpotMarketMessageCode, body |-> ZeroCommoditySpotMarketMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> CommoditySpotBatchMessageCode, body |-> ZeroCommoditySpotBatchMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> CommoditySpotRealTimeMessageCode, body |-> ZeroCommoditySpotRealTimeMessage]],
      [ZeroPacket EXCEPT !.payload = [tag |-> PollingDataMessageCode, body |-> ZeroPollingDataMessage]] }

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

(* Every K Otc Issue Closing Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKOtcIssueClosingMessage ==
    \A message \in CheckedKOtcIssueClosingMessage :
        LET read == DecodeKOtcIssueClosingMessage(EncodeKOtcIssueClosingMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every K Otc Market Operation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKOtcMarketOperationMessage ==
    \A message \in CheckedKOtcMarketOperationMessage :
        LET read == DecodeKOtcMarketOperationMessage(EncodeKOtcMarketOperationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every K Otc Market Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKOtcMarketActionMessage ==
    \A message \in CheckedKOtcMarketActionMessage :
        LET read == DecodeKOtcMarketActionMessage(EncodeKOtcMarketActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every K Otc Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKOtcQuoteMessage ==
    \A message \in CheckedKOtcQuoteMessage :
        LET read == DecodeKOtcQuoteMessage(EncodeKOtcQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every K Otc Order Filled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKOtcOrderFilledMessage ==
    \A message \in CheckedKOtcOrderFilledMessage :
        LET read == DecodeKOtcOrderFilledMessage(EncodeKOtcOrderFilledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every K Otc Issue Batch Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKOtcIssueBatchMessage ==
    \A message \in CheckedKOtcIssueBatchMessage :
        LET read == DecodeKOtcIssueBatchMessage(EncodeKOtcIssueBatchMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every K Otc Public Disclosure Batch Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKOtcPublicDisclosureBatchMessage ==
    \A message \in CheckedKOtcPublicDisclosureBatchMessage :
        LET read == DecodeKOtcPublicDisclosureBatchMessage(EncodeKOtcPublicDisclosureBatchMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every K Otc Public Disclosure Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKOtcPublicDisclosureMessage ==
    \A message \in CheckedKOtcPublicDisclosureMessage :
        LET read == DecodeKOtcPublicDisclosureMessage(EncodeKOtcPublicDisclosureMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Bond Traded Info Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcBondTradedInfoMessage ==
    \A message \in CheckedOtcBondTradedInfoMessage :
        LET read == DecodeOtcBondTradedInfoMessage(EncodeOtcBondTradedInfoMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Bond Trades Per Institution Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcBondTradesPerInstitutionMessage ==
    \A message \in CheckedOtcBondTradesPerInstitutionMessage :
        LET read == DecodeOtcBondTradesPerInstitutionMessage(EncodeOtcBondTradesPerInstitutionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Bond Types Per Investor Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcBondTypesPerInvestorMessage ==
    \A message \in CheckedOtcBondTypesPerInvestorMessage :
        LET read == DecodeOtcBondTypesPerInvestorMessage(EncodeOtcBondTypesPerInvestorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every K Bond Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKBondMessage ==
    \A message \in CheckedKBondMessage :
        LET read == DecodeKBondMessage(EncodeKBondMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Bond Final Quotes Yield Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcBondFinalQuotesYieldMessage ==
    \A message \in CheckedOtcBondFinalQuotesYieldMessage :
        LET read == DecodeOtcBondFinalQuotesYieldMessage(EncodeOtcBondFinalQuotesYieldMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mkf Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMkfIndexMessage ==
    \A message \in CheckedMkfIndexMessage :
        LET read == DecodeMkfIndexMessage(EncodeMkfIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mkf Index Jpy Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMkfIndexJpyMessage ==
    \A message \in CheckedMkfIndexJpyMessage :
        LET read == DecodeMkfIndexJpyMessage(EncodeMkfIndexJpyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Wisefn Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripWisefnIndexMessage ==
    \A message \in CheckedWisefnIndexMessage :
        LET read == DecodeWisefnIndexMessage(EncodeWisefnIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Kis Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKisIndexMessage ==
    \A message \in CheckedKisIndexMessage :
        LET read == DecodeKisIndexMessage(EncodeKisIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Mkf Bond Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMkfBondIndexMessage ==
    \A message \in CheckedMkfBondIndexMessage :
        LET read == DecodeMkfBondIndexMessage(EncodeMkfBondIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Kis Bond Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKisBondIndexMessage ==
    \A message \in CheckedKisBondIndexMessage :
        LET read == DecodeKisBondIndexMessage(EncodeKisBondIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Kebi Bond Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKebiBondIndexMessage ==
    \A message \in CheckedKebiBondIndexMessage :
        LET read == DecodeKebiBondIndexMessage(EncodeKebiBondIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Kabi Bond Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripKabiBondIndexMessage ==
    \A message \in CheckedKabiBondIndexMessage :
        LET read == DecodeKabiBondIndexMessage(EncodeKabiBondIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Nicepni Bond Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripNicepniBondIndexMessage ==
    \A message \in CheckedNicepniBondIndexMessage :
        LET read == DecodeNicepniBondIndexMessage(EncodeNicepniBondIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Domestic Etf Inav Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDomesticEtfInavMessage ==
    \A message \in CheckedDomesticEtfInavMessage :
        LET read == DecodeDomesticEtfInavMessage(EncodeDomesticEtfInavMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Domestic Etf Estimated Inav Message decodes back to what was encoded, and leaves nothing over *)
RoundTripDomesticEtfEstimatedInavMessage ==
    \A message \in CheckedDomesticEtfEstimatedInavMessage :
        LET read == DecodeDomesticEtfEstimatedInavMessage(EncodeDomesticEtfEstimatedInavMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Global Etf Inav Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGlobalEtfInavMessage ==
    \A message \in CheckedGlobalEtfInavMessage :
        LET read == DecodeGlobalEtfInavMessage(EncodeGlobalEtfInavMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etf Tracking Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtfTrackingErrorMessage ==
    \A message \in CheckedEtfTrackingErrorMessage :
        LET read == DecodeEtfTrackingErrorMessage(EncodeEtfTrackingErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Global Etf Tracking Error Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGlobalEtfTrackingErrorMessage ==
    \A message \in CheckedGlobalEtfTrackingErrorMessage :
        LET read == DecodeGlobalEtfTrackingErrorMessage(EncodeGlobalEtfTrackingErrorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etp Pdf Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtpPdfMessage ==
    \A message \in CheckedEtpPdfMessage :
        LET read == DecodeEtpPdfMessage(EncodeEtpPdfMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etp Operator Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtpOperatorInformationMessage ==
    \A message \in CheckedEtpOperatorInformationMessage :
        LET read == DecodeEtpOperatorInformationMessage(EncodeEtpOperatorInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etp Transfer Agent Batch Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtpTransferAgentBatchMessage ==
    \A message \in CheckedEtpTransferAgentBatchMessage :
        LET read == DecodeEtpTransferAgentBatchMessage(EncodeEtpTransferAgentBatchMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etf Risk Appraisement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtfRiskAppraisementMessage ==
    \A message \in CheckedEtfRiskAppraisementMessage :
        LET read == DecodeEtfRiskAppraisementMessage(EncodeEtfRiskAppraisementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Synthetic Etf Constituents Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSyntheticEtfConstituentsMessage ==
    \A message \in CheckedSyntheticEtfConstituentsMessage :
        LET read == DecodeSyntheticEtfConstituentsMessage(EncodeSyntheticEtfConstituentsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Elw Investment Indicator Sensitivity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripElwInvestmentIndicatorSensitivityMessage ==
    \A message \in CheckedElwInvestmentIndicatorSensitivityMessage :
        LET read == DecodeElwInvestmentIndicatorSensitivityMessage(EncodeElwInvestmentIndicatorSensitivityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Implied Volatility Entry decodes back to what was encoded, and leaves nothing over *)
RoundTripImpliedVolatilityEntry ==
    \A message \in CheckedImpliedVolatilityEntry :
        LET read == DecodeImpliedVolatilityEntry(EncodeImpliedVolatilityEntry(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Elw Lp Quotes Implied Volatility Message decodes back to what was encoded, and leaves nothing over *)
RoundTripElwLpQuotesImpliedVolatilityMessage ==
    \A message \in CheckedElwLpQuotesImpliedVolatilityMessage :
        LET read == DecodeElwLpQuotesImpliedVolatilityMessage(EncodeElwLpQuotesImpliedVolatilityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etn Iiv Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtnIivMessage ==
    \A message \in CheckedEtnIivMessage :
        LET read == DecodeEtnIivMessage(EncodeEtnIivMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etn Disparate Ratio Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtnDisparateRatioMessage ==
    \A message \in CheckedEtnDisparateRatioMessage :
        LET read == DecodeEtnDisparateRatioMessage(EncodeEtnDisparateRatioMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etn Transfer Agent Batch Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtnTransferAgentBatchMessage ==
    \A message \in CheckedEtnTransferAgentBatchMessage :
        LET read == DecodeEtnTransferAgentBatchMessage(EncodeEtnTransferAgentBatchMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Etn Index Constituents Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEtnIndexConstituentsMessage ==
    \A message \in CheckedEtnIndexConstituentsMessage :
        LET read == DecodeEtnIndexConstituentsMessage(EncodeEtnIndexConstituentsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Loan Transaction Available Quantity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLoanTransactionAvailableQuantityMessage ==
    \A message \in CheckedLoanTransactionAvailableQuantityMessage :
        LET read == DecodeLoanTransactionAvailableQuantityMessage(EncodeLoanTransactionAvailableQuantityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreigner Investment Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignerInvestmentInformationMessage ==
    \A message \in CheckedForeignerInvestmentInformationMessage :
        LET read == DecodeForeignerInvestmentInformationMessage(EncodeForeignerInvestmentInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreigner Available Quantity Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignerAvailableQuantityMessage ==
    \A message \in CheckedForeignerAvailableQuantityMessage :
        LET read == DecodeForeignerAvailableQuantityMessage(EncodeForeignerAvailableQuantityMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreigner Preliminary Order Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignerPreliminaryOrderMessage ==
    \A message \in CheckedForeignerPreliminaryOrderMessage :
        LET read == DecodeForeignerPreliminaryOrderMessage(EncodeForeignerPreliminaryOrderMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreigner Confirmed Data Retransmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignerConfirmedDataRetransmissionMessage ==
    \A message \in CheckedForeignerConfirmedDataRetransmissionMessage :
        LET read == DecodeForeignerConfirmedDataRetransmissionMessage(EncodeForeignerConfirmedDataRetransmissionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreigner Limit Reduction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignerLimitReductionMessage ==
    \A message \in CheckedForeignerLimitReductionMessage :
        LET read == DecodeForeignerLimitReductionMessage(EncodeForeignerLimitReductionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreigner Trading Settlement Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignerTradingSettlementMessage ==
    \A message \in CheckedForeignerTradingSettlementMessage :
        LET read == DecodeForeignerTradingSettlementMessage(EncodeForeignerTradingSettlementMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Idb Negotiable Quotes Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIdbNegotiableQuotesMessage ==
    \A message \in CheckedBondIdbNegotiableQuotesMessage :
        LET read == DecodeBondIdbNegotiableQuotesMessage(EncodeBondIdbNegotiableQuotesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Idb Market Information Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIdbMarketInformationMessage ==
    \A message \in CheckedBondIdbMarketInformationMessage :
        LET read == DecodeBondIdbMarketInformationMessage(EncodeBondIdbMarketInformationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bid Quote Level decodes back to what was encoded, and leaves nothing over *)
RoundTripBidQuoteLevel ==
    \A message \in CheckedBidQuoteLevel :
        LET read == DecodeBidQuoteLevel(EncodeBidQuoteLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Ask Quote Level decodes back to what was encoded, and leaves nothing over *)
RoundTripAskQuoteLevel ==
    \A message \in CheckedAskQuoteLevel :
        LET read == DecodeAskQuoteLevel(EncodeAskQuoteLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Idb Quotes Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIdbQuotesMessage ==
    \A message \in CheckedBondIdbQuotesMessage :
        LET read == DecodeBondIdbQuotesMessage(EncodeBondIdbQuotesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Date Entry decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementDateEntry ==
    \A message \in CheckedSettlementDateEntry :
        LET read == DecodeSettlementDateEntry(EncodeSettlementDateEntry(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Idb Settlement Dates Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIdbSettlementDatesMessage ==
    \A message \in CheckedBondIdbSettlementDatesMessage :
        LET read == DecodeBondIdbSettlementDatesMessage(EncodeBondIdbSettlementDatesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Idb Order Filled Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIdbOrderFilledMessage ==
    \A message \in CheckedBondIdbOrderFilledMessage :
        LET read == DecodeBondIdbOrderFilledMessage(EncodeBondIdbOrderFilledMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Idb Open Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIdbOpenMessage ==
    \A message \in CheckedBondIdbOpenMessage :
        LET read == DecodeBondIdbOpenMessage(EncodeBondIdbOpenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Idb Close Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIdbCloseMessage ==
    \A message \in CheckedBondIdbCloseMessage :
        LET read == DecodeBondIdbCloseMessage(EncodeBondIdbCloseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bond Idb Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBondIdbMessage ==
    \A message \in CheckedBondIdbMessage :
        LET read == DecodeBondIdbMessage(EncodeBondIdbMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lean Hog Representative Price Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLeanHogRepresentativePriceIndexMessage ==
    \A message \in CheckedLeanHogRepresentativePriceIndexMessage :
        LET read == DecodeLeanHogRepresentativePriceIndexMessage(EncodeLeanHogRepresentativePriceIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lean Hog Real Time Price Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLeanHogRealTimePriceIndexMessage ==
    \A message \in CheckedLeanHogRealTimePriceIndexMessage :
        LET read == DecodeLeanHogRealTimePriceIndexMessage(EncodeLeanHogRealTimePriceIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lean Hog Closing Price Index Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLeanHogClosingPriceIndexMessage ==
    \A message \in CheckedLeanHogClosingPriceIndexMessage :
        LET read == DecodeLeanHogClosingPriceIndexMessage(EncodeLeanHogClosingPriceIndexMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lean Hog Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLeanHogMessage ==
    \A message \in CheckedLeanHogMessage :
        LET read == DecodeLeanHogMessage(EncodeLeanHogMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Spot Market Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommoditySpotMarketMessage ==
    \A message \in CheckedCommoditySpotMarketMessage :
        LET read == DecodeCommoditySpotMarketMessage(EncodeCommoditySpotMarketMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Hourly Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdHourlyStatusMessage ==
    \A message \in CheckedUsdHourlyStatusMessage :
        LET read == DecodeUsdHourlyStatusMessage(EncodeUsdHourlyStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Hourly Status 1530 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdHourlyStatus1530Message ==
    \A message \in CheckedUsdHourlyStatus1530Message :
        LET read == DecodeUsdHourlyStatus1530Message(EncodeUsdHourlyStatus1530Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Daily Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdDailyPriceMessage ==
    \A message \in CheckedUsdDailyPriceMessage :
        LET read == DecodeUsdDailyPriceMessage(EncodeUsdDailyPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Daily Price 1530 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdDailyPrice1530Message ==
    \A message \in CheckedUsdDailyPrice1530Message :
        LET read == DecodeUsdDailyPrice1530Message(EncodeUsdDailyPrice1530Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Daily Average Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdDailyAverageMessage ==
    \A message \in CheckedUsdDailyAverageMessage :
        LET read == DecodeUsdDailyAverageMessage(EncodeUsdDailyAverageMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Daily Average 1530 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdDailyAverage1530Message ==
    \A message \in CheckedUsdDailyAverage1530Message :
        LET read == DecodeUsdDailyAverage1530Message(EncodeUsdDailyAverage1530Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Rate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossRateMessage ==
    \A message \in CheckedCrossRateMessage :
        LET read == DecodeCrossRateMessage(EncodeCrossRateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Daily Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapDailyMessage ==
    \A message \in CheckedSwapDailyMessage :
        LET read == DecodeSwapDailyMessage(EncodeSwapDailyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Forward Rate decodes back to what was encoded, and leaves nothing over *)
RoundTripForwardRate ==
    \A message \in CheckedForwardRate :
        LET read == DecodeForwardRate(EncodeForwardRate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Forward Rate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForwardRateMessage ==
    \A message \in CheckedForwardRateMessage :
        LET read == DecodeForwardRateMessage(EncodeForwardRateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Forward Rate decodes back to what was encoded, and leaves nothing over *)
RoundTripForwardRate2 ==
    \A message \in CheckedForwardRate2 :
        LET read == DecodeForwardRate2(EncodeForwardRate2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Forward Rate Swap Point Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForwardRateSwapPointMessage ==
    \A message \in CheckedForwardRateSwapPointMessage :
        LET read == DecodeForwardRateSwapPointMessage(EncodeForwardRateSwapPointMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Monthly Average Rate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMonthlyAverageRateMessage ==
    \A message \in CheckedMonthlyAverageRateMessage :
        LET read == DecodeMonthlyAverageRateMessage(EncodeMonthlyAverageRateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreign Currency Daily Price Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignCurrencyDailyPriceMessage ==
    \A message \in CheckedForeignCurrencyDailyPriceMessage :
        LET read == DecodeForeignCurrencyDailyPriceMessage(EncodeForeignCurrencyDailyPriceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreign Currency Daily Average Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignCurrencyDailyAverageMessage ==
    \A message \in CheckedForeignCurrencyDailyAverageMessage :
        LET read == DecodeForeignCurrencyDailyAverageMessage(EncodeForeignCurrencyDailyAverageMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Spot Batch Final Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommoditySpotBatchFinalMessage ==
    \A message \in CheckedCommoditySpotBatchFinalMessage :
        LET read == DecodeCommoditySpotBatchFinalMessage(EncodeCommoditySpotBatchFinalMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Spot Batch Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommoditySpotBatchMessage ==
    \A message \in CheckedCommoditySpotBatchMessage :
        LET read == DecodeCommoditySpotBatchMessage(EncodeCommoditySpotBatchMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Hourly Status Real Time Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdHourlyStatusRealTimeMessage ==
    \A message \in CheckedUsdHourlyStatusRealTimeMessage :
        LET read == DecodeUsdHourlyStatusRealTimeMessage(EncodeUsdHourlyStatusRealTimeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Order Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdOrderStatusMessage ==
    \A message \in CheckedUsdOrderStatusMessage :
        LET read == DecodeUsdOrderStatusMessage(EncodeUsdOrderStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Trade Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdTradeStatusMessage ==
    \A message \in CheckedUsdTradeStatusMessage :
        LET read == DecodeUsdTradeStatusMessage(EncodeUsdTradeStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Order Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapOrderStatusMessage ==
    \A message \in CheckedSwapOrderStatusMessage :
        LET read == DecodeSwapOrderStatusMessage(EncodeSwapOrderStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Order Status 0200 Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapOrderStatus0200Message ==
    \A message \in CheckedSwapOrderStatus0200Message :
        LET read == DecodeSwapOrderStatus0200Message(EncodeSwapOrderStatus0200Message(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Trade Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapTradeStatusMessage ==
    \A message \in CheckedSwapTradeStatusMessage :
        LET read == DecodeSwapTradeStatusMessage(EncodeSwapTradeStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Hourly Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdHourlyQuoteMessage ==
    \A message \in CheckedUsdHourlyQuoteMessage :
        LET read == DecodeUsdHourlyQuoteMessage(EncodeUsdHourlyQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Foreign Currency Order Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripForeignCurrencyOrderStatusMessage ==
    \A message \in CheckedForeignCurrencyOrderStatusMessage :
        LET read == DecodeForeignCurrencyOrderStatusMessage(EncodeForeignCurrencyOrderStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Customer Rate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdCustomerRateMessage ==
    \A message \in CheckedUsdCustomerRateMessage :
        LET read == DecodeUsdCustomerRateMessage(EncodeUsdCustomerRateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Interbank Clearing Rate Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdInterbankClearingRateMessage ==
    \A message \in CheckedUsdInterbankClearingRateMessage :
        LET read == DecodeUsdInterbankClearingRateMessage(EncodeUsdInterbankClearingRateMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cnh Trade Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCnhTradeStatusMessage ==
    \A message \in CheckedCnhTradeStatusMessage :
        LET read == DecodeCnhTradeStatusMessage(EncodeCnhTradeStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Usd Time Weighted Average Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUsdTimeWeightedAverageMessage ==
    \A message \in CheckedUsdTimeWeightedAverageMessage :
        LET read == DecodeUsdTimeWeightedAverageMessage(EncodeUsdTimeWeightedAverageMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Spot Real Time Final Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommoditySpotRealTimeFinalMessage ==
    \A message \in CheckedCommoditySpotRealTimeFinalMessage :
        LET read == DecodeCommoditySpotRealTimeFinalMessage(EncodeCommoditySpotRealTimeFinalMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Commodity Spot Real Time Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCommoditySpotRealTimeMessage ==
    \A message \in CheckedCommoditySpotRealTimeMessage :
        LET read == DecodeCommoditySpotRealTimeMessage(EncodeCommoditySpotRealTimeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Polling Data Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPollingDataMessage ==
    \A message \in CheckedPollingDataMessage :
        LET read == DecodePollingDataMessage(EncodePollingDataMessage(message))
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

(* A Bond Idb Payload is selected by the Status Category it is written under *)
SelectsBondIdbPayload ==
    \A message \in CheckedBondIdbPayload :
        LET sent == EncodeBondIdbPayload(message)
            read == DecodeBondIdbPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Lean Hog Payload is selected by the Lean Hog Data Type it is written under *)
SelectsLeanHogPayload ==
    \A message \in CheckedLeanHogPayload :
        LET sent == EncodeLeanHogPayload(message)
            read == DecodeLeanHogPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Commodity Spot Batch Payload is selected by the Batch Job Code it is written under *)
SelectsCommoditySpotBatchPayload ==
    \A message \in CheckedCommoditySpotBatchPayload :
        LET sent == EncodeCommoditySpotBatchPayload(message)
            read == DecodeCommoditySpotBatchPayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Commodity Spot Real Time Payload is selected by the Real Time Job Code it is written under *)
SelectsCommoditySpotRealTimePayload ==
    \A message \in CheckedCommoditySpotRealTimePayload :
        LET sent == EncodeCommoditySpotRealTimePayload(message)
            read == DecodeCommoditySpotRealTimePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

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

(* K Otc Issue Closing Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKOtcIssueClosingMessage ==
    << [ value |-> [ isin              |-> Placed(1, 12),
                     dataSeqNumber     |-> Placed(13, 8),
                     closingPrice      |-> Placed(21, 9),
                     quotationCategory |-> Placed(30, 1),
                     filler4           |-> Placed(31, 4),
                     endKeyword        |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* K Otc Issue Closing Message writes every byte where the model places it, and reads it from there *)
LayoutKOtcIssueClosingMessage ==
    \A at \in DOMAIN LaidKOtcIssueClosingMessage :
        LET laid == LaidKOtcIssueClosingMessage[at]
            read == DecodeKOtcIssueClosingMessage(laid.sent)
        IN  /\ EncodeKOtcIssueClosingMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* K Otc Market Operation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKOtcMarketOperationMessage ==
    << [ value |-> [ isin          |-> Placed(1, 12),
                     dataSeqNumber |-> Placed(13, 8),
                     type          |-> Placed(21, 1),
                     reason        |-> Placed(22, 2),
                     filler1       |-> Placed(24, 1),
                     endKeyword    |-> Placed(25, 1) ],
         sent  |-> Placed(1, 25) ] >>

(* K Otc Market Operation Message writes every byte where the model places it, and reads it from there *)
LayoutKOtcMarketOperationMessage ==
    \A at \in DOMAIN LaidKOtcMarketOperationMessage :
        LET laid == LaidKOtcMarketOperationMessage[at]
            read == DecodeKOtcMarketOperationMessage(laid.sent)
        IN  /\ EncodeKOtcMarketOperationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* K Otc Market Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKOtcMarketActionMessage ==
    << [ value |-> [ isinNullable                |-> Placed(1, 12),
                     dataType                    |-> Placed(13, 2),
                     changeDate                  |-> Placed(15, 8),
                     changeTime                  |-> Placed(23, 8),
                     basisPriceBeforeAction      |-> Placed(31, 9),
                     upperLimitPriceBeforeAction |-> Placed(40, 9),
                     lowerLimitPriceBeforeAction |-> Placed(49, 9),
                     basisPriceAfterAction       |-> Placed(58, 9),
                     upperLimitPriceAfterAction  |-> Placed(67, 9),
                     lowerLimitPriceAfterAction  |-> Placed(76, 9),
                     filler10                    |-> Placed(85, 10),
                     endKeyword                  |-> Placed(95, 1) ],
         sent  |-> Placed(1, 95) ] >>

(* K Otc Market Action Message writes every byte where the model places it, and reads it from there *)
LayoutKOtcMarketActionMessage ==
    \A at \in DOMAIN LaidKOtcMarketActionMessage :
        LET laid == LaidKOtcMarketActionMessage[at]
            read == DecodeKOtcMarketActionMessage(laid.sent)
        IN  /\ EncodeKOtcMarketActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* K Otc Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKOtcQuoteMessage ==
    << [ value |-> [ isin                                         |-> Placed(1, 12),
                     dataSeqNumber                                |-> Placed(13, 8),
                     processType                                  |-> Placed(21, 1),
                     quoteNumber                                  |-> Placed(22, 6),
                     originalQuoteNumber                          |-> Placed(28, 6),
                     originalQuotePrice                           |-> Placed(34, 9),
                     bidaskType                                   |-> Placed(43, 1),
                     price                                        |-> Placed(44, 9),
                     quantity                                     |-> Placed(53, 10),
                     subscriptionTime                             |-> Placed(63, 6),
                     totalRemainingQuantityOfAsk                  |-> Placed(69, 10),
                     totalRemainingQuantityOfBid                  |-> Placed(79, 10),
                     askBestOrder                                 |-> Placed(89, 9),
                     remainingQuantityOfAskBestOrder              |-> Placed(98, 10),
                     bidBestOrder                                 |-> Placed(108, 9),
                     remainingQuantityOfBidBestOrder              |-> Placed(117, 10),
                     priceCompareRemainingQuantityOfOrder         |-> Placed(127, 10),
                     originalPriceCompareRemainingQuantityOfOrder |-> Placed(137, 10),
                     securitiesCompanyNumber                      |-> Placed(147, 3),
                     branchName                                   |-> Placed(150, 12),
                     filler33                                     |-> Placed(162, 33),
                     endKeyword                                   |-> Placed(195, 1) ],
         sent  |-> Placed(1, 195) ] >>

(* K Otc Quote Message writes every byte where the model places it, and reads it from there *)
LayoutKOtcQuoteMessage ==
    \A at \in DOMAIN LaidKOtcQuoteMessage :
        LET laid == LaidKOtcQuoteMessage[at]
            read == DecodeKOtcQuoteMessage(laid.sent)
        IN  /\ EncodeKOtcQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* K Otc Order Filled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKOtcOrderFilledMessage ==
    << [ value |-> [ isin                                      |-> Placed(1, 12),
                     dataSeqNumber                             |-> Placed(13, 8),
                     tradingNumber                             |-> Placed(21, 6),
                     tradingPrice                              |-> Placed(27, 9),
                     tradingVolumeShort                        |-> Placed(36, 10),
                     tradingTime                               |-> Placed(46, 6),
                     askQuoteNumber                            |-> Placed(52, 6),
                     bidQuoteNumber                            |-> Placed(58, 6),
                     highPrice                                 |-> Placed(64, 9),
                     lowPrice                                  |-> Placed(73, 9),
                     weightedAverageStockPrice                 |-> Placed(82, 9),
                     totalTradingAccumulatedVolume             |-> Placed(91, 12),
                     totalTradingAccumulatedValue              |-> Placed(103, 14),
                     totalRemainingQuantityOfAsk               |-> Placed(117, 10),
                     totalRemainingQuantityOfBid               |-> Placed(127, 10),
                     bestAskOrder                              |-> Placed(137, 9),
                     remainingQuantityOfBestAskOrder           |-> Placed(146, 10),
                     bestBidOrder                              |-> Placed(156, 9),
                     remainingQuantityOfBestBidOrder           |-> Placed(165, 10),
                     comparedToPreviousDayType                 |-> Placed(175, 1),
                     comparedToPreviousDay                     |-> Placed(176, 9),
                     tradingPriceCompareRemainingQuantityOfAsk |-> Placed(185, 10),
                     tradingPriceCompareRemainingQuantityOfBid |-> Placed(195, 10),
                     filler40                                  |-> Placed(205, 40),
                     endKeyword                                |-> Placed(245, 1) ],
         sent  |-> Placed(1, 245) ] >>

(* K Otc Order Filled Message writes every byte where the model places it, and reads it from there *)
LayoutKOtcOrderFilledMessage ==
    \A at \in DOMAIN LaidKOtcOrderFilledMessage :
        LET laid == LaidKOtcOrderFilledMessage[at]
            read == DecodeKOtcOrderFilledMessage(laid.sent)
        IN  /\ EncodeKOtcOrderFilledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* K Otc Issue Batch Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKOtcIssueBatchMessage ==
    LET first ==
            [ issueCode                                                               |-> Placed(1, 12),
              seqNumber                                                               |-> Placed(13, 8),
              shortenCode                                                             |-> Placed(21, 9),
              processDate                                                             |-> Placed(30, 8),
              koreanIssueName                                                         |-> Placed(38, 80),
              shortenEnglishName                                                      |-> Placed(118, 40),
              englishIssuename                                                        |-> Placed(158, 80),
              issueNameshortenKoreanName                                              |-> Placed(238, 40),
              issueSeqNumber                                                          |-> Placed(278, 5),
              issueType                                                               |-> Placed(283, 1),
              smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct |-> Placed(284, 1),
              standardIndustryBusinessCode                                            |-> Placed(285, 7),
              tradingBasisPrice                                                       |-> Placed(292, 9),
              previousClosingPrice                                                    |-> Placed(301, 9),
              previousWeightedAverageStockprice                                       |-> Placed(310, 9),
              issuedSecuritiesNumber                                                  |-> Placed(319, 15),
              parValue                                                                |-> Placed(334, 9),
              accountingClosingMonth                                                  |-> Placed(343, 2),
              accountingClosingType                                                   |-> Placed(345, 1),
              per                                                                     |-> Placed(346, 6),
              eps                                                                     |-> Placed(352, 9),
              tradingHaltYn                                                           |-> Placed(361, 1),
              tradingHaltReason                                                       |-> Placed(362, 2),
              offType                                                                 |-> Placed(364, 1),
              registeredApplicant                                                     |-> Placed(365, 40),
              tradingStartDate                                                        |-> Placed(405, 8),
              liftCategory                                                            |-> Placed(413, 1),
              midYearHighestPrice                                                     |-> Placed(414, 9),
              midYearLowestPrice                                                      |-> Placed(423, 9),
              midYearHighestDate                                                      |-> Placed(432, 4),
              midYearLowestDate                                                       |-> Placed(436, 4),
              yearAccumulationTradingQuantity                                         |-> Placed(440, 17),
              yearAccumulationTradingAmount                                           |-> Placed(457, 18),
              publicOfferingType                                                      |-> Placed(475, 1),
              publicOfferingPrice                                                     |-> Placed(476, 9),
              sectionType                                                             |-> Placed(485, 1),
              exchangeDelistingHistory                                                |-> Placed(486, 1),
              previousTradingAmount                                                   |-> Placed(487, 14),
              upperLimitPrice                                                         |-> Placed(501, 9),
              lowerLimitPrice                                                         |-> Placed(510, 9),
              unfaithfulDisclosure                                                    |-> Placed(519, 1),
              unfaithfulDisclosureDesignatedDate1                                     |-> Placed(520, 8),
              unfaithfulDisclosureExpiryDate1                                         |-> Placed(528, 8),
              unfaithfulDisclosureDesignatedDate2                                     |-> Placed(536, 8),
              unfaithfulDisclosureExpiryDate2                                         |-> Placed(544, 8),
              unfaithfulDisclosureDesignatedDate3                                     |-> Placed(552, 8),
              unfaithfulDisclosureExpiryDate3                                         |-> Placed(560, 8),
              unfaithfulDisclosureDesignatedDate4                                     |-> Placed(568, 8),
              unfaithfulDisclosureExpiryDate4                                         |-> Placed(576, 8),
              unfaithfulDisclosureDesignatedDate5                                     |-> Placed(584, 8),
              unfaithfulDisclosureExpiryDate5                                         |-> Placed(592, 8),
              investmentWarningYn                                                     |-> Placed(600, 1),
              investmentWarningReasonCode1                                            |-> Placed(601, 2),
              investmentWarningDesignationDate1                                       |-> Placed(603, 8),
              investmentWarningReasonCode2                                            |-> Placed(611, 2),
              investmentWarningDesignationDate2                                       |-> Placed(613, 8),
              investmentWarningReasonCode3                                            |-> Placed(621, 2),
              investmentWarningDesignationDate3                                       |-> Placed(623, 8),
              investmentWarningReasonCode4                                            |-> Placed(631, 2),
              investmentWarningDesignationDate4                                       |-> Placed(633, 8),
              investmentWarningReasonCode5                                            |-> Placed(641, 2),
              investmentWarningDesignationDate5                                       |-> Placed(643, 8),
              investmentWarningReasonCode6                                            |-> Placed(651, 2),
              investmentWarningDesignationDate6                                       |-> Placed(653, 8),
              investmentWarningReasonCode7                                            |-> Placed(661, 2),
              investmentWarningDesignationDate7                                       |-> Placed(663, 8),
              investmentWarningReasonCode8                                            |-> Placed(671, 2),
              investmentWarningDesignationDate8                                       |-> Placed(673, 8),
              investmentWarningReasonCode9                                            |-> Placed(681, 2),
              investmentWarningDesignationDate9                                       |-> Placed(683, 8),
              investmentWarningReasonCode10                                           |-> Placed(691, 2),
              investmentWarningDesignationDate10                                      |-> Placed(693, 8),
              investmentWarningReasonCode11                                           |-> Placed(701, 2),
              investmentWarningDesignationDate11                                      |-> Placed(703, 8),
              investmentWarningReasonCode12                                           |-> Placed(711, 2),
              investmentWarningDesignationDate12                                      |-> Placed(713, 8),
              investmentWarningReasonCode13                                           |-> Placed(721, 2),
              investmentWarningDesignationDate13                                      |-> Placed(723, 8),
              investmentWarningReasonCode14                                           |-> Placed(731, 2),
              investmentWarningDesignationDate14                                      |-> Placed(733, 8),
              investmentWarningReasonCode15                                           |-> Placed(741, 2),
              investmentWarningDesignationDate15                                      |-> Placed(743, 8),
              filler1                                                                 |-> Placed(751, 1),
              marketCapitalizationScale                                               |-> Placed(752, 1),
              indexBusinessLarge                                                      |-> Placed(753, 2),
              indexBusinessMedium                                                     |-> Placed(755, 2),
              indexBusinessSmall                                                      |-> Placed(757, 3),
              ventureCategory                                                         |-> Placed(760, 1),
              quotationCategory                                                       |-> Placed(761, 1),
              clearOffAllowance                                                       |-> Placed(762, 1),
              marketAlertTypeCode                                                     |-> Placed(763, 2),
              filler130                                                               |-> Placed(765, 130),
              endKeyword                                                              |-> Placed(895, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 895) ],
       [ value |-> [first EXCEPT !.issueCode = Paged(1, 12), !.seqNumber = Paged(13, 8), !.shortenCode = Paged(21, 9), !.processDate = Paged(30, 8), !.koreanIssueName = Paged(38, 80), !.shortenEnglishName = Paged(118, 40), !.englishIssuename = Paged(158, 80), !.issueNameshortenKoreanName = Paged(238, 40), !.issueSeqNumber = Paged(278, 5), !.issueType = Paged(283, 1), !.smallOrMediumMiddleStandingEnterpriseCategoryArticle94OfTheIncomeTaxAct = Paged(284, 1), !.standardIndustryBusinessCode = Paged(285, 7), !.tradingBasisPrice = Paged(292, 9), !.previousClosingPrice = Paged(301, 9), !.previousWeightedAverageStockprice = Paged(310, 9), !.issuedSecuritiesNumber = Paged(319, 15), !.parValue = Paged(334, 9), !.accountingClosingMonth = Paged(343, 2), !.accountingClosingType = Paged(345, 1), !.per = Paged(346, 6), !.eps = Paged(352, 9), !.tradingHaltYn = Paged(361, 1), !.tradingHaltReason = Paged(362, 2), !.offType = Paged(364, 1), !.registeredApplicant = Paged(365, 40), !.tradingStartDate = Paged(405, 8), !.liftCategory = Paged(413, 1), !.midYearHighestPrice = Paged(414, 9), !.midYearLowestPrice = Paged(423, 9), !.midYearHighestDate = Paged(432, 4), !.midYearLowestDate = Paged(436, 4), !.yearAccumulationTradingQuantity = Paged(440, 17), !.yearAccumulationTradingAmount = Paged(457, 18), !.publicOfferingType = Paged(475, 1), !.publicOfferingPrice = Paged(476, 9), !.sectionType = Paged(485, 1), !.exchangeDelistingHistory = Paged(486, 1), !.previousTradingAmount = Paged(487, 14), !.upperLimitPrice = Paged(501, 9), !.lowerLimitPrice = Paged(510, 9), !.unfaithfulDisclosure = Paged(519, 1), !.unfaithfulDisclosureDesignatedDate1 = Paged(520, 8), !.unfaithfulDisclosureExpiryDate1 = Paged(528, 8), !.unfaithfulDisclosureDesignatedDate2 = Paged(536, 8), !.unfaithfulDisclosureExpiryDate2 = Paged(544, 8), !.unfaithfulDisclosureDesignatedDate3 = Paged(552, 8), !.unfaithfulDisclosureExpiryDate3 = Paged(560, 8), !.unfaithfulDisclosureDesignatedDate4 = Paged(568, 8), !.unfaithfulDisclosureExpiryDate4 = Paged(576, 8), !.unfaithfulDisclosureDesignatedDate5 = Paged(584, 8), !.unfaithfulDisclosureExpiryDate5 = Paged(592, 8), !.investmentWarningYn = Paged(600, 1), !.investmentWarningReasonCode1 = Paged(601, 2), !.investmentWarningDesignationDate1 = Paged(603, 8), !.investmentWarningReasonCode2 = Paged(611, 2), !.investmentWarningDesignationDate2 = Paged(613, 8), !.investmentWarningReasonCode3 = Paged(621, 2), !.investmentWarningDesignationDate3 = Paged(623, 8), !.investmentWarningReasonCode4 = Paged(631, 2), !.investmentWarningDesignationDate4 = Paged(633, 8), !.investmentWarningReasonCode5 = Paged(641, 2), !.investmentWarningDesignationDate5 = Paged(643, 8), !.investmentWarningReasonCode6 = Paged(651, 2), !.investmentWarningDesignationDate6 = Paged(653, 8), !.investmentWarningReasonCode7 = Paged(661, 2), !.investmentWarningDesignationDate7 = Paged(663, 8), !.investmentWarningReasonCode8 = Paged(671, 2), !.investmentWarningDesignationDate8 = Paged(673, 8), !.investmentWarningReasonCode9 = Paged(681, 2), !.investmentWarningDesignationDate9 = Paged(683, 8), !.investmentWarningReasonCode10 = Paged(691, 2), !.investmentWarningDesignationDate10 = Paged(693, 8), !.investmentWarningReasonCode11 = Paged(701, 2), !.investmentWarningDesignationDate11 = Paged(703, 8), !.investmentWarningReasonCode12 = Paged(711, 2), !.investmentWarningDesignationDate12 = Paged(713, 8), !.investmentWarningReasonCode13 = Paged(721, 2), !.investmentWarningDesignationDate13 = Paged(723, 8), !.investmentWarningReasonCode14 = Paged(731, 2), !.investmentWarningDesignationDate14 = Paged(733, 8), !.investmentWarningReasonCode15 = Paged(741, 2), !.investmentWarningDesignationDate15 = Paged(743, 8), !.filler1 = Paged(751, 1), !.marketCapitalizationScale = Paged(752, 1), !.indexBusinessLarge = Paged(753, 2), !.indexBusinessMedium = Paged(755, 2), !.indexBusinessSmall = Paged(757, 3), !.ventureCategory = Paged(760, 1), !.quotationCategory = Paged(761, 1), !.clearOffAllowance = Paged(762, 1), !.marketAlertTypeCode = Paged(763, 2), !.filler130 = Paged(765, 130), !.endKeyword = Paged(895, 1)],
         sent  |-> Paged(1, 895) ] >>

(* K Otc Issue Batch Message writes every byte where the model places it, and reads it from there *)
LayoutKOtcIssueBatchMessage ==
    \A at \in DOMAIN LaidKOtcIssueBatchMessage :
        LET laid == LaidKOtcIssueBatchMessage[at]
            read == DecodeKOtcIssueBatchMessage(laid.sent)
        IN  /\ EncodeKOtcIssueBatchMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* K Otc Public Disclosure Batch Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKOtcPublicDisclosureBatchMessage ==
    LET first ==
            [ isin                               |-> Placed(1, 12),
              publicInformationIsin              |-> Placed(13, 6),
              publicInformationTotalPageSeqIndex |-> Placed(19, 5),
              publicInformationPerPageIsin       |-> Placed(24, 5),
              publicInformationDate              |-> Placed(29, 8),
              transmissionDate                   |-> Placed(37, 8),
              announcementMarketCategory         |-> Placed(45, 1),
              typeName                           |-> Placed(46, 40),
              process                            |-> Placed(86, 1),
              disclosureReason                   |-> Placed(87, 5),
              koreanEnglishCategory              |-> Placed(92, 1),
              announcementTitle                  |-> Placed(93, 264),
              announcementDetail                 |-> Placed(357, 1000),
              listingStatus                      |-> Placed(1357, 1),
              announcementContentsListedStatus   |-> Placed(1358, 1),
              securityCodeNumber                 |-> Placed(1359, 2),
              endKeyword                         |-> Placed(1361, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1361) ],
       [ value |-> [first EXCEPT !.isin = Paged(1, 12), !.publicInformationIsin = Paged(13, 6), !.publicInformationTotalPageSeqIndex = Paged(19, 5), !.publicInformationPerPageIsin = Paged(24, 5), !.publicInformationDate = Paged(29, 8), !.transmissionDate = Paged(37, 8), !.announcementMarketCategory = Paged(45, 1), !.typeName = Paged(46, 40), !.process = Paged(86, 1), !.disclosureReason = Paged(87, 5), !.koreanEnglishCategory = Paged(92, 1), !.announcementTitle = Paged(93, 264), !.announcementDetail = Paged(357, 1000), !.listingStatus = Paged(1357, 1), !.announcementContentsListedStatus = Paged(1358, 1), !.securityCodeNumber = Paged(1359, 2), !.endKeyword = Paged(1361, 1)],
         sent  |-> Paged(1, 1361) ] >>

(* K Otc Public Disclosure Batch Message writes every byte where the model places it, and reads it from there *)
LayoutKOtcPublicDisclosureBatchMessage ==
    \A at \in DOMAIN LaidKOtcPublicDisclosureBatchMessage :
        LET laid == LaidKOtcPublicDisclosureBatchMessage[at]
            read == DecodeKOtcPublicDisclosureBatchMessage(laid.sent)
        IN  /\ EncodeKOtcPublicDisclosureBatchMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* K Otc Public Disclosure Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKOtcPublicDisclosureMessage ==
    LET first ==
            [ isin                               |-> Placed(1, 12),
              publicInformationIsin              |-> Placed(13, 6),
              publicInformationTotalPageSeqIndex |-> Placed(19, 5),
              publicInformationPerPageIsin       |-> Placed(24, 5),
              publicInformationDate              |-> Placed(29, 8),
              transmissionDate                   |-> Placed(37, 8),
              announcementMarketCategory         |-> Placed(45, 1),
              typeName                           |-> Placed(46, 40),
              process                            |-> Placed(86, 1),
              disclosureReason                   |-> Placed(87, 5),
              koreanEnglishCategory              |-> Placed(92, 1),
              announcementTitle                  |-> Placed(93, 264),
              announcementDetail                 |-> Placed(357, 1000),
              listingStatus                      |-> Placed(1357, 1),
              announcementContentsListedStatus   |-> Placed(1358, 1),
              securityCodeNumber                 |-> Placed(1359, 2),
              endKeyword                         |-> Placed(1361, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1361) ],
       [ value |-> [first EXCEPT !.isin = Paged(1, 12), !.publicInformationIsin = Paged(13, 6), !.publicInformationTotalPageSeqIndex = Paged(19, 5), !.publicInformationPerPageIsin = Paged(24, 5), !.publicInformationDate = Paged(29, 8), !.transmissionDate = Paged(37, 8), !.announcementMarketCategory = Paged(45, 1), !.typeName = Paged(46, 40), !.process = Paged(86, 1), !.disclosureReason = Paged(87, 5), !.koreanEnglishCategory = Paged(92, 1), !.announcementTitle = Paged(93, 264), !.announcementDetail = Paged(357, 1000), !.listingStatus = Paged(1357, 1), !.announcementContentsListedStatus = Paged(1358, 1), !.securityCodeNumber = Paged(1359, 2), !.endKeyword = Paged(1361, 1)],
         sent  |-> Paged(1, 1361) ] >>

(* K Otc Public Disclosure Message writes every byte where the model places it, and reads it from there *)
LayoutKOtcPublicDisclosureMessage ==
    \A at \in DOMAIN LaidKOtcPublicDisclosureMessage :
        LET laid == LaidKOtcPublicDisclosureMessage[at]
            read == DecodeKOtcPublicDisclosureMessage(laid.sent)
        IN  /\ EncodeKOtcPublicDisclosureMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Bond Traded Info Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcBondTradedInfoMessage ==
    << [ value |-> [ isin                       |-> Placed(1, 12),
                     subcategory                |-> Placed(13, 2),
                     tradingDate                |-> Placed(15, 8),
                     registeredTime             |-> Placed(23, 6),
                     processCategory            |-> Placed(29, 1),
                     registeredNumber           |-> Placed(30, 8),
                     originallyRegisteredNumber |-> Placed(38, 8),
                     tradingTypeCategory        |-> Placed(46, 1),
                     volume                     |-> Placed(47, 16),
                     pretaxUnitPrice            |-> Placed(63, 8),
                     pretaxYield                |-> Placed(71, 8),
                     settlementDateOtc          |-> Placed(79, 8),
                     marketBaseRate             |-> Placed(87, 8),
                     fxCategory                 |-> Placed(95, 1),
                     basedFx                    |-> Placed(96, 8),
                     tradingCategory            |-> Placed(104, 1),
                     endKeyword                 |-> Placed(105, 1) ],
         sent  |-> Placed(1, 105) ] >>

(* Otc Bond Traded Info Message writes every byte where the model places it, and reads it from there *)
LayoutOtcBondTradedInfoMessage ==
    \A at \in DOMAIN LaidOtcBondTradedInfoMessage :
        LET laid == LaidOtcBondTradedInfoMessage[at]
            read == DecodeOtcBondTradedInfoMessage(laid.sent)
        IN  /\ EncodeOtcBondTradedInfoMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Bond Trades Per Institution Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcBondTradesPerInstitutionMessage ==
    << [ value |-> [ dataProcessCategory         |-> Placed(1, 1),
                     date                        |-> Placed(2, 8),
                     institutionCode             |-> Placed(10, 4),
                     bondTypeCode                |-> Placed(14, 4),
                     askYieldInstitution         |-> Placed(18, 8),
                     askTradingVolumeInstitution |-> Placed(26, 15),
                     askTradingValueInstitution  |-> Placed(41, 15),
                     bidYieldInstitution         |-> Placed(56, 8),
                     bidTradingVolumeInstitution |-> Placed(64, 15),
                     bidTradingValueInstitution  |-> Placed(79, 15),
                     filler11                    |-> Placed(94, 11),
                     endKeyword                  |-> Placed(105, 1) ],
         sent  |-> Placed(1, 105) ] >>

(* Otc Bond Trades Per Institution Message writes every byte where the model places it, and reads it from there *)
LayoutOtcBondTradesPerInstitutionMessage ==
    \A at \in DOMAIN LaidOtcBondTradesPerInstitutionMessage :
        LET laid == LaidOtcBondTradesPerInstitutionMessage[at]
            read == DecodeOtcBondTradesPerInstitutionMessage(laid.sent)
        IN  /\ EncodeOtcBondTradesPerInstitutionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Bond Types Per Investor Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcBondTypesPerInvestorMessage ==
    << [ value |-> [ isin                     |-> Placed(1, 12),
                     sequenceNumber           |-> Placed(13, 8),
                     tradingDate              |-> Placed(21, 8),
                     investorCategory         |-> Placed(29, 4),
                     askYieldInvestor         |-> Placed(33, 10),
                     bidYieldInvestor         |-> Placed(43, 10),
                     askTradingVolumeInvestor |-> Placed(53, 20),
                     bidTradingVolumeInvestor |-> Placed(73, 20),
                     askTradingValueInvestor  |-> Placed(93, 20),
                     bidTradingValueInvestor  |-> Placed(113, 20),
                     filler2                  |-> Placed(133, 2),
                     endKeyword               |-> Placed(135, 1) ],
         sent  |-> Placed(1, 135) ] >>

(* Otc Bond Types Per Investor Message writes every byte where the model places it, and reads it from there *)
LayoutOtcBondTypesPerInvestorMessage ==
    \A at \in DOMAIN LaidOtcBondTypesPerInvestorMessage :
        LET laid == LaidOtcBondTypesPerInvestorMessage[at]
            read == DecodeOtcBondTypesPerInvestorMessage(laid.sent)
        IN  /\ EncodeOtcBondTypesPerInvestorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* K Bond Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKBondMessage ==
    << [ value |-> [ isin                      |-> Placed(1, 12),
                     dataSmallCategory         |-> Placed(13, 2),
                     dataSourceType            |-> Placed(15, 1),
                     sequenceNumber            |-> Placed(16, 8),
                     originalSequenceNumber    |-> Placed(24, 8),
                     replacementType           |-> Placed(32, 1),
                     previousIsinOfReplacement |-> Placed(33, 8),
                     inputDate                 |-> Placed(41, 8),
                     quotesOfferTime           |-> Placed(49, 6),
                     bondTypeName              |-> Placed(55, 40),
                     changeCategory            |-> Placed(95, 1),
                     marketDataType            |-> Placed(96, 1),
                     profitRateQuotesTrading   |-> Placed(97, 8),
                     priceQuotesTrading        |-> Placed(105, 8),
                     contractCategory          |-> Placed(113, 1),
                     quotesAmount              |-> Placed(114, 16),
                     contractDate              |-> Placed(130, 2),
                     settlementDateKBond       |-> Placed(132, 2),
                     filler11                  |-> Placed(134, 11),
                     endKeyword                |-> Placed(145, 1) ],
         sent  |-> Placed(1, 145) ] >>

(* K Bond Message writes every byte where the model places it, and reads it from there *)
LayoutKBondMessage ==
    \A at \in DOMAIN LaidKBondMessage :
        LET laid == LaidKBondMessage[at]
            read == DecodeKBondMessage(laid.sent)
        IN  /\ EncodeKBondMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Bond Final Quotes Yield Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcBondFinalQuotesYieldMessage ==
    LET first ==
            [ filler12               |-> Placed(1, 12),
              subcategory            |-> Placed(13, 2),
              disclosureDate         |-> Placed(15, 8),
              disclosedTime          |-> Placed(23, 6),
              processCategory        |-> Placed(29, 1),
              entryNumber            |-> Placed(30, 4),
              disclosureTypeCategory |-> Placed(34, 2),
              disclosureIssueCode    |-> Placed(36, 4),
              yield                  |-> Placed(40, 9),
              filler446              |-> Placed(49, 446),
              endKeyword             |-> Placed(495, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 495) ],
       [ value |-> [first EXCEPT !.filler12 = Paged(1, 12), !.subcategory = Paged(13, 2), !.disclosureDate = Paged(15, 8), !.disclosedTime = Paged(23, 6), !.processCategory = Paged(29, 1), !.entryNumber = Paged(30, 4), !.disclosureTypeCategory = Paged(34, 2), !.disclosureIssueCode = Paged(36, 4), !.yield = Paged(40, 9), !.filler446 = Paged(49, 446), !.endKeyword = Paged(495, 1)],
         sent  |-> Paged(1, 495) ] >>

(* Otc Bond Final Quotes Yield Message writes every byte where the model places it, and reads it from there *)
LayoutOtcBondFinalQuotesYieldMessage ==
    \A at \in DOMAIN LaidOtcBondFinalQuotesYieldMessage :
        LET laid == LaidOtcBondFinalQuotesYieldMessage[at]
            read == DecodeOtcBondFinalQuotesYieldMessage(laid.sent)
        IN  /\ EncodeOtcBondFinalQuotesYieldMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mkf Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMkfIndexMessage ==
    << [ value |-> [ indexId           |-> Placed(1, 6),
                     isin              |-> Placed(7, 12),
                     time              |-> Placed(19, 6),
                     index             |-> Placed(25, 9),
                     sign              |-> Placed(34, 1),
                     comparison        |-> Placed(35, 9),
                     tradingVolumeLong |-> Placed(44, 12),
                     tradingValue      |-> Placed(56, 12),
                     filler4           |-> Placed(68, 4),
                     endKeyword        |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Mkf Index Message writes every byte where the model places it, and reads it from there *)
LayoutMkfIndexMessage ==
    \A at \in DOMAIN LaidMkfIndexMessage :
        LET laid == LaidMkfIndexMessage[at]
            read == DecodeMkfIndexMessage(laid.sent)
        IN  /\ EncodeMkfIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mkf Index Jpy Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMkfIndexJpyMessage ==
    << [ value |-> [ indexId           |-> Placed(1, 6),
                     isin              |-> Placed(7, 12),
                     time              |-> Placed(19, 6),
                     index             |-> Placed(25, 9),
                     sign              |-> Placed(34, 1),
                     comparison        |-> Placed(35, 9),
                     tradingVolumeLong |-> Placed(44, 12),
                     tradingValue      |-> Placed(56, 12),
                     filler4           |-> Placed(68, 4),
                     endKeyword        |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Mkf Index Jpy Message writes every byte where the model places it, and reads it from there *)
LayoutMkfIndexJpyMessage ==
    \A at \in DOMAIN LaidMkfIndexJpyMessage :
        LET laid == LaidMkfIndexJpyMessage[at]
            read == DecodeMkfIndexJpyMessage(laid.sent)
        IN  /\ EncodeMkfIndexJpyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Wisefn Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidWisefnIndexMessage ==
    << [ value |-> [ indexId           |-> Placed(1, 6),
                     isin              |-> Placed(7, 12),
                     time              |-> Placed(19, 6),
                     index             |-> Placed(25, 9),
                     sign              |-> Placed(34, 1),
                     comparison        |-> Placed(35, 9),
                     tradingVolumeLong |-> Placed(44, 12),
                     tradingValue      |-> Placed(56, 12),
                     filler4           |-> Placed(68, 4),
                     endKeyword        |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Wisefn Index Message writes every byte where the model places it, and reads it from there *)
LayoutWisefnIndexMessage ==
    \A at \in DOMAIN LaidWisefnIndexMessage :
        LET laid == LaidWisefnIndexMessage[at]
            read == DecodeWisefnIndexMessage(laid.sent)
        IN  /\ EncodeWisefnIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Kis Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKisIndexMessage ==
    << [ value |-> [ indexId           |-> Placed(1, 6),
                     isin              |-> Placed(7, 12),
                     time              |-> Placed(19, 6),
                     index             |-> Placed(25, 9),
                     sign              |-> Placed(34, 1),
                     comparison        |-> Placed(35, 9),
                     tradingVolumeLong |-> Placed(44, 12),
                     tradingValue      |-> Placed(56, 12),
                     filler4           |-> Placed(68, 4),
                     endKeyword        |-> Placed(72, 1) ],
         sent  |-> Placed(1, 72) ] >>

(* Kis Index Message writes every byte where the model places it, and reads it from there *)
LayoutKisIndexMessage ==
    \A at \in DOMAIN LaidKisIndexMessage :
        LET laid == LaidKisIndexMessage[at]
            read == DecodeKisIndexMessage(laid.sent)
        IN  /\ EncodeKisIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Mkf Bond Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMkfBondIndexMessage ==
    << [ value |-> [ filler4                 |-> Placed(1, 4),
                     indexId                 |-> Placed(5, 6),
                     standardDate            |-> Placed(11, 8),
                     standardTime            |-> Placed(19, 6),
                     totalProfitIndex        |-> Placed(25, 10),
                     cleanPriceIndex         |-> Placed(35, 10),
                     marketPriceIndex        |-> Placed(45, 10),
                     callReInvestmentIndex   |-> Placed(55, 10),
                     zeroReInvestmentIndex   |-> Placed(65, 10),
                     futuresBasisPrice       |-> Placed(75, 9),
                     averageDurationNullable |-> Placed(84, 6),
                     averageConvexity        |-> Placed(90, 6),
                     averageYtm              |-> Placed(96, 6),
                     averageForwardYtm       |-> Placed(102, 6),
                     filler1                 |-> Placed(108, 1),
                     endKeyword              |-> Placed(109, 1) ],
         sent  |-> Placed(1, 109) ] >>

(* Mkf Bond Index Message writes every byte where the model places it, and reads it from there *)
LayoutMkfBondIndexMessage ==
    \A at \in DOMAIN LaidMkfBondIndexMessage :
        LET laid == LaidMkfBondIndexMessage[at]
            read == DecodeMkfBondIndexMessage(laid.sent)
        IN  /\ EncodeMkfBondIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Kis Bond Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKisBondIndexMessage ==
    << [ value |-> [ filler4               |-> Placed(1, 4),
                     indexId               |-> Placed(5, 6),
                     standardDate          |-> Placed(11, 8),
                     standardTime          |-> Placed(19, 6),
                     totalProfitIndex      |-> Placed(25, 10),
                     cleanPriceIndex       |-> Placed(35, 10),
                     marketPriceIndex      |-> Placed(45, 10),
                     callReInvestmentIndex |-> Placed(55, 10),
                     zeroReInvestmentIndex |-> Placed(65, 10),
                     futuresBasisPrice     |-> Placed(75, 9),
                     averageDuration       |-> Placed(84, 6),
                     averageConvexity      |-> Placed(90, 6),
                     averageYtm            |-> Placed(96, 6),
                     averageForwardYtm     |-> Placed(102, 6),
                     filler1               |-> Placed(108, 1),
                     endKeyword            |-> Placed(109, 1) ],
         sent  |-> Placed(1, 109) ] >>

(* Kis Bond Index Message writes every byte where the model places it, and reads it from there *)
LayoutKisBondIndexMessage ==
    \A at \in DOMAIN LaidKisBondIndexMessage :
        LET laid == LaidKisBondIndexMessage[at]
            read == DecodeKisBondIndexMessage(laid.sent)
        IN  /\ EncodeKisBondIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Kebi Bond Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKebiBondIndexMessage ==
    << [ value |-> [ filler4                 |-> Placed(1, 4),
                     indexId                 |-> Placed(5, 6),
                     standardDate            |-> Placed(11, 8),
                     standardTime            |-> Placed(19, 6),
                     totalProfitIndex        |-> Placed(25, 10),
                     cleanPriceIndex         |-> Placed(35, 10),
                     marketPriceIndex        |-> Placed(45, 10),
                     callReInvestmentIndex   |-> Placed(55, 10),
                     zeroReInvestmentIndex   |-> Placed(65, 10),
                     futuresBasisPrice       |-> Placed(75, 9),
                     averageDurationNullable |-> Placed(84, 6),
                     averageConvexity        |-> Placed(90, 6),
                     averageYtm              |-> Placed(96, 6),
                     averageForwardYtm       |-> Placed(102, 6),
                     filler1                 |-> Placed(108, 1),
                     endKeyword              |-> Placed(109, 1) ],
         sent  |-> Placed(1, 109) ] >>

(* Kebi Bond Index Message writes every byte where the model places it, and reads it from there *)
LayoutKebiBondIndexMessage ==
    \A at \in DOMAIN LaidKebiBondIndexMessage :
        LET laid == LaidKebiBondIndexMessage[at]
            read == DecodeKebiBondIndexMessage(laid.sent)
        IN  /\ EncodeKebiBondIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Kabi Bond Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidKabiBondIndexMessage ==
    << [ value |-> [ filler4                   |-> Placed(1, 4),
                     indexId                   |-> Placed(5, 6),
                     standardDate              |-> Placed(11, 8),
                     standardTime              |-> Placed(19, 6),
                     totalProfitIndex          |-> Placed(25, 10),
                     cleanPriceIndex           |-> Placed(35, 10),
                     marketPriceIndex          |-> Placed(45, 10),
                     callReInvestmentIndex     |-> Placed(55, 10),
                     zeroReInvestmentIndex     |-> Placed(65, 10),
                     futuresBasisPriceNullable |-> Placed(75, 9),
                     averageDuration           |-> Placed(84, 6),
                     averageConvexity          |-> Placed(90, 6),
                     averageYtm                |-> Placed(96, 6),
                     averageForwardYtmNullable |-> Placed(102, 6),
                     filler1                   |-> Placed(108, 1),
                     endKeyword                |-> Placed(109, 1) ],
         sent  |-> Placed(1, 109) ] >>

(* Kabi Bond Index Message writes every byte where the model places it, and reads it from there *)
LayoutKabiBondIndexMessage ==
    \A at \in DOMAIN LaidKabiBondIndexMessage :
        LET laid == LaidKabiBondIndexMessage[at]
            read == DecodeKabiBondIndexMessage(laid.sent)
        IN  /\ EncodeKabiBondIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Nicepni Bond Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidNicepniBondIndexMessage ==
    << [ value |-> [ filler4                 |-> Placed(1, 4),
                     indexId                 |-> Placed(5, 6),
                     standardDate            |-> Placed(11, 8),
                     standardTime            |-> Placed(19, 6),
                     totalProfitIndex        |-> Placed(25, 10),
                     cleanPriceIndex         |-> Placed(35, 10),
                     marketPriceIndex        |-> Placed(45, 10),
                     callReInvestmentIndex   |-> Placed(55, 10),
                     zeroReInvestmentIndex   |-> Placed(65, 10),
                     futuresBasisPrice       |-> Placed(75, 9),
                     averageDurationNullable |-> Placed(84, 6),
                     averageConvexity        |-> Placed(90, 6),
                     averageYtm              |-> Placed(96, 6),
                     averageForwardYtm       |-> Placed(102, 6),
                     filler1                 |-> Placed(108, 1),
                     endKeyword              |-> Placed(109, 1) ],
         sent  |-> Placed(1, 109) ] >>

(* Nicepni Bond Index Message writes every byte where the model places it, and reads it from there *)
LayoutNicepniBondIndexMessage ==
    \A at \in DOMAIN LaidNicepniBondIndexMessage :
        LET laid == LaidNicepniBondIndexMessage[at]
            read == DecodeNicepniBondIndexMessage(laid.sent)
        IN  /\ EncodeNicepniBondIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Domestic Etf Inav Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDomesticEtfInavMessage ==
    << [ value |-> [ isin                 |-> Placed(1, 12),
                     time                 |-> Placed(13, 6),
                     previousNav          |-> Placed(19, 9),
                     duringMarketfinalNav |-> Placed(28, 9),
                     filler28             |-> Placed(37, 28),
                     endKeyword           |-> Placed(65, 1) ],
         sent  |-> Placed(1, 65) ] >>

(* Domestic Etf Inav Message writes every byte where the model places it, and reads it from there *)
LayoutDomesticEtfInavMessage ==
    \A at \in DOMAIN LaidDomesticEtfInavMessage :
        LET laid == LaidDomesticEtfInavMessage[at]
            read == DecodeDomesticEtfInavMessage(laid.sent)
        IN  /\ EncodeDomesticEtfInavMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Domestic Etf Estimated Inav Message laid out: what each field holds, and the bytes the model sends it as *)
LaidDomesticEtfEstimatedInavMessage ==
    << [ value |-> [ isin                       |-> Placed(1, 12),
                     time                       |-> Placed(13, 6),
                     previousNav                |-> Placed(19, 9),
                     duringMarketfinalMarketNav |-> Placed(28, 9),
                     filler8                    |-> Placed(37, 8),
                     endKeyword                 |-> Placed(45, 1) ],
         sent  |-> Placed(1, 45) ] >>

(* Domestic Etf Estimated Inav Message writes every byte where the model places it, and reads it from there *)
LayoutDomesticEtfEstimatedInavMessage ==
    \A at \in DOMAIN LaidDomesticEtfEstimatedInavMessage :
        LET laid == LaidDomesticEtfEstimatedInavMessage[at]
            read == DecodeDomesticEtfEstimatedInavMessage(laid.sent)
        IN  /\ EncodeDomesticEtfEstimatedInavMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Global Etf Inav Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGlobalEtfInavMessage ==
    << [ value |-> [ isin                 |-> Placed(1, 12),
                     time                 |-> Placed(13, 6),
                     previousNav          |-> Placed(19, 9),
                     duringMarketfinalNav |-> Placed(28, 9),
                     filler28             |-> Placed(37, 28),
                     endKeyword           |-> Placed(65, 1) ],
         sent  |-> Placed(1, 65) ] >>

(* Global Etf Inav Message writes every byte where the model places it, and reads it from there *)
LayoutGlobalEtfInavMessage ==
    \A at \in DOMAIN LaidGlobalEtfInavMessage :
        LET laid == LaidGlobalEtfInavMessage[at]
            read == DecodeGlobalEtfInavMessage(laid.sent)
        IN  /\ EncodeGlobalEtfInavMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etf Tracking Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtfTrackingErrorMessage ==
    << [ value |-> [ isin               |-> Placed(1, 12),
                     seqNumber          |-> Placed(13, 8),
                     date               |-> Placed(21, 8),
                     trackingError      |-> Placed(29, 9),
                     disparateRatioSign |-> Placed(38, 1),
                     disparateRatio     |-> Placed(39, 9),
                     filler7            |-> Placed(48, 7),
                     endKeyword         |-> Placed(55, 1) ],
         sent  |-> Placed(1, 55) ] >>

(* Etf Tracking Error Message writes every byte where the model places it, and reads it from there *)
LayoutEtfTrackingErrorMessage ==
    \A at \in DOMAIN LaidEtfTrackingErrorMessage :
        LET laid == LaidEtfTrackingErrorMessage[at]
            read == DecodeEtfTrackingErrorMessage(laid.sent)
        IN  /\ EncodeEtfTrackingErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Global Etf Tracking Error Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGlobalEtfTrackingErrorMessage ==
    << [ value |-> [ isin               |-> Placed(1, 12),
                     seqNumber          |-> Placed(13, 8),
                     date               |-> Placed(21, 8),
                     trackingError      |-> Placed(29, 9),
                     disparateRatioSign |-> Placed(38, 1),
                     disparateRatio     |-> Placed(39, 9),
                     filler7            |-> Placed(48, 7),
                     endKeyword         |-> Placed(55, 1) ],
         sent  |-> Placed(1, 55) ] >>

(* Global Etf Tracking Error Message writes every byte where the model places it, and reads it from there *)
LayoutGlobalEtfTrackingErrorMessage ==
    \A at \in DOMAIN LaidGlobalEtfTrackingErrorMessage :
        LET laid == LaidGlobalEtfTrackingErrorMessage[at]
            read == DecodeGlobalEtfTrackingErrorMessage(laid.sent)
        IN  /\ EncodeGlobalEtfTrackingErrorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etp Pdf Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtpPdfMessage ==
    << [ value |-> [ isin                                                        |-> Placed(1, 12),
                     dataSeqNumber                                               |-> Placed(13, 8),
                     date                                                        |-> Placed(21, 8),
                     officeConsignmentCompanysRegistrationNumber                 |-> Placed(29, 3),
                     compositionIssueNumber                                      |-> Placed(32, 4),
                     compositionIssueCode                                        |-> Placed(36, 12),
                     cuUnitSharenumberOfContractkrwCashusdCashconvertedAmountkrw |-> Placed(48, 18),
                     compositionIssueMarketType                                  |-> Placed(66, 1),
                     compositionIssueName                                        |-> Placed(67, 40),
                     parValueAmountCashAmountConvertedAmountKrw                  |-> Placed(107, 18),
                     profitDistributionBasisDate                                 |-> Placed(125, 8),
                     appraisedValue                                              |-> Placed(133, 18),
                     filler4                                                     |-> Placed(151, 4),
                     endKeyword                                                  |-> Placed(155, 1) ],
         sent  |-> Placed(1, 155) ] >>

(* Etp Pdf Message writes every byte where the model places it, and reads it from there *)
LayoutEtpPdfMessage ==
    \A at \in DOMAIN LaidEtpPdfMessage :
        LET laid == LaidEtpPdfMessage[at]
            read == DecodeEtpPdfMessage(laid.sent)
        IN  /\ EncodeEtpPdfMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etp Operator Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtpOperatorInformationMessage ==
    << [ value |-> [ isin                                        |-> Placed(1, 12),
                     seqNumber                                   |-> Placed(13, 8),
                     officeConsignmentCompanysRegistrationNumber |-> Placed(21, 3),
                     operatorCode                                |-> Placed(24, 6),
                     operatorAbbreviatedNameKorean               |-> Placed(30, 50),
                     operatorAbbreviatedNameEnglish              |-> Placed(80, 40),
                     filler5                                     |-> Placed(120, 5),
                     endKeyword                                  |-> Placed(125, 1) ],
         sent  |-> Placed(1, 125) ] >>

(* Etp Operator Information Message writes every byte where the model places it, and reads it from there *)
LayoutEtpOperatorInformationMessage ==
    \A at \in DOMAIN LaidEtpOperatorInformationMessage :
        LET laid == LaidEtpOperatorInformationMessage[at]
            read == DecodeEtpOperatorInformationMessage(laid.sent)
        IN  /\ EncodeEtpOperatorInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etp Transfer Agent Batch Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtpTransferAgentBatchMessage ==
    << [ value |-> [ isin                                                           |-> Placed(1, 12),
                     dataSeqNumber                                                  |-> Placed(13, 8),
                     filler10                                                       |-> Placed(21, 10),
                     etfFlowNetAssetTotalAmount                                     |-> Placed(31, 15),
                     etfForeignNetAssetValueAmount                                  |-> Placed(46, 15),
                     etfNetAssetValueAmount                                         |-> Placed(61, 9),
                     etfForeignFlowNetAssetTotalAmount                              |-> Placed(70, 15),
                     etfForeignNetAssetTotal                                        |-> Placed(85, 15),
                     etfForeignFinalNetAssetValue                                   |-> Placed(100, 9),
                     etfCuQuantity                                                  |-> Placed(109, 8),
                     previousDaysTaxBaseNav                                         |-> Placed(117, 9),
                     previousDaysTaxBaseNavBeforeDividend                           |-> Placed(126, 9),
                     previousDaysCashDividendAmount                                 |-> Placed(135, 12),
                     taxBaseNavAsOfTheDayBeforeThePreviousDay                       |-> Placed(147, 9),
                     previousDaysNonTaxableBasePriceForOverseasStocks               |-> Placed(156, 9),
                     previousDaysNonTaxableBasePriceBeforeDividendForOverseasStocks |-> Placed(165, 9),
                     dayBeforePreviousDaysNonTaxableBasePriceForOverseasStocks      |-> Placed(174, 9),
                     numberOfFreeFloatingEtfShares                                  |-> Placed(183, 16),
                     filler46                                                       |-> Placed(199, 46),
                     endKeyword                                                     |-> Placed(245, 1) ],
         sent  |-> Placed(1, 245) ] >>

(* Etp Transfer Agent Batch Message writes every byte where the model places it, and reads it from there *)
LayoutEtpTransferAgentBatchMessage ==
    \A at \in DOMAIN LaidEtpTransferAgentBatchMessage :
        LET laid == LaidEtpTransferAgentBatchMessage[at]
            read == DecodeEtpTransferAgentBatchMessage(laid.sent)
        IN  /\ EncodeEtpTransferAgentBatchMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etf Risk Appraisement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtfRiskAppraisementMessage ==
    << [ value |-> [ isin                                        |-> Placed(1, 12),
                     dataSeqNumber                               |-> Placed(13, 8),
                     date                                        |-> Placed(21, 8),
                     officeConsignmentCompanysRegistrationNumber |-> Placed(29, 3),
                     nameOfCounterparty                          |-> Placed(32, 50),
                     otcDerivativesType                          |-> Placed(82, 1),
                     netAssetsAmount                             |-> Placed(83, 15),
                     totalDangerExposureAmount                   |-> Placed(98, 15),
                     securityAppraisalAmount                     |-> Placed(113, 15),
                     securityRate                                |-> Placed(128, 7),
                     riskAppraisalAmount                         |-> Placed(135, 15),
                     riskAppraisalAmountRate                     |-> Placed(150, 7),
                     filler38                                    |-> Placed(157, 38),
                     endKeyword                                  |-> Placed(195, 1) ],
         sent  |-> Placed(1, 195) ] >>

(* Etf Risk Appraisement Message writes every byte where the model places it, and reads it from there *)
LayoutEtfRiskAppraisementMessage ==
    \A at \in DOMAIN LaidEtfRiskAppraisementMessage :
        LET laid == LaidEtfRiskAppraisementMessage[at]
            read == DecodeEtfRiskAppraisementMessage(laid.sent)
        IN  /\ EncodeEtfRiskAppraisementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Synthetic Etf Constituents Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSyntheticEtfConstituentsMessage ==
    << [ value |-> [ isin                                        |-> Placed(1, 12),
                     dataSeqNumber                               |-> Placed(13, 8),
                     date                                        |-> Placed(21, 8),
                     officeConsignmentCompanysRegistrationNumber |-> Placed(29, 3),
                     compositionConstituentsNumber               |-> Placed(32, 4),
                     compositionConstituentsCode                 |-> Placed(36, 12),
                     compositionConstituentsName                 |-> Placed(48, 80),
                     compositionRatio                            |-> Placed(128, 7),
                     filler60                                    |-> Placed(135, 60),
                     endKeyword                                  |-> Placed(195, 1) ],
         sent  |-> Placed(1, 195) ] >>

(* Synthetic Etf Constituents Message writes every byte where the model places it, and reads it from there *)
LayoutSyntheticEtfConstituentsMessage ==
    \A at \in DOMAIN LaidSyntheticEtfConstituentsMessage :
        LET laid == LaidSyntheticEtfConstituentsMessage[at]
            read == DecodeSyntheticEtfConstituentsMessage(laid.sent)
        IN  /\ EncodeSyntheticEtfConstituentsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Elw Investment Indicator Sensitivity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidElwInvestmentIndicatorSensitivityMessage ==
    << [ value |-> [ isin                    |-> Placed(1, 12),
                     time                    |-> Placed(13, 6),
                     theoreticalWarrantPrice |-> Placed(19, 10),
                     sensitivityDeltaSign    |-> Placed(29, 1),
                     sensitivityDelta        |-> Placed(30, 7),
                     sensitivityGammaSign    |-> Placed(37, 1),
                     sensitivityGamma        |-> Placed(38, 7),
                     sensitivityThetaSign    |-> Placed(45, 1),
                     sensitivityTheta        |-> Placed(46, 12),
                     sensitivityVegaSign     |-> Placed(58, 1),
                     sensitivityVega         |-> Placed(59, 12),
                     sensitivityRhoSign      |-> Placed(71, 1),
                     sensitivityRho          |-> Placed(72, 12),
                     intrinsicVolatility     |-> Placed(84, 5),
                     prerequisiteCost        |-> Placed(89, 10),
                     filler6                 |-> Placed(99, 6),
                     endKeyword              |-> Placed(105, 1) ],
         sent  |-> Placed(1, 105) ] >>

(* Elw Investment Indicator Sensitivity Message writes every byte where the model places it, and reads it from there *)
LayoutElwInvestmentIndicatorSensitivityMessage ==
    \A at \in DOMAIN LaidElwInvestmentIndicatorSensitivityMessage :
        LET laid == LaidElwInvestmentIndicatorSensitivityMessage[at]
            read == DecodeElwInvestmentIndicatorSensitivityMessage(laid.sent)
        IN  /\ EncodeElwInvestmentIndicatorSensitivityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Implied Volatility Entry laid out: what each field holds, and the bytes the model sends it as *)
LaidImpliedVolatilityEntry ==
    << [ value |-> [ isin              |-> Placed(1, 12),
                     impliedVolatility |-> Placed(13, 5) ],
         sent  |-> Placed(1, 17) ] >>

(* Implied Volatility Entry writes every byte where the model places it, and reads it from there *)
LayoutImpliedVolatilityEntry ==
    \A at \in DOMAIN LaidImpliedVolatilityEntry :
        LET laid == LaidImpliedVolatilityEntry[at]
            read == DecodeImpliedVolatilityEntry(laid.sent)
        IN  /\ EncodeImpliedVolatilityEntry(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Elw Lp Quotes Implied Volatility Message laid out: what each field holds, and the bytes the model sends it as *)
LaidElwLpQuotesImpliedVolatilityMessage ==
    LET first ==
            [ time                   |-> Placed(1, 6),
              impliedVolatilityEntry |-> <<LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value, LaidImpliedVolatilityEntry[1].value>>,
              filler8                |-> Placed(857, 8),
              endKeyword             |-> Placed(865, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 6) \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o Placed(857, 9) ],
       [ value |-> [first EXCEPT !.time = Paged(1, 6), !.filler8 = Paged(857, 8), !.endKeyword = Paged(865, 1)],
         sent  |-> Paged(1, 6) \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o LaidImpliedVolatilityEntry[1].sent \o Paged(857, 9) ] >>

(* Elw Lp Quotes Implied Volatility Message writes every byte where the model places it, and reads it from there *)
LayoutElwLpQuotesImpliedVolatilityMessage ==
    \A at \in DOMAIN LaidElwLpQuotesImpliedVolatilityMessage :
        LET laid == LaidElwLpQuotesImpliedVolatilityMessage[at]
            read == DecodeElwLpQuotesImpliedVolatilityMessage(laid.sent)
        IN  /\ EncodeElwLpQuotesImpliedVolatilityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etn Iiv Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtnIivMessage ==
    << [ value |-> [ isin                     |-> Placed(1, 12),
                     hours                    |-> Placed(13, 6),
                     previousDaysIv           |-> Placed(19, 9),
                     duringMarketHoursFinalIv |-> Placed(28, 9),
                     filler28                 |-> Placed(37, 28),
                     endKeyword               |-> Placed(65, 1) ],
         sent  |-> Placed(1, 65) ] >>

(* Etn Iiv Message writes every byte where the model places it, and reads it from there *)
LayoutEtnIivMessage ==
    \A at \in DOMAIN LaidEtnIivMessage :
        LET laid == LaidEtnIivMessage[at]
            read == DecodeEtnIivMessage(laid.sent)
        IN  /\ EncodeEtnIivMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etn Disparate Ratio Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtnDisparateRatioMessage ==
    << [ value |-> [ isin               |-> Placed(1, 12),
                     seqNumber          |-> Placed(13, 8),
                     date               |-> Placed(21, 8),
                     disparateRatioSign |-> Placed(29, 1),
                     disparateRatio     |-> Placed(30, 9),
                     filler56           |-> Placed(39, 56),
                     endKeyword         |-> Placed(95, 1) ],
         sent  |-> Placed(1, 95) ] >>

(* Etn Disparate Ratio Message writes every byte where the model places it, and reads it from there *)
LayoutEtnDisparateRatioMessage ==
    \A at \in DOMAIN LaidEtnDisparateRatioMessage :
        LET laid == LaidEtnDisparateRatioMessage[at]
            read == DecodeEtnDisparateRatioMessage(laid.sent)
        IN  /\ EncodeEtnDisparateRatioMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etn Transfer Agent Batch Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtnTransferAgentBatchMessage ==
    << [ value |-> [ isin                                        |-> Placed(1, 12),
                     seqNumber                                   |-> Placed(13, 8),
                     finalIndexValue                             |-> Placed(21, 9),
                     indexValueInSumOfMoney                      |-> Placed(30, 15),
                     previousDaysTaxableBasicPrice               |-> Placed(45, 9),
                     previousDaysTaxableBasicPriceBeforeDividend |-> Placed(54, 9),
                     previousDaysCashDividendPrice               |-> Placed(63, 12),
                     aDayBeforePreviousDaysTaxableBasicPrice     |-> Placed(75, 9),
                     volatilityFuturesType                       |-> Placed(84, 2),
                     minimumQuantityOfCall                       |-> Placed(86, 10),
                     interestRateOfCall                          |-> Placed(96, 10),
                     expenses                                    |-> Placed(106, 9),
                     filler10                                    |-> Placed(115, 10),
                     endKeyword                                  |-> Placed(125, 1) ],
         sent  |-> Placed(1, 125) ] >>

(* Etn Transfer Agent Batch Message writes every byte where the model places it, and reads it from there *)
LayoutEtnTransferAgentBatchMessage ==
    \A at \in DOMAIN LaidEtnTransferAgentBatchMessage :
        LET laid == LaidEtnTransferAgentBatchMessage[at]
            read == DecodeEtnTransferAgentBatchMessage(laid.sent)
        IN  /\ EncodeEtnTransferAgentBatchMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Etn Index Constituents Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEtnIndexConstituentsMessage ==
    << [ value |-> [ isin                                        |-> Placed(1, 12),
                     dataSeqNumber                               |-> Placed(13, 8),
                     date                                        |-> Placed(21, 8),
                     officeConsignmentCompanysRegistrationNumber |-> Placed(29, 3),
                     numberOfCompositionConstituents             |-> Placed(32, 4),
                     compositionConstituentsCode                 |-> Placed(36, 12),
                     nameOfCompositionConstituents               |-> Placed(48, 80),
                     compositionRate                             |-> Placed(128, 7),
                     filler60                                    |-> Placed(135, 60),
                     endKeyword                                  |-> Placed(195, 1) ],
         sent  |-> Placed(1, 195) ] >>

(* Etn Index Constituents Message writes every byte where the model places it, and reads it from there *)
LayoutEtnIndexConstituentsMessage ==
    \A at \in DOMAIN LaidEtnIndexConstituentsMessage :
        LET laid == LaidEtnIndexConstituentsMessage[at]
            read == DecodeEtnIndexConstituentsMessage(laid.sent)
        IN  /\ EncodeEtnIndexConstituentsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Loan Transaction Available Quantity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLoanTransactionAvailableQuantityMessage ==
    << [ value |-> [ issueCode                |-> Placed(1, 12),
                     businessCode             |-> Placed(13, 3),
                     availableLendingQuantity |-> Placed(16, 10),
                     filler19                 |-> Placed(26, 19),
                     endKeyword               |-> Placed(45, 1) ],
         sent  |-> Placed(1, 45) ] >>

(* Loan Transaction Available Quantity Message writes every byte where the model places it, and reads it from there *)
LayoutLoanTransactionAvailableQuantityMessage ==
    \A at \in DOMAIN LaidLoanTransactionAvailableQuantityMessage :
        LET laid == LaidLoanTransactionAvailableQuantityMessage[at]
            read == DecodeLoanTransactionAvailableQuantityMessage(laid.sent)
        IN  /\ EncodeLoanTransactionAvailableQuantityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreigner Investment Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignerInvestmentInformationMessage ==
    << [ value |-> [ isin                      |-> Placed(1, 12),
                     seqNumber                 |-> Placed(13, 8),
                     tradingDate               |-> Placed(21, 8),
                     issueLimitRatio           |-> Placed(29, 5),
                     individualLimitRatio      |-> Placed(34, 5),
                     numberOfListedStock       |-> Placed(39, 15),
                     availableQuantityForOrder |-> Placed(54, 15),
                     limitExhaustionType       |-> Placed(69, 1),
                     filler5                   |-> Placed(70, 5),
                     endKeyword                |-> Placed(75, 1) ],
         sent  |-> Placed(1, 75) ] >>

(* Foreigner Investment Information Message writes every byte where the model places it, and reads it from there *)
LayoutForeignerInvestmentInformationMessage ==
    \A at \in DOMAIN LaidForeignerInvestmentInformationMessage :
        LET laid == LaidForeignerInvestmentInformationMessage[at]
            read == DecodeForeignerInvestmentInformationMessage(laid.sent)
        IN  /\ EncodeForeignerInvestmentInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreigner Available Quantity Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignerAvailableQuantityMessage ==
    << [ value |-> [ isin                      |-> Placed(1, 12),
                     availableOrderQuantity    |-> Placed(13, 15),
                     availableQuantityDataType |-> Placed(28, 2),
                     filler5                   |-> Placed(30, 5),
                     endKeyword                |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Foreigner Available Quantity Message writes every byte where the model places it, and reads it from there *)
LayoutForeignerAvailableQuantityMessage ==
    \A at \in DOMAIN LaidForeignerAvailableQuantityMessage :
        LET laid == LaidForeignerAvailableQuantityMessage[at]
            read == DecodeForeignerAvailableQuantityMessage(laid.sent)
        IN  /\ EncodeForeignerAvailableQuantityMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreigner Preliminary Order Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignerPreliminaryOrderMessage ==
    << [ value |-> [ isin                        |-> Placed(1, 12),
                     preliminaryOrderDataType    |-> Placed(13, 2),
                     preliminaryOrderProcessType |-> Placed(15, 1),
                     preliminaryOrderDate        |-> Placed(16, 8),
                     preliminaryOrderOpeningTime |-> Placed(24, 4),
                     preliminaryOrderClosingTime |-> Placed(28, 4),
                     filler3                     |-> Placed(32, 3),
                     endKeyword                  |-> Placed(35, 1) ],
         sent  |-> Placed(1, 35) ] >>

(* Foreigner Preliminary Order Message writes every byte where the model places it, and reads it from there *)
LayoutForeignerPreliminaryOrderMessage ==
    \A at \in DOMAIN LaidForeignerPreliminaryOrderMessage :
        LET laid == LaidForeignerPreliminaryOrderMessage[at]
            read == DecodeForeignerPreliminaryOrderMessage(laid.sent)
        IN  /\ EncodeForeignerPreliminaryOrderMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreigner Confirmed Data Retransmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignerConfirmedDataRetransmissionMessage ==
    << [ value |-> [ isin                             |-> Placed(1, 12),
                     issueLimitRatio                  |-> Placed(13, 5),
                     individualLimitRatio             |-> Placed(18, 5),
                     numberOfListedStock              |-> Placed(23, 15),
                     availableQuantityForOrder        |-> Placed(38, 15),
                     retransmittedLimitExhaustionType |-> Placed(53, 1),
                     filler1                          |-> Placed(54, 1),
                     endKeyword                       |-> Placed(55, 1) ],
         sent  |-> Placed(1, 55) ] >>

(* Foreigner Confirmed Data Retransmission Message writes every byte where the model places it, and reads it from there *)
LayoutForeignerConfirmedDataRetransmissionMessage ==
    \A at \in DOMAIN LaidForeignerConfirmedDataRetransmissionMessage :
        LET laid == LaidForeignerConfirmedDataRetransmissionMessage[at]
            read == DecodeForeignerConfirmedDataRetransmissionMessage(laid.sent)
        IN  /\ EncodeForeignerConfirmedDataRetransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreigner Limit Reduction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignerLimitReductionMessage ==
    << [ value |-> [ isin                   |-> Placed(1, 12),
                     issue                  |-> Placed(13, 1),
                     limitReductionQuantity |-> Placed(14, 9),
                     limitReductionPrice    |-> Placed(23, 7),
                     operationTime          |-> Placed(30, 8),
                     filler7                |-> Placed(38, 7),
                     endKeyword             |-> Placed(45, 1) ],
         sent  |-> Placed(1, 45) ] >>

(* Foreigner Limit Reduction Message writes every byte where the model places it, and reads it from there *)
LayoutForeignerLimitReductionMessage ==
    \A at \in DOMAIN LaidForeignerLimitReductionMessage :
        LET laid == LaidForeignerLimitReductionMessage[at]
            read == DecodeForeignerLimitReductionMessage(laid.sent)
        IN  /\ EncodeForeignerLimitReductionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreigner Trading Settlement Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignerTradingSettlementMessage ==
    << [ value |-> [ seqNumberText         |-> Placed(1, 8),
                     tradingSettlementType |-> Placed(9, 1),
                     totalBidQuantity      |-> Placed(10, 12),
                     totalBidAmount        |-> Placed(22, 15),
                     totalAskQuantity      |-> Placed(37, 12),
                     totalAskAmount        |-> Placed(49, 15),
                     netBidQuantitySign    |-> Placed(64, 1),
                     netBidQuantity        |-> Placed(65, 12),
                     netBidAmountSign      |-> Placed(77, 1),
                     netBidAmount          |-> Placed(78, 15),
                     filler2               |-> Placed(93, 2),
                     endKeyword            |-> Placed(95, 1) ],
         sent  |-> Placed(1, 95) ] >>

(* Foreigner Trading Settlement Message writes every byte where the model places it, and reads it from there *)
LayoutForeignerTradingSettlementMessage ==
    \A at \in DOMAIN LaidForeignerTradingSettlementMessage :
        LET laid == LaidForeignerTradingSettlementMessage[at]
            read == DecodeForeignerTradingSettlementMessage(laid.sent)
        IN  /\ EncodeForeignerTradingSettlementMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Idb Negotiable Quotes Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIdbNegotiableQuotesMessage ==
    LET first ==
            [ transmittingInstitutionCode |-> Placed(1, 2),
              dataRecords                 |-> Placed(3, 6),
              tradingDate                 |-> Placed(9, 8),
              orderNumber                 |-> Placed(17, 6),
              orderExecutedTime           |-> Placed(23, 10),
              bondIdbProcessCategory      |-> Placed(33, 1),
              bondIdbTradingCategory      |-> Placed(34, 1),
              quotesAnnounced             |-> Placed(35, 50),
              filler255                   |-> Placed(85, 255),
              endKeyword                  |-> Placed(340, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 340) ],
       [ value |-> [first EXCEPT !.transmittingInstitutionCode = Paged(1, 2), !.dataRecords = Paged(3, 6), !.tradingDate = Paged(9, 8), !.orderNumber = Paged(17, 6), !.orderExecutedTime = Paged(23, 10), !.bondIdbProcessCategory = Paged(33, 1), !.bondIdbTradingCategory = Paged(34, 1), !.quotesAnnounced = Paged(35, 50), !.filler255 = Paged(85, 255), !.endKeyword = Paged(340, 1)],
         sent  |-> Paged(1, 340) ] >>

(* Bond Idb Negotiable Quotes Message writes every byte where the model places it, and reads it from there *)
LayoutBondIdbNegotiableQuotesMessage ==
    \A at \in DOMAIN LaidBondIdbNegotiableQuotesMessage :
        LET laid == LaidBondIdbNegotiableQuotesMessage[at]
            read == DecodeBondIdbNegotiableQuotesMessage(laid.sent)
        IN  /\ EncodeBondIdbNegotiableQuotesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Idb Market Information Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIdbMarketInformationMessage ==
    LET first ==
            [ transmittingInstitutionCode |-> Placed(1, 2),
              dataRecords                 |-> Placed(3, 6),
              tradingDate                 |-> Placed(9, 8),
              isin                        |-> Placed(17, 12),
              bondIdbType                 |-> Placed(29, 1),
              clearingCategory            |-> Placed(30, 1),
              settlementDate              |-> Placed(31, 8),
              finalClearingTime           |-> Placed(39, 10),
              openingPriceYield           |-> Placed(49, 5),
              bondIdbOpeningPrice         |-> Placed(54, 7),
              highPriceYield              |-> Placed(61, 5),
              bondIdbHighPrice            |-> Placed(66, 7),
              lowPriceYield               |-> Placed(73, 5),
              bondIdbLowPrice             |-> Placed(78, 7),
              previousDayCloseYield       |-> Placed(85, 5),
              previousDayClose            |-> Placed(90, 7),
              finalTradedVolume           |-> Placed(97, 15),
              finalTradedYield            |-> Placed(112, 5),
              finalSettlementPrice        |-> Placed(117, 7),
              finalTradingValue           |-> Placed(124, 18),
              yieldChange                 |-> Placed(142, 5),
              changeFromPreviousDay       |-> Placed(147, 7),
              averageYield                |-> Placed(154, 5),
              averageUnitPrice            |-> Placed(159, 7),
              accumRecords                |-> Placed(166, 4),
              accumTradingVolume          |-> Placed(170, 15),
              accumTradingValue           |-> Placed(185, 18),
              filler137                   |-> Placed(203, 137),
              endKeyword                  |-> Placed(340, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 340) ],
       [ value |-> [first EXCEPT !.transmittingInstitutionCode = Paged(1, 2), !.dataRecords = Paged(3, 6), !.tradingDate = Paged(9, 8), !.isin = Paged(17, 12), !.bondIdbType = Paged(29, 1), !.clearingCategory = Paged(30, 1), !.settlementDate = Paged(31, 8), !.finalClearingTime = Paged(39, 10), !.openingPriceYield = Paged(49, 5), !.bondIdbOpeningPrice = Paged(54, 7), !.highPriceYield = Paged(61, 5), !.bondIdbHighPrice = Paged(66, 7), !.lowPriceYield = Paged(73, 5), !.bondIdbLowPrice = Paged(78, 7), !.previousDayCloseYield = Paged(85, 5), !.previousDayClose = Paged(90, 7), !.finalTradedVolume = Paged(97, 15), !.finalTradedYield = Paged(112, 5), !.finalSettlementPrice = Paged(117, 7), !.finalTradingValue = Paged(124, 18), !.yieldChange = Paged(142, 5), !.changeFromPreviousDay = Paged(147, 7), !.averageYield = Paged(154, 5), !.averageUnitPrice = Paged(159, 7), !.accumRecords = Paged(166, 4), !.accumTradingVolume = Paged(170, 15), !.accumTradingValue = Paged(185, 18), !.filler137 = Paged(203, 137), !.endKeyword = Paged(340, 1)],
         sent  |-> Paged(1, 340) ] >>

(* Bond Idb Market Information Message writes every byte where the model places it, and reads it from there *)
LayoutBondIdbMarketInformationMessage ==
    \A at \in DOMAIN LaidBondIdbMarketInformationMessage :
        LET laid == LaidBondIdbMarketInformationMessage[at]
            read == DecodeBondIdbMarketInformationMessage(laid.sent)
        IN  /\ EncodeBondIdbMarketInformationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bid Quote Level laid out: what each field holds, and the bytes the model sends it as *)
LaidBidQuoteLevel ==
    << [ value |-> [ bidQuotes            |-> Placed(1, 7),
                     bidQuotesYield       |-> Placed(8, 5),
                     bidQuotesOutstanding |-> Placed(13, 15) ],
         sent  |-> Placed(1, 27) ] >>

(* Bid Quote Level writes every byte where the model places it, and reads it from there *)
LayoutBidQuoteLevel ==
    \A at \in DOMAIN LaidBidQuoteLevel :
        LET laid == LaidBidQuoteLevel[at]
            read == DecodeBidQuoteLevel(laid.sent)
        IN  /\ EncodeBidQuoteLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Ask Quote Level laid out: what each field holds, and the bytes the model sends it as *)
LaidAskQuoteLevel ==
    << [ value |-> [ askQuotes            |-> Placed(1, 7),
                     askQuotesYield       |-> Placed(8, 5),
                     askQuotesOutstanding |-> Placed(13, 15) ],
         sent  |-> Placed(1, 27) ] >>

(* Ask Quote Level writes every byte where the model places it, and reads it from there *)
LayoutAskQuoteLevel ==
    \A at \in DOMAIN LaidAskQuoteLevel :
        LET laid == LaidAskQuoteLevel[at]
            read == DecodeAskQuoteLevel(laid.sent)
        IN  /\ EncodeAskQuoteLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Idb Quotes Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIdbQuotesMessage ==
    LET first ==
            [ transmittingInstitutionCode |-> Placed(1, 2),
              dataRecords                 |-> Placed(3, 6),
              tradingDate                 |-> Placed(9, 8),
              isin                        |-> Placed(17, 12),
              clearingCategory            |-> Placed(29, 1),
              bidQuoteLevel               |-> <<LaidBidQuoteLevel[1].value, LaidBidQuoteLevel[1].value, LaidBidQuoteLevel[1].value, LaidBidQuoteLevel[1].value, LaidBidQuoteLevel[1].value>>,
              askQuoteLevel               |-> <<LaidAskQuoteLevel[1].value, LaidAskQuoteLevel[1].value, LaidAskQuoteLevel[1].value, LaidAskQuoteLevel[1].value, LaidAskQuoteLevel[1].value>>,
              bidTotalOutstanding         |-> Placed(300, 15),
              askTotalOutstanding         |-> Placed(315, 15),
              filler10                    |-> Placed(330, 10),
              endKeyword                  |-> Placed(340, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 29) \o LaidBidQuoteLevel[1].sent \o LaidBidQuoteLevel[1].sent \o LaidBidQuoteLevel[1].sent \o LaidBidQuoteLevel[1].sent \o LaidBidQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o Placed(300, 41) ],
       [ value |-> [first EXCEPT !.transmittingInstitutionCode = Paged(1, 2), !.dataRecords = Paged(3, 6), !.tradingDate = Paged(9, 8), !.isin = Paged(17, 12), !.clearingCategory = Paged(29, 1), !.bidTotalOutstanding = Paged(300, 15), !.askTotalOutstanding = Paged(315, 15), !.filler10 = Paged(330, 10), !.endKeyword = Paged(340, 1)],
         sent  |-> Paged(1, 29) \o LaidBidQuoteLevel[1].sent \o LaidBidQuoteLevel[1].sent \o LaidBidQuoteLevel[1].sent \o LaidBidQuoteLevel[1].sent \o LaidBidQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o LaidAskQuoteLevel[1].sent \o Paged(300, 41) ] >>

(* Bond Idb Quotes Message writes every byte where the model places it, and reads it from there *)
LayoutBondIdbQuotesMessage ==
    \A at \in DOMAIN LaidBondIdbQuotesMessage :
        LET laid == LaidBondIdbQuotesMessage[at]
            read == DecodeBondIdbQuotesMessage(laid.sent)
        IN  /\ EncodeBondIdbQuotesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Date Entry laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementDateEntry ==
    << [ value |-> [ settlementType |-> Placed(1, 1),
                     settlementDate |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Settlement Date Entry writes every byte where the model places it, and reads it from there *)
LayoutSettlementDateEntry ==
    \A at \in DOMAIN LaidSettlementDateEntry :
        LET laid == LaidSettlementDateEntry[at]
            read == DecodeSettlementDateEntry(laid.sent)
        IN  /\ EncodeSettlementDateEntry(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Idb Settlement Dates Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIdbSettlementDatesMessage ==
    LET first ==
            [ transmittingInstitutionCode    |-> Placed(1, 2),
              dataRecords                    |-> Placed(3, 6),
              tradingDate                    |-> Placed(9, 8),
              numberOfSettlementDateCategory |-> Placed(17, 2),
              settlementDateEntry            |-> <<LaidSettlementDateEntry[1].value, LaidSettlementDateEntry[1].value, LaidSettlementDateEntry[1].value, LaidSettlementDateEntry[1].value, LaidSettlementDateEntry[1].value, LaidSettlementDateEntry[1].value, LaidSettlementDateEntry[1].value, LaidSettlementDateEntry[1].value>>,
              filler249                      |-> Placed(91, 249),
              endKeyword                     |-> Placed(340, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 18) \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o Placed(91, 250) ],
       [ value |-> [first EXCEPT !.transmittingInstitutionCode = Paged(1, 2), !.dataRecords = Paged(3, 6), !.tradingDate = Paged(9, 8), !.numberOfSettlementDateCategory = Paged(17, 2), !.filler249 = Paged(91, 249), !.endKeyword = Paged(340, 1)],
         sent  |-> Paged(1, 18) \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o LaidSettlementDateEntry[1].sent \o Paged(91, 250) ] >>

(* Bond Idb Settlement Dates Message writes every byte where the model places it, and reads it from there *)
LayoutBondIdbSettlementDatesMessage ==
    \A at \in DOMAIN LaidBondIdbSettlementDatesMessage :
        LET laid == LaidBondIdbSettlementDatesMessage[at]
            read == DecodeBondIdbSettlementDatesMessage(laid.sent)
        IN  /\ EncodeBondIdbSettlementDatesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Idb Order Filled Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIdbOrderFilledMessage ==
    LET first ==
            [ transmittingInstitutionCode    |-> Placed(1, 2),
              dataRecords                    |-> Placed(3, 6),
              tradingDate                    |-> Placed(9, 8),
              orderNumber                    |-> Placed(17, 6),
              bondIdbOrderTime               |-> Placed(23, 10),
              bondIdbProcessCategory         |-> Placed(33, 1),
              buyerCategoryCode              |-> Placed(34, 4),
              sellerCategoryCode             |-> Placed(38, 4),
              issueCode                      |-> Placed(42, 12),
              bondIdbQuantity                |-> Placed(54, 15),
              bondIdbYield                   |-> Placed(69, 5),
              unitPricecontract              |-> Placed(74, 7),
              bondIdbTradingPrice            |-> Placed(81, 18),
              orderSettlementType            |-> Placed(99, 1),
              settlementDate                 |-> Placed(100, 8),
              yieldChangeFromPreviousDay     |-> Placed(108, 5),
              unitPriceChangeFromPreviousDay |-> Placed(113, 7),
              filler200                      |-> Placed(120, 200),
              endKeyword                     |-> Placed(320, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 320) ],
       [ value |-> [first EXCEPT !.transmittingInstitutionCode = Paged(1, 2), !.dataRecords = Paged(3, 6), !.tradingDate = Paged(9, 8), !.orderNumber = Paged(17, 6), !.bondIdbOrderTime = Paged(23, 10), !.bondIdbProcessCategory = Paged(33, 1), !.buyerCategoryCode = Paged(34, 4), !.sellerCategoryCode = Paged(38, 4), !.issueCode = Paged(42, 12), !.bondIdbQuantity = Paged(54, 15), !.bondIdbYield = Paged(69, 5), !.unitPricecontract = Paged(74, 7), !.bondIdbTradingPrice = Paged(81, 18), !.orderSettlementType = Paged(99, 1), !.settlementDate = Paged(100, 8), !.yieldChangeFromPreviousDay = Paged(108, 5), !.unitPriceChangeFromPreviousDay = Paged(113, 7), !.filler200 = Paged(120, 200), !.endKeyword = Paged(320, 1)],
         sent  |-> Paged(1, 320) ] >>

(* Bond Idb Order Filled Message writes every byte where the model places it, and reads it from there *)
LayoutBondIdbOrderFilledMessage ==
    \A at \in DOMAIN LaidBondIdbOrderFilledMessage :
        LET laid == LaidBondIdbOrderFilledMessage[at]
            read == DecodeBondIdbOrderFilledMessage(laid.sent)
        IN  /\ EncodeBondIdbOrderFilledMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Idb Open Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIdbOpenMessage ==
    LET first ==
            [ transmittingInstitutionCode |-> Placed(1, 2),
              dataRecords                 |-> Placed(3, 6),
              filler311                   |-> Placed(9, 311),
              endKeyword                  |-> Placed(320, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 320) ],
       [ value |-> [first EXCEPT !.transmittingInstitutionCode = Paged(1, 2), !.dataRecords = Paged(3, 6), !.filler311 = Paged(9, 311), !.endKeyword = Paged(320, 1)],
         sent  |-> Paged(1, 320) ] >>

(* Bond Idb Open Message writes every byte where the model places it, and reads it from there *)
LayoutBondIdbOpenMessage ==
    \A at \in DOMAIN LaidBondIdbOpenMessage :
        LET laid == LaidBondIdbOpenMessage[at]
            read == DecodeBondIdbOpenMessage(laid.sent)
        IN  /\ EncodeBondIdbOpenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Idb Close Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIdbCloseMessage ==
    LET first ==
            [ transmittingInstitutionCode |-> Placed(1, 2),
              dataRecords                 |-> Placed(3, 6),
              filler311                   |-> Placed(9, 311),
              endKeyword                  |-> Placed(320, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 320) ],
       [ value |-> [first EXCEPT !.transmittingInstitutionCode = Paged(1, 2), !.dataRecords = Paged(3, 6), !.filler311 = Paged(9, 311), !.endKeyword = Paged(320, 1)],
         sent  |-> Paged(1, 320) ] >>

(* Bond Idb Close Message writes every byte where the model places it, and reads it from there *)
LayoutBondIdbCloseMessage ==
    \A at \in DOMAIN LaidBondIdbCloseMessage :
        LET laid == LaidBondIdbCloseMessage[at]
            read == DecodeBondIdbCloseMessage(laid.sent)
        IN  /\ EncodeBondIdbCloseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bond Idb Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBondIdbMessage ==
    LET first ==
            [ dataCharacteristics     |-> Placed(1, 4),
              transmissionSeq         |-> Placed(5, 6),
              occurrenceRecords       |-> Placed(11, 2),
              bondIdbSequenceNumber   |-> Placed(13, 6),
              bondIdbTransmissionTime |-> Placed(19, 14),
              bondIdbPayload          |-> [tag |-> BondIdbNegotiableQuotesMessageCode, body |-> LaidBondIdbNegotiableQuotesMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 32) \o <<78, 72, 48>> \o LaidBondIdbNegotiableQuotesMessage[1].sent ],
       [ value |-> [first EXCEPT !.bondIdbPayload = [tag |-> BondIdbMarketInformationMessageCode, body |-> LaidBondIdbMarketInformationMessage[1].value]],
         sent  |-> Placed(1, 32) \o <<83, 73, 48>> \o LaidBondIdbMarketInformationMessage[1].sent ],
       [ value |-> [first EXCEPT !.bondIdbPayload = [tag |-> BondIdbQuotesMessageCode, body |-> LaidBondIdbQuotesMessage[1].value]],
         sent  |-> Placed(1, 32) \o <<72, 79, 48>> \o LaidBondIdbQuotesMessage[1].sent ],
       [ value |-> [first EXCEPT !.bondIdbPayload = [tag |-> BondIdbSettlementDatesMessageCode, body |-> LaidBondIdbSettlementDatesMessage[1].value]],
         sent  |-> Placed(1, 32) \o <<68, 84, 48>> \o LaidBondIdbSettlementDatesMessage[1].sent ],
       [ value |-> [first EXCEPT !.bondIdbPayload = [tag |-> BondIdbOrderFilledMessageCode, body |-> LaidBondIdbOrderFilledMessage[1].value]],
         sent  |-> Placed(1, 32) \o <<67, 72, 48>> \o LaidBondIdbOrderFilledMessage[1].sent ],
       [ value |-> [first EXCEPT !.bondIdbPayload = [tag |-> BondIdbOpenMessageCode, body |-> LaidBondIdbOpenMessage[1].value]],
         sent  |-> Placed(1, 32) \o <<66, 71, 48>> \o LaidBondIdbOpenMessage[1].sent ],
       [ value |-> [first EXCEPT !.bondIdbPayload = [tag |-> BondIdbCloseMessageCode, body |-> LaidBondIdbCloseMessage[1].value]],
         sent  |-> Placed(1, 32) \o <<69, 68, 48>> \o LaidBondIdbCloseMessage[1].sent ] >>

(* Bond Idb Message writes every byte where the model places it, and reads it from there *)
LayoutBondIdbMessage ==
    \A at \in DOMAIN LaidBondIdbMessage :
        LET laid == LaidBondIdbMessage[at]
            read == DecodeBondIdbMessage(laid.sent)
        IN  /\ EncodeBondIdbMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lean Hog Representative Price Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLeanHogRepresentativePriceIndexMessage ==
    << [ value |-> [ announcementDatePreviousDay |-> Placed(1, 8),
                     announcementDate2DaysBefore |-> Placed(9, 8),
                     noOfWholesaleMarketCounted  |-> Placed(17, 2),
                     sumOfTradingVolume          |-> Placed(19, 5),
                     totalWeightOfHogsTraded     |-> Placed(24, 10),
                     sumOfTradingValue           |-> Placed(34, 15),
                     representativePrice         |-> Placed(49, 4),
                     filler42                    |-> Placed(53, 42),
                     endKeyword                  |-> Placed(95, 1) ],
         sent  |-> Placed(1, 95) ] >>

(* Lean Hog Representative Price Index Message writes every byte where the model places it, and reads it from there *)
LayoutLeanHogRepresentativePriceIndexMessage ==
    \A at \in DOMAIN LaidLeanHogRepresentativePriceIndexMessage :
        LET laid == LaidLeanHogRepresentativePriceIndexMessage[at]
            read == DecodeLeanHogRepresentativePriceIndexMessage(laid.sent)
        IN  /\ EncodeLeanHogRepresentativePriceIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lean Hog Real Time Price Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLeanHogRealTimePriceIndexMessage ==
    << [ value |-> [ announcementTime            |-> Placed(1, 4),
                     announcementDatePreviousDay |-> Placed(5, 8),
                     announcementDateToday       |-> Placed(13, 8),
                     noOfWholesaleMarketCounted  |-> Placed(21, 2),
                     noOfHogsTraded              |-> Placed(23, 5),
                     totalWeightOfHogsTraded     |-> Placed(28, 10),
                     sumOfTradingValue           |-> Placed(38, 15),
                     spotValue                   |-> Placed(53, 4),
                     filler38                    |-> Placed(57, 38),
                     endKeyword                  |-> Placed(95, 1) ],
         sent  |-> Placed(1, 95) ] >>

(* Lean Hog Real Time Price Index Message writes every byte where the model places it, and reads it from there *)
LayoutLeanHogRealTimePriceIndexMessage ==
    \A at \in DOMAIN LaidLeanHogRealTimePriceIndexMessage :
        LET laid == LaidLeanHogRealTimePriceIndexMessage[at]
            read == DecodeLeanHogRealTimePriceIndexMessage(laid.sent)
        IN  /\ EncodeLeanHogRealTimePriceIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lean Hog Closing Price Index Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLeanHogClosingPriceIndexMessage ==
    << [ value |-> [ announcementDatePreviousDay |-> Placed(1, 8),
                     announcementDateToday       |-> Placed(9, 8),
                     noOfWholesaleMarketCounted  |-> Placed(17, 2),
                     noOfHogsTraded              |-> Placed(19, 5),
                     totalWeightOfHogsTraded     |-> Placed(24, 10),
                     sumOfTradingValue           |-> Placed(34, 15),
                     leanHogOpeningPrice         |-> Placed(49, 4),
                     highestPrice                |-> Placed(53, 4),
                     lowestPrice                 |-> Placed(57, 4),
                     leanHogClosingPrice         |-> Placed(61, 4),
                     filler30                    |-> Placed(65, 30),
                     endKeyword                  |-> Placed(95, 1) ],
         sent  |-> Placed(1, 95) ] >>

(* Lean Hog Closing Price Index Message writes every byte where the model places it, and reads it from there *)
LayoutLeanHogClosingPriceIndexMessage ==
    \A at \in DOMAIN LaidLeanHogClosingPriceIndexMessage :
        LET laid == LaidLeanHogClosingPriceIndexMessage[at]
            read == DecodeLeanHogClosingPriceIndexMessage(laid.sent)
        IN  /\ EncodeLeanHogClosingPriceIndexMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lean Hog Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLeanHogMessage ==
    << [ value |-> [ leanHogPayload |-> [tag |-> LeanHogRepresentativePriceIndexMessageCode, body |-> LaidLeanHogRepresentativePriceIndexMessage[1].value] ],
         sent  |-> <<68>> \o LaidLeanHogRepresentativePriceIndexMessage[1].sent ],
       [ value |-> [ leanHogPayload |-> [tag |-> LeanHogRealTimePriceIndexMessageCode, body |-> LaidLeanHogRealTimePriceIndexMessage[1].value] ],
         sent  |-> <<76>> \o LaidLeanHogRealTimePriceIndexMessage[1].sent ],
       [ value |-> [ leanHogPayload |-> [tag |-> LeanHogClosingPriceIndexMessageCode, body |-> LaidLeanHogClosingPriceIndexMessage[1].value] ],
         sent  |-> <<69>> \o LaidLeanHogClosingPriceIndexMessage[1].sent ] >>

(* Lean Hog Message writes every byte where the model places it, and reads it from there *)
LayoutLeanHogMessage ==
    \A at \in DOMAIN LaidLeanHogMessage :
        LET laid == LaidLeanHogMessage[at]
            read == DecodeLeanHogMessage(laid.sent)
        IN  /\ EncodeLeanHogMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Spot Market Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommoditySpotMarketMessage ==
    << [ value |-> [ transmissionDate          |-> Placed(1, 8),
                     transmissionTime          |-> Placed(9, 6),
                     baseCurrencyIsoCode       |-> Placed(15, 3),
                     smbsAskQuote              |-> Placed(18, 6),
                     smbsBidQuote              |-> Placed(24, 6),
                     smbsClosingPriceForTheDay |-> Placed(30, 6),
                     smbsOpeningPrice          |-> Placed(36, 6),
                     smbsLowPrice              |-> Placed(42, 6),
                     smbsHighPrice             |-> Placed(48, 6),
                     smbsClearingPrice         |-> Placed(54, 6),
                     smbsTradingTime           |-> Placed(60, 6),
                     endKeyword                |-> Placed(66, 1) ],
         sent  |-> Placed(1, 66) ] >>

(* Commodity Spot Market Message writes every byte where the model places it, and reads it from there *)
LayoutCommoditySpotMarketMessage ==
    \A at \in DOMAIN LaidCommoditySpotMarketMessage :
        LET laid == LaidCommoditySpotMarketMessage[at]
            read == DecodeCommoditySpotMarketMessage(laid.sent)
        IN  /\ EncodeCommoditySpotMarketMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Hourly Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdHourlyStatusMessage ==
    << [ value |-> [ tradingDate      |-> Placed(1, 8),
                     tradingTimeRange |-> Placed(9, 9),
                     smbsLowPrice     |-> Placed(18, 6),
                     smbsHighPrice    |-> Placed(24, 6),
                     volumeSp         |-> Placed(30, 6),
                     filler35         |-> Placed(36, 35),
                     endKeyword       |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Hourly Status Message writes every byte where the model places it, and reads it from there *)
LayoutUsdHourlyStatusMessage ==
    \A at \in DOMAIN LaidUsdHourlyStatusMessage :
        LET laid == LaidUsdHourlyStatusMessage[at]
            read == DecodeUsdHourlyStatusMessage(laid.sent)
        IN  /\ EncodeUsdHourlyStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Hourly Status 1530 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdHourlyStatus1530Message ==
    << [ value |-> [ tradingDate      |-> Placed(1, 8),
                     tradingTimeRange |-> Placed(9, 9),
                     smbsLowPrice     |-> Placed(18, 6),
                     smbsHighPrice    |-> Placed(24, 6),
                     volumeSp         |-> Placed(30, 6),
                     filler35         |-> Placed(36, 35),
                     endKeyword       |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Hourly Status 1530 Message writes every byte where the model places it, and reads it from there *)
LayoutUsdHourlyStatus1530Message ==
    \A at \in DOMAIN LaidUsdHourlyStatus1530Message :
        LET laid == LaidUsdHourlyStatus1530Message[at]
            read == DecodeUsdHourlyStatus1530Message(laid.sent)
        IN  /\ EncodeUsdHourlyStatus1530Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Daily Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdDailyPriceMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     smbsLowPrice               |-> Placed(19, 6),
                     smbsHighPrice              |-> Placed(25, 6),
                     smbsOpeningPrice           |-> Placed(31, 6),
                     closeRate                  |-> Placed(37, 6),
                     filler28                   |-> Placed(43, 28),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Daily Price Message writes every byte where the model places it, and reads it from there *)
LayoutUsdDailyPriceMessage ==
    \A at \in DOMAIN LaidUsdDailyPriceMessage :
        LET laid == LaidUsdDailyPriceMessage[at]
            read == DecodeUsdDailyPriceMessage(laid.sent)
        IN  /\ EncodeUsdDailyPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Daily Price 1530 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdDailyPrice1530Message ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     smbsLowPrice               |-> Placed(19, 6),
                     smbsHighPrice              |-> Placed(25, 6),
                     smbsOpeningPrice           |-> Placed(31, 6),
                     rateAt1530                 |-> Placed(37, 6),
                     filler28                   |-> Placed(43, 28),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Daily Price 1530 Message writes every byte where the model places it, and reads it from there *)
LayoutUsdDailyPrice1530Message ==
    \A at \in DOMAIN LaidUsdDailyPrice1530Message :
        LET laid == LaidUsdDailyPrice1530Message[at]
            read == DecodeUsdDailyPrice1530Message(laid.sent)
        IN  /\ EncodeUsdDailyPrice1530Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Daily Average Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdDailyAverageMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     volumeSp                   |-> Placed(19, 6),
                     averageRate                |-> Placed(25, 7),
                     mar                        |-> Placed(32, 6),
                     filler33                   |-> Placed(38, 33),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Daily Average Message writes every byte where the model places it, and reads it from there *)
LayoutUsdDailyAverageMessage ==
    \A at \in DOMAIN LaidUsdDailyAverageMessage :
        LET laid == LaidUsdDailyAverageMessage[at]
            read == DecodeUsdDailyAverageMessage(laid.sent)
        IN  /\ EncodeUsdDailyAverageMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Daily Average 1530 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdDailyAverage1530Message ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     volumeSp                   |-> Placed(19, 6),
                     averageRate                |-> Placed(25, 7),
                     mar                        |-> Placed(32, 6),
                     filler33                   |-> Placed(38, 33),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Daily Average 1530 Message writes every byte where the model places it, and reads it from there *)
LayoutUsdDailyAverage1530Message ==
    \A at \in DOMAIN LaidUsdDailyAverage1530Message :
        LET laid == LaidUsdDailyAverage1530Message[at]
            read == DecodeUsdDailyAverage1530Message(laid.sent)
        IN  /\ EncodeUsdDailyAverage1530Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Rate Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossRateMessage ==
    << [ value |-> [ announcedDate   |-> Placed(1, 8),
                     currencyIsoCode |-> Placed(9, 3),
                     crossRate       |-> Placed(12, 10),
                     exchangeRate    |-> Placed(22, 7),
                     filler42        |-> Placed(29, 42),
                     endKeyword      |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Cross Rate Message writes every byte where the model places it, and reads it from there *)
LayoutCrossRateMessage ==
    \A at \in DOMAIN LaidCrossRateMessage :
        LET laid == LaidCrossRateMessage[at]
            read == DecodeCrossRateMessage(laid.sent)
        IN  /\ EncodeCrossRateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Daily Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapDailyMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     swapLowRate                |-> Placed(19, 5),
                     swapHighRate               |-> Placed(24, 5),
                     swapOpenRate               |-> Placed(29, 5),
                     swapCloseRate              |-> Placed(34, 5),
                     swapAverageRate            |-> Placed(39, 5),
                     swapVolume                 |-> Placed(44, 6),
                     filler21                   |-> Placed(50, 21),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Swap Daily Message writes every byte where the model places it, and reads it from there *)
LayoutSwapDailyMessage ==
    \A at \in DOMAIN LaidSwapDailyMessage :
        LET laid == LaidSwapDailyMessage[at]
            read == DecodeSwapDailyMessage(laid.sent)
        IN  /\ EncodeSwapDailyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Forward Rate laid out: what each field holds, and the bytes the model sends it as *)
LaidForwardRate ==
    << [ value |-> [ maturityTypeCode |-> Placed(1, 2),
                     exchangeRate     |-> Placed(3, 7) ],
         sent  |-> Placed(1, 9) ] >>

(* Forward Rate writes every byte where the model places it, and reads it from there *)
LayoutForwardRate ==
    \A at \in DOMAIN LaidForwardRate :
        LET laid == LaidForwardRate[at]
            read == DecodeForwardRate(laid.sent)
        IN  /\ EncodeForwardRate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Forward Rate Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForwardRateMessage ==
    << [ value |-> [ announcedDate |-> Placed(1, 8),
                     forwardRate   |-> <<LaidForwardRate[1].value, LaidForwardRate[1].value, LaidForwardRate[1].value, LaidForwardRate[1].value>>,
                     filler26      |-> Placed(45, 26),
                     endKeyword    |-> Placed(71, 1) ],
         sent  |-> Placed(1, 8) \o LaidForwardRate[1].sent \o LaidForwardRate[1].sent \o LaidForwardRate[1].sent \o LaidForwardRate[1].sent \o Placed(45, 27) ] >>

(* Forward Rate Message writes every byte where the model places it, and reads it from there *)
LayoutForwardRateMessage ==
    \A at \in DOMAIN LaidForwardRateMessage :
        LET laid == LaidForwardRateMessage[at]
            read == DecodeForwardRateMessage(laid.sent)
        IN  /\ EncodeForwardRateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Forward Rate laid out: what each field holds, and the bytes the model sends it as *)
LaidForwardRate2 ==
    << [ value |-> [ maturityTypeCode |-> Placed(1, 2),
                     exchangeRate     |-> Placed(3, 7) ],
         sent  |-> Placed(1, 9) ] >>

(* Forward Rate writes every byte where the model places it, and reads it from there *)
LayoutForwardRate2 ==
    \A at \in DOMAIN LaidForwardRate2 :
        LET laid == LaidForwardRate2[at]
            read == DecodeForwardRate2(laid.sent)
        IN  /\ EncodeForwardRate2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Forward Rate Swap Point Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForwardRateSwapPointMessage ==
    << [ value |-> [ announcedDate |-> Placed(1, 8),
                     forwardRate   |-> <<LaidForwardRate2[1].value, LaidForwardRate2[1].value, LaidForwardRate2[1].value, LaidForwardRate2[1].value>>,
                     filler26      |-> Placed(45, 26),
                     endKeyword    |-> Placed(71, 1) ],
         sent  |-> Placed(1, 8) \o LaidForwardRate2[1].sent \o LaidForwardRate2[1].sent \o LaidForwardRate2[1].sent \o LaidForwardRate2[1].sent \o Placed(45, 27) ] >>

(* Forward Rate Swap Point Message writes every byte where the model places it, and reads it from there *)
LayoutForwardRateSwapPointMessage ==
    \A at \in DOMAIN LaidForwardRateSwapPointMessage :
        LET laid == LaidForwardRateSwapPointMessage[at]
            read == DecodeForwardRateSwapPointMessage(laid.sent)
        IN  /\ EncodeForwardRateSwapPointMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Monthly Average Rate Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMonthlyAverageRateMessage ==
    << [ value |-> [ announcedDate    |-> Placed(1, 8),
                     baseYearAndMonth |-> Placed(9, 7),
                     exchangeRate     |-> Placed(16, 7),
                     filler48         |-> Placed(23, 48),
                     endKeyword       |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Monthly Average Rate Message writes every byte where the model places it, and reads it from there *)
LayoutMonthlyAverageRateMessage ==
    \A at \in DOMAIN LaidMonthlyAverageRateMessage :
        LET laid == LaidMonthlyAverageRateMessage[at]
            read == DecodeMonthlyAverageRateMessage(laid.sent)
        IN  /\ EncodeMonthlyAverageRateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreign Currency Daily Price Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignCurrencyDailyPriceMessage ==
    << [ value |-> [ tradingDate              |-> Placed(1, 8),
                     currencyIsoCode          |-> Placed(9, 3),
                     openRate                 |-> Placed(12, 8),
                     highRate                 |-> Placed(20, 8),
                     lowRate                  |-> Placed(28, 8),
                     foreignCurrencyCloseRate |-> Placed(36, 8),
                     filler27                 |-> Placed(44, 27),
                     endKeyword               |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Foreign Currency Daily Price Message writes every byte where the model places it, and reads it from there *)
LayoutForeignCurrencyDailyPriceMessage ==
    \A at \in DOMAIN LaidForeignCurrencyDailyPriceMessage :
        LET laid == LaidForeignCurrencyDailyPriceMessage[at]
            read == DecodeForeignCurrencyDailyPriceMessage(laid.sent)
        IN  /\ EncodeForeignCurrencyDailyPriceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreign Currency Daily Average Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignCurrencyDailyAverageMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     currencyIsoCode            |-> Placed(9, 3),
                     foreignCurrencyAverageRate |-> Placed(12, 7),
                     onVolume                   |-> Placed(19, 7),
                     totalVolume                |-> Placed(26, 7),
                     libor                      |-> Placed(33, 7),
                     sibor                      |-> Placed(40, 7),
                     filler24                   |-> Placed(47, 24),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Foreign Currency Daily Average Message writes every byte where the model places it, and reads it from there *)
LayoutForeignCurrencyDailyAverageMessage ==
    \A at \in DOMAIN LaidForeignCurrencyDailyAverageMessage :
        LET laid == LaidForeignCurrencyDailyAverageMessage[at]
            read == DecodeForeignCurrencyDailyAverageMessage(laid.sent)
        IN  /\ EncodeForeignCurrencyDailyAverageMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Spot Batch Final Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommoditySpotBatchFinalMessage ==
    << [ value |-> [ finalRecordFill |-> Placed(1, 70),
                     endKeyword      |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Commodity Spot Batch Final Message writes every byte where the model places it, and reads it from there *)
LayoutCommoditySpotBatchFinalMessage ==
    \A at \in DOMAIN LaidCommoditySpotBatchFinalMessage :
        LET laid == LaidCommoditySpotBatchFinalMessage[at]
            read == DecodeCommoditySpotBatchFinalMessage(laid.sent)
        IN  /\ EncodeCommoditySpotBatchFinalMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Spot Batch Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommoditySpotBatchMessage ==
    << [ value |-> [ commoditySpotBatchPayload |-> [tag |-> UsdHourlyStatusMessageCode, body |-> LaidUsdHourlyStatusMessage[1].value] ],
         sent  |-> <<70, 66, 66, 49>> \o LaidUsdHourlyStatusMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> UsdHourlyStatus1530MessageCode, body |-> LaidUsdHourlyStatus1530Message[1].value] ],
         sent  |-> <<70, 66, 66, 50>> \o LaidUsdHourlyStatus1530Message[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> UsdDailyPriceMessageCode, body |-> LaidUsdDailyPriceMessage[1].value] ],
         sent  |-> <<70, 66, 67, 49>> \o LaidUsdDailyPriceMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> UsdDailyPrice1530MessageCode, body |-> LaidUsdDailyPrice1530Message[1].value] ],
         sent  |-> <<70, 66, 67, 52>> \o LaidUsdDailyPrice1530Message[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> UsdDailyAverageMessageCode, body |-> LaidUsdDailyAverageMessage[1].value] ],
         sent  |-> <<70, 66, 67, 50>> \o LaidUsdDailyAverageMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> UsdDailyAverage1530MessageCode, body |-> LaidUsdDailyAverage1530Message[1].value] ],
         sent  |-> <<70, 66, 67, 53>> \o LaidUsdDailyAverage1530Message[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> CrossRateMessageCode, body |-> LaidCrossRateMessage[1].value] ],
         sent  |-> <<70, 66, 68, 49>> \o LaidCrossRateMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> SwapDailyMessageCode, body |-> LaidSwapDailyMessage[1].value] ],
         sent  |-> <<70, 66, 69, 49>> \o LaidSwapDailyMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> ForwardRateMessageCode, body |-> LaidForwardRateMessage[1].value] ],
         sent  |-> <<70, 66, 70, 49>> \o LaidForwardRateMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> ForwardRateSwapPointMessageCode, body |-> LaidForwardRateSwapPointMessage[1].value] ],
         sent  |-> <<70, 66, 70, 50>> \o LaidForwardRateSwapPointMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> MonthlyAverageRateMessageCode, body |-> LaidMonthlyAverageRateMessage[1].value] ],
         sent  |-> <<70, 66, 71, 49>> \o LaidMonthlyAverageRateMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> ForeignCurrencyDailyPriceMessageCode, body |-> LaidForeignCurrencyDailyPriceMessage[1].value] ],
         sent  |-> <<67, 66, 65, 49>> \o LaidForeignCurrencyDailyPriceMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> ForeignCurrencyDailyAverageMessageCode, body |-> LaidForeignCurrencyDailyAverageMessage[1].value] ],
         sent  |-> <<67, 66, 65, 50>> \o LaidForeignCurrencyDailyAverageMessage[1].sent ],
       [ value |-> [ commoditySpotBatchPayload |-> [tag |-> CommoditySpotBatchFinalMessageCode, body |-> LaidCommoditySpotBatchFinalMessage[1].value] ],
         sent  |-> <<57, 57, 57, 57>> \o LaidCommoditySpotBatchFinalMessage[1].sent ] >>

(* Commodity Spot Batch Message writes every byte where the model places it, and reads it from there *)
LayoutCommoditySpotBatchMessage ==
    \A at \in DOMAIN LaidCommoditySpotBatchMessage :
        LET laid == LaidCommoditySpotBatchMessage[at]
            read == DecodeCommoditySpotBatchMessage(laid.sent)
        IN  /\ EncodeCommoditySpotBatchMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Hourly Status Real Time Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdHourlyStatusRealTimeMessage ==
    << [ value |-> [ tradingDate      |-> Placed(1, 8),
                     tradingTimeRange |-> Placed(9, 9),
                     smbsLowPrice     |-> Placed(18, 6),
                     smbsHighPrice    |-> Placed(24, 6),
                     filler41         |-> Placed(30, 41),
                     endKeyword       |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Hourly Status Real Time Message writes every byte where the model places it, and reads it from there *)
LayoutUsdHourlyStatusRealTimeMessage ==
    \A at \in DOMAIN LaidUsdHourlyStatusRealTimeMessage :
        LET laid == LaidUsdHourlyStatusRealTimeMessage[at]
            read == DecodeUsdHourlyStatusRealTimeMessage(laid.sent)
        IN  /\ EncodeUsdHourlyStatusRealTimeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Order Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdOrderStatusMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     bidBest                    |-> Placed(19, 6),
                     offerBest                  |-> Placed(25, 6),
                     bidVolume                  |-> Placed(31, 6),
                     offerVolume                |-> Placed(37, 6),
                     previousRate               |-> Placed(43, 6),
                     updateTime                 |-> Placed(49, 6),
                     filler16                   |-> Placed(55, 16),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Order Status Message writes every byte where the model places it, and reads it from there *)
LayoutUsdOrderStatusMessage ==
    \A at \in DOMAIN LaidUsdOrderStatusMessage :
        LET laid == LaidUsdOrderStatusMessage[at]
            read == DecodeUsdOrderStatusMessage(laid.sent)
        IN  /\ EncodeUsdOrderStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Trade Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdTradeStatusMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     smbsLowPrice               |-> Placed(19, 6),
                     smbsHighPrice              |-> Placed(25, 6),
                     smbsOpeningPrice           |-> Placed(31, 6),
                     closeRate                  |-> Placed(37, 6),
                     executionTime              |-> Placed(43, 6),
                     filler22                   |-> Placed(49, 22),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Trade Status Message writes every byte where the model places it, and reads it from there *)
LayoutUsdTradeStatusMessage ==
    \A at \in DOMAIN LaidUsdTradeStatusMessage :
        LET laid == LaidUsdTradeStatusMessage[at]
            read == DecodeUsdTradeStatusMessage(laid.sent)
        IN  /\ EncodeUsdTradeStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Order Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapOrderStatusMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     swapBidBest                |-> Placed(19, 5),
                     swapOfferBest              |-> Placed(24, 5),
                     swapBidVolume              |-> Placed(29, 6),
                     swapOfferVolume            |-> Placed(35, 6),
                     swapPrevRate               |-> Placed(41, 5),
                     filler25                   |-> Placed(46, 25),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Swap Order Status Message writes every byte where the model places it, and reads it from there *)
LayoutSwapOrderStatusMessage ==
    \A at \in DOMAIN LaidSwapOrderStatusMessage :
        LET laid == LaidSwapOrderStatusMessage[at]
            read == DecodeSwapOrderStatusMessage(laid.sent)
        IN  /\ EncodeSwapOrderStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Order Status 0200 Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapOrderStatus0200Message ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     smbsSwapBestOfferAmt       |-> Placed(19, 5),
                     smbsSwapBestBidAmt         |-> Placed(24, 5),
                     smbsSwapBestOfferVol       |-> Placed(29, 6),
                     smbsSwapBestBidVol         |-> Placed(35, 6),
                     smbsSwapPreviousRate       |-> Placed(41, 5),
                     orderTime                  |-> Placed(46, 6),
                     filler19                   |-> Placed(52, 19),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Swap Order Status 0200 Message writes every byte where the model places it, and reads it from there *)
LayoutSwapOrderStatus0200Message ==
    \A at \in DOMAIN LaidSwapOrderStatus0200Message :
        LET laid == LaidSwapOrderStatus0200Message[at]
            read == DecodeSwapOrderStatus0200Message(laid.sent)
        IN  /\ EncodeSwapOrderStatus0200Message(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Trade Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapTradeStatusMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     swapLowRate                |-> Placed(19, 5),
                     swapHighRate               |-> Placed(24, 5),
                     swapOpenRate               |-> Placed(29, 5),
                     swapCloseRate              |-> Placed(34, 5),
                     filler32                   |-> Placed(39, 32),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Swap Trade Status Message writes every byte where the model places it, and reads it from there *)
LayoutSwapTradeStatusMessage ==
    \A at \in DOMAIN LaidSwapTradeStatusMessage :
        LET laid == LaidSwapTradeStatusMessage[at]
            read == DecodeSwapTradeStatusMessage(laid.sent)
        IN  /\ EncodeSwapTradeStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Hourly Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdHourlyQuoteMessage ==
    << [ value |-> [ tradingDate      |-> Placed(1, 8),
                     tradingTimeShort |-> Placed(9, 4),
                     smbsAskQuote     |-> Placed(13, 6),
                     smbsBidQuote     |-> Placed(19, 6),
                     filler46         |-> Placed(25, 46),
                     endKeyword       |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Hourly Quote Message writes every byte where the model places it, and reads it from there *)
LayoutUsdHourlyQuoteMessage ==
    \A at \in DOMAIN LaidUsdHourlyQuoteMessage :
        LET laid == LaidUsdHourlyQuoteMessage[at]
            read == DecodeUsdHourlyQuoteMessage(laid.sent)
        IN  /\ EncodeUsdHourlyQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Foreign Currency Order Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidForeignCurrencyOrderStatusMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     currencyIsoCode            |-> Placed(9, 3),
                     maturityTypeCode           |-> Placed(12, 2),
                     bidRate                    |-> Placed(14, 8),
                     offerRate                  |-> Placed(22, 8),
                     foreignCurrencyBidVolume   |-> Placed(30, 7),
                     foreignCurrencyOfferVolume |-> Placed(37, 7),
                     filler27                   |-> Placed(44, 27),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Foreign Currency Order Status Message writes every byte where the model places it, and reads it from there *)
LayoutForeignCurrencyOrderStatusMessage ==
    \A at \in DOMAIN LaidForeignCurrencyOrderStatusMessage :
        LET laid == LaidForeignCurrencyOrderStatusMessage[at]
            read == DecodeForeignCurrencyOrderStatusMessage(laid.sent)
        IN  /\ EncodeForeignCurrencyOrderStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Customer Rate Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdCustomerRateMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     nameOfBank                 |-> Placed(19, 10),
                     offerBest                  |-> Placed(29, 6),
                     bidBest                    |-> Placed(35, 6),
                     smbsLowPrice               |-> Placed(41, 6),
                     smbsHighPrice              |-> Placed(47, 6),
                     smbsOpeningPrice           |-> Placed(53, 6),
                     mar                        |-> Placed(59, 6),
                     updateTime                 |-> Placed(65, 6),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Customer Rate Message writes every byte where the model places it, and reads it from there *)
LayoutUsdCustomerRateMessage ==
    \A at \in DOMAIN LaidUsdCustomerRateMessage :
        LET laid == LaidUsdCustomerRateMessage[at]
            read == DecodeUsdCustomerRateMessage(laid.sent)
        IN  /\ EncodeUsdCustomerRateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Interbank Clearing Rate Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdInterbankClearingRateMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     tradingTimeShort           |-> Placed(19, 4),
                     smbsClearingPrice          |-> Placed(23, 6),
                     filler42                   |-> Placed(29, 42),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Interbank Clearing Rate Message writes every byte where the model places it, and reads it from there *)
LayoutUsdInterbankClearingRateMessage ==
    \A at \in DOMAIN LaidUsdInterbankClearingRateMessage :
        LET laid == LaidUsdInterbankClearingRateMessage[at]
            read == DecodeUsdInterbankClearingRateMessage(laid.sent)
        IN  /\ EncodeUsdInterbankClearingRateMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cnh Trade Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCnhTradeStatusMessage ==
    << [ value |-> [ tradingDate                |-> Placed(1, 8),
                     maturityTypeCode           |-> Placed(9, 2),
                     maturityDateSettlementDate |-> Placed(11, 8),
                     cnhLowRate                 |-> Placed(19, 6),
                     cnhHighRate                |-> Placed(25, 6),
                     cnhOpenRate                |-> Placed(31, 6),
                     cnhCloseRate               |-> Placed(37, 6),
                     tradingTimeSpot            |-> Placed(43, 6),
                     filler22                   |-> Placed(49, 22),
                     endKeyword                 |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Cnh Trade Status Message writes every byte where the model places it, and reads it from there *)
LayoutCnhTradeStatusMessage ==
    \A at \in DOMAIN LaidCnhTradeStatusMessage :
        LET laid == LaidCnhTradeStatusMessage[at]
            read == DecodeCnhTradeStatusMessage(laid.sent)
        IN  /\ EncodeCnhTradeStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Usd Time Weighted Average Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUsdTimeWeightedAverageMessage ==
    << [ value |-> [ tradingDate     |-> Placed(1, 8),
                     smbsQuoteTime   |-> Placed(9, 4),
                     weightedAverage |-> Placed(13, 7),
                     filler51        |-> Placed(20, 51),
                     endKeyword      |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Usd Time Weighted Average Message writes every byte where the model places it, and reads it from there *)
LayoutUsdTimeWeightedAverageMessage ==
    \A at \in DOMAIN LaidUsdTimeWeightedAverageMessage :
        LET laid == LaidUsdTimeWeightedAverageMessage[at]
            read == DecodeUsdTimeWeightedAverageMessage(laid.sent)
        IN  /\ EncodeUsdTimeWeightedAverageMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Spot Real Time Final Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommoditySpotRealTimeFinalMessage ==
    << [ value |-> [ finalRecordFill |-> Placed(1, 70),
                     endKeyword      |-> Placed(71, 1) ],
         sent  |-> Placed(1, 71) ] >>

(* Commodity Spot Real Time Final Message writes every byte where the model places it, and reads it from there *)
LayoutCommoditySpotRealTimeFinalMessage ==
    \A at \in DOMAIN LaidCommoditySpotRealTimeFinalMessage :
        LET laid == LaidCommoditySpotRealTimeFinalMessage[at]
            read == DecodeCommoditySpotRealTimeFinalMessage(laid.sent)
        IN  /\ EncodeCommoditySpotRealTimeFinalMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Commodity Spot Real Time Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCommoditySpotRealTimeMessage ==
    << [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> UsdHourlyStatusRealTimeMessageCode, body |-> LaidUsdHourlyStatusRealTimeMessage[1].value] ],
         sent  |-> <<70, 79, 67, 49>> \o LaidUsdHourlyStatusRealTimeMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> UsdOrderStatusMessageCode, body |-> LaidUsdOrderStatusMessage[1].value] ],
         sent  |-> <<70, 79, 68, 49>> \o LaidUsdOrderStatusMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> UsdTradeStatusMessageCode, body |-> LaidUsdTradeStatusMessage[1].value] ],
         sent  |-> <<70, 79, 69, 49>> \o LaidUsdTradeStatusMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> SwapOrderStatusMessageCode, body |-> LaidSwapOrderStatusMessage[1].value] ],
         sent  |-> <<70, 79, 70, 49>> \o LaidSwapOrderStatusMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> SwapOrderStatus0200MessageCode, body |-> LaidSwapOrderStatus0200Message[1].value] ],
         sent  |-> <<70, 79, 70, 50>> \o LaidSwapOrderStatus0200Message[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> SwapTradeStatusMessageCode, body |-> LaidSwapTradeStatusMessage[1].value] ],
         sent  |-> <<70, 79, 71, 49>> \o LaidSwapTradeStatusMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> UsdHourlyQuoteMessageCode, body |-> LaidUsdHourlyQuoteMessage[1].value] ],
         sent  |-> <<70, 79, 81, 49>> \o LaidUsdHourlyQuoteMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> ForeignCurrencyOrderStatusMessageCode, body |-> LaidForeignCurrencyOrderStatusMessage[1].value] ],
         sent  |-> <<67, 79, 65, 49>> \o LaidForeignCurrencyOrderStatusMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> UsdCustomerRateMessageCode, body |-> LaidUsdCustomerRateMessage[1].value] ],
         sent  |-> <<85, 79, 68, 49>> \o LaidUsdCustomerRateMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> UsdInterbankClearingRateMessageCode, body |-> LaidUsdInterbankClearingRateMessage[1].value] ],
         sent  |-> <<85, 79, 69, 49>> \o LaidUsdInterbankClearingRateMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> CnhTradeStatusMessageCode, body |-> LaidCnhTradeStatusMessage[1].value] ],
         sent  |-> <<72, 79, 69, 49>> \o LaidCnhTradeStatusMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> UsdTimeWeightedAverageMessageCode, body |-> LaidUsdTimeWeightedAverageMessage[1].value] ],
         sent  |-> <<70, 79, 84, 49>> \o LaidUsdTimeWeightedAverageMessage[1].sent ],
       [ value |-> [ commoditySpotRealTimePayload |-> [tag |-> CommoditySpotRealTimeFinalMessageCode, body |-> LaidCommoditySpotRealTimeFinalMessage[1].value] ],
         sent  |-> <<57, 57, 57, 57>> \o LaidCommoditySpotRealTimeFinalMessage[1].sent ] >>

(* Commodity Spot Real Time Message writes every byte where the model places it, and reads it from there *)
LayoutCommoditySpotRealTimeMessage ==
    \A at \in DOMAIN LaidCommoditySpotRealTimeMessage :
        LET laid == LaidCommoditySpotRealTimeMessage[at]
            read == DecodeCommoditySpotRealTimeMessage(laid.sent)
        IN  /\ EncodeCommoditySpotRealTimeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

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

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ payload |-> [tag |-> KOtcIssueClosingMessageCode, body |-> LaidKOtcIssueClosingMessage[1].value] ],
         sent  |-> <<65, 54, 48, 49, 51>> \o LaidKOtcIssueClosingMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KOtcMarketOperationMessageCode, body |-> LaidKOtcMarketOperationMessage[1].value] ],
         sent  |-> <<65, 55, 48, 49, 51>> \o LaidKOtcMarketOperationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KOtcMarketActionMessageCode, body |-> LaidKOtcMarketActionMessage[1].value] ],
         sent  |-> <<71, 53, 48, 49, 51>> \o LaidKOtcMarketActionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KOtcQuoteMessageCode, body |-> LaidKOtcQuoteMessage[1].value] ],
         sent  |-> <<65, 50, 48, 49, 51>> \o LaidKOtcQuoteMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KOtcOrderFilledMessageCode, body |-> LaidKOtcOrderFilledMessage[1].value] ],
         sent  |-> <<65, 51, 48, 49, 51>> \o LaidKOtcOrderFilledMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KOtcIssueBatchMessageCode, body |-> LaidKOtcIssueBatchMessage[1].value] ],
         sent  |-> <<65, 48, 48, 49, 51>> \o LaidKOtcIssueBatchMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KOtcPublicDisclosureBatchMessageCode, body |-> LaidKOtcPublicDisclosureBatchMessage[1].value] ],
         sent  |-> <<69, 57, 48, 49, 51>> \o LaidKOtcPublicDisclosureBatchMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KOtcPublicDisclosureMessageCode, body |-> LaidKOtcPublicDisclosureMessage[1].value] ],
         sent  |-> <<70, 48, 48, 49, 51>> \o LaidKOtcPublicDisclosureMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OtcBondTradedInfoMessageCode, body |-> LaidOtcBondTradedInfoMessage[1].value] ],
         sent  |-> <<74, 54, 48, 55, 55>> \o LaidOtcBondTradedInfoMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OtcBondTradesPerInstitutionMessageCode, body |-> LaidOtcBondTradesPerInstitutionMessage[1].value] ],
         sent  |-> <<74, 55, 48, 55, 55>> \o LaidOtcBondTradesPerInstitutionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OtcBondTypesPerInvestorMessageCode, body |-> LaidOtcBondTypesPerInvestorMessage[1].value] ],
         sent  |-> <<67, 49, 48, 55, 55>> \o LaidOtcBondTypesPerInvestorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KBondMessageCode, body |-> LaidKBondMessage[1].value] ],
         sent  |-> <<76, 57, 48, 55, 55>> \o LaidKBondMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> OtcBondFinalQuotesYieldMessageCode, body |-> LaidOtcBondFinalQuotesYieldMessage[1].value] ],
         sent  |-> <<74, 53, 48, 55, 55>> \o LaidOtcBondFinalQuotesYieldMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MkfIndexMessageCode, body |-> LaidMkfIndexMessage[1].value] ],
         sent  |-> <<69, 50, 48, 48, 48>> \o LaidMkfIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MkfIndexJpyMessageCode, body |-> LaidMkfIndexJpyMessage[1].value] ],
         sent  |-> <<79, 57, 48, 48, 48>> \o LaidMkfIndexJpyMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> WisefnIndexMessageCode, body |-> LaidWisefnIndexMessage[1].value] ],
         sent  |-> <<80, 51, 48, 48, 48>> \o LaidWisefnIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KisIndexMessageCode, body |-> LaidKisIndexMessage[1].value] ],
         sent  |-> <<66, 80, 48, 48, 48>> \o LaidKisIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> MkfBondIndexMessageCode, body |-> LaidMkfBondIndexMessage[1].value] ],
         sent  |-> <<75, 48, 48, 48, 48>> \o LaidMkfBondIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KisBondIndexMessageCode, body |-> LaidKisBondIndexMessage[1].value] ],
         sent  |-> <<76, 54, 48, 48, 48>> \o LaidKisBondIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KebiBondIndexMessageCode, body |-> LaidKebiBondIndexMessage[1].value] ],
         sent  |-> <<75, 54, 48, 48, 48>> \o LaidKebiBondIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> KabiBondIndexMessageCode, body |-> LaidKabiBondIndexMessage[1].value] ],
         sent  |-> <<81, 54, 48, 48, 48>> \o LaidKabiBondIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> NicepniBondIndexMessageCode, body |-> LaidNicepniBondIndexMessage[1].value] ],
         sent  |-> <<67, 69, 48, 48, 48>> \o LaidNicepniBondIndexMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DomesticEtfInavMessageCode, body |-> LaidDomesticEtfInavMessage[1].value] ],
         sent  |-> <<66, 86, 48, 51, 83>> \o LaidDomesticEtfInavMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> DomesticEtfEstimatedInavMessageCode, body |-> LaidDomesticEtfEstimatedInavMessage[1].value] ],
         sent  |-> <<66, 87, 48, 51, 83>> \o LaidDomesticEtfEstimatedInavMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> GlobalEtfInavMessageCode, body |-> LaidGlobalEtfInavMessage[1].value] ],
         sent  |-> <<76, 53, 48, 51, 83>> \o LaidGlobalEtfInavMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtfTrackingErrorMessageCode, body |-> LaidEtfTrackingErrorMessage[1].value] ],
         sent  |-> <<80, 54, 48, 51, 83>> \o LaidEtfTrackingErrorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> GlobalEtfTrackingErrorMessageCode, body |-> LaidGlobalEtfTrackingErrorMessage[1].value] ],
         sent  |-> <<80, 55, 48, 51, 83>> \o LaidGlobalEtfTrackingErrorMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtpPdfMessageCode, body |-> LaidEtpPdfMessage[1].value] ],
         sent  |-> <<70, 56, 48, 51, 83>> \o LaidEtpPdfMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtpOperatorInformationMessageCode, body |-> LaidEtpOperatorInformationMessage[1].value] ],
         sent  |-> <<77, 56, 48, 51, 83>> \o LaidEtpOperatorInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtpOperatorInformationMessageCode2, body |-> LaidEtpOperatorInformationMessage[1].value] ],
         sent  |-> <<77, 56, 48, 53, 83>> \o LaidEtpOperatorInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtpOperatorInformationMessageCode3, body |-> LaidEtpOperatorInformationMessage[1].value] ],
         sent  |-> <<77, 56, 48, 49, 81>> \o LaidEtpOperatorInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtpTransferAgentBatchMessageCode, body |-> LaidEtpTransferAgentBatchMessage[1].value] ],
         sent  |-> <<78, 56, 48, 51, 83>> \o LaidEtpTransferAgentBatchMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtpTransferAgentBatchMessageCode2, body |-> LaidEtpTransferAgentBatchMessage[1].value] ],
         sent  |-> <<78, 56, 48, 53, 83>> \o LaidEtpTransferAgentBatchMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtpTransferAgentBatchMessageCode3, body |-> LaidEtpTransferAgentBatchMessage[1].value] ],
         sent  |-> <<78, 56, 48, 49, 81>> \o LaidEtpTransferAgentBatchMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtfRiskAppraisementMessageCode, body |-> LaidEtfRiskAppraisementMessage[1].value] ],
         sent  |-> <<81, 52, 48, 51, 83>> \o LaidEtfRiskAppraisementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> SyntheticEtfConstituentsMessageCode, body |-> LaidSyntheticEtfConstituentsMessage[1].value] ],
         sent  |-> <<81, 53, 48, 51, 83>> \o LaidSyntheticEtfConstituentsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ElwInvestmentIndicatorSensitivityMessageCode, body |-> LaidElwInvestmentIndicatorSensitivityMessage[1].value] ],
         sent  |-> <<67, 55, 48, 50, 83>> \o LaidElwInvestmentIndicatorSensitivityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ElwLpQuotesImpliedVolatilityMessageCode, body |-> LaidElwLpQuotesImpliedVolatilityMessage[1].value] ],
         sent  |-> <<78, 51, 48, 50, 83>> \o LaidElwLpQuotesImpliedVolatilityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtnIivMessageCode, body |-> LaidEtnIivMessage[1].value] ],
         sent  |-> <<83, 51, 48, 52, 83>> \o LaidEtnIivMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtnDisparateRatioMessageCode, body |-> LaidEtnDisparateRatioMessage[1].value] ],
         sent  |-> <<88, 52, 48, 52, 83>> \o LaidEtnDisparateRatioMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtnTransferAgentBatchMessageCode, body |-> LaidEtnTransferAgentBatchMessage[1].value] ],
         sent  |-> <<83, 49, 48, 52, 83>> \o LaidEtnTransferAgentBatchMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> EtnIndexConstituentsMessageCode, body |-> LaidEtnIndexConstituentsMessage[1].value] ],
         sent  |-> <<83, 50, 48, 52, 83>> \o LaidEtnIndexConstituentsMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LoanTransactionAvailableQuantityMessageCode, body |-> LaidLoanTransactionAvailableQuantityMessage[1].value] ],
         sent  |-> <<67, 67, 48, 48, 48>> \o LaidLoanTransactionAvailableQuantityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerInvestmentInformationMessageCode, body |-> LaidForeignerInvestmentInformationMessage[1].value] ],
         sent  |-> <<70, 49, 48, 49, 83>> \o LaidForeignerInvestmentInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerInvestmentInformationMessageCode2, body |-> LaidForeignerInvestmentInformationMessage[1].value] ],
         sent  |-> <<70, 49, 48, 49, 81>> \o LaidForeignerInvestmentInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerInvestmentInformationMessageCode3, body |-> LaidForeignerInvestmentInformationMessage[1].value] ],
         sent  |-> <<70, 49, 48, 49, 88>> \o LaidForeignerInvestmentInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerInvestmentInformationMessageCode4, body |-> LaidForeignerInvestmentInformationMessage[1].value] ],
         sent  |-> <<70, 49, 48, 49, 51>> \o LaidForeignerInvestmentInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerInvestmentInformationMessageCode5, body |-> LaidForeignerInvestmentInformationMessage[1].value] ],
         sent  |-> <<70, 49, 48, 48, 66>> \o LaidForeignerInvestmentInformationMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerAvailableQuantityMessageCode, body |-> LaidForeignerAvailableQuantityMessage[1].value] ],
         sent  |-> <<70, 50, 48, 49, 83>> \o LaidForeignerAvailableQuantityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerAvailableQuantityMessageCode2, body |-> LaidForeignerAvailableQuantityMessage[1].value] ],
         sent  |-> <<70, 50, 48, 49, 81>> \o LaidForeignerAvailableQuantityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerAvailableQuantityMessageCode3, body |-> LaidForeignerAvailableQuantityMessage[1].value] ],
         sent  |-> <<70, 50, 48, 49, 88>> \o LaidForeignerAvailableQuantityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerAvailableQuantityMessageCode4, body |-> LaidForeignerAvailableQuantityMessage[1].value] ],
         sent  |-> <<70, 50, 48, 49, 51>> \o LaidForeignerAvailableQuantityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerAvailableQuantityMessageCode5, body |-> LaidForeignerAvailableQuantityMessage[1].value] ],
         sent  |-> <<70, 50, 48, 48, 66>> \o LaidForeignerAvailableQuantityMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerPreliminaryOrderMessageCode, body |-> LaidForeignerPreliminaryOrderMessage[1].value] ],
         sent  |-> <<70, 51, 48, 49, 83>> \o LaidForeignerPreliminaryOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerPreliminaryOrderMessageCode2, body |-> LaidForeignerPreliminaryOrderMessage[1].value] ],
         sent  |-> <<70, 51, 48, 49, 81>> \o LaidForeignerPreliminaryOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerPreliminaryOrderMessageCode3, body |-> LaidForeignerPreliminaryOrderMessage[1].value] ],
         sent  |-> <<70, 51, 48, 49, 88>> \o LaidForeignerPreliminaryOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerPreliminaryOrderMessageCode4, body |-> LaidForeignerPreliminaryOrderMessage[1].value] ],
         sent  |-> <<70, 51, 48, 49, 51>> \o LaidForeignerPreliminaryOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerPreliminaryOrderMessageCode5, body |-> LaidForeignerPreliminaryOrderMessage[1].value] ],
         sent  |-> <<70, 51, 48, 48, 66>> \o LaidForeignerPreliminaryOrderMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerConfirmedDataRetransmissionMessageCode, body |-> LaidForeignerConfirmedDataRetransmissionMessage[1].value] ],
         sent  |-> <<70, 52, 48, 49, 83>> \o LaidForeignerConfirmedDataRetransmissionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerConfirmedDataRetransmissionMessageCode2, body |-> LaidForeignerConfirmedDataRetransmissionMessage[1].value] ],
         sent  |-> <<70, 52, 48, 49, 81>> \o LaidForeignerConfirmedDataRetransmissionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerConfirmedDataRetransmissionMessageCode3, body |-> LaidForeignerConfirmedDataRetransmissionMessage[1].value] ],
         sent  |-> <<70, 52, 48, 49, 88>> \o LaidForeignerConfirmedDataRetransmissionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerConfirmedDataRetransmissionMessageCode4, body |-> LaidForeignerConfirmedDataRetransmissionMessage[1].value] ],
         sent  |-> <<70, 52, 48, 49, 51>> \o LaidForeignerConfirmedDataRetransmissionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerConfirmedDataRetransmissionMessageCode5, body |-> LaidForeignerConfirmedDataRetransmissionMessage[1].value] ],
         sent  |-> <<70, 52, 48, 48, 66>> \o LaidForeignerConfirmedDataRetransmissionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerLimitReductionMessageCode, body |-> LaidForeignerLimitReductionMessage[1].value] ],
         sent  |-> <<70, 53, 48, 49, 83>> \o LaidForeignerLimitReductionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerLimitReductionMessageCode2, body |-> LaidForeignerLimitReductionMessage[1].value] ],
         sent  |-> <<70, 53, 48, 49, 81>> \o LaidForeignerLimitReductionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerLimitReductionMessageCode3, body |-> LaidForeignerLimitReductionMessage[1].value] ],
         sent  |-> <<70, 53, 48, 49, 88>> \o LaidForeignerLimitReductionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerLimitReductionMessageCode4, body |-> LaidForeignerLimitReductionMessage[1].value] ],
         sent  |-> <<70, 53, 48, 49, 51>> \o LaidForeignerLimitReductionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerLimitReductionMessageCode5, body |-> LaidForeignerLimitReductionMessage[1].value] ],
         sent  |-> <<70, 53, 48, 48, 66>> \o LaidForeignerLimitReductionMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerTradingSettlementMessageCode, body |-> LaidForeignerTradingSettlementMessage[1].value] ],
         sent  |-> <<70, 54, 48, 49, 83>> \o LaidForeignerTradingSettlementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerTradingSettlementMessageCode2, body |-> LaidForeignerTradingSettlementMessage[1].value] ],
         sent  |-> <<70, 54, 48, 49, 81>> \o LaidForeignerTradingSettlementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> ForeignerTradingSettlementMessageCode3, body |-> LaidForeignerTradingSettlementMessage[1].value] ],
         sent  |-> <<70, 54, 48, 49, 88>> \o LaidForeignerTradingSettlementMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> BondIdbMessageCode, body |-> LaidBondIdbMessage[1].value] ],
         sent  |-> <<74, 56, 48, 55, 55>> \o LaidBondIdbMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> LeanHogMessageCode, body |-> LaidLeanHogMessage[1].value] ],
         sent  |-> <<72, 56, 48, 48, 48>> \o LaidLeanHogMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommoditySpotMarketMessageCode, body |-> LaidCommoditySpotMarketMessage[1].value] ],
         sent  |-> <<72, 57, 48, 54, 70>> \o LaidCommoditySpotMarketMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommoditySpotBatchMessageCode, body |-> LaidCommoditySpotBatchMessage[1].value] ],
         sent  |-> <<73, 48, 48, 54, 70>> \o LaidCommoditySpotBatchMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> CommoditySpotRealTimeMessageCode, body |-> LaidCommoditySpotRealTimeMessage[1].value] ],
         sent  |-> <<73, 49, 48, 54, 70>> \o LaidCommoditySpotRealTimeMessage[1].sent ],
       [ value |-> [ payload |-> [tag |-> PollingDataMessageCode, body |-> LaidPollingDataMessage[1].value] ],
         sent  |-> <<73, 50, 48, 48, 48>> \o LaidPollingDataMessage[1].sent ] >>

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

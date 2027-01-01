--------------------- MODULE Nasdaq_Uqdf_Output_v3_0_c ---------------------
(***************************************************************************)
(* National Association of Securities Dealers Automated Quotations         *)
(* (Nasdaq) Output v3.0.c                                                  *)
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
(* Note: a Message Count of 0 marks End Of Session and carries no Message. *)
(*                                                                         *)
(* Note: a Nbbo Appendage Indicator of any value but 50 or 51 carries none *)
(* of them.                                                                *)
(*                                                                         *)
(* Note: a Bolo Appendage Indicator of any value but 50 or 51 or 53        *)
(* carries none of them.                                                   *)
(*                                                                         *)
(* Note: a Odd Lot Attachment Type of any value but 50 or 51 or 53 carries *)
(* none of them.                                                           *)
(*                                                                         *)
(* Note: a Finra Adf Mpid Appendage Indicator of any value but 50 carries  *)
(* none of them.                                                           *)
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
(* National Bbo Appendage Short Form: 11 bytes                             *)
(***************************************************************************)

NationalBboAppendageShortForm ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceShort   : Sample(2),
      nationalBestBidSizeShort    : Sample(2),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceShort   : Sample(2),
      nationalBestAskSizeShort    : Sample(2) ]

EncodeNationalBboAppendageShortForm(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceShort
        \o message.nationalBestBidSizeShort
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceShort
        \o message.nationalBestAskSizeShort

DecodeNationalBboAppendageShortForm(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceShort == ReadBytes(nationalBestBidMarketCenter.rest, 2) IN IF ~nationalBestBidPriceShort.ok THEN Fail ELSE
    LET nationalBestBidSizeShort == ReadBytes(nationalBestBidPriceShort.rest, 2) IN IF ~nationalBestBidSizeShort.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSizeShort.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceShort == ReadBytes(nationalBestAskMarketCenter.rest, 2) IN IF ~nationalBestAskPriceShort.ok THEN Fail ELSE
    LET nationalBestAskSizeShort == ReadBytes(nationalBestAskPriceShort.rest, 2) IN IF ~nationalBestAskSizeShort.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceShort   |-> nationalBestBidPriceShort.value,
         nationalBestBidSizeShort    |-> nationalBestBidSizeShort.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceShort   |-> nationalBestAskPriceShort.value,
         nationalBestAskSizeShort    |-> nationalBestAskSizeShort.value ], nationalBestAskSizeShort.rest)

ZeroNationalBboAppendageShortForm ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceShort   |-> [i \in 1 .. 2 |-> 0],
      nationalBestBidSizeShort    |-> [i \in 1 .. 2 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceShort   |-> [i \in 1 .. 2 |-> 0],
      nationalBestAskSizeShort    |-> [i \in 1 .. 2 |-> 0] ]

(* National Bbo Appendage Short Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageShortForm ==
    { ZeroNationalBboAppendageShortForm }
        \cup { [ZeroNationalBboAppendageShortForm EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm EXCEPT !.nationalBestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm EXCEPT !.nationalBestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm EXCEPT !.nationalBestAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm EXCEPT !.nationalBestAskSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Bbo Appendage Long Form: 27 bytes                              *)
(***************************************************************************)

NationalBboAppendageLongForm ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceLong    : Sample(8),
      nationalBestBidSizeLong     : Sample(4),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceLong    : Sample(8),
      nationalBestAskSizeLong     : Sample(4) ]

EncodeNationalBboAppendageLongForm(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceLong
        \o message.nationalBestBidSizeLong
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceLong
        \o message.nationalBestAskSizeLong

DecodeNationalBboAppendageLongForm(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceLong == ReadBytes(nationalBestBidMarketCenter.rest, 8) IN IF ~nationalBestBidPriceLong.ok THEN Fail ELSE
    LET nationalBestBidSizeLong == ReadBytes(nationalBestBidPriceLong.rest, 4) IN IF ~nationalBestBidSizeLong.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSizeLong.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceLong == ReadBytes(nationalBestAskMarketCenter.rest, 8) IN IF ~nationalBestAskPriceLong.ok THEN Fail ELSE
    LET nationalBestAskSizeLong == ReadBytes(nationalBestAskPriceLong.rest, 4) IN IF ~nationalBestAskSizeLong.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceLong    |-> nationalBestBidPriceLong.value,
         nationalBestBidSizeLong     |-> nationalBestBidSizeLong.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceLong    |-> nationalBestAskPriceLong.value,
         nationalBestAskSizeLong     |-> nationalBestAskSizeLong.value ], nationalBestAskSizeLong.rest)

ZeroNationalBboAppendageLongForm ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestBidSizeLong     |-> [i \in 1 .. 4 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestAskSizeLong     |-> [i \in 1 .. 4 |-> 0] ]

(* National Bbo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageLongForm ==
    { ZeroNationalBboAppendageLongForm }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm EXCEPT !.nationalBestAskSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* What Nbbo Appendage Indicator decides is present                        *)
(***************************************************************************)

NationalBboAppendageShortFormCode == 50  \* "2"
NationalBboAppendageLongFormCode == 51  \* "3"
NbboAppendageIndicatorNoneCode == 0  \* 

NbboAppendageIndicatorChoice ==
    [ tag : {NationalBboAppendageShortFormCode}, body : NationalBboAppendageShortForm ]
        \cup [ tag : {NationalBboAppendageLongFormCode}, body : NationalBboAppendageLongForm ]
        \cup [ tag : {NbboAppendageIndicatorNoneCode}, body : {[empty |-> 0]} ]

EncodeNbboAppendageIndicatorChoice(message) ==
    CASE message.tag = NationalBboAppendageShortFormCode -> EncodeNationalBboAppendageShortForm(message.body)
      [] message.tag = NationalBboAppendageLongFormCode -> EncodeNationalBboAppendageLongForm(message.body)
      [] OTHER -> << >>

DecodeNbboAppendageIndicatorChoice(tag, bytes) ==
    LET read ==
            CASE tag = NationalBboAppendageShortFormCode -> DecodeNationalBboAppendageShortForm(bytes)
              [] tag = NationalBboAppendageLongFormCode -> DecodeNationalBboAppendageLongForm(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNbboAppendageIndicatorChoice == [tag |-> NationalBboAppendageShortFormCode, body |-> ZeroNationalBboAppendageShortForm]

(* Each Nbbo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedNbboAppendageIndicatorChoice ==
    { [tag |-> NationalBboAppendageShortFormCode, body |-> one] : one \in CheckedNationalBboAppendageShortForm }
        \cup { [tag |-> NationalBboAppendageLongFormCode, body |-> one] : one \in CheckedNationalBboAppendageLongForm }
        \cup { [tag |-> NbboAppendageIndicatorNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Utp Quote Short Form Message                                            *)
(***************************************************************************)

UtpQuoteShortFormMessage ==
    [ marketCenterOriginator       : Sample(1),
      subMarketCenterId            : Sample(1),
      sipTimestamp                 : Sample(8),
      timestamp1                   : Sample(8),
      participantToken             : Sample(8),
      symbolShort                  : Sample(5),
      bidPriceShort                : Sample(2),
      bidSizeShort                 : Sample(2),
      askPriceShort                : Sample(2),
      askSizeShort                 : Sample(2),
      quoteCondition               : Sample(1),
      sipGeneratedUpdateFlag       : Sample(1),
      luldBboIndicator             : Sample(1),
      retailInterestIndicator      : Sample(1),
      luldNationalBboIndicator     : Sample(1),
      nbboAppendageIndicatorChoice : NbboAppendageIndicatorChoice ]

EncodeUtpQuoteShortFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolShort
        \o message.bidPriceShort
        \o message.bidSizeShort
        \o message.askPriceShort
        \o message.askSizeShort
        \o message.quoteCondition
        \o message.sipGeneratedUpdateFlag
        \o message.luldBboIndicator
        \o message.retailInterestIndicator
        \o EncodeUIntBE(message.nbboAppendageIndicatorChoice.tag, 1)
        \o message.luldNationalBboIndicator
        \o EncodeNbboAppendageIndicatorChoice(message.nbboAppendageIndicatorChoice)

DecodeUtpQuoteShortFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolShort == ReadBytes(participantToken.rest, 5) IN IF ~symbolShort.ok THEN Fail ELSE
    LET bidPriceShort == ReadBytes(symbolShort.rest, 2) IN IF ~bidPriceShort.ok THEN Fail ELSE
    LET bidSizeShort == ReadBytes(bidPriceShort.rest, 2) IN IF ~bidSizeShort.ok THEN Fail ELSE
    LET askPriceShort == ReadBytes(bidSizeShort.rest, 2) IN IF ~askPriceShort.ok THEN Fail ELSE
    LET askSizeShort == ReadBytes(askPriceShort.rest, 2) IN IF ~askSizeShort.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(askSizeShort.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET sipGeneratedUpdateFlag == ReadBytes(quoteCondition.rest, 1) IN IF ~sipGeneratedUpdateFlag.ok THEN Fail ELSE
    LET luldBboIndicator == ReadBytes(sipGeneratedUpdateFlag.rest, 1) IN IF ~luldBboIndicator.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(luldBboIndicator.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET nbboAppendageIndicator == ReadUIntBE(retailInterestIndicator.rest, 1) IN IF ~nbboAppendageIndicator.ok THEN Fail ELSE
    LET luldNationalBboIndicator == ReadBytes(nbboAppendageIndicator.rest, 1) IN IF ~luldNationalBboIndicator.ok THEN Fail ELSE
    LET nbboAppendageIndicatorChoice == DecodeNbboAppendageIndicatorChoice(nbboAppendageIndicator.value, luldNationalBboIndicator.rest) IN IF ~nbboAppendageIndicatorChoice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator       |-> marketCenterOriginator.value,
         subMarketCenterId            |-> subMarketCenterId.value,
         sipTimestamp                 |-> sipTimestamp.value,
         timestamp1                   |-> timestamp1.value,
         participantToken             |-> participantToken.value,
         symbolShort                  |-> symbolShort.value,
         bidPriceShort                |-> bidPriceShort.value,
         bidSizeShort                 |-> bidSizeShort.value,
         askPriceShort                |-> askPriceShort.value,
         askSizeShort                 |-> askSizeShort.value,
         quoteCondition               |-> quoteCondition.value,
         sipGeneratedUpdateFlag       |-> sipGeneratedUpdateFlag.value,
         luldBboIndicator             |-> luldBboIndicator.value,
         retailInterestIndicator      |-> retailInterestIndicator.value,
         luldNationalBboIndicator     |-> luldNationalBboIndicator.value,
         nbboAppendageIndicatorChoice |-> nbboAppendageIndicatorChoice.value ], nbboAppendageIndicatorChoice.rest)

ZeroUtpQuoteShortFormMessage ==
    [ marketCenterOriginator       |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId            |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                 |-> [i \in 1 .. 8 |-> 0],
      timestamp1                   |-> [i \in 1 .. 8 |-> 0],
      participantToken             |-> [i \in 1 .. 8 |-> 0],
      symbolShort                  |-> [i \in 1 .. 5 |-> 0],
      bidPriceShort                |-> [i \in 1 .. 2 |-> 0],
      bidSizeShort                 |-> [i \in 1 .. 2 |-> 0],
      askPriceShort                |-> [i \in 1 .. 2 |-> 0],
      askSizeShort                 |-> [i \in 1 .. 2 |-> 0],
      quoteCondition               |-> [i \in 1 .. 1 |-> 0],
      sipGeneratedUpdateFlag       |-> [i \in 1 .. 1 |-> 0],
      luldBboIndicator             |-> [i \in 1 .. 1 |-> 0],
      retailInterestIndicator      |-> [i \in 1 .. 1 |-> 0],
      luldNationalBboIndicator     |-> [i \in 1 .. 1 |-> 0],
      nbboAppendageIndicatorChoice |-> ZeroNbboAppendageIndicatorChoice ]

(* Utp Quote Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedUtpQuoteShortFormMessage ==
    { ZeroUtpQuoteShortFormMessage }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.symbolShort = one] : one \in Sample(5) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.bidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.bidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.askPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.askSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.sipGeneratedUpdateFlag = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.luldBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.luldNationalBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteShortFormMessage EXCEPT !.nbboAppendageIndicatorChoice = one] : one \in CheckedNbboAppendageIndicatorChoice }

(***************************************************************************)
(* National Bbo Appendage Short Form: 11 bytes                             *)
(***************************************************************************)

NationalBboAppendageShortForm2 ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceShort   : Sample(2),
      nationalBestBidSizeShort    : Sample(2),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceShort   : Sample(2),
      nationalBestAskSizeShort    : Sample(2) ]

EncodeNationalBboAppendageShortForm2(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceShort
        \o message.nationalBestBidSizeShort
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceShort
        \o message.nationalBestAskSizeShort

DecodeNationalBboAppendageShortForm2(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceShort == ReadBytes(nationalBestBidMarketCenter.rest, 2) IN IF ~nationalBestBidPriceShort.ok THEN Fail ELSE
    LET nationalBestBidSizeShort == ReadBytes(nationalBestBidPriceShort.rest, 2) IN IF ~nationalBestBidSizeShort.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSizeShort.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceShort == ReadBytes(nationalBestAskMarketCenter.rest, 2) IN IF ~nationalBestAskPriceShort.ok THEN Fail ELSE
    LET nationalBestAskSizeShort == ReadBytes(nationalBestAskPriceShort.rest, 2) IN IF ~nationalBestAskSizeShort.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceShort   |-> nationalBestBidPriceShort.value,
         nationalBestBidSizeShort    |-> nationalBestBidSizeShort.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceShort   |-> nationalBestAskPriceShort.value,
         nationalBestAskSizeShort    |-> nationalBestAskSizeShort.value ], nationalBestAskSizeShort.rest)

ZeroNationalBboAppendageShortForm2 ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceShort   |-> [i \in 1 .. 2 |-> 0],
      nationalBestBidSizeShort    |-> [i \in 1 .. 2 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceShort   |-> [i \in 1 .. 2 |-> 0],
      nationalBestAskSizeShort    |-> [i \in 1 .. 2 |-> 0] ]

(* National Bbo Appendage Short Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageShortForm2 ==
    { ZeroNationalBboAppendageShortForm2 }
        \cup { [ZeroNationalBboAppendageShortForm2 EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm2 EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm2 EXCEPT !.nationalBestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm2 EXCEPT !.nationalBestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm2 EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm2 EXCEPT !.nationalBestAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm2 EXCEPT !.nationalBestAskSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Bbo Appendage Long Form: 27 bytes                              *)
(***************************************************************************)

NationalBboAppendageLongForm2 ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceLong    : Sample(8),
      nationalBestBidSizeLong     : Sample(4),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceLong    : Sample(8),
      nationalBestAskSizeLong     : Sample(4) ]

EncodeNationalBboAppendageLongForm2(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceLong
        \o message.nationalBestBidSizeLong
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceLong
        \o message.nationalBestAskSizeLong

DecodeNationalBboAppendageLongForm2(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceLong == ReadBytes(nationalBestBidMarketCenter.rest, 8) IN IF ~nationalBestBidPriceLong.ok THEN Fail ELSE
    LET nationalBestBidSizeLong == ReadBytes(nationalBestBidPriceLong.rest, 4) IN IF ~nationalBestBidSizeLong.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSizeLong.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceLong == ReadBytes(nationalBestAskMarketCenter.rest, 8) IN IF ~nationalBestAskPriceLong.ok THEN Fail ELSE
    LET nationalBestAskSizeLong == ReadBytes(nationalBestAskPriceLong.rest, 4) IN IF ~nationalBestAskSizeLong.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceLong    |-> nationalBestBidPriceLong.value,
         nationalBestBidSizeLong     |-> nationalBestBidSizeLong.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceLong    |-> nationalBestAskPriceLong.value,
         nationalBestAskSizeLong     |-> nationalBestAskSizeLong.value ], nationalBestAskSizeLong.rest)

ZeroNationalBboAppendageLongForm2 ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestBidSizeLong     |-> [i \in 1 .. 4 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestAskSizeLong     |-> [i \in 1 .. 4 |-> 0] ]

(* National Bbo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageLongForm2 ==
    { ZeroNationalBboAppendageLongForm2 }
        \cup { [ZeroNationalBboAppendageLongForm2 EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm2 EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm2 EXCEPT !.nationalBestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm2 EXCEPT !.nationalBestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBboAppendageLongForm2 EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm2 EXCEPT !.nationalBestAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm2 EXCEPT !.nationalBestAskSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* What Nbbo Appendage Indicator decides is present                        *)
(***************************************************************************)

NationalBboAppendageShortFormCode2 == 50  \* "2"
NationalBboAppendageLongFormCode2 == 51  \* "3"
NbboAppendageIndicatorNoneCode2 == 0  \* 

NbboAppendageIndicatorChoice2 ==
    [ tag : {NationalBboAppendageShortFormCode2}, body : NationalBboAppendageShortForm2 ]
        \cup [ tag : {NationalBboAppendageLongFormCode2}, body : NationalBboAppendageLongForm2 ]
        \cup [ tag : {NbboAppendageIndicatorNoneCode2}, body : {[empty |-> 0]} ]

EncodeNbboAppendageIndicatorChoice2(message) ==
    CASE message.tag = NationalBboAppendageShortFormCode2 -> EncodeNationalBboAppendageShortForm2(message.body)
      [] message.tag = NationalBboAppendageLongFormCode2 -> EncodeNationalBboAppendageLongForm2(message.body)
      [] OTHER -> << >>

DecodeNbboAppendageIndicatorChoice2(tag, bytes) ==
    LET read ==
            CASE tag = NationalBboAppendageShortFormCode2 -> DecodeNationalBboAppendageShortForm2(bytes)
              [] tag = NationalBboAppendageLongFormCode2 -> DecodeNationalBboAppendageLongForm2(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNbboAppendageIndicatorChoice2 == [tag |-> NationalBboAppendageShortFormCode2, body |-> ZeroNationalBboAppendageShortForm2]

(* Each Nbbo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedNbboAppendageIndicatorChoice2 ==
    { [tag |-> NationalBboAppendageShortFormCode2, body |-> one] : one \in CheckedNationalBboAppendageShortForm2 }
        \cup { [tag |-> NationalBboAppendageLongFormCode2, body |-> one] : one \in CheckedNationalBboAppendageLongForm2 }
        \cup { [tag |-> NbboAppendageIndicatorNoneCode2, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Utp Quote Long Form Message                                             *)
(***************************************************************************)

UtpQuoteLongFormMessage ==
    [ marketCenterOriginator         : Sample(1),
      subMarketCenterId              : Sample(1),
      sipTimestamp                   : Sample(8),
      timestamp1                     : Sample(8),
      participantToken               : Sample(8),
      timestamp2                     : Sample(8),
      symbolLong                     : Sample(11),
      bidPriceLong                   : Sample(8),
      bidSizeLong                    : Sample(4),
      askPriceLong                   : Sample(8),
      askSizeLong                    : Sample(4),
      quoteCondition                 : Sample(1),
      sipGeneratedUpdateFlag         : Sample(1),
      luldBboIndicator               : Sample(1),
      retailInterestIndicator        : Sample(1),
      luldNationalBboIndicator       : Sample(1),
      finraAdfMpidAppendageIndicator : Sample(1),
      nbboAppendageIndicatorChoice   : NbboAppendageIndicatorChoice2 ]

EncodeUtpQuoteLongFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.askPriceLong
        \o message.askSizeLong
        \o message.quoteCondition
        \o message.sipGeneratedUpdateFlag
        \o message.luldBboIndicator
        \o message.retailInterestIndicator
        \o EncodeUIntBE(message.nbboAppendageIndicatorChoice.tag, 1)
        \o message.luldNationalBboIndicator
        \o message.finraAdfMpidAppendageIndicator
        \o EncodeNbboAppendageIndicatorChoice2(message.nbboAppendageIndicatorChoice)

DecodeUtpQuoteLongFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(symbolLong.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(bidSizeLong.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(askSizeLong.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET sipGeneratedUpdateFlag == ReadBytes(quoteCondition.rest, 1) IN IF ~sipGeneratedUpdateFlag.ok THEN Fail ELSE
    LET luldBboIndicator == ReadBytes(sipGeneratedUpdateFlag.rest, 1) IN IF ~luldBboIndicator.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(luldBboIndicator.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET nbboAppendageIndicator == ReadUIntBE(retailInterestIndicator.rest, 1) IN IF ~nbboAppendageIndicator.ok THEN Fail ELSE
    LET luldNationalBboIndicator == ReadBytes(nbboAppendageIndicator.rest, 1) IN IF ~luldNationalBboIndicator.ok THEN Fail ELSE
    LET finraAdfMpidAppendageIndicator == ReadBytes(luldNationalBboIndicator.rest, 1) IN IF ~finraAdfMpidAppendageIndicator.ok THEN Fail ELSE
    LET nbboAppendageIndicatorChoice == DecodeNbboAppendageIndicatorChoice2(nbboAppendageIndicator.value, finraAdfMpidAppendageIndicator.rest) IN IF ~nbboAppendageIndicatorChoice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator         |-> marketCenterOriginator.value,
         subMarketCenterId              |-> subMarketCenterId.value,
         sipTimestamp                   |-> sipTimestamp.value,
         timestamp1                     |-> timestamp1.value,
         participantToken               |-> participantToken.value,
         timestamp2                     |-> timestamp2.value,
         symbolLong                     |-> symbolLong.value,
         bidPriceLong                   |-> bidPriceLong.value,
         bidSizeLong                    |-> bidSizeLong.value,
         askPriceLong                   |-> askPriceLong.value,
         askSizeLong                    |-> askSizeLong.value,
         quoteCondition                 |-> quoteCondition.value,
         sipGeneratedUpdateFlag         |-> sipGeneratedUpdateFlag.value,
         luldBboIndicator               |-> luldBboIndicator.value,
         retailInterestIndicator        |-> retailInterestIndicator.value,
         luldNationalBboIndicator       |-> luldNationalBboIndicator.value,
         finraAdfMpidAppendageIndicator |-> finraAdfMpidAppendageIndicator.value,
         nbboAppendageIndicatorChoice   |-> nbboAppendageIndicatorChoice.value ], nbboAppendageIndicatorChoice.rest)

ZeroUtpQuoteLongFormMessage ==
    [ marketCenterOriginator         |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId              |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                   |-> [i \in 1 .. 8 |-> 0],
      timestamp1                     |-> [i \in 1 .. 8 |-> 0],
      participantToken               |-> [i \in 1 .. 8 |-> 0],
      timestamp2                     |-> [i \in 1 .. 8 |-> 0],
      symbolLong                     |-> [i \in 1 .. 11 |-> 0],
      bidPriceLong                   |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong                    |-> [i \in 1 .. 4 |-> 0],
      askPriceLong                   |-> [i \in 1 .. 8 |-> 0],
      askSizeLong                    |-> [i \in 1 .. 4 |-> 0],
      quoteCondition                 |-> [i \in 1 .. 1 |-> 0],
      sipGeneratedUpdateFlag         |-> [i \in 1 .. 1 |-> 0],
      luldBboIndicator               |-> [i \in 1 .. 1 |-> 0],
      retailInterestIndicator        |-> [i \in 1 .. 1 |-> 0],
      luldNationalBboIndicator       |-> [i \in 1 .. 1 |-> 0],
      finraAdfMpidAppendageIndicator |-> [i \in 1 .. 1 |-> 0],
      nbboAppendageIndicatorChoice   |-> ZeroNbboAppendageIndicatorChoice2 ]

(* Utp Quote Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedUtpQuoteLongFormMessage ==
    { ZeroUtpQuoteLongFormMessage }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.sipGeneratedUpdateFlag = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.luldBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.luldNationalBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.finraAdfMpidAppendageIndicator = one] : one \in Sample(1) }
        \cup { [ZeroUtpQuoteLongFormMessage EXCEPT !.nbboAppendageIndicatorChoice = one] : one \in CheckedNbboAppendageIndicatorChoice2 }

(***************************************************************************)
(* Finra Adf Market Participant Quotation Message: 74 bytes                *)
(***************************************************************************)

FinraAdfMarketParticipantQuotationMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      timestamp2             : Sample(8),
      symbolLong             : Sample(11),
      bidPriceLong           : Sample(8),
      bidSizeLong            : Sample(4),
      askPriceLong           : Sample(8),
      askSizeLong            : Sample(4),
      quoteCondition         : Sample(1),
      finraMarketParticipant : Sample(4) ]

EncodeFinraAdfMarketParticipantQuotationMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.timestamp2
        \o message.symbolLong
        \o message.bidPriceLong
        \o message.bidSizeLong
        \o message.askPriceLong
        \o message.askSizeLong
        \o message.quoteCondition
        \o message.finraMarketParticipant

DecodeFinraAdfMarketParticipantQuotationMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET timestamp2 == ReadBytes(participantToken.rest, 8) IN IF ~timestamp2.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(timestamp2.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET bidPriceLong == ReadBytes(symbolLong.rest, 8) IN IF ~bidPriceLong.ok THEN Fail ELSE
    LET bidSizeLong == ReadBytes(bidPriceLong.rest, 4) IN IF ~bidSizeLong.ok THEN Fail ELSE
    LET askPriceLong == ReadBytes(bidSizeLong.rest, 8) IN IF ~askPriceLong.ok THEN Fail ELSE
    LET askSizeLong == ReadBytes(askPriceLong.rest, 4) IN IF ~askSizeLong.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(askSizeLong.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET finraMarketParticipant == ReadBytes(quoteCondition.rest, 4) IN IF ~finraMarketParticipant.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         timestamp2             |-> timestamp2.value,
         symbolLong             |-> symbolLong.value,
         bidPriceLong           |-> bidPriceLong.value,
         bidSizeLong            |-> bidSizeLong.value,
         askPriceLong           |-> askPriceLong.value,
         askSizeLong            |-> askSizeLong.value,
         quoteCondition         |-> quoteCondition.value,
         finraMarketParticipant |-> finraMarketParticipant.value ], finraMarketParticipant.rest)

ZeroFinraAdfMarketParticipantQuotationMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      timestamp2             |-> [i \in 1 .. 8 |-> 0],
      symbolLong             |-> [i \in 1 .. 11 |-> 0],
      bidPriceLong           |-> [i \in 1 .. 8 |-> 0],
      bidSizeLong            |-> [i \in 1 .. 4 |-> 0],
      askPriceLong           |-> [i \in 1 .. 8 |-> 0],
      askSizeLong            |-> [i \in 1 .. 4 |-> 0],
      quoteCondition         |-> [i \in 1 .. 1 |-> 0],
      finraMarketParticipant |-> [i \in 1 .. 4 |-> 0] ]

(* Finra Adf Market Participant Quotation Message at zero, then each field in turn at the values it is checked at *)
CheckedFinraAdfMarketParticipantQuotationMessage ==
    { ZeroFinraAdfMarketParticipantQuotationMessage }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.timestamp2 = one] : one \in Sample(8) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.bidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.bidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.askPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.askSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroFinraAdfMarketParticipantQuotationMessage EXCEPT !.finraMarketParticipant = one] : one \in Sample(4) }

(***************************************************************************)
(* National Bbo Appendage Short Form: 11 bytes                             *)
(***************************************************************************)

NationalBboAppendageShortForm3 ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceShort   : Sample(2),
      nationalBestBidSizeShort    : Sample(2),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceShort   : Sample(2),
      nationalBestAskSizeShort    : Sample(2) ]

EncodeNationalBboAppendageShortForm3(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceShort
        \o message.nationalBestBidSizeShort
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceShort
        \o message.nationalBestAskSizeShort

DecodeNationalBboAppendageShortForm3(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceShort == ReadBytes(nationalBestBidMarketCenter.rest, 2) IN IF ~nationalBestBidPriceShort.ok THEN Fail ELSE
    LET nationalBestBidSizeShort == ReadBytes(nationalBestBidPriceShort.rest, 2) IN IF ~nationalBestBidSizeShort.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSizeShort.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceShort == ReadBytes(nationalBestAskMarketCenter.rest, 2) IN IF ~nationalBestAskPriceShort.ok THEN Fail ELSE
    LET nationalBestAskSizeShort == ReadBytes(nationalBestAskPriceShort.rest, 2) IN IF ~nationalBestAskSizeShort.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceShort   |-> nationalBestBidPriceShort.value,
         nationalBestBidSizeShort    |-> nationalBestBidSizeShort.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceShort   |-> nationalBestAskPriceShort.value,
         nationalBestAskSizeShort    |-> nationalBestAskSizeShort.value ], nationalBestAskSizeShort.rest)

ZeroNationalBboAppendageShortForm3 ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceShort   |-> [i \in 1 .. 2 |-> 0],
      nationalBestBidSizeShort    |-> [i \in 1 .. 2 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceShort   |-> [i \in 1 .. 2 |-> 0],
      nationalBestAskSizeShort    |-> [i \in 1 .. 2 |-> 0] ]

(* National Bbo Appendage Short Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageShortForm3 ==
    { ZeroNationalBboAppendageShortForm3 }
        \cup { [ZeroNationalBboAppendageShortForm3 EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm3 EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm3 EXCEPT !.nationalBestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm3 EXCEPT !.nationalBestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm3 EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm3 EXCEPT !.nationalBestAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm3 EXCEPT !.nationalBestAskSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Bbo Appendage Long Form: 27 bytes                              *)
(***************************************************************************)

NationalBboAppendageLongForm3 ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceLong    : Sample(8),
      nationalBestBidSizeLong     : Sample(4),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceLong    : Sample(8),
      nationalBestAskSizeLong     : Sample(4) ]

EncodeNationalBboAppendageLongForm3(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceLong
        \o message.nationalBestBidSizeLong
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceLong
        \o message.nationalBestAskSizeLong

DecodeNationalBboAppendageLongForm3(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceLong == ReadBytes(nationalBestBidMarketCenter.rest, 8) IN IF ~nationalBestBidPriceLong.ok THEN Fail ELSE
    LET nationalBestBidSizeLong == ReadBytes(nationalBestBidPriceLong.rest, 4) IN IF ~nationalBestBidSizeLong.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSizeLong.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceLong == ReadBytes(nationalBestAskMarketCenter.rest, 8) IN IF ~nationalBestAskPriceLong.ok THEN Fail ELSE
    LET nationalBestAskSizeLong == ReadBytes(nationalBestAskPriceLong.rest, 4) IN IF ~nationalBestAskSizeLong.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceLong    |-> nationalBestBidPriceLong.value,
         nationalBestBidSizeLong     |-> nationalBestBidSizeLong.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceLong    |-> nationalBestAskPriceLong.value,
         nationalBestAskSizeLong     |-> nationalBestAskSizeLong.value ], nationalBestAskSizeLong.rest)

ZeroNationalBboAppendageLongForm3 ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestBidSizeLong     |-> [i \in 1 .. 4 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestAskSizeLong     |-> [i \in 1 .. 4 |-> 0] ]

(* National Bbo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageLongForm3 ==
    { ZeroNationalBboAppendageLongForm3 }
        \cup { [ZeroNationalBboAppendageLongForm3 EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm3 EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm3 EXCEPT !.nationalBestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm3 EXCEPT !.nationalBestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBboAppendageLongForm3 EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm3 EXCEPT !.nationalBestAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm3 EXCEPT !.nationalBestAskSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* What Nbbo Appendage Indicator decides is present                        *)
(***************************************************************************)

NationalBboAppendageShortFormCode3 == 50  \* "2"
NationalBboAppendageLongFormCode3 == 51  \* "3"
NbboAppendageIndicatorNoneCode3 == 0  \* 

NbboAppendageIndicatorChoice3 ==
    [ tag : {NationalBboAppendageShortFormCode3}, body : NationalBboAppendageShortForm3 ]
        \cup [ tag : {NationalBboAppendageLongFormCode3}, body : NationalBboAppendageLongForm3 ]
        \cup [ tag : {NbboAppendageIndicatorNoneCode3}, body : {[empty |-> 0]} ]

EncodeNbboAppendageIndicatorChoice3(message) ==
    CASE message.tag = NationalBboAppendageShortFormCode3 -> EncodeNationalBboAppendageShortForm3(message.body)
      [] message.tag = NationalBboAppendageLongFormCode3 -> EncodeNationalBboAppendageLongForm3(message.body)
      [] OTHER -> << >>

DecodeNbboAppendageIndicatorChoice3(tag, bytes) ==
    LET read ==
            CASE tag = NationalBboAppendageShortFormCode3 -> DecodeNationalBboAppendageShortForm3(bytes)
              [] tag = NationalBboAppendageLongFormCode3 -> DecodeNationalBboAppendageLongForm3(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNbboAppendageIndicatorChoice3 == [tag |-> NationalBboAppendageShortFormCode3, body |-> ZeroNationalBboAppendageShortForm3]

(* Each Nbbo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedNbboAppendageIndicatorChoice3 ==
    { [tag |-> NationalBboAppendageShortFormCode3, body |-> one] : one \in CheckedNationalBboAppendageShortForm3 }
        \cup { [tag |-> NationalBboAppendageLongFormCode3, body |-> one] : one \in CheckedNationalBboAppendageLongForm3 }
        \cup { [tag |-> NbboAppendageIndicatorNoneCode3, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Bolo Appendage Short Form: 10 bytes                                     *)
(***************************************************************************)

BoloAppendageShortForm ==
    [ boloBestBidMarketCenter : Sample(1),
      boloBidPriceShort       : Sample(2),
      boloBidSize             : Sample(2),
      boloBestAskMarketCenter : Sample(1),
      boloAskPriceShort       : Sample(2),
      boloAskSize             : Sample(2) ]

EncodeBoloAppendageShortForm(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceShort
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceShort
        \o message.boloAskSize

DecodeBoloAppendageShortForm(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceShort == ReadBytes(boloBestBidMarketCenter.rest, 2) IN IF ~boloBidPriceShort.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceShort.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceShort == ReadBytes(boloBestAskMarketCenter.rest, 2) IN IF ~boloAskPriceShort.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceShort.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter |-> boloBestBidMarketCenter.value,
         boloBidPriceShort       |-> boloBidPriceShort.value,
         boloBidSize             |-> boloBidSize.value,
         boloBestAskMarketCenter |-> boloBestAskMarketCenter.value,
         boloAskPriceShort       |-> boloAskPriceShort.value,
         boloAskSize             |-> boloAskSize.value ], boloAskSize.rest)

ZeroBoloAppendageShortForm ==
    [ boloBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceShort       |-> [i \in 1 .. 2 |-> 0],
      boloBidSize             |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceShort       |-> [i \in 1 .. 2 |-> 0],
      boloAskSize             |-> [i \in 1 .. 2 |-> 0] ]

(* Bolo Appendage Short Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageShortForm ==
    { ZeroBoloAppendageShortForm }
        \cup { [ZeroBoloAppendageShortForm EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageShortForm EXCEPT !.boloBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageShortForm EXCEPT !.boloAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm EXCEPT !.boloAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Bolo Appendage Long Form: 22 bytes                                      *)
(***************************************************************************)

BoloAppendageLongForm ==
    [ boloBestBidMarketCenter : Sample(1),
      boloBidPriceLong        : Sample(8),
      boloBidSize             : Sample(2),
      boloBestAskMarketCenter : Sample(1),
      boloAskPriceLong        : Sample(8),
      boloAskSize             : Sample(2) ]

EncodeBoloAppendageLongForm(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceLong
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceLong
        \o message.boloAskSize

DecodeBoloAppendageLongForm(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceLong == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPriceLong.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceLong.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceLong == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPriceLong.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceLong.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter |-> boloBestBidMarketCenter.value,
         boloBidPriceLong        |-> boloBidPriceLong.value,
         boloBidSize             |-> boloBidSize.value,
         boloBestAskMarketCenter |-> boloBestAskMarketCenter.value,
         boloAskPriceLong        |-> boloAskPriceLong.value,
         boloAskSize             |-> boloAskSize.value ], boloAskSize.rest)

ZeroBoloAppendageLongForm ==
    [ boloBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceLong        |-> [i \in 1 .. 8 |-> 0],
      boloBidSize             |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceLong        |-> [i \in 1 .. 8 |-> 0],
      boloAskSize             |-> [i \in 1 .. 2 |-> 0] ]

(* Bolo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageLongForm ==
    { ZeroBoloAppendageLongForm }
        \cup { [ZeroBoloAppendageLongForm EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageLongForm EXCEPT !.boloBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageLongForm EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageLongForm EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageLongForm EXCEPT !.boloAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageLongForm EXCEPT !.boloAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Bolo Appendage Mpid Form: 30 bytes                                      *)
(***************************************************************************)

BoloAppendageMpidForm ==
    [ boloBestBidMarketCenter                : Sample(1),
      boloBidPriceLong                       : Sample(8),
      boloBidSize                            : Sample(2),
      boloBestAskMarketCenter                : Sample(1),
      boloAskPriceLong                       : Sample(8),
      boloAskSize                            : Sample(2),
      boloBestBidMarketParticipantIdentifier : Sample(4),
      boloBestAskMarketParticipantIdentifier : Sample(4) ]

EncodeBoloAppendageMpidForm(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceLong
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceLong
        \o message.boloAskSize
        \o message.boloBestBidMarketParticipantIdentifier
        \o message.boloBestAskMarketParticipantIdentifier

DecodeBoloAppendageMpidForm(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceLong == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPriceLong.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceLong.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceLong == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPriceLong.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceLong.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    LET boloBestBidMarketParticipantIdentifier == ReadBytes(boloAskSize.rest, 4) IN IF ~boloBestBidMarketParticipantIdentifier.ok THEN Fail ELSE
    LET boloBestAskMarketParticipantIdentifier == ReadBytes(boloBestBidMarketParticipantIdentifier.rest, 4) IN IF ~boloBestAskMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter                |-> boloBestBidMarketCenter.value,
         boloBidPriceLong                       |-> boloBidPriceLong.value,
         boloBidSize                            |-> boloBidSize.value,
         boloBestAskMarketCenter                |-> boloBestAskMarketCenter.value,
         boloAskPriceLong                       |-> boloAskPriceLong.value,
         boloAskSize                            |-> boloAskSize.value,
         boloBestBidMarketParticipantIdentifier |-> boloBestBidMarketParticipantIdentifier.value,
         boloBestAskMarketParticipantIdentifier |-> boloBestAskMarketParticipantIdentifier.value ], boloBestAskMarketParticipantIdentifier.rest)

ZeroBoloAppendageMpidForm ==
    [ boloBestBidMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceLong                       |-> [i \in 1 .. 8 |-> 0],
      boloBidSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceLong                       |-> [i \in 1 .. 8 |-> 0],
      boloAskSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestBidMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0],
      boloBestAskMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Bolo Appendage Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageMpidForm ==
    { ZeroBoloAppendageMpidForm }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloAskSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBestBidMarketParticipantIdentifier = one] : one \in Sample(4) }
        \cup { [ZeroBoloAppendageMpidForm EXCEPT !.boloBestAskMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Appendage Indicator decides is present                        *)
(***************************************************************************)

BoloAppendageShortFormCode == 50  \* "2"
BoloAppendageLongFormCode == 51  \* "3"
BoloAppendageMpidFormCode == 53  \* "5"
BoloAppendageIndicatorNoneCode == 0  \* 

BoloAppendageIndicatorChoice ==
    [ tag : {BoloAppendageShortFormCode}, body : BoloAppendageShortForm ]
        \cup [ tag : {BoloAppendageLongFormCode}, body : BoloAppendageLongForm ]
        \cup [ tag : {BoloAppendageMpidFormCode}, body : BoloAppendageMpidForm ]
        \cup [ tag : {BoloAppendageIndicatorNoneCode}, body : {[empty |-> 0]} ]

EncodeBoloAppendageIndicatorChoice(message) ==
    CASE message.tag = BoloAppendageShortFormCode -> EncodeBoloAppendageShortForm(message.body)
      [] message.tag = BoloAppendageLongFormCode -> EncodeBoloAppendageLongForm(message.body)
      [] message.tag = BoloAppendageMpidFormCode -> EncodeBoloAppendageMpidForm(message.body)
      [] OTHER -> << >>

DecodeBoloAppendageIndicatorChoice(tag, bytes) ==
    LET read ==
            CASE tag = BoloAppendageShortFormCode -> DecodeBoloAppendageShortForm(bytes)
              [] tag = BoloAppendageLongFormCode -> DecodeBoloAppendageLongForm(bytes)
              [] tag = BoloAppendageMpidFormCode -> DecodeBoloAppendageMpidForm(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloAppendageIndicatorChoice == [tag |-> BoloAppendageShortFormCode, body |-> ZeroBoloAppendageShortForm]

(* Each Bolo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedBoloAppendageIndicatorChoice ==
    { [tag |-> BoloAppendageShortFormCode, body |-> one] : one \in CheckedBoloAppendageShortForm }
        \cup { [tag |-> BoloAppendageLongFormCode, body |-> one] : one \in CheckedBoloAppendageLongForm }
        \cup { [tag |-> BoloAppendageMpidFormCode, body |-> one] : one \in CheckedBoloAppendageMpidForm }
        \cup { [tag |-> BoloAppendageIndicatorNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Price Level Attachment Short Form: 6 bytes                      *)
(***************************************************************************)

OddLotPriceLevelAttachmentShortForm ==
    [ marketCenterId      : Sample(1),
      side                : Sample(1),
      oddLotPriceShort    : Sample(2),
      sharesAtOddLotPrice : Sample(2) ]

EncodeOddLotPriceLevelAttachmentShortForm(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceShort
        \o message.sharesAtOddLotPrice

DecodeOddLotPriceLevelAttachmentShortForm(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceShort == ReadBytes(side.rest, 2) IN IF ~oddLotPriceShort.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceShort.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    Ok([ marketCenterId      |-> marketCenterId.value,
         side                |-> side.value,
         oddLotPriceShort    |-> oddLotPriceShort.value,
         sharesAtOddLotPrice |-> sharesAtOddLotPrice.value ], sharesAtOddLotPrice.rest)

ZeroOddLotPriceLevelAttachmentShortForm ==
    [ marketCenterId      |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceShort    |-> [i \in 1 .. 2 |-> 0],
      sharesAtOddLotPrice |-> [i \in 1 .. 2 |-> 0] ]

(* Odd Lot Price Level Attachment Short Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentShortForm ==
    { ZeroOddLotPriceLevelAttachmentShortForm }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm EXCEPT !.oddLotPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Odd Lot Price Level Attachment Long Form: 12 bytes                      *)
(***************************************************************************)

OddLotPriceLevelAttachmentLongForm ==
    [ marketCenterId      : Sample(1),
      side                : Sample(1),
      oddLotPriceLong     : Sample(8),
      sharesAtOddLotPrice : Sample(2) ]

EncodeOddLotPriceLevelAttachmentLongForm(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceLong
        \o message.sharesAtOddLotPrice

DecodeOddLotPriceLevelAttachmentLongForm(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceLong == ReadBytes(side.rest, 8) IN IF ~oddLotPriceLong.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceLong.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    Ok([ marketCenterId      |-> marketCenterId.value,
         side                |-> side.value,
         oddLotPriceLong     |-> oddLotPriceLong.value,
         sharesAtOddLotPrice |-> sharesAtOddLotPrice.value ], sharesAtOddLotPrice.rest)

ZeroOddLotPriceLevelAttachmentLongForm ==
    [ marketCenterId      |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceLong     |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice |-> [i \in 1 .. 2 |-> 0] ]

(* Odd Lot Price Level Attachment Long Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentLongForm ==
    { ZeroOddLotPriceLevelAttachmentLongForm }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm EXCEPT !.oddLotPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Odd Lot Price Level Attachment Adf Mpid Form: 16 bytes                  *)
(***************************************************************************)

OddLotPriceLevelAttachmentAdfMpidForm ==
    [ marketCenterId                 : Sample(1),
      side                           : Sample(1),
      oddLotPriceLong                : Sample(8),
      sharesAtOddLotPrice            : Sample(2),
      adfMarketParticipantIdentifier : Sample(4) ]

EncodeOddLotPriceLevelAttachmentAdfMpidForm(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceLong
        \o message.sharesAtOddLotPrice
        \o message.adfMarketParticipantIdentifier

DecodeOddLotPriceLevelAttachmentAdfMpidForm(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceLong == ReadBytes(side.rest, 8) IN IF ~oddLotPriceLong.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceLong.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    LET adfMarketParticipantIdentifier == ReadBytes(sharesAtOddLotPrice.rest, 4) IN IF ~adfMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterId                 |-> marketCenterId.value,
         side                           |-> side.value,
         oddLotPriceLong                |-> oddLotPriceLong.value,
         sharesAtOddLotPrice            |-> sharesAtOddLotPrice.value,
         adfMarketParticipantIdentifier |-> adfMarketParticipantIdentifier.value ], adfMarketParticipantIdentifier.rest)

ZeroOddLotPriceLevelAttachmentAdfMpidForm ==
    [ marketCenterId                 |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceLong                |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice            |-> [i \in 1 .. 2 |-> 0],
      adfMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Price Level Attachment Adf Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentAdfMpidForm ==
    { ZeroOddLotPriceLevelAttachmentAdfMpidForm }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm EXCEPT !.oddLotPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm EXCEPT !.adfMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Odd Lot Attachment Type decides is present                         *)
(***************************************************************************)

OddLotPriceLevelAttachmentShortFormCode == 50  \* "2"
OddLotPriceLevelAttachmentLongFormCode == 51  \* "3"
OddLotPriceLevelAttachmentAdfMpidFormCode == 53  \* "5"
OddLotAttachmentTypeNoneCode == 0  \* 

OddLotAttachmentTypeChoice ==
    [ tag : {OddLotPriceLevelAttachmentShortFormCode}, body : OddLotPriceLevelAttachmentShortForm ]
        \cup [ tag : {OddLotPriceLevelAttachmentLongFormCode}, body : OddLotPriceLevelAttachmentLongForm ]
        \cup [ tag : {OddLotPriceLevelAttachmentAdfMpidFormCode}, body : OddLotPriceLevelAttachmentAdfMpidForm ]
        \cup [ tag : {OddLotAttachmentTypeNoneCode}, body : {[empty |-> 0]} ]

EncodeOddLotAttachmentTypeChoice(message) ==
    CASE message.tag = OddLotPriceLevelAttachmentShortFormCode -> EncodeOddLotPriceLevelAttachmentShortForm(message.body)
      [] message.tag = OddLotPriceLevelAttachmentLongFormCode -> EncodeOddLotPriceLevelAttachmentLongForm(message.body)
      [] message.tag = OddLotPriceLevelAttachmentAdfMpidFormCode -> EncodeOddLotPriceLevelAttachmentAdfMpidForm(message.body)
      [] OTHER -> << >>

DecodeOddLotAttachmentTypeChoice(tag, bytes) ==
    LET read ==
            CASE tag = OddLotPriceLevelAttachmentShortFormCode -> DecodeOddLotPriceLevelAttachmentShortForm(bytes)
              [] tag = OddLotPriceLevelAttachmentLongFormCode -> DecodeOddLotPriceLevelAttachmentLongForm(bytes)
              [] tag = OddLotPriceLevelAttachmentAdfMpidFormCode -> DecodeOddLotPriceLevelAttachmentAdfMpidForm(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroOddLotAttachmentTypeChoice == [tag |-> OddLotPriceLevelAttachmentShortFormCode, body |-> ZeroOddLotPriceLevelAttachmentShortForm]

(* Each Odd Lot Attachment Type in turn, at the values the message it names is checked at *)
CheckedOddLotAttachmentTypeChoice ==
    { [tag |-> OddLotPriceLevelAttachmentShortFormCode, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentShortForm }
        \cup { [tag |-> OddLotPriceLevelAttachmentLongFormCode, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentLongForm }
        \cup { [tag |-> OddLotPriceLevelAttachmentAdfMpidFormCode, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentAdfMpidForm }
        \cup { [tag |-> OddLotAttachmentTypeNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Combined Quote Message Short Form Message                               *)
(***************************************************************************)

CombinedQuoteMessageShortFormMessage ==
    [ marketCenterOriginator       : Sample(1),
      subMarketCenterId            : Sample(1),
      sipTimestamp                 : Sample(8),
      timestamp1                   : Sample(8),
      participantToken             : Sample(8),
      symbolShort                  : Sample(5),
      protectedBidPriceShort       : Sample(2),
      protectedBidSizeShort        : Sample(2),
      protectedAskPriceShort       : Sample(2),
      protectedAskSizeShort        : Sample(2),
      quoteCondition               : Sample(1),
      sipGeneratedUpdateFlag       : Sample(1),
      luldBboIndicator             : Sample(1),
      retailInterestIndicator      : Sample(1),
      luldNationalBboIndicator     : Sample(1),
      oddLotAttachmentCount        : 0 .. 255,
      nbboAppendageIndicatorChoice : NbboAppendageIndicatorChoice3,
      boloAppendageIndicatorChoice : BoloAppendageIndicatorChoice,
      oddLotAttachmentTypeChoice   : OddLotAttachmentTypeChoice ]

EncodeCombinedQuoteMessageShortFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolShort
        \o message.protectedBidPriceShort
        \o message.protectedBidSizeShort
        \o message.protectedAskPriceShort
        \o message.protectedAskSizeShort
        \o message.quoteCondition
        \o message.sipGeneratedUpdateFlag
        \o message.luldBboIndicator
        \o message.retailInterestIndicator
        \o EncodeUIntBE(message.nbboAppendageIndicatorChoice.tag, 1)
        \o message.luldNationalBboIndicator
        \o EncodeUIntBE(message.boloAppendageIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentTypeChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentCount, 2)
        \o EncodeNbboAppendageIndicatorChoice3(message.nbboAppendageIndicatorChoice)
        \o EncodeBoloAppendageIndicatorChoice(message.boloAppendageIndicatorChoice)
        \o EncodeOddLotAttachmentTypeChoice(message.oddLotAttachmentTypeChoice)

DecodeCombinedQuoteMessageShortFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolShort == ReadBytes(participantToken.rest, 5) IN IF ~symbolShort.ok THEN Fail ELSE
    LET protectedBidPriceShort == ReadBytes(symbolShort.rest, 2) IN IF ~protectedBidPriceShort.ok THEN Fail ELSE
    LET protectedBidSizeShort == ReadBytes(protectedBidPriceShort.rest, 2) IN IF ~protectedBidSizeShort.ok THEN Fail ELSE
    LET protectedAskPriceShort == ReadBytes(protectedBidSizeShort.rest, 2) IN IF ~protectedAskPriceShort.ok THEN Fail ELSE
    LET protectedAskSizeShort == ReadBytes(protectedAskPriceShort.rest, 2) IN IF ~protectedAskSizeShort.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(protectedAskSizeShort.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET sipGeneratedUpdateFlag == ReadBytes(quoteCondition.rest, 1) IN IF ~sipGeneratedUpdateFlag.ok THEN Fail ELSE
    LET luldBboIndicator == ReadBytes(sipGeneratedUpdateFlag.rest, 1) IN IF ~luldBboIndicator.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(luldBboIndicator.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET nbboAppendageIndicator == ReadUIntBE(retailInterestIndicator.rest, 1) IN IF ~nbboAppendageIndicator.ok THEN Fail ELSE
    LET luldNationalBboIndicator == ReadBytes(nbboAppendageIndicator.rest, 1) IN IF ~luldNationalBboIndicator.ok THEN Fail ELSE
    LET boloAppendageIndicator == ReadUIntBE(luldNationalBboIndicator.rest, 1) IN IF ~boloAppendageIndicator.ok THEN Fail ELSE
    LET oddLotAttachmentType == ReadUIntBE(boloAppendageIndicator.rest, 1) IN IF ~oddLotAttachmentType.ok THEN Fail ELSE
    LET oddLotAttachmentCount == ReadUIntBE(oddLotAttachmentType.rest, 2) IN IF ~oddLotAttachmentCount.ok THEN Fail ELSE
    LET nbboAppendageIndicatorChoice == DecodeNbboAppendageIndicatorChoice3(nbboAppendageIndicator.value, oddLotAttachmentCount.rest) IN IF ~nbboAppendageIndicatorChoice.ok THEN Fail ELSE
    LET boloAppendageIndicatorChoice == DecodeBoloAppendageIndicatorChoice(boloAppendageIndicator.value, nbboAppendageIndicatorChoice.rest) IN IF ~boloAppendageIndicatorChoice.ok THEN Fail ELSE
    LET oddLotAttachmentTypeChoice == DecodeOddLotAttachmentTypeChoice(oddLotAttachmentType.value, boloAppendageIndicatorChoice.rest) IN IF ~oddLotAttachmentTypeChoice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator       |-> marketCenterOriginator.value,
         subMarketCenterId            |-> subMarketCenterId.value,
         sipTimestamp                 |-> sipTimestamp.value,
         timestamp1                   |-> timestamp1.value,
         participantToken             |-> participantToken.value,
         symbolShort                  |-> symbolShort.value,
         protectedBidPriceShort       |-> protectedBidPriceShort.value,
         protectedBidSizeShort        |-> protectedBidSizeShort.value,
         protectedAskPriceShort       |-> protectedAskPriceShort.value,
         protectedAskSizeShort        |-> protectedAskSizeShort.value,
         quoteCondition               |-> quoteCondition.value,
         sipGeneratedUpdateFlag       |-> sipGeneratedUpdateFlag.value,
         luldBboIndicator             |-> luldBboIndicator.value,
         retailInterestIndicator      |-> retailInterestIndicator.value,
         luldNationalBboIndicator     |-> luldNationalBboIndicator.value,
         oddLotAttachmentCount        |-> oddLotAttachmentCount.value,
         nbboAppendageIndicatorChoice |-> nbboAppendageIndicatorChoice.value,
         boloAppendageIndicatorChoice |-> boloAppendageIndicatorChoice.value,
         oddLotAttachmentTypeChoice   |-> oddLotAttachmentTypeChoice.value ], oddLotAttachmentTypeChoice.rest)

ZeroCombinedQuoteMessageShortFormMessage ==
    [ marketCenterOriginator       |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId            |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                 |-> [i \in 1 .. 8 |-> 0],
      timestamp1                   |-> [i \in 1 .. 8 |-> 0],
      participantToken             |-> [i \in 1 .. 8 |-> 0],
      symbolShort                  |-> [i \in 1 .. 5 |-> 0],
      protectedBidPriceShort       |-> [i \in 1 .. 2 |-> 0],
      protectedBidSizeShort        |-> [i \in 1 .. 2 |-> 0],
      protectedAskPriceShort       |-> [i \in 1 .. 2 |-> 0],
      protectedAskSizeShort        |-> [i \in 1 .. 2 |-> 0],
      quoteCondition               |-> [i \in 1 .. 1 |-> 0],
      sipGeneratedUpdateFlag       |-> [i \in 1 .. 1 |-> 0],
      luldBboIndicator             |-> [i \in 1 .. 1 |-> 0],
      retailInterestIndicator      |-> [i \in 1 .. 1 |-> 0],
      luldNationalBboIndicator     |-> [i \in 1 .. 1 |-> 0],
      oddLotAttachmentCount        |-> 0,
      nbboAppendageIndicatorChoice |-> ZeroNbboAppendageIndicatorChoice3,
      boloAppendageIndicatorChoice |-> ZeroBoloAppendageIndicatorChoice,
      oddLotAttachmentTypeChoice   |-> ZeroOddLotAttachmentTypeChoice ]

(* Combined Quote Message Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedCombinedQuoteMessageShortFormMessage ==
    { ZeroCombinedQuoteMessageShortFormMessage }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.symbolShort = one] : one \in Sample(5) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.protectedBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.protectedBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.protectedAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.protectedAskSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.sipGeneratedUpdateFlag = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.luldBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.luldNationalBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.oddLotAttachmentCount = one] : one \in {0, 1, 255} }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.nbboAppendageIndicatorChoice = one] : one \in CheckedNbboAppendageIndicatorChoice3 }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.boloAppendageIndicatorChoice = one] : one \in CheckedBoloAppendageIndicatorChoice }
        \cup { [ZeroCombinedQuoteMessageShortFormMessage EXCEPT !.oddLotAttachmentTypeChoice = one] : one \in CheckedOddLotAttachmentTypeChoice }

(***************************************************************************)
(* National Bbo Appendage Short Form: 11 bytes                             *)
(***************************************************************************)

NationalBboAppendageShortForm4 ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceShort   : Sample(2),
      nationalBestBidSizeShort    : Sample(2),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceShort   : Sample(2),
      nationalBestAskSizeShort    : Sample(2) ]

EncodeNationalBboAppendageShortForm4(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceShort
        \o message.nationalBestBidSizeShort
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceShort
        \o message.nationalBestAskSizeShort

DecodeNationalBboAppendageShortForm4(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceShort == ReadBytes(nationalBestBidMarketCenter.rest, 2) IN IF ~nationalBestBidPriceShort.ok THEN Fail ELSE
    LET nationalBestBidSizeShort == ReadBytes(nationalBestBidPriceShort.rest, 2) IN IF ~nationalBestBidSizeShort.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSizeShort.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceShort == ReadBytes(nationalBestAskMarketCenter.rest, 2) IN IF ~nationalBestAskPriceShort.ok THEN Fail ELSE
    LET nationalBestAskSizeShort == ReadBytes(nationalBestAskPriceShort.rest, 2) IN IF ~nationalBestAskSizeShort.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceShort   |-> nationalBestBidPriceShort.value,
         nationalBestBidSizeShort    |-> nationalBestBidSizeShort.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceShort   |-> nationalBestAskPriceShort.value,
         nationalBestAskSizeShort    |-> nationalBestAskSizeShort.value ], nationalBestAskSizeShort.rest)

ZeroNationalBboAppendageShortForm4 ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceShort   |-> [i \in 1 .. 2 |-> 0],
      nationalBestBidSizeShort    |-> [i \in 1 .. 2 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceShort   |-> [i \in 1 .. 2 |-> 0],
      nationalBestAskSizeShort    |-> [i \in 1 .. 2 |-> 0] ]

(* National Bbo Appendage Short Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageShortForm4 ==
    { ZeroNationalBboAppendageShortForm4 }
        \cup { [ZeroNationalBboAppendageShortForm4 EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm4 EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm4 EXCEPT !.nationalBestBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm4 EXCEPT !.nationalBestBidSizeShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm4 EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageShortForm4 EXCEPT !.nationalBestAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroNationalBboAppendageShortForm4 EXCEPT !.nationalBestAskSizeShort = one] : one \in Sample(2) }

(***************************************************************************)
(* National Bbo Appendage Long Form: 27 bytes                              *)
(***************************************************************************)

NationalBboAppendageLongForm4 ==
    [ nbboQuoteCondition          : Sample(1),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceLong    : Sample(8),
      nationalBestBidSizeLong     : Sample(4),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceLong    : Sample(8),
      nationalBestAskSizeLong     : Sample(4) ]

EncodeNationalBboAppendageLongForm4(message) ==
    message.nbboQuoteCondition
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceLong
        \o message.nationalBestBidSizeLong
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceLong
        \o message.nationalBestAskSizeLong

DecodeNationalBboAppendageLongForm4(bytes) ==
    LET nbboQuoteCondition == ReadBytes(bytes, 1) IN IF ~nbboQuoteCondition.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(nbboQuoteCondition.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceLong == ReadBytes(nationalBestBidMarketCenter.rest, 8) IN IF ~nationalBestBidPriceLong.ok THEN Fail ELSE
    LET nationalBestBidSizeLong == ReadBytes(nationalBestBidPriceLong.rest, 4) IN IF ~nationalBestBidSizeLong.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSizeLong.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceLong == ReadBytes(nationalBestAskMarketCenter.rest, 8) IN IF ~nationalBestAskPriceLong.ok THEN Fail ELSE
    LET nationalBestAskSizeLong == ReadBytes(nationalBestAskPriceLong.rest, 4) IN IF ~nationalBestAskSizeLong.ok THEN Fail ELSE
    Ok([ nbboQuoteCondition          |-> nbboQuoteCondition.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceLong    |-> nationalBestBidPriceLong.value,
         nationalBestBidSizeLong     |-> nationalBestBidSizeLong.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceLong    |-> nationalBestAskPriceLong.value,
         nationalBestAskSizeLong     |-> nationalBestAskSizeLong.value ], nationalBestAskSizeLong.rest)

ZeroNationalBboAppendageLongForm4 ==
    [ nbboQuoteCondition          |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestBidSizeLong     |-> [i \in 1 .. 4 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestAskSizeLong     |-> [i \in 1 .. 4 |-> 0] ]

(* National Bbo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedNationalBboAppendageLongForm4 ==
    { ZeroNationalBboAppendageLongForm4 }
        \cup { [ZeroNationalBboAppendageLongForm4 EXCEPT !.nbboQuoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm4 EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm4 EXCEPT !.nationalBestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm4 EXCEPT !.nationalBestBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroNationalBboAppendageLongForm4 EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroNationalBboAppendageLongForm4 EXCEPT !.nationalBestAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroNationalBboAppendageLongForm4 EXCEPT !.nationalBestAskSizeLong = one] : one \in Sample(4) }

(***************************************************************************)
(* What Nbbo Appendage Indicator decides is present                        *)
(***************************************************************************)

NationalBboAppendageShortFormCode4 == 50  \* "2"
NationalBboAppendageLongFormCode4 == 51  \* "3"
NbboAppendageIndicatorNoneCode4 == 0  \* 

NbboAppendageIndicatorChoice4 ==
    [ tag : {NationalBboAppendageShortFormCode4}, body : NationalBboAppendageShortForm4 ]
        \cup [ tag : {NationalBboAppendageLongFormCode4}, body : NationalBboAppendageLongForm4 ]
        \cup [ tag : {NbboAppendageIndicatorNoneCode4}, body : {[empty |-> 0]} ]

EncodeNbboAppendageIndicatorChoice4(message) ==
    CASE message.tag = NationalBboAppendageShortFormCode4 -> EncodeNationalBboAppendageShortForm4(message.body)
      [] message.tag = NationalBboAppendageLongFormCode4 -> EncodeNationalBboAppendageLongForm4(message.body)
      [] OTHER -> << >>

DecodeNbboAppendageIndicatorChoice4(tag, bytes) ==
    LET read ==
            CASE tag = NationalBboAppendageShortFormCode4 -> DecodeNationalBboAppendageShortForm4(bytes)
              [] tag = NationalBboAppendageLongFormCode4 -> DecodeNationalBboAppendageLongForm4(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroNbboAppendageIndicatorChoice4 == [tag |-> NationalBboAppendageShortFormCode4, body |-> ZeroNationalBboAppendageShortForm4]

(* Each Nbbo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedNbboAppendageIndicatorChoice4 ==
    { [tag |-> NationalBboAppendageShortFormCode4, body |-> one] : one \in CheckedNationalBboAppendageShortForm4 }
        \cup { [tag |-> NationalBboAppendageLongFormCode4, body |-> one] : one \in CheckedNationalBboAppendageLongForm4 }
        \cup { [tag |-> NbboAppendageIndicatorNoneCode4, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Finra Adf Mpid Appendage: 8 bytes                                       *)
(***************************************************************************)

FinraAdfMpidAppendage ==
    [ bidAdfMpid : Sample(4),
      askAdfMpid : Sample(4) ]

EncodeFinraAdfMpidAppendage(message) ==
    message.bidAdfMpid
        \o message.askAdfMpid

DecodeFinraAdfMpidAppendage(bytes) ==
    LET bidAdfMpid == ReadBytes(bytes, 4) IN IF ~bidAdfMpid.ok THEN Fail ELSE
    LET askAdfMpid == ReadBytes(bidAdfMpid.rest, 4) IN IF ~askAdfMpid.ok THEN Fail ELSE
    Ok([ bidAdfMpid |-> bidAdfMpid.value,
         askAdfMpid |-> askAdfMpid.value ], askAdfMpid.rest)

ZeroFinraAdfMpidAppendage ==
    [ bidAdfMpid |-> [i \in 1 .. 4 |-> 0],
      askAdfMpid |-> [i \in 1 .. 4 |-> 0] ]

(* Finra Adf Mpid Appendage at zero, then each field in turn at the values it is checked at *)
CheckedFinraAdfMpidAppendage ==
    { ZeroFinraAdfMpidAppendage }
        \cup { [ZeroFinraAdfMpidAppendage EXCEPT !.bidAdfMpid = one] : one \in Sample(4) }
        \cup { [ZeroFinraAdfMpidAppendage EXCEPT !.askAdfMpid = one] : one \in Sample(4) }

(***************************************************************************)
(* What Finra Adf Mpid Appendage Indicator decides is present              *)
(***************************************************************************)

FinraAdfMpidAppendageCode == 50  \* "2"
FinraAdfMpidAppendageIndicatorNoneCode == 0  \* 

FinraAdfMpidAppendageIndicatorChoice ==
    [ tag : {FinraAdfMpidAppendageCode}, body : FinraAdfMpidAppendage ]
        \cup [ tag : {FinraAdfMpidAppendageIndicatorNoneCode}, body : {[empty |-> 0]} ]

EncodeFinraAdfMpidAppendageIndicatorChoice(message) ==
    CASE message.tag = FinraAdfMpidAppendageCode -> EncodeFinraAdfMpidAppendage(message.body)
      [] OTHER -> << >>

DecodeFinraAdfMpidAppendageIndicatorChoice(tag, bytes) ==
    LET read ==
            CASE tag = FinraAdfMpidAppendageCode -> DecodeFinraAdfMpidAppendage(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroFinraAdfMpidAppendageIndicatorChoice == [tag |-> FinraAdfMpidAppendageCode, body |-> ZeroFinraAdfMpidAppendage]

(* Each Finra Adf Mpid Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedFinraAdfMpidAppendageIndicatorChoice ==
    { [tag |-> FinraAdfMpidAppendageCode, body |-> one] : one \in CheckedFinraAdfMpidAppendage }
        \cup { [tag |-> FinraAdfMpidAppendageIndicatorNoneCode, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Bolo Appendage Short Form: 10 bytes                                     *)
(***************************************************************************)

BoloAppendageShortForm2 ==
    [ boloBestBidMarketCenter : Sample(1),
      boloBidPriceShort       : Sample(2),
      boloBidSize             : Sample(2),
      boloBestAskMarketCenter : Sample(1),
      boloAskPriceShort       : Sample(2),
      boloAskSize             : Sample(2) ]

EncodeBoloAppendageShortForm2(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceShort
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceShort
        \o message.boloAskSize

DecodeBoloAppendageShortForm2(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceShort == ReadBytes(boloBestBidMarketCenter.rest, 2) IN IF ~boloBidPriceShort.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceShort.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceShort == ReadBytes(boloBestAskMarketCenter.rest, 2) IN IF ~boloAskPriceShort.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceShort.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter |-> boloBestBidMarketCenter.value,
         boloBidPriceShort       |-> boloBidPriceShort.value,
         boloBidSize             |-> boloBidSize.value,
         boloBestAskMarketCenter |-> boloBestAskMarketCenter.value,
         boloAskPriceShort       |-> boloAskPriceShort.value,
         boloAskSize             |-> boloAskSize.value ], boloAskSize.rest)

ZeroBoloAppendageShortForm2 ==
    [ boloBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceShort       |-> [i \in 1 .. 2 |-> 0],
      boloBidSize             |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceShort       |-> [i \in 1 .. 2 |-> 0],
      boloAskSize             |-> [i \in 1 .. 2 |-> 0] ]

(* Bolo Appendage Short Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageShortForm2 ==
    { ZeroBoloAppendageShortForm2 }
        \cup { [ZeroBoloAppendageShortForm2 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageShortForm2 EXCEPT !.boloBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm2 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm2 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageShortForm2 EXCEPT !.boloAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm2 EXCEPT !.boloAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Bolo Appendage Long Form: 22 bytes                                      *)
(***************************************************************************)

BoloAppendageLongForm2 ==
    [ boloBestBidMarketCenter : Sample(1),
      boloBidPriceLong        : Sample(8),
      boloBidSize             : Sample(2),
      boloBestAskMarketCenter : Sample(1),
      boloAskPriceLong        : Sample(8),
      boloAskSize             : Sample(2) ]

EncodeBoloAppendageLongForm2(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceLong
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceLong
        \o message.boloAskSize

DecodeBoloAppendageLongForm2(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceLong == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPriceLong.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceLong.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceLong == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPriceLong.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceLong.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter |-> boloBestBidMarketCenter.value,
         boloBidPriceLong        |-> boloBidPriceLong.value,
         boloBidSize             |-> boloBidSize.value,
         boloBestAskMarketCenter |-> boloBestAskMarketCenter.value,
         boloAskPriceLong        |-> boloAskPriceLong.value,
         boloAskSize             |-> boloAskSize.value ], boloAskSize.rest)

ZeroBoloAppendageLongForm2 ==
    [ boloBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceLong        |-> [i \in 1 .. 8 |-> 0],
      boloBidSize             |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceLong        |-> [i \in 1 .. 8 |-> 0],
      boloAskSize             |-> [i \in 1 .. 2 |-> 0] ]

(* Bolo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageLongForm2 ==
    { ZeroBoloAppendageLongForm2 }
        \cup { [ZeroBoloAppendageLongForm2 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageLongForm2 EXCEPT !.boloBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageLongForm2 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageLongForm2 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageLongForm2 EXCEPT !.boloAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageLongForm2 EXCEPT !.boloAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Bolo Appendage Mpid Form: 30 bytes                                      *)
(***************************************************************************)

BoloAppendageMpidForm2 ==
    [ boloBestBidMarketCenter                : Sample(1),
      boloBidPriceLong                       : Sample(8),
      boloBidSize                            : Sample(2),
      boloBestAskMarketCenter                : Sample(1),
      boloAskPriceLong                       : Sample(8),
      boloAskSize                            : Sample(2),
      boloBestBidMarketParticipantIdentifier : Sample(4),
      boloBestAskMarketParticipantIdentifier : Sample(4) ]

EncodeBoloAppendageMpidForm2(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceLong
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceLong
        \o message.boloAskSize
        \o message.boloBestBidMarketParticipantIdentifier
        \o message.boloBestAskMarketParticipantIdentifier

DecodeBoloAppendageMpidForm2(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceLong == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPriceLong.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceLong.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceLong == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPriceLong.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceLong.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    LET boloBestBidMarketParticipantIdentifier == ReadBytes(boloAskSize.rest, 4) IN IF ~boloBestBidMarketParticipantIdentifier.ok THEN Fail ELSE
    LET boloBestAskMarketParticipantIdentifier == ReadBytes(boloBestBidMarketParticipantIdentifier.rest, 4) IN IF ~boloBestAskMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter                |-> boloBestBidMarketCenter.value,
         boloBidPriceLong                       |-> boloBidPriceLong.value,
         boloBidSize                            |-> boloBidSize.value,
         boloBestAskMarketCenter                |-> boloBestAskMarketCenter.value,
         boloAskPriceLong                       |-> boloAskPriceLong.value,
         boloAskSize                            |-> boloAskSize.value,
         boloBestBidMarketParticipantIdentifier |-> boloBestBidMarketParticipantIdentifier.value,
         boloBestAskMarketParticipantIdentifier |-> boloBestAskMarketParticipantIdentifier.value ], boloBestAskMarketParticipantIdentifier.rest)

ZeroBoloAppendageMpidForm2 ==
    [ boloBestBidMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceLong                       |-> [i \in 1 .. 8 |-> 0],
      boloBidSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceLong                       |-> [i \in 1 .. 8 |-> 0],
      boloAskSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestBidMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0],
      boloBestAskMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Bolo Appendage Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageMpidForm2 ==
    { ZeroBoloAppendageMpidForm2 }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloAskSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBestBidMarketParticipantIdentifier = one] : one \in Sample(4) }
        \cup { [ZeroBoloAppendageMpidForm2 EXCEPT !.boloBestAskMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Appendage Indicator decides is present                        *)
(***************************************************************************)

BoloAppendageShortFormCode2 == 50  \* "2"
BoloAppendageLongFormCode2 == 51  \* "3"
BoloAppendageMpidFormCode2 == 53  \* "5"
BoloAppendageIndicatorNoneCode2 == 0  \* 

BoloAppendageIndicatorChoice2 ==
    [ tag : {BoloAppendageShortFormCode2}, body : BoloAppendageShortForm2 ]
        \cup [ tag : {BoloAppendageLongFormCode2}, body : BoloAppendageLongForm2 ]
        \cup [ tag : {BoloAppendageMpidFormCode2}, body : BoloAppendageMpidForm2 ]
        \cup [ tag : {BoloAppendageIndicatorNoneCode2}, body : {[empty |-> 0]} ]

EncodeBoloAppendageIndicatorChoice2(message) ==
    CASE message.tag = BoloAppendageShortFormCode2 -> EncodeBoloAppendageShortForm2(message.body)
      [] message.tag = BoloAppendageLongFormCode2 -> EncodeBoloAppendageLongForm2(message.body)
      [] message.tag = BoloAppendageMpidFormCode2 -> EncodeBoloAppendageMpidForm2(message.body)
      [] OTHER -> << >>

DecodeBoloAppendageIndicatorChoice2(tag, bytes) ==
    LET read ==
            CASE tag = BoloAppendageShortFormCode2 -> DecodeBoloAppendageShortForm2(bytes)
              [] tag = BoloAppendageLongFormCode2 -> DecodeBoloAppendageLongForm2(bytes)
              [] tag = BoloAppendageMpidFormCode2 -> DecodeBoloAppendageMpidForm2(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloAppendageIndicatorChoice2 == [tag |-> BoloAppendageShortFormCode2, body |-> ZeroBoloAppendageShortForm2]

(* Each Bolo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedBoloAppendageIndicatorChoice2 ==
    { [tag |-> BoloAppendageShortFormCode2, body |-> one] : one \in CheckedBoloAppendageShortForm2 }
        \cup { [tag |-> BoloAppendageLongFormCode2, body |-> one] : one \in CheckedBoloAppendageLongForm2 }
        \cup { [tag |-> BoloAppendageMpidFormCode2, body |-> one] : one \in CheckedBoloAppendageMpidForm2 }
        \cup { [tag |-> BoloAppendageIndicatorNoneCode2, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Price Level Attachment Short Form: 6 bytes                      *)
(***************************************************************************)

OddLotPriceLevelAttachmentShortForm2 ==
    [ marketCenterId      : Sample(1),
      side                : Sample(1),
      oddLotPriceShort    : Sample(2),
      sharesAtOddLotPrice : Sample(2) ]

EncodeOddLotPriceLevelAttachmentShortForm2(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceShort
        \o message.sharesAtOddLotPrice

DecodeOddLotPriceLevelAttachmentShortForm2(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceShort == ReadBytes(side.rest, 2) IN IF ~oddLotPriceShort.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceShort.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    Ok([ marketCenterId      |-> marketCenterId.value,
         side                |-> side.value,
         oddLotPriceShort    |-> oddLotPriceShort.value,
         sharesAtOddLotPrice |-> sharesAtOddLotPrice.value ], sharesAtOddLotPrice.rest)

ZeroOddLotPriceLevelAttachmentShortForm2 ==
    [ marketCenterId      |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceShort    |-> [i \in 1 .. 2 |-> 0],
      sharesAtOddLotPrice |-> [i \in 1 .. 2 |-> 0] ]

(* Odd Lot Price Level Attachment Short Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentShortForm2 ==
    { ZeroOddLotPriceLevelAttachmentShortForm2 }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm2 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm2 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm2 EXCEPT !.oddLotPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm2 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Odd Lot Price Level Attachment Long Form: 12 bytes                      *)
(***************************************************************************)

OddLotPriceLevelAttachmentLongForm2 ==
    [ marketCenterId      : Sample(1),
      side                : Sample(1),
      oddLotPriceLong     : Sample(8),
      sharesAtOddLotPrice : Sample(2) ]

EncodeOddLotPriceLevelAttachmentLongForm2(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceLong
        \o message.sharesAtOddLotPrice

DecodeOddLotPriceLevelAttachmentLongForm2(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceLong == ReadBytes(side.rest, 8) IN IF ~oddLotPriceLong.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceLong.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    Ok([ marketCenterId      |-> marketCenterId.value,
         side                |-> side.value,
         oddLotPriceLong     |-> oddLotPriceLong.value,
         sharesAtOddLotPrice |-> sharesAtOddLotPrice.value ], sharesAtOddLotPrice.rest)

ZeroOddLotPriceLevelAttachmentLongForm2 ==
    [ marketCenterId      |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceLong     |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice |-> [i \in 1 .. 2 |-> 0] ]

(* Odd Lot Price Level Attachment Long Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentLongForm2 ==
    { ZeroOddLotPriceLevelAttachmentLongForm2 }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm2 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm2 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm2 EXCEPT !.oddLotPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm2 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Odd Lot Price Level Attachment Adf Mpid Form: 16 bytes                  *)
(***************************************************************************)

OddLotPriceLevelAttachmentAdfMpidForm2 ==
    [ marketCenterId                 : Sample(1),
      side                           : Sample(1),
      oddLotPriceLong                : Sample(8),
      sharesAtOddLotPrice            : Sample(2),
      adfMarketParticipantIdentifier : Sample(4) ]

EncodeOddLotPriceLevelAttachmentAdfMpidForm2(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceLong
        \o message.sharesAtOddLotPrice
        \o message.adfMarketParticipantIdentifier

DecodeOddLotPriceLevelAttachmentAdfMpidForm2(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceLong == ReadBytes(side.rest, 8) IN IF ~oddLotPriceLong.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceLong.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    LET adfMarketParticipantIdentifier == ReadBytes(sharesAtOddLotPrice.rest, 4) IN IF ~adfMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterId                 |-> marketCenterId.value,
         side                           |-> side.value,
         oddLotPriceLong                |-> oddLotPriceLong.value,
         sharesAtOddLotPrice            |-> sharesAtOddLotPrice.value,
         adfMarketParticipantIdentifier |-> adfMarketParticipantIdentifier.value ], adfMarketParticipantIdentifier.rest)

ZeroOddLotPriceLevelAttachmentAdfMpidForm2 ==
    [ marketCenterId                 |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceLong                |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice            |-> [i \in 1 .. 2 |-> 0],
      adfMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Price Level Attachment Adf Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentAdfMpidForm2 ==
    { ZeroOddLotPriceLevelAttachmentAdfMpidForm2 }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm2 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm2 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm2 EXCEPT !.oddLotPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm2 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm2 EXCEPT !.adfMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Odd Lot Attachment Type decides is present                         *)
(***************************************************************************)

OddLotPriceLevelAttachmentShortFormCode2 == 50  \* "2"
OddLotPriceLevelAttachmentLongFormCode2 == 51  \* "3"
OddLotPriceLevelAttachmentAdfMpidFormCode2 == 53  \* "5"
OddLotAttachmentTypeNoneCode2 == 0  \* 

OddLotAttachmentTypeChoice2 ==
    [ tag : {OddLotPriceLevelAttachmentShortFormCode2}, body : OddLotPriceLevelAttachmentShortForm2 ]
        \cup [ tag : {OddLotPriceLevelAttachmentLongFormCode2}, body : OddLotPriceLevelAttachmentLongForm2 ]
        \cup [ tag : {OddLotPriceLevelAttachmentAdfMpidFormCode2}, body : OddLotPriceLevelAttachmentAdfMpidForm2 ]
        \cup [ tag : {OddLotAttachmentTypeNoneCode2}, body : {[empty |-> 0]} ]

EncodeOddLotAttachmentTypeChoice2(message) ==
    CASE message.tag = OddLotPriceLevelAttachmentShortFormCode2 -> EncodeOddLotPriceLevelAttachmentShortForm2(message.body)
      [] message.tag = OddLotPriceLevelAttachmentLongFormCode2 -> EncodeOddLotPriceLevelAttachmentLongForm2(message.body)
      [] message.tag = OddLotPriceLevelAttachmentAdfMpidFormCode2 -> EncodeOddLotPriceLevelAttachmentAdfMpidForm2(message.body)
      [] OTHER -> << >>

DecodeOddLotAttachmentTypeChoice2(tag, bytes) ==
    LET read ==
            CASE tag = OddLotPriceLevelAttachmentShortFormCode2 -> DecodeOddLotPriceLevelAttachmentShortForm2(bytes)
              [] tag = OddLotPriceLevelAttachmentLongFormCode2 -> DecodeOddLotPriceLevelAttachmentLongForm2(bytes)
              [] tag = OddLotPriceLevelAttachmentAdfMpidFormCode2 -> DecodeOddLotPriceLevelAttachmentAdfMpidForm2(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroOddLotAttachmentTypeChoice2 == [tag |-> OddLotPriceLevelAttachmentShortFormCode2, body |-> ZeroOddLotPriceLevelAttachmentShortForm2]

(* Each Odd Lot Attachment Type in turn, at the values the message it names is checked at *)
CheckedOddLotAttachmentTypeChoice2 ==
    { [tag |-> OddLotPriceLevelAttachmentShortFormCode2, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentShortForm2 }
        \cup { [tag |-> OddLotPriceLevelAttachmentLongFormCode2, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentLongForm2 }
        \cup { [tag |-> OddLotPriceLevelAttachmentAdfMpidFormCode2, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentAdfMpidForm2 }
        \cup { [tag |-> OddLotAttachmentTypeNoneCode2, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Combined Quote Message Long Form Message                                *)
(***************************************************************************)

CombinedQuoteMessageLongFormMessage ==
    [ marketCenterOriginator               : Sample(1),
      subMarketCenterId                    : Sample(1),
      sipTimestamp                         : Sample(8),
      timestamp1                           : Sample(8),
      participantToken                     : Sample(8),
      adfTimestamp                         : Sample(8),
      symbolLong                           : Sample(11),
      protectedBidPriceLong                : Sample(8),
      protectedBidSizeLong                 : Sample(4),
      protectedAskPriceLong                : Sample(8),
      protectedAskSizeLong                 : Sample(4),
      quoteCondition                       : Sample(1),
      sipGeneratedUpdateFlag               : Sample(1),
      luldBboIndicator                     : Sample(1),
      retailInterestIndicator              : Sample(1),
      luldNationalBboIndicator             : Sample(1),
      oddLotAttachmentCount                : 0 .. 255,
      nbboAppendageIndicatorChoice         : NbboAppendageIndicatorChoice4,
      finraAdfMpidAppendageIndicatorChoice : FinraAdfMpidAppendageIndicatorChoice,
      boloAppendageIndicatorChoice         : BoloAppendageIndicatorChoice2,
      oddLotAttachmentTypeChoice           : OddLotAttachmentTypeChoice2 ]

EncodeCombinedQuoteMessageLongFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.adfTimestamp
        \o message.symbolLong
        \o message.protectedBidPriceLong
        \o message.protectedBidSizeLong
        \o message.protectedAskPriceLong
        \o message.protectedAskSizeLong
        \o message.quoteCondition
        \o message.sipGeneratedUpdateFlag
        \o message.luldBboIndicator
        \o message.retailInterestIndicator
        \o EncodeUIntBE(message.nbboAppendageIndicatorChoice.tag, 1)
        \o message.luldNationalBboIndicator
        \o EncodeUIntBE(message.finraAdfMpidAppendageIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.boloAppendageIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentTypeChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentCount, 2)
        \o EncodeNbboAppendageIndicatorChoice4(message.nbboAppendageIndicatorChoice)
        \o EncodeFinraAdfMpidAppendageIndicatorChoice(message.finraAdfMpidAppendageIndicatorChoice)
        \o EncodeBoloAppendageIndicatorChoice2(message.boloAppendageIndicatorChoice)
        \o EncodeOddLotAttachmentTypeChoice2(message.oddLotAttachmentTypeChoice)

DecodeCombinedQuoteMessageLongFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET adfTimestamp == ReadBytes(participantToken.rest, 8) IN IF ~adfTimestamp.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(adfTimestamp.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET protectedBidPriceLong == ReadBytes(symbolLong.rest, 8) IN IF ~protectedBidPriceLong.ok THEN Fail ELSE
    LET protectedBidSizeLong == ReadBytes(protectedBidPriceLong.rest, 4) IN IF ~protectedBidSizeLong.ok THEN Fail ELSE
    LET protectedAskPriceLong == ReadBytes(protectedBidSizeLong.rest, 8) IN IF ~protectedAskPriceLong.ok THEN Fail ELSE
    LET protectedAskSizeLong == ReadBytes(protectedAskPriceLong.rest, 4) IN IF ~protectedAskSizeLong.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(protectedAskSizeLong.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET sipGeneratedUpdateFlag == ReadBytes(quoteCondition.rest, 1) IN IF ~sipGeneratedUpdateFlag.ok THEN Fail ELSE
    LET luldBboIndicator == ReadBytes(sipGeneratedUpdateFlag.rest, 1) IN IF ~luldBboIndicator.ok THEN Fail ELSE
    LET retailInterestIndicator == ReadBytes(luldBboIndicator.rest, 1) IN IF ~retailInterestIndicator.ok THEN Fail ELSE
    LET nbboAppendageIndicator == ReadUIntBE(retailInterestIndicator.rest, 1) IN IF ~nbboAppendageIndicator.ok THEN Fail ELSE
    LET luldNationalBboIndicator == ReadBytes(nbboAppendageIndicator.rest, 1) IN IF ~luldNationalBboIndicator.ok THEN Fail ELSE
    LET finraAdfMpidAppendageIndicator == ReadUIntBE(luldNationalBboIndicator.rest, 1) IN IF ~finraAdfMpidAppendageIndicator.ok THEN Fail ELSE
    LET boloAppendageIndicator == ReadUIntBE(finraAdfMpidAppendageIndicator.rest, 1) IN IF ~boloAppendageIndicator.ok THEN Fail ELSE
    LET oddLotAttachmentType == ReadUIntBE(boloAppendageIndicator.rest, 1) IN IF ~oddLotAttachmentType.ok THEN Fail ELSE
    LET oddLotAttachmentCount == ReadUIntBE(oddLotAttachmentType.rest, 2) IN IF ~oddLotAttachmentCount.ok THEN Fail ELSE
    LET nbboAppendageIndicatorChoice == DecodeNbboAppendageIndicatorChoice4(nbboAppendageIndicator.value, oddLotAttachmentCount.rest) IN IF ~nbboAppendageIndicatorChoice.ok THEN Fail ELSE
    LET finraAdfMpidAppendageIndicatorChoice == DecodeFinraAdfMpidAppendageIndicatorChoice(finraAdfMpidAppendageIndicator.value, nbboAppendageIndicatorChoice.rest) IN IF ~finraAdfMpidAppendageIndicatorChoice.ok THEN Fail ELSE
    LET boloAppendageIndicatorChoice == DecodeBoloAppendageIndicatorChoice2(boloAppendageIndicator.value, finraAdfMpidAppendageIndicatorChoice.rest) IN IF ~boloAppendageIndicatorChoice.ok THEN Fail ELSE
    LET oddLotAttachmentTypeChoice == DecodeOddLotAttachmentTypeChoice2(oddLotAttachmentType.value, boloAppendageIndicatorChoice.rest) IN IF ~oddLotAttachmentTypeChoice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator               |-> marketCenterOriginator.value,
         subMarketCenterId                    |-> subMarketCenterId.value,
         sipTimestamp                         |-> sipTimestamp.value,
         timestamp1                           |-> timestamp1.value,
         participantToken                     |-> participantToken.value,
         adfTimestamp                         |-> adfTimestamp.value,
         symbolLong                           |-> symbolLong.value,
         protectedBidPriceLong                |-> protectedBidPriceLong.value,
         protectedBidSizeLong                 |-> protectedBidSizeLong.value,
         protectedAskPriceLong                |-> protectedAskPriceLong.value,
         protectedAskSizeLong                 |-> protectedAskSizeLong.value,
         quoteCondition                       |-> quoteCondition.value,
         sipGeneratedUpdateFlag               |-> sipGeneratedUpdateFlag.value,
         luldBboIndicator                     |-> luldBboIndicator.value,
         retailInterestIndicator              |-> retailInterestIndicator.value,
         luldNationalBboIndicator             |-> luldNationalBboIndicator.value,
         oddLotAttachmentCount                |-> oddLotAttachmentCount.value,
         nbboAppendageIndicatorChoice         |-> nbboAppendageIndicatorChoice.value,
         finraAdfMpidAppendageIndicatorChoice |-> finraAdfMpidAppendageIndicatorChoice.value,
         boloAppendageIndicatorChoice         |-> boloAppendageIndicatorChoice.value,
         oddLotAttachmentTypeChoice           |-> oddLotAttachmentTypeChoice.value ], oddLotAttachmentTypeChoice.rest)

ZeroCombinedQuoteMessageLongFormMessage ==
    [ marketCenterOriginator               |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId                    |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                         |-> [i \in 1 .. 8 |-> 0],
      timestamp1                           |-> [i \in 1 .. 8 |-> 0],
      participantToken                     |-> [i \in 1 .. 8 |-> 0],
      adfTimestamp                         |-> [i \in 1 .. 8 |-> 0],
      symbolLong                           |-> [i \in 1 .. 11 |-> 0],
      protectedBidPriceLong                |-> [i \in 1 .. 8 |-> 0],
      protectedBidSizeLong                 |-> [i \in 1 .. 4 |-> 0],
      protectedAskPriceLong                |-> [i \in 1 .. 8 |-> 0],
      protectedAskSizeLong                 |-> [i \in 1 .. 4 |-> 0],
      quoteCondition                       |-> [i \in 1 .. 1 |-> 0],
      sipGeneratedUpdateFlag               |-> [i \in 1 .. 1 |-> 0],
      luldBboIndicator                     |-> [i \in 1 .. 1 |-> 0],
      retailInterestIndicator              |-> [i \in 1 .. 1 |-> 0],
      luldNationalBboIndicator             |-> [i \in 1 .. 1 |-> 0],
      oddLotAttachmentCount                |-> 0,
      nbboAppendageIndicatorChoice         |-> ZeroNbboAppendageIndicatorChoice4,
      finraAdfMpidAppendageIndicatorChoice |-> ZeroFinraAdfMpidAppendageIndicatorChoice,
      boloAppendageIndicatorChoice         |-> ZeroBoloAppendageIndicatorChoice2,
      oddLotAttachmentTypeChoice           |-> ZeroOddLotAttachmentTypeChoice2 ]

(* Combined Quote Message Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedCombinedQuoteMessageLongFormMessage ==
    { ZeroCombinedQuoteMessageLongFormMessage }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.adfTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.protectedBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.protectedBidSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.protectedAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.protectedAskSizeLong = one] : one \in Sample(4) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.sipGeneratedUpdateFlag = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.luldBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.retailInterestIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.luldNationalBboIndicator = one] : one \in Sample(1) }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.oddLotAttachmentCount = one] : one \in {0, 1, 255} }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.nbboAppendageIndicatorChoice = one] : one \in CheckedNbboAppendageIndicatorChoice4 }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.finraAdfMpidAppendageIndicatorChoice = one] : one \in CheckedFinraAdfMpidAppendageIndicatorChoice }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.boloAppendageIndicatorChoice = one] : one \in CheckedBoloAppendageIndicatorChoice2 }
        \cup { [ZeroCombinedQuoteMessageLongFormMessage EXCEPT !.oddLotAttachmentTypeChoice = one] : one \in CheckedOddLotAttachmentTypeChoice2 }

(***************************************************************************)
(* Bolo Appendage Short Form: 10 bytes                                     *)
(***************************************************************************)

BoloAppendageShortForm3 ==
    [ boloBestBidMarketCenter : Sample(1),
      boloBidPriceShort       : Sample(2),
      boloBidSize             : Sample(2),
      boloBestAskMarketCenter : Sample(1),
      boloAskPriceShort       : Sample(2),
      boloAskSize             : Sample(2) ]

EncodeBoloAppendageShortForm3(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceShort
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceShort
        \o message.boloAskSize

DecodeBoloAppendageShortForm3(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceShort == ReadBytes(boloBestBidMarketCenter.rest, 2) IN IF ~boloBidPriceShort.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceShort.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceShort == ReadBytes(boloBestAskMarketCenter.rest, 2) IN IF ~boloAskPriceShort.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceShort.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter |-> boloBestBidMarketCenter.value,
         boloBidPriceShort       |-> boloBidPriceShort.value,
         boloBidSize             |-> boloBidSize.value,
         boloBestAskMarketCenter |-> boloBestAskMarketCenter.value,
         boloAskPriceShort       |-> boloAskPriceShort.value,
         boloAskSize             |-> boloAskSize.value ], boloAskSize.rest)

ZeroBoloAppendageShortForm3 ==
    [ boloBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceShort       |-> [i \in 1 .. 2 |-> 0],
      boloBidSize             |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceShort       |-> [i \in 1 .. 2 |-> 0],
      boloAskSize             |-> [i \in 1 .. 2 |-> 0] ]

(* Bolo Appendage Short Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageShortForm3 ==
    { ZeroBoloAppendageShortForm3 }
        \cup { [ZeroBoloAppendageShortForm3 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageShortForm3 EXCEPT !.boloBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm3 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm3 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageShortForm3 EXCEPT !.boloAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm3 EXCEPT !.boloAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Bolo Appendage Long Form: 22 bytes                                      *)
(***************************************************************************)

BoloAppendageLongForm3 ==
    [ boloBestBidMarketCenter : Sample(1),
      boloBidPriceLong        : Sample(8),
      boloBidSize             : Sample(2),
      boloBestAskMarketCenter : Sample(1),
      boloAskPriceLong        : Sample(8),
      boloAskSize             : Sample(2) ]

EncodeBoloAppendageLongForm3(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceLong
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceLong
        \o message.boloAskSize

DecodeBoloAppendageLongForm3(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceLong == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPriceLong.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceLong.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceLong == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPriceLong.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceLong.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter |-> boloBestBidMarketCenter.value,
         boloBidPriceLong        |-> boloBidPriceLong.value,
         boloBidSize             |-> boloBidSize.value,
         boloBestAskMarketCenter |-> boloBestAskMarketCenter.value,
         boloAskPriceLong        |-> boloAskPriceLong.value,
         boloAskSize             |-> boloAskSize.value ], boloAskSize.rest)

ZeroBoloAppendageLongForm3 ==
    [ boloBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceLong        |-> [i \in 1 .. 8 |-> 0],
      boloBidSize             |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceLong        |-> [i \in 1 .. 8 |-> 0],
      boloAskSize             |-> [i \in 1 .. 2 |-> 0] ]

(* Bolo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageLongForm3 ==
    { ZeroBoloAppendageLongForm3 }
        \cup { [ZeroBoloAppendageLongForm3 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageLongForm3 EXCEPT !.boloBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageLongForm3 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageLongForm3 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageLongForm3 EXCEPT !.boloAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageLongForm3 EXCEPT !.boloAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Bolo Appendage Mpid Form: 30 bytes                                      *)
(***************************************************************************)

BoloAppendageMpidForm3 ==
    [ boloBestBidMarketCenter                : Sample(1),
      boloBidPriceLong                       : Sample(8),
      boloBidSize                            : Sample(2),
      boloBestAskMarketCenter                : Sample(1),
      boloAskPriceLong                       : Sample(8),
      boloAskSize                            : Sample(2),
      boloBestBidMarketParticipantIdentifier : Sample(4),
      boloBestAskMarketParticipantIdentifier : Sample(4) ]

EncodeBoloAppendageMpidForm3(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceLong
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceLong
        \o message.boloAskSize
        \o message.boloBestBidMarketParticipantIdentifier
        \o message.boloBestAskMarketParticipantIdentifier

DecodeBoloAppendageMpidForm3(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceLong == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPriceLong.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceLong.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceLong == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPriceLong.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceLong.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    LET boloBestBidMarketParticipantIdentifier == ReadBytes(boloAskSize.rest, 4) IN IF ~boloBestBidMarketParticipantIdentifier.ok THEN Fail ELSE
    LET boloBestAskMarketParticipantIdentifier == ReadBytes(boloBestBidMarketParticipantIdentifier.rest, 4) IN IF ~boloBestAskMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter                |-> boloBestBidMarketCenter.value,
         boloBidPriceLong                       |-> boloBidPriceLong.value,
         boloBidSize                            |-> boloBidSize.value,
         boloBestAskMarketCenter                |-> boloBestAskMarketCenter.value,
         boloAskPriceLong                       |-> boloAskPriceLong.value,
         boloAskSize                            |-> boloAskSize.value,
         boloBestBidMarketParticipantIdentifier |-> boloBestBidMarketParticipantIdentifier.value,
         boloBestAskMarketParticipantIdentifier |-> boloBestAskMarketParticipantIdentifier.value ], boloBestAskMarketParticipantIdentifier.rest)

ZeroBoloAppendageMpidForm3 ==
    [ boloBestBidMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceLong                       |-> [i \in 1 .. 8 |-> 0],
      boloBidSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceLong                       |-> [i \in 1 .. 8 |-> 0],
      boloAskSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestBidMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0],
      boloBestAskMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Bolo Appendage Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageMpidForm3 ==
    { ZeroBoloAppendageMpidForm3 }
        \cup { [ZeroBoloAppendageMpidForm3 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm3 EXCEPT !.boloBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm3 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm3 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm3 EXCEPT !.boloAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm3 EXCEPT !.boloAskSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm3 EXCEPT !.boloBestBidMarketParticipantIdentifier = one] : one \in Sample(4) }
        \cup { [ZeroBoloAppendageMpidForm3 EXCEPT !.boloBestAskMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Appendage Indicator decides is present                        *)
(***************************************************************************)

BoloAppendageShortFormCode3 == 50  \* "2"
BoloAppendageLongFormCode3 == 51  \* "3"
BoloAppendageMpidFormCode3 == 53  \* "5"
BoloAppendageIndicatorNoneCode3 == 0  \* 

BoloAppendageIndicatorChoice3 ==
    [ tag : {BoloAppendageShortFormCode3}, body : BoloAppendageShortForm3 ]
        \cup [ tag : {BoloAppendageLongFormCode3}, body : BoloAppendageLongForm3 ]
        \cup [ tag : {BoloAppendageMpidFormCode3}, body : BoloAppendageMpidForm3 ]
        \cup [ tag : {BoloAppendageIndicatorNoneCode3}, body : {[empty |-> 0]} ]

EncodeBoloAppendageIndicatorChoice3(message) ==
    CASE message.tag = BoloAppendageShortFormCode3 -> EncodeBoloAppendageShortForm3(message.body)
      [] message.tag = BoloAppendageLongFormCode3 -> EncodeBoloAppendageLongForm3(message.body)
      [] message.tag = BoloAppendageMpidFormCode3 -> EncodeBoloAppendageMpidForm3(message.body)
      [] OTHER -> << >>

DecodeBoloAppendageIndicatorChoice3(tag, bytes) ==
    LET read ==
            CASE tag = BoloAppendageShortFormCode3 -> DecodeBoloAppendageShortForm3(bytes)
              [] tag = BoloAppendageLongFormCode3 -> DecodeBoloAppendageLongForm3(bytes)
              [] tag = BoloAppendageMpidFormCode3 -> DecodeBoloAppendageMpidForm3(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloAppendageIndicatorChoice3 == [tag |-> BoloAppendageShortFormCode3, body |-> ZeroBoloAppendageShortForm3]

(* Each Bolo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedBoloAppendageIndicatorChoice3 ==
    { [tag |-> BoloAppendageShortFormCode3, body |-> one] : one \in CheckedBoloAppendageShortForm3 }
        \cup { [tag |-> BoloAppendageLongFormCode3, body |-> one] : one \in CheckedBoloAppendageLongForm3 }
        \cup { [tag |-> BoloAppendageMpidFormCode3, body |-> one] : one \in CheckedBoloAppendageMpidForm3 }
        \cup { [tag |-> BoloAppendageIndicatorNoneCode3, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Price Level Attachment Short Form: 6 bytes                      *)
(***************************************************************************)

OddLotPriceLevelAttachmentShortForm3 ==
    [ marketCenterId      : Sample(1),
      side                : Sample(1),
      oddLotPriceShort    : Sample(2),
      sharesAtOddLotPrice : Sample(2) ]

EncodeOddLotPriceLevelAttachmentShortForm3(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceShort
        \o message.sharesAtOddLotPrice

DecodeOddLotPriceLevelAttachmentShortForm3(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceShort == ReadBytes(side.rest, 2) IN IF ~oddLotPriceShort.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceShort.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    Ok([ marketCenterId      |-> marketCenterId.value,
         side                |-> side.value,
         oddLotPriceShort    |-> oddLotPriceShort.value,
         sharesAtOddLotPrice |-> sharesAtOddLotPrice.value ], sharesAtOddLotPrice.rest)

ZeroOddLotPriceLevelAttachmentShortForm3 ==
    [ marketCenterId      |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceShort    |-> [i \in 1 .. 2 |-> 0],
      sharesAtOddLotPrice |-> [i \in 1 .. 2 |-> 0] ]

(* Odd Lot Price Level Attachment Short Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentShortForm3 ==
    { ZeroOddLotPriceLevelAttachmentShortForm3 }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm3 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm3 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm3 EXCEPT !.oddLotPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm3 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Odd Lot Price Level Attachment Long Form: 12 bytes                      *)
(***************************************************************************)

OddLotPriceLevelAttachmentLongForm3 ==
    [ marketCenterId      : Sample(1),
      side                : Sample(1),
      oddLotPriceLong     : Sample(8),
      sharesAtOddLotPrice : Sample(2) ]

EncodeOddLotPriceLevelAttachmentLongForm3(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceLong
        \o message.sharesAtOddLotPrice

DecodeOddLotPriceLevelAttachmentLongForm3(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceLong == ReadBytes(side.rest, 8) IN IF ~oddLotPriceLong.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceLong.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    Ok([ marketCenterId      |-> marketCenterId.value,
         side                |-> side.value,
         oddLotPriceLong     |-> oddLotPriceLong.value,
         sharesAtOddLotPrice |-> sharesAtOddLotPrice.value ], sharesAtOddLotPrice.rest)

ZeroOddLotPriceLevelAttachmentLongForm3 ==
    [ marketCenterId      |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceLong     |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice |-> [i \in 1 .. 2 |-> 0] ]

(* Odd Lot Price Level Attachment Long Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentLongForm3 ==
    { ZeroOddLotPriceLevelAttachmentLongForm3 }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm3 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm3 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm3 EXCEPT !.oddLotPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm3 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Odd Lot Price Level Attachment Adf Mpid Form: 16 bytes                  *)
(***************************************************************************)

OddLotPriceLevelAttachmentAdfMpidForm3 ==
    [ marketCenterId                 : Sample(1),
      side                           : Sample(1),
      oddLotPriceLong                : Sample(8),
      sharesAtOddLotPrice            : Sample(2),
      adfMarketParticipantIdentifier : Sample(4) ]

EncodeOddLotPriceLevelAttachmentAdfMpidForm3(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceLong
        \o message.sharesAtOddLotPrice
        \o message.adfMarketParticipantIdentifier

DecodeOddLotPriceLevelAttachmentAdfMpidForm3(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceLong == ReadBytes(side.rest, 8) IN IF ~oddLotPriceLong.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceLong.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    LET adfMarketParticipantIdentifier == ReadBytes(sharesAtOddLotPrice.rest, 4) IN IF ~adfMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterId                 |-> marketCenterId.value,
         side                           |-> side.value,
         oddLotPriceLong                |-> oddLotPriceLong.value,
         sharesAtOddLotPrice            |-> sharesAtOddLotPrice.value,
         adfMarketParticipantIdentifier |-> adfMarketParticipantIdentifier.value ], adfMarketParticipantIdentifier.rest)

ZeroOddLotPriceLevelAttachmentAdfMpidForm3 ==
    [ marketCenterId                 |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceLong                |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice            |-> [i \in 1 .. 2 |-> 0],
      adfMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Price Level Attachment Adf Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentAdfMpidForm3 ==
    { ZeroOddLotPriceLevelAttachmentAdfMpidForm3 }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm3 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm3 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm3 EXCEPT !.oddLotPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm3 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm3 EXCEPT !.adfMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Odd Lot Attachment Type decides is present                         *)
(***************************************************************************)

OddLotPriceLevelAttachmentShortFormCode3 == 50  \* "2"
OddLotPriceLevelAttachmentLongFormCode3 == 51  \* "3"
OddLotPriceLevelAttachmentAdfMpidFormCode3 == 53  \* "5"
OddLotAttachmentTypeNoneCode3 == 0  \* 

OddLotAttachmentTypeChoice3 ==
    [ tag : {OddLotPriceLevelAttachmentShortFormCode3}, body : OddLotPriceLevelAttachmentShortForm3 ]
        \cup [ tag : {OddLotPriceLevelAttachmentLongFormCode3}, body : OddLotPriceLevelAttachmentLongForm3 ]
        \cup [ tag : {OddLotPriceLevelAttachmentAdfMpidFormCode3}, body : OddLotPriceLevelAttachmentAdfMpidForm3 ]
        \cup [ tag : {OddLotAttachmentTypeNoneCode3}, body : {[empty |-> 0]} ]

EncodeOddLotAttachmentTypeChoice3(message) ==
    CASE message.tag = OddLotPriceLevelAttachmentShortFormCode3 -> EncodeOddLotPriceLevelAttachmentShortForm3(message.body)
      [] message.tag = OddLotPriceLevelAttachmentLongFormCode3 -> EncodeOddLotPriceLevelAttachmentLongForm3(message.body)
      [] message.tag = OddLotPriceLevelAttachmentAdfMpidFormCode3 -> EncodeOddLotPriceLevelAttachmentAdfMpidForm3(message.body)
      [] OTHER -> << >>

DecodeOddLotAttachmentTypeChoice3(tag, bytes) ==
    LET read ==
            CASE tag = OddLotPriceLevelAttachmentShortFormCode3 -> DecodeOddLotPriceLevelAttachmentShortForm3(bytes)
              [] tag = OddLotPriceLevelAttachmentLongFormCode3 -> DecodeOddLotPriceLevelAttachmentLongForm3(bytes)
              [] tag = OddLotPriceLevelAttachmentAdfMpidFormCode3 -> DecodeOddLotPriceLevelAttachmentAdfMpidForm3(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroOddLotAttachmentTypeChoice3 == [tag |-> OddLotPriceLevelAttachmentShortFormCode3, body |-> ZeroOddLotPriceLevelAttachmentShortForm3]

(* Each Odd Lot Attachment Type in turn, at the values the message it names is checked at *)
CheckedOddLotAttachmentTypeChoice3 ==
    { [tag |-> OddLotPriceLevelAttachmentShortFormCode3, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentShortForm3 }
        \cup { [tag |-> OddLotPriceLevelAttachmentLongFormCode3, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentLongForm3 }
        \cup { [tag |-> OddLotPriceLevelAttachmentAdfMpidFormCode3, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentAdfMpidForm3 }
        \cup { [tag |-> OddLotAttachmentTypeNoneCode3, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Quote Message Short Form Message                                *)
(***************************************************************************)

OddLotQuoteMessageShortFormMessage ==
    [ marketCenterOriginator       : Sample(1),
      subMarketCenterId            : Sample(1),
      sipTimestamp                 : Sample(8),
      timestamp1                   : Sample(8),
      participantToken             : Sample(8),
      symbolShort                  : Sample(5),
      sipGeneratedUpdateFlag       : Sample(1),
      oddLotAttachmentCount        : 0 .. 255,
      boloAppendageIndicatorChoice : BoloAppendageIndicatorChoice3,
      oddLotAttachmentTypeChoice   : OddLotAttachmentTypeChoice3 ]

EncodeOddLotQuoteMessageShortFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolShort
        \o message.sipGeneratedUpdateFlag
        \o EncodeUIntBE(message.boloAppendageIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentTypeChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentCount, 2)
        \o EncodeBoloAppendageIndicatorChoice3(message.boloAppendageIndicatorChoice)
        \o EncodeOddLotAttachmentTypeChoice3(message.oddLotAttachmentTypeChoice)

DecodeOddLotQuoteMessageShortFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolShort == ReadBytes(participantToken.rest, 5) IN IF ~symbolShort.ok THEN Fail ELSE
    LET sipGeneratedUpdateFlag == ReadBytes(symbolShort.rest, 1) IN IF ~sipGeneratedUpdateFlag.ok THEN Fail ELSE
    LET boloAppendageIndicator == ReadUIntBE(sipGeneratedUpdateFlag.rest, 1) IN IF ~boloAppendageIndicator.ok THEN Fail ELSE
    LET oddLotAttachmentType == ReadUIntBE(boloAppendageIndicator.rest, 1) IN IF ~oddLotAttachmentType.ok THEN Fail ELSE
    LET oddLotAttachmentCount == ReadUIntBE(oddLotAttachmentType.rest, 2) IN IF ~oddLotAttachmentCount.ok THEN Fail ELSE
    LET boloAppendageIndicatorChoice == DecodeBoloAppendageIndicatorChoice3(boloAppendageIndicator.value, oddLotAttachmentCount.rest) IN IF ~boloAppendageIndicatorChoice.ok THEN Fail ELSE
    LET oddLotAttachmentTypeChoice == DecodeOddLotAttachmentTypeChoice3(oddLotAttachmentType.value, boloAppendageIndicatorChoice.rest) IN IF ~oddLotAttachmentTypeChoice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator       |-> marketCenterOriginator.value,
         subMarketCenterId            |-> subMarketCenterId.value,
         sipTimestamp                 |-> sipTimestamp.value,
         timestamp1                   |-> timestamp1.value,
         participantToken             |-> participantToken.value,
         symbolShort                  |-> symbolShort.value,
         sipGeneratedUpdateFlag       |-> sipGeneratedUpdateFlag.value,
         oddLotAttachmentCount        |-> oddLotAttachmentCount.value,
         boloAppendageIndicatorChoice |-> boloAppendageIndicatorChoice.value,
         oddLotAttachmentTypeChoice   |-> oddLotAttachmentTypeChoice.value ], oddLotAttachmentTypeChoice.rest)

ZeroOddLotQuoteMessageShortFormMessage ==
    [ marketCenterOriginator       |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId            |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                 |-> [i \in 1 .. 8 |-> 0],
      timestamp1                   |-> [i \in 1 .. 8 |-> 0],
      participantToken             |-> [i \in 1 .. 8 |-> 0],
      symbolShort                  |-> [i \in 1 .. 5 |-> 0],
      sipGeneratedUpdateFlag       |-> [i \in 1 .. 1 |-> 0],
      oddLotAttachmentCount        |-> 0,
      boloAppendageIndicatorChoice |-> ZeroBoloAppendageIndicatorChoice3,
      oddLotAttachmentTypeChoice   |-> ZeroOddLotAttachmentTypeChoice3 ]

(* Odd Lot Quote Message Short Form Message at zero, then each field in turn at the values it is checked at *)
CheckedOddLotQuoteMessageShortFormMessage ==
    { ZeroOddLotQuoteMessageShortFormMessage }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.symbolShort = one] : one \in Sample(5) }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.sipGeneratedUpdateFlag = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.oddLotAttachmentCount = one] : one \in {0, 1, 255} }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.boloAppendageIndicatorChoice = one] : one \in CheckedBoloAppendageIndicatorChoice3 }
        \cup { [ZeroOddLotQuoteMessageShortFormMessage EXCEPT !.oddLotAttachmentTypeChoice = one] : one \in CheckedOddLotAttachmentTypeChoice3 }

(***************************************************************************)
(* Bolo Appendage Short Form: 10 bytes                                     *)
(***************************************************************************)

BoloAppendageShortForm4 ==
    [ boloBestBidMarketCenter : Sample(1),
      boloBidPriceShort       : Sample(2),
      boloBidSize             : Sample(2),
      boloBestAskMarketCenter : Sample(1),
      boloAskPriceShort       : Sample(2),
      boloAskSize             : Sample(2) ]

EncodeBoloAppendageShortForm4(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceShort
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceShort
        \o message.boloAskSize

DecodeBoloAppendageShortForm4(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceShort == ReadBytes(boloBestBidMarketCenter.rest, 2) IN IF ~boloBidPriceShort.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceShort.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceShort == ReadBytes(boloBestAskMarketCenter.rest, 2) IN IF ~boloAskPriceShort.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceShort.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter |-> boloBestBidMarketCenter.value,
         boloBidPriceShort       |-> boloBidPriceShort.value,
         boloBidSize             |-> boloBidSize.value,
         boloBestAskMarketCenter |-> boloBestAskMarketCenter.value,
         boloAskPriceShort       |-> boloAskPriceShort.value,
         boloAskSize             |-> boloAskSize.value ], boloAskSize.rest)

ZeroBoloAppendageShortForm4 ==
    [ boloBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceShort       |-> [i \in 1 .. 2 |-> 0],
      boloBidSize             |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceShort       |-> [i \in 1 .. 2 |-> 0],
      boloAskSize             |-> [i \in 1 .. 2 |-> 0] ]

(* Bolo Appendage Short Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageShortForm4 ==
    { ZeroBoloAppendageShortForm4 }
        \cup { [ZeroBoloAppendageShortForm4 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageShortForm4 EXCEPT !.boloBidPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm4 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm4 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageShortForm4 EXCEPT !.boloAskPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageShortForm4 EXCEPT !.boloAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Bolo Appendage Long Form: 22 bytes                                      *)
(***************************************************************************)

BoloAppendageLongForm4 ==
    [ boloBestBidMarketCenter : Sample(1),
      boloBidPriceLong        : Sample(8),
      boloBidSize             : Sample(2),
      boloBestAskMarketCenter : Sample(1),
      boloAskPriceLong        : Sample(8),
      boloAskSize             : Sample(2) ]

EncodeBoloAppendageLongForm4(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceLong
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceLong
        \o message.boloAskSize

DecodeBoloAppendageLongForm4(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceLong == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPriceLong.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceLong.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceLong == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPriceLong.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceLong.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter |-> boloBestBidMarketCenter.value,
         boloBidPriceLong        |-> boloBidPriceLong.value,
         boloBidSize             |-> boloBidSize.value,
         boloBestAskMarketCenter |-> boloBestAskMarketCenter.value,
         boloAskPriceLong        |-> boloAskPriceLong.value,
         boloAskSize             |-> boloAskSize.value ], boloAskSize.rest)

ZeroBoloAppendageLongForm4 ==
    [ boloBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceLong        |-> [i \in 1 .. 8 |-> 0],
      boloBidSize             |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceLong        |-> [i \in 1 .. 8 |-> 0],
      boloAskSize             |-> [i \in 1 .. 2 |-> 0] ]

(* Bolo Appendage Long Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageLongForm4 ==
    { ZeroBoloAppendageLongForm4 }
        \cup { [ZeroBoloAppendageLongForm4 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageLongForm4 EXCEPT !.boloBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageLongForm4 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageLongForm4 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageLongForm4 EXCEPT !.boloAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageLongForm4 EXCEPT !.boloAskSize = one] : one \in Sample(2) }

(***************************************************************************)
(* Bolo Appendage Mpid Form: 30 bytes                                      *)
(***************************************************************************)

BoloAppendageMpidForm4 ==
    [ boloBestBidMarketCenter                : Sample(1),
      boloBidPriceLong                       : Sample(8),
      boloBidSize                            : Sample(2),
      boloBestAskMarketCenter                : Sample(1),
      boloAskPriceLong                       : Sample(8),
      boloAskSize                            : Sample(2),
      boloBestBidMarketParticipantIdentifier : Sample(4),
      boloBestAskMarketParticipantIdentifier : Sample(4) ]

EncodeBoloAppendageMpidForm4(message) ==
    message.boloBestBidMarketCenter
        \o message.boloBidPriceLong
        \o message.boloBidSize
        \o message.boloBestAskMarketCenter
        \o message.boloAskPriceLong
        \o message.boloAskSize
        \o message.boloBestBidMarketParticipantIdentifier
        \o message.boloBestAskMarketParticipantIdentifier

DecodeBoloAppendageMpidForm4(bytes) ==
    LET boloBestBidMarketCenter == ReadBytes(bytes, 1) IN IF ~boloBestBidMarketCenter.ok THEN Fail ELSE
    LET boloBidPriceLong == ReadBytes(boloBestBidMarketCenter.rest, 8) IN IF ~boloBidPriceLong.ok THEN Fail ELSE
    LET boloBidSize == ReadBytes(boloBidPriceLong.rest, 2) IN IF ~boloBidSize.ok THEN Fail ELSE
    LET boloBestAskMarketCenter == ReadBytes(boloBidSize.rest, 1) IN IF ~boloBestAskMarketCenter.ok THEN Fail ELSE
    LET boloAskPriceLong == ReadBytes(boloBestAskMarketCenter.rest, 8) IN IF ~boloAskPriceLong.ok THEN Fail ELSE
    LET boloAskSize == ReadBytes(boloAskPriceLong.rest, 2) IN IF ~boloAskSize.ok THEN Fail ELSE
    LET boloBestBidMarketParticipantIdentifier == ReadBytes(boloAskSize.rest, 4) IN IF ~boloBestBidMarketParticipantIdentifier.ok THEN Fail ELSE
    LET boloBestAskMarketParticipantIdentifier == ReadBytes(boloBestBidMarketParticipantIdentifier.rest, 4) IN IF ~boloBestAskMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ boloBestBidMarketCenter                |-> boloBestBidMarketCenter.value,
         boloBidPriceLong                       |-> boloBidPriceLong.value,
         boloBidSize                            |-> boloBidSize.value,
         boloBestAskMarketCenter                |-> boloBestAskMarketCenter.value,
         boloAskPriceLong                       |-> boloAskPriceLong.value,
         boloAskSize                            |-> boloAskSize.value,
         boloBestBidMarketParticipantIdentifier |-> boloBestBidMarketParticipantIdentifier.value,
         boloBestAskMarketParticipantIdentifier |-> boloBestAskMarketParticipantIdentifier.value ], boloBestAskMarketParticipantIdentifier.rest)

ZeroBoloAppendageMpidForm4 ==
    [ boloBestBidMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloBidPriceLong                       |-> [i \in 1 .. 8 |-> 0],
      boloBidSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestAskMarketCenter                |-> [i \in 1 .. 1 |-> 0],
      boloAskPriceLong                       |-> [i \in 1 .. 8 |-> 0],
      boloAskSize                            |-> [i \in 1 .. 2 |-> 0],
      boloBestBidMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0],
      boloBestAskMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Bolo Appendage Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedBoloAppendageMpidForm4 ==
    { ZeroBoloAppendageMpidForm4 }
        \cup { [ZeroBoloAppendageMpidForm4 EXCEPT !.boloBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm4 EXCEPT !.boloBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm4 EXCEPT !.boloBidSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm4 EXCEPT !.boloBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroBoloAppendageMpidForm4 EXCEPT !.boloAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroBoloAppendageMpidForm4 EXCEPT !.boloAskSize = one] : one \in Sample(2) }
        \cup { [ZeroBoloAppendageMpidForm4 EXCEPT !.boloBestBidMarketParticipantIdentifier = one] : one \in Sample(4) }
        \cup { [ZeroBoloAppendageMpidForm4 EXCEPT !.boloBestAskMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Bolo Appendage Indicator decides is present                        *)
(***************************************************************************)

BoloAppendageShortFormCode4 == 50  \* "2"
BoloAppendageLongFormCode4 == 51  \* "3"
BoloAppendageMpidFormCode4 == 53  \* "5"
BoloAppendageIndicatorNoneCode4 == 0  \* 

BoloAppendageIndicatorChoice4 ==
    [ tag : {BoloAppendageShortFormCode4}, body : BoloAppendageShortForm4 ]
        \cup [ tag : {BoloAppendageLongFormCode4}, body : BoloAppendageLongForm4 ]
        \cup [ tag : {BoloAppendageMpidFormCode4}, body : BoloAppendageMpidForm4 ]
        \cup [ tag : {BoloAppendageIndicatorNoneCode4}, body : {[empty |-> 0]} ]

EncodeBoloAppendageIndicatorChoice4(message) ==
    CASE message.tag = BoloAppendageShortFormCode4 -> EncodeBoloAppendageShortForm4(message.body)
      [] message.tag = BoloAppendageLongFormCode4 -> EncodeBoloAppendageLongForm4(message.body)
      [] message.tag = BoloAppendageMpidFormCode4 -> EncodeBoloAppendageMpidForm4(message.body)
      [] OTHER -> << >>

DecodeBoloAppendageIndicatorChoice4(tag, bytes) ==
    LET read ==
            CASE tag = BoloAppendageShortFormCode4 -> DecodeBoloAppendageShortForm4(bytes)
              [] tag = BoloAppendageLongFormCode4 -> DecodeBoloAppendageLongForm4(bytes)
              [] tag = BoloAppendageMpidFormCode4 -> DecodeBoloAppendageMpidForm4(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBoloAppendageIndicatorChoice4 == [tag |-> BoloAppendageShortFormCode4, body |-> ZeroBoloAppendageShortForm4]

(* Each Bolo Appendage Indicator in turn, at the values the message it names is checked at *)
CheckedBoloAppendageIndicatorChoice4 ==
    { [tag |-> BoloAppendageShortFormCode4, body |-> one] : one \in CheckedBoloAppendageShortForm4 }
        \cup { [tag |-> BoloAppendageLongFormCode4, body |-> one] : one \in CheckedBoloAppendageLongForm4 }
        \cup { [tag |-> BoloAppendageMpidFormCode4, body |-> one] : one \in CheckedBoloAppendageMpidForm4 }
        \cup { [tag |-> BoloAppendageIndicatorNoneCode4, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Price Level Attachment Short Form: 6 bytes                      *)
(***************************************************************************)

OddLotPriceLevelAttachmentShortForm4 ==
    [ marketCenterId      : Sample(1),
      side                : Sample(1),
      oddLotPriceShort    : Sample(2),
      sharesAtOddLotPrice : Sample(2) ]

EncodeOddLotPriceLevelAttachmentShortForm4(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceShort
        \o message.sharesAtOddLotPrice

DecodeOddLotPriceLevelAttachmentShortForm4(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceShort == ReadBytes(side.rest, 2) IN IF ~oddLotPriceShort.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceShort.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    Ok([ marketCenterId      |-> marketCenterId.value,
         side                |-> side.value,
         oddLotPriceShort    |-> oddLotPriceShort.value,
         sharesAtOddLotPrice |-> sharesAtOddLotPrice.value ], sharesAtOddLotPrice.rest)

ZeroOddLotPriceLevelAttachmentShortForm4 ==
    [ marketCenterId      |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceShort    |-> [i \in 1 .. 2 |-> 0],
      sharesAtOddLotPrice |-> [i \in 1 .. 2 |-> 0] ]

(* Odd Lot Price Level Attachment Short Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentShortForm4 ==
    { ZeroOddLotPriceLevelAttachmentShortForm4 }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm4 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm4 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm4 EXCEPT !.oddLotPriceShort = one] : one \in Sample(2) }
        \cup { [ZeroOddLotPriceLevelAttachmentShortForm4 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Odd Lot Price Level Attachment Long Form: 12 bytes                      *)
(***************************************************************************)

OddLotPriceLevelAttachmentLongForm4 ==
    [ marketCenterId      : Sample(1),
      side                : Sample(1),
      oddLotPriceLong     : Sample(8),
      sharesAtOddLotPrice : Sample(2) ]

EncodeOddLotPriceLevelAttachmentLongForm4(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceLong
        \o message.sharesAtOddLotPrice

DecodeOddLotPriceLevelAttachmentLongForm4(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceLong == ReadBytes(side.rest, 8) IN IF ~oddLotPriceLong.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceLong.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    Ok([ marketCenterId      |-> marketCenterId.value,
         side                |-> side.value,
         oddLotPriceLong     |-> oddLotPriceLong.value,
         sharesAtOddLotPrice |-> sharesAtOddLotPrice.value ], sharesAtOddLotPrice.rest)

ZeroOddLotPriceLevelAttachmentLongForm4 ==
    [ marketCenterId      |-> [i \in 1 .. 1 |-> 0],
      side                |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceLong     |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice |-> [i \in 1 .. 2 |-> 0] ]

(* Odd Lot Price Level Attachment Long Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentLongForm4 ==
    { ZeroOddLotPriceLevelAttachmentLongForm4 }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm4 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm4 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm4 EXCEPT !.oddLotPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotPriceLevelAttachmentLongForm4 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }

(***************************************************************************)
(* Odd Lot Price Level Attachment Adf Mpid Form: 16 bytes                  *)
(***************************************************************************)

OddLotPriceLevelAttachmentAdfMpidForm4 ==
    [ marketCenterId                 : Sample(1),
      side                           : Sample(1),
      oddLotPriceLong                : Sample(8),
      sharesAtOddLotPrice            : Sample(2),
      adfMarketParticipantIdentifier : Sample(4) ]

EncodeOddLotPriceLevelAttachmentAdfMpidForm4(message) ==
    message.marketCenterId
        \o message.side
        \o message.oddLotPriceLong
        \o message.sharesAtOddLotPrice
        \o message.adfMarketParticipantIdentifier

DecodeOddLotPriceLevelAttachmentAdfMpidForm4(bytes) ==
    LET marketCenterId == ReadBytes(bytes, 1) IN IF ~marketCenterId.ok THEN Fail ELSE
    LET side == ReadBytes(marketCenterId.rest, 1) IN IF ~side.ok THEN Fail ELSE
    LET oddLotPriceLong == ReadBytes(side.rest, 8) IN IF ~oddLotPriceLong.ok THEN Fail ELSE
    LET sharesAtOddLotPrice == ReadBytes(oddLotPriceLong.rest, 2) IN IF ~sharesAtOddLotPrice.ok THEN Fail ELSE
    LET adfMarketParticipantIdentifier == ReadBytes(sharesAtOddLotPrice.rest, 4) IN IF ~adfMarketParticipantIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterId                 |-> marketCenterId.value,
         side                           |-> side.value,
         oddLotPriceLong                |-> oddLotPriceLong.value,
         sharesAtOddLotPrice            |-> sharesAtOddLotPrice.value,
         adfMarketParticipantIdentifier |-> adfMarketParticipantIdentifier.value ], adfMarketParticipantIdentifier.rest)

ZeroOddLotPriceLevelAttachmentAdfMpidForm4 ==
    [ marketCenterId                 |-> [i \in 1 .. 1 |-> 0],
      side                           |-> [i \in 1 .. 1 |-> 0],
      oddLotPriceLong                |-> [i \in 1 .. 8 |-> 0],
      sharesAtOddLotPrice            |-> [i \in 1 .. 2 |-> 0],
      adfMarketParticipantIdentifier |-> [i \in 1 .. 4 |-> 0] ]

(* Odd Lot Price Level Attachment Adf Mpid Form at zero, then each field in turn at the values it is checked at *)
CheckedOddLotPriceLevelAttachmentAdfMpidForm4 ==
    { ZeroOddLotPriceLevelAttachmentAdfMpidForm4 }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm4 EXCEPT !.marketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm4 EXCEPT !.side = one] : one \in Sample(1) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm4 EXCEPT !.oddLotPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm4 EXCEPT !.sharesAtOddLotPrice = one] : one \in Sample(2) }
        \cup { [ZeroOddLotPriceLevelAttachmentAdfMpidForm4 EXCEPT !.adfMarketParticipantIdentifier = one] : one \in Sample(4) }

(***************************************************************************)
(* What Odd Lot Attachment Type decides is present                         *)
(***************************************************************************)

OddLotPriceLevelAttachmentShortFormCode4 == 50  \* "2"
OddLotPriceLevelAttachmentLongFormCode4 == 51  \* "3"
OddLotPriceLevelAttachmentAdfMpidFormCode4 == 53  \* "5"
OddLotAttachmentTypeNoneCode4 == 0  \* 

OddLotAttachmentTypeChoice4 ==
    [ tag : {OddLotPriceLevelAttachmentShortFormCode4}, body : OddLotPriceLevelAttachmentShortForm4 ]
        \cup [ tag : {OddLotPriceLevelAttachmentLongFormCode4}, body : OddLotPriceLevelAttachmentLongForm4 ]
        \cup [ tag : {OddLotPriceLevelAttachmentAdfMpidFormCode4}, body : OddLotPriceLevelAttachmentAdfMpidForm4 ]
        \cup [ tag : {OddLotAttachmentTypeNoneCode4}, body : {[empty |-> 0]} ]

EncodeOddLotAttachmentTypeChoice4(message) ==
    CASE message.tag = OddLotPriceLevelAttachmentShortFormCode4 -> EncodeOddLotPriceLevelAttachmentShortForm4(message.body)
      [] message.tag = OddLotPriceLevelAttachmentLongFormCode4 -> EncodeOddLotPriceLevelAttachmentLongForm4(message.body)
      [] message.tag = OddLotPriceLevelAttachmentAdfMpidFormCode4 -> EncodeOddLotPriceLevelAttachmentAdfMpidForm4(message.body)
      [] OTHER -> << >>

DecodeOddLotAttachmentTypeChoice4(tag, bytes) ==
    LET read ==
            CASE tag = OddLotPriceLevelAttachmentShortFormCode4 -> DecodeOddLotPriceLevelAttachmentShortForm4(bytes)
              [] tag = OddLotPriceLevelAttachmentLongFormCode4 -> DecodeOddLotPriceLevelAttachmentLongForm4(bytes)
              [] tag = OddLotPriceLevelAttachmentAdfMpidFormCode4 -> DecodeOddLotPriceLevelAttachmentAdfMpidForm4(bytes)
              [] OTHER -> Ok([empty |-> 0], bytes)
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroOddLotAttachmentTypeChoice4 == [tag |-> OddLotPriceLevelAttachmentShortFormCode4, body |-> ZeroOddLotPriceLevelAttachmentShortForm4]

(* Each Odd Lot Attachment Type in turn, at the values the message it names is checked at *)
CheckedOddLotAttachmentTypeChoice4 ==
    { [tag |-> OddLotPriceLevelAttachmentShortFormCode4, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentShortForm4 }
        \cup { [tag |-> OddLotPriceLevelAttachmentLongFormCode4, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentLongForm4 }
        \cup { [tag |-> OddLotPriceLevelAttachmentAdfMpidFormCode4, body |-> one] : one \in CheckedOddLotPriceLevelAttachmentAdfMpidForm4 }
        \cup { [tag |-> OddLotAttachmentTypeNoneCode4, body |-> [empty |-> 0]] }

(***************************************************************************)
(* Odd Lot Quote Message Long Form Message                                 *)
(***************************************************************************)

OddLotQuoteMessageLongFormMessage ==
    [ marketCenterOriginator       : Sample(1),
      subMarketCenterId            : Sample(1),
      sipTimestamp                 : Sample(8),
      timestamp1                   : Sample(8),
      participantToken             : Sample(8),
      adfTimestamp                 : Sample(8),
      symbolLong                   : Sample(11),
      sipGeneratedUpdateFlag       : Sample(1),
      oddLotAttachmentCount        : 0 .. 255,
      boloAppendageIndicatorChoice : BoloAppendageIndicatorChoice4,
      oddLotAttachmentTypeChoice   : OddLotAttachmentTypeChoice4 ]

EncodeOddLotQuoteMessageLongFormMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.adfTimestamp
        \o message.symbolLong
        \o message.sipGeneratedUpdateFlag
        \o EncodeUIntBE(message.boloAppendageIndicatorChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentTypeChoice.tag, 1)
        \o EncodeUIntBE(message.oddLotAttachmentCount, 2)
        \o EncodeBoloAppendageIndicatorChoice4(message.boloAppendageIndicatorChoice)
        \o EncodeOddLotAttachmentTypeChoice4(message.oddLotAttachmentTypeChoice)

DecodeOddLotQuoteMessageLongFormMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET adfTimestamp == ReadBytes(participantToken.rest, 8) IN IF ~adfTimestamp.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(adfTimestamp.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET sipGeneratedUpdateFlag == ReadBytes(symbolLong.rest, 1) IN IF ~sipGeneratedUpdateFlag.ok THEN Fail ELSE
    LET boloAppendageIndicator == ReadUIntBE(sipGeneratedUpdateFlag.rest, 1) IN IF ~boloAppendageIndicator.ok THEN Fail ELSE
    LET oddLotAttachmentType == ReadUIntBE(boloAppendageIndicator.rest, 1) IN IF ~oddLotAttachmentType.ok THEN Fail ELSE
    LET oddLotAttachmentCount == ReadUIntBE(oddLotAttachmentType.rest, 2) IN IF ~oddLotAttachmentCount.ok THEN Fail ELSE
    LET boloAppendageIndicatorChoice == DecodeBoloAppendageIndicatorChoice4(boloAppendageIndicator.value, oddLotAttachmentCount.rest) IN IF ~boloAppendageIndicatorChoice.ok THEN Fail ELSE
    LET oddLotAttachmentTypeChoice == DecodeOddLotAttachmentTypeChoice4(oddLotAttachmentType.value, boloAppendageIndicatorChoice.rest) IN IF ~oddLotAttachmentTypeChoice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator       |-> marketCenterOriginator.value,
         subMarketCenterId            |-> subMarketCenterId.value,
         sipTimestamp                 |-> sipTimestamp.value,
         timestamp1                   |-> timestamp1.value,
         participantToken             |-> participantToken.value,
         adfTimestamp                 |-> adfTimestamp.value,
         symbolLong                   |-> symbolLong.value,
         sipGeneratedUpdateFlag       |-> sipGeneratedUpdateFlag.value,
         oddLotAttachmentCount        |-> oddLotAttachmentCount.value,
         boloAppendageIndicatorChoice |-> boloAppendageIndicatorChoice.value,
         oddLotAttachmentTypeChoice   |-> oddLotAttachmentTypeChoice.value ], oddLotAttachmentTypeChoice.rest)

ZeroOddLotQuoteMessageLongFormMessage ==
    [ marketCenterOriginator       |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId            |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                 |-> [i \in 1 .. 8 |-> 0],
      timestamp1                   |-> [i \in 1 .. 8 |-> 0],
      participantToken             |-> [i \in 1 .. 8 |-> 0],
      adfTimestamp                 |-> [i \in 1 .. 8 |-> 0],
      symbolLong                   |-> [i \in 1 .. 11 |-> 0],
      sipGeneratedUpdateFlag       |-> [i \in 1 .. 1 |-> 0],
      oddLotAttachmentCount        |-> 0,
      boloAppendageIndicatorChoice |-> ZeroBoloAppendageIndicatorChoice4,
      oddLotAttachmentTypeChoice   |-> ZeroOddLotAttachmentTypeChoice4 ]

(* Odd Lot Quote Message Long Form Message at zero, then each field in turn at the values it is checked at *)
CheckedOddLotQuoteMessageLongFormMessage ==
    { ZeroOddLotQuoteMessageLongFormMessage }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.adfTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.sipGeneratedUpdateFlag = one] : one \in Sample(1) }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.oddLotAttachmentCount = one] : one \in {0, 1, 255} }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.boloAppendageIndicatorChoice = one] : one \in CheckedBoloAppendageIndicatorChoice4 }
        \cup { [ZeroOddLotQuoteMessageLongFormMessage EXCEPT !.oddLotAttachmentTypeChoice = one] : one \in CheckedOddLotAttachmentTypeChoice4 }

(***************************************************************************)
(* Quote Message Payload, selected by Quote Message Type                   *)
(***************************************************************************)

UtpQuoteShortFormMessageCode == 69  \* "E"
UtpQuoteLongFormMessageCode == 70  \* "F"
FinraAdfMarketParticipantQuotationMessageCode == 77  \* "M"
CombinedQuoteMessageShortFormMessageCode == 67  \* "C"
CombinedQuoteMessageLongFormMessageCode == 68  \* "D"
OddLotQuoteMessageShortFormMessageCode == 65  \* "A"
OddLotQuoteMessageLongFormMessageCode == 66  \* "B"

QuoteMessagePayload ==
    [ tag : {UtpQuoteShortFormMessageCode}, body : UtpQuoteShortFormMessage ]
        \cup [ tag : {UtpQuoteLongFormMessageCode}, body : UtpQuoteLongFormMessage ]
        \cup [ tag : {FinraAdfMarketParticipantQuotationMessageCode}, body : FinraAdfMarketParticipantQuotationMessage ]
        \cup [ tag : {CombinedQuoteMessageShortFormMessageCode}, body : CombinedQuoteMessageShortFormMessage ]
        \cup [ tag : {CombinedQuoteMessageLongFormMessageCode}, body : CombinedQuoteMessageLongFormMessage ]
        \cup [ tag : {OddLotQuoteMessageShortFormMessageCode}, body : OddLotQuoteMessageShortFormMessage ]
        \cup [ tag : {OddLotQuoteMessageLongFormMessageCode}, body : OddLotQuoteMessageLongFormMessage ]

EncodeQuoteMessagePayload(message) ==
    CASE message.tag = UtpQuoteShortFormMessageCode -> EncodeUtpQuoteShortFormMessage(message.body)
      [] message.tag = UtpQuoteLongFormMessageCode -> EncodeUtpQuoteLongFormMessage(message.body)
      [] message.tag = FinraAdfMarketParticipantQuotationMessageCode -> EncodeFinraAdfMarketParticipantQuotationMessage(message.body)
      [] message.tag = CombinedQuoteMessageShortFormMessageCode -> EncodeCombinedQuoteMessageShortFormMessage(message.body)
      [] message.tag = CombinedQuoteMessageLongFormMessageCode -> EncodeCombinedQuoteMessageLongFormMessage(message.body)
      [] message.tag = OddLotQuoteMessageShortFormMessageCode -> EncodeOddLotQuoteMessageShortFormMessage(message.body)
      [] message.tag = OddLotQuoteMessageLongFormMessageCode -> EncodeOddLotQuoteMessageLongFormMessage(message.body)

DecodeQuoteMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = UtpQuoteShortFormMessageCode -> DecodeUtpQuoteShortFormMessage(bytes)
              [] tag = UtpQuoteLongFormMessageCode -> DecodeUtpQuoteLongFormMessage(bytes)
              [] tag = FinraAdfMarketParticipantQuotationMessageCode -> DecodeFinraAdfMarketParticipantQuotationMessage(bytes)
              [] tag = CombinedQuoteMessageShortFormMessageCode -> DecodeCombinedQuoteMessageShortFormMessage(bytes)
              [] tag = CombinedQuoteMessageLongFormMessageCode -> DecodeCombinedQuoteMessageLongFormMessage(bytes)
              [] tag = OddLotQuoteMessageShortFormMessageCode -> DecodeOddLotQuoteMessageShortFormMessage(bytes)
              [] tag = OddLotQuoteMessageLongFormMessageCode -> DecodeOddLotQuoteMessageLongFormMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroQuoteMessagePayload == [tag |-> UtpQuoteShortFormMessageCode, body |-> ZeroUtpQuoteShortFormMessage]

(* Each Quote Message Payload in turn, at the values the message it names is checked at *)
CheckedQuoteMessagePayload ==
    { [tag |-> UtpQuoteShortFormMessageCode, body |-> one] : one \in CheckedUtpQuoteShortFormMessage }
        \cup { [tag |-> UtpQuoteLongFormMessageCode, body |-> one] : one \in CheckedUtpQuoteLongFormMessage }
        \cup { [tag |-> FinraAdfMarketParticipantQuotationMessageCode, body |-> one] : one \in CheckedFinraAdfMarketParticipantQuotationMessage }
        \cup { [tag |-> CombinedQuoteMessageShortFormMessageCode, body |-> one] : one \in CheckedCombinedQuoteMessageShortFormMessage }
        \cup { [tag |-> CombinedQuoteMessageLongFormMessageCode, body |-> one] : one \in CheckedCombinedQuoteMessageLongFormMessage }
        \cup { [tag |-> OddLotQuoteMessageShortFormMessageCode, body |-> one] : one \in CheckedOddLotQuoteMessageShortFormMessage }
        \cup { [tag |-> OddLotQuoteMessageLongFormMessageCode, body |-> one] : one \in CheckedOddLotQuoteMessageLongFormMessage }

(***************************************************************************)
(* Quote Message                                                           *)
(***************************************************************************)

QuoteMessage ==
    [ quoteMessagePayload : QuoteMessagePayload ]

EncodeQuoteMessage(message) ==
    EncodeUIntBE(message.quoteMessagePayload.tag, 1)
        \o EncodeQuoteMessagePayload(message.quoteMessagePayload)

DecodeQuoteMessage(bytes) ==
    LET quoteMessageType == ReadUIntBE(bytes, 1) IN IF ~quoteMessageType.ok THEN Fail ELSE
    LET quoteMessagePayload == DecodeQuoteMessagePayload(quoteMessageType.value, quoteMessageType.rest) IN IF ~quoteMessagePayload.ok THEN Fail ELSE
    Ok([ quoteMessagePayload |-> quoteMessagePayload.value ], quoteMessagePayload.rest)

ZeroQuoteMessage ==
    [ quoteMessagePayload |-> ZeroQuoteMessagePayload ]

(* Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteMessage ==
    { ZeroQuoteMessage }
        \cup { [ZeroQuoteMessage EXCEPT !.quoteMessagePayload = one] : one \in CheckedQuoteMessagePayload }

(***************************************************************************)
(* General Administrative Message                                          *)
(***************************************************************************)

GeneralAdministrativeMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      text                   : SampleBytes ]

EncodeGeneralAdministrativeMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o EncodeUIntBE(Len(message.text), 2)
        \o message.text

DecodeGeneralAdministrativeMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET textLength == ReadUIntBE(participantToken.rest, 2) IN IF ~textLength.ok THEN Fail ELSE
    LET text == ReadBytes(textLength.rest, textLength.value) IN IF ~text.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         text                   |-> text.value ], text.rest)

ZeroGeneralAdministrativeMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      text                   |-> << >> ]

(* General Administrative Message at zero, then each field in turn at the values it is checked at *)
CheckedGeneralAdministrativeMessage ==
    { ZeroGeneralAdministrativeMessage }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroGeneralAdministrativeMessage EXCEPT !.text = one] : one \in SampleBytes }

(***************************************************************************)
(* Cross Sro Trading Action Message: 56 bytes                              *)
(***************************************************************************)

CrossSroTradingActionMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbolLong                  : Sample(11),
      tradingActionCode           : Sample(1),
      tradingActionSequenceNumber : Sample(4),
      actionTime                  : Sample(8),
      reasonForTheTradingAction   : Sample(6) ]

EncodeCrossSroTradingActionMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.tradingActionCode
        \o message.tradingActionSequenceNumber
        \o message.actionTime
        \o message.reasonForTheTradingAction

DecodeCrossSroTradingActionMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradingActionCode == ReadBytes(symbolLong.rest, 1) IN IF ~tradingActionCode.ok THEN Fail ELSE
    LET tradingActionSequenceNumber == ReadBytes(tradingActionCode.rest, 4) IN IF ~tradingActionSequenceNumber.ok THEN Fail ELSE
    LET actionTime == ReadBytes(tradingActionSequenceNumber.rest, 8) IN IF ~actionTime.ok THEN Fail ELSE
    LET reasonForTheTradingAction == ReadBytes(actionTime.rest, 6) IN IF ~reasonForTheTradingAction.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbolLong                  |-> symbolLong.value,
         tradingActionCode           |-> tradingActionCode.value,
         tradingActionSequenceNumber |-> tradingActionSequenceNumber.value,
         actionTime                  |-> actionTime.value,
         reasonForTheTradingAction   |-> reasonForTheTradingAction.value ], reasonForTheTradingAction.rest)

ZeroCrossSroTradingActionMessage ==
    [ marketCenterOriginator      |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId           |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                |-> [i \in 1 .. 8 |-> 0],
      timestamp1                  |-> [i \in 1 .. 8 |-> 0],
      participantToken            |-> [i \in 1 .. 8 |-> 0],
      symbolLong                  |-> [i \in 1 .. 11 |-> 0],
      tradingActionCode           |-> [i \in 1 .. 1 |-> 0],
      tradingActionSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      actionTime                  |-> [i \in 1 .. 8 |-> 0],
      reasonForTheTradingAction   |-> [i \in 1 .. 6 |-> 0] ]

(* Cross Sro Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedCrossSroTradingActionMessage ==
    { ZeroCrossSroTradingActionMessage }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.tradingActionCode = one] : one \in Sample(1) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.tradingActionSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.actionTime = one] : one \in Sample(8) }
        \cup { [ZeroCrossSroTradingActionMessage EXCEPT !.reasonForTheTradingAction = one] : one \in Sample(6) }

(***************************************************************************)
(* Market Center Trading Action Message: 47 bytes                          *)
(***************************************************************************)

MarketCenterTradingActionMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      symbolLong             : Sample(11),
      tradingActionCode      : Sample(1),
      actionTime             : Sample(8),
      marketCenterIdentifier : Sample(1) ]

EncodeMarketCenterTradingActionMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.tradingActionCode
        \o message.actionTime
        \o message.marketCenterIdentifier

DecodeMarketCenterTradingActionMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradingActionCode == ReadBytes(symbolLong.rest, 1) IN IF ~tradingActionCode.ok THEN Fail ELSE
    LET actionTime == ReadBytes(tradingActionCode.rest, 8) IN IF ~actionTime.ok THEN Fail ELSE
    LET marketCenterIdentifier == ReadBytes(actionTime.rest, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         symbolLong             |-> symbolLong.value,
         tradingActionCode      |-> tradingActionCode.value,
         actionTime             |-> actionTime.value,
         marketCenterIdentifier |-> marketCenterIdentifier.value ], marketCenterIdentifier.rest)

ZeroMarketCenterTradingActionMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      symbolLong             |-> [i \in 1 .. 11 |-> 0],
      tradingActionCode      |-> [i \in 1 .. 1 |-> 0],
      actionTime             |-> [i \in 1 .. 8 |-> 0],
      marketCenterIdentifier |-> [i \in 1 .. 1 |-> 0] ]

(* Market Center Trading Action Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketCenterTradingActionMessage ==
    { ZeroMarketCenterTradingActionMessage }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.tradingActionCode = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.actionTime = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterTradingActionMessage EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }

(***************************************************************************)
(* Issue Symbol Directory Message: 87 bytes                                *)
(***************************************************************************)

IssueSymbolDirectoryMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbolLong                  : Sample(11),
      oldSymbol                   : Sample(11),
      issueName                   : Sample(30),
      issueType                   : Sample(1),
      issueSubtype                : Sample(2),
      marketTier                  : Sample(1),
      authenticity                : Sample(1),
      shortSaleThresholdIndicator : Sample(1),
      roundLotSize                : Sample(2),
      financialStatusIndicator    : Sample(1) ]

EncodeIssueSymbolDirectoryMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.oldSymbol
        \o message.issueName
        \o message.issueType
        \o message.issueSubtype
        \o message.marketTier
        \o message.authenticity
        \o message.shortSaleThresholdIndicator
        \o message.roundLotSize
        \o message.financialStatusIndicator

DecodeIssueSymbolDirectoryMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET oldSymbol == ReadBytes(symbolLong.rest, 11) IN IF ~oldSymbol.ok THEN Fail ELSE
    LET issueName == ReadBytes(oldSymbol.rest, 30) IN IF ~issueName.ok THEN Fail ELSE
    LET issueType == ReadBytes(issueName.rest, 1) IN IF ~issueType.ok THEN Fail ELSE
    LET issueSubtype == ReadBytes(issueType.rest, 2) IN IF ~issueSubtype.ok THEN Fail ELSE
    LET marketTier == ReadBytes(issueSubtype.rest, 1) IN IF ~marketTier.ok THEN Fail ELSE
    LET authenticity == ReadBytes(marketTier.rest, 1) IN IF ~authenticity.ok THEN Fail ELSE
    LET shortSaleThresholdIndicator == ReadBytes(authenticity.rest, 1) IN IF ~shortSaleThresholdIndicator.ok THEN Fail ELSE
    LET roundLotSize == ReadBytes(shortSaleThresholdIndicator.rest, 2) IN IF ~roundLotSize.ok THEN Fail ELSE
    LET financialStatusIndicator == ReadBytes(roundLotSize.rest, 1) IN IF ~financialStatusIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbolLong                  |-> symbolLong.value,
         oldSymbol                   |-> oldSymbol.value,
         issueName                   |-> issueName.value,
         issueType                   |-> issueType.value,
         issueSubtype                |-> issueSubtype.value,
         marketTier                  |-> marketTier.value,
         authenticity                |-> authenticity.value,
         shortSaleThresholdIndicator |-> shortSaleThresholdIndicator.value,
         roundLotSize                |-> roundLotSize.value,
         financialStatusIndicator    |-> financialStatusIndicator.value ], financialStatusIndicator.rest)

ZeroIssueSymbolDirectoryMessage ==
    [ marketCenterOriginator      |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId           |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                |-> [i \in 1 .. 8 |-> 0],
      timestamp1                  |-> [i \in 1 .. 8 |-> 0],
      participantToken            |-> [i \in 1 .. 8 |-> 0],
      symbolLong                  |-> [i \in 1 .. 11 |-> 0],
      oldSymbol                   |-> [i \in 1 .. 11 |-> 0],
      issueName                   |-> [i \in 1 .. 30 |-> 0],
      issueType                   |-> [i \in 1 .. 1 |-> 0],
      issueSubtype                |-> [i \in 1 .. 2 |-> 0],
      marketTier                  |-> [i \in 1 .. 1 |-> 0],
      authenticity                |-> [i \in 1 .. 1 |-> 0],
      shortSaleThresholdIndicator |-> [i \in 1 .. 1 |-> 0],
      roundLotSize                |-> [i \in 1 .. 2 |-> 0],
      financialStatusIndicator    |-> [i \in 1 .. 1 |-> 0] ]

(* Issue Symbol Directory Message at zero, then each field in turn at the values it is checked at *)
CheckedIssueSymbolDirectoryMessage ==
    { ZeroIssueSymbolDirectoryMessage }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.oldSymbol = one] : one \in Sample(11) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.issueName = one] : one \in Sample(30) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.issueType = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.issueSubtype = one] : one \in Sample(2) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.marketTier = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.authenticity = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.shortSaleThresholdIndicator = one] : one \in Sample(1) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.roundLotSize = one] : one \in Sample(2) }
        \cup { [ZeroIssueSymbolDirectoryMessage EXCEPT !.financialStatusIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Reg Sho Short Sale Price Test Restricted Indicator Message: 38 bytes    *)
(***************************************************************************)

RegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      symbolLong             : Sample(11),
      regShoAction           : Sample(1) ]

EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.regShoAction

DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET regShoAction == ReadBytes(symbolLong.rest, 1) IN IF ~regShoAction.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         symbolLong             |-> symbolLong.value,
         regShoAction           |-> regShoAction.value ], regShoAction.rest)

ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      symbolLong             |-> [i \in 1 .. 11 |-> 0],
      regShoAction           |-> [i \in 1 .. 1 |-> 0] ]

(* Reg Sho Short Sale Price Test Restricted Indicator Message at zero, then each field in turn at the values it is checked at *)
CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    { ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroRegShoShortSalePriceTestRestrictedIndicatorMessage EXCEPT !.regShoAction = one] : one \in Sample(1) }

(***************************************************************************)
(* Limit Up Limit Down Price Band Message: 62 bytes                        *)
(***************************************************************************)

LimitUpLimitDownPriceBandMessage ==
    [ marketCenterOriginator     : Sample(1),
      subMarketCenterId          : Sample(1),
      sipTimestamp               : Sample(8),
      timestamp1                 : Sample(8),
      participantToken           : Sample(8),
      symbolLong                 : Sample(11),
      luldPriceBandIndicator     : Sample(1),
      luldPriceBandEffectiveTime : Sample(8),
      limitDownPrice             : Sample(8),
      limitUpPrice               : Sample(8) ]

EncodeLimitUpLimitDownPriceBandMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.luldPriceBandIndicator
        \o message.luldPriceBandEffectiveTime
        \o message.limitDownPrice
        \o message.limitUpPrice

DecodeLimitUpLimitDownPriceBandMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET luldPriceBandIndicator == ReadBytes(symbolLong.rest, 1) IN IF ~luldPriceBandIndicator.ok THEN Fail ELSE
    LET luldPriceBandEffectiveTime == ReadBytes(luldPriceBandIndicator.rest, 8) IN IF ~luldPriceBandEffectiveTime.ok THEN Fail ELSE
    LET limitDownPrice == ReadBytes(luldPriceBandEffectiveTime.rest, 8) IN IF ~limitDownPrice.ok THEN Fail ELSE
    LET limitUpPrice == ReadBytes(limitDownPrice.rest, 8) IN IF ~limitUpPrice.ok THEN Fail ELSE
    Ok([ marketCenterOriginator     |-> marketCenterOriginator.value,
         subMarketCenterId          |-> subMarketCenterId.value,
         sipTimestamp               |-> sipTimestamp.value,
         timestamp1                 |-> timestamp1.value,
         participantToken           |-> participantToken.value,
         symbolLong                 |-> symbolLong.value,
         luldPriceBandIndicator     |-> luldPriceBandIndicator.value,
         luldPriceBandEffectiveTime |-> luldPriceBandEffectiveTime.value,
         limitDownPrice             |-> limitDownPrice.value,
         limitUpPrice               |-> limitUpPrice.value ], limitUpPrice.rest)

ZeroLimitUpLimitDownPriceBandMessage ==
    [ marketCenterOriginator     |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId          |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp               |-> [i \in 1 .. 8 |-> 0],
      timestamp1                 |-> [i \in 1 .. 8 |-> 0],
      participantToken           |-> [i \in 1 .. 8 |-> 0],
      symbolLong                 |-> [i \in 1 .. 11 |-> 0],
      luldPriceBandIndicator     |-> [i \in 1 .. 1 |-> 0],
      luldPriceBandEffectiveTime |-> [i \in 1 .. 8 |-> 0],
      limitDownPrice             |-> [i \in 1 .. 8 |-> 0],
      limitUpPrice               |-> [i \in 1 .. 8 |-> 0] ]

(* Limit Up Limit Down Price Band Message at zero, then each field in turn at the values it is checked at *)
CheckedLimitUpLimitDownPriceBandMessage ==
    { ZeroLimitUpLimitDownPriceBandMessage }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.luldPriceBandIndicator = one] : one \in Sample(1) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.luldPriceBandEffectiveTime = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.limitDownPrice = one] : one \in Sample(8) }
        \cup { [ZeroLimitUpLimitDownPriceBandMessage EXCEPT !.limitUpPrice = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Wide Circuit Breaker Decline Level Message: 50 bytes             *)
(***************************************************************************)

MarketWideCircuitBreakerDeclineLevelMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8),
      mwcbLevel1             : Sample(8),
      mwcbLevel2             : Sample(8),
      mwcbLevel3             : Sample(8) ]

EncodeMarketWideCircuitBreakerDeclineLevelMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.mwcbLevel1
        \o message.mwcbLevel2
        \o message.mwcbLevel3

DecodeMarketWideCircuitBreakerDeclineLevelMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET mwcbLevel1 == ReadBytes(participantToken.rest, 8) IN IF ~mwcbLevel1.ok THEN Fail ELSE
    LET mwcbLevel2 == ReadBytes(mwcbLevel1.rest, 8) IN IF ~mwcbLevel2.ok THEN Fail ELSE
    LET mwcbLevel3 == ReadBytes(mwcbLevel2.rest, 8) IN IF ~mwcbLevel3.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value,
         mwcbLevel1             |-> mwcbLevel1.value,
         mwcbLevel2             |-> mwcbLevel2.value,
         mwcbLevel3             |-> mwcbLevel3.value ], mwcbLevel3.rest)

ZeroMarketWideCircuitBreakerDeclineLevelMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel1             |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel2             |-> [i \in 1 .. 8 |-> 0],
      mwcbLevel3             |-> [i \in 1 .. 8 |-> 0] ]

(* Market Wide Circuit Breaker Decline Level Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketWideCircuitBreakerDeclineLevelMessage ==
    { ZeroMarketWideCircuitBreakerDeclineLevelMessage }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.mwcbLevel1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.mwcbLevel2 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerDeclineLevelMessage EXCEPT !.mwcbLevel3 = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Wide Circuit Breaker Status Message: 27 bytes                    *)
(***************************************************************************)

MarketWideCircuitBreakerStatusMessage ==
    [ marketCenterOriginator   : Sample(1),
      subMarketCenterId        : Sample(1),
      sipTimestamp             : Sample(8),
      timestamp1               : Sample(8),
      participantToken         : Sample(8),
      mwcbStatusLevelIndicator : Sample(1) ]

EncodeMarketWideCircuitBreakerStatusMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.mwcbStatusLevelIndicator

DecodeMarketWideCircuitBreakerStatusMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET mwcbStatusLevelIndicator == ReadBytes(participantToken.rest, 1) IN IF ~mwcbStatusLevelIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator   |-> marketCenterOriginator.value,
         subMarketCenterId        |-> subMarketCenterId.value,
         sipTimestamp             |-> sipTimestamp.value,
         timestamp1               |-> timestamp1.value,
         participantToken         |-> participantToken.value,
         mwcbStatusLevelIndicator |-> mwcbStatusLevelIndicator.value ], mwcbStatusLevelIndicator.rest)

ZeroMarketWideCircuitBreakerStatusMessage ==
    [ marketCenterOriginator   |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId        |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp             |-> [i \in 1 .. 8 |-> 0],
      timestamp1               |-> [i \in 1 .. 8 |-> 0],
      participantToken         |-> [i \in 1 .. 8 |-> 0],
      mwcbStatusLevelIndicator |-> [i \in 1 .. 1 |-> 0] ]

(* Market Wide Circuit Breaker Status Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketWideCircuitBreakerStatusMessage ==
    { ZeroMarketWideCircuitBreakerStatusMessage }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroMarketWideCircuitBreakerStatusMessage EXCEPT !.mwcbStatusLevelIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Auction Collar Message: 66 bytes                                        *)
(***************************************************************************)

AuctionCollarMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbolLong                  : Sample(11),
      tradingActionSequenceNumber : Sample(4),
      collarReferencePrice        : Sample(8),
      collarUpPrice               : Sample(8),
      collarDownPrice             : Sample(8),
      collarExtensionIndicator    : Sample(1) ]

EncodeAuctionCollarMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.tradingActionSequenceNumber
        \o message.collarReferencePrice
        \o message.collarUpPrice
        \o message.collarDownPrice
        \o message.collarExtensionIndicator

DecodeAuctionCollarMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET tradingActionSequenceNumber == ReadBytes(symbolLong.rest, 4) IN IF ~tradingActionSequenceNumber.ok THEN Fail ELSE
    LET collarReferencePrice == ReadBytes(tradingActionSequenceNumber.rest, 8) IN IF ~collarReferencePrice.ok THEN Fail ELSE
    LET collarUpPrice == ReadBytes(collarReferencePrice.rest, 8) IN IF ~collarUpPrice.ok THEN Fail ELSE
    LET collarDownPrice == ReadBytes(collarUpPrice.rest, 8) IN IF ~collarDownPrice.ok THEN Fail ELSE
    LET collarExtensionIndicator == ReadBytes(collarDownPrice.rest, 1) IN IF ~collarExtensionIndicator.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbolLong                  |-> symbolLong.value,
         tradingActionSequenceNumber |-> tradingActionSequenceNumber.value,
         collarReferencePrice        |-> collarReferencePrice.value,
         collarUpPrice               |-> collarUpPrice.value,
         collarDownPrice             |-> collarDownPrice.value,
         collarExtensionIndicator    |-> collarExtensionIndicator.value ], collarExtensionIndicator.rest)

ZeroAuctionCollarMessage ==
    [ marketCenterOriginator      |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId           |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                |-> [i \in 1 .. 8 |-> 0],
      timestamp1                  |-> [i \in 1 .. 8 |-> 0],
      participantToken            |-> [i \in 1 .. 8 |-> 0],
      symbolLong                  |-> [i \in 1 .. 11 |-> 0],
      tradingActionSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      collarReferencePrice        |-> [i \in 1 .. 8 |-> 0],
      collarUpPrice               |-> [i \in 1 .. 8 |-> 0],
      collarDownPrice             |-> [i \in 1 .. 8 |-> 0],
      collarExtensionIndicator    |-> [i \in 1 .. 1 |-> 0] ]

(* Auction Collar Message at zero, then each field in turn at the values it is checked at *)
CheckedAuctionCollarMessage ==
    { ZeroAuctionCollarMessage }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.tradingActionSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarReferencePrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarUpPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarDownPrice = one] : one \in Sample(8) }
        \cup { [ZeroAuctionCollarMessage EXCEPT !.collarExtensionIndicator = one] : one \in Sample(1) }

(***************************************************************************)
(* Market Center Close Recap: 33 bytes                                     *)
(***************************************************************************)

MarketCenterCloseRecap ==
    [ marketCenterIdentifier : Sample(1),
      marketCenterBidPrice   : Sample(8),
      marketCenterBidSize    : Sample(8),
      marketCenterAskPrice   : Sample(8),
      marketCenterAskSize    : Sample(8) ]

EncodeMarketCenterCloseRecap(message) ==
    message.marketCenterIdentifier
        \o message.marketCenterBidPrice
        \o message.marketCenterBidSize
        \o message.marketCenterAskPrice
        \o message.marketCenterAskSize

DecodeMarketCenterCloseRecap(bytes) ==
    LET marketCenterIdentifier == ReadBytes(bytes, 1) IN IF ~marketCenterIdentifier.ok THEN Fail ELSE
    LET marketCenterBidPrice == ReadBytes(marketCenterIdentifier.rest, 8) IN IF ~marketCenterBidPrice.ok THEN Fail ELSE
    LET marketCenterBidSize == ReadBytes(marketCenterBidPrice.rest, 8) IN IF ~marketCenterBidSize.ok THEN Fail ELSE
    LET marketCenterAskPrice == ReadBytes(marketCenterBidSize.rest, 8) IN IF ~marketCenterAskPrice.ok THEN Fail ELSE
    LET marketCenterAskSize == ReadBytes(marketCenterAskPrice.rest, 8) IN IF ~marketCenterAskSize.ok THEN Fail ELSE
    Ok([ marketCenterIdentifier |-> marketCenterIdentifier.value,
         marketCenterBidPrice   |-> marketCenterBidPrice.value,
         marketCenterBidSize    |-> marketCenterBidSize.value,
         marketCenterAskPrice   |-> marketCenterAskPrice.value,
         marketCenterAskSize    |-> marketCenterAskSize.value ], marketCenterAskSize.rest)

ZeroMarketCenterCloseRecap ==
    [ marketCenterIdentifier |-> [i \in 1 .. 1 |-> 0],
      marketCenterBidPrice   |-> [i \in 1 .. 8 |-> 0],
      marketCenterBidSize    |-> [i \in 1 .. 8 |-> 0],
      marketCenterAskPrice   |-> [i \in 1 .. 8 |-> 0],
      marketCenterAskSize    |-> [i \in 1 .. 8 |-> 0] ]

(* Market Center Close Recap at zero, then each field in turn at the values it is checked at *)
CheckedMarketCenterCloseRecap ==
    { ZeroMarketCenterCloseRecap }
        \cup { [ZeroMarketCenterCloseRecap EXCEPT !.marketCenterIdentifier = one] : one \in Sample(1) }
        \cup { [ZeroMarketCenterCloseRecap EXCEPT !.marketCenterBidPrice = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterCloseRecap EXCEPT !.marketCenterBidSize = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterCloseRecap EXCEPT !.marketCenterAskPrice = one] : one \in Sample(8) }
        \cup { [ZeroMarketCenterCloseRecap EXCEPT !.marketCenterAskSize = one] : one \in Sample(8) }

(* A run of Market Center Close Recap, written one after another *)
RECURSIVE EncodeMarketCenterCloseRecapList(_)
EncodeMarketCenterCloseRecapList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketCenterCloseRecap(Head(messages)) \o EncodeMarketCenterCloseRecapList(Tail(messages))

(* As many Market Center Close Recap as the field that counts them says *)
RECURSIVE ReadMarketCenterCloseRecapList(_, _)
ReadMarketCenterCloseRecapList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketCenterCloseRecap(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketCenterCloseRecapList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Center Close Recap of each kind, for the lists that carry them *)
OneMarketCenterCloseRecap == { ZeroMarketCenterCloseRecap }

(***************************************************************************)
(* Session Close Recap Message                                             *)
(***************************************************************************)

SessionCloseRecapMessage ==
    [ marketCenterOriginator      : Sample(1),
      subMarketCenterId           : Sample(1),
      sipTimestamp                : Sample(8),
      timestamp1                  : Sample(8),
      participantToken            : Sample(8),
      symbolLong                  : Sample(11),
      nationalBestBidMarketCenter : Sample(1),
      nationalBestBidPriceLong    : Sample(8),
      nationalBestBidSize         : Sample(8),
      nationalBestAskMarketCenter : Sample(1),
      nationalBestAskPriceLong    : Sample(8),
      nationalBestAskSize         : Sample(8),
      specialCondition            : Sample(1),
      marketCenterCloseRecap      : SampleLists(OneMarketCenterCloseRecap) ]

EncodeSessionCloseRecapMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken
        \o message.symbolLong
        \o message.nationalBestBidMarketCenter
        \o message.nationalBestBidPriceLong
        \o message.nationalBestBidSize
        \o message.nationalBestAskMarketCenter
        \o message.nationalBestAskPriceLong
        \o message.nationalBestAskSize
        \o message.specialCondition
        \o EncodeUIntBE(Len(message.marketCenterCloseRecap), 2)
        \o EncodeMarketCenterCloseRecapList(message.marketCenterCloseRecap)

DecodeSessionCloseRecapMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    LET symbolLong == ReadBytes(participantToken.rest, 11) IN IF ~symbolLong.ok THEN Fail ELSE
    LET nationalBestBidMarketCenter == ReadBytes(symbolLong.rest, 1) IN IF ~nationalBestBidMarketCenter.ok THEN Fail ELSE
    LET nationalBestBidPriceLong == ReadBytes(nationalBestBidMarketCenter.rest, 8) IN IF ~nationalBestBidPriceLong.ok THEN Fail ELSE
    LET nationalBestBidSize == ReadBytes(nationalBestBidPriceLong.rest, 8) IN IF ~nationalBestBidSize.ok THEN Fail ELSE
    LET nationalBestAskMarketCenter == ReadBytes(nationalBestBidSize.rest, 1) IN IF ~nationalBestAskMarketCenter.ok THEN Fail ELSE
    LET nationalBestAskPriceLong == ReadBytes(nationalBestAskMarketCenter.rest, 8) IN IF ~nationalBestAskPriceLong.ok THEN Fail ELSE
    LET nationalBestAskSize == ReadBytes(nationalBestAskPriceLong.rest, 8) IN IF ~nationalBestAskSize.ok THEN Fail ELSE
    LET specialCondition == ReadBytes(nationalBestAskSize.rest, 1) IN IF ~specialCondition.ok THEN Fail ELSE
    LET numberOfMarketCenterAttachments == ReadUIntBE(specialCondition.rest, 2) IN IF ~numberOfMarketCenterAttachments.ok THEN Fail ELSE
    LET marketCenterCloseRecap == ReadMarketCenterCloseRecapList(numberOfMarketCenterAttachments.rest, numberOfMarketCenterAttachments.value) IN IF ~marketCenterCloseRecap.ok THEN Fail ELSE
    Ok([ marketCenterOriginator      |-> marketCenterOriginator.value,
         subMarketCenterId           |-> subMarketCenterId.value,
         sipTimestamp                |-> sipTimestamp.value,
         timestamp1                  |-> timestamp1.value,
         participantToken            |-> participantToken.value,
         symbolLong                  |-> symbolLong.value,
         nationalBestBidMarketCenter |-> nationalBestBidMarketCenter.value,
         nationalBestBidPriceLong    |-> nationalBestBidPriceLong.value,
         nationalBestBidSize         |-> nationalBestBidSize.value,
         nationalBestAskMarketCenter |-> nationalBestAskMarketCenter.value,
         nationalBestAskPriceLong    |-> nationalBestAskPriceLong.value,
         nationalBestAskSize         |-> nationalBestAskSize.value,
         specialCondition            |-> specialCondition.value,
         marketCenterCloseRecap      |-> marketCenterCloseRecap.value ], marketCenterCloseRecap.rest)

ZeroSessionCloseRecapMessage ==
    [ marketCenterOriginator      |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId           |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp                |-> [i \in 1 .. 8 |-> 0],
      timestamp1                  |-> [i \in 1 .. 8 |-> 0],
      participantToken            |-> [i \in 1 .. 8 |-> 0],
      symbolLong                  |-> [i \in 1 .. 11 |-> 0],
      nationalBestBidMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestBidPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestBidSize         |-> [i \in 1 .. 8 |-> 0],
      nationalBestAskMarketCenter |-> [i \in 1 .. 1 |-> 0],
      nationalBestAskPriceLong    |-> [i \in 1 .. 8 |-> 0],
      nationalBestAskSize         |-> [i \in 1 .. 8 |-> 0],
      specialCondition            |-> [i \in 1 .. 1 |-> 0],
      marketCenterCloseRecap      |-> << >> ]

(* Session Close Recap Message at zero, then each field in turn at the values it is checked at *)
CheckedSessionCloseRecapMessage ==
    { ZeroSessionCloseRecapMessage }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.participantToken = one] : one \in Sample(8) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.symbolLong = one] : one \in Sample(11) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.nationalBestBidMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.nationalBestBidPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.nationalBestBidSize = one] : one \in Sample(8) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.nationalBestAskMarketCenter = one] : one \in Sample(1) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.nationalBestAskPriceLong = one] : one \in Sample(8) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.nationalBestAskSize = one] : one \in Sample(8) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.specialCondition = one] : one \in Sample(1) }
        \cup { [ZeroSessionCloseRecapMessage EXCEPT !.marketCenterCloseRecap = one] : one \in SampleLists(OneMarketCenterCloseRecap) }

(***************************************************************************)
(* Administrative Message Payload, selected by Administrative Message Type *)
(***************************************************************************)

GeneralAdministrativeMessageCode == 65  \* "A"
CrossSroTradingActionMessageCode == 72  \* "H"
MarketCenterTradingActionMessageCode == 75  \* "K"
IssueSymbolDirectoryMessageCode == 66  \* "B"
RegShoShortSalePriceTestRestrictedIndicatorMessageCode == 86  \* "V"
LimitUpLimitDownPriceBandMessageCode == 80  \* "P"
MarketWideCircuitBreakerDeclineLevelMessageCode == 67  \* "C"
MarketWideCircuitBreakerStatusMessageCode == 68  \* "D"
AuctionCollarMessageCode == 69  \* "E"
SessionCloseRecapMessageCode == 82  \* "R"

AdministrativeMessagePayload ==
    [ tag : {GeneralAdministrativeMessageCode}, body : GeneralAdministrativeMessage ]
        \cup [ tag : {CrossSroTradingActionMessageCode}, body : CrossSroTradingActionMessage ]
        \cup [ tag : {MarketCenterTradingActionMessageCode}, body : MarketCenterTradingActionMessage ]
        \cup [ tag : {IssueSymbolDirectoryMessageCode}, body : IssueSymbolDirectoryMessage ]
        \cup [ tag : {RegShoShortSalePriceTestRestrictedIndicatorMessageCode}, body : RegShoShortSalePriceTestRestrictedIndicatorMessage ]
        \cup [ tag : {LimitUpLimitDownPriceBandMessageCode}, body : LimitUpLimitDownPriceBandMessage ]
        \cup [ tag : {MarketWideCircuitBreakerDeclineLevelMessageCode}, body : MarketWideCircuitBreakerDeclineLevelMessage ]
        \cup [ tag : {MarketWideCircuitBreakerStatusMessageCode}, body : MarketWideCircuitBreakerStatusMessage ]
        \cup [ tag : {AuctionCollarMessageCode}, body : AuctionCollarMessage ]
        \cup [ tag : {SessionCloseRecapMessageCode}, body : SessionCloseRecapMessage ]

EncodeAdministrativeMessagePayload(message) ==
    CASE message.tag = GeneralAdministrativeMessageCode -> EncodeGeneralAdministrativeMessage(message.body)
      [] message.tag = CrossSroTradingActionMessageCode -> EncodeCrossSroTradingActionMessage(message.body)
      [] message.tag = MarketCenterTradingActionMessageCode -> EncodeMarketCenterTradingActionMessage(message.body)
      [] message.tag = IssueSymbolDirectoryMessageCode -> EncodeIssueSymbolDirectoryMessage(message.body)
      [] message.tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message.body)
      [] message.tag = LimitUpLimitDownPriceBandMessageCode -> EncodeLimitUpLimitDownPriceBandMessage(message.body)
      [] message.tag = MarketWideCircuitBreakerDeclineLevelMessageCode -> EncodeMarketWideCircuitBreakerDeclineLevelMessage(message.body)
      [] message.tag = MarketWideCircuitBreakerStatusMessageCode -> EncodeMarketWideCircuitBreakerStatusMessage(message.body)
      [] message.tag = AuctionCollarMessageCode -> EncodeAuctionCollarMessage(message.body)
      [] message.tag = SessionCloseRecapMessageCode -> EncodeSessionCloseRecapMessage(message.body)

DecodeAdministrativeMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = GeneralAdministrativeMessageCode -> DecodeGeneralAdministrativeMessage(bytes)
              [] tag = CrossSroTradingActionMessageCode -> DecodeCrossSroTradingActionMessage(bytes)
              [] tag = MarketCenterTradingActionMessageCode -> DecodeMarketCenterTradingActionMessage(bytes)
              [] tag = IssueSymbolDirectoryMessageCode -> DecodeIssueSymbolDirectoryMessage(bytes)
              [] tag = RegShoShortSalePriceTestRestrictedIndicatorMessageCode -> DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(bytes)
              [] tag = LimitUpLimitDownPriceBandMessageCode -> DecodeLimitUpLimitDownPriceBandMessage(bytes)
              [] tag = MarketWideCircuitBreakerDeclineLevelMessageCode -> DecodeMarketWideCircuitBreakerDeclineLevelMessage(bytes)
              [] tag = MarketWideCircuitBreakerStatusMessageCode -> DecodeMarketWideCircuitBreakerStatusMessage(bytes)
              [] tag = AuctionCollarMessageCode -> DecodeAuctionCollarMessage(bytes)
              [] tag = SessionCloseRecapMessageCode -> DecodeSessionCloseRecapMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroAdministrativeMessagePayload == [tag |-> GeneralAdministrativeMessageCode, body |-> ZeroGeneralAdministrativeMessage]

(* Each Administrative Message Payload in turn, at the values the message it names is checked at *)
CheckedAdministrativeMessagePayload ==
    { [tag |-> GeneralAdministrativeMessageCode, body |-> one] : one \in CheckedGeneralAdministrativeMessage }
        \cup { [tag |-> CrossSroTradingActionMessageCode, body |-> one] : one \in CheckedCrossSroTradingActionMessage }
        \cup { [tag |-> MarketCenterTradingActionMessageCode, body |-> one] : one \in CheckedMarketCenterTradingActionMessage }
        \cup { [tag |-> IssueSymbolDirectoryMessageCode, body |-> one] : one \in CheckedIssueSymbolDirectoryMessage }
        \cup { [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> one] : one \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage }
        \cup { [tag |-> LimitUpLimitDownPriceBandMessageCode, body |-> one] : one \in CheckedLimitUpLimitDownPriceBandMessage }
        \cup { [tag |-> MarketWideCircuitBreakerDeclineLevelMessageCode, body |-> one] : one \in CheckedMarketWideCircuitBreakerDeclineLevelMessage }
        \cup { [tag |-> MarketWideCircuitBreakerStatusMessageCode, body |-> one] : one \in CheckedMarketWideCircuitBreakerStatusMessage }
        \cup { [tag |-> AuctionCollarMessageCode, body |-> one] : one \in CheckedAuctionCollarMessage }
        \cup { [tag |-> SessionCloseRecapMessageCode, body |-> one] : one \in CheckedSessionCloseRecapMessage }

(***************************************************************************)
(* Administrative Message                                                  *)
(***************************************************************************)

AdministrativeMessage ==
    [ administrativeMessagePayload : AdministrativeMessagePayload ]

EncodeAdministrativeMessage(message) ==
    EncodeUIntBE(message.administrativeMessagePayload.tag, 1)
        \o EncodeAdministrativeMessagePayload(message.administrativeMessagePayload)

DecodeAdministrativeMessage(bytes) ==
    LET administrativeMessageType == ReadUIntBE(bytes, 1) IN IF ~administrativeMessageType.ok THEN Fail ELSE
    LET administrativeMessagePayload == DecodeAdministrativeMessagePayload(administrativeMessageType.value, administrativeMessageType.rest) IN IF ~administrativeMessagePayload.ok THEN Fail ELSE
    Ok([ administrativeMessagePayload |-> administrativeMessagePayload.value ], administrativeMessagePayload.rest)

ZeroAdministrativeMessage ==
    [ administrativeMessagePayload |-> ZeroAdministrativeMessagePayload ]

(* Administrative Message at zero, then each field in turn at the values it is checked at *)
CheckedAdministrativeMessage ==
    { ZeroAdministrativeMessage }
        \cup { [ZeroAdministrativeMessage EXCEPT !.administrativeMessagePayload = one] : one \in CheckedAdministrativeMessagePayload }

(***************************************************************************)
(* Start Of Day Message: 26 bytes                                          *)
(***************************************************************************)

StartOfDayMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeStartOfDayMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeStartOfDayMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroStartOfDayMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* Start Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedStartOfDayMessage ==
    { ZeroStartOfDayMessage }
        \cup { [ZeroStartOfDayMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroStartOfDayMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Day Message: 26 bytes                                            *)
(***************************************************************************)

EndOfDayMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeEndOfDayMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeEndOfDayMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroEndOfDayMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Day Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfDayMessage ==
    { ZeroEndOfDayMessage }
        \cup { [ZeroEndOfDayMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroEndOfDayMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Session Open Message: 26 bytes                                   *)
(***************************************************************************)

MarketSessionOpenMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeMarketSessionOpenMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeMarketSessionOpenMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroMarketSessionOpenMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* Market Session Open Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSessionOpenMessage ==
    { ZeroMarketSessionOpenMessage }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketSessionOpenMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Session Close Message: 26 bytes                                  *)
(***************************************************************************)

MarketSessionCloseMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeMarketSessionCloseMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeMarketSessionCloseMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroMarketSessionCloseMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* Market Session Close Message at zero, then each field in turn at the values it is checked at *)
CheckedMarketSessionCloseMessage ==
    { ZeroMarketSessionCloseMessage }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroMarketSessionCloseMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* End Of Transmissions Message: 26 bytes                                  *)
(***************************************************************************)

EndOfTransmissionsMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeEndOfTransmissionsMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeEndOfTransmissionsMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroEndOfTransmissionsMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* End Of Transmissions Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTransmissionsMessage ==
    { ZeroEndOfTransmissionsMessage }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroEndOfTransmissionsMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* Quote Wipe Out Message: 26 bytes                                        *)
(***************************************************************************)

QuoteWipeOutMessage ==
    [ marketCenterOriginator : Sample(1),
      subMarketCenterId      : Sample(1),
      sipTimestamp           : Sample(8),
      timestamp1             : Sample(8),
      participantToken       : Sample(8) ]

EncodeQuoteWipeOutMessage(message) ==
    message.marketCenterOriginator
        \o message.subMarketCenterId
        \o message.sipTimestamp
        \o message.timestamp1
        \o message.participantToken

DecodeQuoteWipeOutMessage(bytes) ==
    LET marketCenterOriginator == ReadBytes(bytes, 1) IN IF ~marketCenterOriginator.ok THEN Fail ELSE
    LET subMarketCenterId == ReadBytes(marketCenterOriginator.rest, 1) IN IF ~subMarketCenterId.ok THEN Fail ELSE
    LET sipTimestamp == ReadBytes(subMarketCenterId.rest, 8) IN IF ~sipTimestamp.ok THEN Fail ELSE
    LET timestamp1 == ReadBytes(sipTimestamp.rest, 8) IN IF ~timestamp1.ok THEN Fail ELSE
    LET participantToken == ReadBytes(timestamp1.rest, 8) IN IF ~participantToken.ok THEN Fail ELSE
    Ok([ marketCenterOriginator |-> marketCenterOriginator.value,
         subMarketCenterId      |-> subMarketCenterId.value,
         sipTimestamp           |-> sipTimestamp.value,
         timestamp1             |-> timestamp1.value,
         participantToken       |-> participantToken.value ], participantToken.rest)

ZeroQuoteWipeOutMessage ==
    [ marketCenterOriginator |-> [i \in 1 .. 1 |-> 0],
      subMarketCenterId      |-> [i \in 1 .. 1 |-> 0],
      sipTimestamp           |-> [i \in 1 .. 8 |-> 0],
      timestamp1             |-> [i \in 1 .. 8 |-> 0],
      participantToken       |-> [i \in 1 .. 8 |-> 0] ]

(* Quote Wipe Out Message at zero, then each field in turn at the values it is checked at *)
CheckedQuoteWipeOutMessage ==
    { ZeroQuoteWipeOutMessage }
        \cup { [ZeroQuoteWipeOutMessage EXCEPT !.marketCenterOriginator = one] : one \in Sample(1) }
        \cup { [ZeroQuoteWipeOutMessage EXCEPT !.subMarketCenterId = one] : one \in Sample(1) }
        \cup { [ZeroQuoteWipeOutMessage EXCEPT !.sipTimestamp = one] : one \in Sample(8) }
        \cup { [ZeroQuoteWipeOutMessage EXCEPT !.timestamp1 = one] : one \in Sample(8) }
        \cup { [ZeroQuoteWipeOutMessage EXCEPT !.participantToken = one] : one \in Sample(8) }

(***************************************************************************)
(* Control Message Payload, selected by Control Message Type               *)
(***************************************************************************)

StartOfDayMessageCode == 73  \* "I"
EndOfDayMessageCode == 74  \* "J"
MarketSessionOpenMessageCode == 79  \* "O"
MarketSessionCloseMessageCode == 67  \* "C"
EndOfTransmissionsMessageCode == 90  \* "Z"
QuoteWipeOutMessageCode == 80  \* "P"

ControlMessagePayload ==
    [ tag : {StartOfDayMessageCode}, body : StartOfDayMessage ]
        \cup [ tag : {EndOfDayMessageCode}, body : EndOfDayMessage ]
        \cup [ tag : {MarketSessionOpenMessageCode}, body : MarketSessionOpenMessage ]
        \cup [ tag : {MarketSessionCloseMessageCode}, body : MarketSessionCloseMessage ]
        \cup [ tag : {EndOfTransmissionsMessageCode}, body : EndOfTransmissionsMessage ]
        \cup [ tag : {QuoteWipeOutMessageCode}, body : QuoteWipeOutMessage ]

EncodeControlMessagePayload(message) ==
    CASE message.tag = StartOfDayMessageCode -> EncodeStartOfDayMessage(message.body)
      [] message.tag = EndOfDayMessageCode -> EncodeEndOfDayMessage(message.body)
      [] message.tag = MarketSessionOpenMessageCode -> EncodeMarketSessionOpenMessage(message.body)
      [] message.tag = MarketSessionCloseMessageCode -> EncodeMarketSessionCloseMessage(message.body)
      [] message.tag = EndOfTransmissionsMessageCode -> EncodeEndOfTransmissionsMessage(message.body)
      [] message.tag = QuoteWipeOutMessageCode -> EncodeQuoteWipeOutMessage(message.body)

DecodeControlMessagePayload(tag, bytes) ==
    LET read ==
            CASE tag = StartOfDayMessageCode -> DecodeStartOfDayMessage(bytes)
              [] tag = EndOfDayMessageCode -> DecodeEndOfDayMessage(bytes)
              [] tag = MarketSessionOpenMessageCode -> DecodeMarketSessionOpenMessage(bytes)
              [] tag = MarketSessionCloseMessageCode -> DecodeMarketSessionCloseMessage(bytes)
              [] tag = EndOfTransmissionsMessageCode -> DecodeEndOfTransmissionsMessage(bytes)
              [] tag = QuoteWipeOutMessageCode -> DecodeQuoteWipeOutMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroControlMessagePayload == [tag |-> StartOfDayMessageCode, body |-> ZeroStartOfDayMessage]

(* Each Control Message Payload in turn, at the values the message it names is checked at *)
CheckedControlMessagePayload ==
    { [tag |-> StartOfDayMessageCode, body |-> one] : one \in CheckedStartOfDayMessage }
        \cup { [tag |-> EndOfDayMessageCode, body |-> one] : one \in CheckedEndOfDayMessage }
        \cup { [tag |-> MarketSessionOpenMessageCode, body |-> one] : one \in CheckedMarketSessionOpenMessage }
        \cup { [tag |-> MarketSessionCloseMessageCode, body |-> one] : one \in CheckedMarketSessionCloseMessage }
        \cup { [tag |-> EndOfTransmissionsMessageCode, body |-> one] : one \in CheckedEndOfTransmissionsMessage }
        \cup { [tag |-> QuoteWipeOutMessageCode, body |-> one] : one \in CheckedQuoteWipeOutMessage }

(***************************************************************************)
(* Control Message                                                         *)
(***************************************************************************)

ControlMessage ==
    [ controlMessagePayload : ControlMessagePayload ]

EncodeControlMessage(message) ==
    EncodeUIntBE(message.controlMessagePayload.tag, 1)
        \o EncodeControlMessagePayload(message.controlMessagePayload)

DecodeControlMessage(bytes) ==
    LET controlMessageType == ReadUIntBE(bytes, 1) IN IF ~controlMessageType.ok THEN Fail ELSE
    LET controlMessagePayload == DecodeControlMessagePayload(controlMessageType.value, controlMessageType.rest) IN IF ~controlMessagePayload.ok THEN Fail ELSE
    Ok([ controlMessagePayload |-> controlMessagePayload.value ], controlMessagePayload.rest)

ZeroControlMessage ==
    [ controlMessagePayload |-> ZeroControlMessagePayload ]

(* Control Message at zero, then each field in turn at the values it is checked at *)
CheckedControlMessage ==
    { ZeroControlMessage }
        \cup { [ZeroControlMessage EXCEPT !.controlMessagePayload = one] : one \in CheckedControlMessagePayload }

(***************************************************************************)
(* Category Payload, selected by Message Category                          *)
(***************************************************************************)

QuoteMessageCode == 81  \* "Q"
AdministrativeMessageCode == 65  \* "A"
ControlMessageCode == 67  \* "C"

CategoryPayload ==
    [ tag : {QuoteMessageCode}, body : QuoteMessage ]
        \cup [ tag : {AdministrativeMessageCode}, body : AdministrativeMessage ]
        \cup [ tag : {ControlMessageCode}, body : ControlMessage ]

EncodeCategoryPayload(message) ==
    CASE message.tag = QuoteMessageCode -> EncodeQuoteMessage(message.body)
      [] message.tag = AdministrativeMessageCode -> EncodeAdministrativeMessage(message.body)
      [] message.tag = ControlMessageCode -> EncodeControlMessage(message.body)

DecodeCategoryPayload(tag, bytes) ==
    LET read ==
            CASE tag = QuoteMessageCode -> DecodeQuoteMessage(bytes)
              [] tag = AdministrativeMessageCode -> DecodeAdministrativeMessage(bytes)
              [] tag = ControlMessageCode -> DecodeControlMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroCategoryPayload == [tag |-> QuoteMessageCode, body |-> ZeroQuoteMessage]

(* Each Category Payload in turn, at the values the message it names is checked at *)
CheckedCategoryPayload ==
    { [tag |-> QuoteMessageCode, body |-> one] : one \in CheckedQuoteMessage }
        \cup { [tag |-> AdministrativeMessageCode, body |-> one] : one \in CheckedAdministrativeMessage }
        \cup { [tag |-> ControlMessageCode, body |-> one] : one \in CheckedControlMessage }

(***************************************************************************)
(* Message                                                                 *)
(***************************************************************************)

Message ==
    [ messageLength   : 0 .. 255,
      version         : Sample(1),
      categoryPayload : CategoryPayload ]

EncodeMessage(message) ==
    EncodeUIntBE(message.messageLength, 2)
        \o message.version
        \o EncodeUIntBE(message.categoryPayload.tag, 1)
        \o EncodeCategoryPayload(message.categoryPayload)

DecodeMessage(bytes) ==
    LET messageLength == ReadUIntBE(bytes, 2) IN IF ~messageLength.ok THEN Fail ELSE
    LET version == ReadBytes(messageLength.rest, 1) IN IF ~version.ok THEN Fail ELSE
    LET messageCategory == ReadUIntBE(version.rest, 1) IN IF ~messageCategory.ok THEN Fail ELSE
    LET categoryPayload == DecodeCategoryPayload(messageCategory.value, messageCategory.rest) IN IF ~categoryPayload.ok THEN Fail ELSE
    Ok([ messageLength   |-> messageLength.value,
         version         |-> version.value,
         categoryPayload |-> categoryPayload.value ], categoryPayload.rest)

ZeroMessage ==
    [ messageLength   |-> 0,
      version         |-> [i \in 1 .. 1 |-> 0],
      categoryPayload |-> ZeroCategoryPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.messageLength = one] : one \in {0, 1, 255} }
        \cup { [ZeroMessage EXCEPT !.version = one] : one \in Sample(1) }
        \cup { [ZeroMessage EXCEPT !.categoryPayload = one] : one \in CheckedCategoryPayload }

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
    { [ZeroMessage EXCEPT !.categoryPayload = [tag |-> QuoteMessageCode, body |-> ZeroQuoteMessage]],
      [ZeroMessage EXCEPT !.categoryPayload = [tag |-> AdministrativeMessageCode, body |-> ZeroAdministrativeMessage]],
      [ZeroMessage EXCEPT !.categoryPayload = [tag |-> ControlMessageCode, body |-> ZeroControlMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ session        : Sample(10),
      sequenceNumber : Sample(8),
      message        : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.session
        \o message.sequenceNumber
        \o EncodeUIntBE(Len(message.message), 2)
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET session == ReadBytes(bytes, 10) IN IF ~session.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(session.rest, 8) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET messageCount == ReadUIntBE(sequenceNumber.rest, 2) IN IF ~messageCount.ok THEN Fail ELSE
    LET message == ReadMessageList(messageCount.rest, messageCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ session        |-> session.value,
         sequenceNumber |-> sequenceNumber.value,
         message        |-> message.value ], message.rest)

ZeroPacket ==
    [ session        |-> [i \in 1 .. 10 |-> 0],
      sequenceNumber |-> [i \in 1 .. 8 |-> 0],
      message        |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.session = one] : one \in Sample(10) }
        \cup { [ZeroPacket EXCEPT !.sequenceNumber = one] : one \in Sample(8) }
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

(* Every National Bbo Appendage Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageShortForm ==
    \A message \in CheckedNationalBboAppendageShortForm :
        LET read == DecodeNationalBboAppendageShortForm(EncodeNationalBboAppendageShortForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Bbo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageLongForm ==
    \A message \in CheckedNationalBboAppendageLongForm :
        LET read == DecodeNationalBboAppendageLongForm(EncodeNationalBboAppendageLongForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Utp Quote Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUtpQuoteShortFormMessage ==
    \A message \in CheckedUtpQuoteShortFormMessage :
        LET read == DecodeUtpQuoteShortFormMessage(EncodeUtpQuoteShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Bbo Appendage Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageShortForm2 ==
    \A message \in CheckedNationalBboAppendageShortForm2 :
        LET read == DecodeNationalBboAppendageShortForm2(EncodeNationalBboAppendageShortForm2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Bbo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageLongForm2 ==
    \A message \in CheckedNationalBboAppendageLongForm2 :
        LET read == DecodeNationalBboAppendageLongForm2(EncodeNationalBboAppendageLongForm2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Utp Quote Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUtpQuoteLongFormMessage ==
    \A message \in CheckedUtpQuoteLongFormMessage :
        LET read == DecodeUtpQuoteLongFormMessage(EncodeUtpQuoteLongFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Finra Adf Market Participant Quotation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFinraAdfMarketParticipantQuotationMessage ==
    \A message \in CheckedFinraAdfMarketParticipantQuotationMessage :
        LET read == DecodeFinraAdfMarketParticipantQuotationMessage(EncodeFinraAdfMarketParticipantQuotationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Bbo Appendage Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageShortForm3 ==
    \A message \in CheckedNationalBboAppendageShortForm3 :
        LET read == DecodeNationalBboAppendageShortForm3(EncodeNationalBboAppendageShortForm3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Bbo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageLongForm3 ==
    \A message \in CheckedNationalBboAppendageLongForm3 :
        LET read == DecodeNationalBboAppendageLongForm3(EncodeNationalBboAppendageLongForm3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageShortForm ==
    \A message \in CheckedBoloAppendageShortForm :
        LET read == DecodeBoloAppendageShortForm(EncodeBoloAppendageShortForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageLongForm ==
    \A message \in CheckedBoloAppendageLongForm :
        LET read == DecodeBoloAppendageLongForm(EncodeBoloAppendageLongForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageMpidForm ==
    \A message \in CheckedBoloAppendageMpidForm :
        LET read == DecodeBoloAppendageMpidForm(EncodeBoloAppendageMpidForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentShortForm ==
    \A message \in CheckedOddLotPriceLevelAttachmentShortForm :
        LET read == DecodeOddLotPriceLevelAttachmentShortForm(EncodeOddLotPriceLevelAttachmentShortForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentLongForm ==
    \A message \in CheckedOddLotPriceLevelAttachmentLongForm :
        LET read == DecodeOddLotPriceLevelAttachmentLongForm(EncodeOddLotPriceLevelAttachmentLongForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Adf Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentAdfMpidForm ==
    \A message \in CheckedOddLotPriceLevelAttachmentAdfMpidForm :
        LET read == DecodeOddLotPriceLevelAttachmentAdfMpidForm(EncodeOddLotPriceLevelAttachmentAdfMpidForm(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Combined Quote Message Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCombinedQuoteMessageShortFormMessage ==
    \A message \in CheckedCombinedQuoteMessageShortFormMessage :
        LET read == DecodeCombinedQuoteMessageShortFormMessage(EncodeCombinedQuoteMessageShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Bbo Appendage Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageShortForm4 ==
    \A message \in CheckedNationalBboAppendageShortForm4 :
        LET read == DecodeNationalBboAppendageShortForm4(EncodeNationalBboAppendageShortForm4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every National Bbo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripNationalBboAppendageLongForm4 ==
    \A message \in CheckedNationalBboAppendageLongForm4 :
        LET read == DecodeNationalBboAppendageLongForm4(EncodeNationalBboAppendageLongForm4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Finra Adf Mpid Appendage decodes back to what was encoded, and leaves nothing over *)
RoundTripFinraAdfMpidAppendage ==
    \A message \in CheckedFinraAdfMpidAppendage :
        LET read == DecodeFinraAdfMpidAppendage(EncodeFinraAdfMpidAppendage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageShortForm2 ==
    \A message \in CheckedBoloAppendageShortForm2 :
        LET read == DecodeBoloAppendageShortForm2(EncodeBoloAppendageShortForm2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageLongForm2 ==
    \A message \in CheckedBoloAppendageLongForm2 :
        LET read == DecodeBoloAppendageLongForm2(EncodeBoloAppendageLongForm2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageMpidForm2 ==
    \A message \in CheckedBoloAppendageMpidForm2 :
        LET read == DecodeBoloAppendageMpidForm2(EncodeBoloAppendageMpidForm2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentShortForm2 ==
    \A message \in CheckedOddLotPriceLevelAttachmentShortForm2 :
        LET read == DecodeOddLotPriceLevelAttachmentShortForm2(EncodeOddLotPriceLevelAttachmentShortForm2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentLongForm2 ==
    \A message \in CheckedOddLotPriceLevelAttachmentLongForm2 :
        LET read == DecodeOddLotPriceLevelAttachmentLongForm2(EncodeOddLotPriceLevelAttachmentLongForm2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Adf Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentAdfMpidForm2 ==
    \A message \in CheckedOddLotPriceLevelAttachmentAdfMpidForm2 :
        LET read == DecodeOddLotPriceLevelAttachmentAdfMpidForm2(EncodeOddLotPriceLevelAttachmentAdfMpidForm2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Combined Quote Message Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCombinedQuoteMessageLongFormMessage ==
    \A message \in CheckedCombinedQuoteMessageLongFormMessage :
        LET read == DecodeCombinedQuoteMessageLongFormMessage(EncodeCombinedQuoteMessageLongFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageShortForm3 ==
    \A message \in CheckedBoloAppendageShortForm3 :
        LET read == DecodeBoloAppendageShortForm3(EncodeBoloAppendageShortForm3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageLongForm3 ==
    \A message \in CheckedBoloAppendageLongForm3 :
        LET read == DecodeBoloAppendageLongForm3(EncodeBoloAppendageLongForm3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageMpidForm3 ==
    \A message \in CheckedBoloAppendageMpidForm3 :
        LET read == DecodeBoloAppendageMpidForm3(EncodeBoloAppendageMpidForm3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentShortForm3 ==
    \A message \in CheckedOddLotPriceLevelAttachmentShortForm3 :
        LET read == DecodeOddLotPriceLevelAttachmentShortForm3(EncodeOddLotPriceLevelAttachmentShortForm3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentLongForm3 ==
    \A message \in CheckedOddLotPriceLevelAttachmentLongForm3 :
        LET read == DecodeOddLotPriceLevelAttachmentLongForm3(EncodeOddLotPriceLevelAttachmentLongForm3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Adf Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentAdfMpidForm3 ==
    \A message \in CheckedOddLotPriceLevelAttachmentAdfMpidForm3 :
        LET read == DecodeOddLotPriceLevelAttachmentAdfMpidForm3(EncodeOddLotPriceLevelAttachmentAdfMpidForm3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Quote Message Short Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotQuoteMessageShortFormMessage ==
    \A message \in CheckedOddLotQuoteMessageShortFormMessage :
        LET read == DecodeOddLotQuoteMessageShortFormMessage(EncodeOddLotQuoteMessageShortFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageShortForm4 ==
    \A message \in CheckedBoloAppendageShortForm4 :
        LET read == DecodeBoloAppendageShortForm4(EncodeBoloAppendageShortForm4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageLongForm4 ==
    \A message \in CheckedBoloAppendageLongForm4 :
        LET read == DecodeBoloAppendageLongForm4(EncodeBoloAppendageLongForm4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bolo Appendage Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripBoloAppendageMpidForm4 ==
    \A message \in CheckedBoloAppendageMpidForm4 :
        LET read == DecodeBoloAppendageMpidForm4(EncodeBoloAppendageMpidForm4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Short Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentShortForm4 ==
    \A message \in CheckedOddLotPriceLevelAttachmentShortForm4 :
        LET read == DecodeOddLotPriceLevelAttachmentShortForm4(EncodeOddLotPriceLevelAttachmentShortForm4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Long Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentLongForm4 ==
    \A message \in CheckedOddLotPriceLevelAttachmentLongForm4 :
        LET read == DecodeOddLotPriceLevelAttachmentLongForm4(EncodeOddLotPriceLevelAttachmentLongForm4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Price Level Attachment Adf Mpid Form decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotPriceLevelAttachmentAdfMpidForm4 ==
    \A message \in CheckedOddLotPriceLevelAttachmentAdfMpidForm4 :
        LET read == DecodeOddLotPriceLevelAttachmentAdfMpidForm4(EncodeOddLotPriceLevelAttachmentAdfMpidForm4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Odd Lot Quote Message Long Form Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOddLotQuoteMessageLongFormMessage ==
    \A message \in CheckedOddLotQuoteMessageLongFormMessage :
        LET read == DecodeOddLotQuoteMessageLongFormMessage(EncodeOddLotQuoteMessageLongFormMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteMessage ==
    \A message \in CheckedQuoteMessage :
        LET read == DecodeQuoteMessage(EncodeQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every General Administrative Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGeneralAdministrativeMessage ==
    \A message \in CheckedGeneralAdministrativeMessage :
        LET read == DecodeGeneralAdministrativeMessage(EncodeGeneralAdministrativeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cross Sro Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCrossSroTradingActionMessage ==
    \A message \in CheckedCrossSroTradingActionMessage :
        LET read == DecodeCrossSroTradingActionMessage(EncodeCrossSroTradingActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Center Trading Action Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketCenterTradingActionMessage ==
    \A message \in CheckedMarketCenterTradingActionMessage :
        LET read == DecodeMarketCenterTradingActionMessage(EncodeMarketCenterTradingActionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Issue Symbol Directory Message decodes back to what was encoded, and leaves nothing over *)
RoundTripIssueSymbolDirectoryMessage ==
    \A message \in CheckedIssueSymbolDirectoryMessage :
        LET read == DecodeIssueSymbolDirectoryMessage(EncodeIssueSymbolDirectoryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Reg Sho Short Sale Price Test Restricted Indicator Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    \A message \in CheckedRegShoShortSalePriceTestRestrictedIndicatorMessage :
        LET read == DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Limit Up Limit Down Price Band Message decodes back to what was encoded, and leaves nothing over *)
RoundTripLimitUpLimitDownPriceBandMessage ==
    \A message \in CheckedLimitUpLimitDownPriceBandMessage :
        LET read == DecodeLimitUpLimitDownPriceBandMessage(EncodeLimitUpLimitDownPriceBandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Wide Circuit Breaker Decline Level Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketWideCircuitBreakerDeclineLevelMessage ==
    \A message \in CheckedMarketWideCircuitBreakerDeclineLevelMessage :
        LET read == DecodeMarketWideCircuitBreakerDeclineLevelMessage(EncodeMarketWideCircuitBreakerDeclineLevelMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Wide Circuit Breaker Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketWideCircuitBreakerStatusMessage ==
    \A message \in CheckedMarketWideCircuitBreakerStatusMessage :
        LET read == DecodeMarketWideCircuitBreakerStatusMessage(EncodeMarketWideCircuitBreakerStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Auction Collar Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAuctionCollarMessage ==
    \A message \in CheckedAuctionCollarMessage :
        LET read == DecodeAuctionCollarMessage(EncodeAuctionCollarMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Center Close Recap decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketCenterCloseRecap ==
    \A message \in CheckedMarketCenterCloseRecap :
        LET read == DecodeMarketCenterCloseRecap(EncodeMarketCenterCloseRecap(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Session Close Recap Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSessionCloseRecapMessage ==
    \A message \in CheckedSessionCloseRecapMessage :
        LET read == DecodeSessionCloseRecapMessage(EncodeSessionCloseRecapMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Administrative Message decodes back to what was encoded, and leaves nothing over *)
RoundTripAdministrativeMessage ==
    \A message \in CheckedAdministrativeMessage :
        LET read == DecodeAdministrativeMessage(EncodeAdministrativeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Start Of Day Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStartOfDayMessage ==
    \A message \in CheckedStartOfDayMessage :
        LET read == DecodeStartOfDayMessage(EncodeStartOfDayMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Day Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfDayMessage ==
    \A message \in CheckedEndOfDayMessage :
        LET read == DecodeEndOfDayMessage(EncodeEndOfDayMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Session Open Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSessionOpenMessage ==
    \A message \in CheckedMarketSessionOpenMessage :
        LET read == DecodeMarketSessionOpenMessage(EncodeMarketSessionOpenMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Session Close Message decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketSessionCloseMessage ==
    \A message \in CheckedMarketSessionCloseMessage :
        LET read == DecodeMarketSessionCloseMessage(EncodeMarketSessionCloseMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Transmissions Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfTransmissionsMessage ==
    \A message \in CheckedEndOfTransmissionsMessage :
        LET read == DecodeEndOfTransmissionsMessage(EncodeEndOfTransmissionsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Wipe Out Message decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteWipeOutMessage ==
    \A message \in CheckedQuoteWipeOutMessage :
        LET read == DecodeQuoteWipeOutMessage(EncodeQuoteWipeOutMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Control Message decodes back to what was encoded, and leaves nothing over *)
RoundTripControlMessage ==
    \A message \in CheckedControlMessage :
        LET read == DecodeControlMessage(EncodeControlMessage(message))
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

(* A Nbbo Appendage Indicator is selected by the Nbbo Appendage Indicator it is written under *)
SelectsNbboAppendageIndicatorChoice ==
    \A message \in CheckedNbboAppendageIndicatorChoice :
        LET sent == EncodeNbboAppendageIndicatorChoice(message)
            read == DecodeNbboAppendageIndicatorChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Nbbo Appendage Indicator is selected by the Nbbo Appendage Indicator it is written under *)
SelectsNbboAppendageIndicatorChoice2 ==
    \A message \in CheckedNbboAppendageIndicatorChoice2 :
        LET sent == EncodeNbboAppendageIndicatorChoice2(message)
            read == DecodeNbboAppendageIndicatorChoice2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Nbbo Appendage Indicator is selected by the Nbbo Appendage Indicator it is written under *)
SelectsNbboAppendageIndicatorChoice3 ==
    \A message \in CheckedNbboAppendageIndicatorChoice3 :
        LET sent == EncodeNbboAppendageIndicatorChoice3(message)
            read == DecodeNbboAppendageIndicatorChoice3(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Appendage Indicator is selected by the Bolo Appendage Indicator it is written under *)
SelectsBoloAppendageIndicatorChoice ==
    \A message \in CheckedBoloAppendageIndicatorChoice :
        LET sent == EncodeBoloAppendageIndicatorChoice(message)
            read == DecodeBoloAppendageIndicatorChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Odd Lot Attachment Type is selected by the Odd Lot Attachment Type it is written under *)
SelectsOddLotAttachmentTypeChoice ==
    \A message \in CheckedOddLotAttachmentTypeChoice :
        LET sent == EncodeOddLotAttachmentTypeChoice(message)
            read == DecodeOddLotAttachmentTypeChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Nbbo Appendage Indicator is selected by the Nbbo Appendage Indicator it is written under *)
SelectsNbboAppendageIndicatorChoice4 ==
    \A message \in CheckedNbboAppendageIndicatorChoice4 :
        LET sent == EncodeNbboAppendageIndicatorChoice4(message)
            read == DecodeNbboAppendageIndicatorChoice4(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Finra Adf Mpid Appendage Indicator is selected by the Finra Adf Mpid Appendage Indicator it is written under *)
SelectsFinraAdfMpidAppendageIndicatorChoice ==
    \A message \in CheckedFinraAdfMpidAppendageIndicatorChoice :
        LET sent == EncodeFinraAdfMpidAppendageIndicatorChoice(message)
            read == DecodeFinraAdfMpidAppendageIndicatorChoice(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Appendage Indicator is selected by the Bolo Appendage Indicator it is written under *)
SelectsBoloAppendageIndicatorChoice2 ==
    \A message \in CheckedBoloAppendageIndicatorChoice2 :
        LET sent == EncodeBoloAppendageIndicatorChoice2(message)
            read == DecodeBoloAppendageIndicatorChoice2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Odd Lot Attachment Type is selected by the Odd Lot Attachment Type it is written under *)
SelectsOddLotAttachmentTypeChoice2 ==
    \A message \in CheckedOddLotAttachmentTypeChoice2 :
        LET sent == EncodeOddLotAttachmentTypeChoice2(message)
            read == DecodeOddLotAttachmentTypeChoice2(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Appendage Indicator is selected by the Bolo Appendage Indicator it is written under *)
SelectsBoloAppendageIndicatorChoice3 ==
    \A message \in CheckedBoloAppendageIndicatorChoice3 :
        LET sent == EncodeBoloAppendageIndicatorChoice3(message)
            read == DecodeBoloAppendageIndicatorChoice3(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Odd Lot Attachment Type is selected by the Odd Lot Attachment Type it is written under *)
SelectsOddLotAttachmentTypeChoice3 ==
    \A message \in CheckedOddLotAttachmentTypeChoice3 :
        LET sent == EncodeOddLotAttachmentTypeChoice3(message)
            read == DecodeOddLotAttachmentTypeChoice3(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Bolo Appendage Indicator is selected by the Bolo Appendage Indicator it is written under *)
SelectsBoloAppendageIndicatorChoice4 ==
    \A message \in CheckedBoloAppendageIndicatorChoice4 :
        LET sent == EncodeBoloAppendageIndicatorChoice4(message)
            read == DecodeBoloAppendageIndicatorChoice4(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Odd Lot Attachment Type is selected by the Odd Lot Attachment Type it is written under *)
SelectsOddLotAttachmentTypeChoice4 ==
    \A message \in CheckedOddLotAttachmentTypeChoice4 :
        LET sent == EncodeOddLotAttachmentTypeChoice4(message)
            read == DecodeOddLotAttachmentTypeChoice4(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Quote Message Payload is selected by the Quote Message Type it is written under *)
SelectsQuoteMessagePayload ==
    \A message \in CheckedQuoteMessagePayload :
        LET sent == EncodeQuoteMessagePayload(message)
            read == DecodeQuoteMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Administrative Message Payload is selected by the Administrative Message Type it is written under *)
SelectsAdministrativeMessagePayload ==
    \A message \in CheckedAdministrativeMessagePayload :
        LET sent == EncodeAdministrativeMessagePayload(message)
            read == DecodeAdministrativeMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Control Message Payload is selected by the Control Message Type it is written under *)
SelectsControlMessagePayload ==
    \A message \in CheckedControlMessagePayload :
        LET sent == EncodeControlMessagePayload(message)
            read == DecodeControlMessagePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Category Payload is selected by the Message Category it is written under *)
SelectsCategoryPayload ==
    \A message \in CheckedCategoryPayload :
        LET sent == EncodeCategoryPayload(message)
            read == DecodeCategoryPayload(message.tag, sent)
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

(* National Bbo Appendage Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageShortForm ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPriceShort   |-> Placed(3, 2),
                     nationalBestBidSizeShort    |-> Placed(5, 2),
                     nationalBestAskMarketCenter |-> Placed(7, 1),
                     nationalBestAskPriceShort   |-> Placed(8, 2),
                     nationalBestAskSizeShort    |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* National Bbo Appendage Short Form writes every byte where the model places it, and reads it from there *)
LayoutNationalBboAppendageShortForm ==
    \A at \in DOMAIN LaidNationalBboAppendageShortForm :
        LET laid == LaidNationalBboAppendageShortForm[at]
            read == DecodeNationalBboAppendageShortForm(laid.sent)
        IN  /\ EncodeNationalBboAppendageShortForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Bbo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageLongForm ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPriceLong    |-> Placed(3, 8),
                     nationalBestBidSizeLong     |-> Placed(11, 4),
                     nationalBestAskMarketCenter |-> Placed(15, 1),
                     nationalBestAskPriceLong    |-> Placed(16, 8),
                     nationalBestAskSizeLong     |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* National Bbo Appendage Long Form writes every byte where the model places it, and reads it from there *)
LayoutNationalBboAppendageLongForm ==
    \A at \in DOMAIN LaidNationalBboAppendageLongForm :
        LET laid == LaidNationalBboAppendageLongForm[at]
            read == DecodeNationalBboAppendageLongForm(laid.sent)
        IN  /\ EncodeNationalBboAppendageLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Utp Quote Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUtpQuoteShortFormMessage ==
    LET first ==
            [ marketCenterOriginator       |-> Placed(1, 1),
              subMarketCenterId            |-> Placed(2, 1),
              sipTimestamp                 |-> Placed(3, 8),
              timestamp1                   |-> Placed(11, 8),
              participantToken             |-> Placed(19, 8),
              symbolShort                  |-> Placed(27, 5),
              bidPriceShort                |-> Placed(32, 2),
              bidSizeShort                 |-> Placed(34, 2),
              askPriceShort                |-> Placed(36, 2),
              askSizeShort                 |-> Placed(38, 2),
              quoteCondition               |-> Placed(40, 1),
              sipGeneratedUpdateFlag       |-> Placed(41, 1),
              luldBboIndicator             |-> Placed(42, 1),
              retailInterestIndicator      |-> Placed(43, 1),
              luldNationalBboIndicator     |-> Placed(45, 1),
              nbboAppendageIndicatorChoice |-> [tag |-> NationalBboAppendageShortFormCode, body |-> LaidNationalBboAppendageShortForm[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 43) \o <<50>> \o Placed(45, 1) \o LaidNationalBboAppendageShortForm[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NationalBboAppendageLongFormCode, body |-> LaidNationalBboAppendageLongForm[1].value]],
         sent  |-> Placed(1, 43) \o <<51>> \o Placed(45, 1) \o LaidNationalBboAppendageLongForm[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NbboAppendageIndicatorNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 43) \o <<0>> \o Placed(45, 1) ] >>

(* Utp Quote Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutUtpQuoteShortFormMessage ==
    \A at \in DOMAIN LaidUtpQuoteShortFormMessage :
        LET laid == LaidUtpQuoteShortFormMessage[at]
            read == DecodeUtpQuoteShortFormMessage(laid.sent)
        IN  /\ EncodeUtpQuoteShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Bbo Appendage Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageShortForm2 ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPriceShort   |-> Placed(3, 2),
                     nationalBestBidSizeShort    |-> Placed(5, 2),
                     nationalBestAskMarketCenter |-> Placed(7, 1),
                     nationalBestAskPriceShort   |-> Placed(8, 2),
                     nationalBestAskSizeShort    |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* National Bbo Appendage Short Form writes every byte where the model places it, and reads it from there *)
LayoutNationalBboAppendageShortForm2 ==
    \A at \in DOMAIN LaidNationalBboAppendageShortForm2 :
        LET laid == LaidNationalBboAppendageShortForm2[at]
            read == DecodeNationalBboAppendageShortForm2(laid.sent)
        IN  /\ EncodeNationalBboAppendageShortForm2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Bbo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageLongForm2 ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPriceLong    |-> Placed(3, 8),
                     nationalBestBidSizeLong     |-> Placed(11, 4),
                     nationalBestAskMarketCenter |-> Placed(15, 1),
                     nationalBestAskPriceLong    |-> Placed(16, 8),
                     nationalBestAskSizeLong     |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* National Bbo Appendage Long Form writes every byte where the model places it, and reads it from there *)
LayoutNationalBboAppendageLongForm2 ==
    \A at \in DOMAIN LaidNationalBboAppendageLongForm2 :
        LET laid == LaidNationalBboAppendageLongForm2[at]
            read == DecodeNationalBboAppendageLongForm2(laid.sent)
        IN  /\ EncodeNationalBboAppendageLongForm2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Utp Quote Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUtpQuoteLongFormMessage ==
    LET first ==
            [ marketCenterOriginator         |-> Placed(1, 1),
              subMarketCenterId              |-> Placed(2, 1),
              sipTimestamp                   |-> Placed(3, 8),
              timestamp1                     |-> Placed(11, 8),
              participantToken               |-> Placed(19, 8),
              timestamp2                     |-> Placed(27, 8),
              symbolLong                     |-> Placed(35, 11),
              bidPriceLong                   |-> Placed(46, 8),
              bidSizeLong                    |-> Placed(54, 4),
              askPriceLong                   |-> Placed(58, 8),
              askSizeLong                    |-> Placed(66, 4),
              quoteCondition                 |-> Placed(70, 1),
              sipGeneratedUpdateFlag         |-> Placed(71, 1),
              luldBboIndicator               |-> Placed(72, 1),
              retailInterestIndicator        |-> Placed(73, 1),
              luldNationalBboIndicator       |-> Placed(75, 1),
              finraAdfMpidAppendageIndicator |-> Placed(76, 1),
              nbboAppendageIndicatorChoice   |-> [tag |-> NationalBboAppendageShortFormCode2, body |-> LaidNationalBboAppendageShortForm2[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 2) \o LaidNationalBboAppendageShortForm2[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NationalBboAppendageLongFormCode2, body |-> LaidNationalBboAppendageLongForm2[1].value]],
         sent  |-> Placed(1, 73) \o <<51>> \o Placed(75, 2) \o LaidNationalBboAppendageLongForm2[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NbboAppendageIndicatorNoneCode2, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<0>> \o Placed(75, 2) ] >>

(* Utp Quote Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutUtpQuoteLongFormMessage ==
    \A at \in DOMAIN LaidUtpQuoteLongFormMessage :
        LET laid == LaidUtpQuoteLongFormMessage[at]
            read == DecodeUtpQuoteLongFormMessage(laid.sent)
        IN  /\ EncodeUtpQuoteLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Finra Adf Market Participant Quotation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFinraAdfMarketParticipantQuotationMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     timestamp2             |-> Placed(27, 8),
                     symbolLong             |-> Placed(35, 11),
                     bidPriceLong           |-> Placed(46, 8),
                     bidSizeLong            |-> Placed(54, 4),
                     askPriceLong           |-> Placed(58, 8),
                     askSizeLong            |-> Placed(66, 4),
                     quoteCondition         |-> Placed(70, 1),
                     finraMarketParticipant |-> Placed(71, 4) ],
         sent  |-> Placed(1, 74) ] >>

(* Finra Adf Market Participant Quotation Message writes every byte where the model places it, and reads it from there *)
LayoutFinraAdfMarketParticipantQuotationMessage ==
    \A at \in DOMAIN LaidFinraAdfMarketParticipantQuotationMessage :
        LET laid == LaidFinraAdfMarketParticipantQuotationMessage[at]
            read == DecodeFinraAdfMarketParticipantQuotationMessage(laid.sent)
        IN  /\ EncodeFinraAdfMarketParticipantQuotationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Bbo Appendage Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageShortForm3 ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPriceShort   |-> Placed(3, 2),
                     nationalBestBidSizeShort    |-> Placed(5, 2),
                     nationalBestAskMarketCenter |-> Placed(7, 1),
                     nationalBestAskPriceShort   |-> Placed(8, 2),
                     nationalBestAskSizeShort    |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* National Bbo Appendage Short Form writes every byte where the model places it, and reads it from there *)
LayoutNationalBboAppendageShortForm3 ==
    \A at \in DOMAIN LaidNationalBboAppendageShortForm3 :
        LET laid == LaidNationalBboAppendageShortForm3[at]
            read == DecodeNationalBboAppendageShortForm3(laid.sent)
        IN  /\ EncodeNationalBboAppendageShortForm3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Bbo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageLongForm3 ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPriceLong    |-> Placed(3, 8),
                     nationalBestBidSizeLong     |-> Placed(11, 4),
                     nationalBestAskMarketCenter |-> Placed(15, 1),
                     nationalBestAskPriceLong    |-> Placed(16, 8),
                     nationalBestAskSizeLong     |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* National Bbo Appendage Long Form writes every byte where the model places it, and reads it from there *)
LayoutNationalBboAppendageLongForm3 ==
    \A at \in DOMAIN LaidNationalBboAppendageLongForm3 :
        LET laid == LaidNationalBboAppendageLongForm3[at]
            read == DecodeNationalBboAppendageLongForm3(laid.sent)
        IN  /\ EncodeNationalBboAppendageLongForm3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageShortForm ==
    << [ value |-> [ boloBestBidMarketCenter |-> Placed(1, 1),
                     boloBidPriceShort       |-> Placed(2, 2),
                     boloBidSize             |-> Placed(4, 2),
                     boloBestAskMarketCenter |-> Placed(6, 1),
                     boloAskPriceShort       |-> Placed(7, 2),
                     boloAskSize             |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* Bolo Appendage Short Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageShortForm ==
    \A at \in DOMAIN LaidBoloAppendageShortForm :
        LET laid == LaidBoloAppendageShortForm[at]
            read == DecodeBoloAppendageShortForm(laid.sent)
        IN  /\ EncodeBoloAppendageShortForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageLongForm ==
    << [ value |-> [ boloBestBidMarketCenter |-> Placed(1, 1),
                     boloBidPriceLong        |-> Placed(2, 8),
                     boloBidSize             |-> Placed(10, 2),
                     boloBestAskMarketCenter |-> Placed(12, 1),
                     boloAskPriceLong        |-> Placed(13, 8),
                     boloAskSize             |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Bolo Appendage Long Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageLongForm ==
    \A at \in DOMAIN LaidBoloAppendageLongForm :
        LET laid == LaidBoloAppendageLongForm[at]
            read == DecodeBoloAppendageLongForm(laid.sent)
        IN  /\ EncodeBoloAppendageLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageMpidForm ==
    << [ value |-> [ boloBestBidMarketCenter                |-> Placed(1, 1),
                     boloBidPriceLong                       |-> Placed(2, 8),
                     boloBidSize                            |-> Placed(10, 2),
                     boloBestAskMarketCenter                |-> Placed(12, 1),
                     boloAskPriceLong                       |-> Placed(13, 8),
                     boloAskSize                            |-> Placed(21, 2),
                     boloBestBidMarketParticipantIdentifier |-> Placed(23, 4),
                     boloBestAskMarketParticipantIdentifier |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Bolo Appendage Mpid Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageMpidForm ==
    \A at \in DOMAIN LaidBoloAppendageMpidForm :
        LET laid == LaidBoloAppendageMpidForm[at]
            read == DecodeBoloAppendageMpidForm(laid.sent)
        IN  /\ EncodeBoloAppendageMpidForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentShortForm ==
    << [ value |-> [ marketCenterId      |-> Placed(1, 1),
                     side                |-> Placed(2, 1),
                     oddLotPriceShort    |-> Placed(3, 2),
                     sharesAtOddLotPrice |-> Placed(5, 2) ],
         sent  |-> Placed(1, 6) ] >>

(* Odd Lot Price Level Attachment Short Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentShortForm ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentShortForm :
        LET laid == LaidOddLotPriceLevelAttachmentShortForm[at]
            read == DecodeOddLotPriceLevelAttachmentShortForm(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentShortForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentLongForm ==
    << [ value |-> [ marketCenterId      |-> Placed(1, 1),
                     side                |-> Placed(2, 1),
                     oddLotPriceLong     |-> Placed(3, 8),
                     sharesAtOddLotPrice |-> Placed(11, 2) ],
         sent  |-> Placed(1, 12) ] >>

(* Odd Lot Price Level Attachment Long Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentLongForm ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentLongForm :
        LET laid == LaidOddLotPriceLevelAttachmentLongForm[at]
            read == DecodeOddLotPriceLevelAttachmentLongForm(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentLongForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Adf Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentAdfMpidForm ==
    << [ value |-> [ marketCenterId                 |-> Placed(1, 1),
                     side                           |-> Placed(2, 1),
                     oddLotPriceLong                |-> Placed(3, 8),
                     sharesAtOddLotPrice            |-> Placed(11, 2),
                     adfMarketParticipantIdentifier |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Odd Lot Price Level Attachment Adf Mpid Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentAdfMpidForm ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentAdfMpidForm :
        LET laid == LaidOddLotPriceLevelAttachmentAdfMpidForm[at]
            read == DecodeOddLotPriceLevelAttachmentAdfMpidForm(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentAdfMpidForm(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Combined Quote Message Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCombinedQuoteMessageShortFormMessage ==
    LET first ==
            [ marketCenterOriginator       |-> Placed(1, 1),
              subMarketCenterId            |-> Placed(2, 1),
              sipTimestamp                 |-> Placed(3, 8),
              timestamp1                   |-> Placed(11, 8),
              participantToken             |-> Placed(19, 8),
              symbolShort                  |-> Placed(27, 5),
              protectedBidPriceShort       |-> Placed(32, 2),
              protectedBidSizeShort        |-> Placed(34, 2),
              protectedAskPriceShort       |-> Placed(36, 2),
              protectedAskSizeShort        |-> Placed(38, 2),
              quoteCondition               |-> Placed(40, 1),
              sipGeneratedUpdateFlag       |-> Placed(41, 1),
              luldBboIndicator             |-> Placed(42, 1),
              retailInterestIndicator      |-> Placed(43, 1),
              luldNationalBboIndicator     |-> Placed(45, 1),
              oddLotAttachmentCount        |-> 12337,
              nbboAppendageIndicatorChoice |-> [tag |-> NationalBboAppendageShortFormCode3, body |-> LaidNationalBboAppendageShortForm3[1].value],
              boloAppendageIndicatorChoice |-> [tag |-> BoloAppendageShortFormCode, body |-> LaidBoloAppendageShortForm[1].value],
              oddLotAttachmentTypeChoice   |-> [tag |-> OddLotPriceLevelAttachmentShortFormCode, body |-> LaidOddLotPriceLevelAttachmentShortForm[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 43) \o <<50>> \o Placed(45, 1) \o <<50, 50, 48, 49>> \o LaidNationalBboAppendageShortForm3[1].sent \o LaidBoloAppendageShortForm[1].sent \o LaidOddLotPriceLevelAttachmentShortForm[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NationalBboAppendageLongFormCode3, body |-> LaidNationalBboAppendageLongForm3[1].value]],
         sent  |-> Placed(1, 43) \o <<51>> \o Placed(45, 1) \o <<50, 50, 48, 49>> \o LaidNationalBboAppendageLongForm3[1].sent \o LaidBoloAppendageShortForm[1].sent \o LaidOddLotPriceLevelAttachmentShortForm[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NbboAppendageIndicatorNoneCode3, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 43) \o <<0>> \o Placed(45, 1) \o <<50, 50, 48, 49>> \o LaidBoloAppendageShortForm[1].sent \o LaidOddLotPriceLevelAttachmentShortForm[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageLongFormCode, body |-> LaidBoloAppendageLongForm[1].value]],
         sent  |-> Placed(1, 43) \o <<50>> \o Placed(45, 1) \o <<51, 50, 48, 49>> \o LaidNationalBboAppendageShortForm3[1].sent \o LaidBoloAppendageLongForm[1].sent \o LaidOddLotPriceLevelAttachmentShortForm[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageMpidFormCode, body |-> LaidBoloAppendageMpidForm[1].value]],
         sent  |-> Placed(1, 43) \o <<50>> \o Placed(45, 1) \o <<53, 50, 48, 49>> \o LaidNationalBboAppendageShortForm3[1].sent \o LaidBoloAppendageMpidForm[1].sent \o LaidOddLotPriceLevelAttachmentShortForm[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageIndicatorNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 43) \o <<50>> \o Placed(45, 1) \o <<0, 50, 48, 49>> \o LaidNationalBboAppendageShortForm3[1].sent \o LaidOddLotPriceLevelAttachmentShortForm[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotPriceLevelAttachmentLongFormCode, body |-> LaidOddLotPriceLevelAttachmentLongForm[1].value]],
         sent  |-> Placed(1, 43) \o <<50>> \o Placed(45, 1) \o <<50, 51, 48, 49>> \o LaidNationalBboAppendageShortForm3[1].sent \o LaidBoloAppendageShortForm[1].sent \o LaidOddLotPriceLevelAttachmentLongForm[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotPriceLevelAttachmentAdfMpidFormCode, body |-> LaidOddLotPriceLevelAttachmentAdfMpidForm[1].value]],
         sent  |-> Placed(1, 43) \o <<50>> \o Placed(45, 1) \o <<50, 53, 48, 49>> \o LaidNationalBboAppendageShortForm3[1].sent \o LaidBoloAppendageShortForm[1].sent \o LaidOddLotPriceLevelAttachmentAdfMpidForm[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotAttachmentTypeNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 43) \o <<50>> \o Placed(45, 1) \o <<50, 0, 48, 49>> \o LaidNationalBboAppendageShortForm3[1].sent \o LaidBoloAppendageShortForm[1].sent ] >>

(* Combined Quote Message Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutCombinedQuoteMessageShortFormMessage ==
    \A at \in DOMAIN LaidCombinedQuoteMessageShortFormMessage :
        LET laid == LaidCombinedQuoteMessageShortFormMessage[at]
            read == DecodeCombinedQuoteMessageShortFormMessage(laid.sent)
        IN  /\ EncodeCombinedQuoteMessageShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Bbo Appendage Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageShortForm4 ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPriceShort   |-> Placed(3, 2),
                     nationalBestBidSizeShort    |-> Placed(5, 2),
                     nationalBestAskMarketCenter |-> Placed(7, 1),
                     nationalBestAskPriceShort   |-> Placed(8, 2),
                     nationalBestAskSizeShort    |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* National Bbo Appendage Short Form writes every byte where the model places it, and reads it from there *)
LayoutNationalBboAppendageShortForm4 ==
    \A at \in DOMAIN LaidNationalBboAppendageShortForm4 :
        LET laid == LaidNationalBboAppendageShortForm4[at]
            read == DecodeNationalBboAppendageShortForm4(laid.sent)
        IN  /\ EncodeNationalBboAppendageShortForm4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* National Bbo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidNationalBboAppendageLongForm4 ==
    << [ value |-> [ nbboQuoteCondition          |-> Placed(1, 1),
                     nationalBestBidMarketCenter |-> Placed(2, 1),
                     nationalBestBidPriceLong    |-> Placed(3, 8),
                     nationalBestBidSizeLong     |-> Placed(11, 4),
                     nationalBestAskMarketCenter |-> Placed(15, 1),
                     nationalBestAskPriceLong    |-> Placed(16, 8),
                     nationalBestAskSizeLong     |-> Placed(24, 4) ],
         sent  |-> Placed(1, 27) ] >>

(* National Bbo Appendage Long Form writes every byte where the model places it, and reads it from there *)
LayoutNationalBboAppendageLongForm4 ==
    \A at \in DOMAIN LaidNationalBboAppendageLongForm4 :
        LET laid == LaidNationalBboAppendageLongForm4[at]
            read == DecodeNationalBboAppendageLongForm4(laid.sent)
        IN  /\ EncodeNationalBboAppendageLongForm4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Finra Adf Mpid Appendage laid out: what each field holds, and the bytes the model sends it as *)
LaidFinraAdfMpidAppendage ==
    << [ value |-> [ bidAdfMpid |-> Placed(1, 4),
                     askAdfMpid |-> Placed(5, 4) ],
         sent  |-> Placed(1, 8) ] >>

(* Finra Adf Mpid Appendage writes every byte where the model places it, and reads it from there *)
LayoutFinraAdfMpidAppendage ==
    \A at \in DOMAIN LaidFinraAdfMpidAppendage :
        LET laid == LaidFinraAdfMpidAppendage[at]
            read == DecodeFinraAdfMpidAppendage(laid.sent)
        IN  /\ EncodeFinraAdfMpidAppendage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageShortForm2 ==
    << [ value |-> [ boloBestBidMarketCenter |-> Placed(1, 1),
                     boloBidPriceShort       |-> Placed(2, 2),
                     boloBidSize             |-> Placed(4, 2),
                     boloBestAskMarketCenter |-> Placed(6, 1),
                     boloAskPriceShort       |-> Placed(7, 2),
                     boloAskSize             |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* Bolo Appendage Short Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageShortForm2 ==
    \A at \in DOMAIN LaidBoloAppendageShortForm2 :
        LET laid == LaidBoloAppendageShortForm2[at]
            read == DecodeBoloAppendageShortForm2(laid.sent)
        IN  /\ EncodeBoloAppendageShortForm2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageLongForm2 ==
    << [ value |-> [ boloBestBidMarketCenter |-> Placed(1, 1),
                     boloBidPriceLong        |-> Placed(2, 8),
                     boloBidSize             |-> Placed(10, 2),
                     boloBestAskMarketCenter |-> Placed(12, 1),
                     boloAskPriceLong        |-> Placed(13, 8),
                     boloAskSize             |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Bolo Appendage Long Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageLongForm2 ==
    \A at \in DOMAIN LaidBoloAppendageLongForm2 :
        LET laid == LaidBoloAppendageLongForm2[at]
            read == DecodeBoloAppendageLongForm2(laid.sent)
        IN  /\ EncodeBoloAppendageLongForm2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageMpidForm2 ==
    << [ value |-> [ boloBestBidMarketCenter                |-> Placed(1, 1),
                     boloBidPriceLong                       |-> Placed(2, 8),
                     boloBidSize                            |-> Placed(10, 2),
                     boloBestAskMarketCenter                |-> Placed(12, 1),
                     boloAskPriceLong                       |-> Placed(13, 8),
                     boloAskSize                            |-> Placed(21, 2),
                     boloBestBidMarketParticipantIdentifier |-> Placed(23, 4),
                     boloBestAskMarketParticipantIdentifier |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Bolo Appendage Mpid Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageMpidForm2 ==
    \A at \in DOMAIN LaidBoloAppendageMpidForm2 :
        LET laid == LaidBoloAppendageMpidForm2[at]
            read == DecodeBoloAppendageMpidForm2(laid.sent)
        IN  /\ EncodeBoloAppendageMpidForm2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentShortForm2 ==
    << [ value |-> [ marketCenterId      |-> Placed(1, 1),
                     side                |-> Placed(2, 1),
                     oddLotPriceShort    |-> Placed(3, 2),
                     sharesAtOddLotPrice |-> Placed(5, 2) ],
         sent  |-> Placed(1, 6) ] >>

(* Odd Lot Price Level Attachment Short Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentShortForm2 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentShortForm2 :
        LET laid == LaidOddLotPriceLevelAttachmentShortForm2[at]
            read == DecodeOddLotPriceLevelAttachmentShortForm2(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentShortForm2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentLongForm2 ==
    << [ value |-> [ marketCenterId      |-> Placed(1, 1),
                     side                |-> Placed(2, 1),
                     oddLotPriceLong     |-> Placed(3, 8),
                     sharesAtOddLotPrice |-> Placed(11, 2) ],
         sent  |-> Placed(1, 12) ] >>

(* Odd Lot Price Level Attachment Long Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentLongForm2 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentLongForm2 :
        LET laid == LaidOddLotPriceLevelAttachmentLongForm2[at]
            read == DecodeOddLotPriceLevelAttachmentLongForm2(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentLongForm2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Adf Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentAdfMpidForm2 ==
    << [ value |-> [ marketCenterId                 |-> Placed(1, 1),
                     side                           |-> Placed(2, 1),
                     oddLotPriceLong                |-> Placed(3, 8),
                     sharesAtOddLotPrice            |-> Placed(11, 2),
                     adfMarketParticipantIdentifier |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Odd Lot Price Level Attachment Adf Mpid Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentAdfMpidForm2 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentAdfMpidForm2 :
        LET laid == LaidOddLotPriceLevelAttachmentAdfMpidForm2[at]
            read == DecodeOddLotPriceLevelAttachmentAdfMpidForm2(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentAdfMpidForm2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Combined Quote Message Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCombinedQuoteMessageLongFormMessage ==
    LET first ==
            [ marketCenterOriginator               |-> Placed(1, 1),
              subMarketCenterId                    |-> Placed(2, 1),
              sipTimestamp                         |-> Placed(3, 8),
              timestamp1                           |-> Placed(11, 8),
              participantToken                     |-> Placed(19, 8),
              adfTimestamp                         |-> Placed(27, 8),
              symbolLong                           |-> Placed(35, 11),
              protectedBidPriceLong                |-> Placed(46, 8),
              protectedBidSizeLong                 |-> Placed(54, 4),
              protectedAskPriceLong                |-> Placed(58, 8),
              protectedAskSizeLong                 |-> Placed(66, 4),
              quoteCondition                       |-> Placed(70, 1),
              sipGeneratedUpdateFlag               |-> Placed(71, 1),
              luldBboIndicator                     |-> Placed(72, 1),
              retailInterestIndicator              |-> Placed(73, 1),
              luldNationalBboIndicator             |-> Placed(75, 1),
              oddLotAttachmentCount                |-> 20304,
              nbboAppendageIndicatorChoice         |-> [tag |-> NationalBboAppendageShortFormCode4, body |-> LaidNationalBboAppendageShortForm4[1].value],
              finraAdfMpidAppendageIndicatorChoice |-> [tag |-> FinraAdfMpidAppendageCode, body |-> LaidFinraAdfMpidAppendage[1].value],
              boloAppendageIndicatorChoice         |-> [tag |-> BoloAppendageShortFormCode2, body |-> LaidBoloAppendageShortForm2[1].value],
              oddLotAttachmentTypeChoice           |-> [tag |-> OddLotPriceLevelAttachmentShortFormCode2, body |-> LaidOddLotPriceLevelAttachmentShortForm2[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 1) \o <<50, 50, 50, 79, 80>> \o LaidNationalBboAppendageShortForm4[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageShortForm2[1].sent \o LaidOddLotPriceLevelAttachmentShortForm2[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NationalBboAppendageLongFormCode4, body |-> LaidNationalBboAppendageLongForm4[1].value]],
         sent  |-> Placed(1, 73) \o <<51>> \o Placed(75, 1) \o <<50, 50, 50, 79, 80>> \o LaidNationalBboAppendageLongForm4[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageShortForm2[1].sent \o LaidOddLotPriceLevelAttachmentShortForm2[1].sent ],
       [ value |-> [first EXCEPT !.nbboAppendageIndicatorChoice = [tag |-> NbboAppendageIndicatorNoneCode4, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<0>> \o Placed(75, 1) \o <<50, 50, 50, 79, 80>> \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageShortForm2[1].sent \o LaidOddLotPriceLevelAttachmentShortForm2[1].sent ],
       [ value |-> [first EXCEPT !.finraAdfMpidAppendageIndicatorChoice = [tag |-> FinraAdfMpidAppendageIndicatorNoneCode, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 1) \o <<0, 50, 50, 79, 80>> \o LaidNationalBboAppendageShortForm4[1].sent \o LaidBoloAppendageShortForm2[1].sent \o LaidOddLotPriceLevelAttachmentShortForm2[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageLongFormCode2, body |-> LaidBoloAppendageLongForm2[1].value]],
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 1) \o <<50, 51, 50, 79, 80>> \o LaidNationalBboAppendageShortForm4[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageLongForm2[1].sent \o LaidOddLotPriceLevelAttachmentShortForm2[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageMpidFormCode2, body |-> LaidBoloAppendageMpidForm2[1].value]],
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 1) \o <<50, 53, 50, 79, 80>> \o LaidNationalBboAppendageShortForm4[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageMpidForm2[1].sent \o LaidOddLotPriceLevelAttachmentShortForm2[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageIndicatorNoneCode2, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 1) \o <<50, 0, 50, 79, 80>> \o LaidNationalBboAppendageShortForm4[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidOddLotPriceLevelAttachmentShortForm2[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotPriceLevelAttachmentLongFormCode2, body |-> LaidOddLotPriceLevelAttachmentLongForm2[1].value]],
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 1) \o <<50, 50, 51, 79, 80>> \o LaidNationalBboAppendageShortForm4[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageShortForm2[1].sent \o LaidOddLotPriceLevelAttachmentLongForm2[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotPriceLevelAttachmentAdfMpidFormCode2, body |-> LaidOddLotPriceLevelAttachmentAdfMpidForm2[1].value]],
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 1) \o <<50, 50, 53, 79, 80>> \o LaidNationalBboAppendageShortForm4[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageShortForm2[1].sent \o LaidOddLotPriceLevelAttachmentAdfMpidForm2[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotAttachmentTypeNoneCode2, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 73) \o <<50>> \o Placed(75, 1) \o <<50, 50, 0, 79, 80>> \o LaidNationalBboAppendageShortForm4[1].sent \o LaidFinraAdfMpidAppendage[1].sent \o LaidBoloAppendageShortForm2[1].sent ] >>

(* Combined Quote Message Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutCombinedQuoteMessageLongFormMessage ==
    \A at \in DOMAIN LaidCombinedQuoteMessageLongFormMessage :
        LET laid == LaidCombinedQuoteMessageLongFormMessage[at]
            read == DecodeCombinedQuoteMessageLongFormMessage(laid.sent)
        IN  /\ EncodeCombinedQuoteMessageLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageShortForm3 ==
    << [ value |-> [ boloBestBidMarketCenter |-> Placed(1, 1),
                     boloBidPriceShort       |-> Placed(2, 2),
                     boloBidSize             |-> Placed(4, 2),
                     boloBestAskMarketCenter |-> Placed(6, 1),
                     boloAskPriceShort       |-> Placed(7, 2),
                     boloAskSize             |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* Bolo Appendage Short Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageShortForm3 ==
    \A at \in DOMAIN LaidBoloAppendageShortForm3 :
        LET laid == LaidBoloAppendageShortForm3[at]
            read == DecodeBoloAppendageShortForm3(laid.sent)
        IN  /\ EncodeBoloAppendageShortForm3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageLongForm3 ==
    << [ value |-> [ boloBestBidMarketCenter |-> Placed(1, 1),
                     boloBidPriceLong        |-> Placed(2, 8),
                     boloBidSize             |-> Placed(10, 2),
                     boloBestAskMarketCenter |-> Placed(12, 1),
                     boloAskPriceLong        |-> Placed(13, 8),
                     boloAskSize             |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Bolo Appendage Long Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageLongForm3 ==
    \A at \in DOMAIN LaidBoloAppendageLongForm3 :
        LET laid == LaidBoloAppendageLongForm3[at]
            read == DecodeBoloAppendageLongForm3(laid.sent)
        IN  /\ EncodeBoloAppendageLongForm3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageMpidForm3 ==
    << [ value |-> [ boloBestBidMarketCenter                |-> Placed(1, 1),
                     boloBidPriceLong                       |-> Placed(2, 8),
                     boloBidSize                            |-> Placed(10, 2),
                     boloBestAskMarketCenter                |-> Placed(12, 1),
                     boloAskPriceLong                       |-> Placed(13, 8),
                     boloAskSize                            |-> Placed(21, 2),
                     boloBestBidMarketParticipantIdentifier |-> Placed(23, 4),
                     boloBestAskMarketParticipantIdentifier |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Bolo Appendage Mpid Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageMpidForm3 ==
    \A at \in DOMAIN LaidBoloAppendageMpidForm3 :
        LET laid == LaidBoloAppendageMpidForm3[at]
            read == DecodeBoloAppendageMpidForm3(laid.sent)
        IN  /\ EncodeBoloAppendageMpidForm3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentShortForm3 ==
    << [ value |-> [ marketCenterId      |-> Placed(1, 1),
                     side                |-> Placed(2, 1),
                     oddLotPriceShort    |-> Placed(3, 2),
                     sharesAtOddLotPrice |-> Placed(5, 2) ],
         sent  |-> Placed(1, 6) ] >>

(* Odd Lot Price Level Attachment Short Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentShortForm3 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentShortForm3 :
        LET laid == LaidOddLotPriceLevelAttachmentShortForm3[at]
            read == DecodeOddLotPriceLevelAttachmentShortForm3(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentShortForm3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentLongForm3 ==
    << [ value |-> [ marketCenterId      |-> Placed(1, 1),
                     side                |-> Placed(2, 1),
                     oddLotPriceLong     |-> Placed(3, 8),
                     sharesAtOddLotPrice |-> Placed(11, 2) ],
         sent  |-> Placed(1, 12) ] >>

(* Odd Lot Price Level Attachment Long Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentLongForm3 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentLongForm3 :
        LET laid == LaidOddLotPriceLevelAttachmentLongForm3[at]
            read == DecodeOddLotPriceLevelAttachmentLongForm3(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentLongForm3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Adf Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentAdfMpidForm3 ==
    << [ value |-> [ marketCenterId                 |-> Placed(1, 1),
                     side                           |-> Placed(2, 1),
                     oddLotPriceLong                |-> Placed(3, 8),
                     sharesAtOddLotPrice            |-> Placed(11, 2),
                     adfMarketParticipantIdentifier |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Odd Lot Price Level Attachment Adf Mpid Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentAdfMpidForm3 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentAdfMpidForm3 :
        LET laid == LaidOddLotPriceLevelAttachmentAdfMpidForm3[at]
            read == DecodeOddLotPriceLevelAttachmentAdfMpidForm3(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentAdfMpidForm3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Quote Message Short Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotQuoteMessageShortFormMessage ==
    LET first ==
            [ marketCenterOriginator       |-> Placed(1, 1),
              subMarketCenterId            |-> Placed(2, 1),
              sipTimestamp                 |-> Placed(3, 8),
              timestamp1                   |-> Placed(11, 8),
              participantToken             |-> Placed(19, 8),
              symbolShort                  |-> Placed(27, 5),
              sipGeneratedUpdateFlag       |-> Placed(32, 1),
              oddLotAttachmentCount        |-> 8996,
              boloAppendageIndicatorChoice |-> [tag |-> BoloAppendageShortFormCode3, body |-> LaidBoloAppendageShortForm3[1].value],
              oddLotAttachmentTypeChoice   |-> [tag |-> OddLotPriceLevelAttachmentShortFormCode3, body |-> LaidOddLotPriceLevelAttachmentShortForm3[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 32) \o <<50, 50, 35, 36>> \o LaidBoloAppendageShortForm3[1].sent \o LaidOddLotPriceLevelAttachmentShortForm3[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageLongFormCode3, body |-> LaidBoloAppendageLongForm3[1].value]],
         sent  |-> Placed(1, 32) \o <<51, 50, 35, 36>> \o LaidBoloAppendageLongForm3[1].sent \o LaidOddLotPriceLevelAttachmentShortForm3[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageMpidFormCode3, body |-> LaidBoloAppendageMpidForm3[1].value]],
         sent  |-> Placed(1, 32) \o <<53, 50, 35, 36>> \o LaidBoloAppendageMpidForm3[1].sent \o LaidOddLotPriceLevelAttachmentShortForm3[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageIndicatorNoneCode3, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 32) \o <<0, 50, 35, 36>> \o LaidOddLotPriceLevelAttachmentShortForm3[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotPriceLevelAttachmentLongFormCode3, body |-> LaidOddLotPriceLevelAttachmentLongForm3[1].value]],
         sent  |-> Placed(1, 32) \o <<50, 51, 35, 36>> \o LaidBoloAppendageShortForm3[1].sent \o LaidOddLotPriceLevelAttachmentLongForm3[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotPriceLevelAttachmentAdfMpidFormCode3, body |-> LaidOddLotPriceLevelAttachmentAdfMpidForm3[1].value]],
         sent  |-> Placed(1, 32) \o <<50, 53, 35, 36>> \o LaidBoloAppendageShortForm3[1].sent \o LaidOddLotPriceLevelAttachmentAdfMpidForm3[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotAttachmentTypeNoneCode3, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 32) \o <<50, 0, 35, 36>> \o LaidBoloAppendageShortForm3[1].sent ] >>

(* Odd Lot Quote Message Short Form Message writes every byte where the model places it, and reads it from there *)
LayoutOddLotQuoteMessageShortFormMessage ==
    \A at \in DOMAIN LaidOddLotQuoteMessageShortFormMessage :
        LET laid == LaidOddLotQuoteMessageShortFormMessage[at]
            read == DecodeOddLotQuoteMessageShortFormMessage(laid.sent)
        IN  /\ EncodeOddLotQuoteMessageShortFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageShortForm4 ==
    << [ value |-> [ boloBestBidMarketCenter |-> Placed(1, 1),
                     boloBidPriceShort       |-> Placed(2, 2),
                     boloBidSize             |-> Placed(4, 2),
                     boloBestAskMarketCenter |-> Placed(6, 1),
                     boloAskPriceShort       |-> Placed(7, 2),
                     boloAskSize             |-> Placed(9, 2) ],
         sent  |-> Placed(1, 10) ] >>

(* Bolo Appendage Short Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageShortForm4 ==
    \A at \in DOMAIN LaidBoloAppendageShortForm4 :
        LET laid == LaidBoloAppendageShortForm4[at]
            read == DecodeBoloAppendageShortForm4(laid.sent)
        IN  /\ EncodeBoloAppendageShortForm4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageLongForm4 ==
    << [ value |-> [ boloBestBidMarketCenter |-> Placed(1, 1),
                     boloBidPriceLong        |-> Placed(2, 8),
                     boloBidSize             |-> Placed(10, 2),
                     boloBestAskMarketCenter |-> Placed(12, 1),
                     boloAskPriceLong        |-> Placed(13, 8),
                     boloAskSize             |-> Placed(21, 2) ],
         sent  |-> Placed(1, 22) ] >>

(* Bolo Appendage Long Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageLongForm4 ==
    \A at \in DOMAIN LaidBoloAppendageLongForm4 :
        LET laid == LaidBoloAppendageLongForm4[at]
            read == DecodeBoloAppendageLongForm4(laid.sent)
        IN  /\ EncodeBoloAppendageLongForm4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bolo Appendage Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidBoloAppendageMpidForm4 ==
    << [ value |-> [ boloBestBidMarketCenter                |-> Placed(1, 1),
                     boloBidPriceLong                       |-> Placed(2, 8),
                     boloBidSize                            |-> Placed(10, 2),
                     boloBestAskMarketCenter                |-> Placed(12, 1),
                     boloAskPriceLong                       |-> Placed(13, 8),
                     boloAskSize                            |-> Placed(21, 2),
                     boloBestBidMarketParticipantIdentifier |-> Placed(23, 4),
                     boloBestAskMarketParticipantIdentifier |-> Placed(27, 4) ],
         sent  |-> Placed(1, 30) ] >>

(* Bolo Appendage Mpid Form writes every byte where the model places it, and reads it from there *)
LayoutBoloAppendageMpidForm4 ==
    \A at \in DOMAIN LaidBoloAppendageMpidForm4 :
        LET laid == LaidBoloAppendageMpidForm4[at]
            read == DecodeBoloAppendageMpidForm4(laid.sent)
        IN  /\ EncodeBoloAppendageMpidForm4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Short Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentShortForm4 ==
    << [ value |-> [ marketCenterId      |-> Placed(1, 1),
                     side                |-> Placed(2, 1),
                     oddLotPriceShort    |-> Placed(3, 2),
                     sharesAtOddLotPrice |-> Placed(5, 2) ],
         sent  |-> Placed(1, 6) ] >>

(* Odd Lot Price Level Attachment Short Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentShortForm4 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentShortForm4 :
        LET laid == LaidOddLotPriceLevelAttachmentShortForm4[at]
            read == DecodeOddLotPriceLevelAttachmentShortForm4(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentShortForm4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Long Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentLongForm4 ==
    << [ value |-> [ marketCenterId      |-> Placed(1, 1),
                     side                |-> Placed(2, 1),
                     oddLotPriceLong     |-> Placed(3, 8),
                     sharesAtOddLotPrice |-> Placed(11, 2) ],
         sent  |-> Placed(1, 12) ] >>

(* Odd Lot Price Level Attachment Long Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentLongForm4 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentLongForm4 :
        LET laid == LaidOddLotPriceLevelAttachmentLongForm4[at]
            read == DecodeOddLotPriceLevelAttachmentLongForm4(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentLongForm4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Price Level Attachment Adf Mpid Form laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotPriceLevelAttachmentAdfMpidForm4 ==
    << [ value |-> [ marketCenterId                 |-> Placed(1, 1),
                     side                           |-> Placed(2, 1),
                     oddLotPriceLong                |-> Placed(3, 8),
                     sharesAtOddLotPrice            |-> Placed(11, 2),
                     adfMarketParticipantIdentifier |-> Placed(13, 4) ],
         sent  |-> Placed(1, 16) ] >>

(* Odd Lot Price Level Attachment Adf Mpid Form writes every byte where the model places it, and reads it from there *)
LayoutOddLotPriceLevelAttachmentAdfMpidForm4 ==
    \A at \in DOMAIN LaidOddLotPriceLevelAttachmentAdfMpidForm4 :
        LET laid == LaidOddLotPriceLevelAttachmentAdfMpidForm4[at]
            read == DecodeOddLotPriceLevelAttachmentAdfMpidForm4(laid.sent)
        IN  /\ EncodeOddLotPriceLevelAttachmentAdfMpidForm4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Odd Lot Quote Message Long Form Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOddLotQuoteMessageLongFormMessage ==
    LET first ==
            [ marketCenterOriginator       |-> Placed(1, 1),
              subMarketCenterId            |-> Placed(2, 1),
              sipTimestamp                 |-> Placed(3, 8),
              timestamp1                   |-> Placed(11, 8),
              participantToken             |-> Placed(19, 8),
              adfTimestamp                 |-> Placed(27, 8),
              symbolLong                   |-> Placed(35, 11),
              sipGeneratedUpdateFlag       |-> Placed(46, 1),
              oddLotAttachmentCount        |-> 12594,
              boloAppendageIndicatorChoice |-> [tag |-> BoloAppendageShortFormCode4, body |-> LaidBoloAppendageShortForm4[1].value],
              oddLotAttachmentTypeChoice   |-> [tag |-> OddLotPriceLevelAttachmentShortFormCode4, body |-> LaidOddLotPriceLevelAttachmentShortForm4[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 46) \o <<50, 50, 49, 50>> \o LaidBoloAppendageShortForm4[1].sent \o LaidOddLotPriceLevelAttachmentShortForm4[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageLongFormCode4, body |-> LaidBoloAppendageLongForm4[1].value]],
         sent  |-> Placed(1, 46) \o <<51, 50, 49, 50>> \o LaidBoloAppendageLongForm4[1].sent \o LaidOddLotPriceLevelAttachmentShortForm4[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageMpidFormCode4, body |-> LaidBoloAppendageMpidForm4[1].value]],
         sent  |-> Placed(1, 46) \o <<53, 50, 49, 50>> \o LaidBoloAppendageMpidForm4[1].sent \o LaidOddLotPriceLevelAttachmentShortForm4[1].sent ],
       [ value |-> [first EXCEPT !.boloAppendageIndicatorChoice = [tag |-> BoloAppendageIndicatorNoneCode4, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 46) \o <<0, 50, 49, 50>> \o LaidOddLotPriceLevelAttachmentShortForm4[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotPriceLevelAttachmentLongFormCode4, body |-> LaidOddLotPriceLevelAttachmentLongForm4[1].value]],
         sent  |-> Placed(1, 46) \o <<50, 51, 49, 50>> \o LaidBoloAppendageShortForm4[1].sent \o LaidOddLotPriceLevelAttachmentLongForm4[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotPriceLevelAttachmentAdfMpidFormCode4, body |-> LaidOddLotPriceLevelAttachmentAdfMpidForm4[1].value]],
         sent  |-> Placed(1, 46) \o <<50, 53, 49, 50>> \o LaidBoloAppendageShortForm4[1].sent \o LaidOddLotPriceLevelAttachmentAdfMpidForm4[1].sent ],
       [ value |-> [first EXCEPT !.oddLotAttachmentTypeChoice = [tag |-> OddLotAttachmentTypeNoneCode4, body |-> [empty |-> 0]]],
         sent  |-> Placed(1, 46) \o <<50, 0, 49, 50>> \o LaidBoloAppendageShortForm4[1].sent ] >>

(* Odd Lot Quote Message Long Form Message writes every byte where the model places it, and reads it from there *)
LayoutOddLotQuoteMessageLongFormMessage ==
    \A at \in DOMAIN LaidOddLotQuoteMessageLongFormMessage :
        LET laid == LaidOddLotQuoteMessageLongFormMessage[at]
            read == DecodeOddLotQuoteMessageLongFormMessage(laid.sent)
        IN  /\ EncodeOddLotQuoteMessageLongFormMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteMessage ==
    << [ value |-> [ quoteMessagePayload |-> [tag |-> UtpQuoteShortFormMessageCode, body |-> LaidUtpQuoteShortFormMessage[1].value] ],
         sent  |-> <<69>> \o LaidUtpQuoteShortFormMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> UtpQuoteLongFormMessageCode, body |-> LaidUtpQuoteLongFormMessage[1].value] ],
         sent  |-> <<70>> \o LaidUtpQuoteLongFormMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> FinraAdfMarketParticipantQuotationMessageCode, body |-> LaidFinraAdfMarketParticipantQuotationMessage[1].value] ],
         sent  |-> <<77>> \o LaidFinraAdfMarketParticipantQuotationMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> CombinedQuoteMessageShortFormMessageCode, body |-> LaidCombinedQuoteMessageShortFormMessage[1].value] ],
         sent  |-> <<67>> \o LaidCombinedQuoteMessageShortFormMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> CombinedQuoteMessageLongFormMessageCode, body |-> LaidCombinedQuoteMessageLongFormMessage[1].value] ],
         sent  |-> <<68>> \o LaidCombinedQuoteMessageLongFormMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> OddLotQuoteMessageShortFormMessageCode, body |-> LaidOddLotQuoteMessageShortFormMessage[1].value] ],
         sent  |-> <<65>> \o LaidOddLotQuoteMessageShortFormMessage[1].sent ],
       [ value |-> [ quoteMessagePayload |-> [tag |-> OddLotQuoteMessageLongFormMessageCode, body |-> LaidOddLotQuoteMessageLongFormMessage[1].value] ],
         sent  |-> <<66>> \o LaidOddLotQuoteMessageLongFormMessage[1].sent ] >>

(* Quote Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteMessage ==
    \A at \in DOMAIN LaidQuoteMessage :
        LET laid == LaidQuoteMessage[at]
            read == DecodeQuoteMessage(laid.sent)
        IN  /\ EncodeQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* General Administrative Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGeneralAdministrativeMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     text                   |-> Placed(29, 3) ],
         sent  |-> Placed(1, 26) \o <<0, 3>> \o Placed(29, 3) ] >>

(* General Administrative Message writes every byte where the model places it, and reads it from there *)
LayoutGeneralAdministrativeMessage ==
    \A at \in DOMAIN LaidGeneralAdministrativeMessage :
        LET laid == LaidGeneralAdministrativeMessage[at]
            read == DecodeGeneralAdministrativeMessage(laid.sent)
        IN  /\ EncodeGeneralAdministrativeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cross Sro Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCrossSroTradingActionMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbolLong                  |-> Placed(27, 11),
                     tradingActionCode           |-> Placed(38, 1),
                     tradingActionSequenceNumber |-> Placed(39, 4),
                     actionTime                  |-> Placed(43, 8),
                     reasonForTheTradingAction   |-> Placed(51, 6) ],
         sent  |-> Placed(1, 56) ] >>

(* Cross Sro Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutCrossSroTradingActionMessage ==
    \A at \in DOMAIN LaidCrossSroTradingActionMessage :
        LET laid == LaidCrossSroTradingActionMessage[at]
            read == DecodeCrossSroTradingActionMessage(laid.sent)
        IN  /\ EncodeCrossSroTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Center Trading Action Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketCenterTradingActionMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     symbolLong             |-> Placed(27, 11),
                     tradingActionCode      |-> Placed(38, 1),
                     actionTime             |-> Placed(39, 8),
                     marketCenterIdentifier |-> Placed(47, 1) ],
         sent  |-> Placed(1, 47) ] >>

(* Market Center Trading Action Message writes every byte where the model places it, and reads it from there *)
LayoutMarketCenterTradingActionMessage ==
    \A at \in DOMAIN LaidMarketCenterTradingActionMessage :
        LET laid == LaidMarketCenterTradingActionMessage[at]
            read == DecodeMarketCenterTradingActionMessage(laid.sent)
        IN  /\ EncodeMarketCenterTradingActionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Issue Symbol Directory Message laid out: what each field holds, and the bytes the model sends it as *)
LaidIssueSymbolDirectoryMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbolLong                  |-> Placed(27, 11),
                     oldSymbol                   |-> Placed(38, 11),
                     issueName                   |-> Placed(49, 30),
                     issueType                   |-> Placed(79, 1),
                     issueSubtype                |-> Placed(80, 2),
                     marketTier                  |-> Placed(82, 1),
                     authenticity                |-> Placed(83, 1),
                     shortSaleThresholdIndicator |-> Placed(84, 1),
                     roundLotSize                |-> Placed(85, 2),
                     financialStatusIndicator    |-> Placed(87, 1) ],
         sent  |-> Placed(1, 87) ] >>

(* Issue Symbol Directory Message writes every byte where the model places it, and reads it from there *)
LayoutIssueSymbolDirectoryMessage ==
    \A at \in DOMAIN LaidIssueSymbolDirectoryMessage :
        LET laid == LaidIssueSymbolDirectoryMessage[at]
            read == DecodeIssueSymbolDirectoryMessage(laid.sent)
        IN  /\ EncodeIssueSymbolDirectoryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     symbolLong             |-> Placed(27, 11),
                     regShoAction           |-> Placed(38, 1) ],
         sent  |-> Placed(1, 38) ] >>

(* Reg Sho Short Sale Price Test Restricted Indicator Message writes every byte where the model places it, and reads it from there *)
LayoutRegShoShortSalePriceTestRestrictedIndicatorMessage ==
    \A at \in DOMAIN LaidRegShoShortSalePriceTestRestrictedIndicatorMessage :
        LET laid == LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[at]
            read == DecodeRegShoShortSalePriceTestRestrictedIndicatorMessage(laid.sent)
        IN  /\ EncodeRegShoShortSalePriceTestRestrictedIndicatorMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Limit Up Limit Down Price Band Message laid out: what each field holds, and the bytes the model sends it as *)
LaidLimitUpLimitDownPriceBandMessage ==
    << [ value |-> [ marketCenterOriginator     |-> Placed(1, 1),
                     subMarketCenterId          |-> Placed(2, 1),
                     sipTimestamp               |-> Placed(3, 8),
                     timestamp1                 |-> Placed(11, 8),
                     participantToken           |-> Placed(19, 8),
                     symbolLong                 |-> Placed(27, 11),
                     luldPriceBandIndicator     |-> Placed(38, 1),
                     luldPriceBandEffectiveTime |-> Placed(39, 8),
                     limitDownPrice             |-> Placed(47, 8),
                     limitUpPrice               |-> Placed(55, 8) ],
         sent  |-> Placed(1, 62) ] >>

(* Limit Up Limit Down Price Band Message writes every byte where the model places it, and reads it from there *)
LayoutLimitUpLimitDownPriceBandMessage ==
    \A at \in DOMAIN LaidLimitUpLimitDownPriceBandMessage :
        LET laid == LaidLimitUpLimitDownPriceBandMessage[at]
            read == DecodeLimitUpLimitDownPriceBandMessage(laid.sent)
        IN  /\ EncodeLimitUpLimitDownPriceBandMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Wide Circuit Breaker Decline Level Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketWideCircuitBreakerDeclineLevelMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8),
                     mwcbLevel1             |-> Placed(27, 8),
                     mwcbLevel2             |-> Placed(35, 8),
                     mwcbLevel3             |-> Placed(43, 8) ],
         sent  |-> Placed(1, 50) ] >>

(* Market Wide Circuit Breaker Decline Level Message writes every byte where the model places it, and reads it from there *)
LayoutMarketWideCircuitBreakerDeclineLevelMessage ==
    \A at \in DOMAIN LaidMarketWideCircuitBreakerDeclineLevelMessage :
        LET laid == LaidMarketWideCircuitBreakerDeclineLevelMessage[at]
            read == DecodeMarketWideCircuitBreakerDeclineLevelMessage(laid.sent)
        IN  /\ EncodeMarketWideCircuitBreakerDeclineLevelMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Wide Circuit Breaker Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketWideCircuitBreakerStatusMessage ==
    << [ value |-> [ marketCenterOriginator   |-> Placed(1, 1),
                     subMarketCenterId        |-> Placed(2, 1),
                     sipTimestamp             |-> Placed(3, 8),
                     timestamp1               |-> Placed(11, 8),
                     participantToken         |-> Placed(19, 8),
                     mwcbStatusLevelIndicator |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Market Wide Circuit Breaker Status Message writes every byte where the model places it, and reads it from there *)
LayoutMarketWideCircuitBreakerStatusMessage ==
    \A at \in DOMAIN LaidMarketWideCircuitBreakerStatusMessage :
        LET laid == LaidMarketWideCircuitBreakerStatusMessage[at]
            read == DecodeMarketWideCircuitBreakerStatusMessage(laid.sent)
        IN  /\ EncodeMarketWideCircuitBreakerStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Auction Collar Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAuctionCollarMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbolLong                  |-> Placed(27, 11),
                     tradingActionSequenceNumber |-> Placed(38, 4),
                     collarReferencePrice        |-> Placed(42, 8),
                     collarUpPrice               |-> Placed(50, 8),
                     collarDownPrice             |-> Placed(58, 8),
                     collarExtensionIndicator    |-> Placed(66, 1) ],
         sent  |-> Placed(1, 66) ] >>

(* Auction Collar Message writes every byte where the model places it, and reads it from there *)
LayoutAuctionCollarMessage ==
    \A at \in DOMAIN LaidAuctionCollarMessage :
        LET laid == LaidAuctionCollarMessage[at]
            read == DecodeAuctionCollarMessage(laid.sent)
        IN  /\ EncodeAuctionCollarMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Center Close Recap laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketCenterCloseRecap ==
    << [ value |-> [ marketCenterIdentifier |-> Placed(1, 1),
                     marketCenterBidPrice   |-> Placed(2, 8),
                     marketCenterBidSize    |-> Placed(10, 8),
                     marketCenterAskPrice   |-> Placed(18, 8),
                     marketCenterAskSize    |-> Placed(26, 8) ],
         sent  |-> Placed(1, 33) ] >>

(* Market Center Close Recap writes every byte where the model places it, and reads it from there *)
LayoutMarketCenterCloseRecap ==
    \A at \in DOMAIN LaidMarketCenterCloseRecap :
        LET laid == LaidMarketCenterCloseRecap[at]
            read == DecodeMarketCenterCloseRecap(laid.sent)
        IN  /\ EncodeMarketCenterCloseRecap(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Session Close Recap Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSessionCloseRecapMessage ==
    << [ value |-> [ marketCenterOriginator      |-> Placed(1, 1),
                     subMarketCenterId           |-> Placed(2, 1),
                     sipTimestamp                |-> Placed(3, 8),
                     timestamp1                  |-> Placed(11, 8),
                     participantToken            |-> Placed(19, 8),
                     symbolLong                  |-> Placed(27, 11),
                     nationalBestBidMarketCenter |-> Placed(38, 1),
                     nationalBestBidPriceLong    |-> Placed(39, 8),
                     nationalBestBidSize         |-> Placed(47, 8),
                     nationalBestAskMarketCenter |-> Placed(55, 1),
                     nationalBestAskPriceLong    |-> Placed(56, 8),
                     nationalBestAskSize         |-> Placed(64, 8),
                     specialCondition            |-> Placed(72, 1),
                     marketCenterCloseRecap      |-> <<LaidMarketCenterCloseRecap[1].value, LaidMarketCenterCloseRecap[1].value>> ],
         sent  |-> Placed(1, 72) \o <<0, 2>> \o LaidMarketCenterCloseRecap[1].sent \o LaidMarketCenterCloseRecap[1].sent ] >>

(* Session Close Recap Message writes every byte where the model places it, and reads it from there *)
LayoutSessionCloseRecapMessage ==
    \A at \in DOMAIN LaidSessionCloseRecapMessage :
        LET laid == LaidSessionCloseRecapMessage[at]
            read == DecodeSessionCloseRecapMessage(laid.sent)
        IN  /\ EncodeSessionCloseRecapMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Administrative Message laid out: what each field holds, and the bytes the model sends it as *)
LaidAdministrativeMessage ==
    << [ value |-> [ administrativeMessagePayload |-> [tag |-> GeneralAdministrativeMessageCode, body |-> LaidGeneralAdministrativeMessage[1].value] ],
         sent  |-> <<65>> \o LaidGeneralAdministrativeMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> CrossSroTradingActionMessageCode, body |-> LaidCrossSroTradingActionMessage[1].value] ],
         sent  |-> <<72>> \o LaidCrossSroTradingActionMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MarketCenterTradingActionMessageCode, body |-> LaidMarketCenterTradingActionMessage[1].value] ],
         sent  |-> <<75>> \o LaidMarketCenterTradingActionMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> IssueSymbolDirectoryMessageCode, body |-> LaidIssueSymbolDirectoryMessage[1].value] ],
         sent  |-> <<66>> \o LaidIssueSymbolDirectoryMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> RegShoShortSalePriceTestRestrictedIndicatorMessageCode, body |-> LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].value] ],
         sent  |-> <<86>> \o LaidRegShoShortSalePriceTestRestrictedIndicatorMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> LimitUpLimitDownPriceBandMessageCode, body |-> LaidLimitUpLimitDownPriceBandMessage[1].value] ],
         sent  |-> <<80>> \o LaidLimitUpLimitDownPriceBandMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MarketWideCircuitBreakerDeclineLevelMessageCode, body |-> LaidMarketWideCircuitBreakerDeclineLevelMessage[1].value] ],
         sent  |-> <<67>> \o LaidMarketWideCircuitBreakerDeclineLevelMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> MarketWideCircuitBreakerStatusMessageCode, body |-> LaidMarketWideCircuitBreakerStatusMessage[1].value] ],
         sent  |-> <<68>> \o LaidMarketWideCircuitBreakerStatusMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> AuctionCollarMessageCode, body |-> LaidAuctionCollarMessage[1].value] ],
         sent  |-> <<69>> \o LaidAuctionCollarMessage[1].sent ],
       [ value |-> [ administrativeMessagePayload |-> [tag |-> SessionCloseRecapMessageCode, body |-> LaidSessionCloseRecapMessage[1].value] ],
         sent  |-> <<82>> \o LaidSessionCloseRecapMessage[1].sent ] >>

(* Administrative Message writes every byte where the model places it, and reads it from there *)
LayoutAdministrativeMessage ==
    \A at \in DOMAIN LaidAdministrativeMessage :
        LET laid == LaidAdministrativeMessage[at]
            read == DecodeAdministrativeMessage(laid.sent)
        IN  /\ EncodeAdministrativeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Start Of Day Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStartOfDayMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Start Of Day Message writes every byte where the model places it, and reads it from there *)
LayoutStartOfDayMessage ==
    \A at \in DOMAIN LaidStartOfDayMessage :
        LET laid == LaidStartOfDayMessage[at]
            read == DecodeStartOfDayMessage(laid.sent)
        IN  /\ EncodeStartOfDayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Day Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfDayMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* End Of Day Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfDayMessage ==
    \A at \in DOMAIN LaidEndOfDayMessage :
        LET laid == LaidEndOfDayMessage[at]
            read == DecodeEndOfDayMessage(laid.sent)
        IN  /\ EncodeEndOfDayMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Session Open Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSessionOpenMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Market Session Open Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSessionOpenMessage ==
    \A at \in DOMAIN LaidMarketSessionOpenMessage :
        LET laid == LaidMarketSessionOpenMessage[at]
            read == DecodeMarketSessionOpenMessage(laid.sent)
        IN  /\ EncodeMarketSessionOpenMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Session Close Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketSessionCloseMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Market Session Close Message writes every byte where the model places it, and reads it from there *)
LayoutMarketSessionCloseMessage ==
    \A at \in DOMAIN LaidMarketSessionCloseMessage :
        LET laid == LaidMarketSessionCloseMessage[at]
            read == DecodeMarketSessionCloseMessage(laid.sent)
        IN  /\ EncodeMarketSessionCloseMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Transmissions Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTransmissionsMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* End Of Transmissions Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfTransmissionsMessage ==
    \A at \in DOMAIN LaidEndOfTransmissionsMessage :
        LET laid == LaidEndOfTransmissionsMessage[at]
            read == DecodeEndOfTransmissionsMessage(laid.sent)
        IN  /\ EncodeEndOfTransmissionsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Wipe Out Message laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteWipeOutMessage ==
    << [ value |-> [ marketCenterOriginator |-> Placed(1, 1),
                     subMarketCenterId      |-> Placed(2, 1),
                     sipTimestamp           |-> Placed(3, 8),
                     timestamp1             |-> Placed(11, 8),
                     participantToken       |-> Placed(19, 8) ],
         sent  |-> Placed(1, 26) ] >>

(* Quote Wipe Out Message writes every byte where the model places it, and reads it from there *)
LayoutQuoteWipeOutMessage ==
    \A at \in DOMAIN LaidQuoteWipeOutMessage :
        LET laid == LaidQuoteWipeOutMessage[at]
            read == DecodeQuoteWipeOutMessage(laid.sent)
        IN  /\ EncodeQuoteWipeOutMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Control Message laid out: what each field holds, and the bytes the model sends it as *)
LaidControlMessage ==
    << [ value |-> [ controlMessagePayload |-> [tag |-> StartOfDayMessageCode, body |-> LaidStartOfDayMessage[1].value] ],
         sent  |-> <<73>> \o LaidStartOfDayMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfDayMessageCode, body |-> LaidEndOfDayMessage[1].value] ],
         sent  |-> <<74>> \o LaidEndOfDayMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> MarketSessionOpenMessageCode, body |-> LaidMarketSessionOpenMessage[1].value] ],
         sent  |-> <<79>> \o LaidMarketSessionOpenMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> MarketSessionCloseMessageCode, body |-> LaidMarketSessionCloseMessage[1].value] ],
         sent  |-> <<67>> \o LaidMarketSessionCloseMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> EndOfTransmissionsMessageCode, body |-> LaidEndOfTransmissionsMessage[1].value] ],
         sent  |-> <<90>> \o LaidEndOfTransmissionsMessage[1].sent ],
       [ value |-> [ controlMessagePayload |-> [tag |-> QuoteWipeOutMessageCode, body |-> LaidQuoteWipeOutMessage[1].value] ],
         sent  |-> <<80>> \o LaidQuoteWipeOutMessage[1].sent ] >>

(* Control Message writes every byte where the model places it, and reads it from there *)
LayoutControlMessage ==
    \A at \in DOMAIN LaidControlMessage :
        LET laid == LaidControlMessage[at]
            read == DecodeControlMessage(laid.sent)
        IN  /\ EncodeControlMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ messageLength   |-> 258,
              version         |-> Placed(3, 1),
              categoryPayload |-> [tag |-> QuoteMessageCode, body |-> LaidQuoteMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<1, 2>> \o Placed(3, 1) \o <<81>> \o LaidQuoteMessage[1].sent ],
       [ value |-> [first EXCEPT !.categoryPayload = [tag |-> AdministrativeMessageCode, body |-> LaidAdministrativeMessage[1].value]],
         sent  |-> <<1, 2>> \o Placed(3, 1) \o <<65>> \o LaidAdministrativeMessage[1].sent ],
       [ value |-> [first EXCEPT !.categoryPayload = [tag |-> ControlMessageCode, body |-> LaidControlMessage[1].value]],
         sent  |-> <<1, 2>> \o Placed(3, 1) \o <<67>> \o LaidControlMessage[1].sent ] >>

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
    << [ value |-> [ session        |-> Placed(1, 10),
                     sequenceNumber |-> Placed(11, 8),
                     message        |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 18) \o <<0, 2>> \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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

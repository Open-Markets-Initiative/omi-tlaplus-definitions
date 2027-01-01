--------------------- MODULE Mx_SolaMulticast_v1_12_2 ----------------------
(***************************************************************************)
(* TMX Group Sola Multicast v1.12.2                                        *)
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
(* Note: Strike Price Fraction Pair is chosen by Strike Price Fraction     *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Trade Price Fraction Pair is chosen by Trade Price Fraction       *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Net Change Fraction Pair is chosen by Net Change Fraction         *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Net Change Future Options Trade Message Fraction Pair is chosen   *)
(* by Net Change Fraction Indicator, which every arm reads at the same     *)
(* place among fields of the same widths, and every value of it reads one  *)
(* of them: each arm is the same bytes, read as those bytes, and what the  *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Strike Price Schedule Notice Fraction Pair is chosen by Strike    *)
(* Price Fraction Indicator, which every arm reads at the same place among *)
(* fields of the same widths, and every value of it reads one of them:     *)
(* each arm is the same bytes, read as those bytes, and what the choice    *)
(* names is how they are read.                                             *)
(*                                                                         *)
(* Note: Bid Price Quote is chosen by Bid Price Quote Opening, which every *)
(* arm reads at the same place among fields of the same widths, and every  *)
(* value of it reads one of them: each arm is the same bytes, read as      *)
(* those bytes, and what the choice names is how they are read.            *)
(*                                                                         *)
(* Note: Ask Price Quote is chosen by Ask Price Quote Opening, which every *)
(* arm reads at the same place among fields of the same widths, and every  *)
(* value of it reads one of them: each arm is the same bytes, read as      *)
(* those bytes, and what the choice names is how they are read.            *)
(*                                                                         *)
(* Note: Ask Price Futures Depth Market Depth Level HF is chosen by Ask    *)
(* Price Futures Depth Opening, which every arm reads at the same place    *)
(* among fields of the same widths, and every value of it reads one of     *)
(* them: each arm is the same bytes, read as those bytes, and what the     *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Price Fraction Pair is chosen by Price Fraction Indicator, which  *)
(* every arm reads at the same place among fields of the same widths, and  *)
(* every value of it reads one of them: each arm is the same bytes, read   *)
(* as those bytes, and what the choice names is how they are read.         *)
(*                                                                         *)
(* Note: Maximum Threshold Price Fraction Pair is chosen by Maximum        *)
(* Threshold Price Fraction Indicator, which every arm reads at the same   *)
(* place among fields of the same widths, and every value of it reads one  *)
(* of them: each arm is the same bytes, read as those bytes, and what the  *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Minimum Threshold Price Fraction Pair is chosen by Minimum        *)
(* Threshold Price Fraction Indicator, which every arm reads at the same   *)
(* place among fields of the same widths, and every value of it reads one  *)
(* of them: each arm is the same bytes, read as those bytes, and what the  *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Tick Increment is chosen by Tick Increment Fraction Indicator,    *)
(* which every arm reads at the same place among fields of the same        *)
(* widths, and every value of it reads one of them: each arm is the same   *)
(* bytes, read as those bytes, and what the choice names is how they are   *)
(* read.                                                                   *)
(*                                                                         *)
(* Note: Tick Value Fraction Pair is chosen by Tick Value Fraction         *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Maximum Threshold Price Futures Fraction Pair is chosen by        *)
(* Maximum Threshold Price Fraction Indicator, which every arm reads at    *)
(* the same place among fields of the same widths, and every value of it   *)
(* reads one of them: each arm is the same bytes, read as those bytes, and *)
(* what the choice names is how they are read.                             *)
(*                                                                         *)
(* Note: Minimum Threshold Price Futures Fraction Pair is chosen by        *)
(* Minimum Threshold Price Fraction Indicator, which every arm reads at    *)
(* the same place among fields of the same widths, and every value of it   *)
(* reads one of them: each arm is the same bytes, read as those bytes, and *)
(* what the choice names is how they are read.                             *)
(*                                                                         *)
(* Note: Bid Price Summary Fraction Pair is chosen by Bid Price Fraction   *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Ask Price Summary Fraction Pair is chosen by Ask Price Fraction   *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Last Price Fraction Pair is chosen by Last Price Fraction         *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Open Price Fraction Pair is chosen by Open Price Fraction         *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: High Price Fraction Pair is chosen by High Price Fraction         *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Low Price Fraction Pair is chosen by Low Price Fraction           *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Settlement Price Fraction Pair is chosen by Settlement Price      *)
(* Fraction Indicator, which every arm reads at the same place among       *)
(* fields of the same widths, and every value of it reads one of them:     *)
(* each arm is the same bytes, read as those bytes, and what the choice    *)
(* names is how they are read.                                             *)
(*                                                                         *)
(* Note: Previous Settlement Price Fraction Pair is chosen by Previous     *)
(* Settlement Price Fraction Indicator, which every arm reads at the same  *)
(* place among fields of the same widths, and every value of it reads one  *)
(* of them: each arm is the same bytes, read as those bytes, and what the  *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Opening Price Fraction Pair is chosen by Opening Price Fraction   *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Settlement Price Future Options Summary Message Fraction Pair is  *)
(* chosen by Settlement Price Fraction Indicator, which every arm reads at *)
(* the same place among fields of the same widths, and every value of it   *)
(* reads one of them: each arm is the same bytes, read as those bytes, and *)
(* what the choice names is how they are read.                             *)
(*                                                                         *)
(* Note: Previous Settlement Fraction Pair is chosen by Previous           *)
(* Settlement Fraction Indicator, which every arm reads at the same place  *)
(* among fields of the same widths, and every value of it reads one of     *)
(* them: each arm is the same bytes, read as those bytes, and what the     *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: External Price At Source Fraction Pair is chosen by External      *)
(* Price Fraction Indicator, which every arm reads at the same place among *)
(* fields of the same widths, and every value of it reads one of them:     *)
(* each arm is the same bytes, read as those bytes, and what the choice    *)
(* names is how they are read.                                             *)
(*                                                                         *)
(* Note: Min Price Fraction Pair is chosen by Min Price Fraction           *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Tick Price Fraction Pair is chosen by Tick Price Fraction         *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
(*                                                                         *)
(* Note: Sola Frame is of no one width: each is read by its own fields,    *)
(* and since every reading of it takes at least 26 bytes off the reader    *)
(* the run ends where the data does.                                       *)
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
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader(message) ==
    message.messageTimestamp

DecodeLongMessageHeader(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader ==
    { ZeroLongMessageHeader }
        \cup { [ZeroLongMessageHeader EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Symbol: 20 bytes                                                 *)
(***************************************************************************)

OptionSymbol ==
    [ rootSymbol              : Sample(6),
      expiryMonth             : Sample(1),
      filler1                 : Sample(1),
      strikePriceFractionPair : Sample(8),
      expiryYear              : Sample(2),
      expiryDay               : Sample(2) ]

EncodeOptionSymbol(message) ==
    message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceFractionPair
        \o message.expiryYear
        \o message.expiryDay

DecodeOptionSymbol(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         expiryMonth             |-> expiryMonth.value,
         filler1                 |-> filler1.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value,
         expiryYear              |-> expiryYear.value,
         expiryDay               |-> expiryDay.value ], expiryDay.rest)

ZeroOptionSymbol ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      expiryMonth             |-> [i \in 1 .. 1 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0] ]

(* Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedOptionSymbol ==
    { ZeroOptionSymbol }
        \cup { [ZeroOptionSymbol EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSymbol EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSymbol EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSymbol EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Trade Message: 83 bytes                                          *)
(***************************************************************************)

OptionTradeMessage ==
    [ longMessageHeader      : LongMessageHeader,
      exchangeId             : Sample(1),
      optionSymbol           : OptionSymbol,
      volume                 : Sample(8),
      tradePriceFractionPair : Sample(8),
      netChangeSign          : Sample(1),
      netChangeFractionPair  : Sample(8),
      filler6                : Sample(6),
      tradeTimestamp         : Sample(9),
      filler1                : Sample(1),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeOptionTradeMessage(message) ==
    EncodeLongMessageHeader(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeOptionSymbol(message.optionSymbol)
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.filler6
        \o message.tradeTimestamp
        \o message.filler1
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeOptionTradeMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET optionSymbol == DecodeOptionSymbol(exchangeId.rest) IN IF ~optionSymbol.ok THEN Fail ELSE
    LET volume == ReadBytes(optionSymbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 8) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET filler1 == ReadBytes(tradeTimestamp.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(filler1.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         optionSymbol           |-> optionSymbol.value,
         volume                 |-> volume.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         netChangeSign          |-> netChangeSign.value,
         netChangeFractionPair  |-> netChangeFractionPair.value,
         filler6                |-> filler6.value,
         tradeTimestamp         |-> tradeTimestamp.value,
         filler1                |-> filler1.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroOptionTradeMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      optionSymbol           |-> ZeroOptionSymbol,
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      netChangeSign          |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair  |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp         |-> [i \in 1 .. 9 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Option Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeMessage ==
    { ZeroOptionTradeMessage }
        \cup { [ZeroOptionTradeMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader }
        \cup { [ZeroOptionTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.optionSymbol = one] : one \in CheckedOptionSymbol }
        \cup { [ZeroOptionTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader2 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader2(message) ==
    message.messageTimestamp

DecodeLongMessageHeader2(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader2 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader2 ==
    { ZeroLongMessageHeader2 }
        \cup { [ZeroLongMessageHeader2 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Option Symbol: 20 bytes                                          *)
(***************************************************************************)

FutureOptionSymbol ==
    [ rootSymbol              : Sample(6),
      symbolMonth             : Sample(1),
      symbolYear              : Sample(2),
      expiryDay               : Sample(2),
      callPutCode             : Sample(1),
      strikePriceFractionPair : Sample(8) ]

EncodeFutureOptionSymbol(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceFractionPair

DecodeFutureOptionSymbol(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         symbolMonth             |-> symbolMonth.value,
         symbolYear              |-> symbolYear.value,
         expiryDay               |-> expiryDay.value,
         callPutCode             |-> callPutCode.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value ], strikePriceFractionPair.rest)

ZeroFutureOptionSymbol ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      symbolMonth             |-> [i \in 1 .. 1 |-> 0],
      symbolYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0],
      callPutCode             |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Future Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionSymbol ==
    { ZeroFutureOptionSymbol }
        \cup { [ZeroFutureOptionSymbol EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionSymbol EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Trade Message: 84 bytes                                  *)
(***************************************************************************)

FutureOptionsTradeMessage ==
    [ longMessageHeader                              : LongMessageHeader2,
      exchangeId                                     : Sample(1),
      futureOptionSymbol                             : FutureOptionSymbol,
      volume                                         : Sample(8),
      tradePriceFractionPair                         : Sample(8),
      priceIndicatorMarker                           : Sample(1),
      netChangeSign                                  : Sample(1),
      netChangeFutureOptionsTradeMessageFractionPair : Sample(8),
      filler6                                        : Sample(6),
      tradeTimestamp                                 : Sample(9),
      filler2                                        : Sample(2),
      tradeNumber                                    : Sample(8) ]

EncodeFutureOptionsTradeMessage(message) ==
    EncodeLongMessageHeader2(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureOptionSymbol(message.futureOptionSymbol)
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.priceIndicatorMarker
        \o message.netChangeSign
        \o message.netChangeFutureOptionsTradeMessageFractionPair
        \o message.filler6
        \o message.tradeTimestamp
        \o message.filler2
        \o message.tradeNumber

DecodeFutureOptionsTradeMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader2(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureOptionSymbol == DecodeFutureOptionSymbol(exchangeId.rest) IN IF ~futureOptionSymbol.ok THEN Fail ELSE
    LET volume == ReadBytes(futureOptionSymbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 8) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(priceIndicatorMarker.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFutureOptionsTradeMessageFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFutureOptionsTradeMessageFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFutureOptionsTradeMessageFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET filler2 == ReadBytes(tradeTimestamp.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler2.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader                              |-> longMessageHeader.value,
         exchangeId                                     |-> exchangeId.value,
         futureOptionSymbol                             |-> futureOptionSymbol.value,
         volume                                         |-> volume.value,
         tradePriceFractionPair                         |-> tradePriceFractionPair.value,
         priceIndicatorMarker                           |-> priceIndicatorMarker.value,
         netChangeSign                                  |-> netChangeSign.value,
         netChangeFutureOptionsTradeMessageFractionPair |-> netChangeFutureOptionsTradeMessageFractionPair.value,
         filler6                                        |-> filler6.value,
         tradeTimestamp                                 |-> tradeTimestamp.value,
         filler2                                        |-> filler2.value,
         tradeNumber                                    |-> tradeNumber.value ], tradeNumber.rest)

ZeroFutureOptionsTradeMessage ==
    [ longMessageHeader                              |-> ZeroLongMessageHeader2,
      exchangeId                                     |-> [i \in 1 .. 1 |-> 0],
      futureOptionSymbol                             |-> ZeroFutureOptionSymbol,
      volume                                         |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair                         |-> [i \in 1 .. 8 |-> 0],
      priceIndicatorMarker                           |-> [i \in 1 .. 1 |-> 0],
      netChangeSign                                  |-> [i \in 1 .. 1 |-> 0],
      netChangeFutureOptionsTradeMessageFractionPair |-> [i \in 1 .. 8 |-> 0],
      filler6                                        |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp                                 |-> [i \in 1 .. 9 |-> 0],
      filler2                                        |-> [i \in 1 .. 2 |-> 0],
      tradeNumber                                    |-> [i \in 1 .. 8 |-> 0] ]

(* Future Options Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsTradeMessage ==
    { ZeroFutureOptionsTradeMessage }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader2 }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.futureOptionSymbol = one] : one \in CheckedFutureOptionSymbol }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.netChangeFutureOptionsTradeMessageFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader3 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader3(message) ==
    message.messageTimestamp

DecodeLongMessageHeader3(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader3 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader3 ==
    { ZeroLongMessageHeader3 }
        \cup { [ZeroLongMessageHeader3 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct ==
    { ZeroFutureProduct }
        \cup { [ZeroFutureProduct EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Futures Trade Message: 73 bytes                                         *)
(***************************************************************************)

FuturesTradeMessage ==
    [ longMessageHeader      : LongMessageHeader3,
      exchangeId             : Sample(1),
      futureProduct          : FutureProduct,
      volume                 : Sample(8),
      tradePriceFractionPair : Sample(8),
      netChangeSign          : Sample(1),
      netChangeFractionPair  : Sample(8),
      filler6                : Sample(6),
      tradeTimestamp         : Sample(9),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeFuturesTradeMessage(message) ==
    EncodeLongMessageHeader3(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct(message.futureProduct)
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.filler6
        \o message.tradeTimestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeFuturesTradeMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader3(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET volume == ReadBytes(futureProduct.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 8) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(tradeTimestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         futureProduct          |-> futureProduct.value,
         volume                 |-> volume.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         netChangeSign          |-> netChangeSign.value,
         netChangeFractionPair  |-> netChangeFractionPair.value,
         filler6                |-> filler6.value,
         tradeTimestamp         |-> tradeTimestamp.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroFuturesTradeMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader3,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      futureProduct          |-> ZeroFutureProduct,
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      netChangeSign          |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair  |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp         |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Futures Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesTradeMessage ==
    { ZeroFuturesTradeMessage }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader3 }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader4 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader4(message) ==
    message.messageTimestamp

DecodeLongMessageHeader4(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader4 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader4 ==
    { ZeroLongMessageHeader4 }
        \cup { [ZeroLongMessageHeader4 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Strategy Trade Message: 93 bytes                                        *)
(***************************************************************************)

StrategyTradeMessage ==
    [ longMessageHeader      : LongMessageHeader4,
      exchangeId             : Sample(1),
      symbol                 : Sample(30),
      volume                 : Sample(8),
      tradePriceSign         : Sample(1),
      tradePriceFractionPair : Sample(8),
      netChangeSign          : Sample(1),
      netChangeFractionPair  : Sample(8),
      filler6                : Sample(6),
      tradeTimestamp         : Sample(9),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeStrategyTradeMessage(message) ==
    EncodeLongMessageHeader4(message.longMessageHeader)
        \o message.exchangeId
        \o message.symbol
        \o message.volume
        \o message.tradePriceSign
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.filler6
        \o message.tradeTimestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeStrategyTradeMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader4(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET volume == ReadBytes(symbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceSign == ReadBytes(volume.rest, 1) IN IF ~tradePriceSign.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(tradePriceSign.rest, 8) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(tradeTimestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         symbol                 |-> symbol.value,
         volume                 |-> volume.value,
         tradePriceSign         |-> tradePriceSign.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         netChangeSign          |-> netChangeSign.value,
         netChangeFractionPair  |-> netChangeFractionPair.value,
         filler6                |-> filler6.value,
         tradeTimestamp         |-> tradeTimestamp.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroStrategyTradeMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader4,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      symbol                 |-> [i \in 1 .. 30 |-> 0],
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceSign         |-> [i \in 1 .. 1 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      netChangeSign          |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair  |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp         |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Strategy Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyTradeMessage ==
    { ZeroStrategyTradeMessage }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader4 }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.tradePriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader5 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader5(message) ==
    message.messageTimestamp

DecodeLongMessageHeader5(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader5 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader5 ==
    { ZeroLongMessageHeader5 }
        \cup { [ZeroLongMessageHeader5 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Symbol: 20 bytes                                                 *)
(***************************************************************************)

OptionSymbol2 ==
    [ rootSymbol              : Sample(6),
      expiryMonth             : Sample(1),
      filler1                 : Sample(1),
      strikePriceFractionPair : Sample(8),
      expiryYear              : Sample(2),
      expiryDay               : Sample(2) ]

EncodeOptionSymbol2(message) ==
    message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceFractionPair
        \o message.expiryYear
        \o message.expiryDay

DecodeOptionSymbol2(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         expiryMonth             |-> expiryMonth.value,
         filler1                 |-> filler1.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value,
         expiryYear              |-> expiryYear.value,
         expiryDay               |-> expiryDay.value ], expiryDay.rest)

ZeroOptionSymbol2 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      expiryMonth             |-> [i \in 1 .. 1 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0] ]

(* Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedOptionSymbol2 ==
    { ZeroOptionSymbol2 }
        \cup { [ZeroOptionSymbol2 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSymbol2 EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol2 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol2 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSymbol2 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSymbol2 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Request For Quote Rfq Message: 42 bytes                          *)
(***************************************************************************)

OptionRequestForQuoteRfqMessage ==
    [ longMessageHeader   : LongMessageHeader5,
      exchangeId          : Sample(1),
      optionSymbol        : OptionSymbol2,
      requestedSize       : Sample(8),
      requestedMarketSide : Sample(1) ]

EncodeOptionRequestForQuoteRfqMessage(message) ==
    EncodeLongMessageHeader5(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeOptionSymbol2(message.optionSymbol)
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeOptionRequestForQuoteRfqMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader5(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET optionSymbol == DecodeOptionSymbol2(exchangeId.rest) IN IF ~optionSymbol.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(optionSymbol.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ longMessageHeader   |-> longMessageHeader.value,
         exchangeId          |-> exchangeId.value,
         optionSymbol        |-> optionSymbol.value,
         requestedSize       |-> requestedSize.value,
         requestedMarketSide |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroOptionRequestForQuoteRfqMessage ==
    [ longMessageHeader   |-> ZeroLongMessageHeader5,
      exchangeId          |-> [i \in 1 .. 1 |-> 0],
      optionSymbol        |-> ZeroOptionSymbol2,
      requestedSize       |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide |-> [i \in 1 .. 1 |-> 0] ]

(* Option Request For Quote Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionRequestForQuoteRfqMessage ==
    { ZeroOptionRequestForQuoteRfqMessage }
        \cup { [ZeroOptionRequestForQuoteRfqMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader5 }
        \cup { [ZeroOptionRequestForQuoteRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionRequestForQuoteRfqMessage EXCEPT !.optionSymbol = one] : one \in CheckedOptionSymbol2 }
        \cup { [ZeroOptionRequestForQuoteRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroOptionRequestForQuoteRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader6 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader6(message) ==
    message.messageTimestamp

DecodeLongMessageHeader6(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader6 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader6 ==
    { ZeroLongMessageHeader6 }
        \cup { [ZeroLongMessageHeader6 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Option Symbol: 20 bytes                                          *)
(***************************************************************************)

FutureOptionSymbol2 ==
    [ rootSymbol              : Sample(6),
      symbolMonth             : Sample(1),
      symbolYear              : Sample(2),
      expiryDay               : Sample(2),
      callPutCode             : Sample(1),
      strikePriceFractionPair : Sample(8) ]

EncodeFutureOptionSymbol2(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceFractionPair

DecodeFutureOptionSymbol2(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         symbolMonth             |-> symbolMonth.value,
         symbolYear              |-> symbolYear.value,
         expiryDay               |-> expiryDay.value,
         callPutCode             |-> callPutCode.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value ], strikePriceFractionPair.rest)

ZeroFutureOptionSymbol2 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      symbolMonth             |-> [i \in 1 .. 1 |-> 0],
      symbolYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0],
      callPutCode             |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Future Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionSymbol2 ==
    { ZeroFutureOptionSymbol2 }
        \cup { [ZeroFutureOptionSymbol2 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionSymbol2 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol2 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol2 EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol2 EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol2 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Request For Quote Rfq Message: 42 bytes                  *)
(***************************************************************************)

FutureOptionsRequestForQuoteRfqMessage ==
    [ longMessageHeader   : LongMessageHeader6,
      exchangeId          : Sample(1),
      futureOptionSymbol  : FutureOptionSymbol2,
      requestedSize       : Sample(8),
      requestedMarketSide : Sample(1) ]

EncodeFutureOptionsRequestForQuoteRfqMessage(message) ==
    EncodeLongMessageHeader6(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureOptionSymbol2(message.futureOptionSymbol)
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeFutureOptionsRequestForQuoteRfqMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader6(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureOptionSymbol == DecodeFutureOptionSymbol2(exchangeId.rest) IN IF ~futureOptionSymbol.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(futureOptionSymbol.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ longMessageHeader   |-> longMessageHeader.value,
         exchangeId          |-> exchangeId.value,
         futureOptionSymbol  |-> futureOptionSymbol.value,
         requestedSize       |-> requestedSize.value,
         requestedMarketSide |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroFutureOptionsRequestForQuoteRfqMessage ==
    [ longMessageHeader   |-> ZeroLongMessageHeader6,
      exchangeId          |-> [i \in 1 .. 1 |-> 0],
      futureOptionSymbol  |-> ZeroFutureOptionSymbol2,
      requestedSize       |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide |-> [i \in 1 .. 1 |-> 0] ]

(* Future Options Request For Quote Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsRequestForQuoteRfqMessage ==
    { ZeroFutureOptionsRequestForQuoteRfqMessage }
        \cup { [ZeroFutureOptionsRequestForQuoteRfqMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader6 }
        \cup { [ZeroFutureOptionsRequestForQuoteRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsRequestForQuoteRfqMessage EXCEPT !.futureOptionSymbol = one] : one \in CheckedFutureOptionSymbol2 }
        \cup { [ZeroFutureOptionsRequestForQuoteRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsRequestForQuoteRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader7 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader7(message) ==
    message.messageTimestamp

DecodeLongMessageHeader7(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader7 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader7 ==
    { ZeroLongMessageHeader7 }
        \cup { [ZeroLongMessageHeader7 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct2 ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct2(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct2(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct2 ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct2 ==
    { ZeroFutureProduct2 }
        \cup { [ZeroFutureProduct2 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct2 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct2 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct2 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Futures Request For Quote Rfq Message: 33 bytes                         *)
(***************************************************************************)

FuturesRequestForQuoteRfqMessage ==
    [ longMessageHeader   : LongMessageHeader7,
      exchangeId          : Sample(1),
      futureProduct       : FutureProduct2,
      requestedSize       : Sample(8),
      requestedMarketSide : Sample(1) ]

EncodeFuturesRequestForQuoteRfqMessage(message) ==
    EncodeLongMessageHeader7(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct2(message.futureProduct)
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeFuturesRequestForQuoteRfqMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader7(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct2(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(futureProduct.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ longMessageHeader   |-> longMessageHeader.value,
         exchangeId          |-> exchangeId.value,
         futureProduct       |-> futureProduct.value,
         requestedSize       |-> requestedSize.value,
         requestedMarketSide |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroFuturesRequestForQuoteRfqMessage ==
    [ longMessageHeader   |-> ZeroLongMessageHeader7,
      exchangeId          |-> [i \in 1 .. 1 |-> 0],
      futureProduct       |-> ZeroFutureProduct2,
      requestedSize       |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide |-> [i \in 1 .. 1 |-> 0] ]

(* Futures Request For Quote Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesRequestForQuoteRfqMessage ==
    { ZeroFuturesRequestForQuoteRfqMessage }
        \cup { [ZeroFuturesRequestForQuoteRfqMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader7 }
        \cup { [ZeroFuturesRequestForQuoteRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesRequestForQuoteRfqMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct2 }
        \cup { [ZeroFuturesRequestForQuoteRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroFuturesRequestForQuoteRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader8 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader8(message) ==
    message.messageTimestamp

DecodeLongMessageHeader8(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader8 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader8 ==
    { ZeroLongMessageHeader8 }
        \cup { [ZeroLongMessageHeader8 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Strategy Request For Quote Rfq Message: 52 bytes                        *)
(***************************************************************************)

StrategyRequestForQuoteRfqMessage ==
    [ longMessageHeader   : LongMessageHeader8,
      exchangeId          : Sample(1),
      symbol              : Sample(30),
      requestedSize       : Sample(8),
      requestedMarketSide : Sample(1) ]

EncodeStrategyRequestForQuoteRfqMessage(message) ==
    EncodeLongMessageHeader8(message.longMessageHeader)
        \o message.exchangeId
        \o message.symbol
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeStrategyRequestForQuoteRfqMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader8(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(symbol.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ longMessageHeader   |-> longMessageHeader.value,
         exchangeId          |-> exchangeId.value,
         symbol              |-> symbol.value,
         requestedSize       |-> requestedSize.value,
         requestedMarketSide |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroStrategyRequestForQuoteRfqMessage ==
    [ longMessageHeader   |-> ZeroLongMessageHeader8,
      exchangeId          |-> [i \in 1 .. 1 |-> 0],
      symbol              |-> [i \in 1 .. 30 |-> 0],
      requestedSize       |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Request For Quote Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyRequestForQuoteRfqMessage ==
    { ZeroStrategyRequestForQuoteRfqMessage }
        \cup { [ZeroStrategyRequestForQuoteRfqMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader8 }
        \cup { [ZeroStrategyRequestForQuoteRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyRequestForQuoteRfqMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyRequestForQuoteRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroStrategyRequestForQuoteRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader9 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader9(message) ==
    message.messageTimestamp

DecodeLongMessageHeader9(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader9 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader9 ==
    { ZeroLongMessageHeader9 }
        \cup { [ZeroLongMessageHeader9 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Symbol Schedule Notice: 20 bytes                                 *)
(***************************************************************************)

OptionSymbolScheduleNotice ==
    [ rootSymbol                            : Sample(6),
      expiryMonth                           : Sample(1),
      filler1                               : Sample(1),
      strikePriceScheduleNoticeFractionPair : Sample(8),
      expiryYear                            : Sample(2),
      expiryDay                             : Sample(2) ]

EncodeOptionSymbolScheduleNotice(message) ==
    message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceScheduleNoticeFractionPair
        \o message.expiryYear
        \o message.expiryDay

DecodeOptionSymbolScheduleNotice(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceScheduleNoticeFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceScheduleNoticeFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceScheduleNoticeFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol                            |-> rootSymbol.value,
         expiryMonth                           |-> expiryMonth.value,
         filler1                               |-> filler1.value,
         strikePriceScheduleNoticeFractionPair |-> strikePriceScheduleNoticeFractionPair.value,
         expiryYear                            |-> expiryYear.value,
         expiryDay                             |-> expiryDay.value ], expiryDay.rest)

ZeroOptionSymbolScheduleNotice ==
    [ rootSymbol                            |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                           |-> [i \in 1 .. 1 |-> 0],
      filler1                               |-> [i \in 1 .. 1 |-> 0],
      strikePriceScheduleNoticeFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear                            |-> [i \in 1 .. 2 |-> 0],
      expiryDay                             |-> [i \in 1 .. 2 |-> 0] ]

(* Option Symbol Schedule Notice at zero, then each field in turn at the values it is checked at *)
CheckedOptionSymbolScheduleNotice ==
    { ZeroOptionSymbolScheduleNotice }
        \cup { [ZeroOptionSymbolScheduleNotice EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSymbolScheduleNotice EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbolScheduleNotice EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbolScheduleNotice EXCEPT !.strikePriceScheduleNoticeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSymbolScheduleNotice EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSymbolScheduleNotice EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Instrument Schedule Notice Option Message: 40 bytes                     *)
(***************************************************************************)

InstrumentScheduleNoticeOptionMessage ==
    [ longMessageHeader          : LongMessageHeader9,
      exchangeId                 : Sample(1),
      optionSymbolScheduleNotice : OptionSymbolScheduleNotice,
      seriesStatus               : Sample(1),
      scheduledStatusChangeTime  : Sample(6) ]

EncodeInstrumentScheduleNoticeOptionMessage(message) ==
    EncodeLongMessageHeader9(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeOptionSymbolScheduleNotice(message.optionSymbolScheduleNotice)
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeOptionMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader9(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET optionSymbolScheduleNotice == DecodeOptionSymbolScheduleNotice(exchangeId.rest) IN IF ~optionSymbolScheduleNotice.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(optionSymbolScheduleNotice.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ longMessageHeader          |-> longMessageHeader.value,
         exchangeId                 |-> exchangeId.value,
         optionSymbolScheduleNotice |-> optionSymbolScheduleNotice.value,
         seriesStatus               |-> seriesStatus.value,
         scheduledStatusChangeTime  |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeOptionMessage ==
    [ longMessageHeader          |-> ZeroLongMessageHeader9,
      exchangeId                 |-> [i \in 1 .. 1 |-> 0],
      optionSymbolScheduleNotice |-> ZeroOptionSymbolScheduleNotice,
      seriesStatus               |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime  |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Option Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeOptionMessage ==
    { ZeroInstrumentScheduleNoticeOptionMessage }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader9 }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.optionSymbolScheduleNotice = one] : one \in CheckedOptionSymbolScheduleNotice }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader10 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader10(message) ==
    message.messageTimestamp

DecodeLongMessageHeader10(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader10 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader10 ==
    { ZeroLongMessageHeader10 }
        \cup { [ZeroLongMessageHeader10 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Option Symbol: 20 bytes                                          *)
(***************************************************************************)

FutureOptionSymbol3 ==
    [ rootSymbol              : Sample(6),
      symbolMonth             : Sample(1),
      symbolYear              : Sample(2),
      expiryDay               : Sample(2),
      callPutCode             : Sample(1),
      strikePriceFractionPair : Sample(8) ]

EncodeFutureOptionSymbol3(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceFractionPair

DecodeFutureOptionSymbol3(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         symbolMonth             |-> symbolMonth.value,
         symbolYear              |-> symbolYear.value,
         expiryDay               |-> expiryDay.value,
         callPutCode             |-> callPutCode.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value ], strikePriceFractionPair.rest)

ZeroFutureOptionSymbol3 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      symbolMonth             |-> [i \in 1 .. 1 |-> 0],
      symbolYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0],
      callPutCode             |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Future Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionSymbol3 ==
    { ZeroFutureOptionSymbol3 }
        \cup { [ZeroFutureOptionSymbol3 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionSymbol3 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol3 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol3 EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol3 EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol3 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Instrument Schedule Notice Futures Option Message: 40 bytes             *)
(***************************************************************************)

InstrumentScheduleNoticeFuturesOptionMessage ==
    [ longMessageHeader         : LongMessageHeader10,
      exchangeId                : Sample(1),
      futureOptionSymbol        : FutureOptionSymbol3,
      seriesStatus              : Sample(1),
      scheduledStatusChangeTime : Sample(6) ]

EncodeInstrumentScheduleNoticeFuturesOptionMessage(message) ==
    EncodeLongMessageHeader10(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureOptionSymbol3(message.futureOptionSymbol)
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeFuturesOptionMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader10(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureOptionSymbol == DecodeFutureOptionSymbol3(exchangeId.rest) IN IF ~futureOptionSymbol.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(futureOptionSymbol.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ longMessageHeader         |-> longMessageHeader.value,
         exchangeId                |-> exchangeId.value,
         futureOptionSymbol        |-> futureOptionSymbol.value,
         seriesStatus              |-> seriesStatus.value,
         scheduledStatusChangeTime |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeFuturesOptionMessage ==
    [ longMessageHeader         |-> ZeroLongMessageHeader10,
      exchangeId                |-> [i \in 1 .. 1 |-> 0],
      futureOptionSymbol        |-> ZeroFutureOptionSymbol3,
      seriesStatus              |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Futures Option Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeFuturesOptionMessage ==
    { ZeroInstrumentScheduleNoticeFuturesOptionMessage }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader10 }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.futureOptionSymbol = one] : one \in CheckedFutureOptionSymbol3 }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader11 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader11(message) ==
    message.messageTimestamp

DecodeLongMessageHeader11(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader11 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader11 ==
    { ZeroLongMessageHeader11 }
        \cup { [ZeroLongMessageHeader11 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct3 ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct3(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct3(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct3 ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct3 ==
    { ZeroFutureProduct3 }
        \cup { [ZeroFutureProduct3 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct3 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct3 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct3 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Instrument Schedule Notice Future Message: 31 bytes                     *)
(***************************************************************************)

InstrumentScheduleNoticeFutureMessage ==
    [ longMessageHeader         : LongMessageHeader11,
      exchangeId                : Sample(1),
      futureProduct             : FutureProduct3,
      seriesStatus              : Sample(1),
      scheduledStatusChangeTime : Sample(6) ]

EncodeInstrumentScheduleNoticeFutureMessage(message) ==
    EncodeLongMessageHeader11(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct3(message.futureProduct)
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeFutureMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader11(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct3(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(futureProduct.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ longMessageHeader         |-> longMessageHeader.value,
         exchangeId                |-> exchangeId.value,
         futureProduct             |-> futureProduct.value,
         seriesStatus              |-> seriesStatus.value,
         scheduledStatusChangeTime |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeFutureMessage ==
    [ longMessageHeader         |-> ZeroLongMessageHeader11,
      exchangeId                |-> [i \in 1 .. 1 |-> 0],
      futureProduct             |-> ZeroFutureProduct3,
      seriesStatus              |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Future Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeFutureMessage ==
    { ZeroInstrumentScheduleNoticeFutureMessage }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader11 }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct3 }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader12 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader12(message) ==
    message.messageTimestamp

DecodeLongMessageHeader12(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader12 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader12 ==
    { ZeroLongMessageHeader12 }
        \cup { [ZeroLongMessageHeader12 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Instrument Schedule Notice Strategy Message: 50 bytes                   *)
(***************************************************************************)

InstrumentScheduleNoticeStrategyMessage ==
    [ longMessageHeader         : LongMessageHeader12,
      exchangeId                : Sample(1),
      strategySymbol            : Sample(30),
      seriesStatus              : Sample(1),
      scheduledStatusChangeTime : Sample(6) ]

EncodeInstrumentScheduleNoticeStrategyMessage(message) ==
    EncodeLongMessageHeader12(message.longMessageHeader)
        \o message.exchangeId
        \o message.strategySymbol
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeStrategyMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader12(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET strategySymbol == ReadBytes(exchangeId.rest, 30) IN IF ~strategySymbol.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(strategySymbol.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ longMessageHeader         |-> longMessageHeader.value,
         exchangeId                |-> exchangeId.value,
         strategySymbol            |-> strategySymbol.value,
         seriesStatus              |-> seriesStatus.value,
         scheduledStatusChangeTime |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeStrategyMessage ==
    [ longMessageHeader         |-> ZeroLongMessageHeader12,
      exchangeId                |-> [i \in 1 .. 1 |-> 0],
      strategySymbol            |-> [i \in 1 .. 30 |-> 0],
      seriesStatus              |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Strategy Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeStrategyMessage ==
    { ZeroInstrumentScheduleNoticeStrategyMessage }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader12 }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.strategySymbol = one] : one \in Sample(30) }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader13 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader13(message) ==
    message.messageTimestamp

DecodeLongMessageHeader13(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader13 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader13 ==
    { ZeroLongMessageHeader13 }
        \cup { [ZeroLongMessageHeader13 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Symbol: 20 bytes                                                 *)
(***************************************************************************)

OptionSymbol3 ==
    [ rootSymbol              : Sample(6),
      expiryMonth             : Sample(1),
      filler1                 : Sample(1),
      strikePriceFractionPair : Sample(8),
      expiryYear              : Sample(2),
      expiryDay               : Sample(2) ]

EncodeOptionSymbol3(message) ==
    message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceFractionPair
        \o message.expiryYear
        \o message.expiryDay

DecodeOptionSymbol3(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         expiryMonth             |-> expiryMonth.value,
         filler1                 |-> filler1.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value,
         expiryYear              |-> expiryYear.value,
         expiryDay               |-> expiryDay.value ], expiryDay.rest)

ZeroOptionSymbol3 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      expiryMonth             |-> [i \in 1 .. 1 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0] ]

(* Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedOptionSymbol3 ==
    { ZeroOptionSymbol3 }
        \cup { [ZeroOptionSymbol3 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSymbol3 EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol3 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol3 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSymbol3 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSymbol3 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Quote Message: 61 bytes                                          *)
(***************************************************************************)

OptionQuoteMessage ==
    [ longMessageHeader      : LongMessageHeader13,
      exchangeId             : Sample(1),
      optionSymbol           : OptionSymbol3,
      bidPriceQuote          : Sample(8),
      bidSize                : Sample(5),
      askPriceQuote          : Sample(8),
      askSize                : Sample(5),
      filler1                : Sample(1),
      instrumentStatusMarker : Sample(1) ]

EncodeOptionQuoteMessage(message) ==
    EncodeLongMessageHeader13(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeOptionSymbol3(message.optionSymbol)
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.askPriceQuote
        \o message.askSize
        \o message.filler1
        \o message.instrumentStatusMarker

DecodeOptionQuoteMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader13(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET optionSymbol == DecodeOptionSymbol3(exchangeId.rest) IN IF ~optionSymbol.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(optionSymbol.rest, 8) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(bidSize.rest, 8) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET filler1 == ReadBytes(askSize.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(filler1.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         optionSymbol           |-> optionSymbol.value,
         bidPriceQuote          |-> bidPriceQuote.value,
         bidSize                |-> bidSize.value,
         askPriceQuote          |-> askPriceQuote.value,
         askSize                |-> askSize.value,
         filler1                |-> filler1.value,
         instrumentStatusMarker |-> instrumentStatusMarker.value ], instrumentStatusMarker.rest)

ZeroOptionQuoteMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader13,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      optionSymbol           |-> ZeroOptionSymbol3,
      bidPriceQuote          |-> [i \in 1 .. 8 |-> 0],
      bidSize                |-> [i \in 1 .. 5 |-> 0],
      askPriceQuote          |-> [i \in 1 .. 8 |-> 0],
      askSize                |-> [i \in 1 .. 5 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      instrumentStatusMarker |-> [i \in 1 .. 1 |-> 0] ]

(* Option Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionQuoteMessage ==
    { ZeroOptionQuoteMessage }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader13 }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.optionSymbol = one] : one \in CheckedOptionSymbol3 }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.bidPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.askPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader14 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader14(message) ==
    message.messageTimestamp

DecodeLongMessageHeader14(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader14 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader14 ==
    { ZeroLongMessageHeader14 }
        \cup { [ZeroLongMessageHeader14 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Option Symbol: 20 bytes                                          *)
(***************************************************************************)

FutureOptionSymbol4 ==
    [ rootSymbol              : Sample(6),
      symbolMonth             : Sample(1),
      symbolYear              : Sample(2),
      expiryDay               : Sample(2),
      callPutCode             : Sample(1),
      strikePriceFractionPair : Sample(8) ]

EncodeFutureOptionSymbol4(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceFractionPair

DecodeFutureOptionSymbol4(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         symbolMonth             |-> symbolMonth.value,
         symbolYear              |-> symbolYear.value,
         expiryDay               |-> expiryDay.value,
         callPutCode             |-> callPutCode.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value ], strikePriceFractionPair.rest)

ZeroFutureOptionSymbol4 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      symbolMonth             |-> [i \in 1 .. 1 |-> 0],
      symbolYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0],
      callPutCode             |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Future Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionSymbol4 ==
    { ZeroFutureOptionSymbol4 }
        \cup { [ZeroFutureOptionSymbol4 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionSymbol4 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol4 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol4 EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol4 EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol4 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Quote Message: 61 bytes                                  *)
(***************************************************************************)

FutureOptionsQuoteMessage ==
    [ longMessageHeader      : LongMessageHeader14,
      exchangeId             : Sample(1),
      futureOptionSymbol     : FutureOptionSymbol4,
      bidPriceQuote          : Sample(8),
      bidSize                : Sample(5),
      askPriceQuote          : Sample(8),
      askSize                : Sample(5),
      instrumentStatusMarker : Sample(1),
      filler1                : Sample(1) ]

EncodeFutureOptionsQuoteMessage(message) ==
    EncodeLongMessageHeader14(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureOptionSymbol4(message.futureOptionSymbol)
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.askPriceQuote
        \o message.askSize
        \o message.instrumentStatusMarker
        \o message.filler1

DecodeFutureOptionsQuoteMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader14(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureOptionSymbol == DecodeFutureOptionSymbol4(exchangeId.rest) IN IF ~futureOptionSymbol.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(futureOptionSymbol.rest, 8) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(bidSize.rest, 8) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(askSize.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET filler1 == ReadBytes(instrumentStatusMarker.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         futureOptionSymbol     |-> futureOptionSymbol.value,
         bidPriceQuote          |-> bidPriceQuote.value,
         bidSize                |-> bidSize.value,
         askPriceQuote          |-> askPriceQuote.value,
         askSize                |-> askSize.value,
         instrumentStatusMarker |-> instrumentStatusMarker.value,
         filler1                |-> filler1.value ], filler1.rest)

ZeroFutureOptionsQuoteMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader14,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      futureOptionSymbol     |-> ZeroFutureOptionSymbol4,
      bidPriceQuote          |-> [i \in 1 .. 8 |-> 0],
      bidSize                |-> [i \in 1 .. 5 |-> 0],
      askPriceQuote          |-> [i \in 1 .. 8 |-> 0],
      askSize                |-> [i \in 1 .. 5 |-> 0],
      instrumentStatusMarker |-> [i \in 1 .. 1 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0] ]

(* Future Options Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsQuoteMessage ==
    { ZeroFutureOptionsQuoteMessage }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader14 }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.futureOptionSymbol = one] : one \in CheckedFutureOptionSymbol4 }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.bidPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.askPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader15 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader15(message) ==
    message.messageTimestamp

DecodeLongMessageHeader15(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader15 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader15 ==
    { ZeroLongMessageHeader15 }
        \cup { [ZeroLongMessageHeader15 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct4 ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct4(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct4(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct4 ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct4 ==
    { ZeroFutureProduct4 }
        \cup { [ZeroFutureProduct4 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct4 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct4 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct4 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Futures Quote Message: 51 bytes                                         *)
(***************************************************************************)

FuturesQuoteMessage ==
    [ longMessageHeader      : LongMessageHeader15,
      exchangeId             : Sample(1),
      futureProduct          : FutureProduct4,
      bidPriceQuote          : Sample(8),
      bidSize                : Sample(5),
      askPriceQuote          : Sample(8),
      askSize                : Sample(5),
      instrumentStatusMarker : Sample(1) ]

EncodeFuturesQuoteMessage(message) ==
    EncodeLongMessageHeader15(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct4(message.futureProduct)
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.askPriceQuote
        \o message.askSize
        \o message.instrumentStatusMarker

DecodeFuturesQuoteMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader15(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct4(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(futureProduct.rest, 8) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(bidSize.rest, 8) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(askSize.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         futureProduct          |-> futureProduct.value,
         bidPriceQuote          |-> bidPriceQuote.value,
         bidSize                |-> bidSize.value,
         askPriceQuote          |-> askPriceQuote.value,
         askSize                |-> askSize.value,
         instrumentStatusMarker |-> instrumentStatusMarker.value ], instrumentStatusMarker.rest)

ZeroFuturesQuoteMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader15,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      futureProduct          |-> ZeroFutureProduct4,
      bidPriceQuote          |-> [i \in 1 .. 8 |-> 0],
      bidSize                |-> [i \in 1 .. 5 |-> 0],
      askPriceQuote          |-> [i \in 1 .. 8 |-> 0],
      askSize                |-> [i \in 1 .. 5 |-> 0],
      instrumentStatusMarker |-> [i \in 1 .. 1 |-> 0] ]

(* Futures Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesQuoteMessage ==
    { ZeroFuturesQuoteMessage }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader15 }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct4 }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.bidPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.askPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader16 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader16(message) ==
    message.messageTimestamp

DecodeLongMessageHeader16(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader16 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader16 ==
    { ZeroLongMessageHeader16 }
        \cup { [ZeroLongMessageHeader16 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Strategy Quote Message: 72 bytes                                        *)
(***************************************************************************)

StrategyQuoteMessage ==
    [ longMessageHeader      : LongMessageHeader16,
      exchangeId             : Sample(1),
      symbol                 : Sample(30),
      bidPriceSign           : Sample(1),
      bidPriceQuote          : Sample(8),
      bidSize                : Sample(5),
      askPriceSign           : Sample(1),
      askPriceQuote          : Sample(8),
      askSize                : Sample(5),
      instrumentStatusMarker : Sample(1) ]

EncodeStrategyQuoteMessage(message) ==
    EncodeLongMessageHeader16(message.longMessageHeader)
        \o message.exchangeId
        \o message.symbol
        \o message.bidPriceSign
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.askPriceSign
        \o message.askPriceQuote
        \o message.askSize
        \o message.instrumentStatusMarker

DecodeStrategyQuoteMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader16(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(symbol.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(bidPriceSign.rest, 8) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(bidSize.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(askPriceSign.rest, 8) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(askSize.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         symbol                 |-> symbol.value,
         bidPriceSign           |-> bidPriceSign.value,
         bidPriceQuote          |-> bidPriceQuote.value,
         bidSize                |-> bidSize.value,
         askPriceSign           |-> askPriceSign.value,
         askPriceQuote          |-> askPriceQuote.value,
         askSize                |-> askSize.value,
         instrumentStatusMarker |-> instrumentStatusMarker.value ], instrumentStatusMarker.rest)

ZeroStrategyQuoteMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader16,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      symbol                 |-> [i \in 1 .. 30 |-> 0],
      bidPriceSign           |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote          |-> [i \in 1 .. 8 |-> 0],
      bidSize                |-> [i \in 1 .. 5 |-> 0],
      askPriceSign           |-> [i \in 1 .. 1 |-> 0],
      askPriceQuote          |-> [i \in 1 .. 8 |-> 0],
      askSize                |-> [i \in 1 .. 5 |-> 0],
      instrumentStatusMarker |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyQuoteMessage ==
    { ZeroStrategyQuoteMessage }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader16 }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.bidPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.askPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader17 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader17(message) ==
    message.messageTimestamp

DecodeLongMessageHeader17(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader17 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader17 ==
    { ZeroLongMessageHeader17 }
        \cup { [ZeroLongMessageHeader17 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Symbol: 20 bytes                                                 *)
(***************************************************************************)

OptionSymbol4 ==
    [ rootSymbol              : Sample(6),
      expiryMonth             : Sample(1),
      filler1                 : Sample(1),
      strikePriceFractionPair : Sample(8),
      expiryYear              : Sample(2),
      expiryDay               : Sample(2) ]

EncodeOptionSymbol4(message) ==
    message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceFractionPair
        \o message.expiryYear
        \o message.expiryDay

DecodeOptionSymbol4(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         expiryMonth             |-> expiryMonth.value,
         filler1                 |-> filler1.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value,
         expiryYear              |-> expiryYear.value,
         expiryDay               |-> expiryDay.value ], expiryDay.rest)

ZeroOptionSymbol4 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      expiryMonth             |-> [i \in 1 .. 1 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0] ]

(* Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedOptionSymbol4 ==
    { ZeroOptionSymbol4 }
        \cup { [ZeroOptionSymbol4 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSymbol4 EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol4 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol4 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSymbol4 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSymbol4 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Market Depth Level: 31 bytes                                            *)
(***************************************************************************)

MarketDepthLevel ==
    [ levelOfMarketDepth : Sample(1),
      bidPriceQuote      : Sample(8),
      bidSize            : Sample(5),
      numberOfBidOrders  : Sample(2),
      askPriceQuote      : Sample(8),
      askSize            : Sample(5),
      numberOfAskOrders  : Sample(2) ]

EncodeMarketDepthLevel(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceQuote
        \o message.askSize
        \o message.numberOfAskOrders

DecodeMarketDepthLevel(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(levelOfMarketDepth.rest, 8) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(numberOfBidOrders.rest, 8) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth |-> levelOfMarketDepth.value,
         bidPriceQuote      |-> bidPriceQuote.value,
         bidSize            |-> bidSize.value,
         numberOfBidOrders  |-> numberOfBidOrders.value,
         askPriceQuote      |-> askPriceQuote.value,
         askSize            |-> askSize.value,
         numberOfAskOrders  |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroMarketDepthLevel ==
    [ levelOfMarketDepth |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote      |-> [i \in 1 .. 8 |-> 0],
      bidSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders  |-> [i \in 1 .. 2 |-> 0],
      askPriceQuote      |-> [i \in 1 .. 8 |-> 0],
      askSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders  |-> [i \in 1 .. 2 |-> 0] ]

(* Market Depth Level at zero, then each field in turn at the values it is checked at *)
CheckedMarketDepthLevel ==
    { ZeroMarketDepthLevel }
        \cup { [ZeroMarketDepthLevel EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.bidPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.askPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroMarketDepthLevel EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Market Depth Level, written one after another *)
RECURSIVE EncodeMarketDepthLevelList(_)
EncodeMarketDepthLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDepthLevel(Head(messages)) \o EncodeMarketDepthLevelList(Tail(messages))

(* As many Market Depth Level as the field that counts them says *)
RECURSIVE ReadMarketDepthLevelList(_, _)
ReadMarketDepthLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDepthLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDepthLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Depth Level of each kind, for the lists that carry them *)
OneMarketDepthLevel == { ZeroMarketDepthLevel }

(***************************************************************************)
(* Option Market Depth Message                                             *)
(***************************************************************************)

OptionMarketDepthMessage ==
    [ longMessageHeader      : LongMessageHeader17,
      exchangeId             : Sample(1),
      optionSymbol           : OptionSymbol4,
      instrumentStatusMarker : Sample(1),
      marketDepthLevel       : SampleLists(OneMarketDepthLevel) ]

EncodeOptionMarketDepthMessage(message) ==
    EncodeLongMessageHeader17(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeOptionSymbol4(message.optionSymbol)
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.marketDepthLevel), 1)
        \o EncodeMarketDepthLevelList(message.marketDepthLevel)

DecodeOptionMarketDepthMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader17(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET optionSymbol == DecodeOptionSymbol4(exchangeId.rest) IN IF ~optionSymbol.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(optionSymbol.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET marketDepthLevel == ReadMarketDepthLevelList(numberOfLevel.rest, numberOfLevel.value) IN IF ~marketDepthLevel.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         optionSymbol           |-> optionSymbol.value,
         instrumentStatusMarker |-> instrumentStatusMarker.value,
         marketDepthLevel       |-> marketDepthLevel.value ], marketDepthLevel.rest)

ZeroOptionMarketDepthMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader17,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      optionSymbol           |-> ZeroOptionSymbol4,
      instrumentStatusMarker |-> [i \in 1 .. 1 |-> 0],
      marketDepthLevel       |-> << >> ]

(* Option Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionMarketDepthMessage ==
    { ZeroOptionMarketDepthMessage }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader17 }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.optionSymbol = one] : one \in CheckedOptionSymbol4 }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.marketDepthLevel = one] : one \in SampleLists(OneMarketDepthLevel) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader18 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader18(message) ==
    message.messageTimestamp

DecodeLongMessageHeader18(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader18 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader18 ==
    { ZeroLongMessageHeader18 }
        \cup { [ZeroLongMessageHeader18 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Option Symbol: 20 bytes                                          *)
(***************************************************************************)

FutureOptionSymbol5 ==
    [ rootSymbol              : Sample(6),
      symbolMonth             : Sample(1),
      symbolYear              : Sample(2),
      expiryDay               : Sample(2),
      callPutCode             : Sample(1),
      strikePriceFractionPair : Sample(8) ]

EncodeFutureOptionSymbol5(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceFractionPair

DecodeFutureOptionSymbol5(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         symbolMonth             |-> symbolMonth.value,
         symbolYear              |-> symbolYear.value,
         expiryDay               |-> expiryDay.value,
         callPutCode             |-> callPutCode.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value ], strikePriceFractionPair.rest)

ZeroFutureOptionSymbol5 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      symbolMonth             |-> [i \in 1 .. 1 |-> 0],
      symbolYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0],
      callPutCode             |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Future Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionSymbol5 ==
    { ZeroFutureOptionSymbol5 }
        \cup { [ZeroFutureOptionSymbol5 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionSymbol5 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol5 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol5 EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol5 EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol5 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Market Depth Level: 31 bytes                                            *)
(***************************************************************************)

MarketDepthLevel2 ==
    [ levelOfMarketDepth : Sample(1),
      bidPriceQuote      : Sample(8),
      bidSize            : Sample(5),
      numberOfBidOrders  : Sample(2),
      askPriceQuote      : Sample(8),
      askSize            : Sample(5),
      numberOfAskOrders  : Sample(2) ]

EncodeMarketDepthLevel2(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceQuote
        \o message.askSize
        \o message.numberOfAskOrders

DecodeMarketDepthLevel2(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(levelOfMarketDepth.rest, 8) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(numberOfBidOrders.rest, 8) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth |-> levelOfMarketDepth.value,
         bidPriceQuote      |-> bidPriceQuote.value,
         bidSize            |-> bidSize.value,
         numberOfBidOrders  |-> numberOfBidOrders.value,
         askPriceQuote      |-> askPriceQuote.value,
         askSize            |-> askSize.value,
         numberOfAskOrders  |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroMarketDepthLevel2 ==
    [ levelOfMarketDepth |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote      |-> [i \in 1 .. 8 |-> 0],
      bidSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders  |-> [i \in 1 .. 2 |-> 0],
      askPriceQuote      |-> [i \in 1 .. 8 |-> 0],
      askSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders  |-> [i \in 1 .. 2 |-> 0] ]

(* Market Depth Level at zero, then each field in turn at the values it is checked at *)
CheckedMarketDepthLevel2 ==
    { ZeroMarketDepthLevel2 }
        \cup { [ZeroMarketDepthLevel2 EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroMarketDepthLevel2 EXCEPT !.bidPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroMarketDepthLevel2 EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroMarketDepthLevel2 EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroMarketDepthLevel2 EXCEPT !.askPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroMarketDepthLevel2 EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroMarketDepthLevel2 EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Market Depth Level, written one after another *)
RECURSIVE EncodeMarketDepthLevel2List(_)
EncodeMarketDepthLevel2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeMarketDepthLevel2(Head(messages)) \o EncodeMarketDepthLevel2List(Tail(messages))

(* As many Market Depth Level as the field that counts them says *)
RECURSIVE ReadMarketDepthLevel2List(_, _)
ReadMarketDepthLevel2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeMarketDepthLevel2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadMarketDepthLevel2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Market Depth Level of each kind, for the lists that carry them *)
OneMarketDepthLevel2 == { ZeroMarketDepthLevel2 }

(***************************************************************************)
(* Future Options Market Depth Message                                     *)
(***************************************************************************)

FutureOptionsMarketDepthMessage ==
    [ longMessageHeader      : LongMessageHeader18,
      exchangeId             : Sample(1),
      futureOptionSymbol     : FutureOptionSymbol5,
      instrumentStatusMarker : Sample(1),
      marketDepthLevel       : SampleLists(OneMarketDepthLevel2) ]

EncodeFutureOptionsMarketDepthMessage(message) ==
    EncodeLongMessageHeader18(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureOptionSymbol5(message.futureOptionSymbol)
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.marketDepthLevel), 1)
        \o EncodeMarketDepthLevel2List(message.marketDepthLevel)

DecodeFutureOptionsMarketDepthMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader18(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureOptionSymbol == DecodeFutureOptionSymbol5(exchangeId.rest) IN IF ~futureOptionSymbol.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(futureOptionSymbol.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET marketDepthLevel == ReadMarketDepthLevel2List(numberOfLevel.rest, numberOfLevel.value) IN IF ~marketDepthLevel.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         futureOptionSymbol     |-> futureOptionSymbol.value,
         instrumentStatusMarker |-> instrumentStatusMarker.value,
         marketDepthLevel       |-> marketDepthLevel.value ], marketDepthLevel.rest)

ZeroFutureOptionsMarketDepthMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader18,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      futureOptionSymbol     |-> ZeroFutureOptionSymbol5,
      instrumentStatusMarker |-> [i \in 1 .. 1 |-> 0],
      marketDepthLevel       |-> << >> ]

(* Future Options Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsMarketDepthMessage ==
    { ZeroFutureOptionsMarketDepthMessage }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader18 }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.futureOptionSymbol = one] : one \in CheckedFutureOptionSymbol5 }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.marketDepthLevel = one] : one \in SampleLists(OneMarketDepthLevel2) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader19 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader19(message) ==
    message.messageTimestamp

DecodeLongMessageHeader19(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader19 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader19 ==
    { ZeroLongMessageHeader19 }
        \cup { [ZeroLongMessageHeader19 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct5 ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct5(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct5(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct5 ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct5 ==
    { ZeroFutureProduct5 }
        \cup { [ZeroFutureProduct5 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct5 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct5 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct5 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Futures Market Depth Level: 31 bytes                                    *)
(***************************************************************************)

FuturesMarketDepthLevel ==
    [ levelOfMarketDepth                     : Sample(1),
      bidPriceQuote                          : Sample(8),
      bidSize                                : Sample(5),
      numberOfBidOrders                      : Sample(2),
      askPriceFuturesDepthMarketDepthLevelHf : Sample(8),
      askSize                                : Sample(5),
      numberOfAskOrders                      : Sample(2) ]

EncodeFuturesMarketDepthLevel(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceFuturesDepthMarketDepthLevelHf
        \o message.askSize
        \o message.numberOfAskOrders

DecodeFuturesMarketDepthLevel(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(levelOfMarketDepth.rest, 8) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceFuturesDepthMarketDepthLevelHf == ReadBytes(numberOfBidOrders.rest, 8) IN IF ~askPriceFuturesDepthMarketDepthLevelHf.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceFuturesDepthMarketDepthLevelHf.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth                     |-> levelOfMarketDepth.value,
         bidPriceQuote                          |-> bidPriceQuote.value,
         bidSize                                |-> bidSize.value,
         numberOfBidOrders                      |-> numberOfBidOrders.value,
         askPriceFuturesDepthMarketDepthLevelHf |-> askPriceFuturesDepthMarketDepthLevelHf.value,
         askSize                                |-> askSize.value,
         numberOfAskOrders                      |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroFuturesMarketDepthLevel ==
    [ levelOfMarketDepth                     |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote                          |-> [i \in 1 .. 8 |-> 0],
      bidSize                                |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders                      |-> [i \in 1 .. 2 |-> 0],
      askPriceFuturesDepthMarketDepthLevelHf |-> [i \in 1 .. 8 |-> 0],
      askSize                                |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders                      |-> [i \in 1 .. 2 |-> 0] ]

(* Futures Market Depth Level at zero, then each field in turn at the values it is checked at *)
CheckedFuturesMarketDepthLevel ==
    { ZeroFuturesMarketDepthLevel }
        \cup { [ZeroFuturesMarketDepthLevel EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesMarketDepthLevel EXCEPT !.bidPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroFuturesMarketDepthLevel EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesMarketDepthLevel EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroFuturesMarketDepthLevel EXCEPT !.askPriceFuturesDepthMarketDepthLevelHf = one] : one \in Sample(8) }
        \cup { [ZeroFuturesMarketDepthLevel EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesMarketDepthLevel EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Futures Market Depth Level, written one after another *)
RECURSIVE EncodeFuturesMarketDepthLevelList(_)
EncodeFuturesMarketDepthLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFuturesMarketDepthLevel(Head(messages)) \o EncodeFuturesMarketDepthLevelList(Tail(messages))

(* As many Futures Market Depth Level as the field that counts them says *)
RECURSIVE ReadFuturesMarketDepthLevelList(_, _)
ReadFuturesMarketDepthLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFuturesMarketDepthLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFuturesMarketDepthLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Futures Market Depth Level of each kind, for the lists that carry them *)
OneFuturesMarketDepthLevel == { ZeroFuturesMarketDepthLevel }

(***************************************************************************)
(* Futures Market Depth Message                                            *)
(***************************************************************************)

FuturesMarketDepthMessage ==
    [ longMessageHeader       : LongMessageHeader19,
      exchangeId              : Sample(1),
      futureProduct           : FutureProduct5,
      instrumentStatusMarker  : Sample(1),
      futuresMarketDepthLevel : SampleLists(OneFuturesMarketDepthLevel) ]

EncodeFuturesMarketDepthMessage(message) ==
    EncodeLongMessageHeader19(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct5(message.futureProduct)
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.futuresMarketDepthLevel), 1)
        \o EncodeFuturesMarketDepthLevelList(message.futuresMarketDepthLevel)

DecodeFuturesMarketDepthMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader19(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct5(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(futureProduct.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET futuresMarketDepthLevel == ReadFuturesMarketDepthLevelList(numberOfLevel.rest, numberOfLevel.value) IN IF ~futuresMarketDepthLevel.ok THEN Fail ELSE
    Ok([ longMessageHeader       |-> longMessageHeader.value,
         exchangeId              |-> exchangeId.value,
         futureProduct           |-> futureProduct.value,
         instrumentStatusMarker  |-> instrumentStatusMarker.value,
         futuresMarketDepthLevel |-> futuresMarketDepthLevel.value ], futuresMarketDepthLevel.rest)

ZeroFuturesMarketDepthMessage ==
    [ longMessageHeader       |-> ZeroLongMessageHeader19,
      exchangeId              |-> [i \in 1 .. 1 |-> 0],
      futureProduct           |-> ZeroFutureProduct5,
      instrumentStatusMarker  |-> [i \in 1 .. 1 |-> 0],
      futuresMarketDepthLevel |-> << >> ]

(* Futures Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesMarketDepthMessage ==
    { ZeroFuturesMarketDepthMessage }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader19 }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct5 }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.futuresMarketDepthLevel = one] : one \in SampleLists(OneFuturesMarketDepthLevel) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader20 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader20(message) ==
    message.messageTimestamp

DecodeLongMessageHeader20(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader20 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader20 ==
    { ZeroLongMessageHeader20 }
        \cup { [ZeroLongMessageHeader20 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Strategy Market Depth Level: 33 bytes                                   *)
(***************************************************************************)

StrategyMarketDepthLevel ==
    [ levelOfMarketDepth : Sample(1),
      bidPriceSign       : Sample(1),
      bidPriceQuote      : Sample(8),
      bidSize            : Sample(5),
      numberOfBidOrders  : Sample(2),
      askPriceSign       : Sample(1),
      askPriceQuote      : Sample(8),
      askSize            : Sample(5),
      numberOfAskOrders  : Sample(2) ]

EncodeStrategyMarketDepthLevel(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceSign
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceSign
        \o message.askPriceQuote
        \o message.askSize
        \o message.numberOfAskOrders

DecodeStrategyMarketDepthLevel(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(levelOfMarketDepth.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(bidPriceSign.rest, 8) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(numberOfBidOrders.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(askPriceSign.rest, 8) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth |-> levelOfMarketDepth.value,
         bidPriceSign       |-> bidPriceSign.value,
         bidPriceQuote      |-> bidPriceQuote.value,
         bidSize            |-> bidSize.value,
         numberOfBidOrders  |-> numberOfBidOrders.value,
         askPriceSign       |-> askPriceSign.value,
         askPriceQuote      |-> askPriceQuote.value,
         askSize            |-> askSize.value,
         numberOfAskOrders  |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroStrategyMarketDepthLevel ==
    [ levelOfMarketDepth |-> [i \in 1 .. 1 |-> 0],
      bidPriceSign       |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote      |-> [i \in 1 .. 8 |-> 0],
      bidSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders  |-> [i \in 1 .. 2 |-> 0],
      askPriceSign       |-> [i \in 1 .. 1 |-> 0],
      askPriceQuote      |-> [i \in 1 .. 8 |-> 0],
      askSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders  |-> [i \in 1 .. 2 |-> 0] ]

(* Strategy Market Depth Level at zero, then each field in turn at the values it is checked at *)
CheckedStrategyMarketDepthLevel ==
    { ZeroStrategyMarketDepthLevel }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.bidPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.askPriceQuote = one] : one \in Sample(8) }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategyMarketDepthLevel EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Strategy Market Depth Level, written one after another *)
RECURSIVE EncodeStrategyMarketDepthLevelList(_)
EncodeStrategyMarketDepthLevelList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStrategyMarketDepthLevel(Head(messages)) \o EncodeStrategyMarketDepthLevelList(Tail(messages))

(* As many Strategy Market Depth Level as the field that counts them says *)
RECURSIVE ReadStrategyMarketDepthLevelList(_, _)
ReadStrategyMarketDepthLevelList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStrategyMarketDepthLevel(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStrategyMarketDepthLevelList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Strategy Market Depth Level of each kind, for the lists that carry them *)
OneStrategyMarketDepthLevel == { ZeroStrategyMarketDepthLevel }

(***************************************************************************)
(* Strategy Market Depth Message                                           *)
(***************************************************************************)

StrategyMarketDepthMessage ==
    [ longMessageHeader        : LongMessageHeader20,
      exchangeId               : Sample(1),
      symbol                   : Sample(30),
      instrumentStatusMarker   : Sample(1),
      strategyMarketDepthLevel : SampleLists(OneStrategyMarketDepthLevel) ]

EncodeStrategyMarketDepthMessage(message) ==
    EncodeLongMessageHeader20(message.longMessageHeader)
        \o message.exchangeId
        \o message.symbol
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.strategyMarketDepthLevel), 1)
        \o EncodeStrategyMarketDepthLevelList(message.strategyMarketDepthLevel)

DecodeStrategyMarketDepthMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader20(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(symbol.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET strategyMarketDepthLevel == ReadStrategyMarketDepthLevelList(numberOfLevel.rest, numberOfLevel.value) IN IF ~strategyMarketDepthLevel.ok THEN Fail ELSE
    Ok([ longMessageHeader        |-> longMessageHeader.value,
         exchangeId               |-> exchangeId.value,
         symbol                   |-> symbol.value,
         instrumentStatusMarker   |-> instrumentStatusMarker.value,
         strategyMarketDepthLevel |-> strategyMarketDepthLevel.value ], strategyMarketDepthLevel.rest)

ZeroStrategyMarketDepthMessage ==
    [ longMessageHeader        |-> ZeroLongMessageHeader20,
      exchangeId               |-> [i \in 1 .. 1 |-> 0],
      symbol                   |-> [i \in 1 .. 30 |-> 0],
      instrumentStatusMarker   |-> [i \in 1 .. 1 |-> 0],
      strategyMarketDepthLevel |-> << >> ]

(* Strategy Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyMarketDepthMessage ==
    { ZeroStrategyMarketDepthMessage }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader20 }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.strategyMarketDepthLevel = one] : one \in SampleLists(OneStrategyMarketDepthLevel) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader21 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader21(message) ==
    message.messageTimestamp

DecodeLongMessageHeader21(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader21 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader21 ==
    { ZeroLongMessageHeader21 }
        \cup { [ZeroLongMessageHeader21 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Symbol: 20 bytes                                                 *)
(***************************************************************************)

OptionSymbol5 ==
    [ rootSymbol              : Sample(6),
      expiryMonth             : Sample(1),
      filler1                 : Sample(1),
      strikePriceFractionPair : Sample(8),
      expiryYear              : Sample(2),
      expiryDay               : Sample(2) ]

EncodeOptionSymbol5(message) ==
    message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceFractionPair
        \o message.expiryYear
        \o message.expiryDay

DecodeOptionSymbol5(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         expiryMonth             |-> expiryMonth.value,
         filler1                 |-> filler1.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value,
         expiryYear              |-> expiryYear.value,
         expiryDay               |-> expiryDay.value ], expiryDay.rest)

ZeroOptionSymbol5 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      expiryMonth             |-> [i \in 1 .. 1 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0] ]

(* Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedOptionSymbol5 ==
    { ZeroOptionSymbol5 }
        \cup { [ZeroOptionSymbol5 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSymbol5 EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol5 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol5 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSymbol5 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSymbol5 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Trade Cancellation Message: 74 bytes                             *)
(***************************************************************************)

OptionTradeCancellationMessage ==
    [ longMessageHeader      : LongMessageHeader21,
      exchangeId             : Sample(1),
      optionSymbol           : OptionSymbol5,
      volume                 : Sample(8),
      tradePriceFractionPair : Sample(8),
      filler6                : Sample(6),
      tradeTimestamp         : Sample(9),
      filler1                : Sample(1),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeOptionTradeCancellationMessage(message) ==
    EncodeLongMessageHeader21(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeOptionSymbol5(message.optionSymbol)
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.filler6
        \o message.tradeTimestamp
        \o message.filler1
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeOptionTradeCancellationMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader21(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET optionSymbol == DecodeOptionSymbol5(exchangeId.rest) IN IF ~optionSymbol.ok THEN Fail ELSE
    LET volume == ReadBytes(optionSymbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 8) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradePriceFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET filler1 == ReadBytes(tradeTimestamp.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(filler1.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         optionSymbol           |-> optionSymbol.value,
         volume                 |-> volume.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         filler6                |-> filler6.value,
         tradeTimestamp         |-> tradeTimestamp.value,
         filler1                |-> filler1.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroOptionTradeCancellationMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader21,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      optionSymbol           |-> ZeroOptionSymbol5,
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp         |-> [i \in 1 .. 9 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Option Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeCancellationMessage ==
    { ZeroOptionTradeCancellationMessage }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader21 }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.optionSymbol = one] : one \in CheckedOptionSymbol5 }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader22 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader22(message) ==
    message.messageTimestamp

DecodeLongMessageHeader22(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader22 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader22 ==
    { ZeroLongMessageHeader22 }
        \cup { [ZeroLongMessageHeader22 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Option Symbol: 20 bytes                                          *)
(***************************************************************************)

FutureOptionSymbol6 ==
    [ rootSymbol              : Sample(6),
      symbolMonth             : Sample(1),
      symbolYear              : Sample(2),
      expiryDay               : Sample(2),
      callPutCode             : Sample(1),
      strikePriceFractionPair : Sample(8) ]

EncodeFutureOptionSymbol6(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceFractionPair

DecodeFutureOptionSymbol6(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         symbolMonth             |-> symbolMonth.value,
         symbolYear              |-> symbolYear.value,
         expiryDay               |-> expiryDay.value,
         callPutCode             |-> callPutCode.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value ], strikePriceFractionPair.rest)

ZeroFutureOptionSymbol6 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      symbolMonth             |-> [i \in 1 .. 1 |-> 0],
      symbolYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0],
      callPutCode             |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Future Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionSymbol6 ==
    { ZeroFutureOptionSymbol6 }
        \cup { [ZeroFutureOptionSymbol6 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionSymbol6 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol6 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol6 EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol6 EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol6 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Trade Cancellation Message: 75 bytes                     *)
(***************************************************************************)

FutureOptionsTradeCancellationMessage ==
    [ longMessageHeader    : LongMessageHeader22,
      exchangeId           : Sample(1),
      futureOptionSymbol   : FutureOptionSymbol6,
      volume               : Sample(8),
      priceFractionPair    : Sample(8),
      priceIndicatorMarker : Sample(1),
      filler6              : Sample(6),
      tradeTimestamp       : Sample(9),
      filler2              : Sample(2),
      tradeNumber          : Sample(8) ]

EncodeFutureOptionsTradeCancellationMessage(message) ==
    EncodeLongMessageHeader22(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureOptionSymbol6(message.futureOptionSymbol)
        \o message.volume
        \o message.priceFractionPair
        \o message.priceIndicatorMarker
        \o message.filler6
        \o message.tradeTimestamp
        \o message.filler2
        \o message.tradeNumber

DecodeFutureOptionsTradeCancellationMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader22(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureOptionSymbol == DecodeFutureOptionSymbol6(exchangeId.rest) IN IF ~futureOptionSymbol.ok THEN Fail ELSE
    LET volume == ReadBytes(futureOptionSymbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET priceFractionPair == ReadBytes(volume.rest, 8) IN IF ~priceFractionPair.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(priceFractionPair.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET filler6 == ReadBytes(priceIndicatorMarker.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET filler2 == ReadBytes(tradeTimestamp.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler2.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader    |-> longMessageHeader.value,
         exchangeId           |-> exchangeId.value,
         futureOptionSymbol   |-> futureOptionSymbol.value,
         volume               |-> volume.value,
         priceFractionPair    |-> priceFractionPair.value,
         priceIndicatorMarker |-> priceIndicatorMarker.value,
         filler6              |-> filler6.value,
         tradeTimestamp       |-> tradeTimestamp.value,
         filler2              |-> filler2.value,
         tradeNumber          |-> tradeNumber.value ], tradeNumber.rest)

ZeroFutureOptionsTradeCancellationMessage ==
    [ longMessageHeader    |-> ZeroLongMessageHeader22,
      exchangeId           |-> [i \in 1 .. 1 |-> 0],
      futureOptionSymbol   |-> ZeroFutureOptionSymbol6,
      volume               |-> [i \in 1 .. 8 |-> 0],
      priceFractionPair    |-> [i \in 1 .. 8 |-> 0],
      priceIndicatorMarker |-> [i \in 1 .. 1 |-> 0],
      filler6              |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp       |-> [i \in 1 .. 9 |-> 0],
      filler2              |-> [i \in 1 .. 2 |-> 0],
      tradeNumber          |-> [i \in 1 .. 8 |-> 0] ]

(* Future Options Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsTradeCancellationMessage ==
    { ZeroFutureOptionsTradeCancellationMessage }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader22 }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.futureOptionSymbol = one] : one \in CheckedFutureOptionSymbol6 }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.priceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader23 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader23(message) ==
    message.messageTimestamp

DecodeLongMessageHeader23(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader23 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader23 ==
    { ZeroLongMessageHeader23 }
        \cup { [ZeroLongMessageHeader23 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct6 ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct6(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct6(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct6 ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct6 ==
    { ZeroFutureProduct6 }
        \cup { [ZeroFutureProduct6 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct6 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct6 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct6 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Futures Trade Cancellation Message: 64 bytes                            *)
(***************************************************************************)

FuturesTradeCancellationMessage ==
    [ longMessageHeader      : LongMessageHeader23,
      exchangeId             : Sample(1),
      futureProduct          : FutureProduct6,
      volume                 : Sample(8),
      tradePriceFractionPair : Sample(8),
      filler6                : Sample(6),
      tradeTimestamp         : Sample(9),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeFuturesTradeCancellationMessage(message) ==
    EncodeLongMessageHeader23(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct6(message.futureProduct)
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.filler6
        \o message.tradeTimestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeFuturesTradeCancellationMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader23(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct6(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET volume == ReadBytes(futureProduct.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 8) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradePriceFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(tradeTimestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         futureProduct          |-> futureProduct.value,
         volume                 |-> volume.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         filler6                |-> filler6.value,
         tradeTimestamp         |-> tradeTimestamp.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroFuturesTradeCancellationMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader23,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      futureProduct          |-> ZeroFutureProduct6,
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp         |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Futures Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesTradeCancellationMessage ==
    { ZeroFuturesTradeCancellationMessage }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader23 }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct6 }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader24 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader24(message) ==
    message.messageTimestamp

DecodeLongMessageHeader24(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader24 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader24 ==
    { ZeroLongMessageHeader24 }
        \cup { [ZeroLongMessageHeader24 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Strategy Trade Cancellation Message: 84 bytes                           *)
(***************************************************************************)

StrategyTradeCancellationMessage ==
    [ longMessageHeader      : LongMessageHeader24,
      exchangeId             : Sample(1),
      symbol                 : Sample(30),
      volume                 : Sample(8),
      tradePriceSign         : Sample(1),
      tradePriceFractionPair : Sample(8),
      filler6                : Sample(6),
      tradeTimestamp         : Sample(9),
      filler1                : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeStrategyTradeCancellationMessage(message) ==
    EncodeLongMessageHeader24(message.longMessageHeader)
        \o message.exchangeId
        \o message.symbol
        \o message.volume
        \o message.tradePriceSign
        \o message.tradePriceFractionPair
        \o message.filler6
        \o message.tradeTimestamp
        \o message.filler1
        \o message.tradeNumber

DecodeStrategyTradeCancellationMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader24(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET volume == ReadBytes(symbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceSign == ReadBytes(volume.rest, 1) IN IF ~tradePriceSign.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(tradePriceSign.rest, 8) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradePriceFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET filler1 == ReadBytes(tradeTimestamp.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler1.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         symbol                 |-> symbol.value,
         volume                 |-> volume.value,
         tradePriceSign         |-> tradePriceSign.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         filler6                |-> filler6.value,
         tradeTimestamp         |-> tradeTimestamp.value,
         filler1                |-> filler1.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroStrategyTradeCancellationMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader24,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      symbol                 |-> [i \in 1 .. 30 |-> 0],
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceSign         |-> [i \in 1 .. 1 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp         |-> [i \in 1 .. 9 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Strategy Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyTradeCancellationMessage ==
    { ZeroStrategyTradeCancellationMessage }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader24 }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.tradePriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader25 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader25(message) ==
    message.messageTimestamp

DecodeLongMessageHeader25(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader25 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader25 ==
    { ZeroLongMessageHeader25 }
        \cup { [ZeroLongMessageHeader25 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Symbol: 20 bytes                                                 *)
(***************************************************************************)

OptionSymbol6 ==
    [ rootSymbol              : Sample(6),
      expiryMonth             : Sample(1),
      filler1                 : Sample(1),
      strikePriceFractionPair : Sample(8),
      expiryYear              : Sample(2),
      expiryDay               : Sample(2) ]

EncodeOptionSymbol6(message) ==
    message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceFractionPair
        \o message.expiryYear
        \o message.expiryDay

DecodeOptionSymbol6(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         expiryMonth             |-> expiryMonth.value,
         filler1                 |-> filler1.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value,
         expiryYear              |-> expiryYear.value,
         expiryDay               |-> expiryDay.value ], expiryDay.rest)

ZeroOptionSymbol6 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      expiryMonth             |-> [i \in 1 .. 1 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0] ]

(* Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedOptionSymbol6 ==
    { ZeroOptionSymbol6 }
        \cup { [ZeroOptionSymbol6 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSymbol6 EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol6 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol6 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSymbol6 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSymbol6 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Instrument Keys Message: 145 bytes                               *)
(***************************************************************************)

OptionInstrumentKeysMessage ==
    [ longMessageHeader                 : LongMessageHeader25,
      exchangeId                        : Sample(1),
      optionSymbol                      : OptionSymbol6,
      strikePriceCurrency               : Sample(3),
      maximumNumberOfContractsPerOrder  : Sample(6),
      minimumNumberOfContractsPerOrder  : Sample(6),
      maximumThresholdPriceFractionPair : Sample(8),
      minimumThresholdPriceFractionPair : Sample(8),
      tickIncrement                     : Sample(8),
      optionType                        : Sample(1),
      marketFlowIndicator               : Sample(2),
      groupInstrument                   : Sample(2),
      instrument                        : Sample(4),
      instrumentExternalCode            : Sample(30),
      optionMarker                      : Sample(2),
      underlyingSymbolRoot              : Sample(12),
      contractSize                      : Sample(8),
      tickValueFractionPair             : Sample(8),
      currency                          : Sample(3),
      deliveryType                      : Sample(1) ]

EncodeOptionInstrumentKeysMessage(message) ==
    EncodeLongMessageHeader25(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeOptionSymbol6(message.optionSymbol)
        \o message.strikePriceCurrency
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPriceFractionPair
        \o message.minimumThresholdPriceFractionPair
        \o message.tickIncrement
        \o message.optionType
        \o message.marketFlowIndicator
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode
        \o message.optionMarker
        \o message.underlyingSymbolRoot
        \o message.contractSize
        \o message.tickValueFractionPair
        \o message.currency
        \o message.deliveryType

DecodeOptionInstrumentKeysMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader25(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET optionSymbol == DecodeOptionSymbol6(exchangeId.rest) IN IF ~optionSymbol.ok THEN Fail ELSE
    LET strikePriceCurrency == ReadBytes(optionSymbol.rest, 3) IN IF ~strikePriceCurrency.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(strikePriceCurrency.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 8) IN IF ~maximumThresholdPriceFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceFractionPair == ReadBytes(maximumThresholdPriceFractionPair.rest, 8) IN IF ~minimumThresholdPriceFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceFractionPair.rest, 8) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET optionType == ReadBytes(tickIncrement.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET marketFlowIndicator == ReadBytes(optionType.rest, 2) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET optionMarker == ReadBytes(instrumentExternalCode.rest, 2) IN IF ~optionMarker.ok THEN Fail ELSE
    LET underlyingSymbolRoot == ReadBytes(optionMarker.rest, 12) IN IF ~underlyingSymbolRoot.ok THEN Fail ELSE
    LET contractSize == ReadBytes(underlyingSymbolRoot.rest, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET tickValueFractionPair == ReadBytes(contractSize.rest, 8) IN IF ~tickValueFractionPair.ok THEN Fail ELSE
    LET currency == ReadBytes(tickValueFractionPair.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET deliveryType == ReadBytes(currency.rest, 1) IN IF ~deliveryType.ok THEN Fail ELSE
    Ok([ longMessageHeader                 |-> longMessageHeader.value,
         exchangeId                        |-> exchangeId.value,
         optionSymbol                      |-> optionSymbol.value,
         strikePriceCurrency               |-> strikePriceCurrency.value,
         maximumNumberOfContractsPerOrder  |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder  |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPriceFractionPair |-> maximumThresholdPriceFractionPair.value,
         minimumThresholdPriceFractionPair |-> minimumThresholdPriceFractionPair.value,
         tickIncrement                     |-> tickIncrement.value,
         optionType                        |-> optionType.value,
         marketFlowIndicator               |-> marketFlowIndicator.value,
         groupInstrument                   |-> groupInstrument.value,
         instrument                        |-> instrument.value,
         instrumentExternalCode            |-> instrumentExternalCode.value,
         optionMarker                      |-> optionMarker.value,
         underlyingSymbolRoot              |-> underlyingSymbolRoot.value,
         contractSize                      |-> contractSize.value,
         tickValueFractionPair             |-> tickValueFractionPair.value,
         currency                          |-> currency.value,
         deliveryType                      |-> deliveryType.value ], deliveryType.rest)

ZeroOptionInstrumentKeysMessage ==
    [ longMessageHeader                 |-> ZeroLongMessageHeader25,
      exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      optionSymbol                      |-> ZeroOptionSymbol6,
      strikePriceCurrency               |-> [i \in 1 .. 3 |-> 0],
      maximumNumberOfContractsPerOrder  |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder  |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      minimumThresholdPriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      tickIncrement                     |-> [i \in 1 .. 8 |-> 0],
      optionType                        |-> [i \in 1 .. 1 |-> 0],
      marketFlowIndicator               |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                   |-> [i \in 1 .. 2 |-> 0],
      instrument                        |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode            |-> [i \in 1 .. 30 |-> 0],
      optionMarker                      |-> [i \in 1 .. 2 |-> 0],
      underlyingSymbolRoot              |-> [i \in 1 .. 12 |-> 0],
      contractSize                      |-> [i \in 1 .. 8 |-> 0],
      tickValueFractionPair             |-> [i \in 1 .. 8 |-> 0],
      currency                          |-> [i \in 1 .. 3 |-> 0],
      deliveryType                      |-> [i \in 1 .. 1 |-> 0] ]

(* Option Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionInstrumentKeysMessage ==
    { ZeroOptionInstrumentKeysMessage }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader25 }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.optionSymbol = one] : one \in CheckedOptionSymbol6 }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.strikePriceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.maximumThresholdPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.minimumThresholdPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(8) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.optionMarker = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.underlyingSymbolRoot = one] : one \in Sample(12) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.tickValueFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.deliveryType = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader26 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader26(message) ==
    message.messageTimestamp

DecodeLongMessageHeader26(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader26 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader26 ==
    { ZeroLongMessageHeader26 }
        \cup { [ZeroLongMessageHeader26 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Option Symbol: 20 bytes                                          *)
(***************************************************************************)

FutureOptionSymbol7 ==
    [ rootSymbol              : Sample(6),
      symbolMonth             : Sample(1),
      symbolYear              : Sample(2),
      expiryDay               : Sample(2),
      callPutCode             : Sample(1),
      strikePriceFractionPair : Sample(8) ]

EncodeFutureOptionSymbol7(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceFractionPair

DecodeFutureOptionSymbol7(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         symbolMonth             |-> symbolMonth.value,
         symbolYear              |-> symbolYear.value,
         expiryDay               |-> expiryDay.value,
         callPutCode             |-> callPutCode.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value ], strikePriceFractionPair.rest)

ZeroFutureOptionSymbol7 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      symbolMonth             |-> [i \in 1 .. 1 |-> 0],
      symbolYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0],
      callPutCode             |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Future Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionSymbol7 ==
    { ZeroFutureOptionSymbol7 }
        \cup { [ZeroFutureOptionSymbol7 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionSymbol7 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol7 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol7 EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol7 EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol7 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Instrument Keys Message: 145 bytes                       *)
(***************************************************************************)

FutureOptionsInstrumentKeysMessage ==
    [ longMessageHeader                 : LongMessageHeader26,
      exchangeId                        : Sample(1),
      futureOptionSymbol                : FutureOptionSymbol7,
      expiryDate                        : Sample(6),
      strikePriceCurrency               : Sample(3),
      maximumNumberOfContractsPerOrder  : Sample(6),
      minimumNumberOfContractsPerOrder  : Sample(6),
      maximumThresholdPriceFractionPair : Sample(8),
      minimumThresholdPriceFractionPair : Sample(8),
      tickIncrement                     : Sample(8),
      marketFlowIndicator               : Sample(2),
      groupInstrument                   : Sample(2),
      instrument                        : Sample(4),
      instrumentExternalCode            : Sample(30),
      contractSize                      : Sample(8),
      tickValueFractionPair             : Sample(8),
      currency                          : Sample(3),
      deliveryType                      : Sample(1),
      underlyingRootSymbol              : Sample(6),
      underlyingSymbolMonth             : Sample(1),
      underlyingSymbolYear              : Sample(2) ]

EncodeFutureOptionsInstrumentKeysMessage(message) ==
    EncodeLongMessageHeader26(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureOptionSymbol7(message.futureOptionSymbol)
        \o message.expiryDate
        \o message.strikePriceCurrency
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPriceFractionPair
        \o message.minimumThresholdPriceFractionPair
        \o message.tickIncrement
        \o message.marketFlowIndicator
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode
        \o message.contractSize
        \o message.tickValueFractionPair
        \o message.currency
        \o message.deliveryType
        \o message.underlyingRootSymbol
        \o message.underlyingSymbolMonth
        \o message.underlyingSymbolYear

DecodeFutureOptionsInstrumentKeysMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader26(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureOptionSymbol == DecodeFutureOptionSymbol7(exchangeId.rest) IN IF ~futureOptionSymbol.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(futureOptionSymbol.rest, 6) IN IF ~expiryDate.ok THEN Fail ELSE
    LET strikePriceCurrency == ReadBytes(expiryDate.rest, 3) IN IF ~strikePriceCurrency.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(strikePriceCurrency.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 8) IN IF ~maximumThresholdPriceFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceFractionPair == ReadBytes(maximumThresholdPriceFractionPair.rest, 8) IN IF ~minimumThresholdPriceFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceFractionPair.rest, 8) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET marketFlowIndicator == ReadBytes(tickIncrement.rest, 2) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET contractSize == ReadBytes(instrumentExternalCode.rest, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET tickValueFractionPair == ReadBytes(contractSize.rest, 8) IN IF ~tickValueFractionPair.ok THEN Fail ELSE
    LET currency == ReadBytes(tickValueFractionPair.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET deliveryType == ReadBytes(currency.rest, 1) IN IF ~deliveryType.ok THEN Fail ELSE
    LET underlyingRootSymbol == ReadBytes(deliveryType.rest, 6) IN IF ~underlyingRootSymbol.ok THEN Fail ELSE
    LET underlyingSymbolMonth == ReadBytes(underlyingRootSymbol.rest, 1) IN IF ~underlyingSymbolMonth.ok THEN Fail ELSE
    LET underlyingSymbolYear == ReadBytes(underlyingSymbolMonth.rest, 2) IN IF ~underlyingSymbolYear.ok THEN Fail ELSE
    Ok([ longMessageHeader                 |-> longMessageHeader.value,
         exchangeId                        |-> exchangeId.value,
         futureOptionSymbol                |-> futureOptionSymbol.value,
         expiryDate                        |-> expiryDate.value,
         strikePriceCurrency               |-> strikePriceCurrency.value,
         maximumNumberOfContractsPerOrder  |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder  |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPriceFractionPair |-> maximumThresholdPriceFractionPair.value,
         minimumThresholdPriceFractionPair |-> minimumThresholdPriceFractionPair.value,
         tickIncrement                     |-> tickIncrement.value,
         marketFlowIndicator               |-> marketFlowIndicator.value,
         groupInstrument                   |-> groupInstrument.value,
         instrument                        |-> instrument.value,
         instrumentExternalCode            |-> instrumentExternalCode.value,
         contractSize                      |-> contractSize.value,
         tickValueFractionPair             |-> tickValueFractionPair.value,
         currency                          |-> currency.value,
         deliveryType                      |-> deliveryType.value,
         underlyingRootSymbol              |-> underlyingRootSymbol.value,
         underlyingSymbolMonth             |-> underlyingSymbolMonth.value,
         underlyingSymbolYear              |-> underlyingSymbolYear.value ], underlyingSymbolYear.rest)

ZeroFutureOptionsInstrumentKeysMessage ==
    [ longMessageHeader                 |-> ZeroLongMessageHeader26,
      exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      futureOptionSymbol                |-> ZeroFutureOptionSymbol7,
      expiryDate                        |-> [i \in 1 .. 6 |-> 0],
      strikePriceCurrency               |-> [i \in 1 .. 3 |-> 0],
      maximumNumberOfContractsPerOrder  |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder  |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      minimumThresholdPriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      tickIncrement                     |-> [i \in 1 .. 8 |-> 0],
      marketFlowIndicator               |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                   |-> [i \in 1 .. 2 |-> 0],
      instrument                        |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode            |-> [i \in 1 .. 30 |-> 0],
      contractSize                      |-> [i \in 1 .. 8 |-> 0],
      tickValueFractionPair             |-> [i \in 1 .. 8 |-> 0],
      currency                          |-> [i \in 1 .. 3 |-> 0],
      deliveryType                      |-> [i \in 1 .. 1 |-> 0],
      underlyingRootSymbol              |-> [i \in 1 .. 6 |-> 0],
      underlyingSymbolMonth             |-> [i \in 1 .. 1 |-> 0],
      underlyingSymbolYear              |-> [i \in 1 .. 2 |-> 0] ]

(* Future Options Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsInstrumentKeysMessage ==
    { ZeroFutureOptionsInstrumentKeysMessage }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader26 }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.futureOptionSymbol = one] : one \in CheckedFutureOptionSymbol7 }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.expiryDate = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.strikePriceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.maximumThresholdPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.minimumThresholdPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.tickValueFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.deliveryType = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.underlyingRootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.underlyingSymbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.underlyingSymbolYear = one] : one \in Sample(2) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader27 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader27(message) ==
    message.messageTimestamp

DecodeLongMessageHeader27(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader27 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader27 ==
    { ZeroLongMessageHeader27 }
        \cup { [ZeroLongMessageHeader27 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Underlying Instrument Keys Message: 49 bytes                            *)
(***************************************************************************)

UnderlyingInstrumentKeysMessage ==
    [ longMessageHeader      : LongMessageHeader27,
      exchangeId             : Sample(1),
      groupInstrument        : Sample(2),
      instrument             : Sample(4),
      instrumentExternalCode : Sample(30) ]

EncodeUnderlyingInstrumentKeysMessage(message) ==
    EncodeLongMessageHeader27(message.longMessageHeader)
        \o message.exchangeId
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode

DecodeUnderlyingInstrumentKeysMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader27(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(exchangeId.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         groupInstrument        |-> groupInstrument.value,
         instrument             |-> instrument.value,
         instrumentExternalCode |-> instrumentExternalCode.value ], instrumentExternalCode.rest)

ZeroUnderlyingInstrumentKeysMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader27,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      groupInstrument        |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode |-> [i \in 1 .. 30 |-> 0] ]

(* Underlying Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingInstrumentKeysMessage ==
    { ZeroUnderlyingInstrumentKeysMessage }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader27 }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader28 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader28(message) ==
    message.messageTimestamp

DecodeLongMessageHeader28(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader28 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader28 ==
    { ZeroLongMessageHeader28 }
        \cup { [ZeroLongMessageHeader28 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct7 ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct7(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct7(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct7 ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct7 ==
    { ZeroFutureProduct7 }
        \cup { [ZeroFutureProduct7 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct7 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct7 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct7 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Associated Product: 11 bytes                                            *)
(***************************************************************************)

AssociatedProduct ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeAssociatedProduct(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeAssociatedProduct(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroAssociatedProduct ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Associated Product at zero, then each field in turn at the values it is checked at *)
CheckedAssociatedProduct ==
    { ZeroAssociatedProduct }
        \cup { [ZeroAssociatedProduct EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroAssociatedProduct EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroAssociatedProduct EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroAssociatedProduct EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Futures Instrument Keys Message: 147 bytes                              *)
(***************************************************************************)

FuturesInstrumentKeysMessage ==
    [ longMessageHeader                        : LongMessageHeader28,
      exchangeId                               : Sample(1),
      futureProduct                            : FutureProduct7,
      expiryDate                               : Sample(6),
      maximumNumberOfContractsPerOrder         : Sample(6),
      minimumNumberOfContractsPerOrder         : Sample(6),
      maximumThresholdPriceFuturesFractionPair : Sample(8),
      minimumThresholdPriceFuturesFractionPair : Sample(8),
      tickIncrement                            : Sample(8),
      marketFlowIndicator                      : Sample(2),
      groupInstrument                          : Sample(2),
      instrument                               : Sample(4),
      instrumentExternalCode                   : Sample(30),
      contractSize                             : Sample(8),
      tickValueFractionPair                    : Sample(8),
      currency                                 : Sample(3),
      underlyingSymbol                         : Sample(12),
      deliveryType                             : Sample(1),
      associatedProduct                        : AssociatedProduct ]

EncodeFuturesInstrumentKeysMessage(message) ==
    EncodeLongMessageHeader28(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct7(message.futureProduct)
        \o message.expiryDate
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPriceFuturesFractionPair
        \o message.minimumThresholdPriceFuturesFractionPair
        \o message.tickIncrement
        \o message.marketFlowIndicator
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode
        \o message.contractSize
        \o message.tickValueFractionPair
        \o message.currency
        \o message.underlyingSymbol
        \o message.deliveryType
        \o EncodeAssociatedProduct(message.associatedProduct)

DecodeFuturesInstrumentKeysMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader28(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct7(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(futureProduct.rest, 6) IN IF ~expiryDate.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(expiryDate.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceFuturesFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 8) IN IF ~maximumThresholdPriceFuturesFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceFuturesFractionPair == ReadBytes(maximumThresholdPriceFuturesFractionPair.rest, 8) IN IF ~minimumThresholdPriceFuturesFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceFuturesFractionPair.rest, 8) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET marketFlowIndicator == ReadBytes(tickIncrement.rest, 2) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET contractSize == ReadBytes(instrumentExternalCode.rest, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET tickValueFractionPair == ReadBytes(contractSize.rest, 8) IN IF ~tickValueFractionPair.ok THEN Fail ELSE
    LET currency == ReadBytes(tickValueFractionPair.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(currency.rest, 12) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET deliveryType == ReadBytes(underlyingSymbol.rest, 1) IN IF ~deliveryType.ok THEN Fail ELSE
    LET associatedProduct == DecodeAssociatedProduct(deliveryType.rest) IN IF ~associatedProduct.ok THEN Fail ELSE
    Ok([ longMessageHeader                        |-> longMessageHeader.value,
         exchangeId                               |-> exchangeId.value,
         futureProduct                            |-> futureProduct.value,
         expiryDate                               |-> expiryDate.value,
         maximumNumberOfContractsPerOrder         |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder         |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPriceFuturesFractionPair |-> maximumThresholdPriceFuturesFractionPair.value,
         minimumThresholdPriceFuturesFractionPair |-> minimumThresholdPriceFuturesFractionPair.value,
         tickIncrement                            |-> tickIncrement.value,
         marketFlowIndicator                      |-> marketFlowIndicator.value,
         groupInstrument                          |-> groupInstrument.value,
         instrument                               |-> instrument.value,
         instrumentExternalCode                   |-> instrumentExternalCode.value,
         contractSize                             |-> contractSize.value,
         tickValueFractionPair                    |-> tickValueFractionPair.value,
         currency                                 |-> currency.value,
         underlyingSymbol                         |-> underlyingSymbol.value,
         deliveryType                             |-> deliveryType.value,
         associatedProduct                        |-> associatedProduct.value ], associatedProduct.rest)

ZeroFuturesInstrumentKeysMessage ==
    [ longMessageHeader                        |-> ZeroLongMessageHeader28,
      exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      futureProduct                            |-> ZeroFutureProduct7,
      expiryDate                               |-> [i \in 1 .. 6 |-> 0],
      maximumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceFuturesFractionPair |-> [i \in 1 .. 8 |-> 0],
      minimumThresholdPriceFuturesFractionPair |-> [i \in 1 .. 8 |-> 0],
      tickIncrement                            |-> [i \in 1 .. 8 |-> 0],
      marketFlowIndicator                      |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                          |-> [i \in 1 .. 2 |-> 0],
      instrument                               |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode                   |-> [i \in 1 .. 30 |-> 0],
      contractSize                             |-> [i \in 1 .. 8 |-> 0],
      tickValueFractionPair                    |-> [i \in 1 .. 8 |-> 0],
      currency                                 |-> [i \in 1 .. 3 |-> 0],
      underlyingSymbol                         |-> [i \in 1 .. 12 |-> 0],
      deliveryType                             |-> [i \in 1 .. 1 |-> 0],
      associatedProduct                        |-> ZeroAssociatedProduct ]

(* Futures Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesInstrumentKeysMessage ==
    { ZeroFuturesInstrumentKeysMessage }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader28 }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct7 }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.expiryDate = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.maximumThresholdPriceFuturesFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.minimumThresholdPriceFuturesFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(8) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.tickValueFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(12) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.deliveryType = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.associatedProduct = one] : one \in CheckedAssociatedProduct }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader29 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader29(message) ==
    message.messageTimestamp

DecodeLongMessageHeader29(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader29 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader29 ==
    { ZeroLongMessageHeader29 }
        \cup { [ZeroLongMessageHeader29 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Strategy Instrument Leg: 35 bytes                                       *)
(***************************************************************************)

StrategyInstrumentLeg ==
    [ legRatioSign : Sample(1),
      legRatio     : Sample(4),
      legSymbol    : Sample(30) ]

EncodeStrategyInstrumentLeg(message) ==
    message.legRatioSign
        \o message.legRatio
        \o message.legSymbol

DecodeStrategyInstrumentLeg(bytes) ==
    LET legRatioSign == ReadBytes(bytes, 1) IN IF ~legRatioSign.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legRatioSign.rest, 4) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(legRatio.rest, 30) IN IF ~legSymbol.ok THEN Fail ELSE
    Ok([ legRatioSign |-> legRatioSign.value,
         legRatio     |-> legRatio.value,
         legSymbol    |-> legSymbol.value ], legSymbol.rest)

ZeroStrategyInstrumentLeg ==
    [ legRatioSign |-> [i \in 1 .. 1 |-> 0],
      legRatio     |-> [i \in 1 .. 4 |-> 0],
      legSymbol    |-> [i \in 1 .. 30 |-> 0] ]

(* Strategy Instrument Leg at zero, then each field in turn at the values it is checked at *)
CheckedStrategyInstrumentLeg ==
    { ZeroStrategyInstrumentLeg }
        \cup { [ZeroStrategyInstrumentLeg EXCEPT !.legRatioSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyInstrumentLeg EXCEPT !.legRatio = one] : one \in Sample(4) }
        \cup { [ZeroStrategyInstrumentLeg EXCEPT !.legSymbol = one] : one \in Sample(30) }

(* A run of Strategy Instrument Leg, written one after another *)
RECURSIVE EncodeStrategyInstrumentLegList(_)
EncodeStrategyInstrumentLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStrategyInstrumentLeg(Head(messages)) \o EncodeStrategyInstrumentLegList(Tail(messages))

(* As many Strategy Instrument Leg as the field that counts them says *)
RECURSIVE ReadStrategyInstrumentLegList(_, _)
ReadStrategyInstrumentLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStrategyInstrumentLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStrategyInstrumentLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Strategy Instrument Leg of each kind, for the lists that carry them *)
OneStrategyInstrumentLeg == { ZeroStrategyInstrumentLeg }

(***************************************************************************)
(* Strategy Instrument Keys Message                                        *)
(***************************************************************************)

StrategyInstrumentKeysMessage ==
    [ longMessageHeader                 : LongMessageHeader29,
      exchangeId                        : Sample(1),
      strategySymbol                    : Sample(30),
      expiryYear                        : Sample(2),
      expiryMonthStrategy               : Sample(1),
      expiryDay                         : Sample(2),
      maximumNumberOfContractsPerOrder  : Sample(6),
      minimumNumberOfContractsPerOrder  : Sample(6),
      maximumThresholdPriceFractionPair : Sample(8),
      minimumThresholdPriceFractionPair : Sample(8),
      tickIncrement                     : Sample(8),
      marketFlowIndicator               : Sample(2),
      groupInstrument                   : Sample(2),
      instrument                        : Sample(4),
      instrumentExternalCode            : Sample(30),
      strategyAllowImplied              : Sample(1),
      strategyCode                      : Sample(2),
      strategyInstrumentLeg             : SampleLists(OneStrategyInstrumentLeg) ]

EncodeStrategyInstrumentKeysMessage(message) ==
    EncodeLongMessageHeader29(message.longMessageHeader)
        \o message.exchangeId
        \o message.strategySymbol
        \o message.expiryYear
        \o message.expiryMonthStrategy
        \o message.expiryDay
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPriceFractionPair
        \o message.minimumThresholdPriceFractionPair
        \o message.tickIncrement
        \o message.marketFlowIndicator
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode
        \o message.strategyAllowImplied
        \o message.strategyCode
        \o EncodeDigits(Len(message.strategyInstrumentLeg), 2)
        \o EncodeStrategyInstrumentLegList(message.strategyInstrumentLeg)

DecodeStrategyInstrumentKeysMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader29(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET strategySymbol == ReadBytes(exchangeId.rest, 30) IN IF ~strategySymbol.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strategySymbol.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryMonthStrategy == ReadBytes(expiryYear.rest, 1) IN IF ~expiryMonthStrategy.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryMonthStrategy.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(expiryDay.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 8) IN IF ~maximumThresholdPriceFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceFractionPair == ReadBytes(maximumThresholdPriceFractionPair.rest, 8) IN IF ~minimumThresholdPriceFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceFractionPair.rest, 8) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET marketFlowIndicator == ReadBytes(tickIncrement.rest, 2) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET strategyAllowImplied == ReadBytes(instrumentExternalCode.rest, 1) IN IF ~strategyAllowImplied.ok THEN Fail ELSE
    LET strategyCode == ReadBytes(strategyAllowImplied.rest, 2) IN IF ~strategyCode.ok THEN Fail ELSE
    LET numberOfLegs == ReadDigits(strategyCode.rest, 2) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET strategyInstrumentLeg == ReadStrategyInstrumentLegList(numberOfLegs.rest, numberOfLegs.value) IN IF ~strategyInstrumentLeg.ok THEN Fail ELSE
    Ok([ longMessageHeader                 |-> longMessageHeader.value,
         exchangeId                        |-> exchangeId.value,
         strategySymbol                    |-> strategySymbol.value,
         expiryYear                        |-> expiryYear.value,
         expiryMonthStrategy               |-> expiryMonthStrategy.value,
         expiryDay                         |-> expiryDay.value,
         maximumNumberOfContractsPerOrder  |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder  |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPriceFractionPair |-> maximumThresholdPriceFractionPair.value,
         minimumThresholdPriceFractionPair |-> minimumThresholdPriceFractionPair.value,
         tickIncrement                     |-> tickIncrement.value,
         marketFlowIndicator               |-> marketFlowIndicator.value,
         groupInstrument                   |-> groupInstrument.value,
         instrument                        |-> instrument.value,
         instrumentExternalCode            |-> instrumentExternalCode.value,
         strategyAllowImplied              |-> strategyAllowImplied.value,
         strategyCode                      |-> strategyCode.value,
         strategyInstrumentLeg             |-> strategyInstrumentLeg.value ], strategyInstrumentLeg.rest)

ZeroStrategyInstrumentKeysMessage ==
    [ longMessageHeader                 |-> ZeroLongMessageHeader29,
      exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      strategySymbol                    |-> [i \in 1 .. 30 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryMonthStrategy               |-> [i \in 1 .. 1 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      maximumNumberOfContractsPerOrder  |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder  |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      minimumThresholdPriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      tickIncrement                     |-> [i \in 1 .. 8 |-> 0],
      marketFlowIndicator               |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                   |-> [i \in 1 .. 2 |-> 0],
      instrument                        |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode            |-> [i \in 1 .. 30 |-> 0],
      strategyAllowImplied              |-> [i \in 1 .. 1 |-> 0],
      strategyCode                      |-> [i \in 1 .. 2 |-> 0],
      strategyInstrumentLeg             |-> << >> ]

(* Strategy Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyInstrumentKeysMessage ==
    { ZeroStrategyInstrumentKeysMessage }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader29 }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.strategySymbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.expiryMonthStrategy = one] : one \in Sample(1) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.maximumThresholdPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.minimumThresholdPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(8) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.strategyAllowImplied = one] : one \in Sample(1) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.strategyCode = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.strategyInstrumentLeg = one] : one \in SampleLists(OneStrategyInstrumentLeg) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader30 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader30(message) ==
    message.messageTimestamp

DecodeLongMessageHeader30(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader30 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader30 ==
    { ZeroLongMessageHeader30 }
        \cup { [ZeroLongMessageHeader30 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Option Symbol: 20 bytes                                                 *)
(***************************************************************************)

OptionSymbol7 ==
    [ rootSymbol              : Sample(6),
      expiryMonth             : Sample(1),
      filler1                 : Sample(1),
      strikePriceFractionPair : Sample(8),
      expiryYear              : Sample(2),
      expiryDay               : Sample(2) ]

EncodeOptionSymbol7(message) ==
    message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceFractionPair
        \o message.expiryYear
        \o message.expiryDay

DecodeOptionSymbol7(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         expiryMonth             |-> expiryMonth.value,
         filler1                 |-> filler1.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value,
         expiryYear              |-> expiryYear.value,
         expiryDay               |-> expiryDay.value ], expiryDay.rest)

ZeroOptionSymbol7 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      expiryMonth             |-> [i \in 1 .. 1 |-> 0],
      filler1                 |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0] ]

(* Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedOptionSymbol7 ==
    { ZeroOptionSymbol7 }
        \cup { [ZeroOptionSymbol7 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSymbol7 EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol7 EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSymbol7 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSymbol7 EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSymbol7 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Option Summary Message: 141 bytes                                       *)
(***************************************************************************)

OptionSummaryMessage ==
    [ longMessageHeader                   : LongMessageHeader30,
      exchangeId                          : Sample(1),
      optionSymbol                        : OptionSymbol7,
      bidPriceSummaryFractionPair         : Sample(8),
      bidSize                             : Sample(5),
      askPriceSummaryFractionPair         : Sample(8),
      askSize                             : Sample(5),
      lastPriceFractionPair               : Sample(8),
      openInterest                        : Sample(7),
      openInterestDate                    : Sample(6),
      tick                                : Sample(1),
      volume                              : Sample(8),
      netChangeSign                       : Sample(1),
      netChangeFractionPair               : Sample(8),
      openPriceFractionPair               : Sample(8),
      highPriceFractionPair               : Sample(8),
      lowPriceFractionPair                : Sample(8),
      optionMarker                        : Sample(2),
      settlementPriceFractionPair         : Sample(8),
      previousSettlementPriceFractionPair : Sample(8),
      reason                              : Sample(1) ]

EncodeOptionSummaryMessage(message) ==
    EncodeLongMessageHeader30(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeOptionSymbol7(message.optionSymbol)
        \o message.bidPriceSummaryFractionPair
        \o message.bidSize
        \o message.askPriceSummaryFractionPair
        \o message.askSize
        \o message.lastPriceFractionPair
        \o message.openInterest
        \o message.openInterestDate
        \o message.tick
        \o message.volume
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.openPriceFractionPair
        \o message.highPriceFractionPair
        \o message.lowPriceFractionPair
        \o message.optionMarker
        \o message.settlementPriceFractionPair
        \o message.previousSettlementPriceFractionPair
        \o message.reason

DecodeOptionSummaryMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader30(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET optionSymbol == DecodeOptionSymbol7(exchangeId.rest) IN IF ~optionSymbol.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(optionSymbol.rest, 8) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(bidSize.rest, 8) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceFractionPair == ReadBytes(askSize.rest, 8) IN IF ~lastPriceFractionPair.ok THEN Fail ELSE
    LET openInterest == ReadBytes(lastPriceFractionPair.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET openInterestDate == ReadBytes(openInterest.rest, 6) IN IF ~openInterestDate.ok THEN Fail ELSE
    LET tick == ReadBytes(openInterestDate.rest, 1) IN IF ~tick.ok THEN Fail ELSE
    LET volume == ReadBytes(tick.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(volume.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET openPriceFractionPair == ReadBytes(netChangeFractionPair.rest, 8) IN IF ~openPriceFractionPair.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(openPriceFractionPair.rest, 8) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(highPriceFractionPair.rest, 8) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET optionMarker == ReadBytes(lowPriceFractionPair.rest, 2) IN IF ~optionMarker.ok THEN Fail ELSE
    LET settlementPriceFractionPair == ReadBytes(optionMarker.rest, 8) IN IF ~settlementPriceFractionPair.ok THEN Fail ELSE
    LET previousSettlementPriceFractionPair == ReadBytes(settlementPriceFractionPair.rest, 8) IN IF ~previousSettlementPriceFractionPair.ok THEN Fail ELSE
    LET reason == ReadBytes(previousSettlementPriceFractionPair.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ longMessageHeader                   |-> longMessageHeader.value,
         exchangeId                          |-> exchangeId.value,
         optionSymbol                        |-> optionSymbol.value,
         bidPriceSummaryFractionPair         |-> bidPriceSummaryFractionPair.value,
         bidSize                             |-> bidSize.value,
         askPriceSummaryFractionPair         |-> askPriceSummaryFractionPair.value,
         askSize                             |-> askSize.value,
         lastPriceFractionPair               |-> lastPriceFractionPair.value,
         openInterest                        |-> openInterest.value,
         openInterestDate                    |-> openInterestDate.value,
         tick                                |-> tick.value,
         volume                              |-> volume.value,
         netChangeSign                       |-> netChangeSign.value,
         netChangeFractionPair               |-> netChangeFractionPair.value,
         openPriceFractionPair               |-> openPriceFractionPair.value,
         highPriceFractionPair               |-> highPriceFractionPair.value,
         lowPriceFractionPair                |-> lowPriceFractionPair.value,
         optionMarker                        |-> optionMarker.value,
         settlementPriceFractionPair         |-> settlementPriceFractionPair.value,
         previousSettlementPriceFractionPair |-> previousSettlementPriceFractionPair.value,
         reason                              |-> reason.value ], reason.rest)

ZeroOptionSummaryMessage ==
    [ longMessageHeader                   |-> ZeroLongMessageHeader30,
      exchangeId                          |-> [i \in 1 .. 1 |-> 0],
      optionSymbol                        |-> ZeroOptionSymbol7,
      bidPriceSummaryFractionPair         |-> [i \in 1 .. 8 |-> 0],
      bidSize                             |-> [i \in 1 .. 5 |-> 0],
      askPriceSummaryFractionPair         |-> [i \in 1 .. 8 |-> 0],
      askSize                             |-> [i \in 1 .. 5 |-> 0],
      lastPriceFractionPair               |-> [i \in 1 .. 8 |-> 0],
      openInterest                        |-> [i \in 1 .. 7 |-> 0],
      openInterestDate                    |-> [i \in 1 .. 6 |-> 0],
      tick                                |-> [i \in 1 .. 1 |-> 0],
      volume                              |-> [i \in 1 .. 8 |-> 0],
      netChangeSign                       |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair               |-> [i \in 1 .. 8 |-> 0],
      openPriceFractionPair               |-> [i \in 1 .. 8 |-> 0],
      highPriceFractionPair               |-> [i \in 1 .. 8 |-> 0],
      lowPriceFractionPair                |-> [i \in 1 .. 8 |-> 0],
      optionMarker                        |-> [i \in 1 .. 2 |-> 0],
      settlementPriceFractionPair         |-> [i \in 1 .. 8 |-> 0],
      previousSettlementPriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      reason                              |-> [i \in 1 .. 1 |-> 0] ]

(* Option Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionSummaryMessage ==
    { ZeroOptionSummaryMessage }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader30 }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.optionSymbol = one] : one \in CheckedOptionSymbol7 }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.lastPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.openInterestDate = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.tick = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.openPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.optionMarker = one] : one \in Sample(2) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.settlementPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.previousSettlementPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader31 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader31(message) ==
    message.messageTimestamp

DecodeLongMessageHeader31(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader31 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader31 ==
    { ZeroLongMessageHeader31 }
        \cup { [ZeroLongMessageHeader31 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Option Symbol: 20 bytes                                          *)
(***************************************************************************)

FutureOptionSymbol8 ==
    [ rootSymbol              : Sample(6),
      symbolMonth             : Sample(1),
      symbolYear              : Sample(2),
      expiryDay               : Sample(2),
      callPutCode             : Sample(1),
      strikePriceFractionPair : Sample(8) ]

EncodeFutureOptionSymbol8(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceFractionPair

DecodeFutureOptionSymbol8(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceFractionPair.ok THEN Fail ELSE
    Ok([ rootSymbol              |-> rootSymbol.value,
         symbolMonth             |-> symbolMonth.value,
         symbolYear              |-> symbolYear.value,
         expiryDay               |-> expiryDay.value,
         callPutCode             |-> callPutCode.value,
         strikePriceFractionPair |-> strikePriceFractionPair.value ], strikePriceFractionPair.rest)

ZeroFutureOptionSymbol8 ==
    [ rootSymbol              |-> [i \in 1 .. 6 |-> 0],
      symbolMonth             |-> [i \in 1 .. 1 |-> 0],
      symbolYear              |-> [i \in 1 .. 2 |-> 0],
      expiryDay               |-> [i \in 1 .. 2 |-> 0],
      callPutCode             |-> [i \in 1 .. 1 |-> 0],
      strikePriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Future Option Symbol at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionSymbol8 ==
    { ZeroFutureOptionSymbol8 }
        \cup { [ZeroFutureOptionSymbol8 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionSymbol8 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol8 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol8 EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionSymbol8 EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionSymbol8 EXCEPT !.strikePriceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Summary Message: 141 bytes                               *)
(***************************************************************************)

FutureOptionsSummaryMessage ==
    [ longMessageHeader                                      : LongMessageHeader31,
      exchangeId                                             : Sample(1),
      futureOptionSymbol                                     : FutureOptionSymbol8,
      bidPriceSummaryFractionPair                            : Sample(8),
      bidSize                                                : Sample(5),
      askPriceSummaryFractionPair                            : Sample(8),
      askSize                                                : Sample(5),
      lastPriceFractionPair                                  : Sample(8),
      openInterest                                           : Sample(7),
      openInterestDate                                       : Sample(6),
      tick                                                   : Sample(1),
      volume                                                 : Sample(8),
      netChangeSign                                          : Sample(1),
      netChangeFractionPair                                  : Sample(8),
      openingPriceFractionPair                               : Sample(8),
      highPriceFractionPair                                  : Sample(8),
      lowPriceFractionPair                                   : Sample(8),
      filler2                                                : Sample(2),
      settlementPriceFutureOptionsSummaryMessageFractionPair : Sample(8),
      previousSettlementPriceFractionPair                    : Sample(8),
      reason                                                 : Sample(1) ]

EncodeFutureOptionsSummaryMessage(message) ==
    EncodeLongMessageHeader31(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureOptionSymbol8(message.futureOptionSymbol)
        \o message.bidPriceSummaryFractionPair
        \o message.bidSize
        \o message.askPriceSummaryFractionPair
        \o message.askSize
        \o message.lastPriceFractionPair
        \o message.openInterest
        \o message.openInterestDate
        \o message.tick
        \o message.volume
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.openingPriceFractionPair
        \o message.highPriceFractionPair
        \o message.lowPriceFractionPair
        \o message.filler2
        \o message.settlementPriceFutureOptionsSummaryMessageFractionPair
        \o message.previousSettlementPriceFractionPair
        \o message.reason

DecodeFutureOptionsSummaryMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader31(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureOptionSymbol == DecodeFutureOptionSymbol8(exchangeId.rest) IN IF ~futureOptionSymbol.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(futureOptionSymbol.rest, 8) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(bidSize.rest, 8) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceFractionPair == ReadBytes(askSize.rest, 8) IN IF ~lastPriceFractionPair.ok THEN Fail ELSE
    LET openInterest == ReadBytes(lastPriceFractionPair.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET openInterestDate == ReadBytes(openInterest.rest, 6) IN IF ~openInterestDate.ok THEN Fail ELSE
    LET tick == ReadBytes(openInterestDate.rest, 1) IN IF ~tick.ok THEN Fail ELSE
    LET volume == ReadBytes(tick.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(volume.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET openingPriceFractionPair == ReadBytes(netChangeFractionPair.rest, 8) IN IF ~openingPriceFractionPair.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(openingPriceFractionPair.rest, 8) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(highPriceFractionPair.rest, 8) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET filler2 == ReadBytes(lowPriceFractionPair.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET settlementPriceFutureOptionsSummaryMessageFractionPair == ReadBytes(filler2.rest, 8) IN IF ~settlementPriceFutureOptionsSummaryMessageFractionPair.ok THEN Fail ELSE
    LET previousSettlementPriceFractionPair == ReadBytes(settlementPriceFutureOptionsSummaryMessageFractionPair.rest, 8) IN IF ~previousSettlementPriceFractionPair.ok THEN Fail ELSE
    LET reason == ReadBytes(previousSettlementPriceFractionPair.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ longMessageHeader                                      |-> longMessageHeader.value,
         exchangeId                                             |-> exchangeId.value,
         futureOptionSymbol                                     |-> futureOptionSymbol.value,
         bidPriceSummaryFractionPair                            |-> bidPriceSummaryFractionPair.value,
         bidSize                                                |-> bidSize.value,
         askPriceSummaryFractionPair                            |-> askPriceSummaryFractionPair.value,
         askSize                                                |-> askSize.value,
         lastPriceFractionPair                                  |-> lastPriceFractionPair.value,
         openInterest                                           |-> openInterest.value,
         openInterestDate                                       |-> openInterestDate.value,
         tick                                                   |-> tick.value,
         volume                                                 |-> volume.value,
         netChangeSign                                          |-> netChangeSign.value,
         netChangeFractionPair                                  |-> netChangeFractionPair.value,
         openingPriceFractionPair                               |-> openingPriceFractionPair.value,
         highPriceFractionPair                                  |-> highPriceFractionPair.value,
         lowPriceFractionPair                                   |-> lowPriceFractionPair.value,
         filler2                                                |-> filler2.value,
         settlementPriceFutureOptionsSummaryMessageFractionPair |-> settlementPriceFutureOptionsSummaryMessageFractionPair.value,
         previousSettlementPriceFractionPair                    |-> previousSettlementPriceFractionPair.value,
         reason                                                 |-> reason.value ], reason.rest)

ZeroFutureOptionsSummaryMessage ==
    [ longMessageHeader                                      |-> ZeroLongMessageHeader31,
      exchangeId                                             |-> [i \in 1 .. 1 |-> 0],
      futureOptionSymbol                                     |-> ZeroFutureOptionSymbol8,
      bidPriceSummaryFractionPair                            |-> [i \in 1 .. 8 |-> 0],
      bidSize                                                |-> [i \in 1 .. 5 |-> 0],
      askPriceSummaryFractionPair                            |-> [i \in 1 .. 8 |-> 0],
      askSize                                                |-> [i \in 1 .. 5 |-> 0],
      lastPriceFractionPair                                  |-> [i \in 1 .. 8 |-> 0],
      openInterest                                           |-> [i \in 1 .. 7 |-> 0],
      openInterestDate                                       |-> [i \in 1 .. 6 |-> 0],
      tick                                                   |-> [i \in 1 .. 1 |-> 0],
      volume                                                 |-> [i \in 1 .. 8 |-> 0],
      netChangeSign                                          |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair                                  |-> [i \in 1 .. 8 |-> 0],
      openingPriceFractionPair                               |-> [i \in 1 .. 8 |-> 0],
      highPriceFractionPair                                  |-> [i \in 1 .. 8 |-> 0],
      lowPriceFractionPair                                   |-> [i \in 1 .. 8 |-> 0],
      filler2                                                |-> [i \in 1 .. 2 |-> 0],
      settlementPriceFutureOptionsSummaryMessageFractionPair |-> [i \in 1 .. 8 |-> 0],
      previousSettlementPriceFractionPair                    |-> [i \in 1 .. 8 |-> 0],
      reason                                                 |-> [i \in 1 .. 1 |-> 0] ]

(* Future Options Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsSummaryMessage ==
    { ZeroFutureOptionsSummaryMessage }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader31 }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.futureOptionSymbol = one] : one \in CheckedFutureOptionSymbol8 }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.lastPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.openInterestDate = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.tick = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.openingPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.settlementPriceFutureOptionsSummaryMessageFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.previousSettlementPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader32 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader32(message) ==
    message.messageTimestamp

DecodeLongMessageHeader32(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader32 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader32 ==
    { ZeroLongMessageHeader32 }
        \cup { [ZeroLongMessageHeader32 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct8 ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct8(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct8(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct8 ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct8 ==
    { ZeroFutureProduct8 }
        \cup { [ZeroFutureProduct8 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct8 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct8 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct8 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Futures Summary Message: 137 bytes                                      *)
(***************************************************************************)

FuturesSummaryMessage ==
    [ longMessageHeader                                      : LongMessageHeader32,
      exchangeId                                             : Sample(1),
      futureProduct                                          : FutureProduct8,
      bidPriceSummaryFractionPair                            : Sample(8),
      bidSize                                                : Sample(5),
      askPriceSummaryFractionPair                            : Sample(8),
      askSize                                                : Sample(5),
      lastPriceFractionPair                                  : Sample(8),
      openPriceFractionPair                                  : Sample(8),
      highPriceFractionPair                                  : Sample(8),
      lowPriceFractionPair                                   : Sample(8),
      settlementPriceFutureOptionsSummaryMessageFractionPair : Sample(8),
      netChangeSign                                          : Sample(1),
      netChangeFractionPair                                  : Sample(8),
      volume                                                 : Sample(8),
      previousSettlementFractionPair                         : Sample(8),
      openInterest                                           : Sample(7),
      openInterestDate                                       : Sample(6),
      reason                                                 : Sample(1),
      externalPriceAtSourceFractionPair                      : Sample(8) ]

EncodeFuturesSummaryMessage(message) ==
    EncodeLongMessageHeader32(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct8(message.futureProduct)
        \o message.bidPriceSummaryFractionPair
        \o message.bidSize
        \o message.askPriceSummaryFractionPair
        \o message.askSize
        \o message.lastPriceFractionPair
        \o message.openPriceFractionPair
        \o message.highPriceFractionPair
        \o message.lowPriceFractionPair
        \o message.settlementPriceFutureOptionsSummaryMessageFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.volume
        \o message.previousSettlementFractionPair
        \o message.openInterest
        \o message.openInterestDate
        \o message.reason
        \o message.externalPriceAtSourceFractionPair

DecodeFuturesSummaryMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader32(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct8(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(futureProduct.rest, 8) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(bidSize.rest, 8) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceFractionPair == ReadBytes(askSize.rest, 8) IN IF ~lastPriceFractionPair.ok THEN Fail ELSE
    LET openPriceFractionPair == ReadBytes(lastPriceFractionPair.rest, 8) IN IF ~openPriceFractionPair.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(openPriceFractionPair.rest, 8) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(highPriceFractionPair.rest, 8) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET settlementPriceFutureOptionsSummaryMessageFractionPair == ReadBytes(lowPriceFractionPair.rest, 8) IN IF ~settlementPriceFutureOptionsSummaryMessageFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(settlementPriceFutureOptionsSummaryMessageFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(netChangeFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET previousSettlementFractionPair == ReadBytes(volume.rest, 8) IN IF ~previousSettlementFractionPair.ok THEN Fail ELSE
    LET openInterest == ReadBytes(previousSettlementFractionPair.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET openInterestDate == ReadBytes(openInterest.rest, 6) IN IF ~openInterestDate.ok THEN Fail ELSE
    LET reason == ReadBytes(openInterestDate.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    LET externalPriceAtSourceFractionPair == ReadBytes(reason.rest, 8) IN IF ~externalPriceAtSourceFractionPair.ok THEN Fail ELSE
    Ok([ longMessageHeader                                      |-> longMessageHeader.value,
         exchangeId                                             |-> exchangeId.value,
         futureProduct                                          |-> futureProduct.value,
         bidPriceSummaryFractionPair                            |-> bidPriceSummaryFractionPair.value,
         bidSize                                                |-> bidSize.value,
         askPriceSummaryFractionPair                            |-> askPriceSummaryFractionPair.value,
         askSize                                                |-> askSize.value,
         lastPriceFractionPair                                  |-> lastPriceFractionPair.value,
         openPriceFractionPair                                  |-> openPriceFractionPair.value,
         highPriceFractionPair                                  |-> highPriceFractionPair.value,
         lowPriceFractionPair                                   |-> lowPriceFractionPair.value,
         settlementPriceFutureOptionsSummaryMessageFractionPair |-> settlementPriceFutureOptionsSummaryMessageFractionPair.value,
         netChangeSign                                          |-> netChangeSign.value,
         netChangeFractionPair                                  |-> netChangeFractionPair.value,
         volume                                                 |-> volume.value,
         previousSettlementFractionPair                         |-> previousSettlementFractionPair.value,
         openInterest                                           |-> openInterest.value,
         openInterestDate                                       |-> openInterestDate.value,
         reason                                                 |-> reason.value,
         externalPriceAtSourceFractionPair                      |-> externalPriceAtSourceFractionPair.value ], externalPriceAtSourceFractionPair.rest)

ZeroFuturesSummaryMessage ==
    [ longMessageHeader                                      |-> ZeroLongMessageHeader32,
      exchangeId                                             |-> [i \in 1 .. 1 |-> 0],
      futureProduct                                          |-> ZeroFutureProduct8,
      bidPriceSummaryFractionPair                            |-> [i \in 1 .. 8 |-> 0],
      bidSize                                                |-> [i \in 1 .. 5 |-> 0],
      askPriceSummaryFractionPair                            |-> [i \in 1 .. 8 |-> 0],
      askSize                                                |-> [i \in 1 .. 5 |-> 0],
      lastPriceFractionPair                                  |-> [i \in 1 .. 8 |-> 0],
      openPriceFractionPair                                  |-> [i \in 1 .. 8 |-> 0],
      highPriceFractionPair                                  |-> [i \in 1 .. 8 |-> 0],
      lowPriceFractionPair                                   |-> [i \in 1 .. 8 |-> 0],
      settlementPriceFutureOptionsSummaryMessageFractionPair |-> [i \in 1 .. 8 |-> 0],
      netChangeSign                                          |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair                                  |-> [i \in 1 .. 8 |-> 0],
      volume                                                 |-> [i \in 1 .. 8 |-> 0],
      previousSettlementFractionPair                         |-> [i \in 1 .. 8 |-> 0],
      openInterest                                           |-> [i \in 1 .. 7 |-> 0],
      openInterestDate                                       |-> [i \in 1 .. 6 |-> 0],
      reason                                                 |-> [i \in 1 .. 1 |-> 0],
      externalPriceAtSourceFractionPair                      |-> [i \in 1 .. 8 |-> 0] ]

(* Futures Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesSummaryMessage ==
    { ZeroFuturesSummaryMessage }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader32 }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct8 }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.lastPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.openPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.settlementPriceFutureOptionsSummaryMessageFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.previousSettlementFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.openInterestDate = one] : one \in Sample(6) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.externalPriceAtSourceFractionPair = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader33 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader33(message) ==
    message.messageTimestamp

DecodeLongMessageHeader33(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader33 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader33 ==
    { ZeroLongMessageHeader33 }
        \cup { [ZeroLongMessageHeader33 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Strategy Summary Message: 125 bytes                                     *)
(***************************************************************************)

StrategySummaryMessage ==
    [ longMessageHeader           : LongMessageHeader33,
      exchangeId                  : Sample(1),
      strategySymbol              : Sample(30),
      bidPriceSign                : Sample(1),
      bidPriceSummaryFractionPair : Sample(8),
      bidSize                     : Sample(5),
      askPriceSign                : Sample(1),
      askPriceSummaryFractionPair : Sample(8),
      askSize                     : Sample(5),
      lastPriceSign               : Sample(1),
      lastPriceFractionPair       : Sample(8),
      openPriceSign               : Sample(1),
      openPriceFractionPair       : Sample(8),
      highPriceSign               : Sample(1),
      highPriceFractionPair       : Sample(8),
      lowPriceSign                : Sample(1),
      lowPriceFractionPair        : Sample(8),
      netChangeSign               : Sample(1),
      netChangeFractionPair       : Sample(8),
      volume                      : Sample(8),
      reason                      : Sample(1) ]

EncodeStrategySummaryMessage(message) ==
    EncodeLongMessageHeader33(message.longMessageHeader)
        \o message.exchangeId
        \o message.strategySymbol
        \o message.bidPriceSign
        \o message.bidPriceSummaryFractionPair
        \o message.bidSize
        \o message.askPriceSign
        \o message.askPriceSummaryFractionPair
        \o message.askSize
        \o message.lastPriceSign
        \o message.lastPriceFractionPair
        \o message.openPriceSign
        \o message.openPriceFractionPair
        \o message.highPriceSign
        \o message.highPriceFractionPair
        \o message.lowPriceSign
        \o message.lowPriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.volume
        \o message.reason

DecodeStrategySummaryMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader33(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET strategySymbol == ReadBytes(exchangeId.rest, 30) IN IF ~strategySymbol.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(strategySymbol.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(bidPriceSign.rest, 8) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(bidSize.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(askPriceSign.rest, 8) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceSign == ReadBytes(askSize.rest, 1) IN IF ~lastPriceSign.ok THEN Fail ELSE
    LET lastPriceFractionPair == ReadBytes(lastPriceSign.rest, 8) IN IF ~lastPriceFractionPair.ok THEN Fail ELSE
    LET openPriceSign == ReadBytes(lastPriceFractionPair.rest, 1) IN IF ~openPriceSign.ok THEN Fail ELSE
    LET openPriceFractionPair == ReadBytes(openPriceSign.rest, 8) IN IF ~openPriceFractionPair.ok THEN Fail ELSE
    LET highPriceSign == ReadBytes(openPriceFractionPair.rest, 1) IN IF ~highPriceSign.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(highPriceSign.rest, 8) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceSign == ReadBytes(highPriceFractionPair.rest, 1) IN IF ~lowPriceSign.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(lowPriceSign.rest, 8) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(lowPriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(netChangeFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET reason == ReadBytes(volume.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ longMessageHeader           |-> longMessageHeader.value,
         exchangeId                  |-> exchangeId.value,
         strategySymbol              |-> strategySymbol.value,
         bidPriceSign                |-> bidPriceSign.value,
         bidPriceSummaryFractionPair |-> bidPriceSummaryFractionPair.value,
         bidSize                     |-> bidSize.value,
         askPriceSign                |-> askPriceSign.value,
         askPriceSummaryFractionPair |-> askPriceSummaryFractionPair.value,
         askSize                     |-> askSize.value,
         lastPriceSign               |-> lastPriceSign.value,
         lastPriceFractionPair       |-> lastPriceFractionPair.value,
         openPriceSign               |-> openPriceSign.value,
         openPriceFractionPair       |-> openPriceFractionPair.value,
         highPriceSign               |-> highPriceSign.value,
         highPriceFractionPair       |-> highPriceFractionPair.value,
         lowPriceSign                |-> lowPriceSign.value,
         lowPriceFractionPair        |-> lowPriceFractionPair.value,
         netChangeSign               |-> netChangeSign.value,
         netChangeFractionPair       |-> netChangeFractionPair.value,
         volume                      |-> volume.value,
         reason                      |-> reason.value ], reason.rest)

ZeroStrategySummaryMessage ==
    [ longMessageHeader           |-> ZeroLongMessageHeader33,
      exchangeId                  |-> [i \in 1 .. 1 |-> 0],
      strategySymbol              |-> [i \in 1 .. 30 |-> 0],
      bidPriceSign                |-> [i \in 1 .. 1 |-> 0],
      bidPriceSummaryFractionPair |-> [i \in 1 .. 8 |-> 0],
      bidSize                     |-> [i \in 1 .. 5 |-> 0],
      askPriceSign                |-> [i \in 1 .. 1 |-> 0],
      askPriceSummaryFractionPair |-> [i \in 1 .. 8 |-> 0],
      askSize                     |-> [i \in 1 .. 5 |-> 0],
      lastPriceSign               |-> [i \in 1 .. 1 |-> 0],
      lastPriceFractionPair       |-> [i \in 1 .. 8 |-> 0],
      openPriceSign               |-> [i \in 1 .. 1 |-> 0],
      openPriceFractionPair       |-> [i \in 1 .. 8 |-> 0],
      highPriceSign               |-> [i \in 1 .. 1 |-> 0],
      highPriceFractionPair       |-> [i \in 1 .. 8 |-> 0],
      lowPriceSign                |-> [i \in 1 .. 1 |-> 0],
      lowPriceFractionPair        |-> [i \in 1 .. 8 |-> 0],
      netChangeSign               |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair       |-> [i \in 1 .. 8 |-> 0],
      volume                      |-> [i \in 1 .. 8 |-> 0],
      reason                      |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategySummaryMessage ==
    { ZeroStrategySummaryMessage }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader33 }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.strategySymbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.lastPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.lastPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.openPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.openPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.highPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.lowPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader34 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader34(message) ==
    message.messageTimestamp

DecodeLongMessageHeader34(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader34 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader34 ==
    { ZeroLongMessageHeader34 }
        \cup { [ZeroLongMessageHeader34 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Beginning Of Options Summary Message: 13 bytes                          *)
(***************************************************************************)

BeginningOfOptionsSummaryMessage ==
    [ longMessageHeader : LongMessageHeader34,
      exchangeId        : Sample(1) ]

EncodeBeginningOfOptionsSummaryMessage(message) ==
    EncodeLongMessageHeader34(message.longMessageHeader)
        \o message.exchangeId

DecodeBeginningOfOptionsSummaryMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader34(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         exchangeId        |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfOptionsSummaryMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader34,
      exchangeId        |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Options Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfOptionsSummaryMessage ==
    { ZeroBeginningOfOptionsSummaryMessage }
        \cup { [ZeroBeginningOfOptionsSummaryMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader34 }
        \cup { [ZeroBeginningOfOptionsSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader35 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader35(message) ==
    message.messageTimestamp

DecodeLongMessageHeader35(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader35 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader35 ==
    { ZeroLongMessageHeader35 }
        \cup { [ZeroLongMessageHeader35 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Beginning Of Future Options Summary Message: 13 bytes                   *)
(***************************************************************************)

BeginningOfFutureOptionsSummaryMessage ==
    [ longMessageHeader : LongMessageHeader35,
      exchangeId        : Sample(1) ]

EncodeBeginningOfFutureOptionsSummaryMessage(message) ==
    EncodeLongMessageHeader35(message.longMessageHeader)
        \o message.exchangeId

DecodeBeginningOfFutureOptionsSummaryMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader35(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         exchangeId        |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfFutureOptionsSummaryMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader35,
      exchangeId        |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Future Options Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfFutureOptionsSummaryMessage ==
    { ZeroBeginningOfFutureOptionsSummaryMessage }
        \cup { [ZeroBeginningOfFutureOptionsSummaryMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader35 }
        \cup { [ZeroBeginningOfFutureOptionsSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader36 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader36(message) ==
    message.messageTimestamp

DecodeLongMessageHeader36(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader36 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader36 ==
    { ZeroLongMessageHeader36 }
        \cup { [ZeroLongMessageHeader36 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Beginning Of Futures Summary Message: 13 bytes                          *)
(***************************************************************************)

BeginningOfFuturesSummaryMessage ==
    [ longMessageHeader : LongMessageHeader36,
      exchangeId        : Sample(1) ]

EncodeBeginningOfFuturesSummaryMessage(message) ==
    EncodeLongMessageHeader36(message.longMessageHeader)
        \o message.exchangeId

DecodeBeginningOfFuturesSummaryMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader36(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         exchangeId        |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfFuturesSummaryMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader36,
      exchangeId        |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Futures Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfFuturesSummaryMessage ==
    { ZeroBeginningOfFuturesSummaryMessage }
        \cup { [ZeroBeginningOfFuturesSummaryMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader36 }
        \cup { [ZeroBeginningOfFuturesSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader37 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader37(message) ==
    message.messageTimestamp

DecodeLongMessageHeader37(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader37 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader37 ==
    { ZeroLongMessageHeader37 }
        \cup { [ZeroLongMessageHeader37 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Beginning Of Strategy Summary Message: 13 bytes                         *)
(***************************************************************************)

BeginningOfStrategySummaryMessage ==
    [ longMessageHeader : LongMessageHeader37,
      exchangeId        : Sample(1) ]

EncodeBeginningOfStrategySummaryMessage(message) ==
    EncodeLongMessageHeader37(message.longMessageHeader)
        \o message.exchangeId

DecodeBeginningOfStrategySummaryMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader37(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         exchangeId        |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfStrategySummaryMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader37,
      exchangeId        |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Strategy Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfStrategySummaryMessage ==
    { ZeroBeginningOfStrategySummaryMessage }
        \cup { [ZeroBeginningOfStrategySummaryMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader37 }
        \cup { [ZeroBeginningOfStrategySummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader38 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader38(message) ==
    message.messageTimestamp

DecodeLongMessageHeader38(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader38 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader38 ==
    { ZeroLongMessageHeader38 }
        \cup { [ZeroLongMessageHeader38 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Future Product: 11 bytes                                                *)
(***************************************************************************)

FutureProduct9 ==
    [ rootSymbol  : Sample(6),
      symbolMonth : Sample(1),
      symbolYear  : Sample(2),
      expiryDay   : Sample(2) ]

EncodeFutureProduct9(message) ==
    message.rootSymbol
        \o message.symbolMonth
        \o message.symbolYear
        \o message.expiryDay

DecodeFutureProduct9(bytes) ==
    LET rootSymbol == ReadBytes(bytes, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET symbolMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~symbolMonth.ok THEN Fail ELSE
    LET symbolYear == ReadBytes(symbolMonth.rest, 2) IN IF ~symbolYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(symbolYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    Ok([ rootSymbol  |-> rootSymbol.value,
         symbolMonth |-> symbolMonth.value,
         symbolYear  |-> symbolYear.value,
         expiryDay   |-> expiryDay.value ], expiryDay.rest)

ZeroFutureProduct9 ==
    [ rootSymbol  |-> [i \in 1 .. 6 |-> 0],
      symbolMonth |-> [i \in 1 .. 1 |-> 0],
      symbolYear  |-> [i \in 1 .. 2 |-> 0],
      expiryDay   |-> [i \in 1 .. 2 |-> 0] ]

(* Future Product at zero, then each field in turn at the values it is checked at *)
CheckedFutureProduct9 ==
    { ZeroFutureProduct9 }
        \cup { [ZeroFutureProduct9 EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureProduct9 EXCEPT !.symbolMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureProduct9 EXCEPT !.symbolYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureProduct9 EXCEPT !.expiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Futures Trade Correction Message: 73 bytes                              *)
(***************************************************************************)

FuturesTradeCorrectionMessage ==
    [ longMessageHeader      : LongMessageHeader38,
      exchangeId             : Sample(1),
      futureProduct          : FutureProduct9,
      volume                 : Sample(8),
      tradePriceFractionPair : Sample(8),
      netChangeSign          : Sample(1),
      netChangeFractionPair  : Sample(8),
      filler6                : Sample(6),
      tradeTimestamp         : Sample(9),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeFuturesTradeCorrectionMessage(message) ==
    EncodeLongMessageHeader38(message.longMessageHeader)
        \o message.exchangeId
        \o EncodeFutureProduct9(message.futureProduct)
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.filler6
        \o message.tradeTimestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeFuturesTradeCorrectionMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader38(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET futureProduct == DecodeFutureProduct9(exchangeId.rest) IN IF ~futureProduct.ok THEN Fail ELSE
    LET volume == ReadBytes(futureProduct.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 8) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 8) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET tradeTimestamp == ReadBytes(filler6.rest, 9) IN IF ~tradeTimestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(tradeTimestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ longMessageHeader      |-> longMessageHeader.value,
         exchangeId             |-> exchangeId.value,
         futureProduct          |-> futureProduct.value,
         volume                 |-> volume.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         netChangeSign          |-> netChangeSign.value,
         netChangeFractionPair  |-> netChangeFractionPair.value,
         filler6                |-> filler6.value,
         tradeTimestamp         |-> tradeTimestamp.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroFuturesTradeCorrectionMessage ==
    [ longMessageHeader      |-> ZeroLongMessageHeader38,
      exchangeId             |-> [i \in 1 .. 1 |-> 0],
      futureProduct          |-> ZeroFutureProduct9,
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 8 |-> 0],
      netChangeSign          |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair  |-> [i \in 1 .. 8 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      tradeTimestamp         |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Futures Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesTradeCorrectionMessage ==
    { ZeroFuturesTradeCorrectionMessage }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader38 }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.futureProduct = one] : one \in CheckedFutureProduct9 }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.tradeTimestamp = one] : one \in Sample(9) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader39 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader39(message) ==
    message.messageTimestamp

DecodeLongMessageHeader39(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader39 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader39 ==
    { ZeroLongMessageHeader39 }
        \cup { [ZeroLongMessageHeader39 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Group Status Message: 20 bytes                                          *)
(***************************************************************************)

GroupStatusMessage ==
    [ longMessageHeader : LongMessageHeader39,
      exchangeId        : Sample(1),
      rootSymbolGroup   : Sample(6),
      groupStatus       : Sample(1) ]

EncodeGroupStatusMessage(message) ==
    EncodeLongMessageHeader39(message.longMessageHeader)
        \o message.exchangeId
        \o message.rootSymbolGroup
        \o message.groupStatus

DecodeGroupStatusMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader39(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbolGroup == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbolGroup.ok THEN Fail ELSE
    LET groupStatus == ReadBytes(rootSymbolGroup.rest, 1) IN IF ~groupStatus.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         exchangeId        |-> exchangeId.value,
         rootSymbolGroup   |-> rootSymbolGroup.value,
         groupStatus       |-> groupStatus.value ], groupStatus.rest)

ZeroGroupStatusMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader39,
      exchangeId        |-> [i \in 1 .. 1 |-> 0],
      rootSymbolGroup   |-> [i \in 1 .. 6 |-> 0],
      groupStatus       |-> [i \in 1 .. 1 |-> 0] ]

(* Group Status Message at zero, then each field in turn at the values it is checked at *)
CheckedGroupStatusMessage ==
    { ZeroGroupStatusMessage }
        \cup { [ZeroGroupStatusMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader39 }
        \cup { [ZeroGroupStatusMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroGroupStatusMessage EXCEPT !.rootSymbolGroup = one] : one \in Sample(6) }
        \cup { [ZeroGroupStatusMessage EXCEPT !.groupStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader40 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader40(message) ==
    message.messageTimestamp

DecodeLongMessageHeader40(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader40 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader40 ==
    { ZeroLongMessageHeader40 }
        \cup { [ZeroLongMessageHeader40 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Group Status Strategies Message: 16 bytes                               *)
(***************************************************************************)

GroupStatusStrategiesMessage ==
    [ longMessageHeader : LongMessageHeader40,
      exchangeId        : Sample(1),
      groupInstrument   : Sample(2),
      groupStatus       : Sample(1) ]

EncodeGroupStatusStrategiesMessage(message) ==
    EncodeLongMessageHeader40(message.longMessageHeader)
        \o message.exchangeId
        \o message.groupInstrument
        \o message.groupStatus

DecodeGroupStatusStrategiesMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader40(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(exchangeId.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET groupStatus == ReadBytes(groupInstrument.rest, 1) IN IF ~groupStatus.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         exchangeId        |-> exchangeId.value,
         groupInstrument   |-> groupInstrument.value,
         groupStatus       |-> groupStatus.value ], groupStatus.rest)

ZeroGroupStatusStrategiesMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader40,
      exchangeId        |-> [i \in 1 .. 1 |-> 0],
      groupInstrument   |-> [i \in 1 .. 2 |-> 0],
      groupStatus       |-> [i \in 1 .. 1 |-> 0] ]

(* Group Status Strategies Message at zero, then each field in turn at the values it is checked at *)
CheckedGroupStatusStrategiesMessage ==
    { ZeroGroupStatusStrategiesMessage }
        \cup { [ZeroGroupStatusStrategiesMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader40 }
        \cup { [ZeroGroupStatusStrategiesMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroGroupStatusStrategiesMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroGroupStatusStrategiesMessage EXCEPT !.groupStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader41 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader41(message) ==
    message.messageTimestamp

DecodeLongMessageHeader41(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader41 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader41 ==
    { ZeroLongMessageHeader41 }
        \cup { [ZeroLongMessageHeader41 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Regular Text Bulletin: 80 bytes                                         *)
(***************************************************************************)

RegularTextBulletin ==
    [ regularBulletinContents : Sample(79),
      continueMarker          : Sample(1) ]

EncodeRegularTextBulletin(message) ==
    message.regularBulletinContents
        \o message.continueMarker

DecodeRegularTextBulletin(bytes) ==
    LET regularBulletinContents == ReadBytes(bytes, 79) IN IF ~regularBulletinContents.ok THEN Fail ELSE
    LET continueMarker == ReadBytes(regularBulletinContents.rest, 1) IN IF ~continueMarker.ok THEN Fail ELSE
    Ok([ regularBulletinContents |-> regularBulletinContents.value,
         continueMarker          |-> continueMarker.value ], continueMarker.rest)

ZeroRegularTextBulletin ==
    [ regularBulletinContents |-> [i \in 1 .. 79 |-> 0],
      continueMarker          |-> [i \in 1 .. 1 |-> 0] ]

(* Regular Text Bulletin at zero, then each field in turn at the values it is checked at *)
CheckedRegularTextBulletin ==
    { ZeroRegularTextBulletin }
        \cup { [ZeroRegularTextBulletin EXCEPT !.regularBulletinContents = one] : one \in Sample(79) }
        \cup { [ZeroRegularTextBulletin EXCEPT !.continueMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Special Text Bulletin: 80 bytes                                         *)
(***************************************************************************)

SpecialTextBulletin ==
    [ symbol                  : Sample(30),
      specialBulletinContents : Sample(49),
      continueMarker          : Sample(1) ]

EncodeSpecialTextBulletin(message) ==
    message.symbol
        \o message.specialBulletinContents
        \o message.continueMarker

DecodeSpecialTextBulletin(bytes) ==
    LET symbol == ReadBytes(bytes, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET specialBulletinContents == ReadBytes(symbol.rest, 49) IN IF ~specialBulletinContents.ok THEN Fail ELSE
    LET continueMarker == ReadBytes(specialBulletinContents.rest, 1) IN IF ~continueMarker.ok THEN Fail ELSE
    Ok([ symbol                  |-> symbol.value,
         specialBulletinContents |-> specialBulletinContents.value,
         continueMarker          |-> continueMarker.value ], continueMarker.rest)

ZeroSpecialTextBulletin ==
    [ symbol                  |-> [i \in 1 .. 30 |-> 0],
      specialBulletinContents |-> [i \in 1 .. 49 |-> 0],
      continueMarker          |-> [i \in 1 .. 1 |-> 0] ]

(* Special Text Bulletin at zero, then each field in turn at the values it is checked at *)
CheckedSpecialTextBulletin ==
    { ZeroSpecialTextBulletin }
        \cup { [ZeroSpecialTextBulletin EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroSpecialTextBulletin EXCEPT !.specialBulletinContents = one] : one \in Sample(49) }
        \cup { [ZeroSpecialTextBulletin EXCEPT !.continueMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Bulletin, selected by Bulletin Type                                     *)
(***************************************************************************)

RegularTextBulletinCode == 49  \* "1"
SpecialTextBulletinCode == 50  \* "2"

Bulletin ==
    [ tag : {RegularTextBulletinCode}, body : RegularTextBulletin ]
        \cup [ tag : {SpecialTextBulletinCode}, body : SpecialTextBulletin ]

EncodeBulletin(message) ==
    CASE message.tag = RegularTextBulletinCode -> EncodeRegularTextBulletin(message.body)
      [] message.tag = SpecialTextBulletinCode -> EncodeSpecialTextBulletin(message.body)

DecodeBulletin(tag, bytes) ==
    LET read ==
            CASE tag = RegularTextBulletinCode -> DecodeRegularTextBulletin(bytes)
              [] tag = SpecialTextBulletinCode -> DecodeSpecialTextBulletin(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroBulletin == [tag |-> RegularTextBulletinCode, body |-> ZeroRegularTextBulletin]

(* Each Bulletin in turn, at the values the message it names is checked at *)
CheckedBulletin ==
    { [tag |-> RegularTextBulletinCode, body |-> one] : one \in CheckedRegularTextBulletin }
        \cup { [tag |-> SpecialTextBulletinCode, body |-> one] : one \in CheckedSpecialTextBulletin }

(***************************************************************************)
(* Bulletins Message                                                       *)
(***************************************************************************)

BulletinsMessage ==
    [ longMessageHeader : LongMessageHeader41,
      reserved          : Sample(1),
      bulletin          : Bulletin ]

EncodeBulletinsMessage(message) ==
    EncodeLongMessageHeader41(message.longMessageHeader)
        \o message.reserved
        \o EncodeUIntBE(message.bulletin.tag, 1)
        \o EncodeBulletin(message.bulletin)

DecodeBulletinsMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader41(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET reserved == ReadBytes(longMessageHeader.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    LET bulletinType == ReadUIntBE(reserved.rest, 1) IN IF ~bulletinType.ok THEN Fail ELSE
    LET bulletin == DecodeBulletin(bulletinType.value, bulletinType.rest) IN IF ~bulletin.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         reserved          |-> reserved.value,
         bulletin          |-> bulletin.value ], bulletin.rest)

ZeroBulletinsMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader41,
      reserved          |-> [i \in 1 .. 1 |-> 0],
      bulletin          |-> ZeroBulletin ]

(* Bulletins Message at zero, then each field in turn at the values it is checked at *)
CheckedBulletinsMessage ==
    { ZeroBulletinsMessage }
        \cup { [ZeroBulletinsMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader41 }
        \cup { [ZeroBulletinsMessage EXCEPT !.reserved = one] : one \in Sample(1) }
        \cup { [ZeroBulletinsMessage EXCEPT !.bulletin = one] : one \in CheckedBulletin }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader42 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader42(message) ==
    message.messageTimestamp

DecodeLongMessageHeader42(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader42 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader42 ==
    { ZeroLongMessageHeader42 }
        \cup { [ZeroLongMessageHeader42 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* End Of Sales Message: 19 bytes                                          *)
(***************************************************************************)

EndOfSalesMessage ==
    [ longMessageHeader : LongMessageHeader42,
      reserved          : Sample(1),
      time              : Sample(6) ]

EncodeEndOfSalesMessage(message) ==
    EncodeLongMessageHeader42(message.longMessageHeader)
        \o message.reserved
        \o message.time

DecodeEndOfSalesMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader42(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET reserved == ReadBytes(longMessageHeader.rest, 1) IN IF ~reserved.ok THEN Fail ELSE
    LET time == ReadBytes(reserved.rest, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         reserved          |-> reserved.value,
         time              |-> time.value ], time.rest)

ZeroEndOfSalesMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader42,
      reserved          |-> [i \in 1 .. 1 |-> 0],
      time              |-> [i \in 1 .. 6 |-> 0] ]

(* End Of Sales Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfSalesMessage ==
    { ZeroEndOfSalesMessage }
        \cup { [ZeroEndOfSalesMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader42 }
        \cup { [ZeroEndOfSalesMessage EXCEPT !.reserved = one] : one \in Sample(1) }
        \cup { [ZeroEndOfSalesMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader43 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader43(message) ==
    message.messageTimestamp

DecodeLongMessageHeader43(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader43 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader43 ==
    { ZeroLongMessageHeader43 }
        \cup { [ZeroLongMessageHeader43 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Tick Entry: 16 bytes                                                    *)
(***************************************************************************)

TickEntry ==
    [ minPriceFractionPair  : Sample(8),
      tickPriceFractionPair : Sample(8) ]

EncodeTickEntry(message) ==
    message.minPriceFractionPair
        \o message.tickPriceFractionPair

DecodeTickEntry(bytes) ==
    LET minPriceFractionPair == ReadBytes(bytes, 8) IN IF ~minPriceFractionPair.ok THEN Fail ELSE
    LET tickPriceFractionPair == ReadBytes(minPriceFractionPair.rest, 8) IN IF ~tickPriceFractionPair.ok THEN Fail ELSE
    Ok([ minPriceFractionPair  |-> minPriceFractionPair.value,
         tickPriceFractionPair |-> tickPriceFractionPair.value ], tickPriceFractionPair.rest)

ZeroTickEntry ==
    [ minPriceFractionPair  |-> [i \in 1 .. 8 |-> 0],
      tickPriceFractionPair |-> [i \in 1 .. 8 |-> 0] ]

(* Tick Entry at zero, then each field in turn at the values it is checked at *)
CheckedTickEntry ==
    { ZeroTickEntry }
        \cup { [ZeroTickEntry EXCEPT !.minPriceFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroTickEntry EXCEPT !.tickPriceFractionPair = one] : one \in Sample(8) }

(* A run of Tick Entry, written one after another *)
RECURSIVE EncodeTickEntryList(_)
EncodeTickEntryList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTickEntry(Head(messages)) \o EncodeTickEntryList(Tail(messages))

(* As many Tick Entry as the field that counts them says *)
RECURSIVE ReadTickEntryList(_, _)
ReadTickEntryList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTickEntry(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTickEntryList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Tick Entry of each kind, for the lists that carry them *)
OneTickEntry == { ZeroTickEntry }

(***************************************************************************)
(* Tick Table Message                                                      *)
(***************************************************************************)

TickTableMessage ==
    [ longMessageHeader  : LongMessageHeader43,
      exchangeId         : Sample(1),
      tickTableName      : Sample(50),
      tickTableShortName : Sample(2),
      tickEntry          : SampleLists(OneTickEntry) ]

EncodeTickTableMessage(message) ==
    EncodeLongMessageHeader43(message.longMessageHeader)
        \o message.exchangeId
        \o message.tickTableName
        \o message.tickTableShortName
        \o EncodeDigits(Len(message.tickEntry), 2)
        \o EncodeTickEntryList(message.tickEntry)

DecodeTickTableMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader43(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET tickTableName == ReadBytes(exchangeId.rest, 50) IN IF ~tickTableName.ok THEN Fail ELSE
    LET tickTableShortName == ReadBytes(tickTableName.rest, 2) IN IF ~tickTableShortName.ok THEN Fail ELSE
    LET nbEntries == ReadDigits(tickTableShortName.rest, 2) IN IF ~nbEntries.ok THEN Fail ELSE
    LET tickEntry == ReadTickEntryList(nbEntries.rest, nbEntries.value) IN IF ~tickEntry.ok THEN Fail ELSE
    Ok([ longMessageHeader  |-> longMessageHeader.value,
         exchangeId         |-> exchangeId.value,
         tickTableName      |-> tickTableName.value,
         tickTableShortName |-> tickTableShortName.value,
         tickEntry          |-> tickEntry.value ], tickEntry.rest)

ZeroTickTableMessage ==
    [ longMessageHeader  |-> ZeroLongMessageHeader43,
      exchangeId         |-> [i \in 1 .. 1 |-> 0],
      tickTableName      |-> [i \in 1 .. 50 |-> 0],
      tickTableShortName |-> [i \in 1 .. 2 |-> 0],
      tickEntry          |-> << >> ]

(* Tick Table Message at zero, then each field in turn at the values it is checked at *)
CheckedTickTableMessage ==
    { ZeroTickTableMessage }
        \cup { [ZeroTickTableMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader43 }
        \cup { [ZeroTickTableMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroTickTableMessage EXCEPT !.tickTableName = one] : one \in Sample(50) }
        \cup { [ZeroTickTableMessage EXCEPT !.tickTableShortName = one] : one \in Sample(2) }
        \cup { [ZeroTickTableMessage EXCEPT !.tickEntry = one] : one \in SampleLists(OneTickEntry) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader44 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader44(message) ==
    message.messageTimestamp

DecodeLongMessageHeader44(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader44 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader44 ==
    { ZeroLongMessageHeader44 }
        \cup { [ZeroLongMessageHeader44 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* End Of Transmission Message: 19 bytes                                   *)
(***************************************************************************)

EndOfTransmissionMessage ==
    [ longMessageHeader : LongMessageHeader44,
      exchangeId        : Sample(1),
      time              : Sample(6) ]

EncodeEndOfTransmissionMessage(message) ==
    EncodeLongMessageHeader44(message.longMessageHeader)
        \o message.exchangeId
        \o message.time

DecodeEndOfTransmissionMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader44(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET exchangeId == ReadBytes(longMessageHeader.rest, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET time == ReadBytes(exchangeId.rest, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         exchangeId        |-> exchangeId.value,
         time              |-> time.value ], time.rest)

ZeroEndOfTransmissionMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader44,
      exchangeId        |-> [i \in 1 .. 1 |-> 0],
      time              |-> [i \in 1 .. 6 |-> 0] ]

(* End Of Transmission Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTransmissionMessage ==
    { ZeroEndOfTransmissionMessage }
        \cup { [ZeroEndOfTransmissionMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader44 }
        \cup { [ZeroEndOfTransmissionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTransmissionMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Long Message Header: 12 bytes                                           *)
(***************************************************************************)

LongMessageHeader45 ==
    [ messageTimestamp : Sample(12) ]

EncodeLongMessageHeader45(message) ==
    message.messageTimestamp

DecodeLongMessageHeader45(bytes) ==
    LET messageTimestamp == ReadBytes(bytes, 12) IN IF ~messageTimestamp.ok THEN Fail ELSE
    Ok([ messageTimestamp |-> messageTimestamp.value ], messageTimestamp.rest)

ZeroLongMessageHeader45 ==
    [ messageTimestamp |-> [i \in 1 .. 12 |-> 0] ]

(* Long Message Header at zero, then each field in turn at the values it is checked at *)
CheckedLongMessageHeader45 ==
    { ZeroLongMessageHeader45 }
        \cup { [ZeroLongMessageHeader45 EXCEPT !.messageTimestamp = one] : one \in Sample(12) }

(***************************************************************************)
(* Circuit Assurance Message: 18 bytes                                     *)
(***************************************************************************)

CircuitAssuranceMessage ==
    [ longMessageHeader : LongMessageHeader45,
      time              : Sample(6) ]

EncodeCircuitAssuranceMessage(message) ==
    EncodeLongMessageHeader45(message.longMessageHeader)
        \o message.time

DecodeCircuitAssuranceMessage(bytes) ==
    LET longMessageHeader == DecodeLongMessageHeader45(bytes) IN IF ~longMessageHeader.ok THEN Fail ELSE
    LET time == ReadBytes(longMessageHeader.rest, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ longMessageHeader |-> longMessageHeader.value,
         time              |-> time.value ], time.rest)

ZeroCircuitAssuranceMessage ==
    [ longMessageHeader |-> ZeroLongMessageHeader45,
      time              |-> [i \in 1 .. 6 |-> 0] ]

(* Circuit Assurance Message at zero, then each field in turn at the values it is checked at *)
CheckedCircuitAssuranceMessage ==
    { ZeroCircuitAssuranceMessage }
        \cup { [ZeroCircuitAssuranceMessage EXCEPT !.longMessageHeader = one] : one \in CheckedLongMessageHeader45 }
        \cup { [ZeroCircuitAssuranceMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Message Body, selected by Message Type                                  *)
(***************************************************************************)

OptionTradeMessageCode == 17184  \* "C "
FutureOptionsTradeMessageCode == 17218  \* "CB"
FuturesTradeMessageCode == 17222  \* "CF"
StrategyTradeMessageCode == 17235  \* "CS"
OptionRequestForQuoteRfqMessageCode == 17440  \* "D "
FutureOptionsRequestForQuoteRfqMessageCode == 17474  \* "DB"
FuturesRequestForQuoteRfqMessageCode == 17478  \* "DF"
StrategyRequestForQuoteRfqMessageCode == 17491  \* "DS"
InstrumentScheduleNoticeOptionMessageCode == 17696  \* "E "
InstrumentScheduleNoticeFuturesOptionMessageCode == 17730  \* "EB"
InstrumentScheduleNoticeFutureMessageCode == 17734  \* "EF"
InstrumentScheduleNoticeStrategyMessageCode == 17747  \* "ES"
OptionQuoteMessageCode == 17952  \* "F "
FutureOptionsQuoteMessageCode == 17986  \* "FB"
FuturesQuoteMessageCode == 17990  \* "FF"
StrategyQuoteMessageCode == 18003  \* "FS"
OptionMarketDepthMessageCode == 18464  \* "H "
FutureOptionsMarketDepthMessageCode == 18498  \* "HB"
FuturesMarketDepthMessageCode == 18502  \* "HF"
StrategyMarketDepthMessageCode == 18515  \* "HS"
OptionTradeCancellationMessageCode == 18720  \* "I "
FutureOptionsTradeCancellationMessageCode == 18754  \* "IB"
FuturesTradeCancellationMessageCode == 18758  \* "IF"
StrategyTradeCancellationMessageCode == 18771  \* "IS"
OptionInstrumentKeysMessageCode == 18976  \* "J "
FutureOptionsInstrumentKeysMessageCode == 19010  \* "JB"
UnderlyingInstrumentKeysMessageCode == 19013  \* "JE"
FuturesInstrumentKeysMessageCode == 19014  \* "JF"
StrategyInstrumentKeysMessageCode == 19027  \* "JS"
OptionSummaryMessageCode == 20000  \* "N "
FutureOptionsSummaryMessageCode == 20034  \* "NB"
FuturesSummaryMessageCode == 20038  \* "NF"
StrategySummaryMessageCode == 20051  \* "NS"
BeginningOfOptionsSummaryMessageCode == 20768  \* "Q "
BeginningOfFutureOptionsSummaryMessageCode == 20802  \* "QB"
BeginningOfFuturesSummaryMessageCode == 20806  \* "QF"
BeginningOfStrategySummaryMessageCode == 20819  \* "QS"
FuturesTradeCorrectionMessageCode == 22598  \* "XF"
GroupStatusMessageCode == 18258  \* "GR"
GroupStatusStrategiesMessageCode == 18259  \* "GS"
BulletinsMessageCode == 19488  \* "L "
EndOfSalesMessageCode == 21280  \* "S "
TickTableMessageCode == 21588  \* "TT"
EndOfTransmissionMessageCode == 21792  \* "U "
CircuitAssuranceMessageCode == 22048  \* "V "

MessageBody ==
    [ tag : {OptionTradeMessageCode}, body : OptionTradeMessage ]
        \cup [ tag : {FutureOptionsTradeMessageCode}, body : FutureOptionsTradeMessage ]
        \cup [ tag : {FuturesTradeMessageCode}, body : FuturesTradeMessage ]
        \cup [ tag : {StrategyTradeMessageCode}, body : StrategyTradeMessage ]
        \cup [ tag : {OptionRequestForQuoteRfqMessageCode}, body : OptionRequestForQuoteRfqMessage ]
        \cup [ tag : {FutureOptionsRequestForQuoteRfqMessageCode}, body : FutureOptionsRequestForQuoteRfqMessage ]
        \cup [ tag : {FuturesRequestForQuoteRfqMessageCode}, body : FuturesRequestForQuoteRfqMessage ]
        \cup [ tag : {StrategyRequestForQuoteRfqMessageCode}, body : StrategyRequestForQuoteRfqMessage ]
        \cup [ tag : {InstrumentScheduleNoticeOptionMessageCode}, body : InstrumentScheduleNoticeOptionMessage ]
        \cup [ tag : {InstrumentScheduleNoticeFuturesOptionMessageCode}, body : InstrumentScheduleNoticeFuturesOptionMessage ]
        \cup [ tag : {InstrumentScheduleNoticeFutureMessageCode}, body : InstrumentScheduleNoticeFutureMessage ]
        \cup [ tag : {InstrumentScheduleNoticeStrategyMessageCode}, body : InstrumentScheduleNoticeStrategyMessage ]
        \cup [ tag : {OptionQuoteMessageCode}, body : OptionQuoteMessage ]
        \cup [ tag : {FutureOptionsQuoteMessageCode}, body : FutureOptionsQuoteMessage ]
        \cup [ tag : {FuturesQuoteMessageCode}, body : FuturesQuoteMessage ]
        \cup [ tag : {StrategyQuoteMessageCode}, body : StrategyQuoteMessage ]
        \cup [ tag : {OptionMarketDepthMessageCode}, body : OptionMarketDepthMessage ]
        \cup [ tag : {FutureOptionsMarketDepthMessageCode}, body : FutureOptionsMarketDepthMessage ]
        \cup [ tag : {FuturesMarketDepthMessageCode}, body : FuturesMarketDepthMessage ]
        \cup [ tag : {StrategyMarketDepthMessageCode}, body : StrategyMarketDepthMessage ]
        \cup [ tag : {OptionTradeCancellationMessageCode}, body : OptionTradeCancellationMessage ]
        \cup [ tag : {FutureOptionsTradeCancellationMessageCode}, body : FutureOptionsTradeCancellationMessage ]
        \cup [ tag : {FuturesTradeCancellationMessageCode}, body : FuturesTradeCancellationMessage ]
        \cup [ tag : {StrategyTradeCancellationMessageCode}, body : StrategyTradeCancellationMessage ]
        \cup [ tag : {OptionInstrumentKeysMessageCode}, body : OptionInstrumentKeysMessage ]
        \cup [ tag : {FutureOptionsInstrumentKeysMessageCode}, body : FutureOptionsInstrumentKeysMessage ]
        \cup [ tag : {UnderlyingInstrumentKeysMessageCode}, body : UnderlyingInstrumentKeysMessage ]
        \cup [ tag : {FuturesInstrumentKeysMessageCode}, body : FuturesInstrumentKeysMessage ]
        \cup [ tag : {StrategyInstrumentKeysMessageCode}, body : StrategyInstrumentKeysMessage ]
        \cup [ tag : {OptionSummaryMessageCode}, body : OptionSummaryMessage ]
        \cup [ tag : {FutureOptionsSummaryMessageCode}, body : FutureOptionsSummaryMessage ]
        \cup [ tag : {FuturesSummaryMessageCode}, body : FuturesSummaryMessage ]
        \cup [ tag : {StrategySummaryMessageCode}, body : StrategySummaryMessage ]
        \cup [ tag : {BeginningOfOptionsSummaryMessageCode}, body : BeginningOfOptionsSummaryMessage ]
        \cup [ tag : {BeginningOfFutureOptionsSummaryMessageCode}, body : BeginningOfFutureOptionsSummaryMessage ]
        \cup [ tag : {BeginningOfFuturesSummaryMessageCode}, body : BeginningOfFuturesSummaryMessage ]
        \cup [ tag : {BeginningOfStrategySummaryMessageCode}, body : BeginningOfStrategySummaryMessage ]
        \cup [ tag : {FuturesTradeCorrectionMessageCode}, body : FuturesTradeCorrectionMessage ]
        \cup [ tag : {GroupStatusMessageCode}, body : GroupStatusMessage ]
        \cup [ tag : {GroupStatusStrategiesMessageCode}, body : GroupStatusStrategiesMessage ]
        \cup [ tag : {BulletinsMessageCode}, body : BulletinsMessage ]
        \cup [ tag : {EndOfSalesMessageCode}, body : EndOfSalesMessage ]
        \cup [ tag : {TickTableMessageCode}, body : TickTableMessage ]
        \cup [ tag : {EndOfTransmissionMessageCode}, body : EndOfTransmissionMessage ]
        \cup [ tag : {CircuitAssuranceMessageCode}, body : CircuitAssuranceMessage ]

EncodeMessageBody(message) ==
    CASE message.tag = OptionTradeMessageCode -> EncodeOptionTradeMessage(message.body)
      [] message.tag = FutureOptionsTradeMessageCode -> EncodeFutureOptionsTradeMessage(message.body)
      [] message.tag = FuturesTradeMessageCode -> EncodeFuturesTradeMessage(message.body)
      [] message.tag = StrategyTradeMessageCode -> EncodeStrategyTradeMessage(message.body)
      [] message.tag = OptionRequestForQuoteRfqMessageCode -> EncodeOptionRequestForQuoteRfqMessage(message.body)
      [] message.tag = FutureOptionsRequestForQuoteRfqMessageCode -> EncodeFutureOptionsRequestForQuoteRfqMessage(message.body)
      [] message.tag = FuturesRequestForQuoteRfqMessageCode -> EncodeFuturesRequestForQuoteRfqMessage(message.body)
      [] message.tag = StrategyRequestForQuoteRfqMessageCode -> EncodeStrategyRequestForQuoteRfqMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeOptionMessageCode -> EncodeInstrumentScheduleNoticeOptionMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeFuturesOptionMessageCode -> EncodeInstrumentScheduleNoticeFuturesOptionMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeFutureMessageCode -> EncodeInstrumentScheduleNoticeFutureMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeStrategyMessageCode -> EncodeInstrumentScheduleNoticeStrategyMessage(message.body)
      [] message.tag = OptionQuoteMessageCode -> EncodeOptionQuoteMessage(message.body)
      [] message.tag = FutureOptionsQuoteMessageCode -> EncodeFutureOptionsQuoteMessage(message.body)
      [] message.tag = FuturesQuoteMessageCode -> EncodeFuturesQuoteMessage(message.body)
      [] message.tag = StrategyQuoteMessageCode -> EncodeStrategyQuoteMessage(message.body)
      [] message.tag = OptionMarketDepthMessageCode -> EncodeOptionMarketDepthMessage(message.body)
      [] message.tag = FutureOptionsMarketDepthMessageCode -> EncodeFutureOptionsMarketDepthMessage(message.body)
      [] message.tag = FuturesMarketDepthMessageCode -> EncodeFuturesMarketDepthMessage(message.body)
      [] message.tag = StrategyMarketDepthMessageCode -> EncodeStrategyMarketDepthMessage(message.body)
      [] message.tag = OptionTradeCancellationMessageCode -> EncodeOptionTradeCancellationMessage(message.body)
      [] message.tag = FutureOptionsTradeCancellationMessageCode -> EncodeFutureOptionsTradeCancellationMessage(message.body)
      [] message.tag = FuturesTradeCancellationMessageCode -> EncodeFuturesTradeCancellationMessage(message.body)
      [] message.tag = StrategyTradeCancellationMessageCode -> EncodeStrategyTradeCancellationMessage(message.body)
      [] message.tag = OptionInstrumentKeysMessageCode -> EncodeOptionInstrumentKeysMessage(message.body)
      [] message.tag = FutureOptionsInstrumentKeysMessageCode -> EncodeFutureOptionsInstrumentKeysMessage(message.body)
      [] message.tag = UnderlyingInstrumentKeysMessageCode -> EncodeUnderlyingInstrumentKeysMessage(message.body)
      [] message.tag = FuturesInstrumentKeysMessageCode -> EncodeFuturesInstrumentKeysMessage(message.body)
      [] message.tag = StrategyInstrumentKeysMessageCode -> EncodeStrategyInstrumentKeysMessage(message.body)
      [] message.tag = OptionSummaryMessageCode -> EncodeOptionSummaryMessage(message.body)
      [] message.tag = FutureOptionsSummaryMessageCode -> EncodeFutureOptionsSummaryMessage(message.body)
      [] message.tag = FuturesSummaryMessageCode -> EncodeFuturesSummaryMessage(message.body)
      [] message.tag = StrategySummaryMessageCode -> EncodeStrategySummaryMessage(message.body)
      [] message.tag = BeginningOfOptionsSummaryMessageCode -> EncodeBeginningOfOptionsSummaryMessage(message.body)
      [] message.tag = BeginningOfFutureOptionsSummaryMessageCode -> EncodeBeginningOfFutureOptionsSummaryMessage(message.body)
      [] message.tag = BeginningOfFuturesSummaryMessageCode -> EncodeBeginningOfFuturesSummaryMessage(message.body)
      [] message.tag = BeginningOfStrategySummaryMessageCode -> EncodeBeginningOfStrategySummaryMessage(message.body)
      [] message.tag = FuturesTradeCorrectionMessageCode -> EncodeFuturesTradeCorrectionMessage(message.body)
      [] message.tag = GroupStatusMessageCode -> EncodeGroupStatusMessage(message.body)
      [] message.tag = GroupStatusStrategiesMessageCode -> EncodeGroupStatusStrategiesMessage(message.body)
      [] message.tag = BulletinsMessageCode -> EncodeBulletinsMessage(message.body)
      [] message.tag = EndOfSalesMessageCode -> EncodeEndOfSalesMessage(message.body)
      [] message.tag = TickTableMessageCode -> EncodeTickTableMessage(message.body)
      [] message.tag = EndOfTransmissionMessageCode -> EncodeEndOfTransmissionMessage(message.body)
      [] message.tag = CircuitAssuranceMessageCode -> EncodeCircuitAssuranceMessage(message.body)

DecodeMessageBody(tag, bytes) ==
    LET read ==
            CASE tag = OptionTradeMessageCode -> DecodeOptionTradeMessage(bytes)
              [] tag = FutureOptionsTradeMessageCode -> DecodeFutureOptionsTradeMessage(bytes)
              [] tag = FuturesTradeMessageCode -> DecodeFuturesTradeMessage(bytes)
              [] tag = StrategyTradeMessageCode -> DecodeStrategyTradeMessage(bytes)
              [] tag = OptionRequestForQuoteRfqMessageCode -> DecodeOptionRequestForQuoteRfqMessage(bytes)
              [] tag = FutureOptionsRequestForQuoteRfqMessageCode -> DecodeFutureOptionsRequestForQuoteRfqMessage(bytes)
              [] tag = FuturesRequestForQuoteRfqMessageCode -> DecodeFuturesRequestForQuoteRfqMessage(bytes)
              [] tag = StrategyRequestForQuoteRfqMessageCode -> DecodeStrategyRequestForQuoteRfqMessage(bytes)
              [] tag = InstrumentScheduleNoticeOptionMessageCode -> DecodeInstrumentScheduleNoticeOptionMessage(bytes)
              [] tag = InstrumentScheduleNoticeFuturesOptionMessageCode -> DecodeInstrumentScheduleNoticeFuturesOptionMessage(bytes)
              [] tag = InstrumentScheduleNoticeFutureMessageCode -> DecodeInstrumentScheduleNoticeFutureMessage(bytes)
              [] tag = InstrumentScheduleNoticeStrategyMessageCode -> DecodeInstrumentScheduleNoticeStrategyMessage(bytes)
              [] tag = OptionQuoteMessageCode -> DecodeOptionQuoteMessage(bytes)
              [] tag = FutureOptionsQuoteMessageCode -> DecodeFutureOptionsQuoteMessage(bytes)
              [] tag = FuturesQuoteMessageCode -> DecodeFuturesQuoteMessage(bytes)
              [] tag = StrategyQuoteMessageCode -> DecodeStrategyQuoteMessage(bytes)
              [] tag = OptionMarketDepthMessageCode -> DecodeOptionMarketDepthMessage(bytes)
              [] tag = FutureOptionsMarketDepthMessageCode -> DecodeFutureOptionsMarketDepthMessage(bytes)
              [] tag = FuturesMarketDepthMessageCode -> DecodeFuturesMarketDepthMessage(bytes)
              [] tag = StrategyMarketDepthMessageCode -> DecodeStrategyMarketDepthMessage(bytes)
              [] tag = OptionTradeCancellationMessageCode -> DecodeOptionTradeCancellationMessage(bytes)
              [] tag = FutureOptionsTradeCancellationMessageCode -> DecodeFutureOptionsTradeCancellationMessage(bytes)
              [] tag = FuturesTradeCancellationMessageCode -> DecodeFuturesTradeCancellationMessage(bytes)
              [] tag = StrategyTradeCancellationMessageCode -> DecodeStrategyTradeCancellationMessage(bytes)
              [] tag = OptionInstrumentKeysMessageCode -> DecodeOptionInstrumentKeysMessage(bytes)
              [] tag = FutureOptionsInstrumentKeysMessageCode -> DecodeFutureOptionsInstrumentKeysMessage(bytes)
              [] tag = UnderlyingInstrumentKeysMessageCode -> DecodeUnderlyingInstrumentKeysMessage(bytes)
              [] tag = FuturesInstrumentKeysMessageCode -> DecodeFuturesInstrumentKeysMessage(bytes)
              [] tag = StrategyInstrumentKeysMessageCode -> DecodeStrategyInstrumentKeysMessage(bytes)
              [] tag = OptionSummaryMessageCode -> DecodeOptionSummaryMessage(bytes)
              [] tag = FutureOptionsSummaryMessageCode -> DecodeFutureOptionsSummaryMessage(bytes)
              [] tag = FuturesSummaryMessageCode -> DecodeFuturesSummaryMessage(bytes)
              [] tag = StrategySummaryMessageCode -> DecodeStrategySummaryMessage(bytes)
              [] tag = BeginningOfOptionsSummaryMessageCode -> DecodeBeginningOfOptionsSummaryMessage(bytes)
              [] tag = BeginningOfFutureOptionsSummaryMessageCode -> DecodeBeginningOfFutureOptionsSummaryMessage(bytes)
              [] tag = BeginningOfFuturesSummaryMessageCode -> DecodeBeginningOfFuturesSummaryMessage(bytes)
              [] tag = BeginningOfStrategySummaryMessageCode -> DecodeBeginningOfStrategySummaryMessage(bytes)
              [] tag = FuturesTradeCorrectionMessageCode -> DecodeFuturesTradeCorrectionMessage(bytes)
              [] tag = GroupStatusMessageCode -> DecodeGroupStatusMessage(bytes)
              [] tag = GroupStatusStrategiesMessageCode -> DecodeGroupStatusStrategiesMessage(bytes)
              [] tag = BulletinsMessageCode -> DecodeBulletinsMessage(bytes)
              [] tag = EndOfSalesMessageCode -> DecodeEndOfSalesMessage(bytes)
              [] tag = TickTableMessageCode -> DecodeTickTableMessage(bytes)
              [] tag = EndOfTransmissionMessageCode -> DecodeEndOfTransmissionMessage(bytes)
              [] tag = CircuitAssuranceMessageCode -> DecodeCircuitAssuranceMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessageBody == [tag |-> OptionTradeMessageCode, body |-> ZeroOptionTradeMessage]

(* Each Message Body in turn, at the values the message it names is checked at *)
CheckedMessageBody ==
    { [tag |-> OptionTradeMessageCode, body |-> one] : one \in CheckedOptionTradeMessage }
        \cup { [tag |-> FutureOptionsTradeMessageCode, body |-> one] : one \in CheckedFutureOptionsTradeMessage }
        \cup { [tag |-> FuturesTradeMessageCode, body |-> one] : one \in CheckedFuturesTradeMessage }
        \cup { [tag |-> StrategyTradeMessageCode, body |-> one] : one \in CheckedStrategyTradeMessage }
        \cup { [tag |-> OptionRequestForQuoteRfqMessageCode, body |-> one] : one \in CheckedOptionRequestForQuoteRfqMessage }
        \cup { [tag |-> FutureOptionsRequestForQuoteRfqMessageCode, body |-> one] : one \in CheckedFutureOptionsRequestForQuoteRfqMessage }
        \cup { [tag |-> FuturesRequestForQuoteRfqMessageCode, body |-> one] : one \in CheckedFuturesRequestForQuoteRfqMessage }
        \cup { [tag |-> StrategyRequestForQuoteRfqMessageCode, body |-> one] : one \in CheckedStrategyRequestForQuoteRfqMessage }
        \cup { [tag |-> InstrumentScheduleNoticeOptionMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeOptionMessage }
        \cup { [tag |-> InstrumentScheduleNoticeFuturesOptionMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeFuturesOptionMessage }
        \cup { [tag |-> InstrumentScheduleNoticeFutureMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeFutureMessage }
        \cup { [tag |-> InstrumentScheduleNoticeStrategyMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeStrategyMessage }
        \cup { [tag |-> OptionQuoteMessageCode, body |-> one] : one \in CheckedOptionQuoteMessage }
        \cup { [tag |-> FutureOptionsQuoteMessageCode, body |-> one] : one \in CheckedFutureOptionsQuoteMessage }
        \cup { [tag |-> FuturesQuoteMessageCode, body |-> one] : one \in CheckedFuturesQuoteMessage }
        \cup { [tag |-> StrategyQuoteMessageCode, body |-> one] : one \in CheckedStrategyQuoteMessage }
        \cup { [tag |-> OptionMarketDepthMessageCode, body |-> one] : one \in CheckedOptionMarketDepthMessage }
        \cup { [tag |-> FutureOptionsMarketDepthMessageCode, body |-> one] : one \in CheckedFutureOptionsMarketDepthMessage }
        \cup { [tag |-> FuturesMarketDepthMessageCode, body |-> one] : one \in CheckedFuturesMarketDepthMessage }
        \cup { [tag |-> StrategyMarketDepthMessageCode, body |-> one] : one \in CheckedStrategyMarketDepthMessage }
        \cup { [tag |-> OptionTradeCancellationMessageCode, body |-> one] : one \in CheckedOptionTradeCancellationMessage }
        \cup { [tag |-> FutureOptionsTradeCancellationMessageCode, body |-> one] : one \in CheckedFutureOptionsTradeCancellationMessage }
        \cup { [tag |-> FuturesTradeCancellationMessageCode, body |-> one] : one \in CheckedFuturesTradeCancellationMessage }
        \cup { [tag |-> StrategyTradeCancellationMessageCode, body |-> one] : one \in CheckedStrategyTradeCancellationMessage }
        \cup { [tag |-> OptionInstrumentKeysMessageCode, body |-> one] : one \in CheckedOptionInstrumentKeysMessage }
        \cup { [tag |-> FutureOptionsInstrumentKeysMessageCode, body |-> one] : one \in CheckedFutureOptionsInstrumentKeysMessage }
        \cup { [tag |-> UnderlyingInstrumentKeysMessageCode, body |-> one] : one \in CheckedUnderlyingInstrumentKeysMessage }
        \cup { [tag |-> FuturesInstrumentKeysMessageCode, body |-> one] : one \in CheckedFuturesInstrumentKeysMessage }
        \cup { [tag |-> StrategyInstrumentKeysMessageCode, body |-> one] : one \in CheckedStrategyInstrumentKeysMessage }
        \cup { [tag |-> OptionSummaryMessageCode, body |-> one] : one \in CheckedOptionSummaryMessage }
        \cup { [tag |-> FutureOptionsSummaryMessageCode, body |-> one] : one \in CheckedFutureOptionsSummaryMessage }
        \cup { [tag |-> FuturesSummaryMessageCode, body |-> one] : one \in CheckedFuturesSummaryMessage }
        \cup { [tag |-> StrategySummaryMessageCode, body |-> one] : one \in CheckedStrategySummaryMessage }
        \cup { [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> one] : one \in CheckedBeginningOfOptionsSummaryMessage }
        \cup { [tag |-> BeginningOfFutureOptionsSummaryMessageCode, body |-> one] : one \in CheckedBeginningOfFutureOptionsSummaryMessage }
        \cup { [tag |-> BeginningOfFuturesSummaryMessageCode, body |-> one] : one \in CheckedBeginningOfFuturesSummaryMessage }
        \cup { [tag |-> BeginningOfStrategySummaryMessageCode, body |-> one] : one \in CheckedBeginningOfStrategySummaryMessage }
        \cup { [tag |-> FuturesTradeCorrectionMessageCode, body |-> one] : one \in CheckedFuturesTradeCorrectionMessage }
        \cup { [tag |-> GroupStatusMessageCode, body |-> one] : one \in CheckedGroupStatusMessage }
        \cup { [tag |-> GroupStatusStrategiesMessageCode, body |-> one] : one \in CheckedGroupStatusStrategiesMessage }
        \cup { [tag |-> BulletinsMessageCode, body |-> one] : one \in CheckedBulletinsMessage }
        \cup { [tag |-> EndOfSalesMessageCode, body |-> one] : one \in CheckedEndOfSalesMessage }
        \cup { [tag |-> TickTableMessageCode, body |-> one] : one \in CheckedTickTableMessage }
        \cup { [tag |-> EndOfTransmissionMessageCode, body |-> one] : one \in CheckedEndOfTransmissionMessage }
        \cup { [tag |-> CircuitAssuranceMessageCode, body |-> one] : one \in CheckedCircuitAssuranceMessage }

(***************************************************************************)
(* Sola Frame                                                              *)
(***************************************************************************)

SolaFrame ==
    [ solaMessageStart : Sample(1),
      sequenceNumber   : Sample(9),
      messageBody      : MessageBody,
      solaMessageEnd   : Sample(1) ]

EncodeSolaFrame(message) ==
    message.solaMessageStart
        \o message.sequenceNumber
        \o EncodeUIntBE(message.messageBody.tag, 2)
        \o EncodeMessageBody(message.messageBody)
        \o message.solaMessageEnd

DecodeSolaFrame(bytes) ==
    LET solaMessageStart == ReadBytes(bytes, 1) IN IF ~solaMessageStart.ok THEN Fail ELSE
    LET sequenceNumber == ReadBytes(solaMessageStart.rest, 9) IN IF ~sequenceNumber.ok THEN Fail ELSE
    LET messageType == ReadUIntBE(sequenceNumber.rest, 2) IN IF ~messageType.ok THEN Fail ELSE
    LET messageBody == DecodeMessageBody(messageType.value, messageType.rest) IN IF ~messageBody.ok THEN Fail ELSE
    LET solaMessageEnd == ReadBytes(messageBody.rest, 1) IN IF ~solaMessageEnd.ok THEN Fail ELSE
    Ok([ solaMessageStart |-> solaMessageStart.value,
         sequenceNumber   |-> sequenceNumber.value,
         messageBody      |-> messageBody.value,
         solaMessageEnd   |-> solaMessageEnd.value ], solaMessageEnd.rest)

ZeroSolaFrame ==
    [ solaMessageStart |-> [i \in 1 .. 1 |-> 0],
      sequenceNumber   |-> [i \in 1 .. 9 |-> 0],
      messageBody      |-> ZeroMessageBody,
      solaMessageEnd   |-> [i \in 1 .. 1 |-> 0] ]

(* Sola Frame at zero, then each field in turn at the values it is checked at *)
CheckedSolaFrame ==
    { ZeroSolaFrame }
        \cup { [ZeroSolaFrame EXCEPT !.solaMessageStart = one] : one \in Sample(1) }
        \cup { [ZeroSolaFrame EXCEPT !.sequenceNumber = one] : one \in Sample(9) }
        \cup { [ZeroSolaFrame EXCEPT !.messageBody = one] : one \in CheckedMessageBody }
        \cup { [ZeroSolaFrame EXCEPT !.solaMessageEnd = one] : one \in Sample(1) }

(* A run of Sola Frame, written one after another *)
RECURSIVE EncodeSolaFrameList(_)
EncodeSolaFrameList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSolaFrame(Head(messages)) \o EncodeSolaFrameList(Tail(messages))

(* As many Sola Frame as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadSolaFrameAll(_)
ReadSolaFrameAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeSolaFrame(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSolaFrameAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Sola Frame of each kind, for the lists that carry them *)
OneSolaFrame ==
    { [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionTradeMessageCode, body |-> ZeroOptionTradeMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsTradeMessageCode, body |-> ZeroFutureOptionsTradeMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesTradeMessageCode, body |-> ZeroFuturesTradeMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyTradeMessageCode, body |-> ZeroStrategyTradeMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionRequestForQuoteRfqMessageCode, body |-> ZeroOptionRequestForQuoteRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsRequestForQuoteRfqMessageCode, body |-> ZeroFutureOptionsRequestForQuoteRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesRequestForQuoteRfqMessageCode, body |-> ZeroFuturesRequestForQuoteRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyRequestForQuoteRfqMessageCode, body |-> ZeroStrategyRequestForQuoteRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeOptionMessageCode, body |-> ZeroInstrumentScheduleNoticeOptionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeFuturesOptionMessageCode, body |-> ZeroInstrumentScheduleNoticeFuturesOptionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeFutureMessageCode, body |-> ZeroInstrumentScheduleNoticeFutureMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeStrategyMessageCode, body |-> ZeroInstrumentScheduleNoticeStrategyMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionQuoteMessageCode, body |-> ZeroOptionQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsQuoteMessageCode, body |-> ZeroFutureOptionsQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesQuoteMessageCode, body |-> ZeroFuturesQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyQuoteMessageCode, body |-> ZeroStrategyQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionMarketDepthMessageCode, body |-> ZeroOptionMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsMarketDepthMessageCode, body |-> ZeroFutureOptionsMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesMarketDepthMessageCode, body |-> ZeroFuturesMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyMarketDepthMessageCode, body |-> ZeroStrategyMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionTradeCancellationMessageCode, body |-> ZeroOptionTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsTradeCancellationMessageCode, body |-> ZeroFutureOptionsTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesTradeCancellationMessageCode, body |-> ZeroFuturesTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyTradeCancellationMessageCode, body |-> ZeroStrategyTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionInstrumentKeysMessageCode, body |-> ZeroOptionInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsInstrumentKeysMessageCode, body |-> ZeroFutureOptionsInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> UnderlyingInstrumentKeysMessageCode, body |-> ZeroUnderlyingInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesInstrumentKeysMessageCode, body |-> ZeroFuturesInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyInstrumentKeysMessageCode, body |-> ZeroStrategyInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionSummaryMessageCode, body |-> ZeroOptionSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsSummaryMessageCode, body |-> ZeroFutureOptionsSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesSummaryMessageCode, body |-> ZeroFuturesSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategySummaryMessageCode, body |-> ZeroStrategySummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> ZeroBeginningOfOptionsSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfFutureOptionsSummaryMessageCode, body |-> ZeroBeginningOfFutureOptionsSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfFuturesSummaryMessageCode, body |-> ZeroBeginningOfFuturesSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfStrategySummaryMessageCode, body |-> ZeroBeginningOfStrategySummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesTradeCorrectionMessageCode, body |-> ZeroFuturesTradeCorrectionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> GroupStatusMessageCode, body |-> ZeroGroupStatusMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> GroupStatusStrategiesMessageCode, body |-> ZeroGroupStatusStrategiesMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BulletinsMessageCode, body |-> ZeroBulletinsMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> EndOfSalesMessageCode, body |-> ZeroEndOfSalesMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> TickTableMessageCode, body |-> ZeroTickTableMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> EndOfTransmissionMessageCode, body |-> ZeroEndOfTransmissionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> CircuitAssuranceMessageCode, body |-> ZeroCircuitAssuranceMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ solaFrame : SampleLists(OneSolaFrame) ]

EncodePacket(message) ==
    EncodeSolaFrameList(message.solaFrame)

DecodePacket(bytes) ==
    LET solaFrame == ReadSolaFrameAll(bytes) IN IF ~solaFrame.ok THEN Fail ELSE
    Ok([ solaFrame |-> solaFrame.value ], solaFrame.rest)

ZeroPacket ==
    [ solaFrame |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.solaFrame = one] : one \in SampleLists(OneSolaFrame) }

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

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader ==
    \A message \in CheckedLongMessageHeader :
        LET read == DecodeLongMessageHeader(EncodeLongMessageHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSymbol ==
    \A message \in CheckedOptionSymbol :
        LET read == DecodeOptionSymbol(EncodeOptionSymbol(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionTradeMessage ==
    \A message \in CheckedOptionTradeMessage :
        LET read == DecodeOptionTradeMessage(EncodeOptionTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader2 ==
    \A message \in CheckedLongMessageHeader2 :
        LET read == DecodeLongMessageHeader2(EncodeLongMessageHeader2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionSymbol ==
    \A message \in CheckedFutureOptionSymbol :
        LET read == DecodeFutureOptionSymbol(EncodeFutureOptionSymbol(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsTradeMessage ==
    \A message \in CheckedFutureOptionsTradeMessage :
        LET read == DecodeFutureOptionsTradeMessage(EncodeFutureOptionsTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader3 ==
    \A message \in CheckedLongMessageHeader3 :
        LET read == DecodeLongMessageHeader3(EncodeLongMessageHeader3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct ==
    \A message \in CheckedFutureProduct :
        LET read == DecodeFutureProduct(EncodeFutureProduct(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesTradeMessage ==
    \A message \in CheckedFuturesTradeMessage :
        LET read == DecodeFuturesTradeMessage(EncodeFuturesTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader4 ==
    \A message \in CheckedLongMessageHeader4 :
        LET read == DecodeLongMessageHeader4(EncodeLongMessageHeader4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyTradeMessage ==
    \A message \in CheckedStrategyTradeMessage :
        LET read == DecodeStrategyTradeMessage(EncodeStrategyTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader5 ==
    \A message \in CheckedLongMessageHeader5 :
        LET read == DecodeLongMessageHeader5(EncodeLongMessageHeader5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSymbol2 ==
    \A message \in CheckedOptionSymbol2 :
        LET read == DecodeOptionSymbol2(EncodeOptionSymbol2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Request For Quote Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionRequestForQuoteRfqMessage ==
    \A message \in CheckedOptionRequestForQuoteRfqMessage :
        LET read == DecodeOptionRequestForQuoteRfqMessage(EncodeOptionRequestForQuoteRfqMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader6 ==
    \A message \in CheckedLongMessageHeader6 :
        LET read == DecodeLongMessageHeader6(EncodeLongMessageHeader6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionSymbol2 ==
    \A message \in CheckedFutureOptionSymbol2 :
        LET read == DecodeFutureOptionSymbol2(EncodeFutureOptionSymbol2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Request For Quote Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsRequestForQuoteRfqMessage ==
    \A message \in CheckedFutureOptionsRequestForQuoteRfqMessage :
        LET read == DecodeFutureOptionsRequestForQuoteRfqMessage(EncodeFutureOptionsRequestForQuoteRfqMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader7 ==
    \A message \in CheckedLongMessageHeader7 :
        LET read == DecodeLongMessageHeader7(EncodeLongMessageHeader7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct2 ==
    \A message \in CheckedFutureProduct2 :
        LET read == DecodeFutureProduct2(EncodeFutureProduct2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Request For Quote Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesRequestForQuoteRfqMessage ==
    \A message \in CheckedFuturesRequestForQuoteRfqMessage :
        LET read == DecodeFuturesRequestForQuoteRfqMessage(EncodeFuturesRequestForQuoteRfqMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader8 ==
    \A message \in CheckedLongMessageHeader8 :
        LET read == DecodeLongMessageHeader8(EncodeLongMessageHeader8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Request For Quote Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyRequestForQuoteRfqMessage ==
    \A message \in CheckedStrategyRequestForQuoteRfqMessage :
        LET read == DecodeStrategyRequestForQuoteRfqMessage(EncodeStrategyRequestForQuoteRfqMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader9 ==
    \A message \in CheckedLongMessageHeader9 :
        LET read == DecodeLongMessageHeader9(EncodeLongMessageHeader9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Symbol Schedule Notice decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSymbolScheduleNotice ==
    \A message \in CheckedOptionSymbolScheduleNotice :
        LET read == DecodeOptionSymbolScheduleNotice(EncodeOptionSymbolScheduleNotice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Schedule Notice Option Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentScheduleNoticeOptionMessage ==
    \A message \in CheckedInstrumentScheduleNoticeOptionMessage :
        LET read == DecodeInstrumentScheduleNoticeOptionMessage(EncodeInstrumentScheduleNoticeOptionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader10 ==
    \A message \in CheckedLongMessageHeader10 :
        LET read == DecodeLongMessageHeader10(EncodeLongMessageHeader10(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionSymbol3 ==
    \A message \in CheckedFutureOptionSymbol3 :
        LET read == DecodeFutureOptionSymbol3(EncodeFutureOptionSymbol3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Schedule Notice Futures Option Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentScheduleNoticeFuturesOptionMessage ==
    \A message \in CheckedInstrumentScheduleNoticeFuturesOptionMessage :
        LET read == DecodeInstrumentScheduleNoticeFuturesOptionMessage(EncodeInstrumentScheduleNoticeFuturesOptionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader11 ==
    \A message \in CheckedLongMessageHeader11 :
        LET read == DecodeLongMessageHeader11(EncodeLongMessageHeader11(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct3 ==
    \A message \in CheckedFutureProduct3 :
        LET read == DecodeFutureProduct3(EncodeFutureProduct3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Schedule Notice Future Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentScheduleNoticeFutureMessage ==
    \A message \in CheckedInstrumentScheduleNoticeFutureMessage :
        LET read == DecodeInstrumentScheduleNoticeFutureMessage(EncodeInstrumentScheduleNoticeFutureMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader12 ==
    \A message \in CheckedLongMessageHeader12 :
        LET read == DecodeLongMessageHeader12(EncodeLongMessageHeader12(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Schedule Notice Strategy Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentScheduleNoticeStrategyMessage ==
    \A message \in CheckedInstrumentScheduleNoticeStrategyMessage :
        LET read == DecodeInstrumentScheduleNoticeStrategyMessage(EncodeInstrumentScheduleNoticeStrategyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader13 ==
    \A message \in CheckedLongMessageHeader13 :
        LET read == DecodeLongMessageHeader13(EncodeLongMessageHeader13(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSymbol3 ==
    \A message \in CheckedOptionSymbol3 :
        LET read == DecodeOptionSymbol3(EncodeOptionSymbol3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionQuoteMessage ==
    \A message \in CheckedOptionQuoteMessage :
        LET read == DecodeOptionQuoteMessage(EncodeOptionQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader14 ==
    \A message \in CheckedLongMessageHeader14 :
        LET read == DecodeLongMessageHeader14(EncodeLongMessageHeader14(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionSymbol4 ==
    \A message \in CheckedFutureOptionSymbol4 :
        LET read == DecodeFutureOptionSymbol4(EncodeFutureOptionSymbol4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsQuoteMessage ==
    \A message \in CheckedFutureOptionsQuoteMessage :
        LET read == DecodeFutureOptionsQuoteMessage(EncodeFutureOptionsQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader15 ==
    \A message \in CheckedLongMessageHeader15 :
        LET read == DecodeLongMessageHeader15(EncodeLongMessageHeader15(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct4 ==
    \A message \in CheckedFutureProduct4 :
        LET read == DecodeFutureProduct4(EncodeFutureProduct4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesQuoteMessage ==
    \A message \in CheckedFuturesQuoteMessage :
        LET read == DecodeFuturesQuoteMessage(EncodeFuturesQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader16 ==
    \A message \in CheckedLongMessageHeader16 :
        LET read == DecodeLongMessageHeader16(EncodeLongMessageHeader16(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyQuoteMessage ==
    \A message \in CheckedStrategyQuoteMessage :
        LET read == DecodeStrategyQuoteMessage(EncodeStrategyQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader17 ==
    \A message \in CheckedLongMessageHeader17 :
        LET read == DecodeLongMessageHeader17(EncodeLongMessageHeader17(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSymbol4 ==
    \A message \in CheckedOptionSymbol4 :
        LET read == DecodeOptionSymbol4(EncodeOptionSymbol4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Depth Level decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDepthLevel ==
    \A message \in CheckedMarketDepthLevel :
        LET read == DecodeMarketDepthLevel(EncodeMarketDepthLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Market Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionMarketDepthMessage ==
    \A message \in CheckedOptionMarketDepthMessage :
        LET read == DecodeOptionMarketDepthMessage(EncodeOptionMarketDepthMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader18 ==
    \A message \in CheckedLongMessageHeader18 :
        LET read == DecodeLongMessageHeader18(EncodeLongMessageHeader18(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionSymbol5 ==
    \A message \in CheckedFutureOptionSymbol5 :
        LET read == DecodeFutureOptionSymbol5(EncodeFutureOptionSymbol5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Market Depth Level decodes back to what was encoded, and leaves nothing over *)
RoundTripMarketDepthLevel2 ==
    \A message \in CheckedMarketDepthLevel2 :
        LET read == DecodeMarketDepthLevel2(EncodeMarketDepthLevel2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Market Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsMarketDepthMessage ==
    \A message \in CheckedFutureOptionsMarketDepthMessage :
        LET read == DecodeFutureOptionsMarketDepthMessage(EncodeFutureOptionsMarketDepthMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader19 ==
    \A message \in CheckedLongMessageHeader19 :
        LET read == DecodeLongMessageHeader19(EncodeLongMessageHeader19(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct5 ==
    \A message \in CheckedFutureProduct5 :
        LET read == DecodeFutureProduct5(EncodeFutureProduct5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Market Depth Level decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesMarketDepthLevel ==
    \A message \in CheckedFuturesMarketDepthLevel :
        LET read == DecodeFuturesMarketDepthLevel(EncodeFuturesMarketDepthLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Market Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesMarketDepthMessage ==
    \A message \in CheckedFuturesMarketDepthMessage :
        LET read == DecodeFuturesMarketDepthMessage(EncodeFuturesMarketDepthMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader20 ==
    \A message \in CheckedLongMessageHeader20 :
        LET read == DecodeLongMessageHeader20(EncodeLongMessageHeader20(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Market Depth Level decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyMarketDepthLevel ==
    \A message \in CheckedStrategyMarketDepthLevel :
        LET read == DecodeStrategyMarketDepthLevel(EncodeStrategyMarketDepthLevel(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Market Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyMarketDepthMessage ==
    \A message \in CheckedStrategyMarketDepthMessage :
        LET read == DecodeStrategyMarketDepthMessage(EncodeStrategyMarketDepthMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader21 ==
    \A message \in CheckedLongMessageHeader21 :
        LET read == DecodeLongMessageHeader21(EncodeLongMessageHeader21(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSymbol5 ==
    \A message \in CheckedOptionSymbol5 :
        LET read == DecodeOptionSymbol5(EncodeOptionSymbol5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionTradeCancellationMessage ==
    \A message \in CheckedOptionTradeCancellationMessage :
        LET read == DecodeOptionTradeCancellationMessage(EncodeOptionTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader22 ==
    \A message \in CheckedLongMessageHeader22 :
        LET read == DecodeLongMessageHeader22(EncodeLongMessageHeader22(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionSymbol6 ==
    \A message \in CheckedFutureOptionSymbol6 :
        LET read == DecodeFutureOptionSymbol6(EncodeFutureOptionSymbol6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsTradeCancellationMessage ==
    \A message \in CheckedFutureOptionsTradeCancellationMessage :
        LET read == DecodeFutureOptionsTradeCancellationMessage(EncodeFutureOptionsTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader23 ==
    \A message \in CheckedLongMessageHeader23 :
        LET read == DecodeLongMessageHeader23(EncodeLongMessageHeader23(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct6 ==
    \A message \in CheckedFutureProduct6 :
        LET read == DecodeFutureProduct6(EncodeFutureProduct6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesTradeCancellationMessage ==
    \A message \in CheckedFuturesTradeCancellationMessage :
        LET read == DecodeFuturesTradeCancellationMessage(EncodeFuturesTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader24 ==
    \A message \in CheckedLongMessageHeader24 :
        LET read == DecodeLongMessageHeader24(EncodeLongMessageHeader24(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyTradeCancellationMessage ==
    \A message \in CheckedStrategyTradeCancellationMessage :
        LET read == DecodeStrategyTradeCancellationMessage(EncodeStrategyTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader25 ==
    \A message \in CheckedLongMessageHeader25 :
        LET read == DecodeLongMessageHeader25(EncodeLongMessageHeader25(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSymbol6 ==
    \A message \in CheckedOptionSymbol6 :
        LET read == DecodeOptionSymbol6(EncodeOptionSymbol6(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionInstrumentKeysMessage ==
    \A message \in CheckedOptionInstrumentKeysMessage :
        LET read == DecodeOptionInstrumentKeysMessage(EncodeOptionInstrumentKeysMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader26 ==
    \A message \in CheckedLongMessageHeader26 :
        LET read == DecodeLongMessageHeader26(EncodeLongMessageHeader26(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionSymbol7 ==
    \A message \in CheckedFutureOptionSymbol7 :
        LET read == DecodeFutureOptionSymbol7(EncodeFutureOptionSymbol7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsInstrumentKeysMessage ==
    \A message \in CheckedFutureOptionsInstrumentKeysMessage :
        LET read == DecodeFutureOptionsInstrumentKeysMessage(EncodeFutureOptionsInstrumentKeysMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader27 ==
    \A message \in CheckedLongMessageHeader27 :
        LET read == DecodeLongMessageHeader27(EncodeLongMessageHeader27(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingInstrumentKeysMessage ==
    \A message \in CheckedUnderlyingInstrumentKeysMessage :
        LET read == DecodeUnderlyingInstrumentKeysMessage(EncodeUnderlyingInstrumentKeysMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader28 ==
    \A message \in CheckedLongMessageHeader28 :
        LET read == DecodeLongMessageHeader28(EncodeLongMessageHeader28(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct7 ==
    \A message \in CheckedFutureProduct7 :
        LET read == DecodeFutureProduct7(EncodeFutureProduct7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Associated Product decodes back to what was encoded, and leaves nothing over *)
RoundTripAssociatedProduct ==
    \A message \in CheckedAssociatedProduct :
        LET read == DecodeAssociatedProduct(EncodeAssociatedProduct(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesInstrumentKeysMessage ==
    \A message \in CheckedFuturesInstrumentKeysMessage :
        LET read == DecodeFuturesInstrumentKeysMessage(EncodeFuturesInstrumentKeysMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader29 ==
    \A message \in CheckedLongMessageHeader29 :
        LET read == DecodeLongMessageHeader29(EncodeLongMessageHeader29(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Instrument Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyInstrumentLeg ==
    \A message \in CheckedStrategyInstrumentLeg :
        LET read == DecodeStrategyInstrumentLeg(EncodeStrategyInstrumentLeg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyInstrumentKeysMessage ==
    \A message \in CheckedStrategyInstrumentKeysMessage :
        LET read == DecodeStrategyInstrumentKeysMessage(EncodeStrategyInstrumentKeysMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader30 ==
    \A message \in CheckedLongMessageHeader30 :
        LET read == DecodeLongMessageHeader30(EncodeLongMessageHeader30(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSymbol7 ==
    \A message \in CheckedOptionSymbol7 :
        LET read == DecodeOptionSymbol7(EncodeOptionSymbol7(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionSummaryMessage ==
    \A message \in CheckedOptionSummaryMessage :
        LET read == DecodeOptionSummaryMessage(EncodeOptionSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader31 ==
    \A message \in CheckedLongMessageHeader31 :
        LET read == DecodeLongMessageHeader31(EncodeLongMessageHeader31(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Option Symbol decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionSymbol8 ==
    \A message \in CheckedFutureOptionSymbol8 :
        LET read == DecodeFutureOptionSymbol8(EncodeFutureOptionSymbol8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsSummaryMessage ==
    \A message \in CheckedFutureOptionsSummaryMessage :
        LET read == DecodeFutureOptionsSummaryMessage(EncodeFutureOptionsSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader32 ==
    \A message \in CheckedLongMessageHeader32 :
        LET read == DecodeLongMessageHeader32(EncodeLongMessageHeader32(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct8 ==
    \A message \in CheckedFutureProduct8 :
        LET read == DecodeFutureProduct8(EncodeFutureProduct8(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesSummaryMessage ==
    \A message \in CheckedFuturesSummaryMessage :
        LET read == DecodeFuturesSummaryMessage(EncodeFuturesSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader33 ==
    \A message \in CheckedLongMessageHeader33 :
        LET read == DecodeLongMessageHeader33(EncodeLongMessageHeader33(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategySummaryMessage ==
    \A message \in CheckedStrategySummaryMessage :
        LET read == DecodeStrategySummaryMessage(EncodeStrategySummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader34 ==
    \A message \in CheckedLongMessageHeader34 :
        LET read == DecodeLongMessageHeader34(EncodeLongMessageHeader34(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Beginning Of Options Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBeginningOfOptionsSummaryMessage ==
    \A message \in CheckedBeginningOfOptionsSummaryMessage :
        LET read == DecodeBeginningOfOptionsSummaryMessage(EncodeBeginningOfOptionsSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader35 ==
    \A message \in CheckedLongMessageHeader35 :
        LET read == DecodeLongMessageHeader35(EncodeLongMessageHeader35(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Beginning Of Future Options Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBeginningOfFutureOptionsSummaryMessage ==
    \A message \in CheckedBeginningOfFutureOptionsSummaryMessage :
        LET read == DecodeBeginningOfFutureOptionsSummaryMessage(EncodeBeginningOfFutureOptionsSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader36 ==
    \A message \in CheckedLongMessageHeader36 :
        LET read == DecodeLongMessageHeader36(EncodeLongMessageHeader36(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Beginning Of Futures Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBeginningOfFuturesSummaryMessage ==
    \A message \in CheckedBeginningOfFuturesSummaryMessage :
        LET read == DecodeBeginningOfFuturesSummaryMessage(EncodeBeginningOfFuturesSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader37 ==
    \A message \in CheckedLongMessageHeader37 :
        LET read == DecodeLongMessageHeader37(EncodeLongMessageHeader37(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Beginning Of Strategy Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBeginningOfStrategySummaryMessage ==
    \A message \in CheckedBeginningOfStrategySummaryMessage :
        LET read == DecodeBeginningOfStrategySummaryMessage(EncodeBeginningOfStrategySummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader38 ==
    \A message \in CheckedLongMessageHeader38 :
        LET read == DecodeLongMessageHeader38(EncodeLongMessageHeader38(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Product decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureProduct9 ==
    \A message \in CheckedFutureProduct9 :
        LET read == DecodeFutureProduct9(EncodeFutureProduct9(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesTradeCorrectionMessage ==
    \A message \in CheckedFuturesTradeCorrectionMessage :
        LET read == DecodeFuturesTradeCorrectionMessage(EncodeFuturesTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader39 ==
    \A message \in CheckedLongMessageHeader39 :
        LET read == DecodeLongMessageHeader39(EncodeLongMessageHeader39(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Group Status Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGroupStatusMessage ==
    \A message \in CheckedGroupStatusMessage :
        LET read == DecodeGroupStatusMessage(EncodeGroupStatusMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader40 ==
    \A message \in CheckedLongMessageHeader40 :
        LET read == DecodeLongMessageHeader40(EncodeLongMessageHeader40(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Group Status Strategies Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGroupStatusStrategiesMessage ==
    \A message \in CheckedGroupStatusStrategiesMessage :
        LET read == DecodeGroupStatusStrategiesMessage(EncodeGroupStatusStrategiesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader41 ==
    \A message \in CheckedLongMessageHeader41 :
        LET read == DecodeLongMessageHeader41(EncodeLongMessageHeader41(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Regular Text Bulletin decodes back to what was encoded, and leaves nothing over *)
RoundTripRegularTextBulletin ==
    \A message \in CheckedRegularTextBulletin :
        LET read == DecodeRegularTextBulletin(EncodeRegularTextBulletin(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Special Text Bulletin decodes back to what was encoded, and leaves nothing over *)
RoundTripSpecialTextBulletin ==
    \A message \in CheckedSpecialTextBulletin :
        LET read == DecodeSpecialTextBulletin(EncodeSpecialTextBulletin(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Bulletins Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBulletinsMessage ==
    \A message \in CheckedBulletinsMessage :
        LET read == DecodeBulletinsMessage(EncodeBulletinsMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader42 ==
    \A message \in CheckedLongMessageHeader42 :
        LET read == DecodeLongMessageHeader42(EncodeLongMessageHeader42(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Sales Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfSalesMessage ==
    \A message \in CheckedEndOfSalesMessage :
        LET read == DecodeEndOfSalesMessage(EncodeEndOfSalesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader43 ==
    \A message \in CheckedLongMessageHeader43 :
        LET read == DecodeLongMessageHeader43(EncodeLongMessageHeader43(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tick Entry decodes back to what was encoded, and leaves nothing over *)
RoundTripTickEntry ==
    \A message \in CheckedTickEntry :
        LET read == DecodeTickEntry(EncodeTickEntry(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tick Table Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTickTableMessage ==
    \A message \in CheckedTickTableMessage :
        LET read == DecodeTickTableMessage(EncodeTickTableMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader44 ==
    \A message \in CheckedLongMessageHeader44 :
        LET read == DecodeLongMessageHeader44(EncodeLongMessageHeader44(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every End Of Transmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfTransmissionMessage ==
    \A message \in CheckedEndOfTransmissionMessage :
        LET read == DecodeEndOfTransmissionMessage(EncodeEndOfTransmissionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Message Header decodes back to what was encoded, and leaves nothing over *)
RoundTripLongMessageHeader45 ==
    \A message \in CheckedLongMessageHeader45 :
        LET read == DecodeLongMessageHeader45(EncodeLongMessageHeader45(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Circuit Assurance Message decodes back to what was encoded, and leaves nothing over *)
RoundTripCircuitAssuranceMessage ==
    \A message \in CheckedCircuitAssuranceMessage :
        LET read == DecodeCircuitAssuranceMessage(EncodeCircuitAssuranceMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Sola Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripSolaFrame ==
    \A message \in CheckedSolaFrame :
        LET read == DecodeSolaFrame(EncodeSolaFrame(message))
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

(* A Bulletin is selected by the Bulletin Type it is written under *)
SelectsBulletin ==
    \A message \in CheckedBulletin :
        LET sent == EncodeBulletin(message)
            read == DecodeBulletin(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* A Message Body is selected by the Message Type it is written under *)
SelectsMessageBody ==
    \A message \in CheckedMessageBody :
        LET sent == EncodeMessageBody(message)
            read == DecodeMessageBody(message.tag, sent)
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

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader ==
    \A at \in DOMAIN LaidLongMessageHeader :
        LET laid == LaidLongMessageHeader[at]
            read == DecodeLongMessageHeader(laid.sent)
        IN  /\ EncodeLongMessageHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSymbol ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     expiryMonth             |-> Placed(7, 1),
                     filler1                 |-> Placed(8, 1),
                     strikePriceFractionPair |-> Placed(9, 8),
                     expiryYear              |-> Placed(17, 2),
                     expiryDay               |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutOptionSymbol ==
    \A at \in DOMAIN LaidOptionSymbol :
        LET laid == LaidOptionSymbol[at]
            read == DecodeOptionSymbol(laid.sent)
        IN  /\ EncodeOptionSymbol(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader[1].value,
                     exchangeId             |-> Placed(13, 1),
                     optionSymbol           |-> LaidOptionSymbol[1].value,
                     volume                 |-> Placed(34, 8),
                     tradePriceFractionPair |-> Placed(42, 8),
                     netChangeSign          |-> Placed(50, 1),
                     netChangeFractionPair  |-> Placed(51, 8),
                     filler6                |-> Placed(59, 6),
                     tradeTimestamp         |-> Placed(65, 9),
                     filler1                |-> Placed(74, 1),
                     priceIndicatorMarker   |-> Placed(75, 1),
                     tradeNumber            |-> Placed(76, 8) ],
         sent  |-> LaidLongMessageHeader[1].sent \o Placed(13, 1) \o LaidOptionSymbol[1].sent \o Placed(34, 50) ] >>

(* Option Trade Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeMessage ==
    \A at \in DOMAIN LaidOptionTradeMessage :
        LET laid == LaidOptionTradeMessage[at]
            read == DecodeOptionTradeMessage(laid.sent)
        IN  /\ EncodeOptionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader2 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader2 ==
    \A at \in DOMAIN LaidLongMessageHeader2 :
        LET laid == LaidLongMessageHeader2[at]
            read == DecodeLongMessageHeader2(laid.sent)
        IN  /\ EncodeLongMessageHeader2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionSymbol ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     symbolMonth             |-> Placed(7, 1),
                     symbolYear              |-> Placed(8, 2),
                     expiryDay               |-> Placed(10, 2),
                     callPutCode             |-> Placed(12, 1),
                     strikePriceFractionPair |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Future Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionSymbol ==
    \A at \in DOMAIN LaidFutureOptionSymbol :
        LET laid == LaidFutureOptionSymbol[at]
            read == DecodeFutureOptionSymbol(laid.sent)
        IN  /\ EncodeFutureOptionSymbol(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsTradeMessage ==
    << [ value |-> [ longMessageHeader                              |-> LaidLongMessageHeader2[1].value,
                     exchangeId                                     |-> Placed(13, 1),
                     futureOptionSymbol                             |-> LaidFutureOptionSymbol[1].value,
                     volume                                         |-> Placed(34, 8),
                     tradePriceFractionPair                         |-> Placed(42, 8),
                     priceIndicatorMarker                           |-> Placed(50, 1),
                     netChangeSign                                  |-> Placed(51, 1),
                     netChangeFutureOptionsTradeMessageFractionPair |-> Placed(52, 8),
                     filler6                                        |-> Placed(60, 6),
                     tradeTimestamp                                 |-> Placed(66, 9),
                     filler2                                        |-> Placed(75, 2),
                     tradeNumber                                    |-> Placed(77, 8) ],
         sent  |-> LaidLongMessageHeader2[1].sent \o Placed(13, 1) \o LaidFutureOptionSymbol[1].sent \o Placed(34, 51) ] >>

(* Future Options Trade Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsTradeMessage ==
    \A at \in DOMAIN LaidFutureOptionsTradeMessage :
        LET laid == LaidFutureOptionsTradeMessage[at]
            read == DecodeFutureOptionsTradeMessage(laid.sent)
        IN  /\ EncodeFutureOptionsTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader3 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader3 ==
    \A at \in DOMAIN LaidLongMessageHeader3 :
        LET laid == LaidLongMessageHeader3[at]
            read == DecodeLongMessageHeader3(laid.sent)
        IN  /\ EncodeLongMessageHeader3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct ==
    \A at \in DOMAIN LaidFutureProduct :
        LET laid == LaidFutureProduct[at]
            read == DecodeFutureProduct(laid.sent)
        IN  /\ EncodeFutureProduct(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesTradeMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader3[1].value,
                     exchangeId             |-> Placed(13, 1),
                     futureProduct          |-> LaidFutureProduct[1].value,
                     volume                 |-> Placed(25, 8),
                     tradePriceFractionPair |-> Placed(33, 8),
                     netChangeSign          |-> Placed(41, 1),
                     netChangeFractionPair  |-> Placed(42, 8),
                     filler6                |-> Placed(50, 6),
                     tradeTimestamp         |-> Placed(56, 9),
                     priceIndicatorMarker   |-> Placed(65, 1),
                     tradeNumber            |-> Placed(66, 8) ],
         sent  |-> LaidLongMessageHeader3[1].sent \o Placed(13, 1) \o LaidFutureProduct[1].sent \o Placed(25, 49) ] >>

(* Futures Trade Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesTradeMessage ==
    \A at \in DOMAIN LaidFuturesTradeMessage :
        LET laid == LaidFuturesTradeMessage[at]
            read == DecodeFuturesTradeMessage(laid.sent)
        IN  /\ EncodeFuturesTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader4 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader4 ==
    \A at \in DOMAIN LaidLongMessageHeader4 :
        LET laid == LaidLongMessageHeader4[at]
            read == DecodeLongMessageHeader4(laid.sent)
        IN  /\ EncodeLongMessageHeader4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyTradeMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader4[1].value,
                     exchangeId             |-> Placed(13, 1),
                     symbol                 |-> Placed(14, 30),
                     volume                 |-> Placed(44, 8),
                     tradePriceSign         |-> Placed(52, 1),
                     tradePriceFractionPair |-> Placed(53, 8),
                     netChangeSign          |-> Placed(61, 1),
                     netChangeFractionPair  |-> Placed(62, 8),
                     filler6                |-> Placed(70, 6),
                     tradeTimestamp         |-> Placed(76, 9),
                     priceIndicatorMarker   |-> Placed(85, 1),
                     tradeNumber            |-> Placed(86, 8) ],
         sent  |-> LaidLongMessageHeader4[1].sent \o Placed(13, 81) ] >>

(* Strategy Trade Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyTradeMessage ==
    \A at \in DOMAIN LaidStrategyTradeMessage :
        LET laid == LaidStrategyTradeMessage[at]
            read == DecodeStrategyTradeMessage(laid.sent)
        IN  /\ EncodeStrategyTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader5 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader5 ==
    \A at \in DOMAIN LaidLongMessageHeader5 :
        LET laid == LaidLongMessageHeader5[at]
            read == DecodeLongMessageHeader5(laid.sent)
        IN  /\ EncodeLongMessageHeader5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSymbol2 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     expiryMonth             |-> Placed(7, 1),
                     filler1                 |-> Placed(8, 1),
                     strikePriceFractionPair |-> Placed(9, 8),
                     expiryYear              |-> Placed(17, 2),
                     expiryDay               |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutOptionSymbol2 ==
    \A at \in DOMAIN LaidOptionSymbol2 :
        LET laid == LaidOptionSymbol2[at]
            read == DecodeOptionSymbol2(laid.sent)
        IN  /\ EncodeOptionSymbol2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Request For Quote Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionRequestForQuoteRfqMessage ==
    << [ value |-> [ longMessageHeader   |-> LaidLongMessageHeader5[1].value,
                     exchangeId          |-> Placed(13, 1),
                     optionSymbol        |-> LaidOptionSymbol2[1].value,
                     requestedSize       |-> Placed(34, 8),
                     requestedMarketSide |-> Placed(42, 1) ],
         sent  |-> LaidLongMessageHeader5[1].sent \o Placed(13, 1) \o LaidOptionSymbol2[1].sent \o Placed(34, 9) ] >>

(* Option Request For Quote Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutOptionRequestForQuoteRfqMessage ==
    \A at \in DOMAIN LaidOptionRequestForQuoteRfqMessage :
        LET laid == LaidOptionRequestForQuoteRfqMessage[at]
            read == DecodeOptionRequestForQuoteRfqMessage(laid.sent)
        IN  /\ EncodeOptionRequestForQuoteRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader6 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader6 ==
    \A at \in DOMAIN LaidLongMessageHeader6 :
        LET laid == LaidLongMessageHeader6[at]
            read == DecodeLongMessageHeader6(laid.sent)
        IN  /\ EncodeLongMessageHeader6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionSymbol2 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     symbolMonth             |-> Placed(7, 1),
                     symbolYear              |-> Placed(8, 2),
                     expiryDay               |-> Placed(10, 2),
                     callPutCode             |-> Placed(12, 1),
                     strikePriceFractionPair |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Future Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionSymbol2 ==
    \A at \in DOMAIN LaidFutureOptionSymbol2 :
        LET laid == LaidFutureOptionSymbol2[at]
            read == DecodeFutureOptionSymbol2(laid.sent)
        IN  /\ EncodeFutureOptionSymbol2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Request For Quote Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsRequestForQuoteRfqMessage ==
    << [ value |-> [ longMessageHeader   |-> LaidLongMessageHeader6[1].value,
                     exchangeId          |-> Placed(13, 1),
                     futureOptionSymbol  |-> LaidFutureOptionSymbol2[1].value,
                     requestedSize       |-> Placed(34, 8),
                     requestedMarketSide |-> Placed(42, 1) ],
         sent  |-> LaidLongMessageHeader6[1].sent \o Placed(13, 1) \o LaidFutureOptionSymbol2[1].sent \o Placed(34, 9) ] >>

(* Future Options Request For Quote Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsRequestForQuoteRfqMessage ==
    \A at \in DOMAIN LaidFutureOptionsRequestForQuoteRfqMessage :
        LET laid == LaidFutureOptionsRequestForQuoteRfqMessage[at]
            read == DecodeFutureOptionsRequestForQuoteRfqMessage(laid.sent)
        IN  /\ EncodeFutureOptionsRequestForQuoteRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader7 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader7 ==
    \A at \in DOMAIN LaidLongMessageHeader7 :
        LET laid == LaidLongMessageHeader7[at]
            read == DecodeLongMessageHeader7(laid.sent)
        IN  /\ EncodeLongMessageHeader7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct2 ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct2 ==
    \A at \in DOMAIN LaidFutureProduct2 :
        LET laid == LaidFutureProduct2[at]
            read == DecodeFutureProduct2(laid.sent)
        IN  /\ EncodeFutureProduct2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Request For Quote Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesRequestForQuoteRfqMessage ==
    << [ value |-> [ longMessageHeader   |-> LaidLongMessageHeader7[1].value,
                     exchangeId          |-> Placed(13, 1),
                     futureProduct       |-> LaidFutureProduct2[1].value,
                     requestedSize       |-> Placed(25, 8),
                     requestedMarketSide |-> Placed(33, 1) ],
         sent  |-> LaidLongMessageHeader7[1].sent \o Placed(13, 1) \o LaidFutureProduct2[1].sent \o Placed(25, 9) ] >>

(* Futures Request For Quote Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesRequestForQuoteRfqMessage ==
    \A at \in DOMAIN LaidFuturesRequestForQuoteRfqMessage :
        LET laid == LaidFuturesRequestForQuoteRfqMessage[at]
            read == DecodeFuturesRequestForQuoteRfqMessage(laid.sent)
        IN  /\ EncodeFuturesRequestForQuoteRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader8 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader8 ==
    \A at \in DOMAIN LaidLongMessageHeader8 :
        LET laid == LaidLongMessageHeader8[at]
            read == DecodeLongMessageHeader8(laid.sent)
        IN  /\ EncodeLongMessageHeader8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Request For Quote Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyRequestForQuoteRfqMessage ==
    << [ value |-> [ longMessageHeader   |-> LaidLongMessageHeader8[1].value,
                     exchangeId          |-> Placed(13, 1),
                     symbol              |-> Placed(14, 30),
                     requestedSize       |-> Placed(44, 8),
                     requestedMarketSide |-> Placed(52, 1) ],
         sent  |-> LaidLongMessageHeader8[1].sent \o Placed(13, 40) ] >>

(* Strategy Request For Quote Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyRequestForQuoteRfqMessage ==
    \A at \in DOMAIN LaidStrategyRequestForQuoteRfqMessage :
        LET laid == LaidStrategyRequestForQuoteRfqMessage[at]
            read == DecodeStrategyRequestForQuoteRfqMessage(laid.sent)
        IN  /\ EncodeStrategyRequestForQuoteRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader9 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader9 ==
    \A at \in DOMAIN LaidLongMessageHeader9 :
        LET laid == LaidLongMessageHeader9[at]
            read == DecodeLongMessageHeader9(laid.sent)
        IN  /\ EncodeLongMessageHeader9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Symbol Schedule Notice laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSymbolScheduleNotice ==
    << [ value |-> [ rootSymbol                            |-> Placed(1, 6),
                     expiryMonth                           |-> Placed(7, 1),
                     filler1                               |-> Placed(8, 1),
                     strikePriceScheduleNoticeFractionPair |-> Placed(9, 8),
                     expiryYear                            |-> Placed(17, 2),
                     expiryDay                             |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Option Symbol Schedule Notice writes every byte where the model places it, and reads it from there *)
LayoutOptionSymbolScheduleNotice ==
    \A at \in DOMAIN LaidOptionSymbolScheduleNotice :
        LET laid == LaidOptionSymbolScheduleNotice[at]
            read == DecodeOptionSymbolScheduleNotice(laid.sent)
        IN  /\ EncodeOptionSymbolScheduleNotice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Option Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeOptionMessage ==
    << [ value |-> [ longMessageHeader          |-> LaidLongMessageHeader9[1].value,
                     exchangeId                 |-> Placed(13, 1),
                     optionSymbolScheduleNotice |-> LaidOptionSymbolScheduleNotice[1].value,
                     seriesStatus               |-> Placed(34, 1),
                     scheduledStatusChangeTime  |-> Placed(35, 6) ],
         sent  |-> LaidLongMessageHeader9[1].sent \o Placed(13, 1) \o LaidOptionSymbolScheduleNotice[1].sent \o Placed(34, 7) ] >>

(* Instrument Schedule Notice Option Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeOptionMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeOptionMessage :
        LET laid == LaidInstrumentScheduleNoticeOptionMessage[at]
            read == DecodeInstrumentScheduleNoticeOptionMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeOptionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader10 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader10 ==
    \A at \in DOMAIN LaidLongMessageHeader10 :
        LET laid == LaidLongMessageHeader10[at]
            read == DecodeLongMessageHeader10(laid.sent)
        IN  /\ EncodeLongMessageHeader10(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionSymbol3 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     symbolMonth             |-> Placed(7, 1),
                     symbolYear              |-> Placed(8, 2),
                     expiryDay               |-> Placed(10, 2),
                     callPutCode             |-> Placed(12, 1),
                     strikePriceFractionPair |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Future Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionSymbol3 ==
    \A at \in DOMAIN LaidFutureOptionSymbol3 :
        LET laid == LaidFutureOptionSymbol3[at]
            read == DecodeFutureOptionSymbol3(laid.sent)
        IN  /\ EncodeFutureOptionSymbol3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Futures Option Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeFuturesOptionMessage ==
    << [ value |-> [ longMessageHeader         |-> LaidLongMessageHeader10[1].value,
                     exchangeId                |-> Placed(13, 1),
                     futureOptionSymbol        |-> LaidFutureOptionSymbol3[1].value,
                     seriesStatus              |-> Placed(34, 1),
                     scheduledStatusChangeTime |-> Placed(35, 6) ],
         sent  |-> LaidLongMessageHeader10[1].sent \o Placed(13, 1) \o LaidFutureOptionSymbol3[1].sent \o Placed(34, 7) ] >>

(* Instrument Schedule Notice Futures Option Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeFuturesOptionMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeFuturesOptionMessage :
        LET laid == LaidInstrumentScheduleNoticeFuturesOptionMessage[at]
            read == DecodeInstrumentScheduleNoticeFuturesOptionMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeFuturesOptionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader11 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader11 ==
    \A at \in DOMAIN LaidLongMessageHeader11 :
        LET laid == LaidLongMessageHeader11[at]
            read == DecodeLongMessageHeader11(laid.sent)
        IN  /\ EncodeLongMessageHeader11(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct3 ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct3 ==
    \A at \in DOMAIN LaidFutureProduct3 :
        LET laid == LaidFutureProduct3[at]
            read == DecodeFutureProduct3(laid.sent)
        IN  /\ EncodeFutureProduct3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Future Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeFutureMessage ==
    << [ value |-> [ longMessageHeader         |-> LaidLongMessageHeader11[1].value,
                     exchangeId                |-> Placed(13, 1),
                     futureProduct             |-> LaidFutureProduct3[1].value,
                     seriesStatus              |-> Placed(25, 1),
                     scheduledStatusChangeTime |-> Placed(26, 6) ],
         sent  |-> LaidLongMessageHeader11[1].sent \o Placed(13, 1) \o LaidFutureProduct3[1].sent \o Placed(25, 7) ] >>

(* Instrument Schedule Notice Future Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeFutureMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeFutureMessage :
        LET laid == LaidInstrumentScheduleNoticeFutureMessage[at]
            read == DecodeInstrumentScheduleNoticeFutureMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeFutureMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader12 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader12 ==
    \A at \in DOMAIN LaidLongMessageHeader12 :
        LET laid == LaidLongMessageHeader12[at]
            read == DecodeLongMessageHeader12(laid.sent)
        IN  /\ EncodeLongMessageHeader12(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Strategy Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeStrategyMessage ==
    << [ value |-> [ longMessageHeader         |-> LaidLongMessageHeader12[1].value,
                     exchangeId                |-> Placed(13, 1),
                     strategySymbol            |-> Placed(14, 30),
                     seriesStatus              |-> Placed(44, 1),
                     scheduledStatusChangeTime |-> Placed(45, 6) ],
         sent  |-> LaidLongMessageHeader12[1].sent \o Placed(13, 38) ] >>

(* Instrument Schedule Notice Strategy Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeStrategyMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeStrategyMessage :
        LET laid == LaidInstrumentScheduleNoticeStrategyMessage[at]
            read == DecodeInstrumentScheduleNoticeStrategyMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeStrategyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader13 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader13 ==
    \A at \in DOMAIN LaidLongMessageHeader13 :
        LET laid == LaidLongMessageHeader13[at]
            read == DecodeLongMessageHeader13(laid.sent)
        IN  /\ EncodeLongMessageHeader13(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSymbol3 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     expiryMonth             |-> Placed(7, 1),
                     filler1                 |-> Placed(8, 1),
                     strikePriceFractionPair |-> Placed(9, 8),
                     expiryYear              |-> Placed(17, 2),
                     expiryDay               |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutOptionSymbol3 ==
    \A at \in DOMAIN LaidOptionSymbol3 :
        LET laid == LaidOptionSymbol3[at]
            read == DecodeOptionSymbol3(laid.sent)
        IN  /\ EncodeOptionSymbol3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionQuoteMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader13[1].value,
                     exchangeId             |-> Placed(13, 1),
                     optionSymbol           |-> LaidOptionSymbol3[1].value,
                     bidPriceQuote          |-> Placed(34, 8),
                     bidSize                |-> Placed(42, 5),
                     askPriceQuote          |-> Placed(47, 8),
                     askSize                |-> Placed(55, 5),
                     filler1                |-> Placed(60, 1),
                     instrumentStatusMarker |-> Placed(61, 1) ],
         sent  |-> LaidLongMessageHeader13[1].sent \o Placed(13, 1) \o LaidOptionSymbol3[1].sent \o Placed(34, 28) ] >>

(* Option Quote Message writes every byte where the model places it, and reads it from there *)
LayoutOptionQuoteMessage ==
    \A at \in DOMAIN LaidOptionQuoteMessage :
        LET laid == LaidOptionQuoteMessage[at]
            read == DecodeOptionQuoteMessage(laid.sent)
        IN  /\ EncodeOptionQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader14 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader14 ==
    \A at \in DOMAIN LaidLongMessageHeader14 :
        LET laid == LaidLongMessageHeader14[at]
            read == DecodeLongMessageHeader14(laid.sent)
        IN  /\ EncodeLongMessageHeader14(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionSymbol4 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     symbolMonth             |-> Placed(7, 1),
                     symbolYear              |-> Placed(8, 2),
                     expiryDay               |-> Placed(10, 2),
                     callPutCode             |-> Placed(12, 1),
                     strikePriceFractionPair |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Future Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionSymbol4 ==
    \A at \in DOMAIN LaidFutureOptionSymbol4 :
        LET laid == LaidFutureOptionSymbol4[at]
            read == DecodeFutureOptionSymbol4(laid.sent)
        IN  /\ EncodeFutureOptionSymbol4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsQuoteMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader14[1].value,
                     exchangeId             |-> Placed(13, 1),
                     futureOptionSymbol     |-> LaidFutureOptionSymbol4[1].value,
                     bidPriceQuote          |-> Placed(34, 8),
                     bidSize                |-> Placed(42, 5),
                     askPriceQuote          |-> Placed(47, 8),
                     askSize                |-> Placed(55, 5),
                     instrumentStatusMarker |-> Placed(60, 1),
                     filler1                |-> Placed(61, 1) ],
         sent  |-> LaidLongMessageHeader14[1].sent \o Placed(13, 1) \o LaidFutureOptionSymbol4[1].sent \o Placed(34, 28) ] >>

(* Future Options Quote Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsQuoteMessage ==
    \A at \in DOMAIN LaidFutureOptionsQuoteMessage :
        LET laid == LaidFutureOptionsQuoteMessage[at]
            read == DecodeFutureOptionsQuoteMessage(laid.sent)
        IN  /\ EncodeFutureOptionsQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader15 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader15 ==
    \A at \in DOMAIN LaidLongMessageHeader15 :
        LET laid == LaidLongMessageHeader15[at]
            read == DecodeLongMessageHeader15(laid.sent)
        IN  /\ EncodeLongMessageHeader15(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct4 ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct4 ==
    \A at \in DOMAIN LaidFutureProduct4 :
        LET laid == LaidFutureProduct4[at]
            read == DecodeFutureProduct4(laid.sent)
        IN  /\ EncodeFutureProduct4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesQuoteMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader15[1].value,
                     exchangeId             |-> Placed(13, 1),
                     futureProduct          |-> LaidFutureProduct4[1].value,
                     bidPriceQuote          |-> Placed(25, 8),
                     bidSize                |-> Placed(33, 5),
                     askPriceQuote          |-> Placed(38, 8),
                     askSize                |-> Placed(46, 5),
                     instrumentStatusMarker |-> Placed(51, 1) ],
         sent  |-> LaidLongMessageHeader15[1].sent \o Placed(13, 1) \o LaidFutureProduct4[1].sent \o Placed(25, 27) ] >>

(* Futures Quote Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesQuoteMessage ==
    \A at \in DOMAIN LaidFuturesQuoteMessage :
        LET laid == LaidFuturesQuoteMessage[at]
            read == DecodeFuturesQuoteMessage(laid.sent)
        IN  /\ EncodeFuturesQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader16 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader16 ==
    \A at \in DOMAIN LaidLongMessageHeader16 :
        LET laid == LaidLongMessageHeader16[at]
            read == DecodeLongMessageHeader16(laid.sent)
        IN  /\ EncodeLongMessageHeader16(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyQuoteMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader16[1].value,
                     exchangeId             |-> Placed(13, 1),
                     symbol                 |-> Placed(14, 30),
                     bidPriceSign           |-> Placed(44, 1),
                     bidPriceQuote          |-> Placed(45, 8),
                     bidSize                |-> Placed(53, 5),
                     askPriceSign           |-> Placed(58, 1),
                     askPriceQuote          |-> Placed(59, 8),
                     askSize                |-> Placed(67, 5),
                     instrumentStatusMarker |-> Placed(72, 1) ],
         sent  |-> LaidLongMessageHeader16[1].sent \o Placed(13, 60) ] >>

(* Strategy Quote Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyQuoteMessage ==
    \A at \in DOMAIN LaidStrategyQuoteMessage :
        LET laid == LaidStrategyQuoteMessage[at]
            read == DecodeStrategyQuoteMessage(laid.sent)
        IN  /\ EncodeStrategyQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader17 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader17 ==
    \A at \in DOMAIN LaidLongMessageHeader17 :
        LET laid == LaidLongMessageHeader17[at]
            read == DecodeLongMessageHeader17(laid.sent)
        IN  /\ EncodeLongMessageHeader17(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSymbol4 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     expiryMonth             |-> Placed(7, 1),
                     filler1                 |-> Placed(8, 1),
                     strikePriceFractionPair |-> Placed(9, 8),
                     expiryYear              |-> Placed(17, 2),
                     expiryDay               |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutOptionSymbol4 ==
    \A at \in DOMAIN LaidOptionSymbol4 :
        LET laid == LaidOptionSymbol4[at]
            read == DecodeOptionSymbol4(laid.sent)
        IN  /\ EncodeOptionSymbol4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Depth Level laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDepthLevel ==
    << [ value |-> [ levelOfMarketDepth |-> Placed(1, 1),
                     bidPriceQuote      |-> Placed(2, 8),
                     bidSize            |-> Placed(10, 5),
                     numberOfBidOrders  |-> Placed(15, 2),
                     askPriceQuote      |-> Placed(17, 8),
                     askSize            |-> Placed(25, 5),
                     numberOfAskOrders  |-> Placed(30, 2) ],
         sent  |-> Placed(1, 31) ] >>

(* Market Depth Level writes every byte where the model places it, and reads it from there *)
LayoutMarketDepthLevel ==
    \A at \in DOMAIN LaidMarketDepthLevel :
        LET laid == LaidMarketDepthLevel[at]
            read == DecodeMarketDepthLevel(laid.sent)
        IN  /\ EncodeMarketDepthLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionMarketDepthMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader17[1].value,
                     exchangeId             |-> Placed(13, 1),
                     optionSymbol           |-> LaidOptionSymbol4[1].value,
                     instrumentStatusMarker |-> Placed(34, 1),
                     marketDepthLevel       |-> <<LaidMarketDepthLevel[1].value, LaidMarketDepthLevel[1].value>> ],
         sent  |-> LaidLongMessageHeader17[1].sent \o Placed(13, 1) \o LaidOptionSymbol4[1].sent \o Placed(34, 1) \o <<50>> \o LaidMarketDepthLevel[1].sent \o LaidMarketDepthLevel[1].sent ] >>

(* Option Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutOptionMarketDepthMessage ==
    \A at \in DOMAIN LaidOptionMarketDepthMessage :
        LET laid == LaidOptionMarketDepthMessage[at]
            read == DecodeOptionMarketDepthMessage(laid.sent)
        IN  /\ EncodeOptionMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader18 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader18 ==
    \A at \in DOMAIN LaidLongMessageHeader18 :
        LET laid == LaidLongMessageHeader18[at]
            read == DecodeLongMessageHeader18(laid.sent)
        IN  /\ EncodeLongMessageHeader18(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionSymbol5 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     symbolMonth             |-> Placed(7, 1),
                     symbolYear              |-> Placed(8, 2),
                     expiryDay               |-> Placed(10, 2),
                     callPutCode             |-> Placed(12, 1),
                     strikePriceFractionPair |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Future Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionSymbol5 ==
    \A at \in DOMAIN LaidFutureOptionSymbol5 :
        LET laid == LaidFutureOptionSymbol5[at]
            read == DecodeFutureOptionSymbol5(laid.sent)
        IN  /\ EncodeFutureOptionSymbol5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Market Depth Level laid out: what each field holds, and the bytes the model sends it as *)
LaidMarketDepthLevel2 ==
    << [ value |-> [ levelOfMarketDepth |-> Placed(1, 1),
                     bidPriceQuote      |-> Placed(2, 8),
                     bidSize            |-> Placed(10, 5),
                     numberOfBidOrders  |-> Placed(15, 2),
                     askPriceQuote      |-> Placed(17, 8),
                     askSize            |-> Placed(25, 5),
                     numberOfAskOrders  |-> Placed(30, 2) ],
         sent  |-> Placed(1, 31) ] >>

(* Market Depth Level writes every byte where the model places it, and reads it from there *)
LayoutMarketDepthLevel2 ==
    \A at \in DOMAIN LaidMarketDepthLevel2 :
        LET laid == LaidMarketDepthLevel2[at]
            read == DecodeMarketDepthLevel2(laid.sent)
        IN  /\ EncodeMarketDepthLevel2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsMarketDepthMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader18[1].value,
                     exchangeId             |-> Placed(13, 1),
                     futureOptionSymbol     |-> LaidFutureOptionSymbol5[1].value,
                     instrumentStatusMarker |-> Placed(34, 1),
                     marketDepthLevel       |-> <<LaidMarketDepthLevel2[1].value, LaidMarketDepthLevel2[1].value>> ],
         sent  |-> LaidLongMessageHeader18[1].sent \o Placed(13, 1) \o LaidFutureOptionSymbol5[1].sent \o Placed(34, 1) \o <<50>> \o LaidMarketDepthLevel2[1].sent \o LaidMarketDepthLevel2[1].sent ] >>

(* Future Options Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsMarketDepthMessage ==
    \A at \in DOMAIN LaidFutureOptionsMarketDepthMessage :
        LET laid == LaidFutureOptionsMarketDepthMessage[at]
            read == DecodeFutureOptionsMarketDepthMessage(laid.sent)
        IN  /\ EncodeFutureOptionsMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader19 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader19 ==
    \A at \in DOMAIN LaidLongMessageHeader19 :
        LET laid == LaidLongMessageHeader19[at]
            read == DecodeLongMessageHeader19(laid.sent)
        IN  /\ EncodeLongMessageHeader19(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct5 ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct5 ==
    \A at \in DOMAIN LaidFutureProduct5 :
        LET laid == LaidFutureProduct5[at]
            read == DecodeFutureProduct5(laid.sent)
        IN  /\ EncodeFutureProduct5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Market Depth Level laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesMarketDepthLevel ==
    << [ value |-> [ levelOfMarketDepth                     |-> Placed(1, 1),
                     bidPriceQuote                          |-> Placed(2, 8),
                     bidSize                                |-> Placed(10, 5),
                     numberOfBidOrders                      |-> Placed(15, 2),
                     askPriceFuturesDepthMarketDepthLevelHf |-> Placed(17, 8),
                     askSize                                |-> Placed(25, 5),
                     numberOfAskOrders                      |-> Placed(30, 2) ],
         sent  |-> Placed(1, 31) ] >>

(* Futures Market Depth Level writes every byte where the model places it, and reads it from there *)
LayoutFuturesMarketDepthLevel ==
    \A at \in DOMAIN LaidFuturesMarketDepthLevel :
        LET laid == LaidFuturesMarketDepthLevel[at]
            read == DecodeFuturesMarketDepthLevel(laid.sent)
        IN  /\ EncodeFuturesMarketDepthLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesMarketDepthMessage ==
    << [ value |-> [ longMessageHeader       |-> LaidLongMessageHeader19[1].value,
                     exchangeId              |-> Placed(13, 1),
                     futureProduct           |-> LaidFutureProduct5[1].value,
                     instrumentStatusMarker  |-> Placed(25, 1),
                     futuresMarketDepthLevel |-> <<LaidFuturesMarketDepthLevel[1].value, LaidFuturesMarketDepthLevel[1].value>> ],
         sent  |-> LaidLongMessageHeader19[1].sent \o Placed(13, 1) \o LaidFutureProduct5[1].sent \o Placed(25, 1) \o <<50>> \o LaidFuturesMarketDepthLevel[1].sent \o LaidFuturesMarketDepthLevel[1].sent ] >>

(* Futures Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesMarketDepthMessage ==
    \A at \in DOMAIN LaidFuturesMarketDepthMessage :
        LET laid == LaidFuturesMarketDepthMessage[at]
            read == DecodeFuturesMarketDepthMessage(laid.sent)
        IN  /\ EncodeFuturesMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader20 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader20 ==
    \A at \in DOMAIN LaidLongMessageHeader20 :
        LET laid == LaidLongMessageHeader20[at]
            read == DecodeLongMessageHeader20(laid.sent)
        IN  /\ EncodeLongMessageHeader20(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Market Depth Level laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyMarketDepthLevel ==
    << [ value |-> [ levelOfMarketDepth |-> Placed(1, 1),
                     bidPriceSign       |-> Placed(2, 1),
                     bidPriceQuote      |-> Placed(3, 8),
                     bidSize            |-> Placed(11, 5),
                     numberOfBidOrders  |-> Placed(16, 2),
                     askPriceSign       |-> Placed(18, 1),
                     askPriceQuote      |-> Placed(19, 8),
                     askSize            |-> Placed(27, 5),
                     numberOfAskOrders  |-> Placed(32, 2) ],
         sent  |-> Placed(1, 33) ] >>

(* Strategy Market Depth Level writes every byte where the model places it, and reads it from there *)
LayoutStrategyMarketDepthLevel ==
    \A at \in DOMAIN LaidStrategyMarketDepthLevel :
        LET laid == LaidStrategyMarketDepthLevel[at]
            read == DecodeStrategyMarketDepthLevel(laid.sent)
        IN  /\ EncodeStrategyMarketDepthLevel(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyMarketDepthMessage ==
    << [ value |-> [ longMessageHeader        |-> LaidLongMessageHeader20[1].value,
                     exchangeId               |-> Placed(13, 1),
                     symbol                   |-> Placed(14, 30),
                     instrumentStatusMarker   |-> Placed(44, 1),
                     strategyMarketDepthLevel |-> <<LaidStrategyMarketDepthLevel[1].value, LaidStrategyMarketDepthLevel[1].value>> ],
         sent  |-> LaidLongMessageHeader20[1].sent \o Placed(13, 32) \o <<50>> \o LaidStrategyMarketDepthLevel[1].sent \o LaidStrategyMarketDepthLevel[1].sent ] >>

(* Strategy Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyMarketDepthMessage ==
    \A at \in DOMAIN LaidStrategyMarketDepthMessage :
        LET laid == LaidStrategyMarketDepthMessage[at]
            read == DecodeStrategyMarketDepthMessage(laid.sent)
        IN  /\ EncodeStrategyMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader21 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader21 ==
    \A at \in DOMAIN LaidLongMessageHeader21 :
        LET laid == LaidLongMessageHeader21[at]
            read == DecodeLongMessageHeader21(laid.sent)
        IN  /\ EncodeLongMessageHeader21(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSymbol5 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     expiryMonth             |-> Placed(7, 1),
                     filler1                 |-> Placed(8, 1),
                     strikePriceFractionPair |-> Placed(9, 8),
                     expiryYear              |-> Placed(17, 2),
                     expiryDay               |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutOptionSymbol5 ==
    \A at \in DOMAIN LaidOptionSymbol5 :
        LET laid == LaidOptionSymbol5[at]
            read == DecodeOptionSymbol5(laid.sent)
        IN  /\ EncodeOptionSymbol5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeCancellationMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader21[1].value,
                     exchangeId             |-> Placed(13, 1),
                     optionSymbol           |-> LaidOptionSymbol5[1].value,
                     volume                 |-> Placed(34, 8),
                     tradePriceFractionPair |-> Placed(42, 8),
                     filler6                |-> Placed(50, 6),
                     tradeTimestamp         |-> Placed(56, 9),
                     filler1                |-> Placed(65, 1),
                     priceIndicatorMarker   |-> Placed(66, 1),
                     tradeNumber            |-> Placed(67, 8) ],
         sent  |-> LaidLongMessageHeader21[1].sent \o Placed(13, 1) \o LaidOptionSymbol5[1].sent \o Placed(34, 41) ] >>

(* Option Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeCancellationMessage ==
    \A at \in DOMAIN LaidOptionTradeCancellationMessage :
        LET laid == LaidOptionTradeCancellationMessage[at]
            read == DecodeOptionTradeCancellationMessage(laid.sent)
        IN  /\ EncodeOptionTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader22 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader22 ==
    \A at \in DOMAIN LaidLongMessageHeader22 :
        LET laid == LaidLongMessageHeader22[at]
            read == DecodeLongMessageHeader22(laid.sent)
        IN  /\ EncodeLongMessageHeader22(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionSymbol6 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     symbolMonth             |-> Placed(7, 1),
                     symbolYear              |-> Placed(8, 2),
                     expiryDay               |-> Placed(10, 2),
                     callPutCode             |-> Placed(12, 1),
                     strikePriceFractionPair |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Future Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionSymbol6 ==
    \A at \in DOMAIN LaidFutureOptionSymbol6 :
        LET laid == LaidFutureOptionSymbol6[at]
            read == DecodeFutureOptionSymbol6(laid.sent)
        IN  /\ EncodeFutureOptionSymbol6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsTradeCancellationMessage ==
    << [ value |-> [ longMessageHeader    |-> LaidLongMessageHeader22[1].value,
                     exchangeId           |-> Placed(13, 1),
                     futureOptionSymbol   |-> LaidFutureOptionSymbol6[1].value,
                     volume               |-> Placed(34, 8),
                     priceFractionPair    |-> Placed(42, 8),
                     priceIndicatorMarker |-> Placed(50, 1),
                     filler6              |-> Placed(51, 6),
                     tradeTimestamp       |-> Placed(57, 9),
                     filler2              |-> Placed(66, 2),
                     tradeNumber          |-> Placed(68, 8) ],
         sent  |-> LaidLongMessageHeader22[1].sent \o Placed(13, 1) \o LaidFutureOptionSymbol6[1].sent \o Placed(34, 42) ] >>

(* Future Options Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsTradeCancellationMessage ==
    \A at \in DOMAIN LaidFutureOptionsTradeCancellationMessage :
        LET laid == LaidFutureOptionsTradeCancellationMessage[at]
            read == DecodeFutureOptionsTradeCancellationMessage(laid.sent)
        IN  /\ EncodeFutureOptionsTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader23 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader23 ==
    \A at \in DOMAIN LaidLongMessageHeader23 :
        LET laid == LaidLongMessageHeader23[at]
            read == DecodeLongMessageHeader23(laid.sent)
        IN  /\ EncodeLongMessageHeader23(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct6 ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct6 ==
    \A at \in DOMAIN LaidFutureProduct6 :
        LET laid == LaidFutureProduct6[at]
            read == DecodeFutureProduct6(laid.sent)
        IN  /\ EncodeFutureProduct6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesTradeCancellationMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader23[1].value,
                     exchangeId             |-> Placed(13, 1),
                     futureProduct          |-> LaidFutureProduct6[1].value,
                     volume                 |-> Placed(25, 8),
                     tradePriceFractionPair |-> Placed(33, 8),
                     filler6                |-> Placed(41, 6),
                     tradeTimestamp         |-> Placed(47, 9),
                     priceIndicatorMarker   |-> Placed(56, 1),
                     tradeNumber            |-> Placed(57, 8) ],
         sent  |-> LaidLongMessageHeader23[1].sent \o Placed(13, 1) \o LaidFutureProduct6[1].sent \o Placed(25, 40) ] >>

(* Futures Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesTradeCancellationMessage ==
    \A at \in DOMAIN LaidFuturesTradeCancellationMessage :
        LET laid == LaidFuturesTradeCancellationMessage[at]
            read == DecodeFuturesTradeCancellationMessage(laid.sent)
        IN  /\ EncodeFuturesTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader24 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader24 ==
    \A at \in DOMAIN LaidLongMessageHeader24 :
        LET laid == LaidLongMessageHeader24[at]
            read == DecodeLongMessageHeader24(laid.sent)
        IN  /\ EncodeLongMessageHeader24(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyTradeCancellationMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader24[1].value,
                     exchangeId             |-> Placed(13, 1),
                     symbol                 |-> Placed(14, 30),
                     volume                 |-> Placed(44, 8),
                     tradePriceSign         |-> Placed(52, 1),
                     tradePriceFractionPair |-> Placed(53, 8),
                     filler6                |-> Placed(61, 6),
                     tradeTimestamp         |-> Placed(67, 9),
                     filler1                |-> Placed(76, 1),
                     tradeNumber            |-> Placed(77, 8) ],
         sent  |-> LaidLongMessageHeader24[1].sent \o Placed(13, 72) ] >>

(* Strategy Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyTradeCancellationMessage ==
    \A at \in DOMAIN LaidStrategyTradeCancellationMessage :
        LET laid == LaidStrategyTradeCancellationMessage[at]
            read == DecodeStrategyTradeCancellationMessage(laid.sent)
        IN  /\ EncodeStrategyTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader25 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader25 ==
    \A at \in DOMAIN LaidLongMessageHeader25 :
        LET laid == LaidLongMessageHeader25[at]
            read == DecodeLongMessageHeader25(laid.sent)
        IN  /\ EncodeLongMessageHeader25(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSymbol6 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     expiryMonth             |-> Placed(7, 1),
                     filler1                 |-> Placed(8, 1),
                     strikePriceFractionPair |-> Placed(9, 8),
                     expiryYear              |-> Placed(17, 2),
                     expiryDay               |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutOptionSymbol6 ==
    \A at \in DOMAIN LaidOptionSymbol6 :
        LET laid == LaidOptionSymbol6[at]
            read == DecodeOptionSymbol6(laid.sent)
        IN  /\ EncodeOptionSymbol6(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionInstrumentKeysMessage ==
    << [ value |-> [ longMessageHeader                 |-> LaidLongMessageHeader25[1].value,
                     exchangeId                        |-> Placed(13, 1),
                     optionSymbol                      |-> LaidOptionSymbol6[1].value,
                     strikePriceCurrency               |-> Placed(34, 3),
                     maximumNumberOfContractsPerOrder  |-> Placed(37, 6),
                     minimumNumberOfContractsPerOrder  |-> Placed(43, 6),
                     maximumThresholdPriceFractionPair |-> Placed(49, 8),
                     minimumThresholdPriceFractionPair |-> Placed(57, 8),
                     tickIncrement                     |-> Placed(65, 8),
                     optionType                        |-> Placed(73, 1),
                     marketFlowIndicator               |-> Placed(74, 2),
                     groupInstrument                   |-> Placed(76, 2),
                     instrument                        |-> Placed(78, 4),
                     instrumentExternalCode            |-> Placed(82, 30),
                     optionMarker                      |-> Placed(112, 2),
                     underlyingSymbolRoot              |-> Placed(114, 12),
                     contractSize                      |-> Placed(126, 8),
                     tickValueFractionPair             |-> Placed(134, 8),
                     currency                          |-> Placed(142, 3),
                     deliveryType                      |-> Placed(145, 1) ],
         sent  |-> LaidLongMessageHeader25[1].sent \o Placed(13, 1) \o LaidOptionSymbol6[1].sent \o Placed(34, 112) ] >>

(* Option Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutOptionInstrumentKeysMessage ==
    \A at \in DOMAIN LaidOptionInstrumentKeysMessage :
        LET laid == LaidOptionInstrumentKeysMessage[at]
            read == DecodeOptionInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeOptionInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader26 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader26 ==
    \A at \in DOMAIN LaidLongMessageHeader26 :
        LET laid == LaidLongMessageHeader26[at]
            read == DecodeLongMessageHeader26(laid.sent)
        IN  /\ EncodeLongMessageHeader26(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionSymbol7 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     symbolMonth             |-> Placed(7, 1),
                     symbolYear              |-> Placed(8, 2),
                     expiryDay               |-> Placed(10, 2),
                     callPutCode             |-> Placed(12, 1),
                     strikePriceFractionPair |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Future Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionSymbol7 ==
    \A at \in DOMAIN LaidFutureOptionSymbol7 :
        LET laid == LaidFutureOptionSymbol7[at]
            read == DecodeFutureOptionSymbol7(laid.sent)
        IN  /\ EncodeFutureOptionSymbol7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsInstrumentKeysMessage ==
    << [ value |-> [ longMessageHeader                 |-> LaidLongMessageHeader26[1].value,
                     exchangeId                        |-> Placed(13, 1),
                     futureOptionSymbol                |-> LaidFutureOptionSymbol7[1].value,
                     expiryDate                        |-> Placed(34, 6),
                     strikePriceCurrency               |-> Placed(40, 3),
                     maximumNumberOfContractsPerOrder  |-> Placed(43, 6),
                     minimumNumberOfContractsPerOrder  |-> Placed(49, 6),
                     maximumThresholdPriceFractionPair |-> Placed(55, 8),
                     minimumThresholdPriceFractionPair |-> Placed(63, 8),
                     tickIncrement                     |-> Placed(71, 8),
                     marketFlowIndicator               |-> Placed(79, 2),
                     groupInstrument                   |-> Placed(81, 2),
                     instrument                        |-> Placed(83, 4),
                     instrumentExternalCode            |-> Placed(87, 30),
                     contractSize                      |-> Placed(117, 8),
                     tickValueFractionPair             |-> Placed(125, 8),
                     currency                          |-> Placed(133, 3),
                     deliveryType                      |-> Placed(136, 1),
                     underlyingRootSymbol              |-> Placed(137, 6),
                     underlyingSymbolMonth             |-> Placed(143, 1),
                     underlyingSymbolYear              |-> Placed(144, 2) ],
         sent  |-> LaidLongMessageHeader26[1].sent \o Placed(13, 1) \o LaidFutureOptionSymbol7[1].sent \o Placed(34, 112) ] >>

(* Future Options Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsInstrumentKeysMessage ==
    \A at \in DOMAIN LaidFutureOptionsInstrumentKeysMessage :
        LET laid == LaidFutureOptionsInstrumentKeysMessage[at]
            read == DecodeFutureOptionsInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeFutureOptionsInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader27 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader27 ==
    \A at \in DOMAIN LaidLongMessageHeader27 :
        LET laid == LaidLongMessageHeader27[at]
            read == DecodeLongMessageHeader27(laid.sent)
        IN  /\ EncodeLongMessageHeader27(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingInstrumentKeysMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader27[1].value,
                     exchangeId             |-> Placed(13, 1),
                     groupInstrument        |-> Placed(14, 2),
                     instrument             |-> Placed(16, 4),
                     instrumentExternalCode |-> Placed(20, 30) ],
         sent  |-> LaidLongMessageHeader27[1].sent \o Placed(13, 37) ] >>

(* Underlying Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingInstrumentKeysMessage ==
    \A at \in DOMAIN LaidUnderlyingInstrumentKeysMessage :
        LET laid == LaidUnderlyingInstrumentKeysMessage[at]
            read == DecodeUnderlyingInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeUnderlyingInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader28 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader28 ==
    \A at \in DOMAIN LaidLongMessageHeader28 :
        LET laid == LaidLongMessageHeader28[at]
            read == DecodeLongMessageHeader28(laid.sent)
        IN  /\ EncodeLongMessageHeader28(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct7 ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct7 ==
    \A at \in DOMAIN LaidFutureProduct7 :
        LET laid == LaidFutureProduct7[at]
            read == DecodeFutureProduct7(laid.sent)
        IN  /\ EncodeFutureProduct7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Associated Product laid out: what each field holds, and the bytes the model sends it as *)
LaidAssociatedProduct ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Associated Product writes every byte where the model places it, and reads it from there *)
LayoutAssociatedProduct ==
    \A at \in DOMAIN LaidAssociatedProduct :
        LET laid == LaidAssociatedProduct[at]
            read == DecodeAssociatedProduct(laid.sent)
        IN  /\ EncodeAssociatedProduct(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesInstrumentKeysMessage ==
    << [ value |-> [ longMessageHeader                        |-> LaidLongMessageHeader28[1].value,
                     exchangeId                               |-> Placed(13, 1),
                     futureProduct                            |-> LaidFutureProduct7[1].value,
                     expiryDate                               |-> Placed(25, 6),
                     maximumNumberOfContractsPerOrder         |-> Placed(31, 6),
                     minimumNumberOfContractsPerOrder         |-> Placed(37, 6),
                     maximumThresholdPriceFuturesFractionPair |-> Placed(43, 8),
                     minimumThresholdPriceFuturesFractionPair |-> Placed(51, 8),
                     tickIncrement                            |-> Placed(59, 8),
                     marketFlowIndicator                      |-> Placed(67, 2),
                     groupInstrument                          |-> Placed(69, 2),
                     instrument                               |-> Placed(71, 4),
                     instrumentExternalCode                   |-> Placed(75, 30),
                     contractSize                             |-> Placed(105, 8),
                     tickValueFractionPair                    |-> Placed(113, 8),
                     currency                                 |-> Placed(121, 3),
                     underlyingSymbol                         |-> Placed(124, 12),
                     deliveryType                             |-> Placed(136, 1),
                     associatedProduct                        |-> LaidAssociatedProduct[1].value ],
         sent  |-> LaidLongMessageHeader28[1].sent \o Placed(13, 1) \o LaidFutureProduct7[1].sent \o Placed(25, 112) \o LaidAssociatedProduct[1].sent ] >>

(* Futures Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesInstrumentKeysMessage ==
    \A at \in DOMAIN LaidFuturesInstrumentKeysMessage :
        LET laid == LaidFuturesInstrumentKeysMessage[at]
            read == DecodeFuturesInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeFuturesInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader29 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader29 ==
    \A at \in DOMAIN LaidLongMessageHeader29 :
        LET laid == LaidLongMessageHeader29[at]
            read == DecodeLongMessageHeader29(laid.sent)
        IN  /\ EncodeLongMessageHeader29(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Instrument Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyInstrumentLeg ==
    << [ value |-> [ legRatioSign |-> Placed(1, 1),
                     legRatio     |-> Placed(2, 4),
                     legSymbol    |-> Placed(6, 30) ],
         sent  |-> Placed(1, 35) ] >>

(* Strategy Instrument Leg writes every byte where the model places it, and reads it from there *)
LayoutStrategyInstrumentLeg ==
    \A at \in DOMAIN LaidStrategyInstrumentLeg :
        LET laid == LaidStrategyInstrumentLeg[at]
            read == DecodeStrategyInstrumentLeg(laid.sent)
        IN  /\ EncodeStrategyInstrumentLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyInstrumentKeysMessage ==
    << [ value |-> [ longMessageHeader                 |-> LaidLongMessageHeader29[1].value,
                     exchangeId                        |-> Placed(13, 1),
                     strategySymbol                    |-> Placed(14, 30),
                     expiryYear                        |-> Placed(44, 2),
                     expiryMonthStrategy               |-> Placed(46, 1),
                     expiryDay                         |-> Placed(47, 2),
                     maximumNumberOfContractsPerOrder  |-> Placed(49, 6),
                     minimumNumberOfContractsPerOrder  |-> Placed(55, 6),
                     maximumThresholdPriceFractionPair |-> Placed(61, 8),
                     minimumThresholdPriceFractionPair |-> Placed(69, 8),
                     tickIncrement                     |-> Placed(77, 8),
                     marketFlowIndicator               |-> Placed(85, 2),
                     groupInstrument                   |-> Placed(87, 2),
                     instrument                        |-> Placed(89, 4),
                     instrumentExternalCode            |-> Placed(93, 30),
                     strategyAllowImplied              |-> Placed(123, 1),
                     strategyCode                      |-> Placed(124, 2),
                     strategyInstrumentLeg             |-> <<LaidStrategyInstrumentLeg[1].value, LaidStrategyInstrumentLeg[1].value>> ],
         sent  |-> LaidLongMessageHeader29[1].sent \o Placed(13, 113) \o <<48, 50>> \o LaidStrategyInstrumentLeg[1].sent \o LaidStrategyInstrumentLeg[1].sent ] >>

(* Strategy Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyInstrumentKeysMessage ==
    \A at \in DOMAIN LaidStrategyInstrumentKeysMessage :
        LET laid == LaidStrategyInstrumentKeysMessage[at]
            read == DecodeStrategyInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeStrategyInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader30 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader30 ==
    \A at \in DOMAIN LaidLongMessageHeader30 :
        LET laid == LaidLongMessageHeader30[at]
            read == DecodeLongMessageHeader30(laid.sent)
        IN  /\ EncodeLongMessageHeader30(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSymbol7 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     expiryMonth             |-> Placed(7, 1),
                     filler1                 |-> Placed(8, 1),
                     strikePriceFractionPair |-> Placed(9, 8),
                     expiryYear              |-> Placed(17, 2),
                     expiryDay               |-> Placed(19, 2) ],
         sent  |-> Placed(1, 20) ] >>

(* Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutOptionSymbol7 ==
    \A at \in DOMAIN LaidOptionSymbol7 :
        LET laid == LaidOptionSymbol7[at]
            read == DecodeOptionSymbol7(laid.sent)
        IN  /\ EncodeOptionSymbol7(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSummaryMessage ==
    << [ value |-> [ longMessageHeader                   |-> LaidLongMessageHeader30[1].value,
                     exchangeId                          |-> Placed(13, 1),
                     optionSymbol                        |-> LaidOptionSymbol7[1].value,
                     bidPriceSummaryFractionPair         |-> Placed(34, 8),
                     bidSize                             |-> Placed(42, 5),
                     askPriceSummaryFractionPair         |-> Placed(47, 8),
                     askSize                             |-> Placed(55, 5),
                     lastPriceFractionPair               |-> Placed(60, 8),
                     openInterest                        |-> Placed(68, 7),
                     openInterestDate                    |-> Placed(75, 6),
                     tick                                |-> Placed(81, 1),
                     volume                              |-> Placed(82, 8),
                     netChangeSign                       |-> Placed(90, 1),
                     netChangeFractionPair               |-> Placed(91, 8),
                     openPriceFractionPair               |-> Placed(99, 8),
                     highPriceFractionPair               |-> Placed(107, 8),
                     lowPriceFractionPair                |-> Placed(115, 8),
                     optionMarker                        |-> Placed(123, 2),
                     settlementPriceFractionPair         |-> Placed(125, 8),
                     previousSettlementPriceFractionPair |-> Placed(133, 8),
                     reason                              |-> Placed(141, 1) ],
         sent  |-> LaidLongMessageHeader30[1].sent \o Placed(13, 1) \o LaidOptionSymbol7[1].sent \o Placed(34, 108) ] >>

(* Option Summary Message writes every byte where the model places it, and reads it from there *)
LayoutOptionSummaryMessage ==
    \A at \in DOMAIN LaidOptionSummaryMessage :
        LET laid == LaidOptionSummaryMessage[at]
            read == DecodeOptionSummaryMessage(laid.sent)
        IN  /\ EncodeOptionSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader31 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader31 ==
    \A at \in DOMAIN LaidLongMessageHeader31 :
        LET laid == LaidLongMessageHeader31[at]
            read == DecodeLongMessageHeader31(laid.sent)
        IN  /\ EncodeLongMessageHeader31(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Option Symbol laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionSymbol8 ==
    << [ value |-> [ rootSymbol              |-> Placed(1, 6),
                     symbolMonth             |-> Placed(7, 1),
                     symbolYear              |-> Placed(8, 2),
                     expiryDay               |-> Placed(10, 2),
                     callPutCode             |-> Placed(12, 1),
                     strikePriceFractionPair |-> Placed(13, 8) ],
         sent  |-> Placed(1, 20) ] >>

(* Future Option Symbol writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionSymbol8 ==
    \A at \in DOMAIN LaidFutureOptionSymbol8 :
        LET laid == LaidFutureOptionSymbol8[at]
            read == DecodeFutureOptionSymbol8(laid.sent)
        IN  /\ EncodeFutureOptionSymbol8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsSummaryMessage ==
    << [ value |-> [ longMessageHeader                                      |-> LaidLongMessageHeader31[1].value,
                     exchangeId                                             |-> Placed(13, 1),
                     futureOptionSymbol                                     |-> LaidFutureOptionSymbol8[1].value,
                     bidPriceSummaryFractionPair                            |-> Placed(34, 8),
                     bidSize                                                |-> Placed(42, 5),
                     askPriceSummaryFractionPair                            |-> Placed(47, 8),
                     askSize                                                |-> Placed(55, 5),
                     lastPriceFractionPair                                  |-> Placed(60, 8),
                     openInterest                                           |-> Placed(68, 7),
                     openInterestDate                                       |-> Placed(75, 6),
                     tick                                                   |-> Placed(81, 1),
                     volume                                                 |-> Placed(82, 8),
                     netChangeSign                                          |-> Placed(90, 1),
                     netChangeFractionPair                                  |-> Placed(91, 8),
                     openingPriceFractionPair                               |-> Placed(99, 8),
                     highPriceFractionPair                                  |-> Placed(107, 8),
                     lowPriceFractionPair                                   |-> Placed(115, 8),
                     filler2                                                |-> Placed(123, 2),
                     settlementPriceFutureOptionsSummaryMessageFractionPair |-> Placed(125, 8),
                     previousSettlementPriceFractionPair                    |-> Placed(133, 8),
                     reason                                                 |-> Placed(141, 1) ],
         sent  |-> LaidLongMessageHeader31[1].sent \o Placed(13, 1) \o LaidFutureOptionSymbol8[1].sent \o Placed(34, 108) ] >>

(* Future Options Summary Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsSummaryMessage ==
    \A at \in DOMAIN LaidFutureOptionsSummaryMessage :
        LET laid == LaidFutureOptionsSummaryMessage[at]
            read == DecodeFutureOptionsSummaryMessage(laid.sent)
        IN  /\ EncodeFutureOptionsSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader32 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader32 ==
    \A at \in DOMAIN LaidLongMessageHeader32 :
        LET laid == LaidLongMessageHeader32[at]
            read == DecodeLongMessageHeader32(laid.sent)
        IN  /\ EncodeLongMessageHeader32(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct8 ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct8 ==
    \A at \in DOMAIN LaidFutureProduct8 :
        LET laid == LaidFutureProduct8[at]
            read == DecodeFutureProduct8(laid.sent)
        IN  /\ EncodeFutureProduct8(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesSummaryMessage ==
    << [ value |-> [ longMessageHeader                                      |-> LaidLongMessageHeader32[1].value,
                     exchangeId                                             |-> Placed(13, 1),
                     futureProduct                                          |-> LaidFutureProduct8[1].value,
                     bidPriceSummaryFractionPair                            |-> Placed(25, 8),
                     bidSize                                                |-> Placed(33, 5),
                     askPriceSummaryFractionPair                            |-> Placed(38, 8),
                     askSize                                                |-> Placed(46, 5),
                     lastPriceFractionPair                                  |-> Placed(51, 8),
                     openPriceFractionPair                                  |-> Placed(59, 8),
                     highPriceFractionPair                                  |-> Placed(67, 8),
                     lowPriceFractionPair                                   |-> Placed(75, 8),
                     settlementPriceFutureOptionsSummaryMessageFractionPair |-> Placed(83, 8),
                     netChangeSign                                          |-> Placed(91, 1),
                     netChangeFractionPair                                  |-> Placed(92, 8),
                     volume                                                 |-> Placed(100, 8),
                     previousSettlementFractionPair                         |-> Placed(108, 8),
                     openInterest                                           |-> Placed(116, 7),
                     openInterestDate                                       |-> Placed(123, 6),
                     reason                                                 |-> Placed(129, 1),
                     externalPriceAtSourceFractionPair                      |-> Placed(130, 8) ],
         sent  |-> LaidLongMessageHeader32[1].sent \o Placed(13, 1) \o LaidFutureProduct8[1].sent \o Placed(25, 113) ] >>

(* Futures Summary Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesSummaryMessage ==
    \A at \in DOMAIN LaidFuturesSummaryMessage :
        LET laid == LaidFuturesSummaryMessage[at]
            read == DecodeFuturesSummaryMessage(laid.sent)
        IN  /\ EncodeFuturesSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader33 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader33 ==
    \A at \in DOMAIN LaidLongMessageHeader33 :
        LET laid == LaidLongMessageHeader33[at]
            read == DecodeLongMessageHeader33(laid.sent)
        IN  /\ EncodeLongMessageHeader33(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategySummaryMessage ==
    << [ value |-> [ longMessageHeader           |-> LaidLongMessageHeader33[1].value,
                     exchangeId                  |-> Placed(13, 1),
                     strategySymbol              |-> Placed(14, 30),
                     bidPriceSign                |-> Placed(44, 1),
                     bidPriceSummaryFractionPair |-> Placed(45, 8),
                     bidSize                     |-> Placed(53, 5),
                     askPriceSign                |-> Placed(58, 1),
                     askPriceSummaryFractionPair |-> Placed(59, 8),
                     askSize                     |-> Placed(67, 5),
                     lastPriceSign               |-> Placed(72, 1),
                     lastPriceFractionPair       |-> Placed(73, 8),
                     openPriceSign               |-> Placed(81, 1),
                     openPriceFractionPair       |-> Placed(82, 8),
                     highPriceSign               |-> Placed(90, 1),
                     highPriceFractionPair       |-> Placed(91, 8),
                     lowPriceSign                |-> Placed(99, 1),
                     lowPriceFractionPair        |-> Placed(100, 8),
                     netChangeSign               |-> Placed(108, 1),
                     netChangeFractionPair       |-> Placed(109, 8),
                     volume                      |-> Placed(117, 8),
                     reason                      |-> Placed(125, 1) ],
         sent  |-> LaidLongMessageHeader33[1].sent \o Placed(13, 113) ] >>

(* Strategy Summary Message writes every byte where the model places it, and reads it from there *)
LayoutStrategySummaryMessage ==
    \A at \in DOMAIN LaidStrategySummaryMessage :
        LET laid == LaidStrategySummaryMessage[at]
            read == DecodeStrategySummaryMessage(laid.sent)
        IN  /\ EncodeStrategySummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader34 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader34 ==
    \A at \in DOMAIN LaidLongMessageHeader34 :
        LET laid == LaidLongMessageHeader34[at]
            read == DecodeLongMessageHeader34(laid.sent)
        IN  /\ EncodeLongMessageHeader34(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Options Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfOptionsSummaryMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader34[1].value,
                     exchangeId        |-> Placed(13, 1) ],
         sent  |-> LaidLongMessageHeader34[1].sent \o Placed(13, 1) ] >>

(* Beginning Of Options Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfOptionsSummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfOptionsSummaryMessage :
        LET laid == LaidBeginningOfOptionsSummaryMessage[at]
            read == DecodeBeginningOfOptionsSummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfOptionsSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader35 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader35 ==
    \A at \in DOMAIN LaidLongMessageHeader35 :
        LET laid == LaidLongMessageHeader35[at]
            read == DecodeLongMessageHeader35(laid.sent)
        IN  /\ EncodeLongMessageHeader35(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Future Options Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfFutureOptionsSummaryMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader35[1].value,
                     exchangeId        |-> Placed(13, 1) ],
         sent  |-> LaidLongMessageHeader35[1].sent \o Placed(13, 1) ] >>

(* Beginning Of Future Options Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfFutureOptionsSummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfFutureOptionsSummaryMessage :
        LET laid == LaidBeginningOfFutureOptionsSummaryMessage[at]
            read == DecodeBeginningOfFutureOptionsSummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfFutureOptionsSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader36 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader36 ==
    \A at \in DOMAIN LaidLongMessageHeader36 :
        LET laid == LaidLongMessageHeader36[at]
            read == DecodeLongMessageHeader36(laid.sent)
        IN  /\ EncodeLongMessageHeader36(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Futures Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfFuturesSummaryMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader36[1].value,
                     exchangeId        |-> Placed(13, 1) ],
         sent  |-> LaidLongMessageHeader36[1].sent \o Placed(13, 1) ] >>

(* Beginning Of Futures Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfFuturesSummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfFuturesSummaryMessage :
        LET laid == LaidBeginningOfFuturesSummaryMessage[at]
            read == DecodeBeginningOfFuturesSummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfFuturesSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader37 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader37 ==
    \A at \in DOMAIN LaidLongMessageHeader37 :
        LET laid == LaidLongMessageHeader37[at]
            read == DecodeLongMessageHeader37(laid.sent)
        IN  /\ EncodeLongMessageHeader37(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Strategy Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfStrategySummaryMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader37[1].value,
                     exchangeId        |-> Placed(13, 1) ],
         sent  |-> LaidLongMessageHeader37[1].sent \o Placed(13, 1) ] >>

(* Beginning Of Strategy Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfStrategySummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfStrategySummaryMessage :
        LET laid == LaidBeginningOfStrategySummaryMessage[at]
            read == DecodeBeginningOfStrategySummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfStrategySummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader38 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader38 ==
    \A at \in DOMAIN LaidLongMessageHeader38 :
        LET laid == LaidLongMessageHeader38[at]
            read == DecodeLongMessageHeader38(laid.sent)
        IN  /\ EncodeLongMessageHeader38(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Product laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureProduct9 ==
    << [ value |-> [ rootSymbol  |-> Placed(1, 6),
                     symbolMonth |-> Placed(7, 1),
                     symbolYear  |-> Placed(8, 2),
                     expiryDay   |-> Placed(10, 2) ],
         sent  |-> Placed(1, 11) ] >>

(* Future Product writes every byte where the model places it, and reads it from there *)
LayoutFutureProduct9 ==
    \A at \in DOMAIN LaidFutureProduct9 :
        LET laid == LaidFutureProduct9[at]
            read == DecodeFutureProduct9(laid.sent)
        IN  /\ EncodeFutureProduct9(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesTradeCorrectionMessage ==
    << [ value |-> [ longMessageHeader      |-> LaidLongMessageHeader38[1].value,
                     exchangeId             |-> Placed(13, 1),
                     futureProduct          |-> LaidFutureProduct9[1].value,
                     volume                 |-> Placed(25, 8),
                     tradePriceFractionPair |-> Placed(33, 8),
                     netChangeSign          |-> Placed(41, 1),
                     netChangeFractionPair  |-> Placed(42, 8),
                     filler6                |-> Placed(50, 6),
                     tradeTimestamp         |-> Placed(56, 9),
                     priceIndicatorMarker   |-> Placed(65, 1),
                     tradeNumber            |-> Placed(66, 8) ],
         sent  |-> LaidLongMessageHeader38[1].sent \o Placed(13, 1) \o LaidFutureProduct9[1].sent \o Placed(25, 49) ] >>

(* Futures Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesTradeCorrectionMessage ==
    \A at \in DOMAIN LaidFuturesTradeCorrectionMessage :
        LET laid == LaidFuturesTradeCorrectionMessage[at]
            read == DecodeFuturesTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeFuturesTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader39 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader39 ==
    \A at \in DOMAIN LaidLongMessageHeader39 :
        LET laid == LaidLongMessageHeader39[at]
            read == DecodeLongMessageHeader39(laid.sent)
        IN  /\ EncodeLongMessageHeader39(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupStatusMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader39[1].value,
                     exchangeId        |-> Placed(13, 1),
                     rootSymbolGroup   |-> Placed(14, 6),
                     groupStatus       |-> Placed(20, 1) ],
         sent  |-> LaidLongMessageHeader39[1].sent \o Placed(13, 8) ] >>

(* Group Status Message writes every byte where the model places it, and reads it from there *)
LayoutGroupStatusMessage ==
    \A at \in DOMAIN LaidGroupStatusMessage :
        LET laid == LaidGroupStatusMessage[at]
            read == DecodeGroupStatusMessage(laid.sent)
        IN  /\ EncodeGroupStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader40 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader40 ==
    \A at \in DOMAIN LaidLongMessageHeader40 :
        LET laid == LaidLongMessageHeader40[at]
            read == DecodeLongMessageHeader40(laid.sent)
        IN  /\ EncodeLongMessageHeader40(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group Status Strategies Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupStatusStrategiesMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader40[1].value,
                     exchangeId        |-> Placed(13, 1),
                     groupInstrument   |-> Placed(14, 2),
                     groupStatus       |-> Placed(16, 1) ],
         sent  |-> LaidLongMessageHeader40[1].sent \o Placed(13, 4) ] >>

(* Group Status Strategies Message writes every byte where the model places it, and reads it from there *)
LayoutGroupStatusStrategiesMessage ==
    \A at \in DOMAIN LaidGroupStatusStrategiesMessage :
        LET laid == LaidGroupStatusStrategiesMessage[at]
            read == DecodeGroupStatusStrategiesMessage(laid.sent)
        IN  /\ EncodeGroupStatusStrategiesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader41 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader41 ==
    \A at \in DOMAIN LaidLongMessageHeader41 :
        LET laid == LaidLongMessageHeader41[at]
            read == DecodeLongMessageHeader41(laid.sent)
        IN  /\ EncodeLongMessageHeader41(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Regular Text Bulletin laid out: what each field holds, and the bytes the model sends it as *)
LaidRegularTextBulletin ==
    << [ value |-> [ regularBulletinContents |-> Placed(1, 79),
                     continueMarker          |-> Placed(80, 1) ],
         sent  |-> Placed(1, 80) ] >>

(* Regular Text Bulletin writes every byte where the model places it, and reads it from there *)
LayoutRegularTextBulletin ==
    \A at \in DOMAIN LaidRegularTextBulletin :
        LET laid == LaidRegularTextBulletin[at]
            read == DecodeRegularTextBulletin(laid.sent)
        IN  /\ EncodeRegularTextBulletin(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Special Text Bulletin laid out: what each field holds, and the bytes the model sends it as *)
LaidSpecialTextBulletin ==
    << [ value |-> [ symbol                  |-> Placed(1, 30),
                     specialBulletinContents |-> Placed(31, 49),
                     continueMarker          |-> Placed(80, 1) ],
         sent  |-> Placed(1, 80) ] >>

(* Special Text Bulletin writes every byte where the model places it, and reads it from there *)
LayoutSpecialTextBulletin ==
    \A at \in DOMAIN LaidSpecialTextBulletin :
        LET laid == LaidSpecialTextBulletin[at]
            read == DecodeSpecialTextBulletin(laid.sent)
        IN  /\ EncodeSpecialTextBulletin(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Bulletins Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBulletinsMessage ==
    LET first ==
            [ longMessageHeader |-> LaidLongMessageHeader41[1].value,
              reserved          |-> Placed(13, 1),
              bulletin          |-> [tag |-> RegularTextBulletinCode, body |-> LaidRegularTextBulletin[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> LaidLongMessageHeader41[1].sent \o Placed(13, 1) \o <<49>> \o LaidRegularTextBulletin[1].sent ],
       [ value |-> [first EXCEPT !.bulletin = [tag |-> SpecialTextBulletinCode, body |-> LaidSpecialTextBulletin[1].value]],
         sent  |-> LaidLongMessageHeader41[1].sent \o Placed(13, 1) \o <<50>> \o LaidSpecialTextBulletin[1].sent ] >>

(* Bulletins Message writes every byte where the model places it, and reads it from there *)
LayoutBulletinsMessage ==
    \A at \in DOMAIN LaidBulletinsMessage :
        LET laid == LaidBulletinsMessage[at]
            read == DecodeBulletinsMessage(laid.sent)
        IN  /\ EncodeBulletinsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader42 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader42 ==
    \A at \in DOMAIN LaidLongMessageHeader42 :
        LET laid == LaidLongMessageHeader42[at]
            read == DecodeLongMessageHeader42(laid.sent)
        IN  /\ EncodeLongMessageHeader42(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Sales Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfSalesMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader42[1].value,
                     reserved          |-> Placed(13, 1),
                     time              |-> Placed(14, 6) ],
         sent  |-> LaidLongMessageHeader42[1].sent \o Placed(13, 7) ] >>

(* End Of Sales Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfSalesMessage ==
    \A at \in DOMAIN LaidEndOfSalesMessage :
        LET laid == LaidEndOfSalesMessage[at]
            read == DecodeEndOfSalesMessage(laid.sent)
        IN  /\ EncodeEndOfSalesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader43 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader43 ==
    \A at \in DOMAIN LaidLongMessageHeader43 :
        LET laid == LaidLongMessageHeader43[at]
            read == DecodeLongMessageHeader43(laid.sent)
        IN  /\ EncodeLongMessageHeader43(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tick Entry laid out: what each field holds, and the bytes the model sends it as *)
LaidTickEntry ==
    << [ value |-> [ minPriceFractionPair  |-> Placed(1, 8),
                     tickPriceFractionPair |-> Placed(9, 8) ],
         sent  |-> Placed(1, 16) ] >>

(* Tick Entry writes every byte where the model places it, and reads it from there *)
LayoutTickEntry ==
    \A at \in DOMAIN LaidTickEntry :
        LET laid == LaidTickEntry[at]
            read == DecodeTickEntry(laid.sent)
        IN  /\ EncodeTickEntry(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tick Table Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTickTableMessage ==
    << [ value |-> [ longMessageHeader  |-> LaidLongMessageHeader43[1].value,
                     exchangeId         |-> Placed(13, 1),
                     tickTableName      |-> Placed(14, 50),
                     tickTableShortName |-> Placed(64, 2),
                     tickEntry          |-> <<LaidTickEntry[1].value, LaidTickEntry[1].value>> ],
         sent  |-> LaidLongMessageHeader43[1].sent \o Placed(13, 53) \o <<48, 50>> \o LaidTickEntry[1].sent \o LaidTickEntry[1].sent ] >>

(* Tick Table Message writes every byte where the model places it, and reads it from there *)
LayoutTickTableMessage ==
    \A at \in DOMAIN LaidTickTableMessage :
        LET laid == LaidTickTableMessage[at]
            read == DecodeTickTableMessage(laid.sent)
        IN  /\ EncodeTickTableMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader44 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader44 ==
    \A at \in DOMAIN LaidLongMessageHeader44 :
        LET laid == LaidLongMessageHeader44[at]
            read == DecodeLongMessageHeader44(laid.sent)
        IN  /\ EncodeLongMessageHeader44(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Transmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTransmissionMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader44[1].value,
                     exchangeId        |-> Placed(13, 1),
                     time              |-> Placed(14, 6) ],
         sent  |-> LaidLongMessageHeader44[1].sent \o Placed(13, 7) ] >>

(* End Of Transmission Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfTransmissionMessage ==
    \A at \in DOMAIN LaidEndOfTransmissionMessage :
        LET laid == LaidEndOfTransmissionMessage[at]
            read == DecodeEndOfTransmissionMessage(laid.sent)
        IN  /\ EncodeEndOfTransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Message Header laid out: what each field holds, and the bytes the model sends it as *)
LaidLongMessageHeader45 ==
    << [ value |-> [ messageTimestamp |-> Placed(1, 12) ],
         sent  |-> Placed(1, 12) ] >>

(* Long Message Header writes every byte where the model places it, and reads it from there *)
LayoutLongMessageHeader45 ==
    \A at \in DOMAIN LaidLongMessageHeader45 :
        LET laid == LaidLongMessageHeader45[at]
            read == DecodeLongMessageHeader45(laid.sent)
        IN  /\ EncodeLongMessageHeader45(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Circuit Assurance Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCircuitAssuranceMessage ==
    << [ value |-> [ longMessageHeader |-> LaidLongMessageHeader45[1].value,
                     time              |-> Placed(13, 6) ],
         sent  |-> LaidLongMessageHeader45[1].sent \o Placed(13, 6) ] >>

(* Circuit Assurance Message writes every byte where the model places it, and reads it from there *)
LayoutCircuitAssuranceMessage ==
    \A at \in DOMAIN LaidCircuitAssuranceMessage :
        LET laid == LaidCircuitAssuranceMessage[at]
            read == DecodeCircuitAssuranceMessage(laid.sent)
        IN  /\ EncodeCircuitAssuranceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sola Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidSolaFrame ==
    LET first ==
            [ solaMessageStart |-> Placed(1, 1),
              sequenceNumber   |-> Placed(2, 9),
              messageBody      |-> [tag |-> OptionTradeMessageCode, body |-> LaidOptionTradeMessage[1].value],
              solaMessageEnd   |-> Placed(96, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o <<67, 32>> \o LaidOptionTradeMessage[1].sent \o Placed(96, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsTradeMessageCode, body |-> LaidFutureOptionsTradeMessage[1].value], !.solaMessageEnd = Placed(97, 1)],
         sent  |-> Placed(1, 10) \o <<67, 66>> \o LaidFutureOptionsTradeMessage[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesTradeMessageCode, body |-> LaidFuturesTradeMessage[1].value], !.solaMessageEnd = Placed(86, 1)],
         sent  |-> Placed(1, 10) \o <<67, 70>> \o LaidFuturesTradeMessage[1].sent \o Placed(86, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyTradeMessageCode, body |-> LaidStrategyTradeMessage[1].value], !.solaMessageEnd = Placed(106, 1)],
         sent  |-> Placed(1, 10) \o <<67, 83>> \o LaidStrategyTradeMessage[1].sent \o Placed(106, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionRequestForQuoteRfqMessageCode, body |-> LaidOptionRequestForQuoteRfqMessage[1].value], !.solaMessageEnd = Placed(55, 1)],
         sent  |-> Placed(1, 10) \o <<68, 32>> \o LaidOptionRequestForQuoteRfqMessage[1].sent \o Placed(55, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsRequestForQuoteRfqMessageCode, body |-> LaidFutureOptionsRequestForQuoteRfqMessage[1].value], !.solaMessageEnd = Placed(55, 1)],
         sent  |-> Placed(1, 10) \o <<68, 66>> \o LaidFutureOptionsRequestForQuoteRfqMessage[1].sent \o Placed(55, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesRequestForQuoteRfqMessageCode, body |-> LaidFuturesRequestForQuoteRfqMessage[1].value], !.solaMessageEnd = Placed(46, 1)],
         sent  |-> Placed(1, 10) \o <<68, 70>> \o LaidFuturesRequestForQuoteRfqMessage[1].sent \o Placed(46, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyRequestForQuoteRfqMessageCode, body |-> LaidStrategyRequestForQuoteRfqMessage[1].value], !.solaMessageEnd = Placed(65, 1)],
         sent  |-> Placed(1, 10) \o <<68, 83>> \o LaidStrategyRequestForQuoteRfqMessage[1].sent \o Placed(65, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeOptionMessageCode, body |-> LaidInstrumentScheduleNoticeOptionMessage[1].value], !.solaMessageEnd = Placed(53, 1)],
         sent  |-> Placed(1, 10) \o <<69, 32>> \o LaidInstrumentScheduleNoticeOptionMessage[1].sent \o Placed(53, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeFuturesOptionMessageCode, body |-> LaidInstrumentScheduleNoticeFuturesOptionMessage[1].value], !.solaMessageEnd = Placed(53, 1)],
         sent  |-> Placed(1, 10) \o <<69, 66>> \o LaidInstrumentScheduleNoticeFuturesOptionMessage[1].sent \o Placed(53, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeFutureMessageCode, body |-> LaidInstrumentScheduleNoticeFutureMessage[1].value], !.solaMessageEnd = Placed(44, 1)],
         sent  |-> Placed(1, 10) \o <<69, 70>> \o LaidInstrumentScheduleNoticeFutureMessage[1].sent \o Placed(44, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeStrategyMessageCode, body |-> LaidInstrumentScheduleNoticeStrategyMessage[1].value], !.solaMessageEnd = Placed(63, 1)],
         sent  |-> Placed(1, 10) \o <<69, 83>> \o LaidInstrumentScheduleNoticeStrategyMessage[1].sent \o Placed(63, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionQuoteMessageCode, body |-> LaidOptionQuoteMessage[1].value], !.solaMessageEnd = Placed(74, 1)],
         sent  |-> Placed(1, 10) \o <<70, 32>> \o LaidOptionQuoteMessage[1].sent \o Placed(74, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsQuoteMessageCode, body |-> LaidFutureOptionsQuoteMessage[1].value], !.solaMessageEnd = Placed(74, 1)],
         sent  |-> Placed(1, 10) \o <<70, 66>> \o LaidFutureOptionsQuoteMessage[1].sent \o Placed(74, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesQuoteMessageCode, body |-> LaidFuturesQuoteMessage[1].value], !.solaMessageEnd = Placed(64, 1)],
         sent  |-> Placed(1, 10) \o <<70, 70>> \o LaidFuturesQuoteMessage[1].sent \o Placed(64, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyQuoteMessageCode, body |-> LaidStrategyQuoteMessage[1].value], !.solaMessageEnd = Placed(85, 1)],
         sent  |-> Placed(1, 10) \o <<70, 83>> \o LaidStrategyQuoteMessage[1].sent \o Placed(85, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionMarketDepthMessageCode, body |-> LaidOptionMarketDepthMessage[1].value], !.solaMessageEnd = Placed(110, 1)],
         sent  |-> Placed(1, 10) \o <<72, 32>> \o LaidOptionMarketDepthMessage[1].sent \o Placed(110, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsMarketDepthMessageCode, body |-> LaidFutureOptionsMarketDepthMessage[1].value], !.solaMessageEnd = Placed(110, 1)],
         sent  |-> Placed(1, 10) \o <<72, 66>> \o LaidFutureOptionsMarketDepthMessage[1].sent \o Placed(110, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesMarketDepthMessageCode, body |-> LaidFuturesMarketDepthMessage[1].value], !.solaMessageEnd = Placed(101, 1)],
         sent  |-> Placed(1, 10) \o <<72, 70>> \o LaidFuturesMarketDepthMessage[1].sent \o Placed(101, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyMarketDepthMessageCode, body |-> LaidStrategyMarketDepthMessage[1].value], !.solaMessageEnd = Placed(124, 1)],
         sent  |-> Placed(1, 10) \o <<72, 83>> \o LaidStrategyMarketDepthMessage[1].sent \o Placed(124, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionTradeCancellationMessageCode, body |-> LaidOptionTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(87, 1)],
         sent  |-> Placed(1, 10) \o <<73, 32>> \o LaidOptionTradeCancellationMessage[1].sent \o Placed(87, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsTradeCancellationMessageCode, body |-> LaidFutureOptionsTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(88, 1)],
         sent  |-> Placed(1, 10) \o <<73, 66>> \o LaidFutureOptionsTradeCancellationMessage[1].sent \o Placed(88, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesTradeCancellationMessageCode, body |-> LaidFuturesTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(77, 1)],
         sent  |-> Placed(1, 10) \o <<73, 70>> \o LaidFuturesTradeCancellationMessage[1].sent \o Placed(77, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyTradeCancellationMessageCode, body |-> LaidStrategyTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(97, 1)],
         sent  |-> Placed(1, 10) \o <<73, 83>> \o LaidStrategyTradeCancellationMessage[1].sent \o Placed(97, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionInstrumentKeysMessageCode, body |-> LaidOptionInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(158, 1)],
         sent  |-> Placed(1, 10) \o <<74, 32>> \o LaidOptionInstrumentKeysMessage[1].sent \o Placed(158, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsInstrumentKeysMessageCode, body |-> LaidFutureOptionsInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(158, 1)],
         sent  |-> Placed(1, 10) \o <<74, 66>> \o LaidFutureOptionsInstrumentKeysMessage[1].sent \o Placed(158, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> UnderlyingInstrumentKeysMessageCode, body |-> LaidUnderlyingInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(62, 1)],
         sent  |-> Placed(1, 10) \o <<74, 69>> \o LaidUnderlyingInstrumentKeysMessage[1].sent \o Placed(62, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesInstrumentKeysMessageCode, body |-> LaidFuturesInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(160, 1)],
         sent  |-> Placed(1, 10) \o <<74, 70>> \o LaidFuturesInstrumentKeysMessage[1].sent \o Placed(160, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyInstrumentKeysMessageCode, body |-> LaidStrategyInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(210, 1)],
         sent  |-> Placed(1, 10) \o <<74, 83>> \o LaidStrategyInstrumentKeysMessage[1].sent \o Placed(210, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionSummaryMessageCode, body |-> LaidOptionSummaryMessage[1].value], !.solaMessageEnd = Placed(154, 1)],
         sent  |-> Placed(1, 10) \o <<78, 32>> \o LaidOptionSummaryMessage[1].sent \o Placed(154, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsSummaryMessageCode, body |-> LaidFutureOptionsSummaryMessage[1].value], !.solaMessageEnd = Placed(154, 1)],
         sent  |-> Placed(1, 10) \o <<78, 66>> \o LaidFutureOptionsSummaryMessage[1].sent \o Placed(154, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesSummaryMessageCode, body |-> LaidFuturesSummaryMessage[1].value], !.solaMessageEnd = Placed(150, 1)],
         sent  |-> Placed(1, 10) \o <<78, 70>> \o LaidFuturesSummaryMessage[1].sent \o Placed(150, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategySummaryMessageCode, body |-> LaidStrategySummaryMessage[1].value], !.solaMessageEnd = Placed(138, 1)],
         sent  |-> Placed(1, 10) \o <<78, 83>> \o LaidStrategySummaryMessage[1].sent \o Placed(138, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> LaidBeginningOfOptionsSummaryMessage[1].value], !.solaMessageEnd = Placed(26, 1)],
         sent  |-> Placed(1, 10) \o <<81, 32>> \o LaidBeginningOfOptionsSummaryMessage[1].sent \o Placed(26, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfFutureOptionsSummaryMessageCode, body |-> LaidBeginningOfFutureOptionsSummaryMessage[1].value], !.solaMessageEnd = Placed(26, 1)],
         sent  |-> Placed(1, 10) \o <<81, 66>> \o LaidBeginningOfFutureOptionsSummaryMessage[1].sent \o Placed(26, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfFuturesSummaryMessageCode, body |-> LaidBeginningOfFuturesSummaryMessage[1].value], !.solaMessageEnd = Placed(26, 1)],
         sent  |-> Placed(1, 10) \o <<81, 70>> \o LaidBeginningOfFuturesSummaryMessage[1].sent \o Placed(26, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfStrategySummaryMessageCode, body |-> LaidBeginningOfStrategySummaryMessage[1].value], !.solaMessageEnd = Placed(26, 1)],
         sent  |-> Placed(1, 10) \o <<81, 83>> \o LaidBeginningOfStrategySummaryMessage[1].sent \o Placed(26, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesTradeCorrectionMessageCode, body |-> LaidFuturesTradeCorrectionMessage[1].value], !.solaMessageEnd = Placed(86, 1)],
         sent  |-> Placed(1, 10) \o <<88, 70>> \o LaidFuturesTradeCorrectionMessage[1].sent \o Placed(86, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> GroupStatusMessageCode, body |-> LaidGroupStatusMessage[1].value], !.solaMessageEnd = Placed(33, 1)],
         sent  |-> Placed(1, 10) \o <<71, 82>> \o LaidGroupStatusMessage[1].sent \o Placed(33, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> GroupStatusStrategiesMessageCode, body |-> LaidGroupStatusStrategiesMessage[1].value], !.solaMessageEnd = Placed(29, 1)],
         sent  |-> Placed(1, 10) \o <<71, 83>> \o LaidGroupStatusStrategiesMessage[1].sent \o Placed(29, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BulletinsMessageCode, body |-> LaidBulletinsMessage[1].value], !.solaMessageEnd = Placed(107, 1)],
         sent  |-> Placed(1, 10) \o <<76, 32>> \o LaidBulletinsMessage[1].sent \o Placed(107, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> EndOfSalesMessageCode, body |-> LaidEndOfSalesMessage[1].value], !.solaMessageEnd = Placed(32, 1)],
         sent  |-> Placed(1, 10) \o <<83, 32>> \o LaidEndOfSalesMessage[1].sent \o Placed(32, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> TickTableMessageCode, body |-> LaidTickTableMessage[1].value], !.solaMessageEnd = Placed(112, 1)],
         sent  |-> Placed(1, 10) \o <<84, 84>> \o LaidTickTableMessage[1].sent \o Placed(112, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> EndOfTransmissionMessageCode, body |-> LaidEndOfTransmissionMessage[1].value], !.solaMessageEnd = Placed(32, 1)],
         sent  |-> Placed(1, 10) \o <<85, 32>> \o LaidEndOfTransmissionMessage[1].sent \o Placed(32, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> CircuitAssuranceMessageCode, body |-> LaidCircuitAssuranceMessage[1].value], !.solaMessageEnd = Placed(31, 1)],
         sent  |-> Placed(1, 10) \o <<86, 32>> \o LaidCircuitAssuranceMessage[1].sent \o Placed(31, 1) ] >>

(* Sola Frame writes every byte where the model places it, and reads it from there *)
LayoutSolaFrame ==
    \A at \in DOMAIN LaidSolaFrame :
        LET laid == LaidSolaFrame[at]
            read == DecodeSolaFrame(laid.sent)
        IN  /\ EncodeSolaFrame(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidPacket ==
    << [ value |-> [ solaFrame |-> <<LaidSolaFrame[1].value, LaidSolaFrame[2].value>> ],
         sent  |-> LaidSolaFrame[1].sent \o LaidSolaFrame[2].sent ] >>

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

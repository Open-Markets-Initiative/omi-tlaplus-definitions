---------------------- MODULE Mx_SolaMulticast_v1_11 -----------------------
(***************************************************************************)
(* TMX Group Sola Multicast v1.11                                          *)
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
(* Note: Strike Price Instrument Fraction Pair is chosen by Strike Price   *)
(* Fraction Indicator, which every arm reads at the same place among       *)
(* fields of the same widths, and every value of it reads one of them:     *)
(* each arm is the same bytes, read as those bytes, and what the choice    *)
(* names is how they are read.                                             *)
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
(* Note: Net Change Futures Trade Message Fraction Pair is chosen by Net   *)
(* Change Fraction Indicator, which every arm reads at the same place      *)
(* among fields of the same widths, and every value of it reads one of     *)
(* them: each arm is the same bytes, read as those bytes, and what the     *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Fixed Rate Fraction Pair is chosen by Fixed Rate Fraction         *)
(* Indicator, which every arm reads at the same place among fields of the  *)
(* same widths, and every value of it reads one of them: each arm is the   *)
(* same bytes, read as those bytes, and what the choice names is how they  *)
(* are read.                                                               *)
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
(* Note: Bid Price Quote Futures Quote Message is chosen by Bid Price      *)
(* Quote Opening, which every arm reads at the same place among fields of  *)
(* the same widths, and every value of it reads one of them: each arm is   *)
(* the same bytes, read as those bytes, and what the choice names is how   *)
(* they are read.                                                          *)
(*                                                                         *)
(* Note: Ask Price Quote Futures Quote Message is chosen by Ask Price      *)
(* Quote Opening, which every arm reads at the same place among fields of  *)
(* the same widths, and every value of it reads one of them: each arm is   *)
(* the same bytes, read as those bytes, and what the choice names is how   *)
(* they are read.                                                          *)
(*                                                                         *)
(* Note: Bid Price Quote Strategy Quote Message is chosen by Bid Price     *)
(* Quote Opening, which every arm reads at the same place among fields of  *)
(* the same widths, and every value of it reads one of them: each arm is   *)
(* the same bytes, read as those bytes, and what the choice names is how   *)
(* they are read.                                                          *)
(*                                                                         *)
(* Note: Ask Price Quote Strategy Quote Message is chosen by Ask Price     *)
(* Quote Opening, which every arm reads at the same place among fields of  *)
(* the same widths, and every value of it reads one of them: each arm is   *)
(* the same bytes, read as those bytes, and what the choice names is how   *)
(* they are read.                                                          *)
(*                                                                         *)
(* Note: Bid Price Quote Futures Market Depth Trading Instrument is chosen *)
(* by Bid Price Quote Opening, which every arm reads at the same place     *)
(* among fields of the same widths, and every value of it reads one of     *)
(* them: each arm is the same bytes, read as those bytes, and what the     *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Ask Price Futures Depth Futures Market Depth Trading Instrument   *)
(* is chosen by Ask Price Futures Depth Opening, which every arm reads at  *)
(* the same place among fields of the same widths, and every value of it   *)
(* reads one of them: each arm is the same bytes, read as those bytes, and *)
(* what the choice names is how they are read.                             *)
(*                                                                         *)
(* Note: Price Fraction Pair is chosen by Price Fraction Indicator, which  *)
(* every arm reads at the same place among fields of the same widths, and  *)
(* every value of it reads one of them: each arm is the same bytes, read   *)
(* as those bytes, and what the choice names is how they are read.         *)
(*                                                                         *)
(* Note: Maximum Threshold Price Options Fraction Pair is chosen by        *)
(* Maximum Threshold Price Fraction Indicator, which every arm reads at    *)
(* the same place among fields of the same widths, and every value of it   *)
(* reads one of them: each arm is the same bytes, read as those bytes, and *)
(* what the choice names is how they are read.                             *)
(*                                                                         *)
(* Note: Minimum Threshold Price Options Fraction Pair is chosen by        *)
(* Minimum Threshold Price Fraction Indicator, which every arm reads at    *)
(* the same place among fields of the same widths, and every value of it   *)
(* reads one of them: each arm is the same bytes, read as those bytes, and *)
(* what the choice names is how they are read.                             *)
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
(* Note: Notional Principal Amount Fraction Pair is chosen by Notional     *)
(* Principal Amount Faction Indicator, which every arm reads at the same   *)
(* place among fields of the same widths, and every value of it reads one  *)
(* of them: each arm is the same bytes, read as those bytes, and what the  *)
(* choice names is how they are read.                                      *)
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
(* Note: Last Price Future Options Summary Message Fraction Pair is chosen *)
(* by Last Price Fraction Indicator, which every arm reads at the same     *)
(* place among fields of the same widths, and every value of it reads one  *)
(* of them: each arm is the same bytes, read as those bytes, and what the  *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Net Change Future Options Summary Message Fraction Pair is chosen *)
(* by Net Change Fraction Indicator, which every arm reads at the same     *)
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
(* Note: Net Change Futures Summary Message Fraction Pair is chosen by Net *)
(* Change Fraction Indicator, which every arm reads at the same place      *)
(* among fields of the same widths, and every value of it reads one of     *)
(* them: each arm is the same bytes, read as those bytes, and what the     *)
(* choice names is how they are read.                                      *)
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
(* Note: Net Change Strategy Summary Message Fraction Pair is chosen by    *)
(* Net Change Fraction Indicator, which every arm reads at the same place  *)
(* among fields of the same widths, and every value of it reads one of     *)
(* them: each arm is the same bytes, read as those bytes, and what the     *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Net Present Value A Fraction Pair is chosen by Net Present Value  *)
(* Fraction Indicator, which every arm reads at the same place among       *)
(* fields of the same widths, and every value of it reads one of them:     *)
(* each arm is the same bytes, read as those bytes, and what the choice    *)
(* names is how they are read.                                             *)
(*                                                                         *)
(* Note: Historical Coupon B Fraction Pair is chosen by Historical Coupon  *)
(* Fraction Indicator, which every arm reads at the same place among       *)
(* fields of the same widths, and every value of it reads one of them:     *)
(* each arm is the same bytes, read as those bytes, and what the choice    *)
(* names is how they are read.                                             *)
(*                                                                         *)
(* Note: Price Alignment Interest C Fraction Pair is chosen by Price       *)
(* Alignment Interest Fraction Indicator, which every arm reads at the     *)
(* same place among fields of the same widths, and every value of it reads *)
(* one of them: each arm is the same bytes, read as those bytes, and what  *)
(* the choice names is how they are read.                                  *)
(*                                                                         *)
(* Note: Net Change Swap Future Summary Message Fraction Pair is chosen by *)
(* Net Change Fraction Indicator, which every arm reads at the same place  *)
(* among fields of the same widths, and every value of it reads one of     *)
(* them: each arm is the same bytes, read as those bytes, and what the     *)
(* choice names is how they are read.                                      *)
(*                                                                         *)
(* Note: Previous Reset Rate Fraction Pair is chosen by Previous Reset     *)
(* Rate Fraction Indicator, which every arm reads at the same place among  *)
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
(* and since every reading of it takes at least 14 bytes off the reader    *)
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
(* Option Trade Message: 76 bytes                                          *)
(***************************************************************************)

OptionTradeMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      expiryMonth                       : Sample(1),
      filler1                           : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      volume                            : Sample(8),
      tradePriceFractionPair            : Sample(7),
      netChangeSign                     : Sample(1),
      netChangeFractionPair             : Sample(7),
      filler6                           : Sample(6),
      timestamp                         : Sample(9),
      openInterest                      : Sample(7),
      secondFiller1                     : Sample(1),
      priceIndicatorMarker              : Sample(1),
      tradeNumber                       : Sample(8) ]

EncodeOptionTradeMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceInstrumentFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.openInterest
        \o message.secondFiller1
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeOptionTradeMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceInstrumentFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET volume == ReadBytes(expiryDay.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET openInterest == ReadBytes(timestamp.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET secondFiller1 == ReadBytes(openInterest.rest, 1) IN IF ~secondFiller1.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(secondFiller1.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         expiryMonth                       |-> expiryMonth.value,
         filler1                           |-> filler1.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         volume                            |-> volume.value,
         tradePriceFractionPair            |-> tradePriceFractionPair.value,
         netChangeSign                     |-> netChangeSign.value,
         netChangeFractionPair             |-> netChangeFractionPair.value,
         filler6                           |-> filler6.value,
         timestamp                         |-> timestamp.value,
         openInterest                      |-> openInterest.value,
         secondFiller1                     |-> secondFiller1.value,
         priceIndicatorMarker              |-> priceIndicatorMarker.value,
         tradeNumber                       |-> tradeNumber.value ], tradeNumber.rest)

ZeroOptionTradeMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                       |-> [i \in 1 .. 1 |-> 0],
      filler1                           |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      volume                            |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair            |-> [i \in 1 .. 7 |-> 0],
      netChangeSign                     |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair             |-> [i \in 1 .. 7 |-> 0],
      filler6                           |-> [i \in 1 .. 6 |-> 0],
      timestamp                         |-> [i \in 1 .. 9 |-> 0],
      openInterest                      |-> [i \in 1 .. 7 |-> 0],
      secondFiller1                     |-> [i \in 1 .. 1 |-> 0],
      priceIndicatorMarker              |-> [i \in 1 .. 1 |-> 0],
      tradeNumber                       |-> [i \in 1 .. 8 |-> 0] ]

(* Option Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeMessage ==
    { ZeroOptionTradeMessage }
        \cup { [ZeroOptionTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.secondFiller1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Trade Message: 77 bytes                                  *)
(***************************************************************************)

FutureOptionsTradeMessage ==
    [ exchangeId                                     : Sample(1),
      rootSymbol                                     : Sample(6),
      contractMonthCode                              : Sample(1),
      expiryYear                                     : Sample(2),
      expiryDay                                      : Sample(2),
      callPutCode                                    : Sample(1),
      strikePriceInstrumentFractionPair              : Sample(8),
      volume                                         : Sample(8),
      tradePriceFractionPair                         : Sample(7),
      priceIndicatorMarker                           : Sample(1),
      netChangeSign                                  : Sample(1),
      netChangeFutureOptionsTradeMessageFractionPair : Sample(7),
      filler6                                        : Sample(6),
      timestamp                                      : Sample(9),
      openInterest                                   : Sample(7),
      filler2                                        : Sample(2),
      tradeNumber                                    : Sample(8) ]

EncodeFutureOptionsTradeMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.priceIndicatorMarker
        \o message.netChangeSign
        \o message.netChangeFutureOptionsTradeMessageFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.openInterest
        \o message.filler2
        \o message.tradeNumber

DecodeFutureOptionsTradeMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(strikePriceInstrumentFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(priceIndicatorMarker.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFutureOptionsTradeMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFutureOptionsTradeMessageFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFutureOptionsTradeMessageFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET openInterest == ReadBytes(timestamp.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET filler2 == ReadBytes(openInterest.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler2.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                                     |-> exchangeId.value,
         rootSymbol                                     |-> rootSymbol.value,
         contractMonthCode                              |-> contractMonthCode.value,
         expiryYear                                     |-> expiryYear.value,
         expiryDay                                      |-> expiryDay.value,
         callPutCode                                    |-> callPutCode.value,
         strikePriceInstrumentFractionPair              |-> strikePriceInstrumentFractionPair.value,
         volume                                         |-> volume.value,
         tradePriceFractionPair                         |-> tradePriceFractionPair.value,
         priceIndicatorMarker                           |-> priceIndicatorMarker.value,
         netChangeSign                                  |-> netChangeSign.value,
         netChangeFutureOptionsTradeMessageFractionPair |-> netChangeFutureOptionsTradeMessageFractionPair.value,
         filler6                                        |-> filler6.value,
         timestamp                                      |-> timestamp.value,
         openInterest                                   |-> openInterest.value,
         filler2                                        |-> filler2.value,
         tradeNumber                                    |-> tradeNumber.value ], tradeNumber.rest)

ZeroFutureOptionsTradeMessage ==
    [ exchangeId                                     |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                                     |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                              |-> [i \in 1 .. 1 |-> 0],
      expiryYear                                     |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                      |-> [i \in 1 .. 2 |-> 0],
      callPutCode                                    |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair              |-> [i \in 1 .. 8 |-> 0],
      volume                                         |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair                         |-> [i \in 1 .. 7 |-> 0],
      priceIndicatorMarker                           |-> [i \in 1 .. 1 |-> 0],
      netChangeSign                                  |-> [i \in 1 .. 1 |-> 0],
      netChangeFutureOptionsTradeMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      filler6                                        |-> [i \in 1 .. 6 |-> 0],
      timestamp                                      |-> [i \in 1 .. 9 |-> 0],
      openInterest                                   |-> [i \in 1 .. 7 |-> 0],
      filler2                                        |-> [i \in 1 .. 2 |-> 0],
      tradeNumber                                    |-> [i \in 1 .. 8 |-> 0] ]

(* Future Options Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsTradeMessage ==
    { ZeroFutureOptionsTradeMessage }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.netChangeFutureOptionsTradeMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Futures Trade Message: 59 bytes                                         *)
(***************************************************************************)

FuturesTradeMessage ==
    [ exchangeId                               : Sample(1),
      rootSymbol                               : Sample(6),
      deliveryMonth                            : Sample(1),
      deliveryYearFutures                      : Sample(2),
      deliveryDay                              : Sample(2),
      volume                                   : Sample(8),
      tradePriceFractionPair                   : Sample(7),
      netChangeSign                            : Sample(1),
      netChangeFuturesTradeMessageFractionPair : Sample(7),
      filler6                                  : Sample(6),
      timestamp                                : Sample(9),
      priceIndicatorMarker                     : Sample(1),
      tradeNumber                              : Sample(8) ]

EncodeFuturesTradeMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.deliveryDay
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFuturesTradeMessageFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeFuturesTradeMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET deliveryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~deliveryDay.ok THEN Fail ELSE
    LET volume == ReadBytes(deliveryDay.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFuturesTradeMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFuturesTradeMessageFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFuturesTradeMessageFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         rootSymbol                               |-> rootSymbol.value,
         deliveryMonth                            |-> deliveryMonth.value,
         deliveryYearFutures                      |-> deliveryYearFutures.value,
         deliveryDay                              |-> deliveryDay.value,
         volume                                   |-> volume.value,
         tradePriceFractionPair                   |-> tradePriceFractionPair.value,
         netChangeSign                            |-> netChangeSign.value,
         netChangeFuturesTradeMessageFractionPair |-> netChangeFuturesTradeMessageFractionPair.value,
         filler6                                  |-> filler6.value,
         timestamp                                |-> timestamp.value,
         priceIndicatorMarker                     |-> priceIndicatorMarker.value,
         tradeNumber                              |-> tradeNumber.value ], tradeNumber.rest)

ZeroFuturesTradeMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                               |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth                            |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures                      |-> [i \in 1 .. 2 |-> 0],
      deliveryDay                              |-> [i \in 1 .. 2 |-> 0],
      volume                                   |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair                   |-> [i \in 1 .. 7 |-> 0],
      netChangeSign                            |-> [i \in 1 .. 1 |-> 0],
      netChangeFuturesTradeMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      filler6                                  |-> [i \in 1 .. 6 |-> 0],
      timestamp                                |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker                     |-> [i \in 1 .. 1 |-> 0],
      tradeNumber                              |-> [i \in 1 .. 8 |-> 0] ]

(* Futures Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesTradeMessage ==
    { ZeroFuturesTradeMessage }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.deliveryDay = one] : one \in Sample(2) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.netChangeFuturesTradeMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Strategy Trade Message: 79 bytes                                        *)
(***************************************************************************)

StrategyTradeMessage ==
    [ exchangeId             : Sample(1),
      symbol                 : Sample(30),
      volume                 : Sample(8),
      tradePriceSign         : Sample(1),
      tradePriceFractionPair : Sample(7),
      netChangeSign          : Sample(1),
      netChangeFractionPair  : Sample(7),
      filler6                : Sample(6),
      timestamp              : Sample(9),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeStrategyTradeMessage(message) ==
    message.exchangeId
        \o message.symbol
        \o message.volume
        \o message.tradePriceSign
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeStrategyTradeMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET volume == ReadBytes(symbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceSign == ReadBytes(volume.rest, 1) IN IF ~tradePriceSign.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(tradePriceSign.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId             |-> exchangeId.value,
         symbol                 |-> symbol.value,
         volume                 |-> volume.value,
         tradePriceSign         |-> tradePriceSign.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         netChangeSign          |-> netChangeSign.value,
         netChangeFractionPair  |-> netChangeFractionPair.value,
         filler6                |-> filler6.value,
         timestamp              |-> timestamp.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroStrategyTradeMessage ==
    [ exchangeId             |-> [i \in 1 .. 1 |-> 0],
      symbol                 |-> [i \in 1 .. 30 |-> 0],
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceSign         |-> [i \in 1 .. 1 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 7 |-> 0],
      netChangeSign          |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair  |-> [i \in 1 .. 7 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      timestamp              |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Strategy Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyTradeMessage ==
    { ZeroStrategyTradeMessage }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.tradePriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Swap Future Trade Message: 61 bytes                                     *)
(***************************************************************************)

SwapFutureTradeMessage ==
    [ exchangeId                               : Sample(1),
      rootSymbolSwapFuture                     : Sample(6),
      expiryMonthSwapFuture                    : Sample(1),
      expiryYear                               : Sample(2),
      expiryDay                                : Sample(2),
      tenor                                    : Sample(2),
      fixedRateFractionPair                    : Sample(6),
      tradeVolume                              : Sample(8),
      tradePriceFractionPair                   : Sample(7),
      netChangeSign                            : Sample(1),
      netChangeFuturesTradeMessageFractionPair : Sample(7),
      timestamp                                : Sample(9),
      priceIndicatorMarker                     : Sample(1),
      tradeNumber                              : Sample(8) ]

EncodeSwapFutureTradeMessage(message) ==
    message.exchangeId
        \o message.rootSymbolSwapFuture
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.tradeVolume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFuturesTradeMessageFractionPair
        \o message.timestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeSwapFutureTradeMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbolSwapFuture == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbolSwapFuture.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbolSwapFuture.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(fixedRateFractionPair.rest, 8) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(tradeVolume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFuturesTradeMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFuturesTradeMessageFractionPair.ok THEN Fail ELSE
    LET timestamp == ReadBytes(netChangeFuturesTradeMessageFractionPair.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         rootSymbolSwapFuture                     |-> rootSymbolSwapFuture.value,
         expiryMonthSwapFuture                    |-> expiryMonthSwapFuture.value,
         expiryYear                               |-> expiryYear.value,
         expiryDay                                |-> expiryDay.value,
         tenor                                    |-> tenor.value,
         fixedRateFractionPair                    |-> fixedRateFractionPair.value,
         tradeVolume                              |-> tradeVolume.value,
         tradePriceFractionPair                   |-> tradePriceFractionPair.value,
         netChangeSign                            |-> netChangeSign.value,
         netChangeFuturesTradeMessageFractionPair |-> netChangeFuturesTradeMessageFractionPair.value,
         timestamp                                |-> timestamp.value,
         priceIndicatorMarker                     |-> priceIndicatorMarker.value,
         tradeNumber                              |-> tradeNumber.value ], tradeNumber.rest)

ZeroSwapFutureTradeMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      rootSymbolSwapFuture                     |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture                    |-> [i \in 1 .. 1 |-> 0],
      expiryYear                               |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                |-> [i \in 1 .. 2 |-> 0],
      tenor                                    |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair                    |-> [i \in 1 .. 6 |-> 0],
      tradeVolume                              |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair                   |-> [i \in 1 .. 7 |-> 0],
      netChangeSign                            |-> [i \in 1 .. 1 |-> 0],
      netChangeFuturesTradeMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      timestamp                                |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker                     |-> [i \in 1 .. 1 |-> 0],
      tradeNumber                              |-> [i \in 1 .. 8 |-> 0] ]

(* Swap Future Trade Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureTradeMessage ==
    { ZeroSwapFutureTradeMessage }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.rootSymbolSwapFuture = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.tradeVolume = one] : one \in Sample(8) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.netChangeFuturesTradeMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Option Rfq Message: 30 bytes                                            *)
(***************************************************************************)

OptionRfqMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      expiryMonth                       : Sample(1),
      filler1                           : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      requestedSize                     : Sample(8),
      requestedMarketSide               : Sample(1) ]

EncodeOptionRfqMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceInstrumentFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeOptionRfqMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceInstrumentFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(expiryDay.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         expiryMonth                       |-> expiryMonth.value,
         filler1                           |-> filler1.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         requestedSize                     |-> requestedSize.value,
         requestedMarketSide               |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroOptionRfqMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                       |-> [i \in 1 .. 1 |-> 0],
      filler1                           |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      requestedSize                     |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide               |-> [i \in 1 .. 1 |-> 0] ]

(* Option Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionRfqMessage ==
    { ZeroOptionRfqMessage }
        \cup { [ZeroOptionRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionRfqMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionRfqMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionRfqMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionRfqMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionRfqMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionRfqMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroOptionRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroOptionRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Future Options Rfq Message: 30 bytes                                    *)
(***************************************************************************)

FutureOptionsRfqMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      contractMonthCode                 : Sample(1),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      callPutCode                       : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      requestedSize                     : Sample(8),
      requestedMarketSide               : Sample(1) ]

EncodeFutureOptionsRfqMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeFutureOptionsRfqMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(strikePriceInstrumentFractionPair.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         contractMonthCode                 |-> contractMonthCode.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         callPutCode                       |-> callPutCode.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         requestedSize                     |-> requestedSize.value,
         requestedMarketSide               |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroFutureOptionsRfqMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                 |-> [i \in 1 .. 1 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      callPutCode                       |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      requestedSize                     |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide               |-> [i \in 1 .. 1 |-> 0] ]

(* Future Options Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsRfqMessage ==
    { ZeroFutureOptionsRfqMessage }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Futures Rfq Message: 21 bytes                                           *)
(***************************************************************************)

FuturesRfqMessage ==
    [ exchangeId          : Sample(1),
      rootSymbol          : Sample(6),
      deliveryMonth       : Sample(1),
      deliveryYearFutures : Sample(2),
      deliveryDay         : Sample(2),
      requestedSize       : Sample(8),
      requestedMarketSide : Sample(1) ]

EncodeFuturesRfqMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.deliveryDay
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeFuturesRfqMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET deliveryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~deliveryDay.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(deliveryDay.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ exchangeId          |-> exchangeId.value,
         rootSymbol          |-> rootSymbol.value,
         deliveryMonth       |-> deliveryMonth.value,
         deliveryYearFutures |-> deliveryYearFutures.value,
         deliveryDay         |-> deliveryDay.value,
         requestedSize       |-> requestedSize.value,
         requestedMarketSide |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroFuturesRfqMessage ==
    [ exchangeId          |-> [i \in 1 .. 1 |-> 0],
      rootSymbol          |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth       |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures |-> [i \in 1 .. 2 |-> 0],
      deliveryDay         |-> [i \in 1 .. 2 |-> 0],
      requestedSize       |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide |-> [i \in 1 .. 1 |-> 0] ]

(* Futures Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesRfqMessage ==
    { ZeroFuturesRfqMessage }
        \cup { [ZeroFuturesRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesRfqMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesRfqMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesRfqMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroFuturesRfqMessage EXCEPT !.deliveryDay = one] : one \in Sample(2) }
        \cup { [ZeroFuturesRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroFuturesRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Strategy Rfq Message: 40 bytes                                          *)
(***************************************************************************)

StrategyRfqMessage ==
    [ exchangeId          : Sample(1),
      symbol              : Sample(30),
      requestedSize       : Sample(8),
      requestedMarketSide : Sample(1) ]

EncodeStrategyRfqMessage(message) ==
    message.exchangeId
        \o message.symbol
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeStrategyRfqMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(symbol.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ exchangeId          |-> exchangeId.value,
         symbol              |-> symbol.value,
         requestedSize       |-> requestedSize.value,
         requestedMarketSide |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroStrategyRfqMessage ==
    [ exchangeId          |-> [i \in 1 .. 1 |-> 0],
      symbol              |-> [i \in 1 .. 30 |-> 0],
      requestedSize       |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyRfqMessage ==
    { ZeroStrategyRfqMessage }
        \cup { [ZeroStrategyRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyRfqMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroStrategyRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Swap Future Rfq Message: 29 bytes                                       *)
(***************************************************************************)

SwapFutureRfqMessage ==
    [ exchangeId            : Sample(1),
      rootSymbolSwapFuture  : Sample(6),
      expiryMonthSwapFuture : Sample(1),
      expiryYear            : Sample(2),
      expiryDay             : Sample(2),
      tenor                 : Sample(2),
      fixedRateFractionPair : Sample(6),
      requestedSize         : Sample(8),
      requestedMarketSide   : Sample(1) ]

EncodeSwapFutureRfqMessage(message) ==
    message.exchangeId
        \o message.rootSymbolSwapFuture
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.requestedSize
        \o message.requestedMarketSide

DecodeSwapFutureRfqMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbolSwapFuture == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbolSwapFuture.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbolSwapFuture.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET requestedSize == ReadBytes(fixedRateFractionPair.rest, 8) IN IF ~requestedSize.ok THEN Fail ELSE
    LET requestedMarketSide == ReadBytes(requestedSize.rest, 1) IN IF ~requestedMarketSide.ok THEN Fail ELSE
    Ok([ exchangeId            |-> exchangeId.value,
         rootSymbolSwapFuture  |-> rootSymbolSwapFuture.value,
         expiryMonthSwapFuture |-> expiryMonthSwapFuture.value,
         expiryYear            |-> expiryYear.value,
         expiryDay             |-> expiryDay.value,
         tenor                 |-> tenor.value,
         fixedRateFractionPair |-> fixedRateFractionPair.value,
         requestedSize         |-> requestedSize.value,
         requestedMarketSide   |-> requestedMarketSide.value ], requestedMarketSide.rest)

ZeroSwapFutureRfqMessage ==
    [ exchangeId            |-> [i \in 1 .. 1 |-> 0],
      rootSymbolSwapFuture  |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture |-> [i \in 1 .. 1 |-> 0],
      expiryYear            |-> [i \in 1 .. 2 |-> 0],
      expiryDay             |-> [i \in 1 .. 2 |-> 0],
      tenor                 |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair |-> [i \in 1 .. 6 |-> 0],
      requestedSize         |-> [i \in 1 .. 8 |-> 0],
      requestedMarketSide   |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Future Rfq Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureRfqMessage ==
    { ZeroSwapFutureRfqMessage }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.rootSymbolSwapFuture = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.requestedSize = one] : one \in Sample(8) }
        \cup { [ZeroSwapFutureRfqMessage EXCEPT !.requestedMarketSide = one] : one \in Sample(1) }

(***************************************************************************)
(* Instrument Schedule Notice Option Message: 28 bytes                     *)
(***************************************************************************)

InstrumentScheduleNoticeOptionMessage ==
    [ exchangeId                            : Sample(1),
      rootSymbol                            : Sample(6),
      expiryMonth                           : Sample(1),
      filler1                               : Sample(1),
      strikePriceScheduleNoticeFractionPair : Sample(8),
      expiryYear                            : Sample(2),
      expiryDay                             : Sample(2),
      seriesStatus                          : Sample(1),
      scheduledStatusChangeTime             : Sample(6) ]

EncodeInstrumentScheduleNoticeOptionMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceScheduleNoticeFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeOptionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceScheduleNoticeFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceScheduleNoticeFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceScheduleNoticeFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(expiryDay.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ exchangeId                            |-> exchangeId.value,
         rootSymbol                            |-> rootSymbol.value,
         expiryMonth                           |-> expiryMonth.value,
         filler1                               |-> filler1.value,
         strikePriceScheduleNoticeFractionPair |-> strikePriceScheduleNoticeFractionPair.value,
         expiryYear                            |-> expiryYear.value,
         expiryDay                             |-> expiryDay.value,
         seriesStatus                          |-> seriesStatus.value,
         scheduledStatusChangeTime             |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeOptionMessage ==
    [ exchangeId                            |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                            |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                           |-> [i \in 1 .. 1 |-> 0],
      filler1                               |-> [i \in 1 .. 1 |-> 0],
      strikePriceScheduleNoticeFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear                            |-> [i \in 1 .. 2 |-> 0],
      expiryDay                             |-> [i \in 1 .. 2 |-> 0],
      seriesStatus                          |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime             |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Option Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeOptionMessage ==
    { ZeroInstrumentScheduleNoticeOptionMessage }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.strikePriceScheduleNoticeFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeOptionMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Instrument Schedule Notice Futures Option Message: 28 bytes             *)
(***************************************************************************)

InstrumentScheduleNoticeFuturesOptionMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      contractMonthCode                 : Sample(1),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      callPutCode                       : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      seriesStatus                      : Sample(1),
      scheduledStatusChangeTime         : Sample(6) ]

EncodeInstrumentScheduleNoticeFuturesOptionMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeFuturesOptionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(strikePriceInstrumentFractionPair.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         contractMonthCode                 |-> contractMonthCode.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         callPutCode                       |-> callPutCode.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         seriesStatus                      |-> seriesStatus.value,
         scheduledStatusChangeTime         |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeFuturesOptionMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                 |-> [i \in 1 .. 1 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      callPutCode                       |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      seriesStatus                      |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime         |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Futures Option Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeFuturesOptionMessage ==
    { ZeroInstrumentScheduleNoticeFuturesOptionMessage }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFuturesOptionMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Instrument Schedule Notice Future Message: 19 bytes                     *)
(***************************************************************************)

InstrumentScheduleNoticeFutureMessage ==
    [ exchangeId                : Sample(1),
      rootSymbol                : Sample(6),
      deliveryMonth             : Sample(1),
      deliveryYearFutures       : Sample(2),
      deliveryDay               : Sample(2),
      seriesStatus              : Sample(1),
      scheduledStatusChangeTime : Sample(6) ]

EncodeInstrumentScheduleNoticeFutureMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.deliveryDay
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeFutureMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET deliveryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~deliveryDay.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(deliveryDay.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ exchangeId                |-> exchangeId.value,
         rootSymbol                |-> rootSymbol.value,
         deliveryMonth             |-> deliveryMonth.value,
         deliveryYearFutures       |-> deliveryYearFutures.value,
         deliveryDay               |-> deliveryDay.value,
         seriesStatus              |-> seriesStatus.value,
         scheduledStatusChangeTime |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeFutureMessage ==
    [ exchangeId                |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth             |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures       |-> [i \in 1 .. 2 |-> 0],
      deliveryDay               |-> [i \in 1 .. 2 |-> 0],
      seriesStatus              |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Future Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeFutureMessage ==
    { ZeroInstrumentScheduleNoticeFutureMessage }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.deliveryDay = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeFutureMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Instrument Schedule Notice Strategy Message: 38 bytes                   *)
(***************************************************************************)

InstrumentScheduleNoticeStrategyMessage ==
    [ exchangeId                : Sample(1),
      strategySymbol            : Sample(30),
      seriesStatus              : Sample(1),
      scheduledStatusChangeTime : Sample(6) ]

EncodeInstrumentScheduleNoticeStrategyMessage(message) ==
    message.exchangeId
        \o message.strategySymbol
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeStrategyMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET strategySymbol == ReadBytes(exchangeId.rest, 30) IN IF ~strategySymbol.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(strategySymbol.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ exchangeId                |-> exchangeId.value,
         strategySymbol            |-> strategySymbol.value,
         seriesStatus              |-> seriesStatus.value,
         scheduledStatusChangeTime |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeStrategyMessage ==
    [ exchangeId                |-> [i \in 1 .. 1 |-> 0],
      strategySymbol            |-> [i \in 1 .. 30 |-> 0],
      seriesStatus              |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Strategy Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeStrategyMessage ==
    { ZeroInstrumentScheduleNoticeStrategyMessage }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.strategySymbol = one] : one \in Sample(30) }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeStrategyMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Instrument Schedule Notice Swap Future Message: 27 bytes                *)
(***************************************************************************)

InstrumentScheduleNoticeSwapFutureMessage ==
    [ exchangeId                : Sample(1),
      rootSymbol                : Sample(6),
      expiryMonthSwapFuture     : Sample(1),
      expiryYear                : Sample(2),
      expiryDay                 : Sample(2),
      tenor                     : Sample(2),
      fixedRateFractionPair     : Sample(6),
      seriesStatus              : Sample(1),
      scheduledStatusChangeTime : Sample(6) ]

EncodeInstrumentScheduleNoticeSwapFutureMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.seriesStatus
        \o message.scheduledStatusChangeTime

DecodeInstrumentScheduleNoticeSwapFutureMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET seriesStatus == ReadBytes(fixedRateFractionPair.rest, 1) IN IF ~seriesStatus.ok THEN Fail ELSE
    LET scheduledStatusChangeTime == ReadBytes(seriesStatus.rest, 6) IN IF ~scheduledStatusChangeTime.ok THEN Fail ELSE
    Ok([ exchangeId                |-> exchangeId.value,
         rootSymbol                |-> rootSymbol.value,
         expiryMonthSwapFuture     |-> expiryMonthSwapFuture.value,
         expiryYear                |-> expiryYear.value,
         expiryDay                 |-> expiryDay.value,
         tenor                     |-> tenor.value,
         fixedRateFractionPair     |-> fixedRateFractionPair.value,
         seriesStatus              |-> seriesStatus.value,
         scheduledStatusChangeTime |-> scheduledStatusChangeTime.value ], scheduledStatusChangeTime.rest)

ZeroInstrumentScheduleNoticeSwapFutureMessage ==
    [ exchangeId                |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture     |-> [i \in 1 .. 1 |-> 0],
      expiryYear                |-> [i \in 1 .. 2 |-> 0],
      expiryDay                 |-> [i \in 1 .. 2 |-> 0],
      tenor                     |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair     |-> [i \in 1 .. 6 |-> 0],
      seriesStatus              |-> [i \in 1 .. 1 |-> 0],
      scheduledStatusChangeTime |-> [i \in 1 .. 6 |-> 0] ]

(* Instrument Schedule Notice Swap Future Message at zero, then each field in turn at the values it is checked at *)
CheckedInstrumentScheduleNoticeSwapFutureMessage ==
    { ZeroInstrumentScheduleNoticeSwapFutureMessage }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.seriesStatus = one] : one \in Sample(1) }
        \cup { [ZeroInstrumentScheduleNoticeSwapFutureMessage EXCEPT !.scheduledStatusChangeTime = one] : one \in Sample(6) }

(***************************************************************************)
(* Option Quote Message: 47 bytes                                          *)
(***************************************************************************)

OptionQuoteMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      expiryMonth                       : Sample(1),
      filler1                           : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      bidPriceQuote                     : Sample(7),
      bidSize                           : Sample(5),
      askPriceQuote                     : Sample(7),
      askSize                           : Sample(5),
      secondFiller1                     : Sample(1),
      instrumentStatusMarker            : Sample(1) ]

EncodeOptionQuoteMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceInstrumentFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.askPriceQuote
        \o message.askSize
        \o message.secondFiller1
        \o message.instrumentStatusMarker

DecodeOptionQuoteMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceInstrumentFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(expiryDay.rest, 7) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(bidSize.rest, 7) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET secondFiller1 == ReadBytes(askSize.rest, 1) IN IF ~secondFiller1.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(secondFiller1.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         expiryMonth                       |-> expiryMonth.value,
         filler1                           |-> filler1.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         bidPriceQuote                     |-> bidPriceQuote.value,
         bidSize                           |-> bidSize.value,
         askPriceQuote                     |-> askPriceQuote.value,
         askSize                           |-> askSize.value,
         secondFiller1                     |-> secondFiller1.value,
         instrumentStatusMarker            |-> instrumentStatusMarker.value ], instrumentStatusMarker.rest)

ZeroOptionQuoteMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                       |-> [i \in 1 .. 1 |-> 0],
      filler1                           |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      bidPriceQuote                     |-> [i \in 1 .. 7 |-> 0],
      bidSize                           |-> [i \in 1 .. 5 |-> 0],
      askPriceQuote                     |-> [i \in 1 .. 7 |-> 0],
      askSize                           |-> [i \in 1 .. 5 |-> 0],
      secondFiller1                     |-> [i \in 1 .. 1 |-> 0],
      instrumentStatusMarker            |-> [i \in 1 .. 1 |-> 0] ]

(* Option Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionQuoteMessage ==
    { ZeroOptionQuoteMessage }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.bidPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.askPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.secondFiller1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Future Options Quote Message: 47 bytes                                  *)
(***************************************************************************)

FutureOptionsQuoteMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      contractMonthCode                 : Sample(1),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      callPutCode                       : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      bidPriceQuote                     : Sample(7),
      bidSize                           : Sample(5),
      askPriceQuote                     : Sample(7),
      askSize                           : Sample(5),
      instrumentStatusMarker            : Sample(1),
      filler1                           : Sample(1) ]

EncodeFutureOptionsQuoteMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.askPriceQuote
        \o message.askSize
        \o message.instrumentStatusMarker
        \o message.filler1

DecodeFutureOptionsQuoteMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(strikePriceInstrumentFractionPair.rest, 7) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(bidSize.rest, 7) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(askSize.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET filler1 == ReadBytes(instrumentStatusMarker.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         contractMonthCode                 |-> contractMonthCode.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         callPutCode                       |-> callPutCode.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         bidPriceQuote                     |-> bidPriceQuote.value,
         bidSize                           |-> bidSize.value,
         askPriceQuote                     |-> askPriceQuote.value,
         askSize                           |-> askSize.value,
         instrumentStatusMarker            |-> instrumentStatusMarker.value,
         filler1                           |-> filler1.value ], filler1.rest)

ZeroFutureOptionsQuoteMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                 |-> [i \in 1 .. 1 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      callPutCode                       |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      bidPriceQuote                     |-> [i \in 1 .. 7 |-> 0],
      bidSize                           |-> [i \in 1 .. 5 |-> 0],
      askPriceQuote                     |-> [i \in 1 .. 7 |-> 0],
      askSize                           |-> [i \in 1 .. 5 |-> 0],
      instrumentStatusMarker            |-> [i \in 1 .. 1 |-> 0],
      filler1                           |-> [i \in 1 .. 1 |-> 0] ]

(* Future Options Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsQuoteMessage ==
    { ZeroFutureOptionsQuoteMessage }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.bidPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.askPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsQuoteMessage EXCEPT !.filler1 = one] : one \in Sample(1) }

(***************************************************************************)
(* Futures Quote Message: 37 bytes                                         *)
(***************************************************************************)

FuturesQuoteMessage ==
    [ exchangeId                       : Sample(1),
      rootSymbol                       : Sample(6),
      deliveryMonth                    : Sample(1),
      deliveryYearFutures              : Sample(2),
      deliveryDay                      : Sample(2),
      bidPriceQuoteFuturesQuoteMessage : Sample(7),
      bidSize                          : Sample(5),
      askPriceQuoteFuturesQuoteMessage : Sample(7),
      askSize                          : Sample(5),
      instrumentStatusMarker           : Sample(1) ]

EncodeFuturesQuoteMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.deliveryDay
        \o message.bidPriceQuoteFuturesQuoteMessage
        \o message.bidSize
        \o message.askPriceQuoteFuturesQuoteMessage
        \o message.askSize
        \o message.instrumentStatusMarker

DecodeFuturesQuoteMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET deliveryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~deliveryDay.ok THEN Fail ELSE
    LET bidPriceQuoteFuturesQuoteMessage == ReadBytes(deliveryDay.rest, 7) IN IF ~bidPriceQuoteFuturesQuoteMessage.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuoteFuturesQuoteMessage.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceQuoteFuturesQuoteMessage == ReadBytes(bidSize.rest, 7) IN IF ~askPriceQuoteFuturesQuoteMessage.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuoteFuturesQuoteMessage.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(askSize.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    Ok([ exchangeId                       |-> exchangeId.value,
         rootSymbol                       |-> rootSymbol.value,
         deliveryMonth                    |-> deliveryMonth.value,
         deliveryYearFutures              |-> deliveryYearFutures.value,
         deliveryDay                      |-> deliveryDay.value,
         bidPriceQuoteFuturesQuoteMessage |-> bidPriceQuoteFuturesQuoteMessage.value,
         bidSize                          |-> bidSize.value,
         askPriceQuoteFuturesQuoteMessage |-> askPriceQuoteFuturesQuoteMessage.value,
         askSize                          |-> askSize.value,
         instrumentStatusMarker           |-> instrumentStatusMarker.value ], instrumentStatusMarker.rest)

ZeroFuturesQuoteMessage ==
    [ exchangeId                       |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                       |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth                    |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures              |-> [i \in 1 .. 2 |-> 0],
      deliveryDay                      |-> [i \in 1 .. 2 |-> 0],
      bidPriceQuoteFuturesQuoteMessage |-> [i \in 1 .. 7 |-> 0],
      bidSize                          |-> [i \in 1 .. 5 |-> 0],
      askPriceQuoteFuturesQuoteMessage |-> [i \in 1 .. 7 |-> 0],
      askSize                          |-> [i \in 1 .. 5 |-> 0],
      instrumentStatusMarker           |-> [i \in 1 .. 1 |-> 0] ]

(* Futures Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesQuoteMessage ==
    { ZeroFuturesQuoteMessage }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.deliveryDay = one] : one \in Sample(2) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.bidPriceQuoteFuturesQuoteMessage = one] : one \in Sample(7) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.askPriceQuoteFuturesQuoteMessage = one] : one \in Sample(7) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Strategy Quote Message: 58 bytes                                        *)
(***************************************************************************)

StrategyQuoteMessage ==
    [ exchangeId                        : Sample(1),
      symbol                            : Sample(30),
      bidPriceSign                      : Sample(1),
      bidPriceQuoteStrategyQuoteMessage : Sample(7),
      bidSize                           : Sample(5),
      askPriceSign                      : Sample(1),
      askPriceQuoteStrategyQuoteMessage : Sample(7),
      askSize                           : Sample(5),
      instrumentStatusMarker            : Sample(1) ]

EncodeStrategyQuoteMessage(message) ==
    message.exchangeId
        \o message.symbol
        \o message.bidPriceSign
        \o message.bidPriceQuoteStrategyQuoteMessage
        \o message.bidSize
        \o message.askPriceSign
        \o message.askPriceQuoteStrategyQuoteMessage
        \o message.askSize
        \o message.instrumentStatusMarker

DecodeStrategyQuoteMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(symbol.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPriceQuoteStrategyQuoteMessage == ReadBytes(bidPriceSign.rest, 7) IN IF ~bidPriceQuoteStrategyQuoteMessage.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuoteStrategyQuoteMessage.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(bidSize.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPriceQuoteStrategyQuoteMessage == ReadBytes(askPriceSign.rest, 7) IN IF ~askPriceQuoteStrategyQuoteMessage.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuoteStrategyQuoteMessage.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(askSize.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         symbol                            |-> symbol.value,
         bidPriceSign                      |-> bidPriceSign.value,
         bidPriceQuoteStrategyQuoteMessage |-> bidPriceQuoteStrategyQuoteMessage.value,
         bidSize                           |-> bidSize.value,
         askPriceSign                      |-> askPriceSign.value,
         askPriceQuoteStrategyQuoteMessage |-> askPriceQuoteStrategyQuoteMessage.value,
         askSize                           |-> askSize.value,
         instrumentStatusMarker            |-> instrumentStatusMarker.value ], instrumentStatusMarker.rest)

ZeroStrategyQuoteMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      symbol                            |-> [i \in 1 .. 30 |-> 0],
      bidPriceSign                      |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuoteStrategyQuoteMessage |-> [i \in 1 .. 7 |-> 0],
      bidSize                           |-> [i \in 1 .. 5 |-> 0],
      askPriceSign                      |-> [i \in 1 .. 1 |-> 0],
      askPriceQuoteStrategyQuoteMessage |-> [i \in 1 .. 7 |-> 0],
      askSize                           |-> [i \in 1 .. 5 |-> 0],
      instrumentStatusMarker            |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyQuoteMessage ==
    { ZeroStrategyQuoteMessage }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.bidPriceQuoteStrategyQuoteMessage = one] : one \in Sample(7) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.askPriceQuoteStrategyQuoteMessage = one] : one \in Sample(7) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategyQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Swap Future Quote Message: 45 bytes                                     *)
(***************************************************************************)

SwapFutureQuoteMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbolSwapFuture              : Sample(6),
      expiryMonthSwapFuture             : Sample(1),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      tenor                             : Sample(2),
      fixedRateFractionPair             : Sample(6),
      bidPriceQuoteFuturesQuoteMessage  : Sample(7),
      bidSize                           : Sample(5),
      askPriceQuoteStrategyQuoteMessage : Sample(7),
      askSize                           : Sample(5),
      instrumentStatusMarker            : Sample(1) ]

EncodeSwapFutureQuoteMessage(message) ==
    message.exchangeId
        \o message.rootSymbolSwapFuture
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.bidPriceQuoteFuturesQuoteMessage
        \o message.bidSize
        \o message.askPriceQuoteStrategyQuoteMessage
        \o message.askSize
        \o message.instrumentStatusMarker

DecodeSwapFutureQuoteMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbolSwapFuture == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbolSwapFuture.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbolSwapFuture.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET bidPriceQuoteFuturesQuoteMessage == ReadBytes(fixedRateFractionPair.rest, 7) IN IF ~bidPriceQuoteFuturesQuoteMessage.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuoteFuturesQuoteMessage.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceQuoteStrategyQuoteMessage == ReadBytes(bidSize.rest, 7) IN IF ~askPriceQuoteStrategyQuoteMessage.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuoteStrategyQuoteMessage.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(askSize.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbolSwapFuture              |-> rootSymbolSwapFuture.value,
         expiryMonthSwapFuture             |-> expiryMonthSwapFuture.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         tenor                             |-> tenor.value,
         fixedRateFractionPair             |-> fixedRateFractionPair.value,
         bidPriceQuoteFuturesQuoteMessage  |-> bidPriceQuoteFuturesQuoteMessage.value,
         bidSize                           |-> bidSize.value,
         askPriceQuoteStrategyQuoteMessage |-> askPriceQuoteStrategyQuoteMessage.value,
         askSize                           |-> askSize.value,
         instrumentStatusMarker            |-> instrumentStatusMarker.value ], instrumentStatusMarker.rest)

ZeroSwapFutureQuoteMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbolSwapFuture              |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture             |-> [i \in 1 .. 1 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      tenor                             |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair             |-> [i \in 1 .. 6 |-> 0],
      bidPriceQuoteFuturesQuoteMessage  |-> [i \in 1 .. 7 |-> 0],
      bidSize                           |-> [i \in 1 .. 5 |-> 0],
      askPriceQuoteStrategyQuoteMessage |-> [i \in 1 .. 7 |-> 0],
      askSize                           |-> [i \in 1 .. 5 |-> 0],
      instrumentStatusMarker            |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Future Quote Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureQuoteMessage ==
    { ZeroSwapFutureQuoteMessage }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.rootSymbolSwapFuture = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.bidPriceQuoteFuturesQuoteMessage = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.askPriceQuoteStrategyQuoteMessage = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroSwapFutureQuoteMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }

(***************************************************************************)
(* Option Market Depth Trading Instrument: 29 bytes                        *)
(***************************************************************************)

OptionMarketDepthTradingInstrument ==
    [ levelOfMarketDepth : Sample(1),
      bidPriceQuote      : Sample(7),
      bidSize            : Sample(5),
      numberOfBidOrders  : Sample(2),
      askPriceQuote      : Sample(7),
      askSize            : Sample(5),
      numberOfAskOrders  : Sample(2) ]

EncodeOptionMarketDepthTradingInstrument(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceQuote
        \o message.askSize
        \o message.numberOfAskOrders

DecodeOptionMarketDepthTradingInstrument(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(levelOfMarketDepth.rest, 7) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(numberOfBidOrders.rest, 7) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth |-> levelOfMarketDepth.value,
         bidPriceQuote      |-> bidPriceQuote.value,
         bidSize            |-> bidSize.value,
         numberOfBidOrders  |-> numberOfBidOrders.value,
         askPriceQuote      |-> askPriceQuote.value,
         askSize            |-> askSize.value,
         numberOfAskOrders  |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroOptionMarketDepthTradingInstrument ==
    [ levelOfMarketDepth |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote      |-> [i \in 1 .. 7 |-> 0],
      bidSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders  |-> [i \in 1 .. 2 |-> 0],
      askPriceQuote      |-> [i \in 1 .. 7 |-> 0],
      askSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders  |-> [i \in 1 .. 2 |-> 0] ]

(* Option Market Depth Trading Instrument at zero, then each field in turn at the values it is checked at *)
CheckedOptionMarketDepthTradingInstrument ==
    { ZeroOptionMarketDepthTradingInstrument }
        \cup { [ZeroOptionMarketDepthTradingInstrument EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthTradingInstrument EXCEPT !.bidPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroOptionMarketDepthTradingInstrument EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionMarketDepthTradingInstrument EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroOptionMarketDepthTradingInstrument EXCEPT !.askPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroOptionMarketDepthTradingInstrument EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionMarketDepthTradingInstrument EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Option Market Depth Trading Instrument, written one after another *)
RECURSIVE EncodeOptionMarketDepthTradingInstrumentList(_)
EncodeOptionMarketDepthTradingInstrumentList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOptionMarketDepthTradingInstrument(Head(messages)) \o EncodeOptionMarketDepthTradingInstrumentList(Tail(messages))

(* As many Option Market Depth Trading Instrument as the field that counts them says *)
RECURSIVE ReadOptionMarketDepthTradingInstrumentList(_, _)
ReadOptionMarketDepthTradingInstrumentList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOptionMarketDepthTradingInstrument(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOptionMarketDepthTradingInstrumentList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Option Market Depth Trading Instrument of each kind, for the lists that carry them *)
OneOptionMarketDepthTradingInstrument == { ZeroOptionMarketDepthTradingInstrument }

(***************************************************************************)
(* Option Market Depth Message                                             *)
(***************************************************************************)

OptionMarketDepthMessage ==
    [ exchangeId                         : Sample(1),
      rootSymbol                         : Sample(6),
      expiryMonth                        : Sample(1),
      filler1                            : Sample(1),
      strikePriceInstrumentFractionPair  : Sample(8),
      expiryYear                         : Sample(2),
      expiryDay                          : Sample(2),
      instrumentStatusMarker             : Sample(1),
      optionMarketDepthTradingInstrument : SampleLists(OneOptionMarketDepthTradingInstrument) ]

EncodeOptionMarketDepthMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceInstrumentFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.optionMarketDepthTradingInstrument), 1)
        \o EncodeOptionMarketDepthTradingInstrumentList(message.optionMarketDepthTradingInstrument)

DecodeOptionMarketDepthMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceInstrumentFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(expiryDay.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET optionMarketDepthTradingInstrument == ReadOptionMarketDepthTradingInstrumentList(numberOfLevel.rest, numberOfLevel.value) IN IF ~optionMarketDepthTradingInstrument.ok THEN Fail ELSE
    Ok([ exchangeId                         |-> exchangeId.value,
         rootSymbol                         |-> rootSymbol.value,
         expiryMonth                        |-> expiryMonth.value,
         filler1                            |-> filler1.value,
         strikePriceInstrumentFractionPair  |-> strikePriceInstrumentFractionPair.value,
         expiryYear                         |-> expiryYear.value,
         expiryDay                          |-> expiryDay.value,
         instrumentStatusMarker             |-> instrumentStatusMarker.value,
         optionMarketDepthTradingInstrument |-> optionMarketDepthTradingInstrument.value ], optionMarketDepthTradingInstrument.rest)

ZeroOptionMarketDepthMessage ==
    [ exchangeId                         |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                         |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                        |-> [i \in 1 .. 1 |-> 0],
      filler1                            |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair  |-> [i \in 1 .. 8 |-> 0],
      expiryYear                         |-> [i \in 1 .. 2 |-> 0],
      expiryDay                          |-> [i \in 1 .. 2 |-> 0],
      instrumentStatusMarker             |-> [i \in 1 .. 1 |-> 0],
      optionMarketDepthTradingInstrument |-> << >> ]

(* Option Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionMarketDepthMessage ==
    { ZeroOptionMarketDepthMessage }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionMarketDepthMessage EXCEPT !.optionMarketDepthTradingInstrument = one] : one \in SampleLists(OneOptionMarketDepthTradingInstrument) }

(***************************************************************************)
(* Future Options Market Depth Trading Instrument: 29 bytes                *)
(***************************************************************************)

FutureOptionsMarketDepthTradingInstrument ==
    [ levelOfMarketDepth : Sample(1),
      bidPriceQuote      : Sample(7),
      bidSize            : Sample(5),
      numberOfBidOrders  : Sample(2),
      askPriceQuote      : Sample(7),
      askSize            : Sample(5),
      numberOfAskOrders  : Sample(2) ]

EncodeFutureOptionsMarketDepthTradingInstrument(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceQuote
        \o message.askSize
        \o message.numberOfAskOrders

DecodeFutureOptionsMarketDepthTradingInstrument(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(levelOfMarketDepth.rest, 7) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(numberOfBidOrders.rest, 7) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth |-> levelOfMarketDepth.value,
         bidPriceQuote      |-> bidPriceQuote.value,
         bidSize            |-> bidSize.value,
         numberOfBidOrders  |-> numberOfBidOrders.value,
         askPriceQuote      |-> askPriceQuote.value,
         askSize            |-> askSize.value,
         numberOfAskOrders  |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroFutureOptionsMarketDepthTradingInstrument ==
    [ levelOfMarketDepth |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote      |-> [i \in 1 .. 7 |-> 0],
      bidSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders  |-> [i \in 1 .. 2 |-> 0],
      askPriceQuote      |-> [i \in 1 .. 7 |-> 0],
      askSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders  |-> [i \in 1 .. 2 |-> 0] ]

(* Future Options Market Depth Trading Instrument at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsMarketDepthTradingInstrument ==
    { ZeroFutureOptionsMarketDepthTradingInstrument }
        \cup { [ZeroFutureOptionsMarketDepthTradingInstrument EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsMarketDepthTradingInstrument EXCEPT !.bidPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsMarketDepthTradingInstrument EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsMarketDepthTradingInstrument EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsMarketDepthTradingInstrument EXCEPT !.askPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsMarketDepthTradingInstrument EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsMarketDepthTradingInstrument EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Future Options Market Depth Trading Instrument, written one after another *)
RECURSIVE EncodeFutureOptionsMarketDepthTradingInstrumentList(_)
EncodeFutureOptionsMarketDepthTradingInstrumentList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFutureOptionsMarketDepthTradingInstrument(Head(messages)) \o EncodeFutureOptionsMarketDepthTradingInstrumentList(Tail(messages))

(* As many Future Options Market Depth Trading Instrument as the field that counts them says *)
RECURSIVE ReadFutureOptionsMarketDepthTradingInstrumentList(_, _)
ReadFutureOptionsMarketDepthTradingInstrumentList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFutureOptionsMarketDepthTradingInstrument(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFutureOptionsMarketDepthTradingInstrumentList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Future Options Market Depth Trading Instrument of each kind, for the lists that carry them *)
OneFutureOptionsMarketDepthTradingInstrument == { ZeroFutureOptionsMarketDepthTradingInstrument }

(***************************************************************************)
(* Future Options Market Depth Message                                     *)
(***************************************************************************)

FutureOptionsMarketDepthMessage ==
    [ exchangeId                                : Sample(1),
      rootSymbol                                : Sample(6),
      contractMonthCode                         : Sample(1),
      expiryYear                                : Sample(2),
      expiryDay                                 : Sample(2),
      callPutCode                               : Sample(1),
      strikePriceInstrumentFractionPair         : Sample(8),
      instrumentStatusMarker                    : Sample(1),
      futureOptionsMarketDepthTradingInstrument : SampleLists(OneFutureOptionsMarketDepthTradingInstrument) ]

EncodeFutureOptionsMarketDepthMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.futureOptionsMarketDepthTradingInstrument), 1)
        \o EncodeFutureOptionsMarketDepthTradingInstrumentList(message.futureOptionsMarketDepthTradingInstrument)

DecodeFutureOptionsMarketDepthMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(strikePriceInstrumentFractionPair.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET futureOptionsMarketDepthTradingInstrument == ReadFutureOptionsMarketDepthTradingInstrumentList(numberOfLevel.rest, numberOfLevel.value) IN IF ~futureOptionsMarketDepthTradingInstrument.ok THEN Fail ELSE
    Ok([ exchangeId                                |-> exchangeId.value,
         rootSymbol                                |-> rootSymbol.value,
         contractMonthCode                         |-> contractMonthCode.value,
         expiryYear                                |-> expiryYear.value,
         expiryDay                                 |-> expiryDay.value,
         callPutCode                               |-> callPutCode.value,
         strikePriceInstrumentFractionPair         |-> strikePriceInstrumentFractionPair.value,
         instrumentStatusMarker                    |-> instrumentStatusMarker.value,
         futureOptionsMarketDepthTradingInstrument |-> futureOptionsMarketDepthTradingInstrument.value ], futureOptionsMarketDepthTradingInstrument.rest)

ZeroFutureOptionsMarketDepthMessage ==
    [ exchangeId                                |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                                |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                         |-> [i \in 1 .. 1 |-> 0],
      expiryYear                                |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                 |-> [i \in 1 .. 2 |-> 0],
      callPutCode                               |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair         |-> [i \in 1 .. 8 |-> 0],
      instrumentStatusMarker                    |-> [i \in 1 .. 1 |-> 0],
      futureOptionsMarketDepthTradingInstrument |-> << >> ]

(* Future Options Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsMarketDepthMessage ==
    { ZeroFutureOptionsMarketDepthMessage }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsMarketDepthMessage EXCEPT !.futureOptionsMarketDepthTradingInstrument = one] : one \in SampleLists(OneFutureOptionsMarketDepthTradingInstrument) }

(***************************************************************************)
(* Futures Market Depth Trading Instrument: 29 bytes                       *)
(***************************************************************************)

FuturesMarketDepthTradingInstrument ==
    [ levelOfMarketDepth                                      : Sample(1),
      bidPriceQuoteFuturesMarketDepthTradingInstrument        : Sample(7),
      bidSize                                                 : Sample(5),
      numberOfBidOrders                                       : Sample(2),
      askPriceFuturesDepthFuturesMarketDepthTradingInstrument : Sample(7),
      askSize                                                 : Sample(5),
      numberOfAskOrders                                       : Sample(2) ]

EncodeFuturesMarketDepthTradingInstrument(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceQuoteFuturesMarketDepthTradingInstrument
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceFuturesDepthFuturesMarketDepthTradingInstrument
        \o message.askSize
        \o message.numberOfAskOrders

DecodeFuturesMarketDepthTradingInstrument(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceQuoteFuturesMarketDepthTradingInstrument == ReadBytes(levelOfMarketDepth.rest, 7) IN IF ~bidPriceQuoteFuturesMarketDepthTradingInstrument.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuoteFuturesMarketDepthTradingInstrument.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceFuturesDepthFuturesMarketDepthTradingInstrument == ReadBytes(numberOfBidOrders.rest, 7) IN IF ~askPriceFuturesDepthFuturesMarketDepthTradingInstrument.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceFuturesDepthFuturesMarketDepthTradingInstrument.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ levelOfMarketDepth                                      |-> levelOfMarketDepth.value,
         bidPriceQuoteFuturesMarketDepthTradingInstrument        |-> bidPriceQuoteFuturesMarketDepthTradingInstrument.value,
         bidSize                                                 |-> bidSize.value,
         numberOfBidOrders                                       |-> numberOfBidOrders.value,
         askPriceFuturesDepthFuturesMarketDepthTradingInstrument |-> askPriceFuturesDepthFuturesMarketDepthTradingInstrument.value,
         askSize                                                 |-> askSize.value,
         numberOfAskOrders                                       |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroFuturesMarketDepthTradingInstrument ==
    [ levelOfMarketDepth                                      |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuoteFuturesMarketDepthTradingInstrument        |-> [i \in 1 .. 7 |-> 0],
      bidSize                                                 |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders                                       |-> [i \in 1 .. 2 |-> 0],
      askPriceFuturesDepthFuturesMarketDepthTradingInstrument |-> [i \in 1 .. 7 |-> 0],
      askSize                                                 |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders                                       |-> [i \in 1 .. 2 |-> 0] ]

(* Futures Market Depth Trading Instrument at zero, then each field in turn at the values it is checked at *)
CheckedFuturesMarketDepthTradingInstrument ==
    { ZeroFuturesMarketDepthTradingInstrument }
        \cup { [ZeroFuturesMarketDepthTradingInstrument EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesMarketDepthTradingInstrument EXCEPT !.bidPriceQuoteFuturesMarketDepthTradingInstrument = one] : one \in Sample(7) }
        \cup { [ZeroFuturesMarketDepthTradingInstrument EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesMarketDepthTradingInstrument EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroFuturesMarketDepthTradingInstrument EXCEPT !.askPriceFuturesDepthFuturesMarketDepthTradingInstrument = one] : one \in Sample(7) }
        \cup { [ZeroFuturesMarketDepthTradingInstrument EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesMarketDepthTradingInstrument EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Futures Market Depth Trading Instrument, written one after another *)
RECURSIVE EncodeFuturesMarketDepthTradingInstrumentList(_)
EncodeFuturesMarketDepthTradingInstrumentList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeFuturesMarketDepthTradingInstrument(Head(messages)) \o EncodeFuturesMarketDepthTradingInstrumentList(Tail(messages))

(* As many Futures Market Depth Trading Instrument as the field that counts them says *)
RECURSIVE ReadFuturesMarketDepthTradingInstrumentList(_, _)
ReadFuturesMarketDepthTradingInstrumentList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeFuturesMarketDepthTradingInstrument(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadFuturesMarketDepthTradingInstrumentList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Futures Market Depth Trading Instrument of each kind, for the lists that carry them *)
OneFuturesMarketDepthTradingInstrument == { ZeroFuturesMarketDepthTradingInstrument }

(***************************************************************************)
(* Futures Market Depth Message                                            *)
(***************************************************************************)

FuturesMarketDepthMessage ==
    [ exchangeId                          : Sample(1),
      rootSymbol                          : Sample(6),
      deliveryMonth                       : Sample(1),
      deliveryYearFutures                 : Sample(2),
      deliveryDay                         : Sample(2),
      instrumentStatusMarker              : Sample(1),
      futuresMarketDepthTradingInstrument : SampleLists(OneFuturesMarketDepthTradingInstrument) ]

EncodeFuturesMarketDepthMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.deliveryDay
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.futuresMarketDepthTradingInstrument), 1)
        \o EncodeFuturesMarketDepthTradingInstrumentList(message.futuresMarketDepthTradingInstrument)

DecodeFuturesMarketDepthMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET deliveryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~deliveryDay.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(deliveryDay.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET futuresMarketDepthTradingInstrument == ReadFuturesMarketDepthTradingInstrumentList(numberOfLevel.rest, numberOfLevel.value) IN IF ~futuresMarketDepthTradingInstrument.ok THEN Fail ELSE
    Ok([ exchangeId                          |-> exchangeId.value,
         rootSymbol                          |-> rootSymbol.value,
         deliveryMonth                       |-> deliveryMonth.value,
         deliveryYearFutures                 |-> deliveryYearFutures.value,
         deliveryDay                         |-> deliveryDay.value,
         instrumentStatusMarker              |-> instrumentStatusMarker.value,
         futuresMarketDepthTradingInstrument |-> futuresMarketDepthTradingInstrument.value ], futuresMarketDepthTradingInstrument.rest)

ZeroFuturesMarketDepthMessage ==
    [ exchangeId                          |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                          |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth                       |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures                 |-> [i \in 1 .. 2 |-> 0],
      deliveryDay                         |-> [i \in 1 .. 2 |-> 0],
      instrumentStatusMarker              |-> [i \in 1 .. 1 |-> 0],
      futuresMarketDepthTradingInstrument |-> << >> ]

(* Futures Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesMarketDepthMessage ==
    { ZeroFuturesMarketDepthMessage }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.deliveryDay = one] : one \in Sample(2) }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroFuturesMarketDepthMessage EXCEPT !.futuresMarketDepthTradingInstrument = one] : one \in SampleLists(OneFuturesMarketDepthTradingInstrument) }

(***************************************************************************)
(* Strategy Market Depth Trading Instrument: 31 bytes                      *)
(***************************************************************************)

StrategyMarketDepthTradingInstrument ==
    [ levelOfMarketDepth : Sample(1),
      bidPriceSign       : Sample(1),
      bidPriceQuote      : Sample(7),
      bidSize            : Sample(5),
      numberOfBidOrders  : Sample(2),
      askPriceSign       : Sample(1),
      askPriceQuote      : Sample(7),
      askSize            : Sample(5),
      numberOfAskOrders  : Sample(2) ]

EncodeStrategyMarketDepthTradingInstrument(message) ==
    message.levelOfMarketDepth
        \o message.bidPriceSign
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceSign
        \o message.askPriceQuote
        \o message.askSize
        \o message.numberOfAskOrders

DecodeStrategyMarketDepthTradingInstrument(bytes) ==
    LET levelOfMarketDepth == ReadBytes(bytes, 1) IN IF ~levelOfMarketDepth.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(levelOfMarketDepth.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(bidPriceSign.rest, 7) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(numberOfBidOrders.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(askPriceSign.rest, 7) IN IF ~askPriceQuote.ok THEN Fail ELSE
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

ZeroStrategyMarketDepthTradingInstrument ==
    [ levelOfMarketDepth |-> [i \in 1 .. 1 |-> 0],
      bidPriceSign       |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote      |-> [i \in 1 .. 7 |-> 0],
      bidSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders  |-> [i \in 1 .. 2 |-> 0],
      askPriceSign       |-> [i \in 1 .. 1 |-> 0],
      askPriceQuote      |-> [i \in 1 .. 7 |-> 0],
      askSize            |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders  |-> [i \in 1 .. 2 |-> 0] ]

(* Strategy Market Depth Trading Instrument at zero, then each field in turn at the values it is checked at *)
CheckedStrategyMarketDepthTradingInstrument ==
    { ZeroStrategyMarketDepthTradingInstrument }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.levelOfMarketDepth = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.bidPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.askPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategyMarketDepthTradingInstrument EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Strategy Market Depth Trading Instrument, written one after another *)
RECURSIVE EncodeStrategyMarketDepthTradingInstrumentList(_)
EncodeStrategyMarketDepthTradingInstrumentList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStrategyMarketDepthTradingInstrument(Head(messages)) \o EncodeStrategyMarketDepthTradingInstrumentList(Tail(messages))

(* As many Strategy Market Depth Trading Instrument as the field that counts them says *)
RECURSIVE ReadStrategyMarketDepthTradingInstrumentList(_, _)
ReadStrategyMarketDepthTradingInstrumentList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStrategyMarketDepthTradingInstrument(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStrategyMarketDepthTradingInstrumentList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Strategy Market Depth Trading Instrument of each kind, for the lists that carry them *)
OneStrategyMarketDepthTradingInstrument == { ZeroStrategyMarketDepthTradingInstrument }

(***************************************************************************)
(* Strategy Market Depth Message                                           *)
(***************************************************************************)

StrategyMarketDepthMessage ==
    [ exchangeId                           : Sample(1),
      symbol                               : Sample(30),
      instrumentStatusMarker               : Sample(1),
      strategyMarketDepthTradingInstrument : SampleLists(OneStrategyMarketDepthTradingInstrument) ]

EncodeStrategyMarketDepthMessage(message) ==
    message.exchangeId
        \o message.symbol
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.strategyMarketDepthTradingInstrument), 1)
        \o EncodeStrategyMarketDepthTradingInstrumentList(message.strategyMarketDepthTradingInstrument)

DecodeStrategyMarketDepthMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(symbol.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET strategyMarketDepthTradingInstrument == ReadStrategyMarketDepthTradingInstrumentList(numberOfLevel.rest, numberOfLevel.value) IN IF ~strategyMarketDepthTradingInstrument.ok THEN Fail ELSE
    Ok([ exchangeId                           |-> exchangeId.value,
         symbol                               |-> symbol.value,
         instrumentStatusMarker               |-> instrumentStatusMarker.value,
         strategyMarketDepthTradingInstrument |-> strategyMarketDepthTradingInstrument.value ], strategyMarketDepthTradingInstrument.rest)

ZeroStrategyMarketDepthMessage ==
    [ exchangeId                           |-> [i \in 1 .. 1 |-> 0],
      symbol                               |-> [i \in 1 .. 30 |-> 0],
      instrumentStatusMarker               |-> [i \in 1 .. 1 |-> 0],
      strategyMarketDepthTradingInstrument |-> << >> ]

(* Strategy Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyMarketDepthMessage ==
    { ZeroStrategyMarketDepthMessage }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroStrategyMarketDepthMessage EXCEPT !.strategyMarketDepthTradingInstrument = one] : one \in SampleLists(OneStrategyMarketDepthTradingInstrument) }

(***************************************************************************)
(* Swap Future Market Depth Trading Instrument: 29 bytes                   *)
(***************************************************************************)

SwapFutureMarketDepthTradingInstrument ==
    [ level             : Sample(1),
      bidPriceQuote     : Sample(7),
      bidSize           : Sample(5),
      numberOfBidOrders : Sample(2),
      askPriceQuote     : Sample(7),
      askSize           : Sample(5),
      numberOfAskOrders : Sample(2) ]

EncodeSwapFutureMarketDepthTradingInstrument(message) ==
    message.level
        \o message.bidPriceQuote
        \o message.bidSize
        \o message.numberOfBidOrders
        \o message.askPriceQuote
        \o message.askSize
        \o message.numberOfAskOrders

DecodeSwapFutureMarketDepthTradingInstrument(bytes) ==
    LET level == ReadBytes(bytes, 1) IN IF ~level.ok THEN Fail ELSE
    LET bidPriceQuote == ReadBytes(level.rest, 7) IN IF ~bidPriceQuote.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceQuote.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET numberOfBidOrders == ReadBytes(bidSize.rest, 2) IN IF ~numberOfBidOrders.ok THEN Fail ELSE
    LET askPriceQuote == ReadBytes(numberOfBidOrders.rest, 7) IN IF ~askPriceQuote.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceQuote.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET numberOfAskOrders == ReadBytes(askSize.rest, 2) IN IF ~numberOfAskOrders.ok THEN Fail ELSE
    Ok([ level             |-> level.value,
         bidPriceQuote     |-> bidPriceQuote.value,
         bidSize           |-> bidSize.value,
         numberOfBidOrders |-> numberOfBidOrders.value,
         askPriceQuote     |-> askPriceQuote.value,
         askSize           |-> askSize.value,
         numberOfAskOrders |-> numberOfAskOrders.value ], numberOfAskOrders.rest)

ZeroSwapFutureMarketDepthTradingInstrument ==
    [ level             |-> [i \in 1 .. 1 |-> 0],
      bidPriceQuote     |-> [i \in 1 .. 7 |-> 0],
      bidSize           |-> [i \in 1 .. 5 |-> 0],
      numberOfBidOrders |-> [i \in 1 .. 2 |-> 0],
      askPriceQuote     |-> [i \in 1 .. 7 |-> 0],
      askSize           |-> [i \in 1 .. 5 |-> 0],
      numberOfAskOrders |-> [i \in 1 .. 2 |-> 0] ]

(* Swap Future Market Depth Trading Instrument at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureMarketDepthTradingInstrument ==
    { ZeroSwapFutureMarketDepthTradingInstrument }
        \cup { [ZeroSwapFutureMarketDepthTradingInstrument EXCEPT !.level = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureMarketDepthTradingInstrument EXCEPT !.bidPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureMarketDepthTradingInstrument EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroSwapFutureMarketDepthTradingInstrument EXCEPT !.numberOfBidOrders = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureMarketDepthTradingInstrument EXCEPT !.askPriceQuote = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureMarketDepthTradingInstrument EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroSwapFutureMarketDepthTradingInstrument EXCEPT !.numberOfAskOrders = one] : one \in Sample(2) }

(* A run of Swap Future Market Depth Trading Instrument, written one after another *)
RECURSIVE EncodeSwapFutureMarketDepthTradingInstrumentList(_)
EncodeSwapFutureMarketDepthTradingInstrumentList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeSwapFutureMarketDepthTradingInstrument(Head(messages)) \o EncodeSwapFutureMarketDepthTradingInstrumentList(Tail(messages))

(* As many Swap Future Market Depth Trading Instrument as the field that counts them says *)
RECURSIVE ReadSwapFutureMarketDepthTradingInstrumentList(_, _)
ReadSwapFutureMarketDepthTradingInstrumentList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeSwapFutureMarketDepthTradingInstrument(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadSwapFutureMarketDepthTradingInstrumentList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Swap Future Market Depth Trading Instrument of each kind, for the lists that carry them *)
OneSwapFutureMarketDepthTradingInstrument == { ZeroSwapFutureMarketDepthTradingInstrument }

(***************************************************************************)
(* Swap Future Market Depth Message                                        *)
(***************************************************************************)

SwapFutureMarketDepthMessage ==
    [ exchangeId                             : Sample(1),
      rootSymbolSwapFuture                   : Sample(6),
      expiryMonthSwapFuture                  : Sample(1),
      expiryYear                             : Sample(2),
      expiryDay                              : Sample(2),
      tenor                                  : Sample(2),
      fixedRateFractionPair                  : Sample(6),
      instrumentStatusMarker                 : Sample(1),
      swapFutureMarketDepthTradingInstrument : SampleLists(OneSwapFutureMarketDepthTradingInstrument) ]

EncodeSwapFutureMarketDepthMessage(message) ==
    message.exchangeId
        \o message.rootSymbolSwapFuture
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.instrumentStatusMarker
        \o EncodeDigits(Len(message.swapFutureMarketDepthTradingInstrument), 1)
        \o EncodeSwapFutureMarketDepthTradingInstrumentList(message.swapFutureMarketDepthTradingInstrument)

DecodeSwapFutureMarketDepthMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbolSwapFuture == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbolSwapFuture.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbolSwapFuture.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET instrumentStatusMarker == ReadBytes(fixedRateFractionPair.rest, 1) IN IF ~instrumentStatusMarker.ok THEN Fail ELSE
    LET numberOfLevel == ReadDigits(instrumentStatusMarker.rest, 1) IN IF ~numberOfLevel.ok THEN Fail ELSE
    LET swapFutureMarketDepthTradingInstrument == ReadSwapFutureMarketDepthTradingInstrumentList(numberOfLevel.rest, numberOfLevel.value) IN IF ~swapFutureMarketDepthTradingInstrument.ok THEN Fail ELSE
    Ok([ exchangeId                             |-> exchangeId.value,
         rootSymbolSwapFuture                   |-> rootSymbolSwapFuture.value,
         expiryMonthSwapFuture                  |-> expiryMonthSwapFuture.value,
         expiryYear                             |-> expiryYear.value,
         expiryDay                              |-> expiryDay.value,
         tenor                                  |-> tenor.value,
         fixedRateFractionPair                  |-> fixedRateFractionPair.value,
         instrumentStatusMarker                 |-> instrumentStatusMarker.value,
         swapFutureMarketDepthTradingInstrument |-> swapFutureMarketDepthTradingInstrument.value ], swapFutureMarketDepthTradingInstrument.rest)

ZeroSwapFutureMarketDepthMessage ==
    [ exchangeId                             |-> [i \in 1 .. 1 |-> 0],
      rootSymbolSwapFuture                   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture                  |-> [i \in 1 .. 1 |-> 0],
      expiryYear                             |-> [i \in 1 .. 2 |-> 0],
      expiryDay                              |-> [i \in 1 .. 2 |-> 0],
      tenor                                  |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair                  |-> [i \in 1 .. 6 |-> 0],
      instrumentStatusMarker                 |-> [i \in 1 .. 1 |-> 0],
      swapFutureMarketDepthTradingInstrument |-> << >> ]

(* Swap Future Market Depth Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureMarketDepthMessage ==
    { ZeroSwapFutureMarketDepthMessage }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.rootSymbolSwapFuture = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.instrumentStatusMarker = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureMarketDepthMessage EXCEPT !.swapFutureMarketDepthTradingInstrument = one] : one \in SampleLists(OneSwapFutureMarketDepthTradingInstrument) }

(***************************************************************************)
(* Option Trade Cancellation Message: 68 bytes                             *)
(***************************************************************************)

OptionTradeCancellationMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      expiryMonth                       : Sample(1),
      filler1                           : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      volume                            : Sample(8),
      tradePriceFractionPair            : Sample(7),
      filler6                           : Sample(6),
      timestamp                         : Sample(9),
      openInterest                      : Sample(7),
      secondFiller1                     : Sample(1),
      priceIndicatorMarker              : Sample(1),
      tradeNumber                       : Sample(8) ]

EncodeOptionTradeCancellationMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceInstrumentFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.openInterest
        \o message.secondFiller1
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeOptionTradeCancellationMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceInstrumentFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET volume == ReadBytes(expiryDay.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradePriceFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET openInterest == ReadBytes(timestamp.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET secondFiller1 == ReadBytes(openInterest.rest, 1) IN IF ~secondFiller1.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(secondFiller1.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         expiryMonth                       |-> expiryMonth.value,
         filler1                           |-> filler1.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         volume                            |-> volume.value,
         tradePriceFractionPair            |-> tradePriceFractionPair.value,
         filler6                           |-> filler6.value,
         timestamp                         |-> timestamp.value,
         openInterest                      |-> openInterest.value,
         secondFiller1                     |-> secondFiller1.value,
         priceIndicatorMarker              |-> priceIndicatorMarker.value,
         tradeNumber                       |-> tradeNumber.value ], tradeNumber.rest)

ZeroOptionTradeCancellationMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                       |-> [i \in 1 .. 1 |-> 0],
      filler1                           |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      volume                            |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair            |-> [i \in 1 .. 7 |-> 0],
      filler6                           |-> [i \in 1 .. 6 |-> 0],
      timestamp                         |-> [i \in 1 .. 9 |-> 0],
      openInterest                      |-> [i \in 1 .. 7 |-> 0],
      secondFiller1                     |-> [i \in 1 .. 1 |-> 0],
      priceIndicatorMarker              |-> [i \in 1 .. 1 |-> 0],
      tradeNumber                       |-> [i \in 1 .. 8 |-> 0] ]

(* Option Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeCancellationMessage ==
    { ZeroOptionTradeCancellationMessage }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.secondFiller1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Trade Cancellation Message: 69 bytes                     *)
(***************************************************************************)

FutureOptionsTradeCancellationMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      contractMonthCode                 : Sample(1),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      callPutCode                       : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      volume                            : Sample(8),
      priceFractionPair                 : Sample(7),
      priceIndicatorMarker              : Sample(1),
      filler6                           : Sample(6),
      timestamp                         : Sample(9),
      openInterest                      : Sample(7),
      filler2                           : Sample(2),
      tradeNumber                       : Sample(8) ]

EncodeFutureOptionsTradeCancellationMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.volume
        \o message.priceFractionPair
        \o message.priceIndicatorMarker
        \o message.filler6
        \o message.timestamp
        \o message.openInterest
        \o message.filler2
        \o message.tradeNumber

DecodeFutureOptionsTradeCancellationMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(strikePriceInstrumentFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET priceFractionPair == ReadBytes(volume.rest, 7) IN IF ~priceFractionPair.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(priceFractionPair.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET filler6 == ReadBytes(priceIndicatorMarker.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET openInterest == ReadBytes(timestamp.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET filler2 == ReadBytes(openInterest.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler2.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         contractMonthCode                 |-> contractMonthCode.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         callPutCode                       |-> callPutCode.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         volume                            |-> volume.value,
         priceFractionPair                 |-> priceFractionPair.value,
         priceIndicatorMarker              |-> priceIndicatorMarker.value,
         filler6                           |-> filler6.value,
         timestamp                         |-> timestamp.value,
         openInterest                      |-> openInterest.value,
         filler2                           |-> filler2.value,
         tradeNumber                       |-> tradeNumber.value ], tradeNumber.rest)

ZeroFutureOptionsTradeCancellationMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                 |-> [i \in 1 .. 1 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      callPutCode                       |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      volume                            |-> [i \in 1 .. 8 |-> 0],
      priceFractionPair                 |-> [i \in 1 .. 7 |-> 0],
      priceIndicatorMarker              |-> [i \in 1 .. 1 |-> 0],
      filler6                           |-> [i \in 1 .. 6 |-> 0],
      timestamp                         |-> [i \in 1 .. 9 |-> 0],
      openInterest                      |-> [i \in 1 .. 7 |-> 0],
      filler2                           |-> [i \in 1 .. 2 |-> 0],
      tradeNumber                       |-> [i \in 1 .. 8 |-> 0] ]

(* Future Options Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsTradeCancellationMessage ==
    { ZeroFutureOptionsTradeCancellationMessage }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.priceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Futures Trade Cancellation Message: 51 bytes                            *)
(***************************************************************************)

FuturesTradeCancellationMessage ==
    [ exchangeId             : Sample(1),
      rootSymbol             : Sample(6),
      deliveryMonth          : Sample(1),
      deliveryYearFutures    : Sample(2),
      deliveryDay            : Sample(2),
      volume                 : Sample(8),
      tradePriceFractionPair : Sample(7),
      filler6                : Sample(6),
      timestamp              : Sample(9),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeFuturesTradeCancellationMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.deliveryDay
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeFuturesTradeCancellationMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET deliveryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~deliveryDay.ok THEN Fail ELSE
    LET volume == ReadBytes(deliveryDay.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradePriceFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId             |-> exchangeId.value,
         rootSymbol             |-> rootSymbol.value,
         deliveryMonth          |-> deliveryMonth.value,
         deliveryYearFutures    |-> deliveryYearFutures.value,
         deliveryDay            |-> deliveryDay.value,
         volume                 |-> volume.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         filler6                |-> filler6.value,
         timestamp              |-> timestamp.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroFuturesTradeCancellationMessage ==
    [ exchangeId             |-> [i \in 1 .. 1 |-> 0],
      rootSymbol             |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth          |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures    |-> [i \in 1 .. 2 |-> 0],
      deliveryDay            |-> [i \in 1 .. 2 |-> 0],
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 7 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      timestamp              |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Futures Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesTradeCancellationMessage ==
    { ZeroFuturesTradeCancellationMessage }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.deliveryDay = one] : one \in Sample(2) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Strategy Trade Cancellation Message: 71 bytes                           *)
(***************************************************************************)

StrategyTradeCancellationMessage ==
    [ exchangeId             : Sample(1),
      symbol                 : Sample(30),
      volume                 : Sample(8),
      tradePriceSign         : Sample(1),
      tradePriceFractionPair : Sample(7),
      filler6                : Sample(6),
      timestamp              : Sample(9),
      filler1                : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeStrategyTradeCancellationMessage(message) ==
    message.exchangeId
        \o message.symbol
        \o message.volume
        \o message.tradePriceSign
        \o message.tradePriceFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.filler1
        \o message.tradeNumber

DecodeStrategyTradeCancellationMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET volume == ReadBytes(symbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceSign == ReadBytes(volume.rest, 1) IN IF ~tradePriceSign.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(tradePriceSign.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(tradePriceFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET filler1 == ReadBytes(timestamp.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler1.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId             |-> exchangeId.value,
         symbol                 |-> symbol.value,
         volume                 |-> volume.value,
         tradePriceSign         |-> tradePriceSign.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         filler6                |-> filler6.value,
         timestamp              |-> timestamp.value,
         filler1                |-> filler1.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroStrategyTradeCancellationMessage ==
    [ exchangeId             |-> [i \in 1 .. 1 |-> 0],
      symbol                 |-> [i \in 1 .. 30 |-> 0],
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceSign         |-> [i \in 1 .. 1 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 7 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      timestamp              |-> [i \in 1 .. 9 |-> 0],
      filler1                |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Strategy Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyTradeCancellationMessage ==
    { ZeroStrategyTradeCancellationMessage }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.tradePriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Swap Future Trade Cancellation Message: 53 bytes                        *)
(***************************************************************************)

SwapFutureTradeCancellationMessage ==
    [ exchangeId             : Sample(1),
      rootSymbolSwapFuture   : Sample(6),
      expiryMonthSwapFuture  : Sample(1),
      expiryYear             : Sample(2),
      expiryDay              : Sample(2),
      tenor                  : Sample(2),
      fixedRateFractionPair  : Sample(6),
      volume                 : Sample(8),
      tradePriceFractionPair : Sample(7),
      timestamp              : Sample(9),
      marketPriceIndicator   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeSwapFutureTradeCancellationMessage(message) ==
    message.exchangeId
        \o message.rootSymbolSwapFuture
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.timestamp
        \o message.marketPriceIndicator
        \o message.tradeNumber

DecodeSwapFutureTradeCancellationMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbolSwapFuture == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbolSwapFuture.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbolSwapFuture.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(fixedRateFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET timestamp == ReadBytes(tradePriceFractionPair.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET marketPriceIndicator == ReadBytes(timestamp.rest, 1) IN IF ~marketPriceIndicator.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(marketPriceIndicator.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId             |-> exchangeId.value,
         rootSymbolSwapFuture   |-> rootSymbolSwapFuture.value,
         expiryMonthSwapFuture  |-> expiryMonthSwapFuture.value,
         expiryYear             |-> expiryYear.value,
         expiryDay              |-> expiryDay.value,
         tenor                  |-> tenor.value,
         fixedRateFractionPair  |-> fixedRateFractionPair.value,
         volume                 |-> volume.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         timestamp              |-> timestamp.value,
         marketPriceIndicator   |-> marketPriceIndicator.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroSwapFutureTradeCancellationMessage ==
    [ exchangeId             |-> [i \in 1 .. 1 |-> 0],
      rootSymbolSwapFuture   |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture  |-> [i \in 1 .. 1 |-> 0],
      expiryYear             |-> [i \in 1 .. 2 |-> 0],
      expiryDay              |-> [i \in 1 .. 2 |-> 0],
      tenor                  |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair  |-> [i \in 1 .. 6 |-> 0],
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 7 |-> 0],
      timestamp              |-> [i \in 1 .. 9 |-> 0],
      marketPriceIndicator   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Swap Future Trade Cancellation Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureTradeCancellationMessage ==
    { ZeroSwapFutureTradeCancellationMessage }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.rootSymbolSwapFuture = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.marketPriceIndicator = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeCancellationMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Option Instrument Keys Message: 127 bytes                               *)
(***************************************************************************)

OptionInstrumentKeysMessage ==
    [ exchangeId                               : Sample(1),
      rootSymbol                               : Sample(6),
      expiryMonth                              : Sample(1),
      filler1                                  : Sample(1),
      strikePriceInstrumentFractionPair        : Sample(8),
      expiryYear                               : Sample(2),
      expiryDay                                : Sample(2),
      strikePriceCurrency                      : Sample(3),
      maximumNumberOfContractsPerOrder         : Sample(6),
      minimumNumberOfContractsPerOrder         : Sample(6),
      maximumThresholdPriceOptionsFractionPair : Sample(7),
      minimumThresholdPriceOptionsFractionPair : Sample(7),
      tickIncrement                            : Sample(7),
      optionType                               : Sample(1),
      marketFlowIndicator                      : Sample(2),
      groupInstrument                          : Sample(2),
      instrument                               : Sample(4),
      instrumentExternalCode                   : Sample(30),
      optionMarker                             : Sample(2),
      underlyingSymbolRootOptions              : Sample(10),
      contractSize                             : Sample(8),
      tickValueFractionPair                    : Sample(7),
      currency                                 : Sample(3),
      deliveryType                             : Sample(1) ]

EncodeOptionInstrumentKeysMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceInstrumentFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.strikePriceCurrency
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPriceOptionsFractionPair
        \o message.minimumThresholdPriceOptionsFractionPair
        \o message.tickIncrement
        \o message.optionType
        \o message.marketFlowIndicator
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode
        \o message.optionMarker
        \o message.underlyingSymbolRootOptions
        \o message.contractSize
        \o message.tickValueFractionPair
        \o message.currency
        \o message.deliveryType

DecodeOptionInstrumentKeysMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceInstrumentFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET strikePriceCurrency == ReadBytes(expiryDay.rest, 3) IN IF ~strikePriceCurrency.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(strikePriceCurrency.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceOptionsFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 7) IN IF ~maximumThresholdPriceOptionsFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceOptionsFractionPair == ReadBytes(maximumThresholdPriceOptionsFractionPair.rest, 7) IN IF ~minimumThresholdPriceOptionsFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceOptionsFractionPair.rest, 7) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET optionType == ReadBytes(tickIncrement.rest, 1) IN IF ~optionType.ok THEN Fail ELSE
    LET marketFlowIndicator == ReadBytes(optionType.rest, 2) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET optionMarker == ReadBytes(instrumentExternalCode.rest, 2) IN IF ~optionMarker.ok THEN Fail ELSE
    LET underlyingSymbolRootOptions == ReadBytes(optionMarker.rest, 10) IN IF ~underlyingSymbolRootOptions.ok THEN Fail ELSE
    LET contractSize == ReadBytes(underlyingSymbolRootOptions.rest, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET tickValueFractionPair == ReadBytes(contractSize.rest, 7) IN IF ~tickValueFractionPair.ok THEN Fail ELSE
    LET currency == ReadBytes(tickValueFractionPair.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET deliveryType == ReadBytes(currency.rest, 1) IN IF ~deliveryType.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         rootSymbol                               |-> rootSymbol.value,
         expiryMonth                              |-> expiryMonth.value,
         filler1                                  |-> filler1.value,
         strikePriceInstrumentFractionPair        |-> strikePriceInstrumentFractionPair.value,
         expiryYear                               |-> expiryYear.value,
         expiryDay                                |-> expiryDay.value,
         strikePriceCurrency                      |-> strikePriceCurrency.value,
         maximumNumberOfContractsPerOrder         |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder         |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPriceOptionsFractionPair |-> maximumThresholdPriceOptionsFractionPair.value,
         minimumThresholdPriceOptionsFractionPair |-> minimumThresholdPriceOptionsFractionPair.value,
         tickIncrement                            |-> tickIncrement.value,
         optionType                               |-> optionType.value,
         marketFlowIndicator                      |-> marketFlowIndicator.value,
         groupInstrument                          |-> groupInstrument.value,
         instrument                               |-> instrument.value,
         instrumentExternalCode                   |-> instrumentExternalCode.value,
         optionMarker                             |-> optionMarker.value,
         underlyingSymbolRootOptions              |-> underlyingSymbolRootOptions.value,
         contractSize                             |-> contractSize.value,
         tickValueFractionPair                    |-> tickValueFractionPair.value,
         currency                                 |-> currency.value,
         deliveryType                             |-> deliveryType.value ], deliveryType.rest)

ZeroOptionInstrumentKeysMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                               |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                              |-> [i \in 1 .. 1 |-> 0],
      filler1                                  |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair        |-> [i \in 1 .. 8 |-> 0],
      expiryYear                               |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                |-> [i \in 1 .. 2 |-> 0],
      strikePriceCurrency                      |-> [i \in 1 .. 3 |-> 0],
      maximumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceOptionsFractionPair |-> [i \in 1 .. 7 |-> 0],
      minimumThresholdPriceOptionsFractionPair |-> [i \in 1 .. 7 |-> 0],
      tickIncrement                            |-> [i \in 1 .. 7 |-> 0],
      optionType                               |-> [i \in 1 .. 1 |-> 0],
      marketFlowIndicator                      |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                          |-> [i \in 1 .. 2 |-> 0],
      instrument                               |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode                   |-> [i \in 1 .. 30 |-> 0],
      optionMarker                             |-> [i \in 1 .. 2 |-> 0],
      underlyingSymbolRootOptions              |-> [i \in 1 .. 10 |-> 0],
      contractSize                             |-> [i \in 1 .. 8 |-> 0],
      tickValueFractionPair                    |-> [i \in 1 .. 7 |-> 0],
      currency                                 |-> [i \in 1 .. 3 |-> 0],
      deliveryType                             |-> [i \in 1 .. 1 |-> 0] ]

(* Option Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionInstrumentKeysMessage ==
    { ZeroOptionInstrumentKeysMessage }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.strikePriceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.maximumThresholdPriceOptionsFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.minimumThresholdPriceOptionsFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(7) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.optionType = one] : one \in Sample(1) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.optionMarker = one] : one \in Sample(2) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.underlyingSymbolRootOptions = one] : one \in Sample(10) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.tickValueFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroOptionInstrumentKeysMessage EXCEPT !.deliveryType = one] : one \in Sample(1) }

(***************************************************************************)
(* Future Options Instrument Keys Message: 114 bytes                       *)
(***************************************************************************)

FutureOptionsInstrumentKeysMessage ==
    [ exchangeId                               : Sample(1),
      rootSymbol                               : Sample(6),
      contractMonthCode                        : Sample(1),
      expiryYear                               : Sample(2),
      expiryDay                                : Sample(2),
      callPutCode                              : Sample(1),
      strikePriceInstrumentFractionPair        : Sample(8),
      strikePriceCurrency                      : Sample(3),
      maximumNumberOfContractsPerOrder         : Sample(6),
      minimumNumberOfContractsPerOrder         : Sample(6),
      maximumThresholdPriceOptionsFractionPair : Sample(7),
      minimumThresholdPriceOptionsFractionPair : Sample(7),
      tickIncrement                            : Sample(7),
      marketFlowIndicator                      : Sample(2),
      groupInstrument                          : Sample(2),
      instrument                               : Sample(4),
      instrumentExternalCode                   : Sample(30),
      contractSize                             : Sample(8),
      tickValueFractionPair                    : Sample(7),
      currency                                 : Sample(3),
      deliveryType                             : Sample(1) ]

EncodeFutureOptionsInstrumentKeysMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.strikePriceCurrency
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPriceOptionsFractionPair
        \o message.minimumThresholdPriceOptionsFractionPair
        \o message.tickIncrement
        \o message.marketFlowIndicator
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode
        \o message.contractSize
        \o message.tickValueFractionPair
        \o message.currency
        \o message.deliveryType

DecodeFutureOptionsInstrumentKeysMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET strikePriceCurrency == ReadBytes(strikePriceInstrumentFractionPair.rest, 3) IN IF ~strikePriceCurrency.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(strikePriceCurrency.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceOptionsFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 7) IN IF ~maximumThresholdPriceOptionsFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceOptionsFractionPair == ReadBytes(maximumThresholdPriceOptionsFractionPair.rest, 7) IN IF ~minimumThresholdPriceOptionsFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceOptionsFractionPair.rest, 7) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET marketFlowIndicator == ReadBytes(tickIncrement.rest, 2) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET contractSize == ReadBytes(instrumentExternalCode.rest, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET tickValueFractionPair == ReadBytes(contractSize.rest, 7) IN IF ~tickValueFractionPair.ok THEN Fail ELSE
    LET currency == ReadBytes(tickValueFractionPair.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET deliveryType == ReadBytes(currency.rest, 1) IN IF ~deliveryType.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         rootSymbol                               |-> rootSymbol.value,
         contractMonthCode                        |-> contractMonthCode.value,
         expiryYear                               |-> expiryYear.value,
         expiryDay                                |-> expiryDay.value,
         callPutCode                              |-> callPutCode.value,
         strikePriceInstrumentFractionPair        |-> strikePriceInstrumentFractionPair.value,
         strikePriceCurrency                      |-> strikePriceCurrency.value,
         maximumNumberOfContractsPerOrder         |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder         |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPriceOptionsFractionPair |-> maximumThresholdPriceOptionsFractionPair.value,
         minimumThresholdPriceOptionsFractionPair |-> minimumThresholdPriceOptionsFractionPair.value,
         tickIncrement                            |-> tickIncrement.value,
         marketFlowIndicator                      |-> marketFlowIndicator.value,
         groupInstrument                          |-> groupInstrument.value,
         instrument                               |-> instrument.value,
         instrumentExternalCode                   |-> instrumentExternalCode.value,
         contractSize                             |-> contractSize.value,
         tickValueFractionPair                    |-> tickValueFractionPair.value,
         currency                                 |-> currency.value,
         deliveryType                             |-> deliveryType.value ], deliveryType.rest)

ZeroFutureOptionsInstrumentKeysMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                               |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                        |-> [i \in 1 .. 1 |-> 0],
      expiryYear                               |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                |-> [i \in 1 .. 2 |-> 0],
      callPutCode                              |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair        |-> [i \in 1 .. 8 |-> 0],
      strikePriceCurrency                      |-> [i \in 1 .. 3 |-> 0],
      maximumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceOptionsFractionPair |-> [i \in 1 .. 7 |-> 0],
      minimumThresholdPriceOptionsFractionPair |-> [i \in 1 .. 7 |-> 0],
      tickIncrement                            |-> [i \in 1 .. 7 |-> 0],
      marketFlowIndicator                      |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                          |-> [i \in 1 .. 2 |-> 0],
      instrument                               |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode                   |-> [i \in 1 .. 30 |-> 0],
      contractSize                             |-> [i \in 1 .. 8 |-> 0],
      tickValueFractionPair                    |-> [i \in 1 .. 7 |-> 0],
      currency                                 |-> [i \in 1 .. 3 |-> 0],
      deliveryType                             |-> [i \in 1 .. 1 |-> 0] ]

(* Future Options Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsInstrumentKeysMessage ==
    { ZeroFutureOptionsInstrumentKeysMessage }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.strikePriceCurrency = one] : one \in Sample(3) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.maximumThresholdPriceOptionsFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.minimumThresholdPriceOptionsFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.tickValueFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroFutureOptionsInstrumentKeysMessage EXCEPT !.deliveryType = one] : one \in Sample(1) }

(***************************************************************************)
(* Underlying Instrument Keys Message: 37 bytes                            *)
(***************************************************************************)

UnderlyingInstrumentKeysMessage ==
    [ exchangeId             : Sample(1),
      groupInstrument        : Sample(2),
      instrument             : Sample(4),
      instrumentExternalCode : Sample(30) ]

EncodeUnderlyingInstrumentKeysMessage(message) ==
    message.exchangeId
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode

DecodeUnderlyingInstrumentKeysMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(exchangeId.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    Ok([ exchangeId             |-> exchangeId.value,
         groupInstrument        |-> groupInstrument.value,
         instrument             |-> instrument.value,
         instrumentExternalCode |-> instrumentExternalCode.value ], instrumentExternalCode.rest)

ZeroUnderlyingInstrumentKeysMessage ==
    [ exchangeId             |-> [i \in 1 .. 1 |-> 0],
      groupInstrument        |-> [i \in 1 .. 2 |-> 0],
      instrument             |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode |-> [i \in 1 .. 30 |-> 0] ]

(* Underlying Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingInstrumentKeysMessage ==
    { ZeroUnderlyingInstrumentKeysMessage }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroUnderlyingInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }

(***************************************************************************)
(* Futures Instrument Keys Message: 123 bytes                              *)
(***************************************************************************)

FuturesInstrumentKeysMessage ==
    [ exchangeId                               : Sample(1),
      rootSymbol                               : Sample(6),
      deliveryMonth                            : Sample(1),
      deliveryYearFutures                      : Sample(2),
      expiryDay                                : Sample(2),
      maximumNumberOfContractsPerOrder         : Sample(6),
      minimumNumberOfContractsPerOrder         : Sample(6),
      maximumThresholdPriceFuturesFractionPair : Sample(7),
      minimumThresholdPriceFuturesFractionPair : Sample(7),
      tickIncrement                            : Sample(7),
      marketFlowIndicator                      : Sample(2),
      groupInstrument                          : Sample(2),
      instrument                               : Sample(4),
      instrumentExternalCode                   : Sample(30),
      contractSize                             : Sample(8),
      tickValueFractionPair                    : Sample(7),
      currency                                 : Sample(3),
      underlyingSymbol                         : Sample(10),
      deliveryType                             : Sample(1),
      associatedProductRootSymbol              : Sample(6),
      associatedProductDeliveryMonth           : Sample(1),
      associatedProductDeliveryYear            : Sample(2),
      associatedProductExpiryDay               : Sample(2) ]

EncodeFuturesInstrumentKeysMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.expiryDay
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
        \o message.associatedProductRootSymbol
        \o message.associatedProductDeliveryMonth
        \o message.associatedProductDeliveryYear
        \o message.associatedProductExpiryDay

DecodeFuturesInstrumentKeysMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(expiryDay.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceFuturesFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 7) IN IF ~maximumThresholdPriceFuturesFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceFuturesFractionPair == ReadBytes(maximumThresholdPriceFuturesFractionPair.rest, 7) IN IF ~minimumThresholdPriceFuturesFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceFuturesFractionPair.rest, 7) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET marketFlowIndicator == ReadBytes(tickIncrement.rest, 2) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET contractSize == ReadBytes(instrumentExternalCode.rest, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET tickValueFractionPair == ReadBytes(contractSize.rest, 7) IN IF ~tickValueFractionPair.ok THEN Fail ELSE
    LET currency == ReadBytes(tickValueFractionPair.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET underlyingSymbol == ReadBytes(currency.rest, 10) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET deliveryType == ReadBytes(underlyingSymbol.rest, 1) IN IF ~deliveryType.ok THEN Fail ELSE
    LET associatedProductRootSymbol == ReadBytes(deliveryType.rest, 6) IN IF ~associatedProductRootSymbol.ok THEN Fail ELSE
    LET associatedProductDeliveryMonth == ReadBytes(associatedProductRootSymbol.rest, 1) IN IF ~associatedProductDeliveryMonth.ok THEN Fail ELSE
    LET associatedProductDeliveryYear == ReadBytes(associatedProductDeliveryMonth.rest, 2) IN IF ~associatedProductDeliveryYear.ok THEN Fail ELSE
    LET associatedProductExpiryDay == ReadBytes(associatedProductDeliveryYear.rest, 2) IN IF ~associatedProductExpiryDay.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         rootSymbol                               |-> rootSymbol.value,
         deliveryMonth                            |-> deliveryMonth.value,
         deliveryYearFutures                      |-> deliveryYearFutures.value,
         expiryDay                                |-> expiryDay.value,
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
         associatedProductRootSymbol              |-> associatedProductRootSymbol.value,
         associatedProductDeliveryMonth           |-> associatedProductDeliveryMonth.value,
         associatedProductDeliveryYear            |-> associatedProductDeliveryYear.value,
         associatedProductExpiryDay               |-> associatedProductExpiryDay.value ], associatedProductExpiryDay.rest)

ZeroFuturesInstrumentKeysMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                               |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth                            |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures                      |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                |-> [i \in 1 .. 2 |-> 0],
      maximumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceFuturesFractionPair |-> [i \in 1 .. 7 |-> 0],
      minimumThresholdPriceFuturesFractionPair |-> [i \in 1 .. 7 |-> 0],
      tickIncrement                            |-> [i \in 1 .. 7 |-> 0],
      marketFlowIndicator                      |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                          |-> [i \in 1 .. 2 |-> 0],
      instrument                               |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode                   |-> [i \in 1 .. 30 |-> 0],
      contractSize                             |-> [i \in 1 .. 8 |-> 0],
      tickValueFractionPair                    |-> [i \in 1 .. 7 |-> 0],
      currency                                 |-> [i \in 1 .. 3 |-> 0],
      underlyingSymbol                         |-> [i \in 1 .. 10 |-> 0],
      deliveryType                             |-> [i \in 1 .. 1 |-> 0],
      associatedProductRootSymbol              |-> [i \in 1 .. 6 |-> 0],
      associatedProductDeliveryMonth           |-> [i \in 1 .. 1 |-> 0],
      associatedProductDeliveryYear            |-> [i \in 1 .. 2 |-> 0],
      associatedProductExpiryDay               |-> [i \in 1 .. 2 |-> 0] ]

(* Futures Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesInstrumentKeysMessage ==
    { ZeroFuturesInstrumentKeysMessage }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.maximumThresholdPriceFuturesFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.minimumThresholdPriceFuturesFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(7) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.tickValueFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.underlyingSymbol = one] : one \in Sample(10) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.deliveryType = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.associatedProductRootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.associatedProductDeliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.associatedProductDeliveryYear = one] : one \in Sample(2) }
        \cup { [ZeroFuturesInstrumentKeysMessage EXCEPT !.associatedProductExpiryDay = one] : one \in Sample(2) }

(***************************************************************************)
(* Strategy Instrument Keys Message: 108 bytes                             *)
(***************************************************************************)

StrategyInstrumentKeysMessage ==
    [ exchangeId                               : Sample(1),
      strategySymbol                           : Sample(30),
      expiryYear                               : Sample(2),
      deliveryMonthStrategy                    : Sample(1),
      expiryDay                                : Sample(2),
      maximumNumberOfContractsPerOrder         : Sample(6),
      minimumNumberOfContractsPerOrder         : Sample(6),
      maximumThresholdPriceOptionsFractionPair : Sample(7),
      minimumThresholdPriceOptionsFractionPair : Sample(7),
      tickIncrement                            : Sample(7),
      marketFlowIndicator                      : Sample(2),
      groupInstrument                          : Sample(2),
      instrument                               : Sample(4),
      instrumentExternalCode                   : Sample(30),
      strategyAllowImplied                     : Sample(1) ]

EncodeStrategyInstrumentKeysMessage(message) ==
    message.exchangeId
        \o message.strategySymbol
        \o message.expiryYear
        \o message.deliveryMonthStrategy
        \o message.expiryDay
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPriceOptionsFractionPair
        \o message.minimumThresholdPriceOptionsFractionPair
        \o message.tickIncrement
        \o message.marketFlowIndicator
        \o message.groupInstrument
        \o message.instrument
        \o message.instrumentExternalCode
        \o message.strategyAllowImplied

DecodeStrategyInstrumentKeysMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET strategySymbol == ReadBytes(exchangeId.rest, 30) IN IF ~strategySymbol.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strategySymbol.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET deliveryMonthStrategy == ReadBytes(expiryYear.rest, 1) IN IF ~deliveryMonthStrategy.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(deliveryMonthStrategy.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(expiryDay.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceOptionsFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 7) IN IF ~maximumThresholdPriceOptionsFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceOptionsFractionPair == ReadBytes(maximumThresholdPriceOptionsFractionPair.rest, 7) IN IF ~minimumThresholdPriceOptionsFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceOptionsFractionPair.rest, 7) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET marketFlowIndicator == ReadBytes(tickIncrement.rest, 2) IN IF ~marketFlowIndicator.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlowIndicator.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrument == ReadBytes(groupInstrument.rest, 4) IN IF ~instrument.ok THEN Fail ELSE
    LET instrumentExternalCode == ReadBytes(instrument.rest, 30) IN IF ~instrumentExternalCode.ok THEN Fail ELSE
    LET strategyAllowImplied == ReadBytes(instrumentExternalCode.rest, 1) IN IF ~strategyAllowImplied.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         strategySymbol                           |-> strategySymbol.value,
         expiryYear                               |-> expiryYear.value,
         deliveryMonthStrategy                    |-> deliveryMonthStrategy.value,
         expiryDay                                |-> expiryDay.value,
         maximumNumberOfContractsPerOrder         |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder         |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPriceOptionsFractionPair |-> maximumThresholdPriceOptionsFractionPair.value,
         minimumThresholdPriceOptionsFractionPair |-> minimumThresholdPriceOptionsFractionPair.value,
         tickIncrement                            |-> tickIncrement.value,
         marketFlowIndicator                      |-> marketFlowIndicator.value,
         groupInstrument                          |-> groupInstrument.value,
         instrument                               |-> instrument.value,
         instrumentExternalCode                   |-> instrumentExternalCode.value,
         strategyAllowImplied                     |-> strategyAllowImplied.value ], strategyAllowImplied.rest)

ZeroStrategyInstrumentKeysMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      strategySymbol                           |-> [i \in 1 .. 30 |-> 0],
      expiryYear                               |-> [i \in 1 .. 2 |-> 0],
      deliveryMonthStrategy                    |-> [i \in 1 .. 1 |-> 0],
      expiryDay                                |-> [i \in 1 .. 2 |-> 0],
      maximumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceOptionsFractionPair |-> [i \in 1 .. 7 |-> 0],
      minimumThresholdPriceOptionsFractionPair |-> [i \in 1 .. 7 |-> 0],
      tickIncrement                            |-> [i \in 1 .. 7 |-> 0],
      marketFlowIndicator                      |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                          |-> [i \in 1 .. 2 |-> 0],
      instrument                               |-> [i \in 1 .. 4 |-> 0],
      instrumentExternalCode                   |-> [i \in 1 .. 30 |-> 0],
      strategyAllowImplied                     |-> [i \in 1 .. 1 |-> 0] ]

(* Strategy Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyInstrumentKeysMessage ==
    { ZeroStrategyInstrumentKeysMessage }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.strategySymbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.deliveryMonthStrategy = one] : one \in Sample(1) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.maximumThresholdPriceOptionsFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.minimumThresholdPriceOptionsFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(7) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.marketFlowIndicator = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.instrument = one] : one \in Sample(4) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.instrumentExternalCode = one] : one \in Sample(30) }
        \cup { [ZeroStrategyInstrumentKeysMessage EXCEPT !.strategyAllowImplied = one] : one \in Sample(1) }

(***************************************************************************)
(* Swap Future Instrument Keys Message: 172 bytes                          *)
(***************************************************************************)

SwapFutureInstrumentKeysMessage ==
    [ exchangeId                               : Sample(1),
      rootSymbol                               : Sample(6),
      expiryMonthSwapFuture                    : Sample(1),
      expiryYear                               : Sample(2),
      expiryDay                                : Sample(2),
      tenor                                    : Sample(2),
      fixedRateFractionPair                    : Sample(6),
      maximumNumberOfContractsPerOrder         : Sample(6),
      minimumNumberOfContractsPerOrder         : Sample(6),
      maximumThresholdPriceOptionsFractionPair : Sample(7),
      minimumThresholdPriceOptionsFractionPair : Sample(7),
      tickIncrement                            : Sample(7),
      marketFlow                               : Sample(2),
      groupInstrument                          : Sample(2),
      instrumentId                             : Sample(4),
      externalSymbol                           : Sample(30),
      contractSize                             : Sample(8),
      tickValueFractionPair                    : Sample(7),
      currency                                 : Sample(3),
      effectiveDate                            : Sample(6),
      initialEffectiveDate                     : Sample(6),
      cashFlowAlignmentDate                    : Sample(6),
      paymentFrequency                         : Sample(2),
      resetFrequency                           : Sample(2),
      notionalPrincipalAmountFractionPair      : Sample(9),
      dayCountConvention                       : Sample(1),
      firstPaymentDate                         : Sample(6),
      nextPaymentDate                          : Sample(6),
      firstResetDate                           : Sample(6),
      nextResetDate                            : Sample(6),
      previousResetDate                        : Sample(6),
      deliveryType                             : Sample(1) ]

EncodeSwapFutureInstrumentKeysMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.maximumNumberOfContractsPerOrder
        \o message.minimumNumberOfContractsPerOrder
        \o message.maximumThresholdPriceOptionsFractionPair
        \o message.minimumThresholdPriceOptionsFractionPair
        \o message.tickIncrement
        \o message.marketFlow
        \o message.groupInstrument
        \o message.instrumentId
        \o message.externalSymbol
        \o message.contractSize
        \o message.tickValueFractionPair
        \o message.currency
        \o message.effectiveDate
        \o message.initialEffectiveDate
        \o message.cashFlowAlignmentDate
        \o message.paymentFrequency
        \o message.resetFrequency
        \o message.notionalPrincipalAmountFractionPair
        \o message.dayCountConvention
        \o message.firstPaymentDate
        \o message.nextPaymentDate
        \o message.firstResetDate
        \o message.nextResetDate
        \o message.previousResetDate
        \o message.deliveryType

DecodeSwapFutureInstrumentKeysMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET maximumNumberOfContractsPerOrder == ReadBytes(fixedRateFractionPair.rest, 6) IN IF ~maximumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET minimumNumberOfContractsPerOrder == ReadBytes(maximumNumberOfContractsPerOrder.rest, 6) IN IF ~minimumNumberOfContractsPerOrder.ok THEN Fail ELSE
    LET maximumThresholdPriceOptionsFractionPair == ReadBytes(minimumNumberOfContractsPerOrder.rest, 7) IN IF ~maximumThresholdPriceOptionsFractionPair.ok THEN Fail ELSE
    LET minimumThresholdPriceOptionsFractionPair == ReadBytes(maximumThresholdPriceOptionsFractionPair.rest, 7) IN IF ~minimumThresholdPriceOptionsFractionPair.ok THEN Fail ELSE
    LET tickIncrement == ReadBytes(minimumThresholdPriceOptionsFractionPair.rest, 7) IN IF ~tickIncrement.ok THEN Fail ELSE
    LET marketFlow == ReadBytes(tickIncrement.rest, 2) IN IF ~marketFlow.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(marketFlow.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(groupInstrument.rest, 4) IN IF ~instrumentId.ok THEN Fail ELSE
    LET externalSymbol == ReadBytes(instrumentId.rest, 30) IN IF ~externalSymbol.ok THEN Fail ELSE
    LET contractSize == ReadBytes(externalSymbol.rest, 8) IN IF ~contractSize.ok THEN Fail ELSE
    LET tickValueFractionPair == ReadBytes(contractSize.rest, 7) IN IF ~tickValueFractionPair.ok THEN Fail ELSE
    LET currency == ReadBytes(tickValueFractionPair.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET effectiveDate == ReadBytes(currency.rest, 6) IN IF ~effectiveDate.ok THEN Fail ELSE
    LET initialEffectiveDate == ReadBytes(effectiveDate.rest, 6) IN IF ~initialEffectiveDate.ok THEN Fail ELSE
    LET cashFlowAlignmentDate == ReadBytes(initialEffectiveDate.rest, 6) IN IF ~cashFlowAlignmentDate.ok THEN Fail ELSE
    LET paymentFrequency == ReadBytes(cashFlowAlignmentDate.rest, 2) IN IF ~paymentFrequency.ok THEN Fail ELSE
    LET resetFrequency == ReadBytes(paymentFrequency.rest, 2) IN IF ~resetFrequency.ok THEN Fail ELSE
    LET notionalPrincipalAmountFractionPair == ReadBytes(resetFrequency.rest, 9) IN IF ~notionalPrincipalAmountFractionPair.ok THEN Fail ELSE
    LET dayCountConvention == ReadBytes(notionalPrincipalAmountFractionPair.rest, 1) IN IF ~dayCountConvention.ok THEN Fail ELSE
    LET firstPaymentDate == ReadBytes(dayCountConvention.rest, 6) IN IF ~firstPaymentDate.ok THEN Fail ELSE
    LET nextPaymentDate == ReadBytes(firstPaymentDate.rest, 6) IN IF ~nextPaymentDate.ok THEN Fail ELSE
    LET firstResetDate == ReadBytes(nextPaymentDate.rest, 6) IN IF ~firstResetDate.ok THEN Fail ELSE
    LET nextResetDate == ReadBytes(firstResetDate.rest, 6) IN IF ~nextResetDate.ok THEN Fail ELSE
    LET previousResetDate == ReadBytes(nextResetDate.rest, 6) IN IF ~previousResetDate.ok THEN Fail ELSE
    LET deliveryType == ReadBytes(previousResetDate.rest, 1) IN IF ~deliveryType.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         rootSymbol                               |-> rootSymbol.value,
         expiryMonthSwapFuture                    |-> expiryMonthSwapFuture.value,
         expiryYear                               |-> expiryYear.value,
         expiryDay                                |-> expiryDay.value,
         tenor                                    |-> tenor.value,
         fixedRateFractionPair                    |-> fixedRateFractionPair.value,
         maximumNumberOfContractsPerOrder         |-> maximumNumberOfContractsPerOrder.value,
         minimumNumberOfContractsPerOrder         |-> minimumNumberOfContractsPerOrder.value,
         maximumThresholdPriceOptionsFractionPair |-> maximumThresholdPriceOptionsFractionPair.value,
         minimumThresholdPriceOptionsFractionPair |-> minimumThresholdPriceOptionsFractionPair.value,
         tickIncrement                            |-> tickIncrement.value,
         marketFlow                               |-> marketFlow.value,
         groupInstrument                          |-> groupInstrument.value,
         instrumentId                             |-> instrumentId.value,
         externalSymbol                           |-> externalSymbol.value,
         contractSize                             |-> contractSize.value,
         tickValueFractionPair                    |-> tickValueFractionPair.value,
         currency                                 |-> currency.value,
         effectiveDate                            |-> effectiveDate.value,
         initialEffectiveDate                     |-> initialEffectiveDate.value,
         cashFlowAlignmentDate                    |-> cashFlowAlignmentDate.value,
         paymentFrequency                         |-> paymentFrequency.value,
         resetFrequency                           |-> resetFrequency.value,
         notionalPrincipalAmountFractionPair      |-> notionalPrincipalAmountFractionPair.value,
         dayCountConvention                       |-> dayCountConvention.value,
         firstPaymentDate                         |-> firstPaymentDate.value,
         nextPaymentDate                          |-> nextPaymentDate.value,
         firstResetDate                           |-> firstResetDate.value,
         nextResetDate                            |-> nextResetDate.value,
         previousResetDate                        |-> previousResetDate.value,
         deliveryType                             |-> deliveryType.value ], deliveryType.rest)

ZeroSwapFutureInstrumentKeysMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                               |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture                    |-> [i \in 1 .. 1 |-> 0],
      expiryYear                               |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                |-> [i \in 1 .. 2 |-> 0],
      tenor                                    |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair                    |-> [i \in 1 .. 6 |-> 0],
      maximumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      minimumNumberOfContractsPerOrder         |-> [i \in 1 .. 6 |-> 0],
      maximumThresholdPriceOptionsFractionPair |-> [i \in 1 .. 7 |-> 0],
      minimumThresholdPriceOptionsFractionPair |-> [i \in 1 .. 7 |-> 0],
      tickIncrement                            |-> [i \in 1 .. 7 |-> 0],
      marketFlow                               |-> [i \in 1 .. 2 |-> 0],
      groupInstrument                          |-> [i \in 1 .. 2 |-> 0],
      instrumentId                             |-> [i \in 1 .. 4 |-> 0],
      externalSymbol                           |-> [i \in 1 .. 30 |-> 0],
      contractSize                             |-> [i \in 1 .. 8 |-> 0],
      tickValueFractionPair                    |-> [i \in 1 .. 7 |-> 0],
      currency                                 |-> [i \in 1 .. 3 |-> 0],
      effectiveDate                            |-> [i \in 1 .. 6 |-> 0],
      initialEffectiveDate                     |-> [i \in 1 .. 6 |-> 0],
      cashFlowAlignmentDate                    |-> [i \in 1 .. 6 |-> 0],
      paymentFrequency                         |-> [i \in 1 .. 2 |-> 0],
      resetFrequency                           |-> [i \in 1 .. 2 |-> 0],
      notionalPrincipalAmountFractionPair      |-> [i \in 1 .. 9 |-> 0],
      dayCountConvention                       |-> [i \in 1 .. 1 |-> 0],
      firstPaymentDate                         |-> [i \in 1 .. 6 |-> 0],
      nextPaymentDate                          |-> [i \in 1 .. 6 |-> 0],
      firstResetDate                           |-> [i \in 1 .. 6 |-> 0],
      nextResetDate                            |-> [i \in 1 .. 6 |-> 0],
      previousResetDate                        |-> [i \in 1 .. 6 |-> 0],
      deliveryType                             |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Future Instrument Keys Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureInstrumentKeysMessage ==
    { ZeroSwapFutureInstrumentKeysMessage }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.maximumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.minimumNumberOfContractsPerOrder = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.maximumThresholdPriceOptionsFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.minimumThresholdPriceOptionsFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.tickIncrement = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.marketFlow = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.instrumentId = one] : one \in Sample(4) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.externalSymbol = one] : one \in Sample(30) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.contractSize = one] : one \in Sample(8) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.tickValueFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.effectiveDate = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.initialEffectiveDate = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.cashFlowAlignmentDate = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.paymentFrequency = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.resetFrequency = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.notionalPrincipalAmountFractionPair = one] : one \in Sample(9) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.dayCountConvention = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.firstPaymentDate = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.nextPaymentDate = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.firstResetDate = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.nextResetDate = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.previousResetDate = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureInstrumentKeysMessage EXCEPT !.deliveryType = one] : one \in Sample(1) }

(***************************************************************************)
(* Option Summary Message: 124 bytes                                       *)
(***************************************************************************)

OptionSummaryMessage ==
    [ exchangeId                          : Sample(1),
      rootSymbol                          : Sample(6),
      expiryMonth                         : Sample(1),
      filler1                             : Sample(1),
      strikePriceInstrumentFractionPair   : Sample(8),
      expiryYear                          : Sample(2),
      expiryDay                           : Sample(2),
      bidPriceSummaryFractionPair         : Sample(7),
      bidSize                             : Sample(5),
      askPriceSummaryFractionPair         : Sample(7),
      askSize                             : Sample(5),
      lastPriceFractionPair               : Sample(7),
      openInterest                        : Sample(7),
      tick                                : Sample(1),
      volume                              : Sample(8),
      netChangeSign                       : Sample(1),
      netChangeFractionPair               : Sample(7),
      openPriceFractionPair               : Sample(7),
      highPriceFractionPair               : Sample(7),
      lowPriceFractionPair                : Sample(7),
      optionMarker                        : Sample(2),
      underlyingSymbolRootOptions         : Sample(10),
      settlementPriceFractionPair         : Sample(7),
      previousSettlementPriceFractionPair : Sample(7),
      reason                              : Sample(1) ]

EncodeOptionSummaryMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceInstrumentFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.bidPriceSummaryFractionPair
        \o message.bidSize
        \o message.askPriceSummaryFractionPair
        \o message.askSize
        \o message.lastPriceFractionPair
        \o message.openInterest
        \o message.tick
        \o message.volume
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.openPriceFractionPair
        \o message.highPriceFractionPair
        \o message.lowPriceFractionPair
        \o message.optionMarker
        \o message.underlyingSymbolRootOptions
        \o message.settlementPriceFractionPair
        \o message.previousSettlementPriceFractionPair
        \o message.reason

DecodeOptionSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceInstrumentFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(expiryDay.rest, 7) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(bidSize.rest, 7) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceFractionPair == ReadBytes(askSize.rest, 7) IN IF ~lastPriceFractionPair.ok THEN Fail ELSE
    LET openInterest == ReadBytes(lastPriceFractionPair.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET tick == ReadBytes(openInterest.rest, 1) IN IF ~tick.ok THEN Fail ELSE
    LET volume == ReadBytes(tick.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(volume.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET openPriceFractionPair == ReadBytes(netChangeFractionPair.rest, 7) IN IF ~openPriceFractionPair.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(openPriceFractionPair.rest, 7) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(highPriceFractionPair.rest, 7) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET optionMarker == ReadBytes(lowPriceFractionPair.rest, 2) IN IF ~optionMarker.ok THEN Fail ELSE
    LET underlyingSymbolRootOptions == ReadBytes(optionMarker.rest, 10) IN IF ~underlyingSymbolRootOptions.ok THEN Fail ELSE
    LET settlementPriceFractionPair == ReadBytes(underlyingSymbolRootOptions.rest, 7) IN IF ~settlementPriceFractionPair.ok THEN Fail ELSE
    LET previousSettlementPriceFractionPair == ReadBytes(settlementPriceFractionPair.rest, 7) IN IF ~previousSettlementPriceFractionPair.ok THEN Fail ELSE
    LET reason == ReadBytes(previousSettlementPriceFractionPair.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ exchangeId                          |-> exchangeId.value,
         rootSymbol                          |-> rootSymbol.value,
         expiryMonth                         |-> expiryMonth.value,
         filler1                             |-> filler1.value,
         strikePriceInstrumentFractionPair   |-> strikePriceInstrumentFractionPair.value,
         expiryYear                          |-> expiryYear.value,
         expiryDay                           |-> expiryDay.value,
         bidPriceSummaryFractionPair         |-> bidPriceSummaryFractionPair.value,
         bidSize                             |-> bidSize.value,
         askPriceSummaryFractionPair         |-> askPriceSummaryFractionPair.value,
         askSize                             |-> askSize.value,
         lastPriceFractionPair               |-> lastPriceFractionPair.value,
         openInterest                        |-> openInterest.value,
         tick                                |-> tick.value,
         volume                              |-> volume.value,
         netChangeSign                       |-> netChangeSign.value,
         netChangeFractionPair               |-> netChangeFractionPair.value,
         openPriceFractionPair               |-> openPriceFractionPair.value,
         highPriceFractionPair               |-> highPriceFractionPair.value,
         lowPriceFractionPair                |-> lowPriceFractionPair.value,
         optionMarker                        |-> optionMarker.value,
         underlyingSymbolRootOptions         |-> underlyingSymbolRootOptions.value,
         settlementPriceFractionPair         |-> settlementPriceFractionPair.value,
         previousSettlementPriceFractionPair |-> previousSettlementPriceFractionPair.value,
         reason                              |-> reason.value ], reason.rest)

ZeroOptionSummaryMessage ==
    [ exchangeId                          |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                          |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                         |-> [i \in 1 .. 1 |-> 0],
      filler1                             |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair   |-> [i \in 1 .. 8 |-> 0],
      expiryYear                          |-> [i \in 1 .. 2 |-> 0],
      expiryDay                           |-> [i \in 1 .. 2 |-> 0],
      bidPriceSummaryFractionPair         |-> [i \in 1 .. 7 |-> 0],
      bidSize                             |-> [i \in 1 .. 5 |-> 0],
      askPriceSummaryFractionPair         |-> [i \in 1 .. 7 |-> 0],
      askSize                             |-> [i \in 1 .. 5 |-> 0],
      lastPriceFractionPair               |-> [i \in 1 .. 7 |-> 0],
      openInterest                        |-> [i \in 1 .. 7 |-> 0],
      tick                                |-> [i \in 1 .. 1 |-> 0],
      volume                              |-> [i \in 1 .. 8 |-> 0],
      netChangeSign                       |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair               |-> [i \in 1 .. 7 |-> 0],
      openPriceFractionPair               |-> [i \in 1 .. 7 |-> 0],
      highPriceFractionPair               |-> [i \in 1 .. 7 |-> 0],
      lowPriceFractionPair                |-> [i \in 1 .. 7 |-> 0],
      optionMarker                        |-> [i \in 1 .. 2 |-> 0],
      underlyingSymbolRootOptions         |-> [i \in 1 .. 10 |-> 0],
      settlementPriceFractionPair         |-> [i \in 1 .. 7 |-> 0],
      previousSettlementPriceFractionPair |-> [i \in 1 .. 7 |-> 0],
      reason                              |-> [i \in 1 .. 1 |-> 0] ]

(* Option Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionSummaryMessage ==
    { ZeroOptionSummaryMessage }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.lastPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.tick = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.openPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.optionMarker = one] : one \in Sample(2) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.underlyingSymbolRootOptions = one] : one \in Sample(10) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.settlementPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.previousSettlementPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionSummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Future Options Summary Message: 119 bytes                               *)
(***************************************************************************)

FutureOptionsSummaryMessage ==
    [ exchangeId                                             : Sample(1),
      rootSymbol                                             : Sample(6),
      contractMonthCode                                      : Sample(1),
      expiryYear                                             : Sample(2),
      expiryDay                                              : Sample(2),
      callPutCode                                            : Sample(1),
      strikePriceInstrumentFractionPair                      : Sample(8),
      bidPriceSummaryFractionPair                            : Sample(7),
      bidSize                                                : Sample(5),
      askPriceSummaryFractionPair                            : Sample(7),
      askSize                                                : Sample(5),
      lastPriceFutureOptionsSummaryMessageFractionPair       : Sample(7),
      openInterest                                           : Sample(7),
      tick                                                   : Sample(1),
      volume                                                 : Sample(8),
      netChangeSign                                          : Sample(1),
      netChangeFutureOptionsSummaryMessageFractionPair       : Sample(7),
      openingPriceFractionPair                               : Sample(7),
      highPriceFractionPair                                  : Sample(7),
      lowPriceFractionPair                                   : Sample(7),
      filler2                                                : Sample(2),
      underlyingSymbolRootFutureOptions                      : Sample(3),
      deliveryMonth                                          : Sample(1),
      deliveryYearUnderlying                                 : Sample(1),
      settlementPriceFutureOptionsSummaryMessageFractionPair : Sample(7),
      previousSettlementPriceFractionPair                    : Sample(7),
      reason                                                 : Sample(1) ]

EncodeFutureOptionsSummaryMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.bidPriceSummaryFractionPair
        \o message.bidSize
        \o message.askPriceSummaryFractionPair
        \o message.askSize
        \o message.lastPriceFutureOptionsSummaryMessageFractionPair
        \o message.openInterest
        \o message.tick
        \o message.volume
        \o message.netChangeSign
        \o message.netChangeFutureOptionsSummaryMessageFractionPair
        \o message.openingPriceFractionPair
        \o message.highPriceFractionPair
        \o message.lowPriceFractionPair
        \o message.filler2
        \o message.underlyingSymbolRootFutureOptions
        \o message.deliveryMonth
        \o message.deliveryYearUnderlying
        \o message.settlementPriceFutureOptionsSummaryMessageFractionPair
        \o message.previousSettlementPriceFractionPair
        \o message.reason

DecodeFutureOptionsSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(strikePriceInstrumentFractionPair.rest, 7) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(bidSize.rest, 7) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceFutureOptionsSummaryMessageFractionPair == ReadBytes(askSize.rest, 7) IN IF ~lastPriceFutureOptionsSummaryMessageFractionPair.ok THEN Fail ELSE
    LET openInterest == ReadBytes(lastPriceFutureOptionsSummaryMessageFractionPair.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET tick == ReadBytes(openInterest.rest, 1) IN IF ~tick.ok THEN Fail ELSE
    LET volume == ReadBytes(tick.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(volume.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFutureOptionsSummaryMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFutureOptionsSummaryMessageFractionPair.ok THEN Fail ELSE
    LET openingPriceFractionPair == ReadBytes(netChangeFutureOptionsSummaryMessageFractionPair.rest, 7) IN IF ~openingPriceFractionPair.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(openingPriceFractionPair.rest, 7) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(highPriceFractionPair.rest, 7) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET filler2 == ReadBytes(lowPriceFractionPair.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET underlyingSymbolRootFutureOptions == ReadBytes(filler2.rest, 3) IN IF ~underlyingSymbolRootFutureOptions.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(underlyingSymbolRootFutureOptions.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearUnderlying == ReadBytes(deliveryMonth.rest, 1) IN IF ~deliveryYearUnderlying.ok THEN Fail ELSE
    LET settlementPriceFutureOptionsSummaryMessageFractionPair == ReadBytes(deliveryYearUnderlying.rest, 7) IN IF ~settlementPriceFutureOptionsSummaryMessageFractionPair.ok THEN Fail ELSE
    LET previousSettlementPriceFractionPair == ReadBytes(settlementPriceFutureOptionsSummaryMessageFractionPair.rest, 7) IN IF ~previousSettlementPriceFractionPair.ok THEN Fail ELSE
    LET reason == ReadBytes(previousSettlementPriceFractionPair.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ exchangeId                                             |-> exchangeId.value,
         rootSymbol                                             |-> rootSymbol.value,
         contractMonthCode                                      |-> contractMonthCode.value,
         expiryYear                                             |-> expiryYear.value,
         expiryDay                                              |-> expiryDay.value,
         callPutCode                                            |-> callPutCode.value,
         strikePriceInstrumentFractionPair                      |-> strikePriceInstrumentFractionPair.value,
         bidPriceSummaryFractionPair                            |-> bidPriceSummaryFractionPair.value,
         bidSize                                                |-> bidSize.value,
         askPriceSummaryFractionPair                            |-> askPriceSummaryFractionPair.value,
         askSize                                                |-> askSize.value,
         lastPriceFutureOptionsSummaryMessageFractionPair       |-> lastPriceFutureOptionsSummaryMessageFractionPair.value,
         openInterest                                           |-> openInterest.value,
         tick                                                   |-> tick.value,
         volume                                                 |-> volume.value,
         netChangeSign                                          |-> netChangeSign.value,
         netChangeFutureOptionsSummaryMessageFractionPair       |-> netChangeFutureOptionsSummaryMessageFractionPair.value,
         openingPriceFractionPair                               |-> openingPriceFractionPair.value,
         highPriceFractionPair                                  |-> highPriceFractionPair.value,
         lowPriceFractionPair                                   |-> lowPriceFractionPair.value,
         filler2                                                |-> filler2.value,
         underlyingSymbolRootFutureOptions                      |-> underlyingSymbolRootFutureOptions.value,
         deliveryMonth                                          |-> deliveryMonth.value,
         deliveryYearUnderlying                                 |-> deliveryYearUnderlying.value,
         settlementPriceFutureOptionsSummaryMessageFractionPair |-> settlementPriceFutureOptionsSummaryMessageFractionPair.value,
         previousSettlementPriceFractionPair                    |-> previousSettlementPriceFractionPair.value,
         reason                                                 |-> reason.value ], reason.rest)

ZeroFutureOptionsSummaryMessage ==
    [ exchangeId                                             |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                                             |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                                      |-> [i \in 1 .. 1 |-> 0],
      expiryYear                                             |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                              |-> [i \in 1 .. 2 |-> 0],
      callPutCode                                            |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair                      |-> [i \in 1 .. 8 |-> 0],
      bidPriceSummaryFractionPair                            |-> [i \in 1 .. 7 |-> 0],
      bidSize                                                |-> [i \in 1 .. 5 |-> 0],
      askPriceSummaryFractionPair                            |-> [i \in 1 .. 7 |-> 0],
      askSize                                                |-> [i \in 1 .. 5 |-> 0],
      lastPriceFutureOptionsSummaryMessageFractionPair       |-> [i \in 1 .. 7 |-> 0],
      openInterest                                           |-> [i \in 1 .. 7 |-> 0],
      tick                                                   |-> [i \in 1 .. 1 |-> 0],
      volume                                                 |-> [i \in 1 .. 8 |-> 0],
      netChangeSign                                          |-> [i \in 1 .. 1 |-> 0],
      netChangeFutureOptionsSummaryMessageFractionPair       |-> [i \in 1 .. 7 |-> 0],
      openingPriceFractionPair                               |-> [i \in 1 .. 7 |-> 0],
      highPriceFractionPair                                  |-> [i \in 1 .. 7 |-> 0],
      lowPriceFractionPair                                   |-> [i \in 1 .. 7 |-> 0],
      filler2                                                |-> [i \in 1 .. 2 |-> 0],
      underlyingSymbolRootFutureOptions                      |-> [i \in 1 .. 3 |-> 0],
      deliveryMonth                                          |-> [i \in 1 .. 1 |-> 0],
      deliveryYearUnderlying                                 |-> [i \in 1 .. 1 |-> 0],
      settlementPriceFutureOptionsSummaryMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      previousSettlementPriceFractionPair                    |-> [i \in 1 .. 7 |-> 0],
      reason                                                 |-> [i \in 1 .. 1 |-> 0] ]

(* Future Options Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsSummaryMessage ==
    { ZeroFutureOptionsSummaryMessage }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.lastPriceFutureOptionsSummaryMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.tick = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.netChangeFutureOptionsSummaryMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.openingPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.underlyingSymbolRootFutureOptions = one] : one \in Sample(3) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.deliveryYearUnderlying = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.settlementPriceFutureOptionsSummaryMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.previousSettlementPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsSummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Futures Summary Message: 109 bytes                                      *)
(***************************************************************************)

FuturesSummaryMessage ==
    [ exchangeId                                             : Sample(1),
      rootSymbol                                             : Sample(6),
      deliveryMonth                                          : Sample(1),
      deliveryYearFutures                                    : Sample(2),
      deliveryDay                                            : Sample(2),
      bidPriceSummaryFractionPair                            : Sample(7),
      bidSize                                                : Sample(5),
      askPriceSummaryFractionPair                            : Sample(7),
      askSize                                                : Sample(5),
      lastPriceFractionPair                                  : Sample(7),
      openPriceFractionPair                                  : Sample(7),
      highPriceFractionPair                                  : Sample(7),
      lowPriceFractionPair                                   : Sample(7),
      settlementPriceFutureOptionsSummaryMessageFractionPair : Sample(7),
      netChangeSign                                          : Sample(1),
      netChangeFuturesSummaryMessageFractionPair             : Sample(7),
      volume                                                 : Sample(8),
      previousSettlementFractionPair                         : Sample(7),
      openInterest                                           : Sample(7),
      reason                                                 : Sample(1),
      externalPriceAtSourceFractionPair                      : Sample(7) ]

EncodeFuturesSummaryMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.deliveryDay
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
        \o message.netChangeFuturesSummaryMessageFractionPair
        \o message.volume
        \o message.previousSettlementFractionPair
        \o message.openInterest
        \o message.reason
        \o message.externalPriceAtSourceFractionPair

DecodeFuturesSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET deliveryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~deliveryDay.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(deliveryDay.rest, 7) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(bidSize.rest, 7) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceFractionPair == ReadBytes(askSize.rest, 7) IN IF ~lastPriceFractionPair.ok THEN Fail ELSE
    LET openPriceFractionPair == ReadBytes(lastPriceFractionPair.rest, 7) IN IF ~openPriceFractionPair.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(openPriceFractionPair.rest, 7) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(highPriceFractionPair.rest, 7) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET settlementPriceFutureOptionsSummaryMessageFractionPair == ReadBytes(lowPriceFractionPair.rest, 7) IN IF ~settlementPriceFutureOptionsSummaryMessageFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(settlementPriceFutureOptionsSummaryMessageFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFuturesSummaryMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFuturesSummaryMessageFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(netChangeFuturesSummaryMessageFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET previousSettlementFractionPair == ReadBytes(volume.rest, 7) IN IF ~previousSettlementFractionPair.ok THEN Fail ELSE
    LET openInterest == ReadBytes(previousSettlementFractionPair.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET reason == ReadBytes(openInterest.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    LET externalPriceAtSourceFractionPair == ReadBytes(reason.rest, 7) IN IF ~externalPriceAtSourceFractionPair.ok THEN Fail ELSE
    Ok([ exchangeId                                             |-> exchangeId.value,
         rootSymbol                                             |-> rootSymbol.value,
         deliveryMonth                                          |-> deliveryMonth.value,
         deliveryYearFutures                                    |-> deliveryYearFutures.value,
         deliveryDay                                            |-> deliveryDay.value,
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
         netChangeFuturesSummaryMessageFractionPair             |-> netChangeFuturesSummaryMessageFractionPair.value,
         volume                                                 |-> volume.value,
         previousSettlementFractionPair                         |-> previousSettlementFractionPair.value,
         openInterest                                           |-> openInterest.value,
         reason                                                 |-> reason.value,
         externalPriceAtSourceFractionPair                      |-> externalPriceAtSourceFractionPair.value ], externalPriceAtSourceFractionPair.rest)

ZeroFuturesSummaryMessage ==
    [ exchangeId                                             |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                                             |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth                                          |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures                                    |-> [i \in 1 .. 2 |-> 0],
      deliveryDay                                            |-> [i \in 1 .. 2 |-> 0],
      bidPriceSummaryFractionPair                            |-> [i \in 1 .. 7 |-> 0],
      bidSize                                                |-> [i \in 1 .. 5 |-> 0],
      askPriceSummaryFractionPair                            |-> [i \in 1 .. 7 |-> 0],
      askSize                                                |-> [i \in 1 .. 5 |-> 0],
      lastPriceFractionPair                                  |-> [i \in 1 .. 7 |-> 0],
      openPriceFractionPair                                  |-> [i \in 1 .. 7 |-> 0],
      highPriceFractionPair                                  |-> [i \in 1 .. 7 |-> 0],
      lowPriceFractionPair                                   |-> [i \in 1 .. 7 |-> 0],
      settlementPriceFutureOptionsSummaryMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      netChangeSign                                          |-> [i \in 1 .. 1 |-> 0],
      netChangeFuturesSummaryMessageFractionPair             |-> [i \in 1 .. 7 |-> 0],
      volume                                                 |-> [i \in 1 .. 8 |-> 0],
      previousSettlementFractionPair                         |-> [i \in 1 .. 7 |-> 0],
      openInterest                                           |-> [i \in 1 .. 7 |-> 0],
      reason                                                 |-> [i \in 1 .. 1 |-> 0],
      externalPriceAtSourceFractionPair                      |-> [i \in 1 .. 7 |-> 0] ]

(* Futures Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesSummaryMessage ==
    { ZeroFuturesSummaryMessage }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.deliveryDay = one] : one \in Sample(2) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.lastPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.openPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.settlementPriceFutureOptionsSummaryMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.netChangeFuturesSummaryMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.previousSettlementFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }
        \cup { [ZeroFuturesSummaryMessage EXCEPT !.externalPriceAtSourceFractionPair = one] : one \in Sample(7) }

(***************************************************************************)
(* Strategy Summary Strategy Leg: 33 bytes                                 *)
(***************************************************************************)

StrategySummaryStrategyLeg ==
    [ legRatioSign : Sample(1),
      legRatio     : Sample(2),
      legSymbol    : Sample(30) ]

EncodeStrategySummaryStrategyLeg(message) ==
    message.legRatioSign
        \o message.legRatio
        \o message.legSymbol

DecodeStrategySummaryStrategyLeg(bytes) ==
    LET legRatioSign == ReadBytes(bytes, 1) IN IF ~legRatioSign.ok THEN Fail ELSE
    LET legRatio == ReadBytes(legRatioSign.rest, 2) IN IF ~legRatio.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(legRatio.rest, 30) IN IF ~legSymbol.ok THEN Fail ELSE
    Ok([ legRatioSign |-> legRatioSign.value,
         legRatio     |-> legRatio.value,
         legSymbol    |-> legSymbol.value ], legSymbol.rest)

ZeroStrategySummaryStrategyLeg ==
    [ legRatioSign |-> [i \in 1 .. 1 |-> 0],
      legRatio     |-> [i \in 1 .. 2 |-> 0],
      legSymbol    |-> [i \in 1 .. 30 |-> 0] ]

(* Strategy Summary Strategy Leg at zero, then each field in turn at the values it is checked at *)
CheckedStrategySummaryStrategyLeg ==
    { ZeroStrategySummaryStrategyLeg }
        \cup { [ZeroStrategySummaryStrategyLeg EXCEPT !.legRatioSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryStrategyLeg EXCEPT !.legRatio = one] : one \in Sample(2) }
        \cup { [ZeroStrategySummaryStrategyLeg EXCEPT !.legSymbol = one] : one \in Sample(30) }

(* A run of Strategy Summary Strategy Leg, written one after another *)
RECURSIVE EncodeStrategySummaryStrategyLegList(_)
EncodeStrategySummaryStrategyLegList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeStrategySummaryStrategyLeg(Head(messages)) \o EncodeStrategySummaryStrategyLegList(Tail(messages))

(* As many Strategy Summary Strategy Leg as the field that counts them says *)
RECURSIVE ReadStrategySummaryStrategyLegList(_, _)
ReadStrategySummaryStrategyLegList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeStrategySummaryStrategyLeg(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadStrategySummaryStrategyLegList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Strategy Summary Strategy Leg of each kind, for the lists that carry them *)
OneStrategySummaryStrategyLeg == { ZeroStrategySummaryStrategyLeg }

(***************************************************************************)
(* Strategy Summary Message                                                *)
(***************************************************************************)

StrategySummaryMessage ==
    [ exchangeId                                  : Sample(1),
      strategySymbol                              : Sample(30),
      bidPriceSign                                : Sample(1),
      bidPriceSummaryFractionPair                 : Sample(7),
      bidSize                                     : Sample(5),
      askPriceSign                                : Sample(1),
      askPriceSummaryFractionPair                 : Sample(7),
      askSize                                     : Sample(5),
      lastPriceSign                               : Sample(1),
      lastPriceFractionPair                       : Sample(7),
      openPriceSign                               : Sample(1),
      openPriceFractionPair                       : Sample(7),
      highPriceSign                               : Sample(1),
      highPriceFractionPair                       : Sample(7),
      lowPriceSign                                : Sample(1),
      lowPriceFractionPair                        : Sample(7),
      netChangeSign                               : Sample(1),
      netChangeStrategySummaryMessageFractionPair : Sample(7),
      volume                                      : Sample(8),
      reason                                      : Sample(1),
      strategySummaryStrategyLeg                  : SampleLists(OneStrategySummaryStrategyLeg) ]

EncodeStrategySummaryMessage(message) ==
    message.exchangeId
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
        \o message.netChangeStrategySummaryMessageFractionPair
        \o message.volume
        \o message.reason
        \o EncodeDigits(Len(message.strategySummaryStrategyLeg), 2)
        \o EncodeStrategySummaryStrategyLegList(message.strategySummaryStrategyLeg)

DecodeStrategySummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET strategySymbol == ReadBytes(exchangeId.rest, 30) IN IF ~strategySymbol.ok THEN Fail ELSE
    LET bidPriceSign == ReadBytes(strategySymbol.rest, 1) IN IF ~bidPriceSign.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(bidPriceSign.rest, 7) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSign == ReadBytes(bidSize.rest, 1) IN IF ~askPriceSign.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(askPriceSign.rest, 7) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceSign == ReadBytes(askSize.rest, 1) IN IF ~lastPriceSign.ok THEN Fail ELSE
    LET lastPriceFractionPair == ReadBytes(lastPriceSign.rest, 7) IN IF ~lastPriceFractionPair.ok THEN Fail ELSE
    LET openPriceSign == ReadBytes(lastPriceFractionPair.rest, 1) IN IF ~openPriceSign.ok THEN Fail ELSE
    LET openPriceFractionPair == ReadBytes(openPriceSign.rest, 7) IN IF ~openPriceFractionPair.ok THEN Fail ELSE
    LET highPriceSign == ReadBytes(openPriceFractionPair.rest, 1) IN IF ~highPriceSign.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(highPriceSign.rest, 7) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceSign == ReadBytes(highPriceFractionPair.rest, 1) IN IF ~lowPriceSign.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(lowPriceSign.rest, 7) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(lowPriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeStrategySummaryMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeStrategySummaryMessageFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(netChangeStrategySummaryMessageFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET reason == ReadBytes(volume.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    LET numberOfLegs == ReadDigits(reason.rest, 2) IN IF ~numberOfLegs.ok THEN Fail ELSE
    LET strategySummaryStrategyLeg == ReadStrategySummaryStrategyLegList(numberOfLegs.rest, numberOfLegs.value) IN IF ~strategySummaryStrategyLeg.ok THEN Fail ELSE
    Ok([ exchangeId                                  |-> exchangeId.value,
         strategySymbol                              |-> strategySymbol.value,
         bidPriceSign                                |-> bidPriceSign.value,
         bidPriceSummaryFractionPair                 |-> bidPriceSummaryFractionPair.value,
         bidSize                                     |-> bidSize.value,
         askPriceSign                                |-> askPriceSign.value,
         askPriceSummaryFractionPair                 |-> askPriceSummaryFractionPair.value,
         askSize                                     |-> askSize.value,
         lastPriceSign                               |-> lastPriceSign.value,
         lastPriceFractionPair                       |-> lastPriceFractionPair.value,
         openPriceSign                               |-> openPriceSign.value,
         openPriceFractionPair                       |-> openPriceFractionPair.value,
         highPriceSign                               |-> highPriceSign.value,
         highPriceFractionPair                       |-> highPriceFractionPair.value,
         lowPriceSign                                |-> lowPriceSign.value,
         lowPriceFractionPair                        |-> lowPriceFractionPair.value,
         netChangeSign                               |-> netChangeSign.value,
         netChangeStrategySummaryMessageFractionPair |-> netChangeStrategySummaryMessageFractionPair.value,
         volume                                      |-> volume.value,
         reason                                      |-> reason.value,
         strategySummaryStrategyLeg                  |-> strategySummaryStrategyLeg.value ], strategySummaryStrategyLeg.rest)

ZeroStrategySummaryMessage ==
    [ exchangeId                                  |-> [i \in 1 .. 1 |-> 0],
      strategySymbol                              |-> [i \in 1 .. 30 |-> 0],
      bidPriceSign                                |-> [i \in 1 .. 1 |-> 0],
      bidPriceSummaryFractionPair                 |-> [i \in 1 .. 7 |-> 0],
      bidSize                                     |-> [i \in 1 .. 5 |-> 0],
      askPriceSign                                |-> [i \in 1 .. 1 |-> 0],
      askPriceSummaryFractionPair                 |-> [i \in 1 .. 7 |-> 0],
      askSize                                     |-> [i \in 1 .. 5 |-> 0],
      lastPriceSign                               |-> [i \in 1 .. 1 |-> 0],
      lastPriceFractionPair                       |-> [i \in 1 .. 7 |-> 0],
      openPriceSign                               |-> [i \in 1 .. 1 |-> 0],
      openPriceFractionPair                       |-> [i \in 1 .. 7 |-> 0],
      highPriceSign                               |-> [i \in 1 .. 1 |-> 0],
      highPriceFractionPair                       |-> [i \in 1 .. 7 |-> 0],
      lowPriceSign                                |-> [i \in 1 .. 1 |-> 0],
      lowPriceFractionPair                        |-> [i \in 1 .. 7 |-> 0],
      netChangeSign                               |-> [i \in 1 .. 1 |-> 0],
      netChangeStrategySummaryMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      volume                                      |-> [i \in 1 .. 8 |-> 0],
      reason                                      |-> [i \in 1 .. 1 |-> 0],
      strategySummaryStrategyLeg                  |-> << >> ]

(* Strategy Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategySummaryMessage ==
    { ZeroStrategySummaryMessage }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.strategySymbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.bidPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.askPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.lastPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.lastPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.openPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.openPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.highPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.lowPriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.netChangeStrategySummaryMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }
        \cup { [ZeroStrategySummaryMessage EXCEPT !.strategySummaryStrategyLeg = one] : one \in SampleLists(OneStrategySummaryStrategyLeg) }

(***************************************************************************)
(* Swap Future Summary Message: 153 bytes                                  *)
(***************************************************************************)

SwapFutureSummaryMessage ==
    [ exchangeId                                             : Sample(1),
      rootSymbol                                             : Sample(6),
      expiryMonthSwapFuture                                  : Sample(1),
      expiryYear                                             : Sample(2),
      expiryDay                                              : Sample(2),
      tenor                                                  : Sample(2),
      fixedRateFractionPair                                  : Sample(6),
      bidPriceSummaryFractionPair                            : Sample(7),
      bidSize                                                : Sample(5),
      askPriceSummaryFractionPair                            : Sample(7),
      askSize                                                : Sample(5),
      lastPriceFractionPair                                  : Sample(7),
      openPriceFractionPair                                  : Sample(7),
      highPriceFractionPair                                  : Sample(7),
      lowPriceFractionPair                                   : Sample(7),
      settlementPriceFutureOptionsSummaryMessageFractionPair : Sample(7),
      netPresentValueAFractionPair                           : Sample(12),
      historicalCouponBFractionPair                          : Sample(12),
      priceAlignmentInterestCFractionPair                    : Sample(12),
      netChangeSign                                          : Sample(1),
      netChangeSwapFutureSummaryMessageFractionPair          : Sample(7),
      volume                                                 : Sample(8),
      previousSettlementPriceFractionPair                    : Sample(7),
      previousResetRateFractionPair                          : Sample(7),
      openInterest                                           : Sample(7),
      reason                                                 : Sample(1) ]

EncodeSwapFutureSummaryMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.bidPriceSummaryFractionPair
        \o message.bidSize
        \o message.askPriceSummaryFractionPair
        \o message.askSize
        \o message.lastPriceFractionPair
        \o message.openPriceFractionPair
        \o message.highPriceFractionPair
        \o message.lowPriceFractionPair
        \o message.settlementPriceFutureOptionsSummaryMessageFractionPair
        \o message.netPresentValueAFractionPair
        \o message.historicalCouponBFractionPair
        \o message.priceAlignmentInterestCFractionPair
        \o message.netChangeSign
        \o message.netChangeSwapFutureSummaryMessageFractionPair
        \o message.volume
        \o message.previousSettlementPriceFractionPair
        \o message.previousResetRateFractionPair
        \o message.openInterest
        \o message.reason

DecodeSwapFutureSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET bidPriceSummaryFractionPair == ReadBytes(fixedRateFractionPair.rest, 7) IN IF ~bidPriceSummaryFractionPair.ok THEN Fail ELSE
    LET bidSize == ReadBytes(bidPriceSummaryFractionPair.rest, 5) IN IF ~bidSize.ok THEN Fail ELSE
    LET askPriceSummaryFractionPair == ReadBytes(bidSize.rest, 7) IN IF ~askPriceSummaryFractionPair.ok THEN Fail ELSE
    LET askSize == ReadBytes(askPriceSummaryFractionPair.rest, 5) IN IF ~askSize.ok THEN Fail ELSE
    LET lastPriceFractionPair == ReadBytes(askSize.rest, 7) IN IF ~lastPriceFractionPair.ok THEN Fail ELSE
    LET openPriceFractionPair == ReadBytes(lastPriceFractionPair.rest, 7) IN IF ~openPriceFractionPair.ok THEN Fail ELSE
    LET highPriceFractionPair == ReadBytes(openPriceFractionPair.rest, 7) IN IF ~highPriceFractionPair.ok THEN Fail ELSE
    LET lowPriceFractionPair == ReadBytes(highPriceFractionPair.rest, 7) IN IF ~lowPriceFractionPair.ok THEN Fail ELSE
    LET settlementPriceFutureOptionsSummaryMessageFractionPair == ReadBytes(lowPriceFractionPair.rest, 7) IN IF ~settlementPriceFutureOptionsSummaryMessageFractionPair.ok THEN Fail ELSE
    LET netPresentValueAFractionPair == ReadBytes(settlementPriceFutureOptionsSummaryMessageFractionPair.rest, 12) IN IF ~netPresentValueAFractionPair.ok THEN Fail ELSE
    LET historicalCouponBFractionPair == ReadBytes(netPresentValueAFractionPair.rest, 12) IN IF ~historicalCouponBFractionPair.ok THEN Fail ELSE
    LET priceAlignmentInterestCFractionPair == ReadBytes(historicalCouponBFractionPair.rest, 12) IN IF ~priceAlignmentInterestCFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(priceAlignmentInterestCFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeSwapFutureSummaryMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeSwapFutureSummaryMessageFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(netChangeSwapFutureSummaryMessageFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET previousSettlementPriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~previousSettlementPriceFractionPair.ok THEN Fail ELSE
    LET previousResetRateFractionPair == ReadBytes(previousSettlementPriceFractionPair.rest, 7) IN IF ~previousResetRateFractionPair.ok THEN Fail ELSE
    LET openInterest == ReadBytes(previousResetRateFractionPair.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET reason == ReadBytes(openInterest.rest, 1) IN IF ~reason.ok THEN Fail ELSE
    Ok([ exchangeId                                             |-> exchangeId.value,
         rootSymbol                                             |-> rootSymbol.value,
         expiryMonthSwapFuture                                  |-> expiryMonthSwapFuture.value,
         expiryYear                                             |-> expiryYear.value,
         expiryDay                                              |-> expiryDay.value,
         tenor                                                  |-> tenor.value,
         fixedRateFractionPair                                  |-> fixedRateFractionPair.value,
         bidPriceSummaryFractionPair                            |-> bidPriceSummaryFractionPair.value,
         bidSize                                                |-> bidSize.value,
         askPriceSummaryFractionPair                            |-> askPriceSummaryFractionPair.value,
         askSize                                                |-> askSize.value,
         lastPriceFractionPair                                  |-> lastPriceFractionPair.value,
         openPriceFractionPair                                  |-> openPriceFractionPair.value,
         highPriceFractionPair                                  |-> highPriceFractionPair.value,
         lowPriceFractionPair                                   |-> lowPriceFractionPair.value,
         settlementPriceFutureOptionsSummaryMessageFractionPair |-> settlementPriceFutureOptionsSummaryMessageFractionPair.value,
         netPresentValueAFractionPair                           |-> netPresentValueAFractionPair.value,
         historicalCouponBFractionPair                          |-> historicalCouponBFractionPair.value,
         priceAlignmentInterestCFractionPair                    |-> priceAlignmentInterestCFractionPair.value,
         netChangeSign                                          |-> netChangeSign.value,
         netChangeSwapFutureSummaryMessageFractionPair          |-> netChangeSwapFutureSummaryMessageFractionPair.value,
         volume                                                 |-> volume.value,
         previousSettlementPriceFractionPair                    |-> previousSettlementPriceFractionPair.value,
         previousResetRateFractionPair                          |-> previousResetRateFractionPair.value,
         openInterest                                           |-> openInterest.value,
         reason                                                 |-> reason.value ], reason.rest)

ZeroSwapFutureSummaryMessage ==
    [ exchangeId                                             |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                                             |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture                                  |-> [i \in 1 .. 1 |-> 0],
      expiryYear                                             |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                              |-> [i \in 1 .. 2 |-> 0],
      tenor                                                  |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair                                  |-> [i \in 1 .. 6 |-> 0],
      bidPriceSummaryFractionPair                            |-> [i \in 1 .. 7 |-> 0],
      bidSize                                                |-> [i \in 1 .. 5 |-> 0],
      askPriceSummaryFractionPair                            |-> [i \in 1 .. 7 |-> 0],
      askSize                                                |-> [i \in 1 .. 5 |-> 0],
      lastPriceFractionPair                                  |-> [i \in 1 .. 7 |-> 0],
      openPriceFractionPair                                  |-> [i \in 1 .. 7 |-> 0],
      highPriceFractionPair                                  |-> [i \in 1 .. 7 |-> 0],
      lowPriceFractionPair                                   |-> [i \in 1 .. 7 |-> 0],
      settlementPriceFutureOptionsSummaryMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      netPresentValueAFractionPair                           |-> [i \in 1 .. 12 |-> 0],
      historicalCouponBFractionPair                          |-> [i \in 1 .. 12 |-> 0],
      priceAlignmentInterestCFractionPair                    |-> [i \in 1 .. 12 |-> 0],
      netChangeSign                                          |-> [i \in 1 .. 1 |-> 0],
      netChangeSwapFutureSummaryMessageFractionPair          |-> [i \in 1 .. 7 |-> 0],
      volume                                                 |-> [i \in 1 .. 8 |-> 0],
      previousSettlementPriceFractionPair                    |-> [i \in 1 .. 7 |-> 0],
      previousResetRateFractionPair                          |-> [i \in 1 .. 7 |-> 0],
      openInterest                                           |-> [i \in 1 .. 7 |-> 0],
      reason                                                 |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Future Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureSummaryMessage ==
    { ZeroSwapFutureSummaryMessage }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.bidPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.bidSize = one] : one \in Sample(5) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.askPriceSummaryFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.askSize = one] : one \in Sample(5) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.lastPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.openPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.highPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.lowPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.settlementPriceFutureOptionsSummaryMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.netPresentValueAFractionPair = one] : one \in Sample(12) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.historicalCouponBFractionPair = one] : one \in Sample(12) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.priceAlignmentInterestCFractionPair = one] : one \in Sample(12) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.netChangeSwapFutureSummaryMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.previousSettlementPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.previousResetRateFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureSummaryMessage EXCEPT !.reason = one] : one \in Sample(1) }

(***************************************************************************)
(* Beginning Of Options Summary Message: 1 bytes                           *)
(***************************************************************************)

BeginningOfOptionsSummaryMessage ==
    [ exchangeId : Sample(1) ]

EncodeBeginningOfOptionsSummaryMessage(message) ==
    message.exchangeId

DecodeBeginningOfOptionsSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfOptionsSummaryMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Options Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfOptionsSummaryMessage ==
    { ZeroBeginningOfOptionsSummaryMessage }
        \cup { [ZeroBeginningOfOptionsSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Beginning Of Future Options Summary Message: 1 bytes                    *)
(***************************************************************************)

BeginningOfFutureOptionsSummaryMessage ==
    [ exchangeId : Sample(1) ]

EncodeBeginningOfFutureOptionsSummaryMessage(message) ==
    message.exchangeId

DecodeBeginningOfFutureOptionsSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfFutureOptionsSummaryMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Future Options Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfFutureOptionsSummaryMessage ==
    { ZeroBeginningOfFutureOptionsSummaryMessage }
        \cup { [ZeroBeginningOfFutureOptionsSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Beginning Of Futures Summary Message: 1 bytes                           *)
(***************************************************************************)

BeginningOfFuturesSummaryMessage ==
    [ exchangeId : Sample(1) ]

EncodeBeginningOfFuturesSummaryMessage(message) ==
    message.exchangeId

DecodeBeginningOfFuturesSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfFuturesSummaryMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Futures Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfFuturesSummaryMessage ==
    { ZeroBeginningOfFuturesSummaryMessage }
        \cup { [ZeroBeginningOfFuturesSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Beginning Of Strategy Summary Message: 1 bytes                          *)
(***************************************************************************)

BeginningOfStrategySummaryMessage ==
    [ exchangeId : Sample(1) ]

EncodeBeginningOfStrategySummaryMessage(message) ==
    message.exchangeId

DecodeBeginningOfStrategySummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value ], exchangeId.rest)

ZeroBeginningOfStrategySummaryMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0] ]

(* Beginning Of Strategy Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedBeginningOfStrategySummaryMessage ==
    { ZeroBeginningOfStrategySummaryMessage }
        \cup { [ZeroBeginningOfStrategySummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Swap Future Beginning Of Summary Message: 1 bytes                       *)
(***************************************************************************)

SwapFutureBeginningOfSummaryMessage ==
    [ exchangeId : Sample(1) ]

EncodeSwapFutureBeginningOfSummaryMessage(message) ==
    message.exchangeId

DecodeSwapFutureBeginningOfSummaryMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value ], exchangeId.rest)

ZeroSwapFutureBeginningOfSummaryMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0] ]

(* Swap Future Beginning Of Summary Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureBeginningOfSummaryMessage ==
    { ZeroSwapFutureBeginningOfSummaryMessage }
        \cup { [ZeroSwapFutureBeginningOfSummaryMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }

(***************************************************************************)
(* Option Trade Correction Message: 76 bytes                               *)
(***************************************************************************)

OptionTradeCorrectionMessage ==
    [ exchangeId                        : Sample(1),
      rootSymbol                        : Sample(6),
      expiryMonth                       : Sample(1),
      filler1                           : Sample(1),
      strikePriceInstrumentFractionPair : Sample(8),
      expiryYear                        : Sample(2),
      expiryDay                         : Sample(2),
      volume                            : Sample(8),
      tradePriceFractionPair            : Sample(7),
      netChangeSign                     : Sample(1),
      netChangeFractionPair             : Sample(7),
      filler6                           : Sample(6),
      timestamp                         : Sample(9),
      openInterest                      : Sample(7),
      secondFiller1                     : Sample(1),
      priceIndicatorMarker              : Sample(1),
      tradeNumber                       : Sample(8) ]

EncodeOptionTradeCorrectionMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.expiryMonth
        \o message.filler1
        \o message.strikePriceInstrumentFractionPair
        \o message.expiryYear
        \o message.expiryDay
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.openInterest
        \o message.secondFiller1
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeOptionTradeCorrectionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET expiryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~expiryMonth.ok THEN Fail ELSE
    LET filler1 == ReadBytes(expiryMonth.rest, 1) IN IF ~filler1.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(filler1.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(strikePriceInstrumentFractionPair.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET volume == ReadBytes(expiryDay.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET openInterest == ReadBytes(timestamp.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET secondFiller1 == ReadBytes(openInterest.rest, 1) IN IF ~secondFiller1.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(secondFiller1.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                        |-> exchangeId.value,
         rootSymbol                        |-> rootSymbol.value,
         expiryMonth                       |-> expiryMonth.value,
         filler1                           |-> filler1.value,
         strikePriceInstrumentFractionPair |-> strikePriceInstrumentFractionPair.value,
         expiryYear                        |-> expiryYear.value,
         expiryDay                         |-> expiryDay.value,
         volume                            |-> volume.value,
         tradePriceFractionPair            |-> tradePriceFractionPair.value,
         netChangeSign                     |-> netChangeSign.value,
         netChangeFractionPair             |-> netChangeFractionPair.value,
         filler6                           |-> filler6.value,
         timestamp                         |-> timestamp.value,
         openInterest                      |-> openInterest.value,
         secondFiller1                     |-> secondFiller1.value,
         priceIndicatorMarker              |-> priceIndicatorMarker.value,
         tradeNumber                       |-> tradeNumber.value ], tradeNumber.rest)

ZeroOptionTradeCorrectionMessage ==
    [ exchangeId                        |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                        |-> [i \in 1 .. 6 |-> 0],
      expiryMonth                       |-> [i \in 1 .. 1 |-> 0],
      filler1                           |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair |-> [i \in 1 .. 8 |-> 0],
      expiryYear                        |-> [i \in 1 .. 2 |-> 0],
      expiryDay                         |-> [i \in 1 .. 2 |-> 0],
      volume                            |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair            |-> [i \in 1 .. 7 |-> 0],
      netChangeSign                     |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair             |-> [i \in 1 .. 7 |-> 0],
      filler6                           |-> [i \in 1 .. 6 |-> 0],
      timestamp                         |-> [i \in 1 .. 9 |-> 0],
      openInterest                      |-> [i \in 1 .. 7 |-> 0],
      secondFiller1                     |-> [i \in 1 .. 1 |-> 0],
      priceIndicatorMarker              |-> [i \in 1 .. 1 |-> 0],
      tradeNumber                       |-> [i \in 1 .. 8 |-> 0] ]

(* Option Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedOptionTradeCorrectionMessage ==
    { ZeroOptionTradeCorrectionMessage }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.expiryMonth = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.filler1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.secondFiller1 = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroOptionTradeCorrectionMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Future Options Trade Correction Message: 77 bytes                       *)
(***************************************************************************)

FutureOptionsTradeCorrectionMessage ==
    [ exchangeId                                     : Sample(1),
      rootSymbol                                     : Sample(6),
      contractMonthCode                              : Sample(1),
      expiryYear                                     : Sample(2),
      expiryDay                                      : Sample(2),
      callPutCode                                    : Sample(1),
      strikePriceInstrumentFractionPair              : Sample(8),
      volume                                         : Sample(8),
      tradePriceFractionPair                         : Sample(7),
      priceIndicatorMarker                           : Sample(1),
      netChangeSign                                  : Sample(1),
      netChangeFutureOptionsTradeMessageFractionPair : Sample(7),
      filler6                                        : Sample(6),
      timestamp                                      : Sample(9),
      openInterest                                   : Sample(7),
      filler2                                        : Sample(2),
      tradeNumber                                    : Sample(8) ]

EncodeFutureOptionsTradeCorrectionMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.contractMonthCode
        \o message.expiryYear
        \o message.expiryDay
        \o message.callPutCode
        \o message.strikePriceInstrumentFractionPair
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.priceIndicatorMarker
        \o message.netChangeSign
        \o message.netChangeFutureOptionsTradeMessageFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.openInterest
        \o message.filler2
        \o message.tradeNumber

DecodeFutureOptionsTradeCorrectionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET contractMonthCode == ReadBytes(rootSymbol.rest, 1) IN IF ~contractMonthCode.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(contractMonthCode.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET callPutCode == ReadBytes(expiryDay.rest, 1) IN IF ~callPutCode.ok THEN Fail ELSE
    LET strikePriceInstrumentFractionPair == ReadBytes(callPutCode.rest, 8) IN IF ~strikePriceInstrumentFractionPair.ok THEN Fail ELSE
    LET volume == ReadBytes(strikePriceInstrumentFractionPair.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(priceIndicatorMarker.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFutureOptionsTradeMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFutureOptionsTradeMessageFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFutureOptionsTradeMessageFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET openInterest == ReadBytes(timestamp.rest, 7) IN IF ~openInterest.ok THEN Fail ELSE
    LET filler2 == ReadBytes(openInterest.rest, 2) IN IF ~filler2.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(filler2.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                                     |-> exchangeId.value,
         rootSymbol                                     |-> rootSymbol.value,
         contractMonthCode                              |-> contractMonthCode.value,
         expiryYear                                     |-> expiryYear.value,
         expiryDay                                      |-> expiryDay.value,
         callPutCode                                    |-> callPutCode.value,
         strikePriceInstrumentFractionPair              |-> strikePriceInstrumentFractionPair.value,
         volume                                         |-> volume.value,
         tradePriceFractionPair                         |-> tradePriceFractionPair.value,
         priceIndicatorMarker                           |-> priceIndicatorMarker.value,
         netChangeSign                                  |-> netChangeSign.value,
         netChangeFutureOptionsTradeMessageFractionPair |-> netChangeFutureOptionsTradeMessageFractionPair.value,
         filler6                                        |-> filler6.value,
         timestamp                                      |-> timestamp.value,
         openInterest                                   |-> openInterest.value,
         filler2                                        |-> filler2.value,
         tradeNumber                                    |-> tradeNumber.value ], tradeNumber.rest)

ZeroFutureOptionsTradeCorrectionMessage ==
    [ exchangeId                                     |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                                     |-> [i \in 1 .. 6 |-> 0],
      contractMonthCode                              |-> [i \in 1 .. 1 |-> 0],
      expiryYear                                     |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                      |-> [i \in 1 .. 2 |-> 0],
      callPutCode                                    |-> [i \in 1 .. 1 |-> 0],
      strikePriceInstrumentFractionPair              |-> [i \in 1 .. 8 |-> 0],
      volume                                         |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair                         |-> [i \in 1 .. 7 |-> 0],
      priceIndicatorMarker                           |-> [i \in 1 .. 1 |-> 0],
      netChangeSign                                  |-> [i \in 1 .. 1 |-> 0],
      netChangeFutureOptionsTradeMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      filler6                                        |-> [i \in 1 .. 6 |-> 0],
      timestamp                                      |-> [i \in 1 .. 9 |-> 0],
      openInterest                                   |-> [i \in 1 .. 7 |-> 0],
      filler2                                        |-> [i \in 1 .. 2 |-> 0],
      tradeNumber                                    |-> [i \in 1 .. 8 |-> 0] ]

(* Future Options Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedFutureOptionsTradeCorrectionMessage ==
    { ZeroFutureOptionsTradeCorrectionMessage }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.contractMonthCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.callPutCode = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.strikePriceInstrumentFractionPair = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.netChangeFutureOptionsTradeMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.openInterest = one] : one \in Sample(7) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.filler2 = one] : one \in Sample(2) }
        \cup { [ZeroFutureOptionsTradeCorrectionMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Futures Trade Correction Message: 59 bytes                              *)
(***************************************************************************)

FuturesTradeCorrectionMessage ==
    [ exchangeId                               : Sample(1),
      rootSymbol                               : Sample(6),
      deliveryMonth                            : Sample(1),
      deliveryYearFutures                      : Sample(2),
      deliveryDay                              : Sample(2),
      volume                                   : Sample(8),
      tradePriceFractionPair                   : Sample(7),
      netChangeSign                            : Sample(1),
      netChangeFuturesTradeMessageFractionPair : Sample(7),
      filler6                                  : Sample(6),
      timestamp                                : Sample(9),
      priceIndicatorMarker                     : Sample(1),
      tradeNumber                              : Sample(8) ]

EncodeFuturesTradeCorrectionMessage(message) ==
    message.exchangeId
        \o message.rootSymbol
        \o message.deliveryMonth
        \o message.deliveryYearFutures
        \o message.deliveryDay
        \o message.volume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFuturesTradeMessageFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeFuturesTradeCorrectionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbol == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbol.ok THEN Fail ELSE
    LET deliveryMonth == ReadBytes(rootSymbol.rest, 1) IN IF ~deliveryMonth.ok THEN Fail ELSE
    LET deliveryYearFutures == ReadBytes(deliveryMonth.rest, 2) IN IF ~deliveryYearFutures.ok THEN Fail ELSE
    LET deliveryDay == ReadBytes(deliveryYearFutures.rest, 2) IN IF ~deliveryDay.ok THEN Fail ELSE
    LET volume == ReadBytes(deliveryDay.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(volume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFuturesTradeMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFuturesTradeMessageFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFuturesTradeMessageFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         rootSymbol                               |-> rootSymbol.value,
         deliveryMonth                            |-> deliveryMonth.value,
         deliveryYearFutures                      |-> deliveryYearFutures.value,
         deliveryDay                              |-> deliveryDay.value,
         volume                                   |-> volume.value,
         tradePriceFractionPair                   |-> tradePriceFractionPair.value,
         netChangeSign                            |-> netChangeSign.value,
         netChangeFuturesTradeMessageFractionPair |-> netChangeFuturesTradeMessageFractionPair.value,
         filler6                                  |-> filler6.value,
         timestamp                                |-> timestamp.value,
         priceIndicatorMarker                     |-> priceIndicatorMarker.value,
         tradeNumber                              |-> tradeNumber.value ], tradeNumber.rest)

ZeroFuturesTradeCorrectionMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      rootSymbol                               |-> [i \in 1 .. 6 |-> 0],
      deliveryMonth                            |-> [i \in 1 .. 1 |-> 0],
      deliveryYearFutures                      |-> [i \in 1 .. 2 |-> 0],
      deliveryDay                              |-> [i \in 1 .. 2 |-> 0],
      volume                                   |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair                   |-> [i \in 1 .. 7 |-> 0],
      netChangeSign                            |-> [i \in 1 .. 1 |-> 0],
      netChangeFuturesTradeMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      filler6                                  |-> [i \in 1 .. 6 |-> 0],
      timestamp                                |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker                     |-> [i \in 1 .. 1 |-> 0],
      tradeNumber                              |-> [i \in 1 .. 8 |-> 0] ]

(* Futures Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedFuturesTradeCorrectionMessage ==
    { ZeroFuturesTradeCorrectionMessage }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.rootSymbol = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.deliveryMonth = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.deliveryYearFutures = one] : one \in Sample(2) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.deliveryDay = one] : one \in Sample(2) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.netChangeFuturesTradeMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroFuturesTradeCorrectionMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Strategy Trade Correction Message: 79 bytes                             *)
(***************************************************************************)

StrategyTradeCorrectionMessage ==
    [ exchangeId             : Sample(1),
      symbol                 : Sample(30),
      volume                 : Sample(8),
      tradePriceSign         : Sample(1),
      tradePriceFractionPair : Sample(7),
      netChangeSign          : Sample(1),
      netChangeFractionPair  : Sample(7),
      filler6                : Sample(6),
      timestamp              : Sample(9),
      priceIndicatorMarker   : Sample(1),
      tradeNumber            : Sample(8) ]

EncodeStrategyTradeCorrectionMessage(message) ==
    message.exchangeId
        \o message.symbol
        \o message.volume
        \o message.tradePriceSign
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFractionPair
        \o message.filler6
        \o message.timestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeStrategyTradeCorrectionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET symbol == ReadBytes(exchangeId.rest, 30) IN IF ~symbol.ok THEN Fail ELSE
    LET volume == ReadBytes(symbol.rest, 8) IN IF ~volume.ok THEN Fail ELSE
    LET tradePriceSign == ReadBytes(volume.rest, 1) IN IF ~tradePriceSign.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(tradePriceSign.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFractionPair.ok THEN Fail ELSE
    LET filler6 == ReadBytes(netChangeFractionPair.rest, 6) IN IF ~filler6.ok THEN Fail ELSE
    LET timestamp == ReadBytes(filler6.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId             |-> exchangeId.value,
         symbol                 |-> symbol.value,
         volume                 |-> volume.value,
         tradePriceSign         |-> tradePriceSign.value,
         tradePriceFractionPair |-> tradePriceFractionPair.value,
         netChangeSign          |-> netChangeSign.value,
         netChangeFractionPair  |-> netChangeFractionPair.value,
         filler6                |-> filler6.value,
         timestamp              |-> timestamp.value,
         priceIndicatorMarker   |-> priceIndicatorMarker.value,
         tradeNumber            |-> tradeNumber.value ], tradeNumber.rest)

ZeroStrategyTradeCorrectionMessage ==
    [ exchangeId             |-> [i \in 1 .. 1 |-> 0],
      symbol                 |-> [i \in 1 .. 30 |-> 0],
      volume                 |-> [i \in 1 .. 8 |-> 0],
      tradePriceSign         |-> [i \in 1 .. 1 |-> 0],
      tradePriceFractionPair |-> [i \in 1 .. 7 |-> 0],
      netChangeSign          |-> [i \in 1 .. 1 |-> 0],
      netChangeFractionPair  |-> [i \in 1 .. 7 |-> 0],
      filler6                |-> [i \in 1 .. 6 |-> 0],
      timestamp              |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker   |-> [i \in 1 .. 1 |-> 0],
      tradeNumber            |-> [i \in 1 .. 8 |-> 0] ]

(* Strategy Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedStrategyTradeCorrectionMessage ==
    { ZeroStrategyTradeCorrectionMessage }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.symbol = one] : one \in Sample(30) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.volume = one] : one \in Sample(8) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.tradePriceSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.netChangeFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.filler6 = one] : one \in Sample(6) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroStrategyTradeCorrectionMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Swap Future Trade Correction Message: 61 bytes                          *)
(***************************************************************************)

SwapFutureTradeCorrectionMessage ==
    [ exchangeId                               : Sample(1),
      rootSymbolSwapFuture                     : Sample(6),
      expiryMonthSwapFuture                    : Sample(1),
      expiryYear                               : Sample(2),
      expiryDay                                : Sample(2),
      tenor                                    : Sample(2),
      fixedRateFractionPair                    : Sample(6),
      tradeVolume                              : Sample(8),
      tradePriceFractionPair                   : Sample(7),
      netChangeSign                            : Sample(1),
      netChangeFuturesTradeMessageFractionPair : Sample(7),
      timestamp                                : Sample(9),
      priceIndicatorMarker                     : Sample(1),
      tradeNumber                              : Sample(8) ]

EncodeSwapFutureTradeCorrectionMessage(message) ==
    message.exchangeId
        \o message.rootSymbolSwapFuture
        \o message.expiryMonthSwapFuture
        \o message.expiryYear
        \o message.expiryDay
        \o message.tenor
        \o message.fixedRateFractionPair
        \o message.tradeVolume
        \o message.tradePriceFractionPair
        \o message.netChangeSign
        \o message.netChangeFuturesTradeMessageFractionPair
        \o message.timestamp
        \o message.priceIndicatorMarker
        \o message.tradeNumber

DecodeSwapFutureTradeCorrectionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbolSwapFuture == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbolSwapFuture.ok THEN Fail ELSE
    LET expiryMonthSwapFuture == ReadBytes(rootSymbolSwapFuture.rest, 1) IN IF ~expiryMonthSwapFuture.ok THEN Fail ELSE
    LET expiryYear == ReadBytes(expiryMonthSwapFuture.rest, 2) IN IF ~expiryYear.ok THEN Fail ELSE
    LET expiryDay == ReadBytes(expiryYear.rest, 2) IN IF ~expiryDay.ok THEN Fail ELSE
    LET tenor == ReadBytes(expiryDay.rest, 2) IN IF ~tenor.ok THEN Fail ELSE
    LET fixedRateFractionPair == ReadBytes(tenor.rest, 6) IN IF ~fixedRateFractionPair.ok THEN Fail ELSE
    LET tradeVolume == ReadBytes(fixedRateFractionPair.rest, 8) IN IF ~tradeVolume.ok THEN Fail ELSE
    LET tradePriceFractionPair == ReadBytes(tradeVolume.rest, 7) IN IF ~tradePriceFractionPair.ok THEN Fail ELSE
    LET netChangeSign == ReadBytes(tradePriceFractionPair.rest, 1) IN IF ~netChangeSign.ok THEN Fail ELSE
    LET netChangeFuturesTradeMessageFractionPair == ReadBytes(netChangeSign.rest, 7) IN IF ~netChangeFuturesTradeMessageFractionPair.ok THEN Fail ELSE
    LET timestamp == ReadBytes(netChangeFuturesTradeMessageFractionPair.rest, 9) IN IF ~timestamp.ok THEN Fail ELSE
    LET priceIndicatorMarker == ReadBytes(timestamp.rest, 1) IN IF ~priceIndicatorMarker.ok THEN Fail ELSE
    LET tradeNumber == ReadBytes(priceIndicatorMarker.rest, 8) IN IF ~tradeNumber.ok THEN Fail ELSE
    Ok([ exchangeId                               |-> exchangeId.value,
         rootSymbolSwapFuture                     |-> rootSymbolSwapFuture.value,
         expiryMonthSwapFuture                    |-> expiryMonthSwapFuture.value,
         expiryYear                               |-> expiryYear.value,
         expiryDay                                |-> expiryDay.value,
         tenor                                    |-> tenor.value,
         fixedRateFractionPair                    |-> fixedRateFractionPair.value,
         tradeVolume                              |-> tradeVolume.value,
         tradePriceFractionPair                   |-> tradePriceFractionPair.value,
         netChangeSign                            |-> netChangeSign.value,
         netChangeFuturesTradeMessageFractionPair |-> netChangeFuturesTradeMessageFractionPair.value,
         timestamp                                |-> timestamp.value,
         priceIndicatorMarker                     |-> priceIndicatorMarker.value,
         tradeNumber                              |-> tradeNumber.value ], tradeNumber.rest)

ZeroSwapFutureTradeCorrectionMessage ==
    [ exchangeId                               |-> [i \in 1 .. 1 |-> 0],
      rootSymbolSwapFuture                     |-> [i \in 1 .. 6 |-> 0],
      expiryMonthSwapFuture                    |-> [i \in 1 .. 1 |-> 0],
      expiryYear                               |-> [i \in 1 .. 2 |-> 0],
      expiryDay                                |-> [i \in 1 .. 2 |-> 0],
      tenor                                    |-> [i \in 1 .. 2 |-> 0],
      fixedRateFractionPair                    |-> [i \in 1 .. 6 |-> 0],
      tradeVolume                              |-> [i \in 1 .. 8 |-> 0],
      tradePriceFractionPair                   |-> [i \in 1 .. 7 |-> 0],
      netChangeSign                            |-> [i \in 1 .. 1 |-> 0],
      netChangeFuturesTradeMessageFractionPair |-> [i \in 1 .. 7 |-> 0],
      timestamp                                |-> [i \in 1 .. 9 |-> 0],
      priceIndicatorMarker                     |-> [i \in 1 .. 1 |-> 0],
      tradeNumber                              |-> [i \in 1 .. 8 |-> 0] ]

(* Swap Future Trade Correction Message at zero, then each field in turn at the values it is checked at *)
CheckedSwapFutureTradeCorrectionMessage ==
    { ZeroSwapFutureTradeCorrectionMessage }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.rootSymbolSwapFuture = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.expiryMonthSwapFuture = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.expiryYear = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.expiryDay = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.tenor = one] : one \in Sample(2) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.fixedRateFractionPair = one] : one \in Sample(6) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.tradeVolume = one] : one \in Sample(8) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.tradePriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.netChangeSign = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.netChangeFuturesTradeMessageFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.timestamp = one] : one \in Sample(9) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.priceIndicatorMarker = one] : one \in Sample(1) }
        \cup { [ZeroSwapFutureTradeCorrectionMessage EXCEPT !.tradeNumber = one] : one \in Sample(8) }

(***************************************************************************)
(* Group Status Message: 8 bytes                                           *)
(***************************************************************************)

GroupStatusMessage ==
    [ exchangeId      : Sample(1),
      rootSymbolGroup : Sample(6),
      groupStatus     : Sample(1) ]

EncodeGroupStatusMessage(message) ==
    message.exchangeId
        \o message.rootSymbolGroup
        \o message.groupStatus

DecodeGroupStatusMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET rootSymbolGroup == ReadBytes(exchangeId.rest, 6) IN IF ~rootSymbolGroup.ok THEN Fail ELSE
    LET groupStatus == ReadBytes(rootSymbolGroup.rest, 1) IN IF ~groupStatus.ok THEN Fail ELSE
    Ok([ exchangeId      |-> exchangeId.value,
         rootSymbolGroup |-> rootSymbolGroup.value,
         groupStatus     |-> groupStatus.value ], groupStatus.rest)

ZeroGroupStatusMessage ==
    [ exchangeId      |-> [i \in 1 .. 1 |-> 0],
      rootSymbolGroup |-> [i \in 1 .. 6 |-> 0],
      groupStatus     |-> [i \in 1 .. 1 |-> 0] ]

(* Group Status Message at zero, then each field in turn at the values it is checked at *)
CheckedGroupStatusMessage ==
    { ZeroGroupStatusMessage }
        \cup { [ZeroGroupStatusMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroGroupStatusMessage EXCEPT !.rootSymbolGroup = one] : one \in Sample(6) }
        \cup { [ZeroGroupStatusMessage EXCEPT !.groupStatus = one] : one \in Sample(1) }

(***************************************************************************)
(* Group Status Strategies Message: 4 bytes                                *)
(***************************************************************************)

GroupStatusStrategiesMessage ==
    [ exchangeId      : Sample(1),
      groupInstrument : Sample(2),
      groupStatus     : Sample(1) ]

EncodeGroupStatusStrategiesMessage(message) ==
    message.exchangeId
        \o message.groupInstrument
        \o message.groupStatus

DecodeGroupStatusStrategiesMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET groupInstrument == ReadBytes(exchangeId.rest, 2) IN IF ~groupInstrument.ok THEN Fail ELSE
    LET groupStatus == ReadBytes(groupInstrument.rest, 1) IN IF ~groupStatus.ok THEN Fail ELSE
    Ok([ exchangeId      |-> exchangeId.value,
         groupInstrument |-> groupInstrument.value,
         groupStatus     |-> groupStatus.value ], groupStatus.rest)

ZeroGroupStatusStrategiesMessage ==
    [ exchangeId      |-> [i \in 1 .. 1 |-> 0],
      groupInstrument |-> [i \in 1 .. 2 |-> 0],
      groupStatus     |-> [i \in 1 .. 1 |-> 0] ]

(* Group Status Strategies Message at zero, then each field in turn at the values it is checked at *)
CheckedGroupStatusStrategiesMessage ==
    { ZeroGroupStatusStrategiesMessage }
        \cup { [ZeroGroupStatusStrategiesMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroGroupStatusStrategiesMessage EXCEPT !.groupInstrument = one] : one \in Sample(2) }
        \cup { [ZeroGroupStatusStrategiesMessage EXCEPT !.groupStatus = one] : one \in Sample(1) }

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
    [ reserved : Sample(1),
      bulletin : Bulletin ]

EncodeBulletinsMessage(message) ==
    message.reserved
        \o EncodeUIntBE(message.bulletin.tag, 1)
        \o EncodeBulletin(message.bulletin)

DecodeBulletinsMessage(bytes) ==
    LET reserved == ReadBytes(bytes, 1) IN IF ~reserved.ok THEN Fail ELSE
    LET bulletinType == ReadUIntBE(reserved.rest, 1) IN IF ~bulletinType.ok THEN Fail ELSE
    LET bulletin == DecodeBulletin(bulletinType.value, bulletinType.rest) IN IF ~bulletin.ok THEN Fail ELSE
    Ok([ reserved |-> reserved.value,
         bulletin |-> bulletin.value ], bulletin.rest)

ZeroBulletinsMessage ==
    [ reserved |-> [i \in 1 .. 1 |-> 0],
      bulletin |-> ZeroBulletin ]

(* Bulletins Message at zero, then each field in turn at the values it is checked at *)
CheckedBulletinsMessage ==
    { ZeroBulletinsMessage }
        \cup { [ZeroBulletinsMessage EXCEPT !.reserved = one] : one \in Sample(1) }
        \cup { [ZeroBulletinsMessage EXCEPT !.bulletin = one] : one \in CheckedBulletin }

(***************************************************************************)
(* End Of Sales Message: 7 bytes                                           *)
(***************************************************************************)

EndOfSalesMessage ==
    [ reserved : Sample(1),
      time     : Sample(6) ]

EncodeEndOfSalesMessage(message) ==
    message.reserved
        \o message.time

DecodeEndOfSalesMessage(bytes) ==
    LET reserved == ReadBytes(bytes, 1) IN IF ~reserved.ok THEN Fail ELSE
    LET time == ReadBytes(reserved.rest, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ reserved |-> reserved.value,
         time     |-> time.value ], time.rest)

ZeroEndOfSalesMessage ==
    [ reserved |-> [i \in 1 .. 1 |-> 0],
      time     |-> [i \in 1 .. 6 |-> 0] ]

(* End Of Sales Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfSalesMessage ==
    { ZeroEndOfSalesMessage }
        \cup { [ZeroEndOfSalesMessage EXCEPT !.reserved = one] : one \in Sample(1) }
        \cup { [ZeroEndOfSalesMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Tick Entry Group: 14 bytes                                              *)
(***************************************************************************)

TickEntryGroup ==
    [ minPriceFractionPair  : Sample(7),
      tickPriceFractionPair : Sample(7) ]

EncodeTickEntryGroup(message) ==
    message.minPriceFractionPair
        \o message.tickPriceFractionPair

DecodeTickEntryGroup(bytes) ==
    LET minPriceFractionPair == ReadBytes(bytes, 7) IN IF ~minPriceFractionPair.ok THEN Fail ELSE
    LET tickPriceFractionPair == ReadBytes(minPriceFractionPair.rest, 7) IN IF ~tickPriceFractionPair.ok THEN Fail ELSE
    Ok([ minPriceFractionPair  |-> minPriceFractionPair.value,
         tickPriceFractionPair |-> tickPriceFractionPair.value ], tickPriceFractionPair.rest)

ZeroTickEntryGroup ==
    [ minPriceFractionPair  |-> [i \in 1 .. 7 |-> 0],
      tickPriceFractionPair |-> [i \in 1 .. 7 |-> 0] ]

(* Tick Entry Group at zero, then each field in turn at the values it is checked at *)
CheckedTickEntryGroup ==
    { ZeroTickEntryGroup }
        \cup { [ZeroTickEntryGroup EXCEPT !.minPriceFractionPair = one] : one \in Sample(7) }
        \cup { [ZeroTickEntryGroup EXCEPT !.tickPriceFractionPair = one] : one \in Sample(7) }

(* A run of Tick Entry Group, written one after another *)
RECURSIVE EncodeTickEntryGroupList(_)
EncodeTickEntryGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTickEntryGroup(Head(messages)) \o EncodeTickEntryGroupList(Tail(messages))

(* As many Tick Entry Group as the field that counts them says *)
RECURSIVE ReadTickEntryGroupList(_, _)
ReadTickEntryGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTickEntryGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTickEntryGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Tick Entry Group of each kind, for the lists that carry them *)
OneTickEntryGroup == { ZeroTickEntryGroup }

(***************************************************************************)
(* Tick Table Message                                                      *)
(***************************************************************************)

TickTableMessage ==
    [ exchangeId         : Sample(1),
      tickTableName      : Sample(50),
      tickTableShortName : Sample(2),
      tickEntryGroup     : SampleLists(OneTickEntryGroup) ]

EncodeTickTableMessage(message) ==
    message.exchangeId
        \o message.tickTableName
        \o message.tickTableShortName
        \o EncodeDigits(Len(message.tickEntryGroup), 2)
        \o EncodeTickEntryGroupList(message.tickEntryGroup)

DecodeTickTableMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET tickTableName == ReadBytes(exchangeId.rest, 50) IN IF ~tickTableName.ok THEN Fail ELSE
    LET tickTableShortName == ReadBytes(tickTableName.rest, 2) IN IF ~tickTableShortName.ok THEN Fail ELSE
    LET numberOfEntries == ReadDigits(tickTableShortName.rest, 2) IN IF ~numberOfEntries.ok THEN Fail ELSE
    LET tickEntryGroup == ReadTickEntryGroupList(numberOfEntries.rest, numberOfEntries.value) IN IF ~tickEntryGroup.ok THEN Fail ELSE
    Ok([ exchangeId         |-> exchangeId.value,
         tickTableName      |-> tickTableName.value,
         tickTableShortName |-> tickTableShortName.value,
         tickEntryGroup     |-> tickEntryGroup.value ], tickEntryGroup.rest)

ZeroTickTableMessage ==
    [ exchangeId         |-> [i \in 1 .. 1 |-> 0],
      tickTableName      |-> [i \in 1 .. 50 |-> 0],
      tickTableShortName |-> [i \in 1 .. 2 |-> 0],
      tickEntryGroup     |-> << >> ]

(* Tick Table Message at zero, then each field in turn at the values it is checked at *)
CheckedTickTableMessage ==
    { ZeroTickTableMessage }
        \cup { [ZeroTickTableMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroTickTableMessage EXCEPT !.tickTableName = one] : one \in Sample(50) }
        \cup { [ZeroTickTableMessage EXCEPT !.tickTableShortName = one] : one \in Sample(2) }
        \cup { [ZeroTickTableMessage EXCEPT !.tickEntryGroup = one] : one \in SampleLists(OneTickEntryGroup) }

(***************************************************************************)
(* End Of Transmission Message: 7 bytes                                    *)
(***************************************************************************)

EndOfTransmissionMessage ==
    [ exchangeId : Sample(1),
      time       : Sample(6) ]

EncodeEndOfTransmissionMessage(message) ==
    message.exchangeId
        \o message.time

DecodeEndOfTransmissionMessage(bytes) ==
    LET exchangeId == ReadBytes(bytes, 1) IN IF ~exchangeId.ok THEN Fail ELSE
    LET time == ReadBytes(exchangeId.rest, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ exchangeId |-> exchangeId.value,
         time       |-> time.value ], time.rest)

ZeroEndOfTransmissionMessage ==
    [ exchangeId |-> [i \in 1 .. 1 |-> 0],
      time       |-> [i \in 1 .. 6 |-> 0] ]

(* End Of Transmission Message at zero, then each field in turn at the values it is checked at *)
CheckedEndOfTransmissionMessage ==
    { ZeroEndOfTransmissionMessage }
        \cup { [ZeroEndOfTransmissionMessage EXCEPT !.exchangeId = one] : one \in Sample(1) }
        \cup { [ZeroEndOfTransmissionMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Circuit Assurance Message: 6 bytes                                      *)
(***************************************************************************)

CircuitAssuranceMessage ==
    [ time : Sample(6) ]

EncodeCircuitAssuranceMessage(message) ==
    message.time

DecodeCircuitAssuranceMessage(bytes) ==
    LET time == ReadBytes(bytes, 6) IN IF ~time.ok THEN Fail ELSE
    Ok([ time |-> time.value ], time.rest)

ZeroCircuitAssuranceMessage ==
    [ time |-> [i \in 1 .. 6 |-> 0] ]

(* Circuit Assurance Message at zero, then each field in turn at the values it is checked at *)
CheckedCircuitAssuranceMessage ==
    { ZeroCircuitAssuranceMessage }
        \cup { [ZeroCircuitAssuranceMessage EXCEPT !.time = one] : one \in Sample(6) }

(***************************************************************************)
(* Timebeat Message: 9 bytes                                               *)
(***************************************************************************)

TimebeatMessage ==
    [ timeWithMilliseconds : Sample(9) ]

EncodeTimebeatMessage(message) ==
    message.timeWithMilliseconds

DecodeTimebeatMessage(bytes) ==
    LET timeWithMilliseconds == ReadBytes(bytes, 9) IN IF ~timeWithMilliseconds.ok THEN Fail ELSE
    Ok([ timeWithMilliseconds |-> timeWithMilliseconds.value ], timeWithMilliseconds.rest)

ZeroTimebeatMessage ==
    [ timeWithMilliseconds |-> [i \in 1 .. 9 |-> 0] ]

(* Timebeat Message at zero, then each field in turn at the values it is checked at *)
CheckedTimebeatMessage ==
    { ZeroTimebeatMessage }
        \cup { [ZeroTimebeatMessage EXCEPT !.timeWithMilliseconds = one] : one \in Sample(9) }

(***************************************************************************)
(* Message Body, selected by Message Type                                  *)
(***************************************************************************)

OptionTradeMessageCode == 17184  \* "C "
FutureOptionsTradeMessageCode == 17218  \* "CB"
FuturesTradeMessageCode == 17222  \* "CF"
StrategyTradeMessageCode == 17235  \* "CS"
SwapFutureTradeMessageCode == 17239  \* "CW"
OptionRfqMessageCode == 17440  \* "D "
FutureOptionsRfqMessageCode == 17474  \* "DB"
FuturesRfqMessageCode == 17478  \* "DF"
StrategyRfqMessageCode == 17491  \* "DS"
SwapFutureRfqMessageCode == 17495  \* "DW"
InstrumentScheduleNoticeOptionMessageCode == 17696  \* "E "
InstrumentScheduleNoticeFuturesOptionMessageCode == 17730  \* "EB"
InstrumentScheduleNoticeFutureMessageCode == 17734  \* "EF"
InstrumentScheduleNoticeStrategyMessageCode == 17747  \* "ES"
InstrumentScheduleNoticeSwapFutureMessageCode == 17751  \* "EW"
OptionQuoteMessageCode == 17952  \* "F "
FutureOptionsQuoteMessageCode == 17986  \* "FB"
FuturesQuoteMessageCode == 17990  \* "FF"
StrategyQuoteMessageCode == 18003  \* "FS"
SwapFutureQuoteMessageCode == 18007  \* "FW"
OptionMarketDepthMessageCode == 18464  \* "H "
FutureOptionsMarketDepthMessageCode == 18498  \* "HB"
FuturesMarketDepthMessageCode == 18502  \* "HF"
StrategyMarketDepthMessageCode == 18515  \* "HS"
SwapFutureMarketDepthMessageCode == 18519  \* "HW"
OptionTradeCancellationMessageCode == 18720  \* "I "
FutureOptionsTradeCancellationMessageCode == 18754  \* "IB"
FuturesTradeCancellationMessageCode == 18758  \* "IF"
StrategyTradeCancellationMessageCode == 18771  \* "IS"
SwapFutureTradeCancellationMessageCode == 18775  \* "IW"
OptionInstrumentKeysMessageCode == 18976  \* "J "
FutureOptionsInstrumentKeysMessageCode == 19010  \* "JB"
UnderlyingInstrumentKeysMessageCode == 19013  \* "JE"
FuturesInstrumentKeysMessageCode == 19014  \* "JF"
StrategyInstrumentKeysMessageCode == 19027  \* "JS"
SwapFutureInstrumentKeysMessageCode == 19031  \* "JW"
OptionSummaryMessageCode == 20000  \* "N "
FutureOptionsSummaryMessageCode == 20034  \* "NB"
FuturesSummaryMessageCode == 20038  \* "NF"
StrategySummaryMessageCode == 20051  \* "NS"
SwapFutureSummaryMessageCode == 20055  \* "NW"
BeginningOfOptionsSummaryMessageCode == 20768  \* "Q "
BeginningOfFutureOptionsSummaryMessageCode == 20802  \* "QB"
BeginningOfFuturesSummaryMessageCode == 20806  \* "QF"
BeginningOfStrategySummaryMessageCode == 20819  \* "QS"
SwapFutureBeginningOfSummaryMessageCode == 20823  \* "QW"
OptionTradeCorrectionMessageCode == 22560  \* "X "
FutureOptionsTradeCorrectionMessageCode == 22594  \* "XB"
FuturesTradeCorrectionMessageCode == 22598  \* "XF"
StrategyTradeCorrectionMessageCode == 22611  \* "XS"
SwapFutureTradeCorrectionMessageCode == 22615  \* "XW"
GroupStatusMessageCode == 18258  \* "GR"
GroupStatusStrategiesMessageCode == 18259  \* "GS"
BulletinsMessageCode == 19488  \* "L "
EndOfSalesMessageCode == 21280  \* "S "
TickTableMessageCode == 21588  \* "TT"
EndOfTransmissionMessageCode == 21792  \* "U "
CircuitAssuranceMessageCode == 22048  \* "V "
TimebeatMessageCode == 23072  \* "Z "

MessageBody ==
    [ tag : {OptionTradeMessageCode}, body : OptionTradeMessage ]
        \cup [ tag : {FutureOptionsTradeMessageCode}, body : FutureOptionsTradeMessage ]
        \cup [ tag : {FuturesTradeMessageCode}, body : FuturesTradeMessage ]
        \cup [ tag : {StrategyTradeMessageCode}, body : StrategyTradeMessage ]
        \cup [ tag : {SwapFutureTradeMessageCode}, body : SwapFutureTradeMessage ]
        \cup [ tag : {OptionRfqMessageCode}, body : OptionRfqMessage ]
        \cup [ tag : {FutureOptionsRfqMessageCode}, body : FutureOptionsRfqMessage ]
        \cup [ tag : {FuturesRfqMessageCode}, body : FuturesRfqMessage ]
        \cup [ tag : {StrategyRfqMessageCode}, body : StrategyRfqMessage ]
        \cup [ tag : {SwapFutureRfqMessageCode}, body : SwapFutureRfqMessage ]
        \cup [ tag : {InstrumentScheduleNoticeOptionMessageCode}, body : InstrumentScheduleNoticeOptionMessage ]
        \cup [ tag : {InstrumentScheduleNoticeFuturesOptionMessageCode}, body : InstrumentScheduleNoticeFuturesOptionMessage ]
        \cup [ tag : {InstrumentScheduleNoticeFutureMessageCode}, body : InstrumentScheduleNoticeFutureMessage ]
        \cup [ tag : {InstrumentScheduleNoticeStrategyMessageCode}, body : InstrumentScheduleNoticeStrategyMessage ]
        \cup [ tag : {InstrumentScheduleNoticeSwapFutureMessageCode}, body : InstrumentScheduleNoticeSwapFutureMessage ]
        \cup [ tag : {OptionQuoteMessageCode}, body : OptionQuoteMessage ]
        \cup [ tag : {FutureOptionsQuoteMessageCode}, body : FutureOptionsQuoteMessage ]
        \cup [ tag : {FuturesQuoteMessageCode}, body : FuturesQuoteMessage ]
        \cup [ tag : {StrategyQuoteMessageCode}, body : StrategyQuoteMessage ]
        \cup [ tag : {SwapFutureQuoteMessageCode}, body : SwapFutureQuoteMessage ]
        \cup [ tag : {OptionMarketDepthMessageCode}, body : OptionMarketDepthMessage ]
        \cup [ tag : {FutureOptionsMarketDepthMessageCode}, body : FutureOptionsMarketDepthMessage ]
        \cup [ tag : {FuturesMarketDepthMessageCode}, body : FuturesMarketDepthMessage ]
        \cup [ tag : {StrategyMarketDepthMessageCode}, body : StrategyMarketDepthMessage ]
        \cup [ tag : {SwapFutureMarketDepthMessageCode}, body : SwapFutureMarketDepthMessage ]
        \cup [ tag : {OptionTradeCancellationMessageCode}, body : OptionTradeCancellationMessage ]
        \cup [ tag : {FutureOptionsTradeCancellationMessageCode}, body : FutureOptionsTradeCancellationMessage ]
        \cup [ tag : {FuturesTradeCancellationMessageCode}, body : FuturesTradeCancellationMessage ]
        \cup [ tag : {StrategyTradeCancellationMessageCode}, body : StrategyTradeCancellationMessage ]
        \cup [ tag : {SwapFutureTradeCancellationMessageCode}, body : SwapFutureTradeCancellationMessage ]
        \cup [ tag : {OptionInstrumentKeysMessageCode}, body : OptionInstrumentKeysMessage ]
        \cup [ tag : {FutureOptionsInstrumentKeysMessageCode}, body : FutureOptionsInstrumentKeysMessage ]
        \cup [ tag : {UnderlyingInstrumentKeysMessageCode}, body : UnderlyingInstrumentKeysMessage ]
        \cup [ tag : {FuturesInstrumentKeysMessageCode}, body : FuturesInstrumentKeysMessage ]
        \cup [ tag : {StrategyInstrumentKeysMessageCode}, body : StrategyInstrumentKeysMessage ]
        \cup [ tag : {SwapFutureInstrumentKeysMessageCode}, body : SwapFutureInstrumentKeysMessage ]
        \cup [ tag : {OptionSummaryMessageCode}, body : OptionSummaryMessage ]
        \cup [ tag : {FutureOptionsSummaryMessageCode}, body : FutureOptionsSummaryMessage ]
        \cup [ tag : {FuturesSummaryMessageCode}, body : FuturesSummaryMessage ]
        \cup [ tag : {StrategySummaryMessageCode}, body : StrategySummaryMessage ]
        \cup [ tag : {SwapFutureSummaryMessageCode}, body : SwapFutureSummaryMessage ]
        \cup [ tag : {BeginningOfOptionsSummaryMessageCode}, body : BeginningOfOptionsSummaryMessage ]
        \cup [ tag : {BeginningOfFutureOptionsSummaryMessageCode}, body : BeginningOfFutureOptionsSummaryMessage ]
        \cup [ tag : {BeginningOfFuturesSummaryMessageCode}, body : BeginningOfFuturesSummaryMessage ]
        \cup [ tag : {BeginningOfStrategySummaryMessageCode}, body : BeginningOfStrategySummaryMessage ]
        \cup [ tag : {SwapFutureBeginningOfSummaryMessageCode}, body : SwapFutureBeginningOfSummaryMessage ]
        \cup [ tag : {OptionTradeCorrectionMessageCode}, body : OptionTradeCorrectionMessage ]
        \cup [ tag : {FutureOptionsTradeCorrectionMessageCode}, body : FutureOptionsTradeCorrectionMessage ]
        \cup [ tag : {FuturesTradeCorrectionMessageCode}, body : FuturesTradeCorrectionMessage ]
        \cup [ tag : {StrategyTradeCorrectionMessageCode}, body : StrategyTradeCorrectionMessage ]
        \cup [ tag : {SwapFutureTradeCorrectionMessageCode}, body : SwapFutureTradeCorrectionMessage ]
        \cup [ tag : {GroupStatusMessageCode}, body : GroupStatusMessage ]
        \cup [ tag : {GroupStatusStrategiesMessageCode}, body : GroupStatusStrategiesMessage ]
        \cup [ tag : {BulletinsMessageCode}, body : BulletinsMessage ]
        \cup [ tag : {EndOfSalesMessageCode}, body : EndOfSalesMessage ]
        \cup [ tag : {TickTableMessageCode}, body : TickTableMessage ]
        \cup [ tag : {EndOfTransmissionMessageCode}, body : EndOfTransmissionMessage ]
        \cup [ tag : {CircuitAssuranceMessageCode}, body : CircuitAssuranceMessage ]
        \cup [ tag : {TimebeatMessageCode}, body : TimebeatMessage ]

EncodeMessageBody(message) ==
    CASE message.tag = OptionTradeMessageCode -> EncodeOptionTradeMessage(message.body)
      [] message.tag = FutureOptionsTradeMessageCode -> EncodeFutureOptionsTradeMessage(message.body)
      [] message.tag = FuturesTradeMessageCode -> EncodeFuturesTradeMessage(message.body)
      [] message.tag = StrategyTradeMessageCode -> EncodeStrategyTradeMessage(message.body)
      [] message.tag = SwapFutureTradeMessageCode -> EncodeSwapFutureTradeMessage(message.body)
      [] message.tag = OptionRfqMessageCode -> EncodeOptionRfqMessage(message.body)
      [] message.tag = FutureOptionsRfqMessageCode -> EncodeFutureOptionsRfqMessage(message.body)
      [] message.tag = FuturesRfqMessageCode -> EncodeFuturesRfqMessage(message.body)
      [] message.tag = StrategyRfqMessageCode -> EncodeStrategyRfqMessage(message.body)
      [] message.tag = SwapFutureRfqMessageCode -> EncodeSwapFutureRfqMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeOptionMessageCode -> EncodeInstrumentScheduleNoticeOptionMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeFuturesOptionMessageCode -> EncodeInstrumentScheduleNoticeFuturesOptionMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeFutureMessageCode -> EncodeInstrumentScheduleNoticeFutureMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeStrategyMessageCode -> EncodeInstrumentScheduleNoticeStrategyMessage(message.body)
      [] message.tag = InstrumentScheduleNoticeSwapFutureMessageCode -> EncodeInstrumentScheduleNoticeSwapFutureMessage(message.body)
      [] message.tag = OptionQuoteMessageCode -> EncodeOptionQuoteMessage(message.body)
      [] message.tag = FutureOptionsQuoteMessageCode -> EncodeFutureOptionsQuoteMessage(message.body)
      [] message.tag = FuturesQuoteMessageCode -> EncodeFuturesQuoteMessage(message.body)
      [] message.tag = StrategyQuoteMessageCode -> EncodeStrategyQuoteMessage(message.body)
      [] message.tag = SwapFutureQuoteMessageCode -> EncodeSwapFutureQuoteMessage(message.body)
      [] message.tag = OptionMarketDepthMessageCode -> EncodeOptionMarketDepthMessage(message.body)
      [] message.tag = FutureOptionsMarketDepthMessageCode -> EncodeFutureOptionsMarketDepthMessage(message.body)
      [] message.tag = FuturesMarketDepthMessageCode -> EncodeFuturesMarketDepthMessage(message.body)
      [] message.tag = StrategyMarketDepthMessageCode -> EncodeStrategyMarketDepthMessage(message.body)
      [] message.tag = SwapFutureMarketDepthMessageCode -> EncodeSwapFutureMarketDepthMessage(message.body)
      [] message.tag = OptionTradeCancellationMessageCode -> EncodeOptionTradeCancellationMessage(message.body)
      [] message.tag = FutureOptionsTradeCancellationMessageCode -> EncodeFutureOptionsTradeCancellationMessage(message.body)
      [] message.tag = FuturesTradeCancellationMessageCode -> EncodeFuturesTradeCancellationMessage(message.body)
      [] message.tag = StrategyTradeCancellationMessageCode -> EncodeStrategyTradeCancellationMessage(message.body)
      [] message.tag = SwapFutureTradeCancellationMessageCode -> EncodeSwapFutureTradeCancellationMessage(message.body)
      [] message.tag = OptionInstrumentKeysMessageCode -> EncodeOptionInstrumentKeysMessage(message.body)
      [] message.tag = FutureOptionsInstrumentKeysMessageCode -> EncodeFutureOptionsInstrumentKeysMessage(message.body)
      [] message.tag = UnderlyingInstrumentKeysMessageCode -> EncodeUnderlyingInstrumentKeysMessage(message.body)
      [] message.tag = FuturesInstrumentKeysMessageCode -> EncodeFuturesInstrumentKeysMessage(message.body)
      [] message.tag = StrategyInstrumentKeysMessageCode -> EncodeStrategyInstrumentKeysMessage(message.body)
      [] message.tag = SwapFutureInstrumentKeysMessageCode -> EncodeSwapFutureInstrumentKeysMessage(message.body)
      [] message.tag = OptionSummaryMessageCode -> EncodeOptionSummaryMessage(message.body)
      [] message.tag = FutureOptionsSummaryMessageCode -> EncodeFutureOptionsSummaryMessage(message.body)
      [] message.tag = FuturesSummaryMessageCode -> EncodeFuturesSummaryMessage(message.body)
      [] message.tag = StrategySummaryMessageCode -> EncodeStrategySummaryMessage(message.body)
      [] message.tag = SwapFutureSummaryMessageCode -> EncodeSwapFutureSummaryMessage(message.body)
      [] message.tag = BeginningOfOptionsSummaryMessageCode -> EncodeBeginningOfOptionsSummaryMessage(message.body)
      [] message.tag = BeginningOfFutureOptionsSummaryMessageCode -> EncodeBeginningOfFutureOptionsSummaryMessage(message.body)
      [] message.tag = BeginningOfFuturesSummaryMessageCode -> EncodeBeginningOfFuturesSummaryMessage(message.body)
      [] message.tag = BeginningOfStrategySummaryMessageCode -> EncodeBeginningOfStrategySummaryMessage(message.body)
      [] message.tag = SwapFutureBeginningOfSummaryMessageCode -> EncodeSwapFutureBeginningOfSummaryMessage(message.body)
      [] message.tag = OptionTradeCorrectionMessageCode -> EncodeOptionTradeCorrectionMessage(message.body)
      [] message.tag = FutureOptionsTradeCorrectionMessageCode -> EncodeFutureOptionsTradeCorrectionMessage(message.body)
      [] message.tag = FuturesTradeCorrectionMessageCode -> EncodeFuturesTradeCorrectionMessage(message.body)
      [] message.tag = StrategyTradeCorrectionMessageCode -> EncodeStrategyTradeCorrectionMessage(message.body)
      [] message.tag = SwapFutureTradeCorrectionMessageCode -> EncodeSwapFutureTradeCorrectionMessage(message.body)
      [] message.tag = GroupStatusMessageCode -> EncodeGroupStatusMessage(message.body)
      [] message.tag = GroupStatusStrategiesMessageCode -> EncodeGroupStatusStrategiesMessage(message.body)
      [] message.tag = BulletinsMessageCode -> EncodeBulletinsMessage(message.body)
      [] message.tag = EndOfSalesMessageCode -> EncodeEndOfSalesMessage(message.body)
      [] message.tag = TickTableMessageCode -> EncodeTickTableMessage(message.body)
      [] message.tag = EndOfTransmissionMessageCode -> EncodeEndOfTransmissionMessage(message.body)
      [] message.tag = CircuitAssuranceMessageCode -> EncodeCircuitAssuranceMessage(message.body)
      [] message.tag = TimebeatMessageCode -> EncodeTimebeatMessage(message.body)

DecodeMessageBody(tag, bytes) ==
    LET read ==
            CASE tag = OptionTradeMessageCode -> DecodeOptionTradeMessage(bytes)
              [] tag = FutureOptionsTradeMessageCode -> DecodeFutureOptionsTradeMessage(bytes)
              [] tag = FuturesTradeMessageCode -> DecodeFuturesTradeMessage(bytes)
              [] tag = StrategyTradeMessageCode -> DecodeStrategyTradeMessage(bytes)
              [] tag = SwapFutureTradeMessageCode -> DecodeSwapFutureTradeMessage(bytes)
              [] tag = OptionRfqMessageCode -> DecodeOptionRfqMessage(bytes)
              [] tag = FutureOptionsRfqMessageCode -> DecodeFutureOptionsRfqMessage(bytes)
              [] tag = FuturesRfqMessageCode -> DecodeFuturesRfqMessage(bytes)
              [] tag = StrategyRfqMessageCode -> DecodeStrategyRfqMessage(bytes)
              [] tag = SwapFutureRfqMessageCode -> DecodeSwapFutureRfqMessage(bytes)
              [] tag = InstrumentScheduleNoticeOptionMessageCode -> DecodeInstrumentScheduleNoticeOptionMessage(bytes)
              [] tag = InstrumentScheduleNoticeFuturesOptionMessageCode -> DecodeInstrumentScheduleNoticeFuturesOptionMessage(bytes)
              [] tag = InstrumentScheduleNoticeFutureMessageCode -> DecodeInstrumentScheduleNoticeFutureMessage(bytes)
              [] tag = InstrumentScheduleNoticeStrategyMessageCode -> DecodeInstrumentScheduleNoticeStrategyMessage(bytes)
              [] tag = InstrumentScheduleNoticeSwapFutureMessageCode -> DecodeInstrumentScheduleNoticeSwapFutureMessage(bytes)
              [] tag = OptionQuoteMessageCode -> DecodeOptionQuoteMessage(bytes)
              [] tag = FutureOptionsQuoteMessageCode -> DecodeFutureOptionsQuoteMessage(bytes)
              [] tag = FuturesQuoteMessageCode -> DecodeFuturesQuoteMessage(bytes)
              [] tag = StrategyQuoteMessageCode -> DecodeStrategyQuoteMessage(bytes)
              [] tag = SwapFutureQuoteMessageCode -> DecodeSwapFutureQuoteMessage(bytes)
              [] tag = OptionMarketDepthMessageCode -> DecodeOptionMarketDepthMessage(bytes)
              [] tag = FutureOptionsMarketDepthMessageCode -> DecodeFutureOptionsMarketDepthMessage(bytes)
              [] tag = FuturesMarketDepthMessageCode -> DecodeFuturesMarketDepthMessage(bytes)
              [] tag = StrategyMarketDepthMessageCode -> DecodeStrategyMarketDepthMessage(bytes)
              [] tag = SwapFutureMarketDepthMessageCode -> DecodeSwapFutureMarketDepthMessage(bytes)
              [] tag = OptionTradeCancellationMessageCode -> DecodeOptionTradeCancellationMessage(bytes)
              [] tag = FutureOptionsTradeCancellationMessageCode -> DecodeFutureOptionsTradeCancellationMessage(bytes)
              [] tag = FuturesTradeCancellationMessageCode -> DecodeFuturesTradeCancellationMessage(bytes)
              [] tag = StrategyTradeCancellationMessageCode -> DecodeStrategyTradeCancellationMessage(bytes)
              [] tag = SwapFutureTradeCancellationMessageCode -> DecodeSwapFutureTradeCancellationMessage(bytes)
              [] tag = OptionInstrumentKeysMessageCode -> DecodeOptionInstrumentKeysMessage(bytes)
              [] tag = FutureOptionsInstrumentKeysMessageCode -> DecodeFutureOptionsInstrumentKeysMessage(bytes)
              [] tag = UnderlyingInstrumentKeysMessageCode -> DecodeUnderlyingInstrumentKeysMessage(bytes)
              [] tag = FuturesInstrumentKeysMessageCode -> DecodeFuturesInstrumentKeysMessage(bytes)
              [] tag = StrategyInstrumentKeysMessageCode -> DecodeStrategyInstrumentKeysMessage(bytes)
              [] tag = SwapFutureInstrumentKeysMessageCode -> DecodeSwapFutureInstrumentKeysMessage(bytes)
              [] tag = OptionSummaryMessageCode -> DecodeOptionSummaryMessage(bytes)
              [] tag = FutureOptionsSummaryMessageCode -> DecodeFutureOptionsSummaryMessage(bytes)
              [] tag = FuturesSummaryMessageCode -> DecodeFuturesSummaryMessage(bytes)
              [] tag = StrategySummaryMessageCode -> DecodeStrategySummaryMessage(bytes)
              [] tag = SwapFutureSummaryMessageCode -> DecodeSwapFutureSummaryMessage(bytes)
              [] tag = BeginningOfOptionsSummaryMessageCode -> DecodeBeginningOfOptionsSummaryMessage(bytes)
              [] tag = BeginningOfFutureOptionsSummaryMessageCode -> DecodeBeginningOfFutureOptionsSummaryMessage(bytes)
              [] tag = BeginningOfFuturesSummaryMessageCode -> DecodeBeginningOfFuturesSummaryMessage(bytes)
              [] tag = BeginningOfStrategySummaryMessageCode -> DecodeBeginningOfStrategySummaryMessage(bytes)
              [] tag = SwapFutureBeginningOfSummaryMessageCode -> DecodeSwapFutureBeginningOfSummaryMessage(bytes)
              [] tag = OptionTradeCorrectionMessageCode -> DecodeOptionTradeCorrectionMessage(bytes)
              [] tag = FutureOptionsTradeCorrectionMessageCode -> DecodeFutureOptionsTradeCorrectionMessage(bytes)
              [] tag = FuturesTradeCorrectionMessageCode -> DecodeFuturesTradeCorrectionMessage(bytes)
              [] tag = StrategyTradeCorrectionMessageCode -> DecodeStrategyTradeCorrectionMessage(bytes)
              [] tag = SwapFutureTradeCorrectionMessageCode -> DecodeSwapFutureTradeCorrectionMessage(bytes)
              [] tag = GroupStatusMessageCode -> DecodeGroupStatusMessage(bytes)
              [] tag = GroupStatusStrategiesMessageCode -> DecodeGroupStatusStrategiesMessage(bytes)
              [] tag = BulletinsMessageCode -> DecodeBulletinsMessage(bytes)
              [] tag = EndOfSalesMessageCode -> DecodeEndOfSalesMessage(bytes)
              [] tag = TickTableMessageCode -> DecodeTickTableMessage(bytes)
              [] tag = EndOfTransmissionMessageCode -> DecodeEndOfTransmissionMessage(bytes)
              [] tag = CircuitAssuranceMessageCode -> DecodeCircuitAssuranceMessage(bytes)
              [] tag = TimebeatMessageCode -> DecodeTimebeatMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroMessageBody == [tag |-> OptionTradeMessageCode, body |-> ZeroOptionTradeMessage]

(* Each Message Body in turn, at the values the message it names is checked at *)
CheckedMessageBody ==
    { [tag |-> OptionTradeMessageCode, body |-> one] : one \in CheckedOptionTradeMessage }
        \cup { [tag |-> FutureOptionsTradeMessageCode, body |-> one] : one \in CheckedFutureOptionsTradeMessage }
        \cup { [tag |-> FuturesTradeMessageCode, body |-> one] : one \in CheckedFuturesTradeMessage }
        \cup { [tag |-> StrategyTradeMessageCode, body |-> one] : one \in CheckedStrategyTradeMessage }
        \cup { [tag |-> SwapFutureTradeMessageCode, body |-> one] : one \in CheckedSwapFutureTradeMessage }
        \cup { [tag |-> OptionRfqMessageCode, body |-> one] : one \in CheckedOptionRfqMessage }
        \cup { [tag |-> FutureOptionsRfqMessageCode, body |-> one] : one \in CheckedFutureOptionsRfqMessage }
        \cup { [tag |-> FuturesRfqMessageCode, body |-> one] : one \in CheckedFuturesRfqMessage }
        \cup { [tag |-> StrategyRfqMessageCode, body |-> one] : one \in CheckedStrategyRfqMessage }
        \cup { [tag |-> SwapFutureRfqMessageCode, body |-> one] : one \in CheckedSwapFutureRfqMessage }
        \cup { [tag |-> InstrumentScheduleNoticeOptionMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeOptionMessage }
        \cup { [tag |-> InstrumentScheduleNoticeFuturesOptionMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeFuturesOptionMessage }
        \cup { [tag |-> InstrumentScheduleNoticeFutureMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeFutureMessage }
        \cup { [tag |-> InstrumentScheduleNoticeStrategyMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeStrategyMessage }
        \cup { [tag |-> InstrumentScheduleNoticeSwapFutureMessageCode, body |-> one] : one \in CheckedInstrumentScheduleNoticeSwapFutureMessage }
        \cup { [tag |-> OptionQuoteMessageCode, body |-> one] : one \in CheckedOptionQuoteMessage }
        \cup { [tag |-> FutureOptionsQuoteMessageCode, body |-> one] : one \in CheckedFutureOptionsQuoteMessage }
        \cup { [tag |-> FuturesQuoteMessageCode, body |-> one] : one \in CheckedFuturesQuoteMessage }
        \cup { [tag |-> StrategyQuoteMessageCode, body |-> one] : one \in CheckedStrategyQuoteMessage }
        \cup { [tag |-> SwapFutureQuoteMessageCode, body |-> one] : one \in CheckedSwapFutureQuoteMessage }
        \cup { [tag |-> OptionMarketDepthMessageCode, body |-> one] : one \in CheckedOptionMarketDepthMessage }
        \cup { [tag |-> FutureOptionsMarketDepthMessageCode, body |-> one] : one \in CheckedFutureOptionsMarketDepthMessage }
        \cup { [tag |-> FuturesMarketDepthMessageCode, body |-> one] : one \in CheckedFuturesMarketDepthMessage }
        \cup { [tag |-> StrategyMarketDepthMessageCode, body |-> one] : one \in CheckedStrategyMarketDepthMessage }
        \cup { [tag |-> SwapFutureMarketDepthMessageCode, body |-> one] : one \in CheckedSwapFutureMarketDepthMessage }
        \cup { [tag |-> OptionTradeCancellationMessageCode, body |-> one] : one \in CheckedOptionTradeCancellationMessage }
        \cup { [tag |-> FutureOptionsTradeCancellationMessageCode, body |-> one] : one \in CheckedFutureOptionsTradeCancellationMessage }
        \cup { [tag |-> FuturesTradeCancellationMessageCode, body |-> one] : one \in CheckedFuturesTradeCancellationMessage }
        \cup { [tag |-> StrategyTradeCancellationMessageCode, body |-> one] : one \in CheckedStrategyTradeCancellationMessage }
        \cup { [tag |-> SwapFutureTradeCancellationMessageCode, body |-> one] : one \in CheckedSwapFutureTradeCancellationMessage }
        \cup { [tag |-> OptionInstrumentKeysMessageCode, body |-> one] : one \in CheckedOptionInstrumentKeysMessage }
        \cup { [tag |-> FutureOptionsInstrumentKeysMessageCode, body |-> one] : one \in CheckedFutureOptionsInstrumentKeysMessage }
        \cup { [tag |-> UnderlyingInstrumentKeysMessageCode, body |-> one] : one \in CheckedUnderlyingInstrumentKeysMessage }
        \cup { [tag |-> FuturesInstrumentKeysMessageCode, body |-> one] : one \in CheckedFuturesInstrumentKeysMessage }
        \cup { [tag |-> StrategyInstrumentKeysMessageCode, body |-> one] : one \in CheckedStrategyInstrumentKeysMessage }
        \cup { [tag |-> SwapFutureInstrumentKeysMessageCode, body |-> one] : one \in CheckedSwapFutureInstrumentKeysMessage }
        \cup { [tag |-> OptionSummaryMessageCode, body |-> one] : one \in CheckedOptionSummaryMessage }
        \cup { [tag |-> FutureOptionsSummaryMessageCode, body |-> one] : one \in CheckedFutureOptionsSummaryMessage }
        \cup { [tag |-> FuturesSummaryMessageCode, body |-> one] : one \in CheckedFuturesSummaryMessage }
        \cup { [tag |-> StrategySummaryMessageCode, body |-> one] : one \in CheckedStrategySummaryMessage }
        \cup { [tag |-> SwapFutureSummaryMessageCode, body |-> one] : one \in CheckedSwapFutureSummaryMessage }
        \cup { [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> one] : one \in CheckedBeginningOfOptionsSummaryMessage }
        \cup { [tag |-> BeginningOfFutureOptionsSummaryMessageCode, body |-> one] : one \in CheckedBeginningOfFutureOptionsSummaryMessage }
        \cup { [tag |-> BeginningOfFuturesSummaryMessageCode, body |-> one] : one \in CheckedBeginningOfFuturesSummaryMessage }
        \cup { [tag |-> BeginningOfStrategySummaryMessageCode, body |-> one] : one \in CheckedBeginningOfStrategySummaryMessage }
        \cup { [tag |-> SwapFutureBeginningOfSummaryMessageCode, body |-> one] : one \in CheckedSwapFutureBeginningOfSummaryMessage }
        \cup { [tag |-> OptionTradeCorrectionMessageCode, body |-> one] : one \in CheckedOptionTradeCorrectionMessage }
        \cup { [tag |-> FutureOptionsTradeCorrectionMessageCode, body |-> one] : one \in CheckedFutureOptionsTradeCorrectionMessage }
        \cup { [tag |-> FuturesTradeCorrectionMessageCode, body |-> one] : one \in CheckedFuturesTradeCorrectionMessage }
        \cup { [tag |-> StrategyTradeCorrectionMessageCode, body |-> one] : one \in CheckedStrategyTradeCorrectionMessage }
        \cup { [tag |-> SwapFutureTradeCorrectionMessageCode, body |-> one] : one \in CheckedSwapFutureTradeCorrectionMessage }
        \cup { [tag |-> GroupStatusMessageCode, body |-> one] : one \in CheckedGroupStatusMessage }
        \cup { [tag |-> GroupStatusStrategiesMessageCode, body |-> one] : one \in CheckedGroupStatusStrategiesMessage }
        \cup { [tag |-> BulletinsMessageCode, body |-> one] : one \in CheckedBulletinsMessage }
        \cup { [tag |-> EndOfSalesMessageCode, body |-> one] : one \in CheckedEndOfSalesMessage }
        \cup { [tag |-> TickTableMessageCode, body |-> one] : one \in CheckedTickTableMessage }
        \cup { [tag |-> EndOfTransmissionMessageCode, body |-> one] : one \in CheckedEndOfTransmissionMessage }
        \cup { [tag |-> CircuitAssuranceMessageCode, body |-> one] : one \in CheckedCircuitAssuranceMessage }
        \cup { [tag |-> TimebeatMessageCode, body |-> one] : one \in CheckedTimebeatMessage }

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
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureTradeMessageCode, body |-> ZeroSwapFutureTradeMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionRfqMessageCode, body |-> ZeroOptionRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsRfqMessageCode, body |-> ZeroFutureOptionsRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesRfqMessageCode, body |-> ZeroFuturesRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyRfqMessageCode, body |-> ZeroStrategyRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureRfqMessageCode, body |-> ZeroSwapFutureRfqMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeOptionMessageCode, body |-> ZeroInstrumentScheduleNoticeOptionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeFuturesOptionMessageCode, body |-> ZeroInstrumentScheduleNoticeFuturesOptionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeFutureMessageCode, body |-> ZeroInstrumentScheduleNoticeFutureMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeStrategyMessageCode, body |-> ZeroInstrumentScheduleNoticeStrategyMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeSwapFutureMessageCode, body |-> ZeroInstrumentScheduleNoticeSwapFutureMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionQuoteMessageCode, body |-> ZeroOptionQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsQuoteMessageCode, body |-> ZeroFutureOptionsQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesQuoteMessageCode, body |-> ZeroFuturesQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyQuoteMessageCode, body |-> ZeroStrategyQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureQuoteMessageCode, body |-> ZeroSwapFutureQuoteMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionMarketDepthMessageCode, body |-> ZeroOptionMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsMarketDepthMessageCode, body |-> ZeroFutureOptionsMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesMarketDepthMessageCode, body |-> ZeroFuturesMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyMarketDepthMessageCode, body |-> ZeroStrategyMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureMarketDepthMessageCode, body |-> ZeroSwapFutureMarketDepthMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionTradeCancellationMessageCode, body |-> ZeroOptionTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsTradeCancellationMessageCode, body |-> ZeroFutureOptionsTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesTradeCancellationMessageCode, body |-> ZeroFuturesTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyTradeCancellationMessageCode, body |-> ZeroStrategyTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureTradeCancellationMessageCode, body |-> ZeroSwapFutureTradeCancellationMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionInstrumentKeysMessageCode, body |-> ZeroOptionInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsInstrumentKeysMessageCode, body |-> ZeroFutureOptionsInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> UnderlyingInstrumentKeysMessageCode, body |-> ZeroUnderlyingInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesInstrumentKeysMessageCode, body |-> ZeroFuturesInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyInstrumentKeysMessageCode, body |-> ZeroStrategyInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureInstrumentKeysMessageCode, body |-> ZeroSwapFutureInstrumentKeysMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionSummaryMessageCode, body |-> ZeroOptionSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsSummaryMessageCode, body |-> ZeroFutureOptionsSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesSummaryMessageCode, body |-> ZeroFuturesSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategySummaryMessageCode, body |-> ZeroStrategySummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureSummaryMessageCode, body |-> ZeroSwapFutureSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> ZeroBeginningOfOptionsSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfFutureOptionsSummaryMessageCode, body |-> ZeroBeginningOfFutureOptionsSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfFuturesSummaryMessageCode, body |-> ZeroBeginningOfFuturesSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BeginningOfStrategySummaryMessageCode, body |-> ZeroBeginningOfStrategySummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureBeginningOfSummaryMessageCode, body |-> ZeroSwapFutureBeginningOfSummaryMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> OptionTradeCorrectionMessageCode, body |-> ZeroOptionTradeCorrectionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FutureOptionsTradeCorrectionMessageCode, body |-> ZeroFutureOptionsTradeCorrectionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> FuturesTradeCorrectionMessageCode, body |-> ZeroFuturesTradeCorrectionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> StrategyTradeCorrectionMessageCode, body |-> ZeroStrategyTradeCorrectionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> SwapFutureTradeCorrectionMessageCode, body |-> ZeroSwapFutureTradeCorrectionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> GroupStatusMessageCode, body |-> ZeroGroupStatusMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> GroupStatusStrategiesMessageCode, body |-> ZeroGroupStatusStrategiesMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> BulletinsMessageCode, body |-> ZeroBulletinsMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> EndOfSalesMessageCode, body |-> ZeroEndOfSalesMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> TickTableMessageCode, body |-> ZeroTickTableMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> EndOfTransmissionMessageCode, body |-> ZeroEndOfTransmissionMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> CircuitAssuranceMessageCode, body |-> ZeroCircuitAssuranceMessage]],
      [ZeroSolaFrame EXCEPT !.messageBody = [tag |-> TimebeatMessageCode, body |-> ZeroTimebeatMessage]] }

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

(* Every Option Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionTradeMessage ==
    \A message \in CheckedOptionTradeMessage :
        LET read == DecodeOptionTradeMessage(EncodeOptionTradeMessage(message))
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

(* Every Futures Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesTradeMessage ==
    \A message \in CheckedFuturesTradeMessage :
        LET read == DecodeFuturesTradeMessage(EncodeFuturesTradeMessage(message))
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

(* Every Swap Future Trade Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureTradeMessage ==
    \A message \in CheckedSwapFutureTradeMessage :
        LET read == DecodeSwapFutureTradeMessage(EncodeSwapFutureTradeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionRfqMessage ==
    \A message \in CheckedOptionRfqMessage :
        LET read == DecodeOptionRfqMessage(EncodeOptionRfqMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsRfqMessage ==
    \A message \in CheckedFutureOptionsRfqMessage :
        LET read == DecodeFutureOptionsRfqMessage(EncodeFutureOptionsRfqMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Futures Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesRfqMessage ==
    \A message \in CheckedFuturesRfqMessage :
        LET read == DecodeFuturesRfqMessage(EncodeFuturesRfqMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strategy Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyRfqMessage ==
    \A message \in CheckedStrategyRfqMessage :
        LET read == DecodeStrategyRfqMessage(EncodeStrategyRfqMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Future Rfq Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureRfqMessage ==
    \A message \in CheckedSwapFutureRfqMessage :
        LET read == DecodeSwapFutureRfqMessage(EncodeSwapFutureRfqMessage(message))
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

(* Every Instrument Schedule Notice Futures Option Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentScheduleNoticeFuturesOptionMessage ==
    \A message \in CheckedInstrumentScheduleNoticeFuturesOptionMessage :
        LET read == DecodeInstrumentScheduleNoticeFuturesOptionMessage(EncodeInstrumentScheduleNoticeFuturesOptionMessage(message))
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

(* Every Instrument Schedule Notice Strategy Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentScheduleNoticeStrategyMessage ==
    \A message \in CheckedInstrumentScheduleNoticeStrategyMessage :
        LET read == DecodeInstrumentScheduleNoticeStrategyMessage(EncodeInstrumentScheduleNoticeStrategyMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Instrument Schedule Notice Swap Future Message decodes back to what was encoded, and leaves nothing over *)
RoundTripInstrumentScheduleNoticeSwapFutureMessage ==
    \A message \in CheckedInstrumentScheduleNoticeSwapFutureMessage :
        LET read == DecodeInstrumentScheduleNoticeSwapFutureMessage(EncodeInstrumentScheduleNoticeSwapFutureMessage(message))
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

(* Every Future Options Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsQuoteMessage ==
    \A message \in CheckedFutureOptionsQuoteMessage :
        LET read == DecodeFutureOptionsQuoteMessage(EncodeFutureOptionsQuoteMessage(message))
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

(* Every Strategy Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyQuoteMessage ==
    \A message \in CheckedStrategyQuoteMessage :
        LET read == DecodeStrategyQuoteMessage(EncodeStrategyQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Future Quote Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureQuoteMessage ==
    \A message \in CheckedSwapFutureQuoteMessage :
        LET read == DecodeSwapFutureQuoteMessage(EncodeSwapFutureQuoteMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Market Depth Trading Instrument decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionMarketDepthTradingInstrument ==
    \A message \in CheckedOptionMarketDepthTradingInstrument :
        LET read == DecodeOptionMarketDepthTradingInstrument(EncodeOptionMarketDepthTradingInstrument(message))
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

(* Every Future Options Market Depth Trading Instrument decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsMarketDepthTradingInstrument ==
    \A message \in CheckedFutureOptionsMarketDepthTradingInstrument :
        LET read == DecodeFutureOptionsMarketDepthTradingInstrument(EncodeFutureOptionsMarketDepthTradingInstrument(message))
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

(* Every Futures Market Depth Trading Instrument decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesMarketDepthTradingInstrument ==
    \A message \in CheckedFuturesMarketDepthTradingInstrument :
        LET read == DecodeFuturesMarketDepthTradingInstrument(EncodeFuturesMarketDepthTradingInstrument(message))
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

(* Every Strategy Market Depth Trading Instrument decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyMarketDepthTradingInstrument ==
    \A message \in CheckedStrategyMarketDepthTradingInstrument :
        LET read == DecodeStrategyMarketDepthTradingInstrument(EncodeStrategyMarketDepthTradingInstrument(message))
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

(* Every Swap Future Market Depth Trading Instrument decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureMarketDepthTradingInstrument ==
    \A message \in CheckedSwapFutureMarketDepthTradingInstrument :
        LET read == DecodeSwapFutureMarketDepthTradingInstrument(EncodeSwapFutureMarketDepthTradingInstrument(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Future Market Depth Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureMarketDepthMessage ==
    \A message \in CheckedSwapFutureMarketDepthMessage :
        LET read == DecodeSwapFutureMarketDepthMessage(EncodeSwapFutureMarketDepthMessage(message))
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

(* Every Future Options Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsTradeCancellationMessage ==
    \A message \in CheckedFutureOptionsTradeCancellationMessage :
        LET read == DecodeFutureOptionsTradeCancellationMessage(EncodeFutureOptionsTradeCancellationMessage(message))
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

(* Every Strategy Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyTradeCancellationMessage ==
    \A message \in CheckedStrategyTradeCancellationMessage :
        LET read == DecodeStrategyTradeCancellationMessage(EncodeStrategyTradeCancellationMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Future Trade Cancellation Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureTradeCancellationMessage ==
    \A message \in CheckedSwapFutureTradeCancellationMessage :
        LET read == DecodeSwapFutureTradeCancellationMessage(EncodeSwapFutureTradeCancellationMessage(message))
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

(* Every Future Options Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsInstrumentKeysMessage ==
    \A message \in CheckedFutureOptionsInstrumentKeysMessage :
        LET read == DecodeFutureOptionsInstrumentKeysMessage(EncodeFutureOptionsInstrumentKeysMessage(message))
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

(* Every Futures Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFuturesInstrumentKeysMessage ==
    \A message \in CheckedFuturesInstrumentKeysMessage :
        LET read == DecodeFuturesInstrumentKeysMessage(EncodeFuturesInstrumentKeysMessage(message))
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

(* Every Swap Future Instrument Keys Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureInstrumentKeysMessage ==
    \A message \in CheckedSwapFutureInstrumentKeysMessage :
        LET read == DecodeSwapFutureInstrumentKeysMessage(EncodeSwapFutureInstrumentKeysMessage(message))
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

(* Every Future Options Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsSummaryMessage ==
    \A message \in CheckedFutureOptionsSummaryMessage :
        LET read == DecodeFutureOptionsSummaryMessage(EncodeFutureOptionsSummaryMessage(message))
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

(* Every Strategy Summary Strategy Leg decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategySummaryStrategyLeg ==
    \A message \in CheckedStrategySummaryStrategyLeg :
        LET read == DecodeStrategySummaryStrategyLeg(EncodeStrategySummaryStrategyLeg(message))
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

(* Every Swap Future Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureSummaryMessage ==
    \A message \in CheckedSwapFutureSummaryMessage :
        LET read == DecodeSwapFutureSummaryMessage(EncodeSwapFutureSummaryMessage(message))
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

(* Every Beginning Of Future Options Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBeginningOfFutureOptionsSummaryMessage ==
    \A message \in CheckedBeginningOfFutureOptionsSummaryMessage :
        LET read == DecodeBeginningOfFutureOptionsSummaryMessage(EncodeBeginningOfFutureOptionsSummaryMessage(message))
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

(* Every Beginning Of Strategy Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripBeginningOfStrategySummaryMessage ==
    \A message \in CheckedBeginningOfStrategySummaryMessage :
        LET read == DecodeBeginningOfStrategySummaryMessage(EncodeBeginningOfStrategySummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Future Beginning Of Summary Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureBeginningOfSummaryMessage ==
    \A message \in CheckedSwapFutureBeginningOfSummaryMessage :
        LET read == DecodeSwapFutureBeginningOfSummaryMessage(EncodeSwapFutureBeginningOfSummaryMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Option Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOptionTradeCorrectionMessage ==
    \A message \in CheckedOptionTradeCorrectionMessage :
        LET read == DecodeOptionTradeCorrectionMessage(EncodeOptionTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Future Options Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripFutureOptionsTradeCorrectionMessage ==
    \A message \in CheckedFutureOptionsTradeCorrectionMessage :
        LET read == DecodeFutureOptionsTradeCorrectionMessage(EncodeFutureOptionsTradeCorrectionMessage(message))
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

(* Every Strategy Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripStrategyTradeCorrectionMessage ==
    \A message \in CheckedStrategyTradeCorrectionMessage :
        LET read == DecodeStrategyTradeCorrectionMessage(EncodeStrategyTradeCorrectionMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Swap Future Trade Correction Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSwapFutureTradeCorrectionMessage ==
    \A message \in CheckedSwapFutureTradeCorrectionMessage :
        LET read == DecodeSwapFutureTradeCorrectionMessage(EncodeSwapFutureTradeCorrectionMessage(message))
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

(* Every Group Status Strategies Message decodes back to what was encoded, and leaves nothing over *)
RoundTripGroupStatusStrategiesMessage ==
    \A message \in CheckedGroupStatusStrategiesMessage :
        LET read == DecodeGroupStatusStrategiesMessage(EncodeGroupStatusStrategiesMessage(message))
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

(* Every End Of Sales Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfSalesMessage ==
    \A message \in CheckedEndOfSalesMessage :
        LET read == DecodeEndOfSalesMessage(EncodeEndOfSalesMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tick Entry Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTickEntryGroup ==
    \A message \in CheckedTickEntryGroup :
        LET read == DecodeTickEntryGroup(EncodeTickEntryGroup(message))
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

(* Every End Of Transmission Message decodes back to what was encoded, and leaves nothing over *)
RoundTripEndOfTransmissionMessage ==
    \A message \in CheckedEndOfTransmissionMessage :
        LET read == DecodeEndOfTransmissionMessage(EncodeEndOfTransmissionMessage(message))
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

(* Every Timebeat Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTimebeatMessage ==
    \A message \in CheckedTimebeatMessage :
        LET read == DecodeTimebeatMessage(EncodeTimebeatMessage(message))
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

(* Option Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     expiryMonth                       |-> Placed(8, 1),
                     filler1                           |-> Placed(9, 1),
                     strikePriceInstrumentFractionPair |-> Placed(10, 8),
                     expiryYear                        |-> Placed(18, 2),
                     expiryDay                         |-> Placed(20, 2),
                     volume                            |-> Placed(22, 8),
                     tradePriceFractionPair            |-> Placed(30, 7),
                     netChangeSign                     |-> Placed(37, 1),
                     netChangeFractionPair             |-> Placed(38, 7),
                     filler6                           |-> Placed(45, 6),
                     timestamp                         |-> Placed(51, 9),
                     openInterest                      |-> Placed(60, 7),
                     secondFiller1                     |-> Placed(67, 1),
                     priceIndicatorMarker              |-> Placed(68, 1),
                     tradeNumber                       |-> Placed(69, 8) ],
         sent  |-> Placed(1, 76) ] >>

(* Option Trade Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeMessage ==
    \A at \in DOMAIN LaidOptionTradeMessage :
        LET laid == LaidOptionTradeMessage[at]
            read == DecodeOptionTradeMessage(laid.sent)
        IN  /\ EncodeOptionTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsTradeMessage ==
    << [ value |-> [ exchangeId                                     |-> Placed(1, 1),
                     rootSymbol                                     |-> Placed(2, 6),
                     contractMonthCode                              |-> Placed(8, 1),
                     expiryYear                                     |-> Placed(9, 2),
                     expiryDay                                      |-> Placed(11, 2),
                     callPutCode                                    |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair              |-> Placed(14, 8),
                     volume                                         |-> Placed(22, 8),
                     tradePriceFractionPair                         |-> Placed(30, 7),
                     priceIndicatorMarker                           |-> Placed(37, 1),
                     netChangeSign                                  |-> Placed(38, 1),
                     netChangeFutureOptionsTradeMessageFractionPair |-> Placed(39, 7),
                     filler6                                        |-> Placed(46, 6),
                     timestamp                                      |-> Placed(52, 9),
                     openInterest                                   |-> Placed(61, 7),
                     filler2                                        |-> Placed(68, 2),
                     tradeNumber                                    |-> Placed(70, 8) ],
         sent  |-> Placed(1, 77) ] >>

(* Future Options Trade Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsTradeMessage ==
    \A at \in DOMAIN LaidFutureOptionsTradeMessage :
        LET laid == LaidFutureOptionsTradeMessage[at]
            read == DecodeFutureOptionsTradeMessage(laid.sent)
        IN  /\ EncodeFutureOptionsTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesTradeMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     rootSymbol                               |-> Placed(2, 6),
                     deliveryMonth                            |-> Placed(8, 1),
                     deliveryYearFutures                      |-> Placed(9, 2),
                     deliveryDay                              |-> Placed(11, 2),
                     volume                                   |-> Placed(13, 8),
                     tradePriceFractionPair                   |-> Placed(21, 7),
                     netChangeSign                            |-> Placed(28, 1),
                     netChangeFuturesTradeMessageFractionPair |-> Placed(29, 7),
                     filler6                                  |-> Placed(36, 6),
                     timestamp                                |-> Placed(42, 9),
                     priceIndicatorMarker                     |-> Placed(51, 1),
                     tradeNumber                              |-> Placed(52, 8) ],
         sent  |-> Placed(1, 59) ] >>

(* Futures Trade Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesTradeMessage ==
    \A at \in DOMAIN LaidFuturesTradeMessage :
        LET laid == LaidFuturesTradeMessage[at]
            read == DecodeFuturesTradeMessage(laid.sent)
        IN  /\ EncodeFuturesTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyTradeMessage ==
    << [ value |-> [ exchangeId             |-> Placed(1, 1),
                     symbol                 |-> Placed(2, 30),
                     volume                 |-> Placed(32, 8),
                     tradePriceSign         |-> Placed(40, 1),
                     tradePriceFractionPair |-> Placed(41, 7),
                     netChangeSign          |-> Placed(48, 1),
                     netChangeFractionPair  |-> Placed(49, 7),
                     filler6                |-> Placed(56, 6),
                     timestamp              |-> Placed(62, 9),
                     priceIndicatorMarker   |-> Placed(71, 1),
                     tradeNumber            |-> Placed(72, 8) ],
         sent  |-> Placed(1, 79) ] >>

(* Strategy Trade Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyTradeMessage ==
    \A at \in DOMAIN LaidStrategyTradeMessage :
        LET laid == LaidStrategyTradeMessage[at]
            read == DecodeStrategyTradeMessage(laid.sent)
        IN  /\ EncodeStrategyTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Trade Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureTradeMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     rootSymbolSwapFuture                     |-> Placed(2, 6),
                     expiryMonthSwapFuture                    |-> Placed(8, 1),
                     expiryYear                               |-> Placed(9, 2),
                     expiryDay                                |-> Placed(11, 2),
                     tenor                                    |-> Placed(13, 2),
                     fixedRateFractionPair                    |-> Placed(15, 6),
                     tradeVolume                              |-> Placed(21, 8),
                     tradePriceFractionPair                   |-> Placed(29, 7),
                     netChangeSign                            |-> Placed(36, 1),
                     netChangeFuturesTradeMessageFractionPair |-> Placed(37, 7),
                     timestamp                                |-> Placed(44, 9),
                     priceIndicatorMarker                     |-> Placed(53, 1),
                     tradeNumber                              |-> Placed(54, 8) ],
         sent  |-> Placed(1, 61) ] >>

(* Swap Future Trade Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureTradeMessage ==
    \A at \in DOMAIN LaidSwapFutureTradeMessage :
        LET laid == LaidSwapFutureTradeMessage[at]
            read == DecodeSwapFutureTradeMessage(laid.sent)
        IN  /\ EncodeSwapFutureTradeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionRfqMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     expiryMonth                       |-> Placed(8, 1),
                     filler1                           |-> Placed(9, 1),
                     strikePriceInstrumentFractionPair |-> Placed(10, 8),
                     expiryYear                        |-> Placed(18, 2),
                     expiryDay                         |-> Placed(20, 2),
                     requestedSize                     |-> Placed(22, 8),
                     requestedMarketSide               |-> Placed(30, 1) ],
         sent  |-> Placed(1, 30) ] >>

(* Option Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutOptionRfqMessage ==
    \A at \in DOMAIN LaidOptionRfqMessage :
        LET laid == LaidOptionRfqMessage[at]
            read == DecodeOptionRfqMessage(laid.sent)
        IN  /\ EncodeOptionRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsRfqMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     contractMonthCode                 |-> Placed(8, 1),
                     expiryYear                        |-> Placed(9, 2),
                     expiryDay                         |-> Placed(11, 2),
                     callPutCode                       |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair |-> Placed(14, 8),
                     requestedSize                     |-> Placed(22, 8),
                     requestedMarketSide               |-> Placed(30, 1) ],
         sent  |-> Placed(1, 30) ] >>

(* Future Options Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsRfqMessage ==
    \A at \in DOMAIN LaidFutureOptionsRfqMessage :
        LET laid == LaidFutureOptionsRfqMessage[at]
            read == DecodeFutureOptionsRfqMessage(laid.sent)
        IN  /\ EncodeFutureOptionsRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesRfqMessage ==
    << [ value |-> [ exchangeId          |-> Placed(1, 1),
                     rootSymbol          |-> Placed(2, 6),
                     deliveryMonth       |-> Placed(8, 1),
                     deliveryYearFutures |-> Placed(9, 2),
                     deliveryDay         |-> Placed(11, 2),
                     requestedSize       |-> Placed(13, 8),
                     requestedMarketSide |-> Placed(21, 1) ],
         sent  |-> Placed(1, 21) ] >>

(* Futures Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesRfqMessage ==
    \A at \in DOMAIN LaidFuturesRfqMessage :
        LET laid == LaidFuturesRfqMessage[at]
            read == DecodeFuturesRfqMessage(laid.sent)
        IN  /\ EncodeFuturesRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyRfqMessage ==
    << [ value |-> [ exchangeId          |-> Placed(1, 1),
                     symbol              |-> Placed(2, 30),
                     requestedSize       |-> Placed(32, 8),
                     requestedMarketSide |-> Placed(40, 1) ],
         sent  |-> Placed(1, 40) ] >>

(* Strategy Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyRfqMessage ==
    \A at \in DOMAIN LaidStrategyRfqMessage :
        LET laid == LaidStrategyRfqMessage[at]
            read == DecodeStrategyRfqMessage(laid.sent)
        IN  /\ EncodeStrategyRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Rfq Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureRfqMessage ==
    << [ value |-> [ exchangeId            |-> Placed(1, 1),
                     rootSymbolSwapFuture  |-> Placed(2, 6),
                     expiryMonthSwapFuture |-> Placed(8, 1),
                     expiryYear            |-> Placed(9, 2),
                     expiryDay             |-> Placed(11, 2),
                     tenor                 |-> Placed(13, 2),
                     fixedRateFractionPair |-> Placed(15, 6),
                     requestedSize         |-> Placed(21, 8),
                     requestedMarketSide   |-> Placed(29, 1) ],
         sent  |-> Placed(1, 29) ] >>

(* Swap Future Rfq Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureRfqMessage ==
    \A at \in DOMAIN LaidSwapFutureRfqMessage :
        LET laid == LaidSwapFutureRfqMessage[at]
            read == DecodeSwapFutureRfqMessage(laid.sent)
        IN  /\ EncodeSwapFutureRfqMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Option Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeOptionMessage ==
    << [ value |-> [ exchangeId                            |-> Placed(1, 1),
                     rootSymbol                            |-> Placed(2, 6),
                     expiryMonth                           |-> Placed(8, 1),
                     filler1                               |-> Placed(9, 1),
                     strikePriceScheduleNoticeFractionPair |-> Placed(10, 8),
                     expiryYear                            |-> Placed(18, 2),
                     expiryDay                             |-> Placed(20, 2),
                     seriesStatus                          |-> Placed(22, 1),
                     scheduledStatusChangeTime             |-> Placed(23, 6) ],
         sent  |-> Placed(1, 28) ] >>

(* Instrument Schedule Notice Option Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeOptionMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeOptionMessage :
        LET laid == LaidInstrumentScheduleNoticeOptionMessage[at]
            read == DecodeInstrumentScheduleNoticeOptionMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeOptionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Futures Option Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeFuturesOptionMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     contractMonthCode                 |-> Placed(8, 1),
                     expiryYear                        |-> Placed(9, 2),
                     expiryDay                         |-> Placed(11, 2),
                     callPutCode                       |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair |-> Placed(14, 8),
                     seriesStatus                      |-> Placed(22, 1),
                     scheduledStatusChangeTime         |-> Placed(23, 6) ],
         sent  |-> Placed(1, 28) ] >>

(* Instrument Schedule Notice Futures Option Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeFuturesOptionMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeFuturesOptionMessage :
        LET laid == LaidInstrumentScheduleNoticeFuturesOptionMessage[at]
            read == DecodeInstrumentScheduleNoticeFuturesOptionMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeFuturesOptionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Future Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeFutureMessage ==
    << [ value |-> [ exchangeId                |-> Placed(1, 1),
                     rootSymbol                |-> Placed(2, 6),
                     deliveryMonth             |-> Placed(8, 1),
                     deliveryYearFutures       |-> Placed(9, 2),
                     deliveryDay               |-> Placed(11, 2),
                     seriesStatus              |-> Placed(13, 1),
                     scheduledStatusChangeTime |-> Placed(14, 6) ],
         sent  |-> Placed(1, 19) ] >>

(* Instrument Schedule Notice Future Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeFutureMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeFutureMessage :
        LET laid == LaidInstrumentScheduleNoticeFutureMessage[at]
            read == DecodeInstrumentScheduleNoticeFutureMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeFutureMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Strategy Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeStrategyMessage ==
    << [ value |-> [ exchangeId                |-> Placed(1, 1),
                     strategySymbol            |-> Placed(2, 30),
                     seriesStatus              |-> Placed(32, 1),
                     scheduledStatusChangeTime |-> Placed(33, 6) ],
         sent  |-> Placed(1, 38) ] >>

(* Instrument Schedule Notice Strategy Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeStrategyMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeStrategyMessage :
        LET laid == LaidInstrumentScheduleNoticeStrategyMessage[at]
            read == DecodeInstrumentScheduleNoticeStrategyMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeStrategyMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Instrument Schedule Notice Swap Future Message laid out: what each field holds, and the bytes the model sends it as *)
LaidInstrumentScheduleNoticeSwapFutureMessage ==
    << [ value |-> [ exchangeId                |-> Placed(1, 1),
                     rootSymbol                |-> Placed(2, 6),
                     expiryMonthSwapFuture     |-> Placed(8, 1),
                     expiryYear                |-> Placed(9, 2),
                     expiryDay                 |-> Placed(11, 2),
                     tenor                     |-> Placed(13, 2),
                     fixedRateFractionPair     |-> Placed(15, 6),
                     seriesStatus              |-> Placed(21, 1),
                     scheduledStatusChangeTime |-> Placed(22, 6) ],
         sent  |-> Placed(1, 27) ] >>

(* Instrument Schedule Notice Swap Future Message writes every byte where the model places it, and reads it from there *)
LayoutInstrumentScheduleNoticeSwapFutureMessage ==
    \A at \in DOMAIN LaidInstrumentScheduleNoticeSwapFutureMessage :
        LET laid == LaidInstrumentScheduleNoticeSwapFutureMessage[at]
            read == DecodeInstrumentScheduleNoticeSwapFutureMessage(laid.sent)
        IN  /\ EncodeInstrumentScheduleNoticeSwapFutureMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionQuoteMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     expiryMonth                       |-> Placed(8, 1),
                     filler1                           |-> Placed(9, 1),
                     strikePriceInstrumentFractionPair |-> Placed(10, 8),
                     expiryYear                        |-> Placed(18, 2),
                     expiryDay                         |-> Placed(20, 2),
                     bidPriceQuote                     |-> Placed(22, 7),
                     bidSize                           |-> Placed(29, 5),
                     askPriceQuote                     |-> Placed(34, 7),
                     askSize                           |-> Placed(41, 5),
                     secondFiller1                     |-> Placed(46, 1),
                     instrumentStatusMarker            |-> Placed(47, 1) ],
         sent  |-> Placed(1, 47) ] >>

(* Option Quote Message writes every byte where the model places it, and reads it from there *)
LayoutOptionQuoteMessage ==
    \A at \in DOMAIN LaidOptionQuoteMessage :
        LET laid == LaidOptionQuoteMessage[at]
            read == DecodeOptionQuoteMessage(laid.sent)
        IN  /\ EncodeOptionQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsQuoteMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     contractMonthCode                 |-> Placed(8, 1),
                     expiryYear                        |-> Placed(9, 2),
                     expiryDay                         |-> Placed(11, 2),
                     callPutCode                       |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair |-> Placed(14, 8),
                     bidPriceQuote                     |-> Placed(22, 7),
                     bidSize                           |-> Placed(29, 5),
                     askPriceQuote                     |-> Placed(34, 7),
                     askSize                           |-> Placed(41, 5),
                     instrumentStatusMarker            |-> Placed(46, 1),
                     filler1                           |-> Placed(47, 1) ],
         sent  |-> Placed(1, 47) ] >>

(* Future Options Quote Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsQuoteMessage ==
    \A at \in DOMAIN LaidFutureOptionsQuoteMessage :
        LET laid == LaidFutureOptionsQuoteMessage[at]
            read == DecodeFutureOptionsQuoteMessage(laid.sent)
        IN  /\ EncodeFutureOptionsQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesQuoteMessage ==
    << [ value |-> [ exchangeId                       |-> Placed(1, 1),
                     rootSymbol                       |-> Placed(2, 6),
                     deliveryMonth                    |-> Placed(8, 1),
                     deliveryYearFutures              |-> Placed(9, 2),
                     deliveryDay                      |-> Placed(11, 2),
                     bidPriceQuoteFuturesQuoteMessage |-> Placed(13, 7),
                     bidSize                          |-> Placed(20, 5),
                     askPriceQuoteFuturesQuoteMessage |-> Placed(25, 7),
                     askSize                          |-> Placed(32, 5),
                     instrumentStatusMarker           |-> Placed(37, 1) ],
         sent  |-> Placed(1, 37) ] >>

(* Futures Quote Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesQuoteMessage ==
    \A at \in DOMAIN LaidFuturesQuoteMessage :
        LET laid == LaidFuturesQuoteMessage[at]
            read == DecodeFuturesQuoteMessage(laid.sent)
        IN  /\ EncodeFuturesQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyQuoteMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     symbol                            |-> Placed(2, 30),
                     bidPriceSign                      |-> Placed(32, 1),
                     bidPriceQuoteStrategyQuoteMessage |-> Placed(33, 7),
                     bidSize                           |-> Placed(40, 5),
                     askPriceSign                      |-> Placed(45, 1),
                     askPriceQuoteStrategyQuoteMessage |-> Placed(46, 7),
                     askSize                           |-> Placed(53, 5),
                     instrumentStatusMarker            |-> Placed(58, 1) ],
         sent  |-> Placed(1, 58) ] >>

(* Strategy Quote Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyQuoteMessage ==
    \A at \in DOMAIN LaidStrategyQuoteMessage :
        LET laid == LaidStrategyQuoteMessage[at]
            read == DecodeStrategyQuoteMessage(laid.sent)
        IN  /\ EncodeStrategyQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Quote Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureQuoteMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbolSwapFuture              |-> Placed(2, 6),
                     expiryMonthSwapFuture             |-> Placed(8, 1),
                     expiryYear                        |-> Placed(9, 2),
                     expiryDay                         |-> Placed(11, 2),
                     tenor                             |-> Placed(13, 2),
                     fixedRateFractionPair             |-> Placed(15, 6),
                     bidPriceQuoteFuturesQuoteMessage  |-> Placed(21, 7),
                     bidSize                           |-> Placed(28, 5),
                     askPriceQuoteStrategyQuoteMessage |-> Placed(33, 7),
                     askSize                           |-> Placed(40, 5),
                     instrumentStatusMarker            |-> Placed(45, 1) ],
         sent  |-> Placed(1, 45) ] >>

(* Swap Future Quote Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureQuoteMessage ==
    \A at \in DOMAIN LaidSwapFutureQuoteMessage :
        LET laid == LaidSwapFutureQuoteMessage[at]
            read == DecodeSwapFutureQuoteMessage(laid.sent)
        IN  /\ EncodeSwapFutureQuoteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Market Depth Trading Instrument laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionMarketDepthTradingInstrument ==
    << [ value |-> [ levelOfMarketDepth |-> Placed(1, 1),
                     bidPriceQuote      |-> Placed(2, 7),
                     bidSize            |-> Placed(9, 5),
                     numberOfBidOrders  |-> Placed(14, 2),
                     askPriceQuote      |-> Placed(16, 7),
                     askSize            |-> Placed(23, 5),
                     numberOfAskOrders  |-> Placed(28, 2) ],
         sent  |-> Placed(1, 29) ] >>

(* Option Market Depth Trading Instrument writes every byte where the model places it, and reads it from there *)
LayoutOptionMarketDepthTradingInstrument ==
    \A at \in DOMAIN LaidOptionMarketDepthTradingInstrument :
        LET laid == LaidOptionMarketDepthTradingInstrument[at]
            read == DecodeOptionMarketDepthTradingInstrument(laid.sent)
        IN  /\ EncodeOptionMarketDepthTradingInstrument(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionMarketDepthMessage ==
    << [ value |-> [ exchangeId                         |-> Placed(1, 1),
                     rootSymbol                         |-> Placed(2, 6),
                     expiryMonth                        |-> Placed(8, 1),
                     filler1                            |-> Placed(9, 1),
                     strikePriceInstrumentFractionPair  |-> Placed(10, 8),
                     expiryYear                         |-> Placed(18, 2),
                     expiryDay                          |-> Placed(20, 2),
                     instrumentStatusMarker             |-> Placed(22, 1),
                     optionMarketDepthTradingInstrument |-> <<LaidOptionMarketDepthTradingInstrument[1].value, LaidOptionMarketDepthTradingInstrument[1].value>> ],
         sent  |-> Placed(1, 22) \o <<50>> \o LaidOptionMarketDepthTradingInstrument[1].sent \o LaidOptionMarketDepthTradingInstrument[1].sent ] >>

(* Option Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutOptionMarketDepthMessage ==
    \A at \in DOMAIN LaidOptionMarketDepthMessage :
        LET laid == LaidOptionMarketDepthMessage[at]
            read == DecodeOptionMarketDepthMessage(laid.sent)
        IN  /\ EncodeOptionMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Market Depth Trading Instrument laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsMarketDepthTradingInstrument ==
    << [ value |-> [ levelOfMarketDepth |-> Placed(1, 1),
                     bidPriceQuote      |-> Placed(2, 7),
                     bidSize            |-> Placed(9, 5),
                     numberOfBidOrders  |-> Placed(14, 2),
                     askPriceQuote      |-> Placed(16, 7),
                     askSize            |-> Placed(23, 5),
                     numberOfAskOrders  |-> Placed(28, 2) ],
         sent  |-> Placed(1, 29) ] >>

(* Future Options Market Depth Trading Instrument writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsMarketDepthTradingInstrument ==
    \A at \in DOMAIN LaidFutureOptionsMarketDepthTradingInstrument :
        LET laid == LaidFutureOptionsMarketDepthTradingInstrument[at]
            read == DecodeFutureOptionsMarketDepthTradingInstrument(laid.sent)
        IN  /\ EncodeFutureOptionsMarketDepthTradingInstrument(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsMarketDepthMessage ==
    << [ value |-> [ exchangeId                                |-> Placed(1, 1),
                     rootSymbol                                |-> Placed(2, 6),
                     contractMonthCode                         |-> Placed(8, 1),
                     expiryYear                                |-> Placed(9, 2),
                     expiryDay                                 |-> Placed(11, 2),
                     callPutCode                               |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair         |-> Placed(14, 8),
                     instrumentStatusMarker                    |-> Placed(22, 1),
                     futureOptionsMarketDepthTradingInstrument |-> <<LaidFutureOptionsMarketDepthTradingInstrument[1].value, LaidFutureOptionsMarketDepthTradingInstrument[1].value>> ],
         sent  |-> Placed(1, 22) \o <<50>> \o LaidFutureOptionsMarketDepthTradingInstrument[1].sent \o LaidFutureOptionsMarketDepthTradingInstrument[1].sent ] >>

(* Future Options Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsMarketDepthMessage ==
    \A at \in DOMAIN LaidFutureOptionsMarketDepthMessage :
        LET laid == LaidFutureOptionsMarketDepthMessage[at]
            read == DecodeFutureOptionsMarketDepthMessage(laid.sent)
        IN  /\ EncodeFutureOptionsMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Market Depth Trading Instrument laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesMarketDepthTradingInstrument ==
    << [ value |-> [ levelOfMarketDepth                                      |-> Placed(1, 1),
                     bidPriceQuoteFuturesMarketDepthTradingInstrument        |-> Placed(2, 7),
                     bidSize                                                 |-> Placed(9, 5),
                     numberOfBidOrders                                       |-> Placed(14, 2),
                     askPriceFuturesDepthFuturesMarketDepthTradingInstrument |-> Placed(16, 7),
                     askSize                                                 |-> Placed(23, 5),
                     numberOfAskOrders                                       |-> Placed(28, 2) ],
         sent  |-> Placed(1, 29) ] >>

(* Futures Market Depth Trading Instrument writes every byte where the model places it, and reads it from there *)
LayoutFuturesMarketDepthTradingInstrument ==
    \A at \in DOMAIN LaidFuturesMarketDepthTradingInstrument :
        LET laid == LaidFuturesMarketDepthTradingInstrument[at]
            read == DecodeFuturesMarketDepthTradingInstrument(laid.sent)
        IN  /\ EncodeFuturesMarketDepthTradingInstrument(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesMarketDepthMessage ==
    << [ value |-> [ exchangeId                          |-> Placed(1, 1),
                     rootSymbol                          |-> Placed(2, 6),
                     deliveryMonth                       |-> Placed(8, 1),
                     deliveryYearFutures                 |-> Placed(9, 2),
                     deliveryDay                         |-> Placed(11, 2),
                     instrumentStatusMarker              |-> Placed(13, 1),
                     futuresMarketDepthTradingInstrument |-> <<LaidFuturesMarketDepthTradingInstrument[1].value, LaidFuturesMarketDepthTradingInstrument[1].value>> ],
         sent  |-> Placed(1, 13) \o <<50>> \o LaidFuturesMarketDepthTradingInstrument[1].sent \o LaidFuturesMarketDepthTradingInstrument[1].sent ] >>

(* Futures Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesMarketDepthMessage ==
    \A at \in DOMAIN LaidFuturesMarketDepthMessage :
        LET laid == LaidFuturesMarketDepthMessage[at]
            read == DecodeFuturesMarketDepthMessage(laid.sent)
        IN  /\ EncodeFuturesMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Market Depth Trading Instrument laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyMarketDepthTradingInstrument ==
    << [ value |-> [ levelOfMarketDepth |-> Placed(1, 1),
                     bidPriceSign       |-> Placed(2, 1),
                     bidPriceQuote      |-> Placed(3, 7),
                     bidSize            |-> Placed(10, 5),
                     numberOfBidOrders  |-> Placed(15, 2),
                     askPriceSign       |-> Placed(17, 1),
                     askPriceQuote      |-> Placed(18, 7),
                     askSize            |-> Placed(25, 5),
                     numberOfAskOrders  |-> Placed(30, 2) ],
         sent  |-> Placed(1, 31) ] >>

(* Strategy Market Depth Trading Instrument writes every byte where the model places it, and reads it from there *)
LayoutStrategyMarketDepthTradingInstrument ==
    \A at \in DOMAIN LaidStrategyMarketDepthTradingInstrument :
        LET laid == LaidStrategyMarketDepthTradingInstrument[at]
            read == DecodeStrategyMarketDepthTradingInstrument(laid.sent)
        IN  /\ EncodeStrategyMarketDepthTradingInstrument(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyMarketDepthMessage ==
    << [ value |-> [ exchangeId                           |-> Placed(1, 1),
                     symbol                               |-> Placed(2, 30),
                     instrumentStatusMarker               |-> Placed(32, 1),
                     strategyMarketDepthTradingInstrument |-> <<LaidStrategyMarketDepthTradingInstrument[1].value, LaidStrategyMarketDepthTradingInstrument[1].value>> ],
         sent  |-> Placed(1, 32) \o <<50>> \o LaidStrategyMarketDepthTradingInstrument[1].sent \o LaidStrategyMarketDepthTradingInstrument[1].sent ] >>

(* Strategy Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyMarketDepthMessage ==
    \A at \in DOMAIN LaidStrategyMarketDepthMessage :
        LET laid == LaidStrategyMarketDepthMessage[at]
            read == DecodeStrategyMarketDepthMessage(laid.sent)
        IN  /\ EncodeStrategyMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Market Depth Trading Instrument laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureMarketDepthTradingInstrument ==
    << [ value |-> [ level             |-> Placed(1, 1),
                     bidPriceQuote     |-> Placed(2, 7),
                     bidSize           |-> Placed(9, 5),
                     numberOfBidOrders |-> Placed(14, 2),
                     askPriceQuote     |-> Placed(16, 7),
                     askSize           |-> Placed(23, 5),
                     numberOfAskOrders |-> Placed(28, 2) ],
         sent  |-> Placed(1, 29) ] >>

(* Swap Future Market Depth Trading Instrument writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureMarketDepthTradingInstrument ==
    \A at \in DOMAIN LaidSwapFutureMarketDepthTradingInstrument :
        LET laid == LaidSwapFutureMarketDepthTradingInstrument[at]
            read == DecodeSwapFutureMarketDepthTradingInstrument(laid.sent)
        IN  /\ EncodeSwapFutureMarketDepthTradingInstrument(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Market Depth Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureMarketDepthMessage ==
    << [ value |-> [ exchangeId                             |-> Placed(1, 1),
                     rootSymbolSwapFuture                   |-> Placed(2, 6),
                     expiryMonthSwapFuture                  |-> Placed(8, 1),
                     expiryYear                             |-> Placed(9, 2),
                     expiryDay                              |-> Placed(11, 2),
                     tenor                                  |-> Placed(13, 2),
                     fixedRateFractionPair                  |-> Placed(15, 6),
                     instrumentStatusMarker                 |-> Placed(21, 1),
                     swapFutureMarketDepthTradingInstrument |-> <<LaidSwapFutureMarketDepthTradingInstrument[1].value, LaidSwapFutureMarketDepthTradingInstrument[1].value>> ],
         sent  |-> Placed(1, 21) \o <<50>> \o LaidSwapFutureMarketDepthTradingInstrument[1].sent \o LaidSwapFutureMarketDepthTradingInstrument[1].sent ] >>

(* Swap Future Market Depth Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureMarketDepthMessage ==
    \A at \in DOMAIN LaidSwapFutureMarketDepthMessage :
        LET laid == LaidSwapFutureMarketDepthMessage[at]
            read == DecodeSwapFutureMarketDepthMessage(laid.sent)
        IN  /\ EncodeSwapFutureMarketDepthMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeCancellationMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     expiryMonth                       |-> Placed(8, 1),
                     filler1                           |-> Placed(9, 1),
                     strikePriceInstrumentFractionPair |-> Placed(10, 8),
                     expiryYear                        |-> Placed(18, 2),
                     expiryDay                         |-> Placed(20, 2),
                     volume                            |-> Placed(22, 8),
                     tradePriceFractionPair            |-> Placed(30, 7),
                     filler6                           |-> Placed(37, 6),
                     timestamp                         |-> Placed(43, 9),
                     openInterest                      |-> Placed(52, 7),
                     secondFiller1                     |-> Placed(59, 1),
                     priceIndicatorMarker              |-> Placed(60, 1),
                     tradeNumber                       |-> Placed(61, 8) ],
         sent  |-> Placed(1, 68) ] >>

(* Option Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeCancellationMessage ==
    \A at \in DOMAIN LaidOptionTradeCancellationMessage :
        LET laid == LaidOptionTradeCancellationMessage[at]
            read == DecodeOptionTradeCancellationMessage(laid.sent)
        IN  /\ EncodeOptionTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsTradeCancellationMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     contractMonthCode                 |-> Placed(8, 1),
                     expiryYear                        |-> Placed(9, 2),
                     expiryDay                         |-> Placed(11, 2),
                     callPutCode                       |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair |-> Placed(14, 8),
                     volume                            |-> Placed(22, 8),
                     priceFractionPair                 |-> Placed(30, 7),
                     priceIndicatorMarker              |-> Placed(37, 1),
                     filler6                           |-> Placed(38, 6),
                     timestamp                         |-> Placed(44, 9),
                     openInterest                      |-> Placed(53, 7),
                     filler2                           |-> Placed(60, 2),
                     tradeNumber                       |-> Placed(62, 8) ],
         sent  |-> Placed(1, 69) ] >>

(* Future Options Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsTradeCancellationMessage ==
    \A at \in DOMAIN LaidFutureOptionsTradeCancellationMessage :
        LET laid == LaidFutureOptionsTradeCancellationMessage[at]
            read == DecodeFutureOptionsTradeCancellationMessage(laid.sent)
        IN  /\ EncodeFutureOptionsTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesTradeCancellationMessage ==
    << [ value |-> [ exchangeId             |-> Placed(1, 1),
                     rootSymbol             |-> Placed(2, 6),
                     deliveryMonth          |-> Placed(8, 1),
                     deliveryYearFutures    |-> Placed(9, 2),
                     deliveryDay            |-> Placed(11, 2),
                     volume                 |-> Placed(13, 8),
                     tradePriceFractionPair |-> Placed(21, 7),
                     filler6                |-> Placed(28, 6),
                     timestamp              |-> Placed(34, 9),
                     priceIndicatorMarker   |-> Placed(43, 1),
                     tradeNumber            |-> Placed(44, 8) ],
         sent  |-> Placed(1, 51) ] >>

(* Futures Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesTradeCancellationMessage ==
    \A at \in DOMAIN LaidFuturesTradeCancellationMessage :
        LET laid == LaidFuturesTradeCancellationMessage[at]
            read == DecodeFuturesTradeCancellationMessage(laid.sent)
        IN  /\ EncodeFuturesTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyTradeCancellationMessage ==
    << [ value |-> [ exchangeId             |-> Placed(1, 1),
                     symbol                 |-> Placed(2, 30),
                     volume                 |-> Placed(32, 8),
                     tradePriceSign         |-> Placed(40, 1),
                     tradePriceFractionPair |-> Placed(41, 7),
                     filler6                |-> Placed(48, 6),
                     timestamp              |-> Placed(54, 9),
                     filler1                |-> Placed(63, 1),
                     tradeNumber            |-> Placed(64, 8) ],
         sent  |-> Placed(1, 71) ] >>

(* Strategy Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyTradeCancellationMessage ==
    \A at \in DOMAIN LaidStrategyTradeCancellationMessage :
        LET laid == LaidStrategyTradeCancellationMessage[at]
            read == DecodeStrategyTradeCancellationMessage(laid.sent)
        IN  /\ EncodeStrategyTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Trade Cancellation Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureTradeCancellationMessage ==
    << [ value |-> [ exchangeId             |-> Placed(1, 1),
                     rootSymbolSwapFuture   |-> Placed(2, 6),
                     expiryMonthSwapFuture  |-> Placed(8, 1),
                     expiryYear             |-> Placed(9, 2),
                     expiryDay              |-> Placed(11, 2),
                     tenor                  |-> Placed(13, 2),
                     fixedRateFractionPair  |-> Placed(15, 6),
                     volume                 |-> Placed(21, 8),
                     tradePriceFractionPair |-> Placed(29, 7),
                     timestamp              |-> Placed(36, 9),
                     marketPriceIndicator   |-> Placed(45, 1),
                     tradeNumber            |-> Placed(46, 8) ],
         sent  |-> Placed(1, 53) ] >>

(* Swap Future Trade Cancellation Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureTradeCancellationMessage ==
    \A at \in DOMAIN LaidSwapFutureTradeCancellationMessage :
        LET laid == LaidSwapFutureTradeCancellationMessage[at]
            read == DecodeSwapFutureTradeCancellationMessage(laid.sent)
        IN  /\ EncodeSwapFutureTradeCancellationMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionInstrumentKeysMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     rootSymbol                               |-> Placed(2, 6),
                     expiryMonth                              |-> Placed(8, 1),
                     filler1                                  |-> Placed(9, 1),
                     strikePriceInstrumentFractionPair        |-> Placed(10, 8),
                     expiryYear                               |-> Placed(18, 2),
                     expiryDay                                |-> Placed(20, 2),
                     strikePriceCurrency                      |-> Placed(22, 3),
                     maximumNumberOfContractsPerOrder         |-> Placed(25, 6),
                     minimumNumberOfContractsPerOrder         |-> Placed(31, 6),
                     maximumThresholdPriceOptionsFractionPair |-> Placed(37, 7),
                     minimumThresholdPriceOptionsFractionPair |-> Placed(44, 7),
                     tickIncrement                            |-> Placed(51, 7),
                     optionType                               |-> Placed(58, 1),
                     marketFlowIndicator                      |-> Placed(59, 2),
                     groupInstrument                          |-> Placed(61, 2),
                     instrument                               |-> Placed(63, 4),
                     instrumentExternalCode                   |-> Placed(67, 30),
                     optionMarker                             |-> Placed(97, 2),
                     underlyingSymbolRootOptions              |-> Placed(99, 10),
                     contractSize                             |-> Placed(109, 8),
                     tickValueFractionPair                    |-> Placed(117, 7),
                     currency                                 |-> Placed(124, 3),
                     deliveryType                             |-> Placed(127, 1) ],
         sent  |-> Placed(1, 127) ] >>

(* Option Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutOptionInstrumentKeysMessage ==
    \A at \in DOMAIN LaidOptionInstrumentKeysMessage :
        LET laid == LaidOptionInstrumentKeysMessage[at]
            read == DecodeOptionInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeOptionInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsInstrumentKeysMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     rootSymbol                               |-> Placed(2, 6),
                     contractMonthCode                        |-> Placed(8, 1),
                     expiryYear                               |-> Placed(9, 2),
                     expiryDay                                |-> Placed(11, 2),
                     callPutCode                              |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair        |-> Placed(14, 8),
                     strikePriceCurrency                      |-> Placed(22, 3),
                     maximumNumberOfContractsPerOrder         |-> Placed(25, 6),
                     minimumNumberOfContractsPerOrder         |-> Placed(31, 6),
                     maximumThresholdPriceOptionsFractionPair |-> Placed(37, 7),
                     minimumThresholdPriceOptionsFractionPair |-> Placed(44, 7),
                     tickIncrement                            |-> Placed(51, 7),
                     marketFlowIndicator                      |-> Placed(58, 2),
                     groupInstrument                          |-> Placed(60, 2),
                     instrument                               |-> Placed(62, 4),
                     instrumentExternalCode                   |-> Placed(66, 30),
                     contractSize                             |-> Placed(96, 8),
                     tickValueFractionPair                    |-> Placed(104, 7),
                     currency                                 |-> Placed(111, 3),
                     deliveryType                             |-> Placed(114, 1) ],
         sent  |-> Placed(1, 114) ] >>

(* Future Options Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsInstrumentKeysMessage ==
    \A at \in DOMAIN LaidFutureOptionsInstrumentKeysMessage :
        LET laid == LaidFutureOptionsInstrumentKeysMessage[at]
            read == DecodeFutureOptionsInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeFutureOptionsInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingInstrumentKeysMessage ==
    << [ value |-> [ exchangeId             |-> Placed(1, 1),
                     groupInstrument        |-> Placed(2, 2),
                     instrument             |-> Placed(4, 4),
                     instrumentExternalCode |-> Placed(8, 30) ],
         sent  |-> Placed(1, 37) ] >>

(* Underlying Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingInstrumentKeysMessage ==
    \A at \in DOMAIN LaidUnderlyingInstrumentKeysMessage :
        LET laid == LaidUnderlyingInstrumentKeysMessage[at]
            read == DecodeUnderlyingInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeUnderlyingInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesInstrumentKeysMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     rootSymbol                               |-> Placed(2, 6),
                     deliveryMonth                            |-> Placed(8, 1),
                     deliveryYearFutures                      |-> Placed(9, 2),
                     expiryDay                                |-> Placed(11, 2),
                     maximumNumberOfContractsPerOrder         |-> Placed(13, 6),
                     minimumNumberOfContractsPerOrder         |-> Placed(19, 6),
                     maximumThresholdPriceFuturesFractionPair |-> Placed(25, 7),
                     minimumThresholdPriceFuturesFractionPair |-> Placed(32, 7),
                     tickIncrement                            |-> Placed(39, 7),
                     marketFlowIndicator                      |-> Placed(46, 2),
                     groupInstrument                          |-> Placed(48, 2),
                     instrument                               |-> Placed(50, 4),
                     instrumentExternalCode                   |-> Placed(54, 30),
                     contractSize                             |-> Placed(84, 8),
                     tickValueFractionPair                    |-> Placed(92, 7),
                     currency                                 |-> Placed(99, 3),
                     underlyingSymbol                         |-> Placed(102, 10),
                     deliveryType                             |-> Placed(112, 1),
                     associatedProductRootSymbol              |-> Placed(113, 6),
                     associatedProductDeliveryMonth           |-> Placed(119, 1),
                     associatedProductDeliveryYear            |-> Placed(120, 2),
                     associatedProductExpiryDay               |-> Placed(122, 2) ],
         sent  |-> Placed(1, 123) ] >>

(* Futures Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesInstrumentKeysMessage ==
    \A at \in DOMAIN LaidFuturesInstrumentKeysMessage :
        LET laid == LaidFuturesInstrumentKeysMessage[at]
            read == DecodeFuturesInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeFuturesInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyInstrumentKeysMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     strategySymbol                           |-> Placed(2, 30),
                     expiryYear                               |-> Placed(32, 2),
                     deliveryMonthStrategy                    |-> Placed(34, 1),
                     expiryDay                                |-> Placed(35, 2),
                     maximumNumberOfContractsPerOrder         |-> Placed(37, 6),
                     minimumNumberOfContractsPerOrder         |-> Placed(43, 6),
                     maximumThresholdPriceOptionsFractionPair |-> Placed(49, 7),
                     minimumThresholdPriceOptionsFractionPair |-> Placed(56, 7),
                     tickIncrement                            |-> Placed(63, 7),
                     marketFlowIndicator                      |-> Placed(70, 2),
                     groupInstrument                          |-> Placed(72, 2),
                     instrument                               |-> Placed(74, 4),
                     instrumentExternalCode                   |-> Placed(78, 30),
                     strategyAllowImplied                     |-> Placed(108, 1) ],
         sent  |-> Placed(1, 108) ] >>

(* Strategy Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyInstrumentKeysMessage ==
    \A at \in DOMAIN LaidStrategyInstrumentKeysMessage :
        LET laid == LaidStrategyInstrumentKeysMessage[at]
            read == DecodeStrategyInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeStrategyInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Instrument Keys Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureInstrumentKeysMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     rootSymbol                               |-> Placed(2, 6),
                     expiryMonthSwapFuture                    |-> Placed(8, 1),
                     expiryYear                               |-> Placed(9, 2),
                     expiryDay                                |-> Placed(11, 2),
                     tenor                                    |-> Placed(13, 2),
                     fixedRateFractionPair                    |-> Placed(15, 6),
                     maximumNumberOfContractsPerOrder         |-> Placed(21, 6),
                     minimumNumberOfContractsPerOrder         |-> Placed(27, 6),
                     maximumThresholdPriceOptionsFractionPair |-> Placed(33, 7),
                     minimumThresholdPriceOptionsFractionPair |-> Placed(40, 7),
                     tickIncrement                            |-> Placed(47, 7),
                     marketFlow                               |-> Placed(54, 2),
                     groupInstrument                          |-> Placed(56, 2),
                     instrumentId                             |-> Placed(58, 4),
                     externalSymbol                           |-> Placed(62, 30),
                     contractSize                             |-> Placed(92, 8),
                     tickValueFractionPair                    |-> Placed(100, 7),
                     currency                                 |-> Placed(107, 3),
                     effectiveDate                            |-> Placed(110, 6),
                     initialEffectiveDate                     |-> Placed(116, 6),
                     cashFlowAlignmentDate                    |-> Placed(122, 6),
                     paymentFrequency                         |-> Placed(128, 2),
                     resetFrequency                           |-> Placed(130, 2),
                     notionalPrincipalAmountFractionPair      |-> Placed(132, 9),
                     dayCountConvention                       |-> Placed(141, 1),
                     firstPaymentDate                         |-> Placed(142, 6),
                     nextPaymentDate                          |-> Placed(148, 6),
                     firstResetDate                           |-> Placed(154, 6),
                     nextResetDate                            |-> Placed(160, 6),
                     previousResetDate                        |-> Placed(166, 6),
                     deliveryType                             |-> Placed(172, 1) ],
         sent  |-> Placed(1, 172) ] >>

(* Swap Future Instrument Keys Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureInstrumentKeysMessage ==
    \A at \in DOMAIN LaidSwapFutureInstrumentKeysMessage :
        LET laid == LaidSwapFutureInstrumentKeysMessage[at]
            read == DecodeSwapFutureInstrumentKeysMessage(laid.sent)
        IN  /\ EncodeSwapFutureInstrumentKeysMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionSummaryMessage ==
    << [ value |-> [ exchangeId                          |-> Placed(1, 1),
                     rootSymbol                          |-> Placed(2, 6),
                     expiryMonth                         |-> Placed(8, 1),
                     filler1                             |-> Placed(9, 1),
                     strikePriceInstrumentFractionPair   |-> Placed(10, 8),
                     expiryYear                          |-> Placed(18, 2),
                     expiryDay                           |-> Placed(20, 2),
                     bidPriceSummaryFractionPair         |-> Placed(22, 7),
                     bidSize                             |-> Placed(29, 5),
                     askPriceSummaryFractionPair         |-> Placed(34, 7),
                     askSize                             |-> Placed(41, 5),
                     lastPriceFractionPair               |-> Placed(46, 7),
                     openInterest                        |-> Placed(53, 7),
                     tick                                |-> Placed(60, 1),
                     volume                              |-> Placed(61, 8),
                     netChangeSign                       |-> Placed(69, 1),
                     netChangeFractionPair               |-> Placed(70, 7),
                     openPriceFractionPair               |-> Placed(77, 7),
                     highPriceFractionPair               |-> Placed(84, 7),
                     lowPriceFractionPair                |-> Placed(91, 7),
                     optionMarker                        |-> Placed(98, 2),
                     underlyingSymbolRootOptions         |-> Placed(100, 10),
                     settlementPriceFractionPair         |-> Placed(110, 7),
                     previousSettlementPriceFractionPair |-> Placed(117, 7),
                     reason                              |-> Placed(124, 1) ],
         sent  |-> Placed(1, 124) ] >>

(* Option Summary Message writes every byte where the model places it, and reads it from there *)
LayoutOptionSummaryMessage ==
    \A at \in DOMAIN LaidOptionSummaryMessage :
        LET laid == LaidOptionSummaryMessage[at]
            read == DecodeOptionSummaryMessage(laid.sent)
        IN  /\ EncodeOptionSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsSummaryMessage ==
    << [ value |-> [ exchangeId                                             |-> Placed(1, 1),
                     rootSymbol                                             |-> Placed(2, 6),
                     contractMonthCode                                      |-> Placed(8, 1),
                     expiryYear                                             |-> Placed(9, 2),
                     expiryDay                                              |-> Placed(11, 2),
                     callPutCode                                            |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair                      |-> Placed(14, 8),
                     bidPriceSummaryFractionPair                            |-> Placed(22, 7),
                     bidSize                                                |-> Placed(29, 5),
                     askPriceSummaryFractionPair                            |-> Placed(34, 7),
                     askSize                                                |-> Placed(41, 5),
                     lastPriceFutureOptionsSummaryMessageFractionPair       |-> Placed(46, 7),
                     openInterest                                           |-> Placed(53, 7),
                     tick                                                   |-> Placed(60, 1),
                     volume                                                 |-> Placed(61, 8),
                     netChangeSign                                          |-> Placed(69, 1),
                     netChangeFutureOptionsSummaryMessageFractionPair       |-> Placed(70, 7),
                     openingPriceFractionPair                               |-> Placed(77, 7),
                     highPriceFractionPair                                  |-> Placed(84, 7),
                     lowPriceFractionPair                                   |-> Placed(91, 7),
                     filler2                                                |-> Placed(98, 2),
                     underlyingSymbolRootFutureOptions                      |-> Placed(100, 3),
                     deliveryMonth                                          |-> Placed(103, 1),
                     deliveryYearUnderlying                                 |-> Placed(104, 1),
                     settlementPriceFutureOptionsSummaryMessageFractionPair |-> Placed(105, 7),
                     previousSettlementPriceFractionPair                    |-> Placed(112, 7),
                     reason                                                 |-> Placed(119, 1) ],
         sent  |-> Placed(1, 119) ] >>

(* Future Options Summary Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsSummaryMessage ==
    \A at \in DOMAIN LaidFutureOptionsSummaryMessage :
        LET laid == LaidFutureOptionsSummaryMessage[at]
            read == DecodeFutureOptionsSummaryMessage(laid.sent)
        IN  /\ EncodeFutureOptionsSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesSummaryMessage ==
    << [ value |-> [ exchangeId                                             |-> Placed(1, 1),
                     rootSymbol                                             |-> Placed(2, 6),
                     deliveryMonth                                          |-> Placed(8, 1),
                     deliveryYearFutures                                    |-> Placed(9, 2),
                     deliveryDay                                            |-> Placed(11, 2),
                     bidPriceSummaryFractionPair                            |-> Placed(13, 7),
                     bidSize                                                |-> Placed(20, 5),
                     askPriceSummaryFractionPair                            |-> Placed(25, 7),
                     askSize                                                |-> Placed(32, 5),
                     lastPriceFractionPair                                  |-> Placed(37, 7),
                     openPriceFractionPair                                  |-> Placed(44, 7),
                     highPriceFractionPair                                  |-> Placed(51, 7),
                     lowPriceFractionPair                                   |-> Placed(58, 7),
                     settlementPriceFutureOptionsSummaryMessageFractionPair |-> Placed(65, 7),
                     netChangeSign                                          |-> Placed(72, 1),
                     netChangeFuturesSummaryMessageFractionPair             |-> Placed(73, 7),
                     volume                                                 |-> Placed(80, 8),
                     previousSettlementFractionPair                         |-> Placed(88, 7),
                     openInterest                                           |-> Placed(95, 7),
                     reason                                                 |-> Placed(102, 1),
                     externalPriceAtSourceFractionPair                      |-> Placed(103, 7) ],
         sent  |-> Placed(1, 109) ] >>

(* Futures Summary Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesSummaryMessage ==
    \A at \in DOMAIN LaidFuturesSummaryMessage :
        LET laid == LaidFuturesSummaryMessage[at]
            read == DecodeFuturesSummaryMessage(laid.sent)
        IN  /\ EncodeFuturesSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Summary Strategy Leg laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategySummaryStrategyLeg ==
    << [ value |-> [ legRatioSign |-> Placed(1, 1),
                     legRatio     |-> Placed(2, 2),
                     legSymbol    |-> Placed(4, 30) ],
         sent  |-> Placed(1, 33) ] >>

(* Strategy Summary Strategy Leg writes every byte where the model places it, and reads it from there *)
LayoutStrategySummaryStrategyLeg ==
    \A at \in DOMAIN LaidStrategySummaryStrategyLeg :
        LET laid == LaidStrategySummaryStrategyLeg[at]
            read == DecodeStrategySummaryStrategyLeg(laid.sent)
        IN  /\ EncodeStrategySummaryStrategyLeg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategySummaryMessage ==
    << [ value |-> [ exchangeId                                  |-> Placed(1, 1),
                     strategySymbol                              |-> Placed(2, 30),
                     bidPriceSign                                |-> Placed(32, 1),
                     bidPriceSummaryFractionPair                 |-> Placed(33, 7),
                     bidSize                                     |-> Placed(40, 5),
                     askPriceSign                                |-> Placed(45, 1),
                     askPriceSummaryFractionPair                 |-> Placed(46, 7),
                     askSize                                     |-> Placed(53, 5),
                     lastPriceSign                               |-> Placed(58, 1),
                     lastPriceFractionPair                       |-> Placed(59, 7),
                     openPriceSign                               |-> Placed(66, 1),
                     openPriceFractionPair                       |-> Placed(67, 7),
                     highPriceSign                               |-> Placed(74, 1),
                     highPriceFractionPair                       |-> Placed(75, 7),
                     lowPriceSign                                |-> Placed(82, 1),
                     lowPriceFractionPair                        |-> Placed(83, 7),
                     netChangeSign                               |-> Placed(90, 1),
                     netChangeStrategySummaryMessageFractionPair |-> Placed(91, 7),
                     volume                                      |-> Placed(98, 8),
                     reason                                      |-> Placed(106, 1),
                     strategySummaryStrategyLeg                  |-> <<LaidStrategySummaryStrategyLeg[1].value, LaidStrategySummaryStrategyLeg[1].value>> ],
         sent  |-> Placed(1, 106) \o <<48, 50>> \o LaidStrategySummaryStrategyLeg[1].sent \o LaidStrategySummaryStrategyLeg[1].sent ] >>

(* Strategy Summary Message writes every byte where the model places it, and reads it from there *)
LayoutStrategySummaryMessage ==
    \A at \in DOMAIN LaidStrategySummaryMessage :
        LET laid == LaidStrategySummaryMessage[at]
            read == DecodeStrategySummaryMessage(laid.sent)
        IN  /\ EncodeStrategySummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureSummaryMessage ==
    << [ value |-> [ exchangeId                                             |-> Placed(1, 1),
                     rootSymbol                                             |-> Placed(2, 6),
                     expiryMonthSwapFuture                                  |-> Placed(8, 1),
                     expiryYear                                             |-> Placed(9, 2),
                     expiryDay                                              |-> Placed(11, 2),
                     tenor                                                  |-> Placed(13, 2),
                     fixedRateFractionPair                                  |-> Placed(15, 6),
                     bidPriceSummaryFractionPair                            |-> Placed(21, 7),
                     bidSize                                                |-> Placed(28, 5),
                     askPriceSummaryFractionPair                            |-> Placed(33, 7),
                     askSize                                                |-> Placed(40, 5),
                     lastPriceFractionPair                                  |-> Placed(45, 7),
                     openPriceFractionPair                                  |-> Placed(52, 7),
                     highPriceFractionPair                                  |-> Placed(59, 7),
                     lowPriceFractionPair                                   |-> Placed(66, 7),
                     settlementPriceFutureOptionsSummaryMessageFractionPair |-> Placed(73, 7),
                     netPresentValueAFractionPair                           |-> Placed(80, 12),
                     historicalCouponBFractionPair                          |-> Placed(92, 12),
                     priceAlignmentInterestCFractionPair                    |-> Placed(104, 12),
                     netChangeSign                                          |-> Placed(116, 1),
                     netChangeSwapFutureSummaryMessageFractionPair          |-> Placed(117, 7),
                     volume                                                 |-> Placed(124, 8),
                     previousSettlementPriceFractionPair                    |-> Placed(132, 7),
                     previousResetRateFractionPair                          |-> Placed(139, 7),
                     openInterest                                           |-> Placed(146, 7),
                     reason                                                 |-> Placed(153, 1) ],
         sent  |-> Placed(1, 153) ] >>

(* Swap Future Summary Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureSummaryMessage ==
    \A at \in DOMAIN LaidSwapFutureSummaryMessage :
        LET laid == LaidSwapFutureSummaryMessage[at]
            read == DecodeSwapFutureSummaryMessage(laid.sent)
        IN  /\ EncodeSwapFutureSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Options Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfOptionsSummaryMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Beginning Of Options Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfOptionsSummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfOptionsSummaryMessage :
        LET laid == LaidBeginningOfOptionsSummaryMessage[at]
            read == DecodeBeginningOfOptionsSummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfOptionsSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Future Options Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfFutureOptionsSummaryMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Beginning Of Future Options Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfFutureOptionsSummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfFutureOptionsSummaryMessage :
        LET laid == LaidBeginningOfFutureOptionsSummaryMessage[at]
            read == DecodeBeginningOfFutureOptionsSummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfFutureOptionsSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Futures Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfFuturesSummaryMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Beginning Of Futures Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfFuturesSummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfFuturesSummaryMessage :
        LET laid == LaidBeginningOfFuturesSummaryMessage[at]
            read == DecodeBeginningOfFuturesSummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfFuturesSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Beginning Of Strategy Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidBeginningOfStrategySummaryMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Beginning Of Strategy Summary Message writes every byte where the model places it, and reads it from there *)
LayoutBeginningOfStrategySummaryMessage ==
    \A at \in DOMAIN LaidBeginningOfStrategySummaryMessage :
        LET laid == LaidBeginningOfStrategySummaryMessage[at]
            read == DecodeBeginningOfStrategySummaryMessage(laid.sent)
        IN  /\ EncodeBeginningOfStrategySummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Beginning Of Summary Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureBeginningOfSummaryMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Swap Future Beginning Of Summary Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureBeginningOfSummaryMessage ==
    \A at \in DOMAIN LaidSwapFutureBeginningOfSummaryMessage :
        LET laid == LaidSwapFutureBeginningOfSummaryMessage[at]
            read == DecodeSwapFutureBeginningOfSummaryMessage(laid.sent)
        IN  /\ EncodeSwapFutureBeginningOfSummaryMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Option Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOptionTradeCorrectionMessage ==
    << [ value |-> [ exchangeId                        |-> Placed(1, 1),
                     rootSymbol                        |-> Placed(2, 6),
                     expiryMonth                       |-> Placed(8, 1),
                     filler1                           |-> Placed(9, 1),
                     strikePriceInstrumentFractionPair |-> Placed(10, 8),
                     expiryYear                        |-> Placed(18, 2),
                     expiryDay                         |-> Placed(20, 2),
                     volume                            |-> Placed(22, 8),
                     tradePriceFractionPair            |-> Placed(30, 7),
                     netChangeSign                     |-> Placed(37, 1),
                     netChangeFractionPair             |-> Placed(38, 7),
                     filler6                           |-> Placed(45, 6),
                     timestamp                         |-> Placed(51, 9),
                     openInterest                      |-> Placed(60, 7),
                     secondFiller1                     |-> Placed(67, 1),
                     priceIndicatorMarker              |-> Placed(68, 1),
                     tradeNumber                       |-> Placed(69, 8) ],
         sent  |-> Placed(1, 76) ] >>

(* Option Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutOptionTradeCorrectionMessage ==
    \A at \in DOMAIN LaidOptionTradeCorrectionMessage :
        LET laid == LaidOptionTradeCorrectionMessage[at]
            read == DecodeOptionTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeOptionTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Future Options Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFutureOptionsTradeCorrectionMessage ==
    << [ value |-> [ exchangeId                                     |-> Placed(1, 1),
                     rootSymbol                                     |-> Placed(2, 6),
                     contractMonthCode                              |-> Placed(8, 1),
                     expiryYear                                     |-> Placed(9, 2),
                     expiryDay                                      |-> Placed(11, 2),
                     callPutCode                                    |-> Placed(13, 1),
                     strikePriceInstrumentFractionPair              |-> Placed(14, 8),
                     volume                                         |-> Placed(22, 8),
                     tradePriceFractionPair                         |-> Placed(30, 7),
                     priceIndicatorMarker                           |-> Placed(37, 1),
                     netChangeSign                                  |-> Placed(38, 1),
                     netChangeFutureOptionsTradeMessageFractionPair |-> Placed(39, 7),
                     filler6                                        |-> Placed(46, 6),
                     timestamp                                      |-> Placed(52, 9),
                     openInterest                                   |-> Placed(61, 7),
                     filler2                                        |-> Placed(68, 2),
                     tradeNumber                                    |-> Placed(70, 8) ],
         sent  |-> Placed(1, 77) ] >>

(* Future Options Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutFutureOptionsTradeCorrectionMessage ==
    \A at \in DOMAIN LaidFutureOptionsTradeCorrectionMessage :
        LET laid == LaidFutureOptionsTradeCorrectionMessage[at]
            read == DecodeFutureOptionsTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeFutureOptionsTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Futures Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidFuturesTradeCorrectionMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     rootSymbol                               |-> Placed(2, 6),
                     deliveryMonth                            |-> Placed(8, 1),
                     deliveryYearFutures                      |-> Placed(9, 2),
                     deliveryDay                              |-> Placed(11, 2),
                     volume                                   |-> Placed(13, 8),
                     tradePriceFractionPair                   |-> Placed(21, 7),
                     netChangeSign                            |-> Placed(28, 1),
                     netChangeFuturesTradeMessageFractionPair |-> Placed(29, 7),
                     filler6                                  |-> Placed(36, 6),
                     timestamp                                |-> Placed(42, 9),
                     priceIndicatorMarker                     |-> Placed(51, 1),
                     tradeNumber                              |-> Placed(52, 8) ],
         sent  |-> Placed(1, 59) ] >>

(* Futures Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutFuturesTradeCorrectionMessage ==
    \A at \in DOMAIN LaidFuturesTradeCorrectionMessage :
        LET laid == LaidFuturesTradeCorrectionMessage[at]
            read == DecodeFuturesTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeFuturesTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strategy Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidStrategyTradeCorrectionMessage ==
    << [ value |-> [ exchangeId             |-> Placed(1, 1),
                     symbol                 |-> Placed(2, 30),
                     volume                 |-> Placed(32, 8),
                     tradePriceSign         |-> Placed(40, 1),
                     tradePriceFractionPair |-> Placed(41, 7),
                     netChangeSign          |-> Placed(48, 1),
                     netChangeFractionPair  |-> Placed(49, 7),
                     filler6                |-> Placed(56, 6),
                     timestamp              |-> Placed(62, 9),
                     priceIndicatorMarker   |-> Placed(71, 1),
                     tradeNumber            |-> Placed(72, 8) ],
         sent  |-> Placed(1, 79) ] >>

(* Strategy Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutStrategyTradeCorrectionMessage ==
    \A at \in DOMAIN LaidStrategyTradeCorrectionMessage :
        LET laid == LaidStrategyTradeCorrectionMessage[at]
            read == DecodeStrategyTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeStrategyTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Swap Future Trade Correction Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSwapFutureTradeCorrectionMessage ==
    << [ value |-> [ exchangeId                               |-> Placed(1, 1),
                     rootSymbolSwapFuture                     |-> Placed(2, 6),
                     expiryMonthSwapFuture                    |-> Placed(8, 1),
                     expiryYear                               |-> Placed(9, 2),
                     expiryDay                                |-> Placed(11, 2),
                     tenor                                    |-> Placed(13, 2),
                     fixedRateFractionPair                    |-> Placed(15, 6),
                     tradeVolume                              |-> Placed(21, 8),
                     tradePriceFractionPair                   |-> Placed(29, 7),
                     netChangeSign                            |-> Placed(36, 1),
                     netChangeFuturesTradeMessageFractionPair |-> Placed(37, 7),
                     timestamp                                |-> Placed(44, 9),
                     priceIndicatorMarker                     |-> Placed(53, 1),
                     tradeNumber                              |-> Placed(54, 8) ],
         sent  |-> Placed(1, 61) ] >>

(* Swap Future Trade Correction Message writes every byte where the model places it, and reads it from there *)
LayoutSwapFutureTradeCorrectionMessage ==
    \A at \in DOMAIN LaidSwapFutureTradeCorrectionMessage :
        LET laid == LaidSwapFutureTradeCorrectionMessage[at]
            read == DecodeSwapFutureTradeCorrectionMessage(laid.sent)
        IN  /\ EncodeSwapFutureTradeCorrectionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group Status Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupStatusMessage ==
    << [ value |-> [ exchangeId      |-> Placed(1, 1),
                     rootSymbolGroup |-> Placed(2, 6),
                     groupStatus     |-> Placed(8, 1) ],
         sent  |-> Placed(1, 8) ] >>

(* Group Status Message writes every byte where the model places it, and reads it from there *)
LayoutGroupStatusMessage ==
    \A at \in DOMAIN LaidGroupStatusMessage :
        LET laid == LaidGroupStatusMessage[at]
            read == DecodeGroupStatusMessage(laid.sent)
        IN  /\ EncodeGroupStatusMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Group Status Strategies Message laid out: what each field holds, and the bytes the model sends it as *)
LaidGroupStatusStrategiesMessage ==
    << [ value |-> [ exchangeId      |-> Placed(1, 1),
                     groupInstrument |-> Placed(2, 2),
                     groupStatus     |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Group Status Strategies Message writes every byte where the model places it, and reads it from there *)
LayoutGroupStatusStrategiesMessage ==
    \A at \in DOMAIN LaidGroupStatusStrategiesMessage :
        LET laid == LaidGroupStatusStrategiesMessage[at]
            read == DecodeGroupStatusStrategiesMessage(laid.sent)
        IN  /\ EncodeGroupStatusStrategiesMessage(laid.value) = laid.sent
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
            [ reserved |-> Placed(1, 1),
              bulletin |-> [tag |-> RegularTextBulletinCode, body |-> LaidRegularTextBulletin[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 1) \o <<49>> \o LaidRegularTextBulletin[1].sent ],
       [ value |-> [first EXCEPT !.bulletin = [tag |-> SpecialTextBulletinCode, body |-> LaidSpecialTextBulletin[1].value]],
         sent  |-> Placed(1, 1) \o <<50>> \o LaidSpecialTextBulletin[1].sent ] >>

(* Bulletins Message writes every byte where the model places it, and reads it from there *)
LayoutBulletinsMessage ==
    \A at \in DOMAIN LaidBulletinsMessage :
        LET laid == LaidBulletinsMessage[at]
            read == DecodeBulletinsMessage(laid.sent)
        IN  /\ EncodeBulletinsMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Sales Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfSalesMessage ==
    << [ value |-> [ reserved |-> Placed(1, 1),
                     time     |-> Placed(2, 6) ],
         sent  |-> Placed(1, 7) ] >>

(* End Of Sales Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfSalesMessage ==
    \A at \in DOMAIN LaidEndOfSalesMessage :
        LET laid == LaidEndOfSalesMessage[at]
            read == DecodeEndOfSalesMessage(laid.sent)
        IN  /\ EncodeEndOfSalesMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tick Entry Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTickEntryGroup ==
    << [ value |-> [ minPriceFractionPair  |-> Placed(1, 7),
                     tickPriceFractionPair |-> Placed(8, 7) ],
         sent  |-> Placed(1, 14) ] >>

(* Tick Entry Group writes every byte where the model places it, and reads it from there *)
LayoutTickEntryGroup ==
    \A at \in DOMAIN LaidTickEntryGroup :
        LET laid == LaidTickEntryGroup[at]
            read == DecodeTickEntryGroup(laid.sent)
        IN  /\ EncodeTickEntryGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tick Table Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTickTableMessage ==
    << [ value |-> [ exchangeId         |-> Placed(1, 1),
                     tickTableName      |-> Placed(2, 50),
                     tickTableShortName |-> Placed(52, 2),
                     tickEntryGroup     |-> <<LaidTickEntryGroup[1].value, LaidTickEntryGroup[1].value>> ],
         sent  |-> Placed(1, 53) \o <<48, 50>> \o LaidTickEntryGroup[1].sent \o LaidTickEntryGroup[1].sent ] >>

(* Tick Table Message writes every byte where the model places it, and reads it from there *)
LayoutTickTableMessage ==
    \A at \in DOMAIN LaidTickTableMessage :
        LET laid == LaidTickTableMessage[at]
            read == DecodeTickTableMessage(laid.sent)
        IN  /\ EncodeTickTableMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* End Of Transmission Message laid out: what each field holds, and the bytes the model sends it as *)
LaidEndOfTransmissionMessage ==
    << [ value |-> [ exchangeId |-> Placed(1, 1),
                     time       |-> Placed(2, 6) ],
         sent  |-> Placed(1, 7) ] >>

(* End Of Transmission Message writes every byte where the model places it, and reads it from there *)
LayoutEndOfTransmissionMessage ==
    \A at \in DOMAIN LaidEndOfTransmissionMessage :
        LET laid == LaidEndOfTransmissionMessage[at]
            read == DecodeEndOfTransmissionMessage(laid.sent)
        IN  /\ EncodeEndOfTransmissionMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Circuit Assurance Message laid out: what each field holds, and the bytes the model sends it as *)
LaidCircuitAssuranceMessage ==
    << [ value |-> [ time |-> Placed(1, 6) ],
         sent  |-> Placed(1, 6) ] >>

(* Circuit Assurance Message writes every byte where the model places it, and reads it from there *)
LayoutCircuitAssuranceMessage ==
    \A at \in DOMAIN LaidCircuitAssuranceMessage :
        LET laid == LaidCircuitAssuranceMessage[at]
            read == DecodeCircuitAssuranceMessage(laid.sent)
        IN  /\ EncodeCircuitAssuranceMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Timebeat Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTimebeatMessage ==
    << [ value |-> [ timeWithMilliseconds |-> Placed(1, 9) ],
         sent  |-> Placed(1, 9) ] >>

(* Timebeat Message writes every byte where the model places it, and reads it from there *)
LayoutTimebeatMessage ==
    \A at \in DOMAIN LaidTimebeatMessage :
        LET laid == LaidTimebeatMessage[at]
            read == DecodeTimebeatMessage(laid.sent)
        IN  /\ EncodeTimebeatMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Sola Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidSolaFrame ==
    LET first ==
            [ solaMessageStart |-> Placed(1, 1),
              sequenceNumber   |-> Placed(2, 9),
              messageBody      |-> [tag |-> OptionTradeMessageCode, body |-> LaidOptionTradeMessage[1].value],
              solaMessageEnd   |-> Placed(89, 1) ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 10) \o <<67, 32>> \o LaidOptionTradeMessage[1].sent \o Placed(89, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsTradeMessageCode, body |-> LaidFutureOptionsTradeMessage[1].value], !.solaMessageEnd = Placed(90, 1)],
         sent  |-> Placed(1, 10) \o <<67, 66>> \o LaidFutureOptionsTradeMessage[1].sent \o Placed(90, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesTradeMessageCode, body |-> LaidFuturesTradeMessage[1].value], !.solaMessageEnd = Placed(72, 1)],
         sent  |-> Placed(1, 10) \o <<67, 70>> \o LaidFuturesTradeMessage[1].sent \o Placed(72, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyTradeMessageCode, body |-> LaidStrategyTradeMessage[1].value], !.solaMessageEnd = Placed(92, 1)],
         sent  |-> Placed(1, 10) \o <<67, 83>> \o LaidStrategyTradeMessage[1].sent \o Placed(92, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureTradeMessageCode, body |-> LaidSwapFutureTradeMessage[1].value], !.solaMessageEnd = Placed(74, 1)],
         sent  |-> Placed(1, 10) \o <<67, 87>> \o LaidSwapFutureTradeMessage[1].sent \o Placed(74, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionRfqMessageCode, body |-> LaidOptionRfqMessage[1].value], !.solaMessageEnd = Placed(43, 1)],
         sent  |-> Placed(1, 10) \o <<68, 32>> \o LaidOptionRfqMessage[1].sent \o Placed(43, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsRfqMessageCode, body |-> LaidFutureOptionsRfqMessage[1].value], !.solaMessageEnd = Placed(43, 1)],
         sent  |-> Placed(1, 10) \o <<68, 66>> \o LaidFutureOptionsRfqMessage[1].sent \o Placed(43, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesRfqMessageCode, body |-> LaidFuturesRfqMessage[1].value], !.solaMessageEnd = Placed(34, 1)],
         sent  |-> Placed(1, 10) \o <<68, 70>> \o LaidFuturesRfqMessage[1].sent \o Placed(34, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyRfqMessageCode, body |-> LaidStrategyRfqMessage[1].value], !.solaMessageEnd = Placed(53, 1)],
         sent  |-> Placed(1, 10) \o <<68, 83>> \o LaidStrategyRfqMessage[1].sent \o Placed(53, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureRfqMessageCode, body |-> LaidSwapFutureRfqMessage[1].value], !.solaMessageEnd = Placed(42, 1)],
         sent  |-> Placed(1, 10) \o <<68, 87>> \o LaidSwapFutureRfqMessage[1].sent \o Placed(42, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeOptionMessageCode, body |-> LaidInstrumentScheduleNoticeOptionMessage[1].value], !.solaMessageEnd = Placed(41, 1)],
         sent  |-> Placed(1, 10) \o <<69, 32>> \o LaidInstrumentScheduleNoticeOptionMessage[1].sent \o Placed(41, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeFuturesOptionMessageCode, body |-> LaidInstrumentScheduleNoticeFuturesOptionMessage[1].value], !.solaMessageEnd = Placed(41, 1)],
         sent  |-> Placed(1, 10) \o <<69, 66>> \o LaidInstrumentScheduleNoticeFuturesOptionMessage[1].sent \o Placed(41, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeFutureMessageCode, body |-> LaidInstrumentScheduleNoticeFutureMessage[1].value], !.solaMessageEnd = Placed(32, 1)],
         sent  |-> Placed(1, 10) \o <<69, 70>> \o LaidInstrumentScheduleNoticeFutureMessage[1].sent \o Placed(32, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeStrategyMessageCode, body |-> LaidInstrumentScheduleNoticeStrategyMessage[1].value], !.solaMessageEnd = Placed(51, 1)],
         sent  |-> Placed(1, 10) \o <<69, 83>> \o LaidInstrumentScheduleNoticeStrategyMessage[1].sent \o Placed(51, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> InstrumentScheduleNoticeSwapFutureMessageCode, body |-> LaidInstrumentScheduleNoticeSwapFutureMessage[1].value], !.solaMessageEnd = Placed(40, 1)],
         sent  |-> Placed(1, 10) \o <<69, 87>> \o LaidInstrumentScheduleNoticeSwapFutureMessage[1].sent \o Placed(40, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionQuoteMessageCode, body |-> LaidOptionQuoteMessage[1].value], !.solaMessageEnd = Placed(60, 1)],
         sent  |-> Placed(1, 10) \o <<70, 32>> \o LaidOptionQuoteMessage[1].sent \o Placed(60, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsQuoteMessageCode, body |-> LaidFutureOptionsQuoteMessage[1].value], !.solaMessageEnd = Placed(60, 1)],
         sent  |-> Placed(1, 10) \o <<70, 66>> \o LaidFutureOptionsQuoteMessage[1].sent \o Placed(60, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesQuoteMessageCode, body |-> LaidFuturesQuoteMessage[1].value], !.solaMessageEnd = Placed(50, 1)],
         sent  |-> Placed(1, 10) \o <<70, 70>> \o LaidFuturesQuoteMessage[1].sent \o Placed(50, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyQuoteMessageCode, body |-> LaidStrategyQuoteMessage[1].value], !.solaMessageEnd = Placed(71, 1)],
         sent  |-> Placed(1, 10) \o <<70, 83>> \o LaidStrategyQuoteMessage[1].sent \o Placed(71, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureQuoteMessageCode, body |-> LaidSwapFutureQuoteMessage[1].value], !.solaMessageEnd = Placed(58, 1)],
         sent  |-> Placed(1, 10) \o <<70, 87>> \o LaidSwapFutureQuoteMessage[1].sent \o Placed(58, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionMarketDepthMessageCode, body |-> LaidOptionMarketDepthMessage[1].value], !.solaMessageEnd = Placed(94, 1)],
         sent  |-> Placed(1, 10) \o <<72, 32>> \o LaidOptionMarketDepthMessage[1].sent \o Placed(94, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsMarketDepthMessageCode, body |-> LaidFutureOptionsMarketDepthMessage[1].value], !.solaMessageEnd = Placed(94, 1)],
         sent  |-> Placed(1, 10) \o <<72, 66>> \o LaidFutureOptionsMarketDepthMessage[1].sent \o Placed(94, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesMarketDepthMessageCode, body |-> LaidFuturesMarketDepthMessage[1].value], !.solaMessageEnd = Placed(85, 1)],
         sent  |-> Placed(1, 10) \o <<72, 70>> \o LaidFuturesMarketDepthMessage[1].sent \o Placed(85, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyMarketDepthMessageCode, body |-> LaidStrategyMarketDepthMessage[1].value], !.solaMessageEnd = Placed(108, 1)],
         sent  |-> Placed(1, 10) \o <<72, 83>> \o LaidStrategyMarketDepthMessage[1].sent \o Placed(108, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureMarketDepthMessageCode, body |-> LaidSwapFutureMarketDepthMessage[1].value], !.solaMessageEnd = Placed(93, 1)],
         sent  |-> Placed(1, 10) \o <<72, 87>> \o LaidSwapFutureMarketDepthMessage[1].sent \o Placed(93, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionTradeCancellationMessageCode, body |-> LaidOptionTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(81, 1)],
         sent  |-> Placed(1, 10) \o <<73, 32>> \o LaidOptionTradeCancellationMessage[1].sent \o Placed(81, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsTradeCancellationMessageCode, body |-> LaidFutureOptionsTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(82, 1)],
         sent  |-> Placed(1, 10) \o <<73, 66>> \o LaidFutureOptionsTradeCancellationMessage[1].sent \o Placed(82, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesTradeCancellationMessageCode, body |-> LaidFuturesTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(64, 1)],
         sent  |-> Placed(1, 10) \o <<73, 70>> \o LaidFuturesTradeCancellationMessage[1].sent \o Placed(64, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyTradeCancellationMessageCode, body |-> LaidStrategyTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(84, 1)],
         sent  |-> Placed(1, 10) \o <<73, 83>> \o LaidStrategyTradeCancellationMessage[1].sent \o Placed(84, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureTradeCancellationMessageCode, body |-> LaidSwapFutureTradeCancellationMessage[1].value], !.solaMessageEnd = Placed(66, 1)],
         sent  |-> Placed(1, 10) \o <<73, 87>> \o LaidSwapFutureTradeCancellationMessage[1].sent \o Placed(66, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionInstrumentKeysMessageCode, body |-> LaidOptionInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(140, 1)],
         sent  |-> Placed(1, 10) \o <<74, 32>> \o LaidOptionInstrumentKeysMessage[1].sent \o Placed(140, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsInstrumentKeysMessageCode, body |-> LaidFutureOptionsInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(127, 1)],
         sent  |-> Placed(1, 10) \o <<74, 66>> \o LaidFutureOptionsInstrumentKeysMessage[1].sent \o Placed(127, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> UnderlyingInstrumentKeysMessageCode, body |-> LaidUnderlyingInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(50, 1)],
         sent  |-> Placed(1, 10) \o <<74, 69>> \o LaidUnderlyingInstrumentKeysMessage[1].sent \o Placed(50, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesInstrumentKeysMessageCode, body |-> LaidFuturesInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(136, 1)],
         sent  |-> Placed(1, 10) \o <<74, 70>> \o LaidFuturesInstrumentKeysMessage[1].sent \o Placed(136, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyInstrumentKeysMessageCode, body |-> LaidStrategyInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(121, 1)],
         sent  |-> Placed(1, 10) \o <<74, 83>> \o LaidStrategyInstrumentKeysMessage[1].sent \o Placed(121, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureInstrumentKeysMessageCode, body |-> LaidSwapFutureInstrumentKeysMessage[1].value], !.solaMessageEnd = Placed(185, 1)],
         sent  |-> Placed(1, 10) \o <<74, 87>> \o LaidSwapFutureInstrumentKeysMessage[1].sent \o Placed(185, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionSummaryMessageCode, body |-> LaidOptionSummaryMessage[1].value], !.solaMessageEnd = Placed(137, 1)],
         sent  |-> Placed(1, 10) \o <<78, 32>> \o LaidOptionSummaryMessage[1].sent \o Placed(137, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsSummaryMessageCode, body |-> LaidFutureOptionsSummaryMessage[1].value], !.solaMessageEnd = Placed(132, 1)],
         sent  |-> Placed(1, 10) \o <<78, 66>> \o LaidFutureOptionsSummaryMessage[1].sent \o Placed(132, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesSummaryMessageCode, body |-> LaidFuturesSummaryMessage[1].value], !.solaMessageEnd = Placed(122, 1)],
         sent  |-> Placed(1, 10) \o <<78, 70>> \o LaidFuturesSummaryMessage[1].sent \o Placed(122, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategySummaryMessageCode, body |-> LaidStrategySummaryMessage[1].value], !.solaMessageEnd = Placed(187, 1)],
         sent  |-> Placed(1, 10) \o <<78, 83>> \o LaidStrategySummaryMessage[1].sent \o Placed(187, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureSummaryMessageCode, body |-> LaidSwapFutureSummaryMessage[1].value], !.solaMessageEnd = Placed(166, 1)],
         sent  |-> Placed(1, 10) \o <<78, 87>> \o LaidSwapFutureSummaryMessage[1].sent \o Placed(166, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfOptionsSummaryMessageCode, body |-> LaidBeginningOfOptionsSummaryMessage[1].value], !.solaMessageEnd = Placed(14, 1)],
         sent  |-> Placed(1, 10) \o <<81, 32>> \o LaidBeginningOfOptionsSummaryMessage[1].sent \o Placed(14, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfFutureOptionsSummaryMessageCode, body |-> LaidBeginningOfFutureOptionsSummaryMessage[1].value], !.solaMessageEnd = Placed(14, 1)],
         sent  |-> Placed(1, 10) \o <<81, 66>> \o LaidBeginningOfFutureOptionsSummaryMessage[1].sent \o Placed(14, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfFuturesSummaryMessageCode, body |-> LaidBeginningOfFuturesSummaryMessage[1].value], !.solaMessageEnd = Placed(14, 1)],
         sent  |-> Placed(1, 10) \o <<81, 70>> \o LaidBeginningOfFuturesSummaryMessage[1].sent \o Placed(14, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BeginningOfStrategySummaryMessageCode, body |-> LaidBeginningOfStrategySummaryMessage[1].value], !.solaMessageEnd = Placed(14, 1)],
         sent  |-> Placed(1, 10) \o <<81, 83>> \o LaidBeginningOfStrategySummaryMessage[1].sent \o Placed(14, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureBeginningOfSummaryMessageCode, body |-> LaidSwapFutureBeginningOfSummaryMessage[1].value], !.solaMessageEnd = Placed(14, 1)],
         sent  |-> Placed(1, 10) \o <<81, 87>> \o LaidSwapFutureBeginningOfSummaryMessage[1].sent \o Placed(14, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> OptionTradeCorrectionMessageCode, body |-> LaidOptionTradeCorrectionMessage[1].value]],
         sent  |-> Placed(1, 10) \o <<88, 32>> \o LaidOptionTradeCorrectionMessage[1].sent \o Placed(89, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FutureOptionsTradeCorrectionMessageCode, body |-> LaidFutureOptionsTradeCorrectionMessage[1].value], !.solaMessageEnd = Placed(90, 1)],
         sent  |-> Placed(1, 10) \o <<88, 66>> \o LaidFutureOptionsTradeCorrectionMessage[1].sent \o Placed(90, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> FuturesTradeCorrectionMessageCode, body |-> LaidFuturesTradeCorrectionMessage[1].value], !.solaMessageEnd = Placed(72, 1)],
         sent  |-> Placed(1, 10) \o <<88, 70>> \o LaidFuturesTradeCorrectionMessage[1].sent \o Placed(72, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> StrategyTradeCorrectionMessageCode, body |-> LaidStrategyTradeCorrectionMessage[1].value], !.solaMessageEnd = Placed(92, 1)],
         sent  |-> Placed(1, 10) \o <<88, 83>> \o LaidStrategyTradeCorrectionMessage[1].sent \o Placed(92, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> SwapFutureTradeCorrectionMessageCode, body |-> LaidSwapFutureTradeCorrectionMessage[1].value], !.solaMessageEnd = Placed(74, 1)],
         sent  |-> Placed(1, 10) \o <<88, 87>> \o LaidSwapFutureTradeCorrectionMessage[1].sent \o Placed(74, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> GroupStatusMessageCode, body |-> LaidGroupStatusMessage[1].value], !.solaMessageEnd = Placed(21, 1)],
         sent  |-> Placed(1, 10) \o <<71, 82>> \o LaidGroupStatusMessage[1].sent \o Placed(21, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> GroupStatusStrategiesMessageCode, body |-> LaidGroupStatusStrategiesMessage[1].value], !.solaMessageEnd = Placed(17, 1)],
         sent  |-> Placed(1, 10) \o <<71, 83>> \o LaidGroupStatusStrategiesMessage[1].sent \o Placed(17, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> BulletinsMessageCode, body |-> LaidBulletinsMessage[1].value], !.solaMessageEnd = Placed(95, 1)],
         sent  |-> Placed(1, 10) \o <<76, 32>> \o LaidBulletinsMessage[1].sent \o Placed(95, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> EndOfSalesMessageCode, body |-> LaidEndOfSalesMessage[1].value], !.solaMessageEnd = Placed(20, 1)],
         sent  |-> Placed(1, 10) \o <<83, 32>> \o LaidEndOfSalesMessage[1].sent \o Placed(20, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> TickTableMessageCode, body |-> LaidTickTableMessage[1].value], !.solaMessageEnd = Placed(96, 1)],
         sent  |-> Placed(1, 10) \o <<84, 84>> \o LaidTickTableMessage[1].sent \o Placed(96, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> EndOfTransmissionMessageCode, body |-> LaidEndOfTransmissionMessage[1].value], !.solaMessageEnd = Placed(20, 1)],
         sent  |-> Placed(1, 10) \o <<85, 32>> \o LaidEndOfTransmissionMessage[1].sent \o Placed(20, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> CircuitAssuranceMessageCode, body |-> LaidCircuitAssuranceMessage[1].value], !.solaMessageEnd = Placed(19, 1)],
         sent  |-> Placed(1, 10) \o <<86, 32>> \o LaidCircuitAssuranceMessage[1].sent \o Placed(19, 1) ],
       [ value |-> [first EXCEPT !.messageBody = [tag |-> TimebeatMessageCode, body |-> LaidTimebeatMessage[1].value], !.solaMessageEnd = Placed(22, 1)],
         sent  |-> Placed(1, 10) \o <<90, 32>> \o LaidTimebeatMessage[1].sent \o Placed(22, 1) ] >>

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

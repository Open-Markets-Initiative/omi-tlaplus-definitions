------------------ MODULE Cme_Globex_Streamlined_v5_9_Tcp ------------------
(***************************************************************************)
(* CME Group Streamlined Market Data v5.9                                  *)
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
(* Technical Header: 14 bytes                                              *)
(***************************************************************************)

TechnicalHeader ==
    [ encodingType          : Sample(2),
      messageSequenceNumber : Sample(4),
      tcpSendingTime        : Sample(8) ]

EncodeTechnicalHeader(message) ==
    message.encodingType
        \o message.messageSequenceNumber
        \o message.tcpSendingTime

DecodeTechnicalHeader(bytes) ==
    LET encodingType == ReadBytes(bytes, 2) IN IF ~encodingType.ok THEN Fail ELSE
    LET messageSequenceNumber == ReadBytes(encodingType.rest, 4) IN IF ~messageSequenceNumber.ok THEN Fail ELSE
    LET tcpSendingTime == ReadBytes(messageSequenceNumber.rest, 8) IN IF ~tcpSendingTime.ok THEN Fail ELSE
    Ok([ encodingType          |-> encodingType.value,
         messageSequenceNumber |-> messageSequenceNumber.value,
         tcpSendingTime        |-> tcpSendingTime.value ], tcpSendingTime.rest)

ZeroTechnicalHeader ==
    [ encodingType          |-> [i \in 1 .. 2 |-> 0],
      messageSequenceNumber |-> [i \in 1 .. 4 |-> 0],
      tcpSendingTime        |-> [i \in 1 .. 8 |-> 0] ]

(* Technical Header at zero, then each field in turn at the values it is checked at *)
CheckedTechnicalHeader ==
    { ZeroTechnicalHeader }
        \cup { [ZeroTechnicalHeader EXCEPT !.encodingType = one] : one \in Sample(2) }
        \cup { [ZeroTechnicalHeader EXCEPT !.messageSequenceNumber = one] : one \in Sample(4) }
        \cup { [ZeroTechnicalHeader EXCEPT !.tcpSendingTime = one] : one \in Sample(8) }

(***************************************************************************)
(* Admin Login: 1 bytes                                                    *)
(***************************************************************************)

AdminLogin ==
    [ heartBtInt : Sample(1) ]

EncodeAdminLogin(message) ==
    message.heartBtInt

DecodeAdminLogin(bytes) ==
    LET heartBtInt == ReadBytes(bytes, 1) IN IF ~heartBtInt.ok THEN Fail ELSE
    Ok([ heartBtInt |-> heartBtInt.value ], heartBtInt.rest)

ZeroAdminLogin ==
    [ heartBtInt |-> [i \in 1 .. 1 |-> 0] ]

(* Admin Login at zero, then each field in turn at the values it is checked at *)
CheckedAdminLogin ==
    { ZeroAdminLogin }
        \cup { [ZeroAdminLogin EXCEPT !.heartBtInt = one] : one \in Sample(1) }

(***************************************************************************)
(* Admin Logout: 180 bytes                                                 *)
(***************************************************************************)

AdminLogout ==
    [ text : Sample(180) ]

EncodeAdminLogout(message) ==
    message.text

DecodeAdminLogout(bytes) ==
    LET text == ReadBytes(bytes, 180) IN IF ~text.ok THEN Fail ELSE
    Ok([ text |-> text.value ], text.rest)

ZeroAdminLogout ==
    [ text |-> [i \in 1 .. 180 |-> 0] ]

(* Admin Logout at zero, then each field in turn at the values it is checked at *)
CheckedAdminLogout ==
    { ZeroAdminLogout }
        \cup { [ZeroAdminLogout EXCEPT !.text = one] : one \in Sample(180) }

(***************************************************************************)
(* Md Entry Px Decimal Optional: 9 bytes                                   *)
(***************************************************************************)

MdEntryPxDecimalOptional ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeMdEntryPxDecimalOptional(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeMdEntryPxDecimalOptional(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroMdEntryPxDecimalOptional ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Px Decimal Optional at zero, then each field in turn at the values it is checked at *)
CheckedMdEntryPxDecimalOptional ==
    { ZeroMdEntryPxDecimalOptional }
        \cup { [ZeroMdEntryPxDecimalOptional EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMdEntryPxDecimalOptional EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Cal Fut Px Optional: 9 bytes                                            *)
(***************************************************************************)

CalFutPxOptional ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeCalFutPxOptional(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeCalFutPxOptional(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroCalFutPxOptional ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Cal Fut Px Optional at zero, then each field in turn at the values it is checked at *)
CheckedCalFutPxOptional ==
    { ZeroCalFutPxOptional }
        \cup { [ZeroCalFutPxOptional EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroCalFutPxOptional EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Coupon Rate Optional: 5 bytes                                           *)
(***************************************************************************)

CouponRateOptional ==
    [ mantissa32       : Sample(4),
      exponentOptional : Sample(1) ]

EncodeCouponRateOptional(message) ==
    message.mantissa32
        \o message.exponentOptional

DecodeCouponRateOptional(bytes) ==
    LET mantissa32 == ReadBytes(bytes, 4) IN IF ~mantissa32.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa32.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa32       |-> mantissa32.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroCouponRateOptional ==
    [ mantissa32       |-> [i \in 1 .. 4 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Coupon Rate Optional at zero, then each field in turn at the values it is checked at *)
CheckedCouponRateOptional ==
    { ZeroCouponRateOptional }
        \cup { [ZeroCouponRateOptional EXCEPT !.mantissa32 = one] : one \in Sample(4) }
        \cup { [ZeroCouponRateOptional EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Fair Coupon Pct: 9 bytes                                                *)
(***************************************************************************)

FairCouponPct ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeFairCouponPct(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeFairCouponPct(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroFairCouponPct ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Fair Coupon Pct at zero, then each field in turn at the values it is checked at *)
CheckedFairCouponPct ==
    { ZeroFairCouponPct }
        \cup { [ZeroFairCouponPct EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFairCouponPct EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Leg Purchase Rate: 9 bytes                                              *)
(***************************************************************************)

LegPurchaseRate ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeLegPurchaseRate(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeLegPurchaseRate(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroLegPurchaseRate ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Purchase Rate at zero, then each field in turn at the values it is checked at *)
CheckedLegPurchaseRate ==
    { ZeroLegPurchaseRate }
        \cup { [ZeroLegPurchaseRate EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroLegPurchaseRate EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Fixed Npv: 9 bytes                                                      *)
(***************************************************************************)

FixedNpv ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeFixedNpv(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeFixedNpv(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroFixedNpv ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Fixed Npv at zero, then each field in turn at the values it is checked at *)
CheckedFixedNpv ==
    { ZeroFixedNpv }
        \cup { [ZeroFixedNpv EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFixedNpv EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Float Npv: 9 bytes                                                      *)
(***************************************************************************)

FloatNpv ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeFloatNpv(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeFloatNpv(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroFloatNpv ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Float Npv at zero, then each field in turn at the values it is checked at *)
CheckedFloatNpv ==
    { ZeroFloatNpv }
        \cup { [ZeroFloatNpv EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFloatNpv EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Npv: 9 bytes                                                            *)
(***************************************************************************)

Npv ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeNpv(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeNpv(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroNpv ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Npv at zero, then each field in turn at the values it is checked at *)
CheckedNpv ==
    { ZeroNpv }
        \cup { [ZeroNpv EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroNpv EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Accrued Coupons: 9 bytes                                                *)
(***************************************************************************)

AccruedCoupons ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeAccruedCoupons(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeAccruedCoupons(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroAccruedCoupons ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Accrued Coupons at zero, then each field in turn at the values it is checked at *)
CheckedAccruedCoupons ==
    { ZeroAccruedCoupons }
        \cup { [ZeroAccruedCoupons EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroAccruedCoupons EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Daily Incremental Eris Pai: 9 bytes                                     *)
(***************************************************************************)

DailyIncrementalErisPai ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeDailyIncrementalErisPai(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeDailyIncrementalErisPai(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroDailyIncrementalErisPai ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Daily Incremental Eris Pai at zero, then each field in turn at the values it is checked at *)
CheckedDailyIncrementalErisPai ==
    { ZeroDailyIncrementalErisPai }
        \cup { [ZeroDailyIncrementalErisPai EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroDailyIncrementalErisPai EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Eris Pai: 9 bytes                                                       *)
(***************************************************************************)

ErisPai ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeErisPai(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeErisPai(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroErisPai ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Eris Pai at zero, then each field in turn at the values it is checked at *)
CheckedErisPai ==
    { ZeroErisPai }
        \cup { [ZeroErisPai EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroErisPai EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Fed Funds Rate: 9 bytes                                                 *)
(***************************************************************************)

FedFundsRate ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeFedFundsRate(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeFedFundsRate(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroFedFundsRate ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Fed Funds Rate at zero, then each field in turn at the values it is checked at *)
CheckedFedFundsRate ==
    { ZeroFedFundsRate }
        \cup { [ZeroFedFundsRate EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFedFundsRate EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Min Price Increment Optional: 9 bytes                                   *)
(***************************************************************************)

MinPriceIncrementOptional ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeMinPriceIncrementOptional(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeMinPriceIncrementOptional(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroMinPriceIncrementOptional ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Min Price Increment Optional at zero, then each field in turn at the values it is checked at *)
CheckedMinPriceIncrementOptional ==
    { ZeroMinPriceIncrementOptional }
        \cup { [ZeroMinPriceIncrementOptional EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMinPriceIncrementOptional EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Fixed Payment: 9 bytes                                                  *)
(***************************************************************************)

FixedPayment ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeFixedPayment(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeFixedPayment(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroFixedPayment ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Fixed Payment at zero, then each field in turn at the values it is checked at *)
CheckedFixedPayment ==
    { ZeroFixedPayment }
        \cup { [ZeroFixedPayment EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFixedPayment EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Floating Payment: 9 bytes                                               *)
(***************************************************************************)

FloatingPayment ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeFloatingPayment(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeFloatingPayment(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroFloatingPayment ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Floating Payment at zero, then each field in turn at the values it is checked at *)
CheckedFloatingPayment ==
    { ZeroFloatingPayment }
        \cup { [ZeroFloatingPayment EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFloatingPayment EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Next Fixed Payment Amount: 9 bytes                                      *)
(***************************************************************************)

NextFixedPaymentAmount ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeNextFixedPaymentAmount(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeNextFixedPaymentAmount(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroNextFixedPaymentAmount ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Next Fixed Payment Amount at zero, then each field in turn at the values it is checked at *)
CheckedNextFixedPaymentAmount ==
    { ZeroNextFixedPaymentAmount }
        \cup { [ZeroNextFixedPaymentAmount EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroNextFixedPaymentAmount EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Next Floating Payment Amount: 9 bytes                                   *)
(***************************************************************************)

NextFloatingPaymentAmount ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeNextFloatingPaymentAmount(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeNextFloatingPaymentAmount(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroNextFloatingPaymentAmount ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Next Floating Payment Amount at zero, then each field in turn at the values it is checked at *)
CheckedNextFloatingPaymentAmount ==
    { ZeroNextFloatingPaymentAmount }
        \cup { [ZeroNextFloatingPaymentAmount EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroNextFloatingPaymentAmount EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Previous Eris Pai: 9 bytes                                              *)
(***************************************************************************)

PreviousErisPai ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodePreviousErisPai(message) ==
    message.mantissa
        \o message.exponentOptional

DecodePreviousErisPai(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroPreviousErisPai ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Previous Eris Pai at zero, then each field in turn at the values it is checked at *)
CheckedPreviousErisPai ==
    { ZeroPreviousErisPai }
        \cup { [ZeroPreviousErisPai EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroPreviousErisPai EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Leg Contract Multiplier: 9 bytes                                        *)
(***************************************************************************)

LegContractMultiplier ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeLegContractMultiplier(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeLegContractMultiplier(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroLegContractMultiplier ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Contract Multiplier at zero, then each field in turn at the values it is checked at *)
CheckedLegContractMultiplier ==
    { ZeroLegContractMultiplier }
        \cup { [ZeroLegContractMultiplier EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroLegContractMultiplier EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Pv 01: 9 bytes                                                          *)
(***************************************************************************)

Pv01 ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodePv01(message) ==
    message.mantissa
        \o message.exponentOptional

DecodePv01(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroPv01 ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Pv 01 at zero, then each field in turn at the values it is checked at *)
CheckedPv01 ==
    { ZeroPv01 }
        \cup { [ZeroPv01 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroPv01 EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Dv 01: 9 bytes                                                          *)
(***************************************************************************)

Dv01 ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeDv01(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeDv01(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroDv01 ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Dv 01 at zero, then each field in turn at the values it is checked at *)
CheckedDv01 ==
    { ZeroDv01 }
        \cup { [ZeroDv01 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroDv01 EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Settlement Npv: 9 bytes                                                 *)
(***************************************************************************)

SettlementNpv ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeSettlementNpv(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeSettlementNpv(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroSettlementNpv ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Settlement Npv at zero, then each field in turn at the values it is checked at *)
CheckedSettlementNpv ==
    { ZeroSettlementNpv }
        \cup { [ZeroSettlementNpv EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroSettlementNpv EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Final Settlement Futures Price: 9 bytes                                 *)
(***************************************************************************)

FinalSettlementFuturesPrice ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeFinalSettlementFuturesPrice(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeFinalSettlementFuturesPrice(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroFinalSettlementFuturesPrice ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Final Settlement Futures Price at zero, then each field in turn at the values it is checked at *)
CheckedFinalSettlementFuturesPrice ==
    { ZeroFinalSettlementFuturesPrice }
        \cup { [ZeroFinalSettlementFuturesPrice EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroFinalSettlementFuturesPrice EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Eris Reference Data Security Alt Id Group: 27 bytes                     *)
(***************************************************************************)

ErisReferenceDataSecurityAltIdGroup ==
    [ securityAltId               : Sample(26),
      securityAltIdSourceOptional : Sample(1) ]

EncodeErisReferenceDataSecurityAltIdGroup(message) ==
    message.securityAltId
        \o message.securityAltIdSourceOptional

DecodeErisReferenceDataSecurityAltIdGroup(bytes) ==
    LET securityAltId == ReadBytes(bytes, 26) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSourceOptional == ReadBytes(securityAltId.rest, 1) IN IF ~securityAltIdSourceOptional.ok THEN Fail ELSE
    Ok([ securityAltId               |-> securityAltId.value,
         securityAltIdSourceOptional |-> securityAltIdSourceOptional.value ], securityAltIdSourceOptional.rest)

ZeroErisReferenceDataSecurityAltIdGroup ==
    [ securityAltId               |-> [i \in 1 .. 26 |-> 0],
      securityAltIdSourceOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Eris Reference Data Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedErisReferenceDataSecurityAltIdGroup ==
    { ZeroErisReferenceDataSecurityAltIdGroup }
        \cup { [ZeroErisReferenceDataSecurityAltIdGroup EXCEPT !.securityAltId = one] : one \in Sample(26) }
        \cup { [ZeroErisReferenceDataSecurityAltIdGroup EXCEPT !.securityAltIdSourceOptional = one] : one \in Sample(1) }

(* A run of Eris Reference Data Security Alt Id Group, written one after another *)
RECURSIVE EncodeErisReferenceDataSecurityAltIdGroupList(_)
EncodeErisReferenceDataSecurityAltIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisReferenceDataSecurityAltIdGroup(Head(messages)) \o EncodeErisReferenceDataSecurityAltIdGroupList(Tail(messages))

(* As many Eris Reference Data Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadErisReferenceDataSecurityAltIdGroupList(_, _)
ReadErisReferenceDataSecurityAltIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisReferenceDataSecurityAltIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisReferenceDataSecurityAltIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Reference Data Security Alt Id Group of each kind, for the lists that carry them *)
OneErisReferenceDataSecurityAltIdGroup == { ZeroErisReferenceDataSecurityAltIdGroup }

(***************************************************************************)
(* Eris Reference Data Security Alt Id Groups                              *)
(***************************************************************************)

ErisReferenceDataSecurityAltIdGroups ==
    [ blockLength                         : Sample(2),
      erisReferenceDataSecurityAltIdGroup : SampleLists(OneErisReferenceDataSecurityAltIdGroup) ]

EncodeErisReferenceDataSecurityAltIdGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisReferenceDataSecurityAltIdGroup), 1)
        \o EncodeErisReferenceDataSecurityAltIdGroupList(message.erisReferenceDataSecurityAltIdGroup)

DecodeErisReferenceDataSecurityAltIdGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisReferenceDataSecurityAltIdGroup == ReadErisReferenceDataSecurityAltIdGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~erisReferenceDataSecurityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength                         |-> blockLength.value,
         erisReferenceDataSecurityAltIdGroup |-> erisReferenceDataSecurityAltIdGroup.value ], erisReferenceDataSecurityAltIdGroup.rest)

ZeroErisReferenceDataSecurityAltIdGroups ==
    [ blockLength                         |-> [i \in 1 .. 2 |-> 0],
      erisReferenceDataSecurityAltIdGroup |-> << >> ]

(* Eris Reference Data Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisReferenceDataSecurityAltIdGroups ==
    { ZeroErisReferenceDataSecurityAltIdGroups }
        \cup { [ZeroErisReferenceDataSecurityAltIdGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisReferenceDataSecurityAltIdGroups EXCEPT !.erisReferenceDataSecurityAltIdGroup = one] : one \in SampleLists(OneErisReferenceDataSecurityAltIdGroup) }

(***************************************************************************)
(* Incremental Refresh Eris Related Instruments Group: 77 bytes            *)
(***************************************************************************)

IncrementalRefreshErisRelatedInstrumentsGroup ==
    [ relatedInstrumentType : Sample(1),
      relatedSymbol         : Sample(50),
      relatedSecurityGroup  : Sample(26) ]

EncodeIncrementalRefreshErisRelatedInstrumentsGroup(message) ==
    message.relatedInstrumentType
        \o message.relatedSymbol
        \o message.relatedSecurityGroup

DecodeIncrementalRefreshErisRelatedInstrumentsGroup(bytes) ==
    LET relatedInstrumentType == ReadBytes(bytes, 1) IN IF ~relatedInstrumentType.ok THEN Fail ELSE
    LET relatedSymbol == ReadBytes(relatedInstrumentType.rest, 50) IN IF ~relatedSymbol.ok THEN Fail ELSE
    LET relatedSecurityGroup == ReadBytes(relatedSymbol.rest, 26) IN IF ~relatedSecurityGroup.ok THEN Fail ELSE
    Ok([ relatedInstrumentType |-> relatedInstrumentType.value,
         relatedSymbol         |-> relatedSymbol.value,
         relatedSecurityGroup  |-> relatedSecurityGroup.value ], relatedSecurityGroup.rest)

ZeroIncrementalRefreshErisRelatedInstrumentsGroup ==
    [ relatedInstrumentType |-> [i \in 1 .. 1 |-> 0],
      relatedSymbol         |-> [i \in 1 .. 50 |-> 0],
      relatedSecurityGroup  |-> [i \in 1 .. 26 |-> 0] ]

(* Incremental Refresh Eris Related Instruments Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshErisRelatedInstrumentsGroup ==
    { ZeroIncrementalRefreshErisRelatedInstrumentsGroup }
        \cup { [ZeroIncrementalRefreshErisRelatedInstrumentsGroup EXCEPT !.relatedInstrumentType = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshErisRelatedInstrumentsGroup EXCEPT !.relatedSymbol = one] : one \in Sample(50) }
        \cup { [ZeroIncrementalRefreshErisRelatedInstrumentsGroup EXCEPT !.relatedSecurityGroup = one] : one \in Sample(26) }

(* A run of Incremental Refresh Eris Related Instruments Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshErisRelatedInstrumentsGroupList(_)
EncodeIncrementalRefreshErisRelatedInstrumentsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshErisRelatedInstrumentsGroup(Head(messages)) \o EncodeIncrementalRefreshErisRelatedInstrumentsGroupList(Tail(messages))

(* As many Incremental Refresh Eris Related Instruments Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshErisRelatedInstrumentsGroupList(_, _)
ReadIncrementalRefreshErisRelatedInstrumentsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshErisRelatedInstrumentsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshErisRelatedInstrumentsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Eris Related Instruments Group of each kind, for the lists that carry them *)
OneIncrementalRefreshErisRelatedInstrumentsGroup == { ZeroIncrementalRefreshErisRelatedInstrumentsGroup }

(***************************************************************************)
(* Incremental Refresh Eris Related Instruments Groups                     *)
(***************************************************************************)

IncrementalRefreshErisRelatedInstrumentsGroups ==
    [ blockLength                                   : Sample(2),
      incrementalRefreshErisRelatedInstrumentsGroup : SampleLists(OneIncrementalRefreshErisRelatedInstrumentsGroup) ]

EncodeIncrementalRefreshErisRelatedInstrumentsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshErisRelatedInstrumentsGroup), 1)
        \o EncodeIncrementalRefreshErisRelatedInstrumentsGroupList(message.incrementalRefreshErisRelatedInstrumentsGroup)

DecodeIncrementalRefreshErisRelatedInstrumentsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET incrementalRefreshErisRelatedInstrumentsGroup == ReadIncrementalRefreshErisRelatedInstrumentsGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~incrementalRefreshErisRelatedInstrumentsGroup.ok THEN Fail ELSE
    Ok([ blockLength                                   |-> blockLength.value,
         incrementalRefreshErisRelatedInstrumentsGroup |-> incrementalRefreshErisRelatedInstrumentsGroup.value ], incrementalRefreshErisRelatedInstrumentsGroup.rest)

ZeroIncrementalRefreshErisRelatedInstrumentsGroups ==
    [ blockLength                                   |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshErisRelatedInstrumentsGroup |-> << >> ]

(* Incremental Refresh Eris Related Instruments Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshErisRelatedInstrumentsGroups ==
    { ZeroIncrementalRefreshErisRelatedInstrumentsGroups }
        \cup { [ZeroIncrementalRefreshErisRelatedInstrumentsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshErisRelatedInstrumentsGroups EXCEPT !.incrementalRefreshErisRelatedInstrumentsGroup = one] : one \in SampleLists(OneIncrementalRefreshErisRelatedInstrumentsGroup) }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup ==
    [ eventTypeOptional : Sample(1),
      eventTimeOptional : Sample(8) ]

EncodeEventsGroup(message) ==
    message.eventTypeOptional
        \o message.eventTimeOptional

DecodeEventsGroup(bytes) ==
    LET eventTypeOptional == ReadBytes(bytes, 1) IN IF ~eventTypeOptional.ok THEN Fail ELSE
    LET eventTimeOptional == ReadBytes(eventTypeOptional.rest, 8) IN IF ~eventTimeOptional.ok THEN Fail ELSE
    Ok([ eventTypeOptional |-> eventTypeOptional.value,
         eventTimeOptional |-> eventTimeOptional.value ], eventTimeOptional.rest)

ZeroEventsGroup ==
    [ eventTypeOptional |-> [i \in 1 .. 1 |-> 0],
      eventTimeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup ==
    { ZeroEventsGroup }
        \cup { [ZeroEventsGroup EXCEPT !.eventTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup EXCEPT !.eventTimeOptional = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroupList(_)
EncodeEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup(Head(messages)) \o EncodeEventsGroupList(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroupList(_, _)
ReadEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup == { ZeroEventsGroup }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup) ]

EncodeEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroupList(message.eventsGroup)

DecodeEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups ==
    { ZeroEventsGroups }
        \cup { [ZeroEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup) }

(***************************************************************************)
(* Eris Reference Data Group                                               *)
(***************************************************************************)

ErisReferenceDataGroup ==
    [ mdUpdateActionChar                             : Sample(1),
      mdEntryType                                    : Sample(1),
      rptSeq                                         : Sample(4),
      mdEntryPxDecimalOptional                       : MdEntryPxDecimalOptional,
      openCloseSettlFlag                             : Sample(1),
      settlPriceType                                 : Sample(1),
      calFutPxOptional                               : CalFutPxOptional,
      referenceId50                                  : Sample(50),
      mdEntrySizeOptional                            : Sample(8),
      symbol                                         : Sample(50),
      securityGroup26                                : Sample(26),
      productOptional                                : Sample(1),
      securityType                                   : Sample(9),
      securityExchange                               : Sample(4),
      maturityDate                                   : Sample(2),
      couponRateOptional                             : CouponRateOptional,
      tradeDate                                      : Sample(2),
      fairCouponPct                                  : FairCouponPct,
      legPurchaseRate                                : LegPurchaseRate,
      fixedNpv                                       : FixedNpv,
      floatNpv                                       : FloatNpv,
      npv                                            : Npv,
      accruedCoupons                                 : AccruedCoupons,
      dailyIncrementalErisPai                        : DailyIncrementalErisPai,
      erisPai                                        : ErisPai,
      fedFundsRate                                   : FedFundsRate,
      minPriceIncrementOptional                      : MinPriceIncrementOptional,
      fixedPayment                                   : FixedPayment,
      floatingPayment                                : FloatingPayment,
      nextFixedPaymentDate                           : Sample(2),
      nextFixedPaymentAmount                         : NextFixedPaymentAmount,
      nextFloatingPaymentAmount                      : NextFloatingPaymentAmount,
      tradingReferenceDate                           : Sample(2),
      previousErisPai                                : PreviousErisPai,
      fedFundsDate                                   : Sample(2),
      accrualDays                                    : Sample(4),
      nominal                                        : Sample(8),
      legCreditRating                                : Sample(6),
      legContractMultiplier                          : LegContractMultiplier,
      nextFloatingPaymentDate                        : Sample(2),
      pv01                                           : Pv01,
      dv01                                           : Dv01,
      settlementNpv                                  : SettlementNpv,
      finalSettlementFuturesPrice                    : FinalSettlementFuturesPrice,
      securityDescription                            : Sample(30),
      erisReferenceDataSecurityAltIdGroups           : ErisReferenceDataSecurityAltIdGroups,
      incrementalRefreshErisRelatedInstrumentsGroups : IncrementalRefreshErisRelatedInstrumentsGroups,
      eventsGroups                                   : EventsGroups ]

EncodeErisReferenceDataGroup(message) ==
    message.mdUpdateActionChar
        \o message.mdEntryType
        \o message.rptSeq
        \o EncodeMdEntryPxDecimalOptional(message.mdEntryPxDecimalOptional)
        \o message.openCloseSettlFlag
        \o message.settlPriceType
        \o EncodeCalFutPxOptional(message.calFutPxOptional)
        \o message.referenceId50
        \o message.mdEntrySizeOptional
        \o message.symbol
        \o message.securityGroup26
        \o message.productOptional
        \o message.securityType
        \o message.securityExchange
        \o message.maturityDate
        \o EncodeCouponRateOptional(message.couponRateOptional)
        \o message.tradeDate
        \o EncodeFairCouponPct(message.fairCouponPct)
        \o EncodeLegPurchaseRate(message.legPurchaseRate)
        \o EncodeFixedNpv(message.fixedNpv)
        \o EncodeFloatNpv(message.floatNpv)
        \o EncodeNpv(message.npv)
        \o EncodeAccruedCoupons(message.accruedCoupons)
        \o EncodeDailyIncrementalErisPai(message.dailyIncrementalErisPai)
        \o EncodeErisPai(message.erisPai)
        \o EncodeFedFundsRate(message.fedFundsRate)
        \o EncodeMinPriceIncrementOptional(message.minPriceIncrementOptional)
        \o EncodeFixedPayment(message.fixedPayment)
        \o EncodeFloatingPayment(message.floatingPayment)
        \o message.nextFixedPaymentDate
        \o EncodeNextFixedPaymentAmount(message.nextFixedPaymentAmount)
        \o EncodeNextFloatingPaymentAmount(message.nextFloatingPaymentAmount)
        \o message.tradingReferenceDate
        \o EncodePreviousErisPai(message.previousErisPai)
        \o message.fedFundsDate
        \o message.accrualDays
        \o message.nominal
        \o message.legCreditRating
        \o EncodeLegContractMultiplier(message.legContractMultiplier)
        \o message.nextFloatingPaymentDate
        \o EncodePv01(message.pv01)
        \o EncodeDv01(message.dv01)
        \o EncodeSettlementNpv(message.settlementNpv)
        \o EncodeFinalSettlementFuturesPrice(message.finalSettlementFuturesPrice)
        \o message.securityDescription
        \o EncodeErisReferenceDataSecurityAltIdGroups(message.erisReferenceDataSecurityAltIdGroups)
        \o EncodeIncrementalRefreshErisRelatedInstrumentsGroups(message.incrementalRefreshErisRelatedInstrumentsGroups)
        \o EncodeEventsGroups(message.eventsGroups)

DecodeErisReferenceDataGroup(bytes) ==
    LET mdUpdateActionChar == ReadBytes(bytes, 1) IN IF ~mdUpdateActionChar.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdUpdateActionChar.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryType.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPxDecimalOptional == DecodeMdEntryPxDecimalOptional(rptSeq.rest) IN IF ~mdEntryPxDecimalOptional.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(mdEntryPxDecimalOptional.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET settlPriceType == ReadBytes(openCloseSettlFlag.rest, 1) IN IF ~settlPriceType.ok THEN Fail ELSE
    LET calFutPxOptional == DecodeCalFutPxOptional(settlPriceType.rest) IN IF ~calFutPxOptional.ok THEN Fail ELSE
    LET referenceId50 == ReadBytes(calFutPxOptional.rest, 50) IN IF ~referenceId50.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(referenceId50.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET symbol == ReadBytes(mdEntrySizeOptional.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityGroup26 == ReadBytes(symbol.rest, 26) IN IF ~securityGroup26.ok THEN Fail ELSE
    LET productOptional == ReadBytes(securityGroup26.rest, 1) IN IF ~productOptional.ok THEN Fail ELSE
    LET securityType == ReadBytes(productOptional.rest, 9) IN IF ~securityType.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(securityType.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityExchange.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET couponRateOptional == DecodeCouponRateOptional(maturityDate.rest) IN IF ~couponRateOptional.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(couponRateOptional.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET fairCouponPct == DecodeFairCouponPct(tradeDate.rest) IN IF ~fairCouponPct.ok THEN Fail ELSE
    LET legPurchaseRate == DecodeLegPurchaseRate(fairCouponPct.rest) IN IF ~legPurchaseRate.ok THEN Fail ELSE
    LET fixedNpv == DecodeFixedNpv(legPurchaseRate.rest) IN IF ~fixedNpv.ok THEN Fail ELSE
    LET floatNpv == DecodeFloatNpv(fixedNpv.rest) IN IF ~floatNpv.ok THEN Fail ELSE
    LET npv == DecodeNpv(floatNpv.rest) IN IF ~npv.ok THEN Fail ELSE
    LET accruedCoupons == DecodeAccruedCoupons(npv.rest) IN IF ~accruedCoupons.ok THEN Fail ELSE
    LET dailyIncrementalErisPai == DecodeDailyIncrementalErisPai(accruedCoupons.rest) IN IF ~dailyIncrementalErisPai.ok THEN Fail ELSE
    LET erisPai == DecodeErisPai(dailyIncrementalErisPai.rest) IN IF ~erisPai.ok THEN Fail ELSE
    LET fedFundsRate == DecodeFedFundsRate(erisPai.rest) IN IF ~fedFundsRate.ok THEN Fail ELSE
    LET minPriceIncrementOptional == DecodeMinPriceIncrementOptional(fedFundsRate.rest) IN IF ~minPriceIncrementOptional.ok THEN Fail ELSE
    LET fixedPayment == DecodeFixedPayment(minPriceIncrementOptional.rest) IN IF ~fixedPayment.ok THEN Fail ELSE
    LET floatingPayment == DecodeFloatingPayment(fixedPayment.rest) IN IF ~floatingPayment.ok THEN Fail ELSE
    LET nextFixedPaymentDate == ReadBytes(floatingPayment.rest, 2) IN IF ~nextFixedPaymentDate.ok THEN Fail ELSE
    LET nextFixedPaymentAmount == DecodeNextFixedPaymentAmount(nextFixedPaymentDate.rest) IN IF ~nextFixedPaymentAmount.ok THEN Fail ELSE
    LET nextFloatingPaymentAmount == DecodeNextFloatingPaymentAmount(nextFixedPaymentAmount.rest) IN IF ~nextFloatingPaymentAmount.ok THEN Fail ELSE
    LET tradingReferenceDate == ReadBytes(nextFloatingPaymentAmount.rest, 2) IN IF ~tradingReferenceDate.ok THEN Fail ELSE
    LET previousErisPai == DecodePreviousErisPai(tradingReferenceDate.rest) IN IF ~previousErisPai.ok THEN Fail ELSE
    LET fedFundsDate == ReadBytes(previousErisPai.rest, 2) IN IF ~fedFundsDate.ok THEN Fail ELSE
    LET accrualDays == ReadBytes(fedFundsDate.rest, 4) IN IF ~accrualDays.ok THEN Fail ELSE
    LET nominal == ReadBytes(accrualDays.rest, 8) IN IF ~nominal.ok THEN Fail ELSE
    LET legCreditRating == ReadBytes(nominal.rest, 6) IN IF ~legCreditRating.ok THEN Fail ELSE
    LET legContractMultiplier == DecodeLegContractMultiplier(legCreditRating.rest) IN IF ~legContractMultiplier.ok THEN Fail ELSE
    LET nextFloatingPaymentDate == ReadBytes(legContractMultiplier.rest, 2) IN IF ~nextFloatingPaymentDate.ok THEN Fail ELSE
    LET pv01 == DecodePv01(nextFloatingPaymentDate.rest) IN IF ~pv01.ok THEN Fail ELSE
    LET dv01 == DecodeDv01(pv01.rest) IN IF ~dv01.ok THEN Fail ELSE
    LET settlementNpv == DecodeSettlementNpv(dv01.rest) IN IF ~settlementNpv.ok THEN Fail ELSE
    LET finalSettlementFuturesPrice == DecodeFinalSettlementFuturesPrice(settlementNpv.rest) IN IF ~finalSettlementFuturesPrice.ok THEN Fail ELSE
    LET securityDescription == ReadBytes(finalSettlementFuturesPrice.rest, 30) IN IF ~securityDescription.ok THEN Fail ELSE
    LET erisReferenceDataSecurityAltIdGroups == DecodeErisReferenceDataSecurityAltIdGroups(securityDescription.rest) IN IF ~erisReferenceDataSecurityAltIdGroups.ok THEN Fail ELSE
    LET incrementalRefreshErisRelatedInstrumentsGroups == DecodeIncrementalRefreshErisRelatedInstrumentsGroups(erisReferenceDataSecurityAltIdGroups.rest) IN IF ~incrementalRefreshErisRelatedInstrumentsGroups.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups(incrementalRefreshErisRelatedInstrumentsGroups.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    Ok([ mdUpdateActionChar                             |-> mdUpdateActionChar.value,
         mdEntryType                                    |-> mdEntryType.value,
         rptSeq                                         |-> rptSeq.value,
         mdEntryPxDecimalOptional                       |-> mdEntryPxDecimalOptional.value,
         openCloseSettlFlag                             |-> openCloseSettlFlag.value,
         settlPriceType                                 |-> settlPriceType.value,
         calFutPxOptional                               |-> calFutPxOptional.value,
         referenceId50                                  |-> referenceId50.value,
         mdEntrySizeOptional                            |-> mdEntrySizeOptional.value,
         symbol                                         |-> symbol.value,
         securityGroup26                                |-> securityGroup26.value,
         productOptional                                |-> productOptional.value,
         securityType                                   |-> securityType.value,
         securityExchange                               |-> securityExchange.value,
         maturityDate                                   |-> maturityDate.value,
         couponRateOptional                             |-> couponRateOptional.value,
         tradeDate                                      |-> tradeDate.value,
         fairCouponPct                                  |-> fairCouponPct.value,
         legPurchaseRate                                |-> legPurchaseRate.value,
         fixedNpv                                       |-> fixedNpv.value,
         floatNpv                                       |-> floatNpv.value,
         npv                                            |-> npv.value,
         accruedCoupons                                 |-> accruedCoupons.value,
         dailyIncrementalErisPai                        |-> dailyIncrementalErisPai.value,
         erisPai                                        |-> erisPai.value,
         fedFundsRate                                   |-> fedFundsRate.value,
         minPriceIncrementOptional                      |-> minPriceIncrementOptional.value,
         fixedPayment                                   |-> fixedPayment.value,
         floatingPayment                                |-> floatingPayment.value,
         nextFixedPaymentDate                           |-> nextFixedPaymentDate.value,
         nextFixedPaymentAmount                         |-> nextFixedPaymentAmount.value,
         nextFloatingPaymentAmount                      |-> nextFloatingPaymentAmount.value,
         tradingReferenceDate                           |-> tradingReferenceDate.value,
         previousErisPai                                |-> previousErisPai.value,
         fedFundsDate                                   |-> fedFundsDate.value,
         accrualDays                                    |-> accrualDays.value,
         nominal                                        |-> nominal.value,
         legCreditRating                                |-> legCreditRating.value,
         legContractMultiplier                          |-> legContractMultiplier.value,
         nextFloatingPaymentDate                        |-> nextFloatingPaymentDate.value,
         pv01                                           |-> pv01.value,
         dv01                                           |-> dv01.value,
         settlementNpv                                  |-> settlementNpv.value,
         finalSettlementFuturesPrice                    |-> finalSettlementFuturesPrice.value,
         securityDescription                            |-> securityDescription.value,
         erisReferenceDataSecurityAltIdGroups           |-> erisReferenceDataSecurityAltIdGroups.value,
         incrementalRefreshErisRelatedInstrumentsGroups |-> incrementalRefreshErisRelatedInstrumentsGroups.value,
         eventsGroups                                   |-> eventsGroups.value ], eventsGroups.rest)

ZeroErisReferenceDataGroup ==
    [ mdUpdateActionChar                             |-> [i \in 1 .. 1 |-> 0],
      mdEntryType                                    |-> [i \in 1 .. 1 |-> 0],
      rptSeq                                         |-> [i \in 1 .. 4 |-> 0],
      mdEntryPxDecimalOptional                       |-> ZeroMdEntryPxDecimalOptional,
      openCloseSettlFlag                             |-> [i \in 1 .. 1 |-> 0],
      settlPriceType                                 |-> [i \in 1 .. 1 |-> 0],
      calFutPxOptional                               |-> ZeroCalFutPxOptional,
      referenceId50                                  |-> [i \in 1 .. 50 |-> 0],
      mdEntrySizeOptional                            |-> [i \in 1 .. 8 |-> 0],
      symbol                                         |-> [i \in 1 .. 50 |-> 0],
      securityGroup26                                |-> [i \in 1 .. 26 |-> 0],
      productOptional                                |-> [i \in 1 .. 1 |-> 0],
      securityType                                   |-> [i \in 1 .. 9 |-> 0],
      securityExchange                               |-> [i \in 1 .. 4 |-> 0],
      maturityDate                                   |-> [i \in 1 .. 2 |-> 0],
      couponRateOptional                             |-> ZeroCouponRateOptional,
      tradeDate                                      |-> [i \in 1 .. 2 |-> 0],
      fairCouponPct                                  |-> ZeroFairCouponPct,
      legPurchaseRate                                |-> ZeroLegPurchaseRate,
      fixedNpv                                       |-> ZeroFixedNpv,
      floatNpv                                       |-> ZeroFloatNpv,
      npv                                            |-> ZeroNpv,
      accruedCoupons                                 |-> ZeroAccruedCoupons,
      dailyIncrementalErisPai                        |-> ZeroDailyIncrementalErisPai,
      erisPai                                        |-> ZeroErisPai,
      fedFundsRate                                   |-> ZeroFedFundsRate,
      minPriceIncrementOptional                      |-> ZeroMinPriceIncrementOptional,
      fixedPayment                                   |-> ZeroFixedPayment,
      floatingPayment                                |-> ZeroFloatingPayment,
      nextFixedPaymentDate                           |-> [i \in 1 .. 2 |-> 0],
      nextFixedPaymentAmount                         |-> ZeroNextFixedPaymentAmount,
      nextFloatingPaymentAmount                      |-> ZeroNextFloatingPaymentAmount,
      tradingReferenceDate                           |-> [i \in 1 .. 2 |-> 0],
      previousErisPai                                |-> ZeroPreviousErisPai,
      fedFundsDate                                   |-> [i \in 1 .. 2 |-> 0],
      accrualDays                                    |-> [i \in 1 .. 4 |-> 0],
      nominal                                        |-> [i \in 1 .. 8 |-> 0],
      legCreditRating                                |-> [i \in 1 .. 6 |-> 0],
      legContractMultiplier                          |-> ZeroLegContractMultiplier,
      nextFloatingPaymentDate                        |-> [i \in 1 .. 2 |-> 0],
      pv01                                           |-> ZeroPv01,
      dv01                                           |-> ZeroDv01,
      settlementNpv                                  |-> ZeroSettlementNpv,
      finalSettlementFuturesPrice                    |-> ZeroFinalSettlementFuturesPrice,
      securityDescription                            |-> [i \in 1 .. 30 |-> 0],
      erisReferenceDataSecurityAltIdGroups           |-> ZeroErisReferenceDataSecurityAltIdGroups,
      incrementalRefreshErisRelatedInstrumentsGroups |-> ZeroIncrementalRefreshErisRelatedInstrumentsGroups,
      eventsGroups                                   |-> ZeroEventsGroups ]

(* Eris Reference Data Group at zero, then each field in turn at the values it is checked at *)
CheckedErisReferenceDataGroup ==
    { ZeroErisReferenceDataGroup }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.mdUpdateActionChar = one] : one \in Sample(1) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.mdEntryPxDecimalOptional = one] : one \in CheckedMdEntryPxDecimalOptional }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.settlPriceType = one] : one \in Sample(1) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.calFutPxOptional = one] : one \in CheckedCalFutPxOptional }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.referenceId50 = one] : one \in Sample(50) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.securityGroup26 = one] : one \in Sample(26) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.productOptional = one] : one \in Sample(1) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.securityType = one] : one \in Sample(9) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.couponRateOptional = one] : one \in CheckedCouponRateOptional }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.fairCouponPct = one] : one \in CheckedFairCouponPct }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.legPurchaseRate = one] : one \in CheckedLegPurchaseRate }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.fixedNpv = one] : one \in CheckedFixedNpv }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.floatNpv = one] : one \in CheckedFloatNpv }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.npv = one] : one \in CheckedNpv }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.accruedCoupons = one] : one \in CheckedAccruedCoupons }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.dailyIncrementalErisPai = one] : one \in CheckedDailyIncrementalErisPai }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.erisPai = one] : one \in CheckedErisPai }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.fedFundsRate = one] : one \in CheckedFedFundsRate }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.minPriceIncrementOptional = one] : one \in CheckedMinPriceIncrementOptional }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.fixedPayment = one] : one \in CheckedFixedPayment }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.floatingPayment = one] : one \in CheckedFloatingPayment }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.nextFixedPaymentDate = one] : one \in Sample(2) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.nextFixedPaymentAmount = one] : one \in CheckedNextFixedPaymentAmount }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.nextFloatingPaymentAmount = one] : one \in CheckedNextFloatingPaymentAmount }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.tradingReferenceDate = one] : one \in Sample(2) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.previousErisPai = one] : one \in CheckedPreviousErisPai }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.fedFundsDate = one] : one \in Sample(2) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.accrualDays = one] : one \in Sample(4) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.nominal = one] : one \in Sample(8) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.legCreditRating = one] : one \in Sample(6) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.legContractMultiplier = one] : one \in CheckedLegContractMultiplier }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.nextFloatingPaymentDate = one] : one \in Sample(2) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.pv01 = one] : one \in CheckedPv01 }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.dv01 = one] : one \in CheckedDv01 }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.settlementNpv = one] : one \in CheckedSettlementNpv }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.finalSettlementFuturesPrice = one] : one \in CheckedFinalSettlementFuturesPrice }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.securityDescription = one] : one \in Sample(30) }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.erisReferenceDataSecurityAltIdGroups = one] : one \in CheckedErisReferenceDataSecurityAltIdGroups }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.incrementalRefreshErisRelatedInstrumentsGroups = one] : one \in CheckedIncrementalRefreshErisRelatedInstrumentsGroups }
        \cup { [ZeroErisReferenceDataGroup EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups }

(* A run of Eris Reference Data Group, written one after another *)
RECURSIVE EncodeErisReferenceDataGroupList(_)
EncodeErisReferenceDataGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisReferenceDataGroup(Head(messages)) \o EncodeErisReferenceDataGroupList(Tail(messages))

(* As many Eris Reference Data Group as the field that counts them says *)
RECURSIVE ReadErisReferenceDataGroupList(_, _)
ReadErisReferenceDataGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisReferenceDataGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisReferenceDataGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Reference Data Group of each kind, for the lists that carry them *)
OneErisReferenceDataGroup == { ZeroErisReferenceDataGroup }

(***************************************************************************)
(* Eris Reference Data Groups                                              *)
(***************************************************************************)

ErisReferenceDataGroups ==
    [ blockLength            : Sample(2),
      erisReferenceDataGroup : SampleLists(OneErisReferenceDataGroup) ]

EncodeErisReferenceDataGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisReferenceDataGroup), 1)
        \o EncodeErisReferenceDataGroupList(message.erisReferenceDataGroup)

DecodeErisReferenceDataGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisReferenceDataGroup == ReadErisReferenceDataGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~erisReferenceDataGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         erisReferenceDataGroup |-> erisReferenceDataGroup.value ], erisReferenceDataGroup.rest)

ZeroErisReferenceDataGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      erisReferenceDataGroup |-> << >> ]

(* Eris Reference Data Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisReferenceDataGroups ==
    { ZeroErisReferenceDataGroups }
        \cup { [ZeroErisReferenceDataGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisReferenceDataGroups EXCEPT !.erisReferenceDataGroup = one] : one \in SampleLists(OneErisReferenceDataGroup) }

(***************************************************************************)
(* Md Incremental Refresh Eris Reference Data And Daily Statistics         *)
(***************************************************************************)

MdIncrementalRefreshErisReferenceDataAndDailyStatistics ==
    [ transactTime               : Sample(8),
      matchEventIndicator        : Sample(1),
      batchTotalMessagesOptional : Sample(2),
      erisReferenceDataGroups    : ErisReferenceDataGroups ]

EncodeMdIncrementalRefreshErisReferenceDataAndDailyStatistics(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.batchTotalMessagesOptional
        \o EncodeErisReferenceDataGroups(message.erisReferenceDataGroups)

DecodeMdIncrementalRefreshErisReferenceDataAndDailyStatistics(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessagesOptional == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessagesOptional.ok THEN Fail ELSE
    LET erisReferenceDataGroups == DecodeErisReferenceDataGroups(batchTotalMessagesOptional.rest) IN IF ~erisReferenceDataGroups.ok THEN Fail ELSE
    Ok([ transactTime               |-> transactTime.value,
         matchEventIndicator        |-> matchEventIndicator.value,
         batchTotalMessagesOptional |-> batchTotalMessagesOptional.value,
         erisReferenceDataGroups    |-> erisReferenceDataGroups.value ], erisReferenceDataGroups.rest)

ZeroMdIncrementalRefreshErisReferenceDataAndDailyStatistics ==
    [ transactTime               |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator        |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessagesOptional |-> [i \in 1 .. 2 |-> 0],
      erisReferenceDataGroups    |-> ZeroErisReferenceDataGroups ]

(* Md Incremental Refresh Eris Reference Data And Daily Statistics at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshErisReferenceDataAndDailyStatistics ==
    { ZeroMdIncrementalRefreshErisReferenceDataAndDailyStatistics }
        \cup { [ZeroMdIncrementalRefreshErisReferenceDataAndDailyStatistics EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshErisReferenceDataAndDailyStatistics EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshErisReferenceDataAndDailyStatistics EXCEPT !.batchTotalMessagesOptional = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshErisReferenceDataAndDailyStatistics EXCEPT !.erisReferenceDataGroups = one] : one \in CheckedErisReferenceDataGroups }

(***************************************************************************)
(* News Indices Related Sym Group: 50 bytes                                *)
(***************************************************************************)

NewsIndicesRelatedSymGroup ==
    [ symbol : Sample(50) ]

EncodeNewsIndicesRelatedSymGroup(message) ==
    message.symbol

DecodeNewsIndicesRelatedSymGroup(bytes) ==
    LET symbol == ReadBytes(bytes, 50) IN IF ~symbol.ok THEN Fail ELSE
    Ok([ symbol |-> symbol.value ], symbol.rest)

ZeroNewsIndicesRelatedSymGroup ==
    [ symbol |-> [i \in 1 .. 50 |-> 0] ]

(* News Indices Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedNewsIndicesRelatedSymGroup ==
    { ZeroNewsIndicesRelatedSymGroup }
        \cup { [ZeroNewsIndicesRelatedSymGroup EXCEPT !.symbol = one] : one \in Sample(50) }

(* A run of News Indices Related Sym Group, written one after another *)
RECURSIVE EncodeNewsIndicesRelatedSymGroupList(_)
EncodeNewsIndicesRelatedSymGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeNewsIndicesRelatedSymGroup(Head(messages)) \o EncodeNewsIndicesRelatedSymGroupList(Tail(messages))

(* As many News Indices Related Sym Group as the field that counts them says *)
RECURSIVE ReadNewsIndicesRelatedSymGroupList(_, _)
ReadNewsIndicesRelatedSymGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeNewsIndicesRelatedSymGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadNewsIndicesRelatedSymGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One News Indices Related Sym Group of each kind, for the lists that carry them *)
OneNewsIndicesRelatedSymGroup == { ZeroNewsIndicesRelatedSymGroup }

(***************************************************************************)
(* News Indices Related Sym Groups                                         *)
(***************************************************************************)

NewsIndicesRelatedSymGroups ==
    [ blockLength                : Sample(2),
      newsIndicesRelatedSymGroup : SampleLists(OneNewsIndicesRelatedSymGroup) ]

EncodeNewsIndicesRelatedSymGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.newsIndicesRelatedSymGroup), 1)
        \o EncodeNewsIndicesRelatedSymGroupList(message.newsIndicesRelatedSymGroup)

DecodeNewsIndicesRelatedSymGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET newsIndicesRelatedSymGroup == ReadNewsIndicesRelatedSymGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~newsIndicesRelatedSymGroup.ok THEN Fail ELSE
    Ok([ blockLength                |-> blockLength.value,
         newsIndicesRelatedSymGroup |-> newsIndicesRelatedSymGroup.value ], newsIndicesRelatedSymGroup.rest)

ZeroNewsIndicesRelatedSymGroups ==
    [ blockLength                |-> [i \in 1 .. 2 |-> 0],
      newsIndicesRelatedSymGroup |-> << >> ]

(* News Indices Related Sym Groups at zero, then each field in turn at the values it is checked at *)
CheckedNewsIndicesRelatedSymGroups ==
    { ZeroNewsIndicesRelatedSymGroups }
        \cup { [ZeroNewsIndicesRelatedSymGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroNewsIndicesRelatedSymGroups EXCEPT !.newsIndicesRelatedSymGroup = one] : one \in SampleLists(OneNewsIndicesRelatedSymGroup) }

(***************************************************************************)
(* Lines Of Text Group: 500 bytes                                          *)
(***************************************************************************)

LinesOfTextGroup ==
    [ text500 : Sample(500) ]

EncodeLinesOfTextGroup(message) ==
    message.text500

DecodeLinesOfTextGroup(bytes) ==
    LET text500 == ReadBytes(bytes, 500) IN IF ~text500.ok THEN Fail ELSE
    Ok([ text500 |-> text500.value ], text500.rest)

ZeroLinesOfTextGroup ==
    [ text500 |-> [i \in 1 .. 500 |-> 0] ]

(* Lines Of Text Group at zero, then each field in turn at the values it is checked at *)
CheckedLinesOfTextGroup ==
    { ZeroLinesOfTextGroup }
        \cup { [ZeroLinesOfTextGroup EXCEPT !.text500 = one] : one \in Sample(500) }

(* A run of Lines Of Text Group, written one after another *)
RECURSIVE EncodeLinesOfTextGroupList(_)
EncodeLinesOfTextGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLinesOfTextGroup(Head(messages)) \o EncodeLinesOfTextGroupList(Tail(messages))

(* As many Lines Of Text Group as the field that counts them says *)
RECURSIVE ReadLinesOfTextGroupList(_, _)
ReadLinesOfTextGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLinesOfTextGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLinesOfTextGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Lines Of Text Group of each kind, for the lists that carry them *)
OneLinesOfTextGroup == { ZeroLinesOfTextGroup }

(***************************************************************************)
(* Lines Of Text Groups                                                    *)
(***************************************************************************)

LinesOfTextGroups ==
    [ blockLength      : Sample(2),
      linesOfTextGroup : SampleLists(OneLinesOfTextGroup) ]

EncodeLinesOfTextGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.linesOfTextGroup), 1)
        \o EncodeLinesOfTextGroupList(message.linesOfTextGroup)

DecodeLinesOfTextGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET linesOfTextGroup == ReadLinesOfTextGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~linesOfTextGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         linesOfTextGroup |-> linesOfTextGroup.value ], linesOfTextGroup.rest)

ZeroLinesOfTextGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      linesOfTextGroup |-> << >> ]

(* Lines Of Text Groups at zero, then each field in turn at the values it is checked at *)
CheckedLinesOfTextGroups ==
    { ZeroLinesOfTextGroups }
        \cup { [ZeroLinesOfTextGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroLinesOfTextGroups EXCEPT !.linesOfTextGroup = one] : one \in SampleLists(OneLinesOfTextGroup) }

(***************************************************************************)
(* Md News Indices                                                         *)
(***************************************************************************)

MdNewsIndices ==
    [ headline                    : Sample(50),
      origTime                    : Sample(8),
      mdFeedType                  : Sample(2),
      newsIndicesRelatedSymGroups : NewsIndicesRelatedSymGroups,
      linesOfTextGroups           : LinesOfTextGroups ]

EncodeMdNewsIndices(message) ==
    message.headline
        \o message.origTime
        \o message.mdFeedType
        \o EncodeNewsIndicesRelatedSymGroups(message.newsIndicesRelatedSymGroups)
        \o EncodeLinesOfTextGroups(message.linesOfTextGroups)

DecodeMdNewsIndices(bytes) ==
    LET headline == ReadBytes(bytes, 50) IN IF ~headline.ok THEN Fail ELSE
    LET origTime == ReadBytes(headline.rest, 8) IN IF ~origTime.ok THEN Fail ELSE
    LET mdFeedType == ReadBytes(origTime.rest, 2) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET newsIndicesRelatedSymGroups == DecodeNewsIndicesRelatedSymGroups(mdFeedType.rest) IN IF ~newsIndicesRelatedSymGroups.ok THEN Fail ELSE
    LET linesOfTextGroups == DecodeLinesOfTextGroups(newsIndicesRelatedSymGroups.rest) IN IF ~linesOfTextGroups.ok THEN Fail ELSE
    Ok([ headline                    |-> headline.value,
         origTime                    |-> origTime.value,
         mdFeedType                  |-> mdFeedType.value,
         newsIndicesRelatedSymGroups |-> newsIndicesRelatedSymGroups.value,
         linesOfTextGroups           |-> linesOfTextGroups.value ], linesOfTextGroups.rest)

ZeroMdNewsIndices ==
    [ headline                    |-> [i \in 1 .. 50 |-> 0],
      origTime                    |-> [i \in 1 .. 8 |-> 0],
      mdFeedType                  |-> [i \in 1 .. 2 |-> 0],
      newsIndicesRelatedSymGroups |-> ZeroNewsIndicesRelatedSymGroups,
      linesOfTextGroups           |-> ZeroLinesOfTextGroups ]

(* Md News Indices at zero, then each field in turn at the values it is checked at *)
CheckedMdNewsIndices ==
    { ZeroMdNewsIndices }
        \cup { [ZeroMdNewsIndices EXCEPT !.headline = one] : one \in Sample(50) }
        \cup { [ZeroMdNewsIndices EXCEPT !.origTime = one] : one \in Sample(8) }
        \cup { [ZeroMdNewsIndices EXCEPT !.mdFeedType = one] : one \in Sample(2) }
        \cup { [ZeroMdNewsIndices EXCEPT !.newsIndicesRelatedSymGroups = one] : one \in CheckedNewsIndicesRelatedSymGroups }
        \cup { [ZeroMdNewsIndices EXCEPT !.linesOfTextGroups = one] : one \in CheckedLinesOfTextGroups }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear ==
    { ZeroMaturityMonthYear }
        \cup { [ZeroMaturityMonthYear EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Underlying Maturity Month Year: 5 bytes                                 *)
(***************************************************************************)

UnderlyingMaturityMonthYear ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeUnderlyingMaturityMonthYear(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeUnderlyingMaturityMonthYear(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroUnderlyingMaturityMonthYear ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingMaturityMonthYear ==
    { ZeroUnderlyingMaturityMonthYear }
        \cup { [ZeroUnderlyingMaturityMonthYear EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingMaturityMonthYear EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Block Underlyings Group: 68 bytes                                       *)
(***************************************************************************)

BlockUnderlyingsGroup ==
    [ underlyingSymbol            : Sample(50),
      underlyingMaturityMonthYear : UnderlyingMaturityMonthYear,
      underlyingSecurityType      : Sample(9),
      underlyingSecurityExchange  : Sample(4) ]

EncodeBlockUnderlyingsGroup(message) ==
    message.underlyingSymbol
        \o EncodeUnderlyingMaturityMonthYear(message.underlyingMaturityMonthYear)
        \o message.underlyingSecurityType
        \o message.underlyingSecurityExchange

DecodeBlockUnderlyingsGroup(bytes) ==
    LET underlyingSymbol == ReadBytes(bytes, 50) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingMaturityMonthYear == DecodeUnderlyingMaturityMonthYear(underlyingSymbol.rest) IN IF ~underlyingMaturityMonthYear.ok THEN Fail ELSE
    LET underlyingSecurityType == ReadBytes(underlyingMaturityMonthYear.rest, 9) IN IF ~underlyingSecurityType.ok THEN Fail ELSE
    LET underlyingSecurityExchange == ReadBytes(underlyingSecurityType.rest, 4) IN IF ~underlyingSecurityExchange.ok THEN Fail ELSE
    Ok([ underlyingSymbol            |-> underlyingSymbol.value,
         underlyingMaturityMonthYear |-> underlyingMaturityMonthYear.value,
         underlyingSecurityType      |-> underlyingSecurityType.value,
         underlyingSecurityExchange  |-> underlyingSecurityExchange.value ], underlyingSecurityExchange.rest)

ZeroBlockUnderlyingsGroup ==
    [ underlyingSymbol            |-> [i \in 1 .. 50 |-> 0],
      underlyingMaturityMonthYear |-> ZeroUnderlyingMaturityMonthYear,
      underlyingSecurityType      |-> [i \in 1 .. 9 |-> 0],
      underlyingSecurityExchange  |-> [i \in 1 .. 4 |-> 0] ]

(* Block Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroup ==
    { ZeroBlockUnderlyingsGroup }
        \cup { [ZeroBlockUnderlyingsGroup EXCEPT !.underlyingSymbol = one] : one \in Sample(50) }
        \cup { [ZeroBlockUnderlyingsGroup EXCEPT !.underlyingMaturityMonthYear = one] : one \in CheckedUnderlyingMaturityMonthYear }
        \cup { [ZeroBlockUnderlyingsGroup EXCEPT !.underlyingSecurityType = one] : one \in Sample(9) }
        \cup { [ZeroBlockUnderlyingsGroup EXCEPT !.underlyingSecurityExchange = one] : one \in Sample(4) }

(* A run of Block Underlyings Group, written one after another *)
RECURSIVE EncodeBlockUnderlyingsGroupList(_)
EncodeBlockUnderlyingsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBlockUnderlyingsGroup(Head(messages)) \o EncodeBlockUnderlyingsGroupList(Tail(messages))

(* As many Block Underlyings Group as the field that counts them says *)
RECURSIVE ReadBlockUnderlyingsGroupList(_, _)
ReadBlockUnderlyingsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBlockUnderlyingsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBlockUnderlyingsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Block Underlyings Group of each kind, for the lists that carry them *)
OneBlockUnderlyingsGroup == { ZeroBlockUnderlyingsGroup }

(***************************************************************************)
(* Block Underlyings Groups                                                *)
(***************************************************************************)

BlockUnderlyingsGroups ==
    [ blockLength           : Sample(2),
      blockUnderlyingsGroup : SampleLists(OneBlockUnderlyingsGroup) ]

EncodeBlockUnderlyingsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.blockUnderlyingsGroup), 1)
        \o EncodeBlockUnderlyingsGroupList(message.blockUnderlyingsGroup)

DecodeBlockUnderlyingsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET blockUnderlyingsGroup == ReadBlockUnderlyingsGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~blockUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         blockUnderlyingsGroup |-> blockUnderlyingsGroup.value ], blockUnderlyingsGroup.rest)

ZeroBlockUnderlyingsGroups ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      blockUnderlyingsGroup |-> << >> ]

(* Block Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroups ==
    { ZeroBlockUnderlyingsGroups }
        \cup { [ZeroBlockUnderlyingsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBlockUnderlyingsGroups EXCEPT !.blockUnderlyingsGroup = one] : one \in SampleLists(OneBlockUnderlyingsGroup) }

(***************************************************************************)
(* Trade Blocks Party Ids Group: 52 bytes                                  *)
(***************************************************************************)

TradeBlocksPartyIdsGroup ==
    [ partyId   : Sample(50),
      partyRole : Sample(2) ]

EncodeTradeBlocksPartyIdsGroup(message) ==
    message.partyId
        \o message.partyRole

DecodeTradeBlocksPartyIdsGroup(bytes) ==
    LET partyId == ReadBytes(bytes, 50) IN IF ~partyId.ok THEN Fail ELSE
    LET partyRole == ReadBytes(partyId.rest, 2) IN IF ~partyRole.ok THEN Fail ELSE
    Ok([ partyId   |-> partyId.value,
         partyRole |-> partyRole.value ], partyRole.rest)

ZeroTradeBlocksPartyIdsGroup ==
    [ partyId   |-> [i \in 1 .. 50 |-> 0],
      partyRole |-> [i \in 1 .. 2 |-> 0] ]

(* Trade Blocks Party Ids Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksPartyIdsGroup ==
    { ZeroTradeBlocksPartyIdsGroup }
        \cup { [ZeroTradeBlocksPartyIdsGroup EXCEPT !.partyId = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksPartyIdsGroup EXCEPT !.partyRole = one] : one \in Sample(2) }

(* A run of Trade Blocks Party Ids Group, written one after another *)
RECURSIVE EncodeTradeBlocksPartyIdsGroupList(_)
EncodeTradeBlocksPartyIdsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksPartyIdsGroup(Head(messages)) \o EncodeTradeBlocksPartyIdsGroupList(Tail(messages))

(* As many Trade Blocks Party Ids Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksPartyIdsGroupList(_, _)
ReadTradeBlocksPartyIdsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksPartyIdsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksPartyIdsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Party Ids Group of each kind, for the lists that carry them *)
OneTradeBlocksPartyIdsGroup == { ZeroTradeBlocksPartyIdsGroup }

(***************************************************************************)
(* Trade Blocks Party Ids Groups                                           *)
(***************************************************************************)

TradeBlocksPartyIdsGroups ==
    [ blockLength              : Sample(2),
      tradeBlocksPartyIdsGroup : SampleLists(OneTradeBlocksPartyIdsGroup) ]

EncodeTradeBlocksPartyIdsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksPartyIdsGroup), 1)
        \o EncodeTradeBlocksPartyIdsGroupList(message.tradeBlocksPartyIdsGroup)

DecodeTradeBlocksPartyIdsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksPartyIdsGroup == ReadTradeBlocksPartyIdsGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksPartyIdsGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         tradeBlocksPartyIdsGroup |-> tradeBlocksPartyIdsGroup.value ], tradeBlocksPartyIdsGroup.rest)

ZeroTradeBlocksPartyIdsGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksPartyIdsGroup |-> << >> ]

(* Trade Blocks Party Ids Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksPartyIdsGroups ==
    { ZeroTradeBlocksPartyIdsGroups }
        \cup { [ZeroTradeBlocksPartyIdsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksPartyIdsGroups EXCEPT !.tradeBlocksPartyIdsGroup = one] : one \in SampleLists(OneTradeBlocksPartyIdsGroup) }

(***************************************************************************)
(* Leg Maturity Month Year: 5 bytes                                        *)
(***************************************************************************)

LegMaturityMonthYear ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeLegMaturityMonthYear(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeLegMaturityMonthYear(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroLegMaturityMonthYear ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedLegMaturityMonthYear ==
    { ZeroLegMaturityMonthYear }
        \cup { [ZeroLegMaturityMonthYear EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroLegMaturityMonthYear EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroLegMaturityMonthYear EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroLegMaturityMonthYear EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Blocks Original Legs Group: 135 bytes                             *)
(***************************************************************************)

TradeBlocksOriginalLegsGroup ==
    [ legSymbol                : Sample(50),
      legSecurityId            : Sample(8),
      legSecurityGroup         : Sample(12),
      legId                    : Sample(17),
      legSecurityType          : Sample(9),
      legMaturityMonthYear     : LegMaturityMonthYear,
      legMaturityDate          : Sample(2),
      legStrikePrice           : Sample(8),
      legUnitOfMeasure         : Sample(5),
      legUnitOfMeasureQty      : Sample(8),
      legSecurityExchange      : Sample(4),
      legRatioQty              : Sample(2),
      legSide                  : Sample(1),
      legPutOrCall             : Sample(1),
      legUnitOfMeasureCurrency : Sample(3) ]

EncodeTradeBlocksOriginalLegsGroup(message) ==
    message.legSymbol
        \o message.legSecurityId
        \o message.legSecurityGroup
        \o message.legId
        \o message.legSecurityType
        \o EncodeLegMaturityMonthYear(message.legMaturityMonthYear)
        \o message.legMaturityDate
        \o message.legStrikePrice
        \o message.legUnitOfMeasure
        \o message.legUnitOfMeasureQty
        \o message.legSecurityExchange
        \o message.legRatioQty
        \o message.legSide
        \o message.legPutOrCall
        \o message.legUnitOfMeasureCurrency

DecodeTradeBlocksOriginalLegsGroup(bytes) ==
    LET legSymbol == ReadBytes(bytes, 50) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legSymbol.rest, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legSecurityGroup == ReadBytes(legSecurityId.rest, 12) IN IF ~legSecurityGroup.ok THEN Fail ELSE
    LET legId == ReadBytes(legSecurityGroup.rest, 17) IN IF ~legId.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legId.rest, 9) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legMaturityMonthYear == DecodeLegMaturityMonthYear(legSecurityType.rest) IN IF ~legMaturityMonthYear.ok THEN Fail ELSE
    LET legMaturityDate == ReadBytes(legMaturityMonthYear.rest, 2) IN IF ~legMaturityDate.ok THEN Fail ELSE
    LET legStrikePrice == ReadBytes(legMaturityDate.rest, 8) IN IF ~legStrikePrice.ok THEN Fail ELSE
    LET legUnitOfMeasure == ReadBytes(legStrikePrice.rest, 5) IN IF ~legUnitOfMeasure.ok THEN Fail ELSE
    LET legUnitOfMeasureQty == ReadBytes(legUnitOfMeasure.rest, 8) IN IF ~legUnitOfMeasureQty.ok THEN Fail ELSE
    LET legSecurityExchange == ReadBytes(legUnitOfMeasureQty.rest, 4) IN IF ~legSecurityExchange.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSecurityExchange.rest, 2) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(legRatioQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legPutOrCall == ReadBytes(legSide.rest, 1) IN IF ~legPutOrCall.ok THEN Fail ELSE
    LET legUnitOfMeasureCurrency == ReadBytes(legPutOrCall.rest, 3) IN IF ~legUnitOfMeasureCurrency.ok THEN Fail ELSE
    Ok([ legSymbol                |-> legSymbol.value,
         legSecurityId            |-> legSecurityId.value,
         legSecurityGroup         |-> legSecurityGroup.value,
         legId                    |-> legId.value,
         legSecurityType          |-> legSecurityType.value,
         legMaturityMonthYear     |-> legMaturityMonthYear.value,
         legMaturityDate          |-> legMaturityDate.value,
         legStrikePrice           |-> legStrikePrice.value,
         legUnitOfMeasure         |-> legUnitOfMeasure.value,
         legUnitOfMeasureQty      |-> legUnitOfMeasureQty.value,
         legSecurityExchange      |-> legSecurityExchange.value,
         legRatioQty              |-> legRatioQty.value,
         legSide                  |-> legSide.value,
         legPutOrCall             |-> legPutOrCall.value,
         legUnitOfMeasureCurrency |-> legUnitOfMeasureCurrency.value ], legUnitOfMeasureCurrency.rest)

ZeroTradeBlocksOriginalLegsGroup ==
    [ legSymbol                |-> [i \in 1 .. 50 |-> 0],
      legSecurityId            |-> [i \in 1 .. 8 |-> 0],
      legSecurityGroup         |-> [i \in 1 .. 12 |-> 0],
      legId                    |-> [i \in 1 .. 17 |-> 0],
      legSecurityType          |-> [i \in 1 .. 9 |-> 0],
      legMaturityMonthYear     |-> ZeroLegMaturityMonthYear,
      legMaturityDate          |-> [i \in 1 .. 2 |-> 0],
      legStrikePrice           |-> [i \in 1 .. 8 |-> 0],
      legUnitOfMeasure         |-> [i \in 1 .. 5 |-> 0],
      legUnitOfMeasureQty      |-> [i \in 1 .. 8 |-> 0],
      legSecurityExchange      |-> [i \in 1 .. 4 |-> 0],
      legRatioQty              |-> [i \in 1 .. 2 |-> 0],
      legSide                  |-> [i \in 1 .. 1 |-> 0],
      legPutOrCall             |-> [i \in 1 .. 1 |-> 0],
      legUnitOfMeasureCurrency |-> [i \in 1 .. 3 |-> 0] ]

(* Trade Blocks Original Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksOriginalLegsGroup ==
    { ZeroTradeBlocksOriginalLegsGroup }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legSymbol = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legSecurityGroup = one] : one \in Sample(12) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legId = one] : one \in Sample(17) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legSecurityType = one] : one \in Sample(9) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legMaturityMonthYear = one] : one \in CheckedLegMaturityMonthYear }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legMaturityDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legStrikePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legUnitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legUnitOfMeasureQty = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legSecurityExchange = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legRatioQty = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legPutOrCall = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup EXCEPT !.legUnitOfMeasureCurrency = one] : one \in Sample(3) }

(* A run of Trade Blocks Original Legs Group, written one after another *)
RECURSIVE EncodeTradeBlocksOriginalLegsGroupList(_)
EncodeTradeBlocksOriginalLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksOriginalLegsGroup(Head(messages)) \o EncodeTradeBlocksOriginalLegsGroupList(Tail(messages))

(* As many Trade Blocks Original Legs Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksOriginalLegsGroupList(_, _)
ReadTradeBlocksOriginalLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksOriginalLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksOriginalLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Original Legs Group of each kind, for the lists that carry them *)
OneTradeBlocksOriginalLegsGroup == { ZeroTradeBlocksOriginalLegsGroup }

(***************************************************************************)
(* Trade Blocks Original Legs Groups                                       *)
(***************************************************************************)

TradeBlocksOriginalLegsGroups ==
    [ blockLength                  : Sample(2),
      tradeBlocksOriginalLegsGroup : SampleLists(OneTradeBlocksOriginalLegsGroup) ]

EncodeTradeBlocksOriginalLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksOriginalLegsGroup), 1)
        \o EncodeTradeBlocksOriginalLegsGroupList(message.tradeBlocksOriginalLegsGroup)

DecodeTradeBlocksOriginalLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksOriginalLegsGroup == ReadTradeBlocksOriginalLegsGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksOriginalLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength                  |-> blockLength.value,
         tradeBlocksOriginalLegsGroup |-> tradeBlocksOriginalLegsGroup.value ], tradeBlocksOriginalLegsGroup.rest)

ZeroTradeBlocksOriginalLegsGroups ==
    [ blockLength                  |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksOriginalLegsGroup |-> << >> ]

(* Trade Blocks Original Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksOriginalLegsGroups ==
    { ZeroTradeBlocksOriginalLegsGroups }
        \cup { [ZeroTradeBlocksOriginalLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalLegsGroups EXCEPT !.tradeBlocksOriginalLegsGroup = one] : one \in SampleLists(OneTradeBlocksOriginalLegsGroup) }

(***************************************************************************)
(* Trade Blocks Original Group                                             *)
(***************************************************************************)

TradeBlocksOriginalGroup ==
    [ mdUpdateAction                : Sample(1),
      securityId                    : Sample(8),
      rptSeq                        : Sample(4),
      mdEntryPxOptional             : Sample(8),
      mdEntrySizeOptional           : Sample(8),
      numberOfOrders                : Sample(4),
      tradeId                       : Sample(4),
      aggressorSide                 : Sample(1),
      symbol                        : Sample(50),
      securityGroup12               : Sample(12),
      securityType                  : Sample(9),
      securitySubType               : Sample(2),
      maturityMonthYear             : MaturityMonthYear,
      securityExchange4             : Sample(4),
      maturityDate                  : Sample(2),
      unitOfMeasure                 : Sample(5),
      unitOfMeasureCurrency3        : Sample(3),
      unitOfMeasureQtyOptional      : Sample(8),
      couponRate                    : Sample(4),
      priceType                     : Sample(2),
      trdType                       : Sample(1),
      mdEntryId                     : Sample(26),
      putOrCall                     : Sample(1),
      strikePrice                   : Sample(8),
      restructuringType             : Sample(2),
      seniority                     : Sample(2),
      referenceId100                : Sample(100),
      strategyLinkId                : Sample(26),
      legRefId                      : Sample(17),
      blockUnderlyingsGroups        : BlockUnderlyingsGroups,
      tradeBlocksPartyIdsGroups     : TradeBlocksPartyIdsGroups,
      tradeBlocksOriginalLegsGroups : TradeBlocksOriginalLegsGroups ]

EncodeTradeBlocksOriginalGroup(message) ==
    message.mdUpdateAction
        \o message.securityId
        \o message.rptSeq
        \o message.mdEntryPxOptional
        \o message.mdEntrySizeOptional
        \o message.numberOfOrders
        \o message.tradeId
        \o message.aggressorSide
        \o message.symbol
        \o message.securityGroup12
        \o message.securityType
        \o message.securitySubType
        \o EncodeMaturityMonthYear(message.maturityMonthYear)
        \o message.securityExchange4
        \o message.maturityDate
        \o message.unitOfMeasure
        \o message.unitOfMeasureCurrency3
        \o message.unitOfMeasureQtyOptional
        \o message.couponRate
        \o message.priceType
        \o message.trdType
        \o message.mdEntryId
        \o message.putOrCall
        \o message.strikePrice
        \o message.restructuringType
        \o message.seniority
        \o message.referenceId100
        \o message.strategyLinkId
        \o message.legRefId
        \o EncodeBlockUnderlyingsGroups(message.blockUnderlyingsGroups)
        \o EncodeTradeBlocksPartyIdsGroups(message.tradeBlocksPartyIdsGroups)
        \o EncodeTradeBlocksOriginalLegsGroups(message.tradeBlocksOriginalLegsGroups)

DecodeTradeBlocksOriginalGroup(bytes) ==
    LET mdUpdateAction == ReadBytes(bytes, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdUpdateAction.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPxOptional == ReadBytes(rptSeq.rest, 8) IN IF ~mdEntryPxOptional.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPxOptional.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(mdEntrySizeOptional.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET tradeId == ReadBytes(numberOfOrders.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(tradeId.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET symbol == ReadBytes(aggressorSide.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityGroup12 == ReadBytes(symbol.rest, 12) IN IF ~securityGroup12.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityGroup12.rest, 9) IN IF ~securityType.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(securityType.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear(securitySubType.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET securityExchange4 == ReadBytes(maturityMonthYear.rest, 4) IN IF ~securityExchange4.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityExchange4.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(maturityDate.rest, 5) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureCurrency3 == ReadBytes(unitOfMeasure.rest, 3) IN IF ~unitOfMeasureCurrency3.ok THEN Fail ELSE
    LET unitOfMeasureQtyOptional == ReadBytes(unitOfMeasureCurrency3.rest, 8) IN IF ~unitOfMeasureQtyOptional.ok THEN Fail ELSE
    LET couponRate == ReadBytes(unitOfMeasureQtyOptional.rest, 4) IN IF ~couponRate.ok THEN Fail ELSE
    LET priceType == ReadBytes(couponRate.rest, 2) IN IF ~priceType.ok THEN Fail ELSE
    LET trdType == ReadBytes(priceType.rest, 1) IN IF ~trdType.ok THEN Fail ELSE
    LET mdEntryId == ReadBytes(trdType.rest, 26) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(mdEntryId.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(putOrCall.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET restructuringType == ReadBytes(strikePrice.rest, 2) IN IF ~restructuringType.ok THEN Fail ELSE
    LET seniority == ReadBytes(restructuringType.rest, 2) IN IF ~seniority.ok THEN Fail ELSE
    LET referenceId100 == ReadBytes(seniority.rest, 100) IN IF ~referenceId100.ok THEN Fail ELSE
    LET strategyLinkId == ReadBytes(referenceId100.rest, 26) IN IF ~strategyLinkId.ok THEN Fail ELSE
    LET legRefId == ReadBytes(strategyLinkId.rest, 17) IN IF ~legRefId.ok THEN Fail ELSE
    LET blockUnderlyingsGroups == DecodeBlockUnderlyingsGroups(legRefId.rest) IN IF ~blockUnderlyingsGroups.ok THEN Fail ELSE
    LET tradeBlocksPartyIdsGroups == DecodeTradeBlocksPartyIdsGroups(blockUnderlyingsGroups.rest) IN IF ~tradeBlocksPartyIdsGroups.ok THEN Fail ELSE
    LET tradeBlocksOriginalLegsGroups == DecodeTradeBlocksOriginalLegsGroups(tradeBlocksPartyIdsGroups.rest) IN IF ~tradeBlocksOriginalLegsGroups.ok THEN Fail ELSE
    Ok([ mdUpdateAction                |-> mdUpdateAction.value,
         securityId                    |-> securityId.value,
         rptSeq                        |-> rptSeq.value,
         mdEntryPxOptional             |-> mdEntryPxOptional.value,
         mdEntrySizeOptional           |-> mdEntrySizeOptional.value,
         numberOfOrders                |-> numberOfOrders.value,
         tradeId                       |-> tradeId.value,
         aggressorSide                 |-> aggressorSide.value,
         symbol                        |-> symbol.value,
         securityGroup12               |-> securityGroup12.value,
         securityType                  |-> securityType.value,
         securitySubType               |-> securitySubType.value,
         maturityMonthYear             |-> maturityMonthYear.value,
         securityExchange4             |-> securityExchange4.value,
         maturityDate                  |-> maturityDate.value,
         unitOfMeasure                 |-> unitOfMeasure.value,
         unitOfMeasureCurrency3        |-> unitOfMeasureCurrency3.value,
         unitOfMeasureQtyOptional      |-> unitOfMeasureQtyOptional.value,
         couponRate                    |-> couponRate.value,
         priceType                     |-> priceType.value,
         trdType                       |-> trdType.value,
         mdEntryId                     |-> mdEntryId.value,
         putOrCall                     |-> putOrCall.value,
         strikePrice                   |-> strikePrice.value,
         restructuringType             |-> restructuringType.value,
         seniority                     |-> seniority.value,
         referenceId100                |-> referenceId100.value,
         strategyLinkId                |-> strategyLinkId.value,
         legRefId                      |-> legRefId.value,
         blockUnderlyingsGroups        |-> blockUnderlyingsGroups.value,
         tradeBlocksPartyIdsGroups     |-> tradeBlocksPartyIdsGroups.value,
         tradeBlocksOriginalLegsGroups |-> tradeBlocksOriginalLegsGroups.value ], tradeBlocksOriginalLegsGroups.rest)

ZeroTradeBlocksOriginalGroup ==
    [ mdUpdateAction                |-> [i \in 1 .. 1 |-> 0],
      securityId                    |-> [i \in 1 .. 8 |-> 0],
      rptSeq                        |-> [i \in 1 .. 4 |-> 0],
      mdEntryPxOptional             |-> [i \in 1 .. 8 |-> 0],
      mdEntrySizeOptional           |-> [i \in 1 .. 8 |-> 0],
      numberOfOrders                |-> [i \in 1 .. 4 |-> 0],
      tradeId                       |-> [i \in 1 .. 4 |-> 0],
      aggressorSide                 |-> [i \in 1 .. 1 |-> 0],
      symbol                        |-> [i \in 1 .. 50 |-> 0],
      securityGroup12               |-> [i \in 1 .. 12 |-> 0],
      securityType                  |-> [i \in 1 .. 9 |-> 0],
      securitySubType               |-> [i \in 1 .. 2 |-> 0],
      maturityMonthYear             |-> ZeroMaturityMonthYear,
      securityExchange4             |-> [i \in 1 .. 4 |-> 0],
      maturityDate                  |-> [i \in 1 .. 2 |-> 0],
      unitOfMeasure                 |-> [i \in 1 .. 5 |-> 0],
      unitOfMeasureCurrency3        |-> [i \in 1 .. 3 |-> 0],
      unitOfMeasureQtyOptional      |-> [i \in 1 .. 8 |-> 0],
      couponRate                    |-> [i \in 1 .. 4 |-> 0],
      priceType                     |-> [i \in 1 .. 2 |-> 0],
      trdType                       |-> [i \in 1 .. 1 |-> 0],
      mdEntryId                     |-> [i \in 1 .. 26 |-> 0],
      putOrCall                     |-> [i \in 1 .. 1 |-> 0],
      strikePrice                   |-> [i \in 1 .. 8 |-> 0],
      restructuringType             |-> [i \in 1 .. 2 |-> 0],
      seniority                     |-> [i \in 1 .. 2 |-> 0],
      referenceId100                |-> [i \in 1 .. 100 |-> 0],
      strategyLinkId                |-> [i \in 1 .. 26 |-> 0],
      legRefId                      |-> [i \in 1 .. 17 |-> 0],
      blockUnderlyingsGroups        |-> ZeroBlockUnderlyingsGroups,
      tradeBlocksPartyIdsGroups     |-> ZeroTradeBlocksPartyIdsGroups,
      tradeBlocksOriginalLegsGroups |-> ZeroTradeBlocksOriginalLegsGroups ]

(* Trade Blocks Original Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksOriginalGroup ==
    { ZeroTradeBlocksOriginalGroup }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.mdEntryPxOptional = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.securityGroup12 = one] : one \in Sample(12) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.securityType = one] : one \in Sample(9) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.securityExchange4 = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.unitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.unitOfMeasureCurrency3 = one] : one \in Sample(3) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.unitOfMeasureQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.couponRate = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.priceType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.trdType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.mdEntryId = one] : one \in Sample(26) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.restructuringType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.seniority = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.referenceId100 = one] : one \in Sample(100) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.strategyLinkId = one] : one \in Sample(26) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.legRefId = one] : one \in Sample(17) }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.blockUnderlyingsGroups = one] : one \in CheckedBlockUnderlyingsGroups }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.tradeBlocksPartyIdsGroups = one] : one \in CheckedTradeBlocksPartyIdsGroups }
        \cup { [ZeroTradeBlocksOriginalGroup EXCEPT !.tradeBlocksOriginalLegsGroups = one] : one \in CheckedTradeBlocksOriginalLegsGroups }

(* A run of Trade Blocks Original Group, written one after another *)
RECURSIVE EncodeTradeBlocksOriginalGroupList(_)
EncodeTradeBlocksOriginalGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksOriginalGroup(Head(messages)) \o EncodeTradeBlocksOriginalGroupList(Tail(messages))

(* As many Trade Blocks Original Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksOriginalGroupList(_, _)
ReadTradeBlocksOriginalGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksOriginalGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksOriginalGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Original Group of each kind, for the lists that carry them *)
OneTradeBlocksOriginalGroup == { ZeroTradeBlocksOriginalGroup }

(***************************************************************************)
(* Trade Blocks Original Groups                                            *)
(***************************************************************************)

TradeBlocksOriginalGroups ==
    [ blockLength              : Sample(2),
      tradeBlocksOriginalGroup : SampleLists(OneTradeBlocksOriginalGroup) ]

EncodeTradeBlocksOriginalGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksOriginalGroup), 1)
        \o EncodeTradeBlocksOriginalGroupList(message.tradeBlocksOriginalGroup)

DecodeTradeBlocksOriginalGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksOriginalGroup == ReadTradeBlocksOriginalGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksOriginalGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         tradeBlocksOriginalGroup |-> tradeBlocksOriginalGroup.value ], tradeBlocksOriginalGroup.rest)

ZeroTradeBlocksOriginalGroups ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksOriginalGroup |-> << >> ]

(* Trade Blocks Original Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksOriginalGroups ==
    { ZeroTradeBlocksOriginalGroups }
        \cup { [ZeroTradeBlocksOriginalGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalGroups EXCEPT !.tradeBlocksOriginalGroup = one] : one \in SampleLists(OneTradeBlocksOriginalGroup) }

(***************************************************************************)
(* Md Incremental Refresh Trade Blocks Original                            *)
(***************************************************************************)

MdIncrementalRefreshTradeBlocksOriginal ==
    [ transactTime              : Sample(8),
      matchEventIndicator       : Sample(1),
      batchTotalMessages        : Sample(2),
      tradeBlocksOriginalGroups : TradeBlocksOriginalGroups ]

EncodeMdIncrementalRefreshTradeBlocksOriginal(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.batchTotalMessages
        \o EncodeTradeBlocksOriginalGroups(message.tradeBlocksOriginalGroups)

DecodeMdIncrementalRefreshTradeBlocksOriginal(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessages == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessages.ok THEN Fail ELSE
    LET tradeBlocksOriginalGroups == DecodeTradeBlocksOriginalGroups(batchTotalMessages.rest) IN IF ~tradeBlocksOriginalGroups.ok THEN Fail ELSE
    Ok([ transactTime              |-> transactTime.value,
         matchEventIndicator       |-> matchEventIndicator.value,
         batchTotalMessages        |-> batchTotalMessages.value,
         tradeBlocksOriginalGroups |-> tradeBlocksOriginalGroups.value ], tradeBlocksOriginalGroups.rest)

ZeroMdIncrementalRefreshTradeBlocksOriginal ==
    [ transactTime              |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator       |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessages        |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksOriginalGroups |-> ZeroTradeBlocksOriginalGroups ]

(* Md Incremental Refresh Trade Blocks Original at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshTradeBlocksOriginal ==
    { ZeroMdIncrementalRefreshTradeBlocksOriginal }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksOriginal EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksOriginal EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksOriginal EXCEPT !.batchTotalMessages = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksOriginal EXCEPT !.tradeBlocksOriginalGroups = one] : one \in CheckedTradeBlocksOriginalGroups }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup2 ==
    [ eventTypeOptional : Sample(1),
      eventTimeOptional : Sample(8) ]

EncodeEventsGroup2(message) ==
    message.eventTypeOptional
        \o message.eventTimeOptional

DecodeEventsGroup2(bytes) ==
    LET eventTypeOptional == ReadBytes(bytes, 1) IN IF ~eventTypeOptional.ok THEN Fail ELSE
    LET eventTimeOptional == ReadBytes(eventTypeOptional.rest, 8) IN IF ~eventTimeOptional.ok THEN Fail ELSE
    Ok([ eventTypeOptional |-> eventTypeOptional.value,
         eventTimeOptional |-> eventTimeOptional.value ], eventTimeOptional.rest)

ZeroEventsGroup2 ==
    [ eventTypeOptional |-> [i \in 1 .. 1 |-> 0],
      eventTimeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup2 ==
    { ZeroEventsGroup2 }
        \cup { [ZeroEventsGroup2 EXCEPT !.eventTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup2 EXCEPT !.eventTimeOptional = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroup2List(_)
EncodeEventsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup2(Head(messages)) \o EncodeEventsGroup2List(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroup2List(_, _)
ReadEventsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup2 == { ZeroEventsGroup2 }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups2 ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup2) ]

EncodeEventsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroup2List(message.eventsGroup)

DecodeEventsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroup2List(numInGroup8.rest, numInGroup8.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups2 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups2 ==
    { ZeroEventsGroups2 }
        \cup { [ZeroEventsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups2 EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup2) }

(***************************************************************************)
(* Quote Request Related Sym Group                                         *)
(***************************************************************************)

QuoteRequestRelatedSymGroup ==
    [ symbol           : Sample(50),
      couponRate       : Sample(4),
      orderQty         : Sample(8),
      securityExchange : Sample(4),
      productOptional  : Sample(1),
      securityGroup26  : Sample(26),
      maturityDate     : Sample(2),
      securityType4    : Sample(4),
      quoteType        : Sample(1),
      eventsGroups     : EventsGroups2 ]

EncodeQuoteRequestRelatedSymGroup(message) ==
    message.symbol
        \o message.couponRate
        \o message.orderQty
        \o message.securityExchange
        \o message.productOptional
        \o message.securityGroup26
        \o message.maturityDate
        \o message.securityType4
        \o message.quoteType
        \o EncodeEventsGroups2(message.eventsGroups)

DecodeQuoteRequestRelatedSymGroup(bytes) ==
    LET symbol == ReadBytes(bytes, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET couponRate == ReadBytes(symbol.rest, 4) IN IF ~couponRate.ok THEN Fail ELSE
    LET orderQty == ReadBytes(couponRate.rest, 8) IN IF ~orderQty.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(orderQty.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET productOptional == ReadBytes(securityExchange.rest, 1) IN IF ~productOptional.ok THEN Fail ELSE
    LET securityGroup26 == ReadBytes(productOptional.rest, 26) IN IF ~securityGroup26.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityGroup26.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET securityType4 == ReadBytes(maturityDate.rest, 4) IN IF ~securityType4.ok THEN Fail ELSE
    LET quoteType == ReadBytes(securityType4.rest, 1) IN IF ~quoteType.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups2(quoteType.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    Ok([ symbol           |-> symbol.value,
         couponRate       |-> couponRate.value,
         orderQty         |-> orderQty.value,
         securityExchange |-> securityExchange.value,
         productOptional  |-> productOptional.value,
         securityGroup26  |-> securityGroup26.value,
         maturityDate     |-> maturityDate.value,
         securityType4    |-> securityType4.value,
         quoteType        |-> quoteType.value,
         eventsGroups     |-> eventsGroups.value ], eventsGroups.rest)

ZeroQuoteRequestRelatedSymGroup ==
    [ symbol           |-> [i \in 1 .. 50 |-> 0],
      couponRate       |-> [i \in 1 .. 4 |-> 0],
      orderQty         |-> [i \in 1 .. 8 |-> 0],
      securityExchange |-> [i \in 1 .. 4 |-> 0],
      productOptional  |-> [i \in 1 .. 1 |-> 0],
      securityGroup26  |-> [i \in 1 .. 26 |-> 0],
      maturityDate     |-> [i \in 1 .. 2 |-> 0],
      securityType4    |-> [i \in 1 .. 4 |-> 0],
      quoteType        |-> [i \in 1 .. 1 |-> 0],
      eventsGroups     |-> ZeroEventsGroups2 ]

(* Quote Request Related Sym Group at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestRelatedSymGroup ==
    { ZeroQuoteRequestRelatedSymGroup }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.couponRate = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.orderQty = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.productOptional = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.securityGroup26 = one] : one \in Sample(26) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.securityType4 = one] : one \in Sample(4) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.quoteType = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequestRelatedSymGroup EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups2 }

(* A run of Quote Request Related Sym Group, written one after another *)
RECURSIVE EncodeQuoteRequestRelatedSymGroupList(_)
EncodeQuoteRequestRelatedSymGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeQuoteRequestRelatedSymGroup(Head(messages)) \o EncodeQuoteRequestRelatedSymGroupList(Tail(messages))

(* As many Quote Request Related Sym Group as the field that counts them says *)
RECURSIVE ReadQuoteRequestRelatedSymGroupList(_, _)
ReadQuoteRequestRelatedSymGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeQuoteRequestRelatedSymGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadQuoteRequestRelatedSymGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Quote Request Related Sym Group of each kind, for the lists that carry them *)
OneQuoteRequestRelatedSymGroup == { ZeroQuoteRequestRelatedSymGroup }

(***************************************************************************)
(* Quote Request Related Sym Groups                                        *)
(***************************************************************************)

QuoteRequestRelatedSymGroups ==
    [ blockLength                 : Sample(2),
      quoteRequestRelatedSymGroup : SampleLists(OneQuoteRequestRelatedSymGroup) ]

EncodeQuoteRequestRelatedSymGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.quoteRequestRelatedSymGroup), 1)
        \o EncodeQuoteRequestRelatedSymGroupList(message.quoteRequestRelatedSymGroup)

DecodeQuoteRequestRelatedSymGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET quoteRequestRelatedSymGroup == ReadQuoteRequestRelatedSymGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~quoteRequestRelatedSymGroup.ok THEN Fail ELSE
    Ok([ blockLength                 |-> blockLength.value,
         quoteRequestRelatedSymGroup |-> quoteRequestRelatedSymGroup.value ], quoteRequestRelatedSymGroup.rest)

ZeroQuoteRequestRelatedSymGroups ==
    [ blockLength                 |-> [i \in 1 .. 2 |-> 0],
      quoteRequestRelatedSymGroup |-> << >> ]

(* Quote Request Related Sym Groups at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequestRelatedSymGroups ==
    { ZeroQuoteRequestRelatedSymGroups }
        \cup { [ZeroQuoteRequestRelatedSymGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroQuoteRequestRelatedSymGroups EXCEPT !.quoteRequestRelatedSymGroup = one] : one \in SampleLists(OneQuoteRequestRelatedSymGroup) }

(***************************************************************************)
(* Quote Request                                                           *)
(***************************************************************************)

QuoteRequest ==
    [ transactTime                 : Sample(8),
      matchEventIndicator          : Sample(1),
      quoteReqId                   : Sample(26),
      quoteRequestRelatedSymGroups : QuoteRequestRelatedSymGroups ]

EncodeQuoteRequest(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.quoteReqId
        \o EncodeQuoteRequestRelatedSymGroups(message.quoteRequestRelatedSymGroups)

DecodeQuoteRequest(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET quoteReqId == ReadBytes(matchEventIndicator.rest, 26) IN IF ~quoteReqId.ok THEN Fail ELSE
    LET quoteRequestRelatedSymGroups == DecodeQuoteRequestRelatedSymGroups(quoteReqId.rest) IN IF ~quoteRequestRelatedSymGroups.ok THEN Fail ELSE
    Ok([ transactTime                 |-> transactTime.value,
         matchEventIndicator          |-> matchEventIndicator.value,
         quoteReqId                   |-> quoteReqId.value,
         quoteRequestRelatedSymGroups |-> quoteRequestRelatedSymGroups.value ], quoteRequestRelatedSymGroups.rest)

ZeroQuoteRequest ==
    [ transactTime                 |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator          |-> [i \in 1 .. 1 |-> 0],
      quoteReqId                   |-> [i \in 1 .. 26 |-> 0],
      quoteRequestRelatedSymGroups |-> ZeroQuoteRequestRelatedSymGroups ]

(* Quote Request at zero, then each field in turn at the values it is checked at *)
CheckedQuoteRequest ==
    { ZeroQuoteRequest }
        \cup { [ZeroQuoteRequest EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroQuoteRequest EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroQuoteRequest EXCEPT !.quoteReqId = one] : one \in Sample(26) }
        \cup { [ZeroQuoteRequest EXCEPT !.quoteRequestRelatedSymGroups = one] : one \in CheckedQuoteRequestRelatedSymGroups }

(***************************************************************************)
(* Inst Attrib Group: 101 bytes                                            *)
(***************************************************************************)

InstAttribGroup ==
    [ instAttribType  : Sample(1),
      instAttribValue : Sample(100) ]

EncodeInstAttribGroup(message) ==
    message.instAttribType
        \o message.instAttribValue

DecodeInstAttribGroup(bytes) ==
    LET instAttribType == ReadBytes(bytes, 1) IN IF ~instAttribType.ok THEN Fail ELSE
    LET instAttribValue == ReadBytes(instAttribType.rest, 100) IN IF ~instAttribValue.ok THEN Fail ELSE
    Ok([ instAttribType  |-> instAttribType.value,
         instAttribValue |-> instAttribValue.value ], instAttribValue.rest)

ZeroInstAttribGroup ==
    [ instAttribType  |-> [i \in 1 .. 1 |-> 0],
      instAttribValue |-> [i \in 1 .. 100 |-> 0] ]

(* Inst Attrib Group at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroup ==
    { ZeroInstAttribGroup }
        \cup { [ZeroInstAttribGroup EXCEPT !.instAttribType = one] : one \in Sample(1) }
        \cup { [ZeroInstAttribGroup EXCEPT !.instAttribValue = one] : one \in Sample(100) }

(* A run of Inst Attrib Group, written one after another *)
RECURSIVE EncodeInstAttribGroupList(_)
EncodeInstAttribGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeInstAttribGroup(Head(messages)) \o EncodeInstAttribGroupList(Tail(messages))

(* As many Inst Attrib Group as the field that counts them says *)
RECURSIVE ReadInstAttribGroupList(_, _)
ReadInstAttribGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeInstAttribGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadInstAttribGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Inst Attrib Group of each kind, for the lists that carry them *)
OneInstAttribGroup == { ZeroInstAttribGroup }

(***************************************************************************)
(* Inst Attrib Groups                                                      *)
(***************************************************************************)

InstAttribGroups ==
    [ blockLength     : Sample(2),
      instAttribGroup : SampleLists(OneInstAttribGroup) ]

EncodeInstAttribGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.instAttribGroup), 2)
        \o EncodeInstAttribGroupList(message.instAttribGroup)

DecodeInstAttribGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET instAttribGroup == ReadInstAttribGroupList(numInGroup.rest, numInGroup.value) IN IF ~instAttribGroup.ok THEN Fail ELSE
    Ok([ blockLength     |-> blockLength.value,
         instAttribGroup |-> instAttribGroup.value ], instAttribGroup.rest)

ZeroInstAttribGroups ==
    [ blockLength     |-> [i \in 1 .. 2 |-> 0],
      instAttribGroup |-> << >> ]

(* Inst Attrib Groups at zero, then each field in turn at the values it is checked at *)
CheckedInstAttribGroups ==
    { ZeroInstAttribGroups }
        \cup { [ZeroInstAttribGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroInstAttribGroups EXCEPT !.instAttribGroup = one] : one \in SampleLists(OneInstAttribGroup) }

(***************************************************************************)
(* Indices Events Group: 9 bytes                                           *)
(***************************************************************************)

IndicesEventsGroup ==
    [ eventTypeIndices : Sample(1),
      eventTime        : Sample(8) ]

EncodeIndicesEventsGroup(message) ==
    message.eventTypeIndices
        \o message.eventTime

DecodeIndicesEventsGroup(bytes) ==
    LET eventTypeIndices == ReadBytes(bytes, 1) IN IF ~eventTypeIndices.ok THEN Fail ELSE
    LET eventTime == ReadBytes(eventTypeIndices.rest, 8) IN IF ~eventTime.ok THEN Fail ELSE
    Ok([ eventTypeIndices |-> eventTypeIndices.value,
         eventTime        |-> eventTime.value ], eventTime.rest)

ZeroIndicesEventsGroup ==
    [ eventTypeIndices |-> [i \in 1 .. 1 |-> 0],
      eventTime        |-> [i \in 1 .. 8 |-> 0] ]

(* Indices Events Group at zero, then each field in turn at the values it is checked at *)
CheckedIndicesEventsGroup ==
    { ZeroIndicesEventsGroup }
        \cup { [ZeroIndicesEventsGroup EXCEPT !.eventTypeIndices = one] : one \in Sample(1) }
        \cup { [ZeroIndicesEventsGroup EXCEPT !.eventTime = one] : one \in Sample(8) }

(* A run of Indices Events Group, written one after another *)
RECURSIVE EncodeIndicesEventsGroupList(_)
EncodeIndicesEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIndicesEventsGroup(Head(messages)) \o EncodeIndicesEventsGroupList(Tail(messages))

(* As many Indices Events Group as the field that counts them says *)
RECURSIVE ReadIndicesEventsGroupList(_, _)
ReadIndicesEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIndicesEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIndicesEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Indices Events Group of each kind, for the lists that carry them *)
OneIndicesEventsGroup == { ZeroIndicesEventsGroup }

(***************************************************************************)
(* Indices Events Groups                                                   *)
(***************************************************************************)

IndicesEventsGroups ==
    [ blockLength        : Sample(2),
      indicesEventsGroup : SampleLists(OneIndicesEventsGroup) ]

EncodeIndicesEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntLE(Len(message.indicesEventsGroup), 2)
        \o EncodeIndicesEventsGroupList(message.indicesEventsGroup)

DecodeIndicesEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup == ReadUIntLE(blockLength.rest, 2) IN IF ~numInGroup.ok THEN Fail ELSE
    LET indicesEventsGroup == ReadIndicesEventsGroupList(numInGroup.rest, numInGroup.value) IN IF ~indicesEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         indicesEventsGroup |-> indicesEventsGroup.value ], indicesEventsGroup.rest)

ZeroIndicesEventsGroups ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      indicesEventsGroup |-> << >> ]

(* Indices Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedIndicesEventsGroups ==
    { ZeroIndicesEventsGroups }
        \cup { [ZeroIndicesEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIndicesEventsGroups EXCEPT !.indicesEventsGroup = one] : one \in SampleLists(OneIndicesEventsGroup) }

(***************************************************************************)
(* Md Instrument Definition Indices                                        *)
(***************************************************************************)

MdInstrumentDefinitionIndices ==
    [ symbol               : Sample(50),
      product              : Sample(1),
      securityExchange     : Sample(4),
      currency             : Sample(3),
      securityUpdateAction : Sample(1),
      mdFeedType           : Sample(2),
      applId               : Sample(2),
      instAttribGroups     : InstAttribGroups,
      indicesEventsGroups  : IndicesEventsGroups ]

EncodeMdInstrumentDefinitionIndices(message) ==
    message.symbol
        \o message.product
        \o message.securityExchange
        \o message.currency
        \o message.securityUpdateAction
        \o message.mdFeedType
        \o message.applId
        \o EncodeInstAttribGroups(message.instAttribGroups)
        \o EncodeIndicesEventsGroups(message.indicesEventsGroups)

DecodeMdInstrumentDefinitionIndices(bytes) ==
    LET symbol == ReadBytes(bytes, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET product == ReadBytes(symbol.rest, 1) IN IF ~product.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(product.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET currency == ReadBytes(securityExchange.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(currency.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET mdFeedType == ReadBytes(securityUpdateAction.rest, 2) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET applId == ReadBytes(mdFeedType.rest, 2) IN IF ~applId.ok THEN Fail ELSE
    LET instAttribGroups == DecodeInstAttribGroups(applId.rest) IN IF ~instAttribGroups.ok THEN Fail ELSE
    LET indicesEventsGroups == DecodeIndicesEventsGroups(instAttribGroups.rest) IN IF ~indicesEventsGroups.ok THEN Fail ELSE
    Ok([ symbol               |-> symbol.value,
         product              |-> product.value,
         securityExchange     |-> securityExchange.value,
         currency             |-> currency.value,
         securityUpdateAction |-> securityUpdateAction.value,
         mdFeedType           |-> mdFeedType.value,
         applId               |-> applId.value,
         instAttribGroups     |-> instAttribGroups.value,
         indicesEventsGroups  |-> indicesEventsGroups.value ], indicesEventsGroups.rest)

ZeroMdInstrumentDefinitionIndices ==
    [ symbol               |-> [i \in 1 .. 50 |-> 0],
      product              |-> [i \in 1 .. 1 |-> 0],
      securityExchange     |-> [i \in 1 .. 4 |-> 0],
      currency             |-> [i \in 1 .. 3 |-> 0],
      securityUpdateAction |-> [i \in 1 .. 1 |-> 0],
      mdFeedType           |-> [i \in 1 .. 2 |-> 0],
      applId               |-> [i \in 1 .. 2 |-> 0],
      instAttribGroups     |-> ZeroInstAttribGroups,
      indicesEventsGroups  |-> ZeroIndicesEventsGroups ]

(* Md Instrument Definition Indices at zero, then each field in turn at the values it is checked at *)
CheckedMdInstrumentDefinitionIndices ==
    { ZeroMdInstrumentDefinitionIndices }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.product = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.mdFeedType = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.applId = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.instAttribGroups = one] : one \in CheckedInstAttribGroups }
        \cup { [ZeroMdInstrumentDefinitionIndices EXCEPT !.indicesEventsGroups = one] : one \in CheckedIndicesEventsGroups }

(***************************************************************************)
(* Md Entry Px Decimal: 9 bytes                                            *)
(***************************************************************************)

MdEntryPxDecimal ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeMdEntryPxDecimal(message) ==
    message.mantissa
        \o message.exponent

DecodeMdEntryPxDecimal(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroMdEntryPxDecimal ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Px Decimal at zero, then each field in turn at the values it is checked at *)
CheckedMdEntryPxDecimal ==
    { ZeroMdEntryPxDecimal }
        \cup { [ZeroMdEntryPxDecimal EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMdEntryPxDecimal EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Yield: 9 bytes                                                          *)
(***************************************************************************)

Yield ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeYield(message) ==
    message.mantissa
        \o message.exponent

DecodeYield(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroYield ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Yield at zero, then each field in turn at the values it is checked at *)
CheckedYield ==
    { ZeroYield }
        \cup { [ZeroYield EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroYield EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Net Chg Prev Day: 9 bytes                                               *)
(***************************************************************************)

NetChgPrevDay ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeNetChgPrevDay(message) ==
    message.mantissa
        \o message.exponent

DecodeNetChgPrevDay(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroNetChgPrevDay ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Net Chg Prev Day at zero, then each field in turn at the values it is checked at *)
CheckedNetChgPrevDay ==
    { ZeroNetChgPrevDay }
        \cup { [ZeroNetChgPrevDay EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroNetChgPrevDay EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Net Pct Chg: 9 bytes                                                    *)
(***************************************************************************)

NetPctChg ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeNetPctChg(message) ==
    message.mantissa
        \o message.exponent

DecodeNetPctChg(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroNetPctChg ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Net Pct Chg at zero, then each field in turn at the values it is checked at *)
CheckedNetPctChg ==
    { ZeroNetPctChg }
        \cup { [ZeroNetPctChg EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroNetPctChg EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Percent Trading: 9 bytes                                                *)
(***************************************************************************)

PercentTrading ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodePercentTrading(message) ==
    message.mantissa
        \o message.exponent

DecodePercentTrading(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroPercentTrading ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Percent Trading at zero, then each field in turn at the values it is checked at *)
CheckedPercentTrading ==
    { ZeroPercentTrading }
        \cup { [ZeroPercentTrading EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroPercentTrading EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Incremental Refresh Indices Group: 176 bytes                            *)
(***************************************************************************)

IncrementalRefreshIndicesGroup ==
    [ mdEntryTypeIndices        : Sample(1),
      rptSeq                    : Sample(4),
      mdEntryPxDecimal          : MdEntryPxDecimal,
      mdEntrySizeOptional       : Sample(8),
      symbol                    : Sample(50),
      indicesOpenCloseSettlFlag : Sample(1),
      yieldType                 : Sample(8),
      yield                     : Yield,
      netChgPrevDay             : NetChgPrevDay,
      netPctChg                 : NetPctChg,
      percentTrading            : PercentTrading,
      mdEntryCode               : Sample(1),
      mdEntryDate               : Sample(4),
      mdEntryTime               : Sample(4),
      referenceId50             : Sample(50) ]

EncodeIncrementalRefreshIndicesGroup(message) ==
    message.mdEntryTypeIndices
        \o message.rptSeq
        \o EncodeMdEntryPxDecimal(message.mdEntryPxDecimal)
        \o message.mdEntrySizeOptional
        \o message.symbol
        \o message.indicesOpenCloseSettlFlag
        \o message.yieldType
        \o EncodeYield(message.yield)
        \o EncodeNetChgPrevDay(message.netChgPrevDay)
        \o EncodeNetPctChg(message.netPctChg)
        \o EncodePercentTrading(message.percentTrading)
        \o message.mdEntryCode
        \o message.mdEntryDate
        \o message.mdEntryTime
        \o message.referenceId50

DecodeIncrementalRefreshIndicesGroup(bytes) ==
    LET mdEntryTypeIndices == ReadBytes(bytes, 1) IN IF ~mdEntryTypeIndices.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryTypeIndices.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPxDecimal == DecodeMdEntryPxDecimal(rptSeq.rest) IN IF ~mdEntryPxDecimal.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPxDecimal.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET symbol == ReadBytes(mdEntrySizeOptional.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET indicesOpenCloseSettlFlag == ReadBytes(symbol.rest, 1) IN IF ~indicesOpenCloseSettlFlag.ok THEN Fail ELSE
    LET yieldType == ReadBytes(indicesOpenCloseSettlFlag.rest, 8) IN IF ~yieldType.ok THEN Fail ELSE
    LET yield == DecodeYield(yieldType.rest) IN IF ~yield.ok THEN Fail ELSE
    LET netChgPrevDay == DecodeNetChgPrevDay(yield.rest) IN IF ~netChgPrevDay.ok THEN Fail ELSE
    LET netPctChg == DecodeNetPctChg(netChgPrevDay.rest) IN IF ~netPctChg.ok THEN Fail ELSE
    LET percentTrading == DecodePercentTrading(netPctChg.rest) IN IF ~percentTrading.ok THEN Fail ELSE
    LET mdEntryCode == ReadBytes(percentTrading.rest, 1) IN IF ~mdEntryCode.ok THEN Fail ELSE
    LET mdEntryDate == ReadBytes(mdEntryCode.rest, 4) IN IF ~mdEntryDate.ok THEN Fail ELSE
    LET mdEntryTime == ReadBytes(mdEntryDate.rest, 4) IN IF ~mdEntryTime.ok THEN Fail ELSE
    LET referenceId50 == ReadBytes(mdEntryTime.rest, 50) IN IF ~referenceId50.ok THEN Fail ELSE
    Ok([ mdEntryTypeIndices        |-> mdEntryTypeIndices.value,
         rptSeq                    |-> rptSeq.value,
         mdEntryPxDecimal          |-> mdEntryPxDecimal.value,
         mdEntrySizeOptional       |-> mdEntrySizeOptional.value,
         symbol                    |-> symbol.value,
         indicesOpenCloseSettlFlag |-> indicesOpenCloseSettlFlag.value,
         yieldType                 |-> yieldType.value,
         yield                     |-> yield.value,
         netChgPrevDay             |-> netChgPrevDay.value,
         netPctChg                 |-> netPctChg.value,
         percentTrading            |-> percentTrading.value,
         mdEntryCode               |-> mdEntryCode.value,
         mdEntryDate               |-> mdEntryDate.value,
         mdEntryTime               |-> mdEntryTime.value,
         referenceId50             |-> referenceId50.value ], referenceId50.rest)

ZeroIncrementalRefreshIndicesGroup ==
    [ mdEntryTypeIndices        |-> [i \in 1 .. 1 |-> 0],
      rptSeq                    |-> [i \in 1 .. 4 |-> 0],
      mdEntryPxDecimal          |-> ZeroMdEntryPxDecimal,
      mdEntrySizeOptional       |-> [i \in 1 .. 8 |-> 0],
      symbol                    |-> [i \in 1 .. 50 |-> 0],
      indicesOpenCloseSettlFlag |-> [i \in 1 .. 1 |-> 0],
      yieldType                 |-> [i \in 1 .. 8 |-> 0],
      yield                     |-> ZeroYield,
      netChgPrevDay             |-> ZeroNetChgPrevDay,
      netPctChg                 |-> ZeroNetPctChg,
      percentTrading            |-> ZeroPercentTrading,
      mdEntryCode               |-> [i \in 1 .. 1 |-> 0],
      mdEntryDate               |-> [i \in 1 .. 4 |-> 0],
      mdEntryTime               |-> [i \in 1 .. 4 |-> 0],
      referenceId50             |-> [i \in 1 .. 50 |-> 0] ]

(* Incremental Refresh Indices Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshIndicesGroup ==
    { ZeroIncrementalRefreshIndicesGroup }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.mdEntryTypeIndices = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.mdEntryPxDecimal = one] : one \in CheckedMdEntryPxDecimal }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.indicesOpenCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.yieldType = one] : one \in Sample(8) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.yield = one] : one \in CheckedYield }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.netChgPrevDay = one] : one \in CheckedNetChgPrevDay }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.netPctChg = one] : one \in CheckedNetPctChg }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.percentTrading = one] : one \in CheckedPercentTrading }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.mdEntryCode = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.mdEntryDate = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.mdEntryTime = one] : one \in Sample(4) }
        \cup { [ZeroIncrementalRefreshIndicesGroup EXCEPT !.referenceId50 = one] : one \in Sample(50) }

(* A run of Incremental Refresh Indices Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshIndicesGroupList(_)
EncodeIncrementalRefreshIndicesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshIndicesGroup(Head(messages)) \o EncodeIncrementalRefreshIndicesGroupList(Tail(messages))

(* As many Incremental Refresh Indices Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshIndicesGroupList(_, _)
ReadIncrementalRefreshIndicesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshIndicesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshIndicesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Indices Group of each kind, for the lists that carry them *)
OneIncrementalRefreshIndicesGroup == { ZeroIncrementalRefreshIndicesGroup }

(***************************************************************************)
(* Incremental Refresh Indices Groups                                      *)
(***************************************************************************)

IncrementalRefreshIndicesGroups ==
    [ blockLength                    : Sample(2),
      incrementalRefreshIndicesGroup : SampleLists(OneIncrementalRefreshIndicesGroup) ]

EncodeIncrementalRefreshIndicesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshIndicesGroup), 1)
        \o EncodeIncrementalRefreshIndicesGroupList(message.incrementalRefreshIndicesGroup)

DecodeIncrementalRefreshIndicesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET incrementalRefreshIndicesGroup == ReadIncrementalRefreshIndicesGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~incrementalRefreshIndicesGroup.ok THEN Fail ELSE
    Ok([ blockLength                    |-> blockLength.value,
         incrementalRefreshIndicesGroup |-> incrementalRefreshIndicesGroup.value ], incrementalRefreshIndicesGroup.rest)

ZeroIncrementalRefreshIndicesGroups ==
    [ blockLength                    |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshIndicesGroup |-> << >> ]

(* Incremental Refresh Indices Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshIndicesGroups ==
    { ZeroIncrementalRefreshIndicesGroups }
        \cup { [ZeroIncrementalRefreshIndicesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshIndicesGroups EXCEPT !.incrementalRefreshIndicesGroup = one] : one \in SampleLists(OneIncrementalRefreshIndicesGroup) }

(***************************************************************************)
(* Md Incremental Refresh Indices                                          *)
(***************************************************************************)

MdIncrementalRefreshIndices ==
    [ transactTime                    : Sample(8),
      mdFeedType                      : Sample(2),
      matchEventIndicator             : Sample(1),
      batchTotalMessagesOptional      : Sample(2),
      incrementalRefreshIndicesGroups : IncrementalRefreshIndicesGroups ]

EncodeMdIncrementalRefreshIndices(message) ==
    message.transactTime
        \o message.mdFeedType
        \o message.matchEventIndicator
        \o message.batchTotalMessagesOptional
        \o EncodeIncrementalRefreshIndicesGroups(message.incrementalRefreshIndicesGroups)

DecodeMdIncrementalRefreshIndices(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET mdFeedType == ReadBytes(transactTime.rest, 2) IN IF ~mdFeedType.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(mdFeedType.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessagesOptional == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessagesOptional.ok THEN Fail ELSE
    LET incrementalRefreshIndicesGroups == DecodeIncrementalRefreshIndicesGroups(batchTotalMessagesOptional.rest) IN IF ~incrementalRefreshIndicesGroups.ok THEN Fail ELSE
    Ok([ transactTime                    |-> transactTime.value,
         mdFeedType                      |-> mdFeedType.value,
         matchEventIndicator             |-> matchEventIndicator.value,
         batchTotalMessagesOptional      |-> batchTotalMessagesOptional.value,
         incrementalRefreshIndicesGroups |-> incrementalRefreshIndicesGroups.value ], incrementalRefreshIndicesGroups.rest)

ZeroMdIncrementalRefreshIndices ==
    [ transactTime                    |-> [i \in 1 .. 8 |-> 0],
      mdFeedType                      |-> [i \in 1 .. 2 |-> 0],
      matchEventIndicator             |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessagesOptional      |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshIndicesGroups |-> ZeroIncrementalRefreshIndicesGroups ]

(* Md Incremental Refresh Indices at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshIndices ==
    { ZeroMdIncrementalRefreshIndices }
        \cup { [ZeroMdIncrementalRefreshIndices EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshIndices EXCEPT !.mdFeedType = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshIndices EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshIndices EXCEPT !.batchTotalMessagesOptional = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshIndices EXCEPT !.incrementalRefreshIndicesGroups = one] : one \in CheckedIncrementalRefreshIndicesGroups }

(***************************************************************************)
(* Md Entry Size: 9 bytes                                                  *)
(***************************************************************************)

MdEntrySize ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeMdEntrySize(message) ==
    message.mantissa
        \o message.exponent

DecodeMdEntrySize(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroMdEntrySize ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Size at zero, then each field in turn at the values it is checked at *)
CheckedMdEntrySize ==
    { ZeroMdEntrySize }
        \cup { [ZeroMdEntrySize EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMdEntrySize EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear2 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear2(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear2(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear2 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear2 ==
    { ZeroMaturityMonthYear2 }
        \cup { [ZeroMaturityMonthYear2 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear2 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear2 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear2 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Underlying Maturity Month Year: 5 bytes                                 *)
(***************************************************************************)

UnderlyingMaturityMonthYear2 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeUnderlyingMaturityMonthYear2(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeUnderlyingMaturityMonthYear2(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroUnderlyingMaturityMonthYear2 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingMaturityMonthYear2 ==
    { ZeroUnderlyingMaturityMonthYear2 }
        \cup { [ZeroUnderlyingMaturityMonthYear2 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingMaturityMonthYear2 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear2 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear2 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Block Underlyings Group: 68 bytes                                       *)
(***************************************************************************)

BlockUnderlyingsGroup2 ==
    [ underlyingSymbol            : Sample(50),
      underlyingMaturityMonthYear : UnderlyingMaturityMonthYear2,
      underlyingSecurityType      : Sample(9),
      underlyingSecurityExchange  : Sample(4) ]

EncodeBlockUnderlyingsGroup2(message) ==
    message.underlyingSymbol
        \o EncodeUnderlyingMaturityMonthYear2(message.underlyingMaturityMonthYear)
        \o message.underlyingSecurityType
        \o message.underlyingSecurityExchange

DecodeBlockUnderlyingsGroup2(bytes) ==
    LET underlyingSymbol == ReadBytes(bytes, 50) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingMaturityMonthYear == DecodeUnderlyingMaturityMonthYear2(underlyingSymbol.rest) IN IF ~underlyingMaturityMonthYear.ok THEN Fail ELSE
    LET underlyingSecurityType == ReadBytes(underlyingMaturityMonthYear.rest, 9) IN IF ~underlyingSecurityType.ok THEN Fail ELSE
    LET underlyingSecurityExchange == ReadBytes(underlyingSecurityType.rest, 4) IN IF ~underlyingSecurityExchange.ok THEN Fail ELSE
    Ok([ underlyingSymbol            |-> underlyingSymbol.value,
         underlyingMaturityMonthYear |-> underlyingMaturityMonthYear.value,
         underlyingSecurityType      |-> underlyingSecurityType.value,
         underlyingSecurityExchange  |-> underlyingSecurityExchange.value ], underlyingSecurityExchange.rest)

ZeroBlockUnderlyingsGroup2 ==
    [ underlyingSymbol            |-> [i \in 1 .. 50 |-> 0],
      underlyingMaturityMonthYear |-> ZeroUnderlyingMaturityMonthYear2,
      underlyingSecurityType      |-> [i \in 1 .. 9 |-> 0],
      underlyingSecurityExchange  |-> [i \in 1 .. 4 |-> 0] ]

(* Block Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroup2 ==
    { ZeroBlockUnderlyingsGroup2 }
        \cup { [ZeroBlockUnderlyingsGroup2 EXCEPT !.underlyingSymbol = one] : one \in Sample(50) }
        \cup { [ZeroBlockUnderlyingsGroup2 EXCEPT !.underlyingMaturityMonthYear = one] : one \in CheckedUnderlyingMaturityMonthYear2 }
        \cup { [ZeroBlockUnderlyingsGroup2 EXCEPT !.underlyingSecurityType = one] : one \in Sample(9) }
        \cup { [ZeroBlockUnderlyingsGroup2 EXCEPT !.underlyingSecurityExchange = one] : one \in Sample(4) }

(* A run of Block Underlyings Group, written one after another *)
RECURSIVE EncodeBlockUnderlyingsGroup2List(_)
EncodeBlockUnderlyingsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBlockUnderlyingsGroup2(Head(messages)) \o EncodeBlockUnderlyingsGroup2List(Tail(messages))

(* As many Block Underlyings Group as the field that counts them says *)
RECURSIVE ReadBlockUnderlyingsGroup2List(_, _)
ReadBlockUnderlyingsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBlockUnderlyingsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBlockUnderlyingsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Block Underlyings Group of each kind, for the lists that carry them *)
OneBlockUnderlyingsGroup2 == { ZeroBlockUnderlyingsGroup2 }

(***************************************************************************)
(* Block Underlyings Groups                                                *)
(***************************************************************************)

BlockUnderlyingsGroups2 ==
    [ blockLength           : Sample(2),
      blockUnderlyingsGroup : SampleLists(OneBlockUnderlyingsGroup2) ]

EncodeBlockUnderlyingsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.blockUnderlyingsGroup), 1)
        \o EncodeBlockUnderlyingsGroup2List(message.blockUnderlyingsGroup)

DecodeBlockUnderlyingsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET blockUnderlyingsGroup == ReadBlockUnderlyingsGroup2List(numInGroup8.rest, numInGroup8.value) IN IF ~blockUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         blockUnderlyingsGroup |-> blockUnderlyingsGroup.value ], blockUnderlyingsGroup.rest)

ZeroBlockUnderlyingsGroups2 ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      blockUnderlyingsGroup |-> << >> ]

(* Block Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroups2 ==
    { ZeroBlockUnderlyingsGroups2 }
        \cup { [ZeroBlockUnderlyingsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBlockUnderlyingsGroups2 EXCEPT !.blockUnderlyingsGroup = one] : one \in SampleLists(OneBlockUnderlyingsGroup2) }

(***************************************************************************)
(* Trade Blocks Party Ids Group: 52 bytes                                  *)
(***************************************************************************)

TradeBlocksPartyIdsGroup2 ==
    [ partyId   : Sample(50),
      partyRole : Sample(2) ]

EncodeTradeBlocksPartyIdsGroup2(message) ==
    message.partyId
        \o message.partyRole

DecodeTradeBlocksPartyIdsGroup2(bytes) ==
    LET partyId == ReadBytes(bytes, 50) IN IF ~partyId.ok THEN Fail ELSE
    LET partyRole == ReadBytes(partyId.rest, 2) IN IF ~partyRole.ok THEN Fail ELSE
    Ok([ partyId   |-> partyId.value,
         partyRole |-> partyRole.value ], partyRole.rest)

ZeroTradeBlocksPartyIdsGroup2 ==
    [ partyId   |-> [i \in 1 .. 50 |-> 0],
      partyRole |-> [i \in 1 .. 2 |-> 0] ]

(* Trade Blocks Party Ids Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksPartyIdsGroup2 ==
    { ZeroTradeBlocksPartyIdsGroup2 }
        \cup { [ZeroTradeBlocksPartyIdsGroup2 EXCEPT !.partyId = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksPartyIdsGroup2 EXCEPT !.partyRole = one] : one \in Sample(2) }

(* A run of Trade Blocks Party Ids Group, written one after another *)
RECURSIVE EncodeTradeBlocksPartyIdsGroup2List(_)
EncodeTradeBlocksPartyIdsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksPartyIdsGroup2(Head(messages)) \o EncodeTradeBlocksPartyIdsGroup2List(Tail(messages))

(* As many Trade Blocks Party Ids Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksPartyIdsGroup2List(_, _)
ReadTradeBlocksPartyIdsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksPartyIdsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksPartyIdsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Party Ids Group of each kind, for the lists that carry them *)
OneTradeBlocksPartyIdsGroup2 == { ZeroTradeBlocksPartyIdsGroup2 }

(***************************************************************************)
(* Trade Blocks Party Ids Groups                                           *)
(***************************************************************************)

TradeBlocksPartyIdsGroups2 ==
    [ blockLength              : Sample(2),
      tradeBlocksPartyIdsGroup : SampleLists(OneTradeBlocksPartyIdsGroup2) ]

EncodeTradeBlocksPartyIdsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksPartyIdsGroup), 1)
        \o EncodeTradeBlocksPartyIdsGroup2List(message.tradeBlocksPartyIdsGroup)

DecodeTradeBlocksPartyIdsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksPartyIdsGroup == ReadTradeBlocksPartyIdsGroup2List(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksPartyIdsGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         tradeBlocksPartyIdsGroup |-> tradeBlocksPartyIdsGroup.value ], tradeBlocksPartyIdsGroup.rest)

ZeroTradeBlocksPartyIdsGroups2 ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksPartyIdsGroup |-> << >> ]

(* Trade Blocks Party Ids Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksPartyIdsGroups2 ==
    { ZeroTradeBlocksPartyIdsGroups2 }
        \cup { [ZeroTradeBlocksPartyIdsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksPartyIdsGroups2 EXCEPT !.tradeBlocksPartyIdsGroup = one] : one \in SampleLists(OneTradeBlocksPartyIdsGroup2) }

(***************************************************************************)
(* Leg Maturity Month Year: 5 bytes                                        *)
(***************************************************************************)

LegMaturityMonthYear2 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeLegMaturityMonthYear2(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeLegMaturityMonthYear2(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroLegMaturityMonthYear2 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedLegMaturityMonthYear2 ==
    { ZeroLegMaturityMonthYear2 }
        \cup { [ZeroLegMaturityMonthYear2 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroLegMaturityMonthYear2 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroLegMaturityMonthYear2 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroLegMaturityMonthYear2 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Blocks Original Legs Group: 135 bytes                             *)
(***************************************************************************)

TradeBlocksOriginalLegsGroup2 ==
    [ legSymbol                : Sample(50),
      legSecurityId            : Sample(8),
      legSecurityGroup         : Sample(12),
      legId                    : Sample(17),
      legSecurityType          : Sample(9),
      legMaturityMonthYear     : LegMaturityMonthYear2,
      legMaturityDate          : Sample(2),
      legStrikePrice           : Sample(8),
      legUnitOfMeasure         : Sample(5),
      legUnitOfMeasureQty      : Sample(8),
      legSecurityExchange      : Sample(4),
      legRatioQty              : Sample(2),
      legSide                  : Sample(1),
      legPutOrCall             : Sample(1),
      legUnitOfMeasureCurrency : Sample(3) ]

EncodeTradeBlocksOriginalLegsGroup2(message) ==
    message.legSymbol
        \o message.legSecurityId
        \o message.legSecurityGroup
        \o message.legId
        \o message.legSecurityType
        \o EncodeLegMaturityMonthYear2(message.legMaturityMonthYear)
        \o message.legMaturityDate
        \o message.legStrikePrice
        \o message.legUnitOfMeasure
        \o message.legUnitOfMeasureQty
        \o message.legSecurityExchange
        \o message.legRatioQty
        \o message.legSide
        \o message.legPutOrCall
        \o message.legUnitOfMeasureCurrency

DecodeTradeBlocksOriginalLegsGroup2(bytes) ==
    LET legSymbol == ReadBytes(bytes, 50) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legSymbol.rest, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legSecurityGroup == ReadBytes(legSecurityId.rest, 12) IN IF ~legSecurityGroup.ok THEN Fail ELSE
    LET legId == ReadBytes(legSecurityGroup.rest, 17) IN IF ~legId.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legId.rest, 9) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legMaturityMonthYear == DecodeLegMaturityMonthYear2(legSecurityType.rest) IN IF ~legMaturityMonthYear.ok THEN Fail ELSE
    LET legMaturityDate == ReadBytes(legMaturityMonthYear.rest, 2) IN IF ~legMaturityDate.ok THEN Fail ELSE
    LET legStrikePrice == ReadBytes(legMaturityDate.rest, 8) IN IF ~legStrikePrice.ok THEN Fail ELSE
    LET legUnitOfMeasure == ReadBytes(legStrikePrice.rest, 5) IN IF ~legUnitOfMeasure.ok THEN Fail ELSE
    LET legUnitOfMeasureQty == ReadBytes(legUnitOfMeasure.rest, 8) IN IF ~legUnitOfMeasureQty.ok THEN Fail ELSE
    LET legSecurityExchange == ReadBytes(legUnitOfMeasureQty.rest, 4) IN IF ~legSecurityExchange.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSecurityExchange.rest, 2) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(legRatioQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legPutOrCall == ReadBytes(legSide.rest, 1) IN IF ~legPutOrCall.ok THEN Fail ELSE
    LET legUnitOfMeasureCurrency == ReadBytes(legPutOrCall.rest, 3) IN IF ~legUnitOfMeasureCurrency.ok THEN Fail ELSE
    Ok([ legSymbol                |-> legSymbol.value,
         legSecurityId            |-> legSecurityId.value,
         legSecurityGroup         |-> legSecurityGroup.value,
         legId                    |-> legId.value,
         legSecurityType          |-> legSecurityType.value,
         legMaturityMonthYear     |-> legMaturityMonthYear.value,
         legMaturityDate          |-> legMaturityDate.value,
         legStrikePrice           |-> legStrikePrice.value,
         legUnitOfMeasure         |-> legUnitOfMeasure.value,
         legUnitOfMeasureQty      |-> legUnitOfMeasureQty.value,
         legSecurityExchange      |-> legSecurityExchange.value,
         legRatioQty              |-> legRatioQty.value,
         legSide                  |-> legSide.value,
         legPutOrCall             |-> legPutOrCall.value,
         legUnitOfMeasureCurrency |-> legUnitOfMeasureCurrency.value ], legUnitOfMeasureCurrency.rest)

ZeroTradeBlocksOriginalLegsGroup2 ==
    [ legSymbol                |-> [i \in 1 .. 50 |-> 0],
      legSecurityId            |-> [i \in 1 .. 8 |-> 0],
      legSecurityGroup         |-> [i \in 1 .. 12 |-> 0],
      legId                    |-> [i \in 1 .. 17 |-> 0],
      legSecurityType          |-> [i \in 1 .. 9 |-> 0],
      legMaturityMonthYear     |-> ZeroLegMaturityMonthYear2,
      legMaturityDate          |-> [i \in 1 .. 2 |-> 0],
      legStrikePrice           |-> [i \in 1 .. 8 |-> 0],
      legUnitOfMeasure         |-> [i \in 1 .. 5 |-> 0],
      legUnitOfMeasureQty      |-> [i \in 1 .. 8 |-> 0],
      legSecurityExchange      |-> [i \in 1 .. 4 |-> 0],
      legRatioQty              |-> [i \in 1 .. 2 |-> 0],
      legSide                  |-> [i \in 1 .. 1 |-> 0],
      legPutOrCall             |-> [i \in 1 .. 1 |-> 0],
      legUnitOfMeasureCurrency |-> [i \in 1 .. 3 |-> 0] ]

(* Trade Blocks Original Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksOriginalLegsGroup2 ==
    { ZeroTradeBlocksOriginalLegsGroup2 }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legSymbol = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legSecurityGroup = one] : one \in Sample(12) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legId = one] : one \in Sample(17) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legSecurityType = one] : one \in Sample(9) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legMaturityMonthYear = one] : one \in CheckedLegMaturityMonthYear2 }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legMaturityDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legStrikePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legUnitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legUnitOfMeasureQty = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legSecurityExchange = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legRatioQty = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legPutOrCall = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksOriginalLegsGroup2 EXCEPT !.legUnitOfMeasureCurrency = one] : one \in Sample(3) }

(* A run of Trade Blocks Original Legs Group, written one after another *)
RECURSIVE EncodeTradeBlocksOriginalLegsGroup2List(_)
EncodeTradeBlocksOriginalLegsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksOriginalLegsGroup2(Head(messages)) \o EncodeTradeBlocksOriginalLegsGroup2List(Tail(messages))

(* As many Trade Blocks Original Legs Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksOriginalLegsGroup2List(_, _)
ReadTradeBlocksOriginalLegsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksOriginalLegsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksOriginalLegsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Original Legs Group of each kind, for the lists that carry them *)
OneTradeBlocksOriginalLegsGroup2 == { ZeroTradeBlocksOriginalLegsGroup2 }

(***************************************************************************)
(* Trade Blocks Original Legs Groups                                       *)
(***************************************************************************)

TradeBlocksOriginalLegsGroups2 ==
    [ blockLength                  : Sample(2),
      tradeBlocksOriginalLegsGroup : SampleLists(OneTradeBlocksOriginalLegsGroup2) ]

EncodeTradeBlocksOriginalLegsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksOriginalLegsGroup), 1)
        \o EncodeTradeBlocksOriginalLegsGroup2List(message.tradeBlocksOriginalLegsGroup)

DecodeTradeBlocksOriginalLegsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksOriginalLegsGroup == ReadTradeBlocksOriginalLegsGroup2List(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksOriginalLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength                  |-> blockLength.value,
         tradeBlocksOriginalLegsGroup |-> tradeBlocksOriginalLegsGroup.value ], tradeBlocksOriginalLegsGroup.rest)

ZeroTradeBlocksOriginalLegsGroups2 ==
    [ blockLength                  |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksOriginalLegsGroup |-> << >> ]

(* Trade Blocks Original Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksOriginalLegsGroups2 ==
    { ZeroTradeBlocksOriginalLegsGroups2 }
        \cup { [ZeroTradeBlocksOriginalLegsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksOriginalLegsGroups2 EXCEPT !.tradeBlocksOriginalLegsGroup = one] : one \in SampleLists(OneTradeBlocksOriginalLegsGroup2) }

(***************************************************************************)
(* Trade Blocks Legacy Group                                               *)
(***************************************************************************)

TradeBlocksLegacyGroup ==
    [ mdUpdateAction                : Sample(1),
      securityId                    : Sample(8),
      rptSeq                        : Sample(4),
      mdEntryPxOptional             : Sample(8),
      mdEntrySize                   : MdEntrySize,
      numberOfOrders                : Sample(4),
      tradeId                       : Sample(4),
      aggressorSide                 : Sample(1),
      symbol                        : Sample(50),
      securityGroup12               : Sample(12),
      securityType                  : Sample(9),
      securitySubType               : Sample(2),
      maturityMonthYear             : MaturityMonthYear2,
      securityExchange4             : Sample(4),
      maturityDate                  : Sample(2),
      unitOfMeasure                 : Sample(5),
      unitOfMeasureCurrency3        : Sample(3),
      unitOfMeasureQtyOptional      : Sample(8),
      couponRate                    : Sample(4),
      priceType                     : Sample(2),
      trdType                       : Sample(1),
      mdEntryId                     : Sample(26),
      putOrCall                     : Sample(1),
      strikePrice                   : Sample(8),
      restructuringType             : Sample(2),
      seniority                     : Sample(2),
      referenceId100                : Sample(100),
      strategyLinkId                : Sample(26),
      legRefId                      : Sample(17),
      blockUnderlyingsGroups        : BlockUnderlyingsGroups2,
      tradeBlocksPartyIdsGroups     : TradeBlocksPartyIdsGroups2,
      tradeBlocksOriginalLegsGroups : TradeBlocksOriginalLegsGroups2 ]

EncodeTradeBlocksLegacyGroup(message) ==
    message.mdUpdateAction
        \o message.securityId
        \o message.rptSeq
        \o message.mdEntryPxOptional
        \o EncodeMdEntrySize(message.mdEntrySize)
        \o message.numberOfOrders
        \o message.tradeId
        \o message.aggressorSide
        \o message.symbol
        \o message.securityGroup12
        \o message.securityType
        \o message.securitySubType
        \o EncodeMaturityMonthYear2(message.maturityMonthYear)
        \o message.securityExchange4
        \o message.maturityDate
        \o message.unitOfMeasure
        \o message.unitOfMeasureCurrency3
        \o message.unitOfMeasureQtyOptional
        \o message.couponRate
        \o message.priceType
        \o message.trdType
        \o message.mdEntryId
        \o message.putOrCall
        \o message.strikePrice
        \o message.restructuringType
        \o message.seniority
        \o message.referenceId100
        \o message.strategyLinkId
        \o message.legRefId
        \o EncodeBlockUnderlyingsGroups2(message.blockUnderlyingsGroups)
        \o EncodeTradeBlocksPartyIdsGroups2(message.tradeBlocksPartyIdsGroups)
        \o EncodeTradeBlocksOriginalLegsGroups2(message.tradeBlocksOriginalLegsGroups)

DecodeTradeBlocksLegacyGroup(bytes) ==
    LET mdUpdateAction == ReadBytes(bytes, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdUpdateAction.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPxOptional == ReadBytes(rptSeq.rest, 8) IN IF ~mdEntryPxOptional.ok THEN Fail ELSE
    LET mdEntrySize == DecodeMdEntrySize(mdEntryPxOptional.rest) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(mdEntrySize.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET tradeId == ReadBytes(numberOfOrders.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(tradeId.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET symbol == ReadBytes(aggressorSide.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityGroup12 == ReadBytes(symbol.rest, 12) IN IF ~securityGroup12.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityGroup12.rest, 9) IN IF ~securityType.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(securityType.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear2(securitySubType.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET securityExchange4 == ReadBytes(maturityMonthYear.rest, 4) IN IF ~securityExchange4.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityExchange4.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(maturityDate.rest, 5) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureCurrency3 == ReadBytes(unitOfMeasure.rest, 3) IN IF ~unitOfMeasureCurrency3.ok THEN Fail ELSE
    LET unitOfMeasureQtyOptional == ReadBytes(unitOfMeasureCurrency3.rest, 8) IN IF ~unitOfMeasureQtyOptional.ok THEN Fail ELSE
    LET couponRate == ReadBytes(unitOfMeasureQtyOptional.rest, 4) IN IF ~couponRate.ok THEN Fail ELSE
    LET priceType == ReadBytes(couponRate.rest, 2) IN IF ~priceType.ok THEN Fail ELSE
    LET trdType == ReadBytes(priceType.rest, 1) IN IF ~trdType.ok THEN Fail ELSE
    LET mdEntryId == ReadBytes(trdType.rest, 26) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(mdEntryId.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET strikePrice == ReadBytes(putOrCall.rest, 8) IN IF ~strikePrice.ok THEN Fail ELSE
    LET restructuringType == ReadBytes(strikePrice.rest, 2) IN IF ~restructuringType.ok THEN Fail ELSE
    LET seniority == ReadBytes(restructuringType.rest, 2) IN IF ~seniority.ok THEN Fail ELSE
    LET referenceId100 == ReadBytes(seniority.rest, 100) IN IF ~referenceId100.ok THEN Fail ELSE
    LET strategyLinkId == ReadBytes(referenceId100.rest, 26) IN IF ~strategyLinkId.ok THEN Fail ELSE
    LET legRefId == ReadBytes(strategyLinkId.rest, 17) IN IF ~legRefId.ok THEN Fail ELSE
    LET blockUnderlyingsGroups == DecodeBlockUnderlyingsGroups2(legRefId.rest) IN IF ~blockUnderlyingsGroups.ok THEN Fail ELSE
    LET tradeBlocksPartyIdsGroups == DecodeTradeBlocksPartyIdsGroups2(blockUnderlyingsGroups.rest) IN IF ~tradeBlocksPartyIdsGroups.ok THEN Fail ELSE
    LET tradeBlocksOriginalLegsGroups == DecodeTradeBlocksOriginalLegsGroups2(tradeBlocksPartyIdsGroups.rest) IN IF ~tradeBlocksOriginalLegsGroups.ok THEN Fail ELSE
    Ok([ mdUpdateAction                |-> mdUpdateAction.value,
         securityId                    |-> securityId.value,
         rptSeq                        |-> rptSeq.value,
         mdEntryPxOptional             |-> mdEntryPxOptional.value,
         mdEntrySize                   |-> mdEntrySize.value,
         numberOfOrders                |-> numberOfOrders.value,
         tradeId                       |-> tradeId.value,
         aggressorSide                 |-> aggressorSide.value,
         symbol                        |-> symbol.value,
         securityGroup12               |-> securityGroup12.value,
         securityType                  |-> securityType.value,
         securitySubType               |-> securitySubType.value,
         maturityMonthYear             |-> maturityMonthYear.value,
         securityExchange4             |-> securityExchange4.value,
         maturityDate                  |-> maturityDate.value,
         unitOfMeasure                 |-> unitOfMeasure.value,
         unitOfMeasureCurrency3        |-> unitOfMeasureCurrency3.value,
         unitOfMeasureQtyOptional      |-> unitOfMeasureQtyOptional.value,
         couponRate                    |-> couponRate.value,
         priceType                     |-> priceType.value,
         trdType                       |-> trdType.value,
         mdEntryId                     |-> mdEntryId.value,
         putOrCall                     |-> putOrCall.value,
         strikePrice                   |-> strikePrice.value,
         restructuringType             |-> restructuringType.value,
         seniority                     |-> seniority.value,
         referenceId100                |-> referenceId100.value,
         strategyLinkId                |-> strategyLinkId.value,
         legRefId                      |-> legRefId.value,
         blockUnderlyingsGroups        |-> blockUnderlyingsGroups.value,
         tradeBlocksPartyIdsGroups     |-> tradeBlocksPartyIdsGroups.value,
         tradeBlocksOriginalLegsGroups |-> tradeBlocksOriginalLegsGroups.value ], tradeBlocksOriginalLegsGroups.rest)

ZeroTradeBlocksLegacyGroup ==
    [ mdUpdateAction                |-> [i \in 1 .. 1 |-> 0],
      securityId                    |-> [i \in 1 .. 8 |-> 0],
      rptSeq                        |-> [i \in 1 .. 4 |-> 0],
      mdEntryPxOptional             |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize                   |-> ZeroMdEntrySize,
      numberOfOrders                |-> [i \in 1 .. 4 |-> 0],
      tradeId                       |-> [i \in 1 .. 4 |-> 0],
      aggressorSide                 |-> [i \in 1 .. 1 |-> 0],
      symbol                        |-> [i \in 1 .. 50 |-> 0],
      securityGroup12               |-> [i \in 1 .. 12 |-> 0],
      securityType                  |-> [i \in 1 .. 9 |-> 0],
      securitySubType               |-> [i \in 1 .. 2 |-> 0],
      maturityMonthYear             |-> ZeroMaturityMonthYear2,
      securityExchange4             |-> [i \in 1 .. 4 |-> 0],
      maturityDate                  |-> [i \in 1 .. 2 |-> 0],
      unitOfMeasure                 |-> [i \in 1 .. 5 |-> 0],
      unitOfMeasureCurrency3        |-> [i \in 1 .. 3 |-> 0],
      unitOfMeasureQtyOptional      |-> [i \in 1 .. 8 |-> 0],
      couponRate                    |-> [i \in 1 .. 4 |-> 0],
      priceType                     |-> [i \in 1 .. 2 |-> 0],
      trdType                       |-> [i \in 1 .. 1 |-> 0],
      mdEntryId                     |-> [i \in 1 .. 26 |-> 0],
      putOrCall                     |-> [i \in 1 .. 1 |-> 0],
      strikePrice                   |-> [i \in 1 .. 8 |-> 0],
      restructuringType             |-> [i \in 1 .. 2 |-> 0],
      seniority                     |-> [i \in 1 .. 2 |-> 0],
      referenceId100                |-> [i \in 1 .. 100 |-> 0],
      strategyLinkId                |-> [i \in 1 .. 26 |-> 0],
      legRefId                      |-> [i \in 1 .. 17 |-> 0],
      blockUnderlyingsGroups        |-> ZeroBlockUnderlyingsGroups2,
      tradeBlocksPartyIdsGroups     |-> ZeroTradeBlocksPartyIdsGroups2,
      tradeBlocksOriginalLegsGroups |-> ZeroTradeBlocksOriginalLegsGroups2 ]

(* Trade Blocks Legacy Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksLegacyGroup ==
    { ZeroTradeBlocksLegacyGroup }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.mdEntryPxOptional = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.mdEntrySize = one] : one \in CheckedMdEntrySize }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.securityGroup12 = one] : one \in Sample(12) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.securityType = one] : one \in Sample(9) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear2 }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.securityExchange4 = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.unitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.unitOfMeasureCurrency3 = one] : one \in Sample(3) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.unitOfMeasureQtyOptional = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.couponRate = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.priceType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.trdType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.mdEntryId = one] : one \in Sample(26) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.strikePrice = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.restructuringType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.seniority = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.referenceId100 = one] : one \in Sample(100) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.strategyLinkId = one] : one \in Sample(26) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.legRefId = one] : one \in Sample(17) }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.blockUnderlyingsGroups = one] : one \in CheckedBlockUnderlyingsGroups2 }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.tradeBlocksPartyIdsGroups = one] : one \in CheckedTradeBlocksPartyIdsGroups2 }
        \cup { [ZeroTradeBlocksLegacyGroup EXCEPT !.tradeBlocksOriginalLegsGroups = one] : one \in CheckedTradeBlocksOriginalLegsGroups2 }

(* A run of Trade Blocks Legacy Group, written one after another *)
RECURSIVE EncodeTradeBlocksLegacyGroupList(_)
EncodeTradeBlocksLegacyGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksLegacyGroup(Head(messages)) \o EncodeTradeBlocksLegacyGroupList(Tail(messages))

(* As many Trade Blocks Legacy Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksLegacyGroupList(_, _)
ReadTradeBlocksLegacyGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksLegacyGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksLegacyGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Legacy Group of each kind, for the lists that carry them *)
OneTradeBlocksLegacyGroup == { ZeroTradeBlocksLegacyGroup }

(***************************************************************************)
(* Trade Blocks Legacy Groups                                              *)
(***************************************************************************)

TradeBlocksLegacyGroups ==
    [ blockLength            : Sample(2),
      tradeBlocksLegacyGroup : SampleLists(OneTradeBlocksLegacyGroup) ]

EncodeTradeBlocksLegacyGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksLegacyGroup), 1)
        \o EncodeTradeBlocksLegacyGroupList(message.tradeBlocksLegacyGroup)

DecodeTradeBlocksLegacyGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksLegacyGroup == ReadTradeBlocksLegacyGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksLegacyGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         tradeBlocksLegacyGroup |-> tradeBlocksLegacyGroup.value ], tradeBlocksLegacyGroup.rest)

ZeroTradeBlocksLegacyGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksLegacyGroup |-> << >> ]

(* Trade Blocks Legacy Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksLegacyGroups ==
    { ZeroTradeBlocksLegacyGroups }
        \cup { [ZeroTradeBlocksLegacyGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegacyGroups EXCEPT !.tradeBlocksLegacyGroup = one] : one \in SampleLists(OneTradeBlocksLegacyGroup) }

(***************************************************************************)
(* Md Incremental Refresh Trade Blocks Legacy                              *)
(***************************************************************************)

MdIncrementalRefreshTradeBlocksLegacy ==
    [ transactTimeOptional    : Sample(8),
      matchEventIndicator     : Sample(1),
      batchTotalMessages      : Sample(2),
      tradeDate               : Sample(2),
      tradeBlocksLegacyGroups : TradeBlocksLegacyGroups ]

EncodeMdIncrementalRefreshTradeBlocksLegacy(message) ==
    message.transactTimeOptional
        \o message.matchEventIndicator
        \o message.batchTotalMessages
        \o message.tradeDate
        \o EncodeTradeBlocksLegacyGroups(message.tradeBlocksLegacyGroups)

DecodeMdIncrementalRefreshTradeBlocksLegacy(bytes) ==
    LET transactTimeOptional == ReadBytes(bytes, 8) IN IF ~transactTimeOptional.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTimeOptional.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessages == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessages.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(batchTotalMessages.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradeBlocksLegacyGroups == DecodeTradeBlocksLegacyGroups(tradeDate.rest) IN IF ~tradeBlocksLegacyGroups.ok THEN Fail ELSE
    Ok([ transactTimeOptional    |-> transactTimeOptional.value,
         matchEventIndicator     |-> matchEventIndicator.value,
         batchTotalMessages      |-> batchTotalMessages.value,
         tradeDate               |-> tradeDate.value,
         tradeBlocksLegacyGroups |-> tradeBlocksLegacyGroups.value ], tradeBlocksLegacyGroups.rest)

ZeroMdIncrementalRefreshTradeBlocksLegacy ==
    [ transactTimeOptional    |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator     |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessages      |-> [i \in 1 .. 2 |-> 0],
      tradeDate               |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksLegacyGroups |-> ZeroTradeBlocksLegacyGroups ]

(* Md Incremental Refresh Trade Blocks Legacy at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshTradeBlocksLegacy ==
    { ZeroMdIncrementalRefreshTradeBlocksLegacy }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksLegacy EXCEPT !.transactTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksLegacy EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksLegacy EXCEPT !.batchTotalMessages = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksLegacy EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocksLegacy EXCEPT !.tradeBlocksLegacyGroups = one] : one \in CheckedTradeBlocksLegacyGroups }

(***************************************************************************)
(* Md Entry Px Decimal: 9 bytes                                            *)
(***************************************************************************)

MdEntryPxDecimal2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeMdEntryPxDecimal2(message) ==
    message.mantissa
        \o message.exponent

DecodeMdEntryPxDecimal2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroMdEntryPxDecimal2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Px Decimal at zero, then each field in turn at the values it is checked at *)
CheckedMdEntryPxDecimal2 ==
    { ZeroMdEntryPxDecimal2 }
        \cup { [ZeroMdEntryPxDecimal2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMdEntryPxDecimal2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Cal Fut Px: 9 bytes                                                     *)
(***************************************************************************)

CalFutPx ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeCalFutPx(message) ==
    message.mantissa
        \o message.exponent

DecodeCalFutPx(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroCalFutPx ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Cal Fut Px at zero, then each field in turn at the values it is checked at *)
CheckedCalFutPx ==
    { ZeroCalFutPx }
        \cup { [ZeroCalFutPx EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroCalFutPx EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Eris Security Alt Id Group: 27 bytes                                    *)
(***************************************************************************)

ErisSecurityAltIdGroup ==
    [ securityAltId       : Sample(26),
      securityAltIdSource : Sample(1) ]

EncodeErisSecurityAltIdGroup(message) ==
    message.securityAltId
        \o message.securityAltIdSource

DecodeErisSecurityAltIdGroup(bytes) ==
    LET securityAltId == ReadBytes(bytes, 26) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId.rest, 1) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    Ok([ securityAltId       |-> securityAltId.value,
         securityAltIdSource |-> securityAltIdSource.value ], securityAltIdSource.rest)

ZeroErisSecurityAltIdGroup ==
    [ securityAltId       |-> [i \in 1 .. 26 |-> 0],
      securityAltIdSource |-> [i \in 1 .. 1 |-> 0] ]

(* Eris Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedErisSecurityAltIdGroup ==
    { ZeroErisSecurityAltIdGroup }
        \cup { [ZeroErisSecurityAltIdGroup EXCEPT !.securityAltId = one] : one \in Sample(26) }
        \cup { [ZeroErisSecurityAltIdGroup EXCEPT !.securityAltIdSource = one] : one \in Sample(1) }

(* A run of Eris Security Alt Id Group, written one after another *)
RECURSIVE EncodeErisSecurityAltIdGroupList(_)
EncodeErisSecurityAltIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisSecurityAltIdGroup(Head(messages)) \o EncodeErisSecurityAltIdGroupList(Tail(messages))

(* As many Eris Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadErisSecurityAltIdGroupList(_, _)
ReadErisSecurityAltIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisSecurityAltIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisSecurityAltIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Security Alt Id Group of each kind, for the lists that carry them *)
OneErisSecurityAltIdGroup == { ZeroErisSecurityAltIdGroup }

(***************************************************************************)
(* Eris Security Alt Id Groups                                             *)
(***************************************************************************)

ErisSecurityAltIdGroups ==
    [ blockLength            : Sample(2),
      erisSecurityAltIdGroup : SampleLists(OneErisSecurityAltIdGroup) ]

EncodeErisSecurityAltIdGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisSecurityAltIdGroup), 1)
        \o EncodeErisSecurityAltIdGroupList(message.erisSecurityAltIdGroup)

DecodeErisSecurityAltIdGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisSecurityAltIdGroup == ReadErisSecurityAltIdGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~erisSecurityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         erisSecurityAltIdGroup |-> erisSecurityAltIdGroup.value ], erisSecurityAltIdGroup.rest)

ZeroErisSecurityAltIdGroups ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      erisSecurityAltIdGroup |-> << >> ]

(* Eris Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisSecurityAltIdGroups ==
    { ZeroErisSecurityAltIdGroups }
        \cup { [ZeroErisSecurityAltIdGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisSecurityAltIdGroups EXCEPT !.erisSecurityAltIdGroup = one] : one \in SampleLists(OneErisSecurityAltIdGroup) }

(***************************************************************************)
(* Incremental Refresh Eris Events Group: 9 bytes                          *)
(***************************************************************************)

IncrementalRefreshErisEventsGroup ==
    [ eventType         : Sample(1),
      eventTimeOptional : Sample(8) ]

EncodeIncrementalRefreshErisEventsGroup(message) ==
    message.eventType
        \o message.eventTimeOptional

DecodeIncrementalRefreshErisEventsGroup(bytes) ==
    LET eventType == ReadBytes(bytes, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET eventTimeOptional == ReadBytes(eventType.rest, 8) IN IF ~eventTimeOptional.ok THEN Fail ELSE
    Ok([ eventType         |-> eventType.value,
         eventTimeOptional |-> eventTimeOptional.value ], eventTimeOptional.rest)

ZeroIncrementalRefreshErisEventsGroup ==
    [ eventType         |-> [i \in 1 .. 1 |-> 0],
      eventTimeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Incremental Refresh Eris Events Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshErisEventsGroup ==
    { ZeroIncrementalRefreshErisEventsGroup }
        \cup { [ZeroIncrementalRefreshErisEventsGroup EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshErisEventsGroup EXCEPT !.eventTimeOptional = one] : one \in Sample(8) }

(* A run of Incremental Refresh Eris Events Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshErisEventsGroupList(_)
EncodeIncrementalRefreshErisEventsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshErisEventsGroup(Head(messages)) \o EncodeIncrementalRefreshErisEventsGroupList(Tail(messages))

(* As many Incremental Refresh Eris Events Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshErisEventsGroupList(_, _)
ReadIncrementalRefreshErisEventsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshErisEventsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshErisEventsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Eris Events Group of each kind, for the lists that carry them *)
OneIncrementalRefreshErisEventsGroup == { ZeroIncrementalRefreshErisEventsGroup }

(***************************************************************************)
(* Incremental Refresh Eris Events Groups                                  *)
(***************************************************************************)

IncrementalRefreshErisEventsGroups ==
    [ blockLength                       : Sample(2),
      incrementalRefreshErisEventsGroup : SampleLists(OneIncrementalRefreshErisEventsGroup) ]

EncodeIncrementalRefreshErisEventsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshErisEventsGroup), 1)
        \o EncodeIncrementalRefreshErisEventsGroupList(message.incrementalRefreshErisEventsGroup)

DecodeIncrementalRefreshErisEventsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET incrementalRefreshErisEventsGroup == ReadIncrementalRefreshErisEventsGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~incrementalRefreshErisEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength                       |-> blockLength.value,
         incrementalRefreshErisEventsGroup |-> incrementalRefreshErisEventsGroup.value ], incrementalRefreshErisEventsGroup.rest)

ZeroIncrementalRefreshErisEventsGroups ==
    [ blockLength                       |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshErisEventsGroup |-> << >> ]

(* Incremental Refresh Eris Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshErisEventsGroups ==
    { ZeroIncrementalRefreshErisEventsGroups }
        \cup { [ZeroIncrementalRefreshErisEventsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshErisEventsGroups EXCEPT !.incrementalRefreshErisEventsGroup = one] : one \in SampleLists(OneIncrementalRefreshErisEventsGroup) }

(***************************************************************************)
(* Eris Original Group                                                     *)
(***************************************************************************)

ErisOriginalGroup ==
    [ mdUpdateActionChar                 : Sample(1),
      mdEntryType                        : Sample(1),
      rptSeq                             : Sample(4),
      mdEntryPxDecimal                   : MdEntryPxDecimal2,
      mdEntrySizeOptional                : Sample(8),
      calFutPx                           : CalFutPx,
      mdEntryPositionNo                  : Sample(4),
      numberOfOrders                     : Sample(4),
      tradeId                            : Sample(4),
      aggressorSide                      : Sample(1),
      symbol                             : Sample(50),
      securityGroup26                    : Sample(26),
      securityType                       : Sample(9),
      securityExchange                   : Sample(4),
      productOptional                    : Sample(1),
      maturityDate                       : Sample(2),
      referenceId50                      : Sample(50),
      erisSecurityAltIdGroups            : ErisSecurityAltIdGroups,
      incrementalRefreshErisEventsGroups : IncrementalRefreshErisEventsGroups ]

EncodeErisOriginalGroup(message) ==
    message.mdUpdateActionChar
        \o message.mdEntryType
        \o message.rptSeq
        \o EncodeMdEntryPxDecimal2(message.mdEntryPxDecimal)
        \o message.mdEntrySizeOptional
        \o EncodeCalFutPx(message.calFutPx)
        \o message.mdEntryPositionNo
        \o message.numberOfOrders
        \o message.tradeId
        \o message.aggressorSide
        \o message.symbol
        \o message.securityGroup26
        \o message.securityType
        \o message.securityExchange
        \o message.productOptional
        \o message.maturityDate
        \o message.referenceId50
        \o EncodeErisSecurityAltIdGroups(message.erisSecurityAltIdGroups)
        \o EncodeIncrementalRefreshErisEventsGroups(message.incrementalRefreshErisEventsGroups)

DecodeErisOriginalGroup(bytes) ==
    LET mdUpdateActionChar == ReadBytes(bytes, 1) IN IF ~mdUpdateActionChar.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdUpdateActionChar.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryType.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPxDecimal == DecodeMdEntryPxDecimal2(rptSeq.rest) IN IF ~mdEntryPxDecimal.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPxDecimal.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET calFutPx == DecodeCalFutPx(mdEntrySizeOptional.rest) IN IF ~calFutPx.ok THEN Fail ELSE
    LET mdEntryPositionNo == ReadBytes(calFutPx.rest, 4) IN IF ~mdEntryPositionNo.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(mdEntryPositionNo.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET tradeId == ReadBytes(numberOfOrders.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(tradeId.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET symbol == ReadBytes(aggressorSide.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityGroup26 == ReadBytes(symbol.rest, 26) IN IF ~securityGroup26.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityGroup26.rest, 9) IN IF ~securityType.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(securityType.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET productOptional == ReadBytes(securityExchange.rest, 1) IN IF ~productOptional.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(productOptional.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET referenceId50 == ReadBytes(maturityDate.rest, 50) IN IF ~referenceId50.ok THEN Fail ELSE
    LET erisSecurityAltIdGroups == DecodeErisSecurityAltIdGroups(referenceId50.rest) IN IF ~erisSecurityAltIdGroups.ok THEN Fail ELSE
    LET incrementalRefreshErisEventsGroups == DecodeIncrementalRefreshErisEventsGroups(erisSecurityAltIdGroups.rest) IN IF ~incrementalRefreshErisEventsGroups.ok THEN Fail ELSE
    Ok([ mdUpdateActionChar                 |-> mdUpdateActionChar.value,
         mdEntryType                        |-> mdEntryType.value,
         rptSeq                             |-> rptSeq.value,
         mdEntryPxDecimal                   |-> mdEntryPxDecimal.value,
         mdEntrySizeOptional                |-> mdEntrySizeOptional.value,
         calFutPx                           |-> calFutPx.value,
         mdEntryPositionNo                  |-> mdEntryPositionNo.value,
         numberOfOrders                     |-> numberOfOrders.value,
         tradeId                            |-> tradeId.value,
         aggressorSide                      |-> aggressorSide.value,
         symbol                             |-> symbol.value,
         securityGroup26                    |-> securityGroup26.value,
         securityType                       |-> securityType.value,
         securityExchange                   |-> securityExchange.value,
         productOptional                    |-> productOptional.value,
         maturityDate                       |-> maturityDate.value,
         referenceId50                      |-> referenceId50.value,
         erisSecurityAltIdGroups            |-> erisSecurityAltIdGroups.value,
         incrementalRefreshErisEventsGroups |-> incrementalRefreshErisEventsGroups.value ], incrementalRefreshErisEventsGroups.rest)

ZeroErisOriginalGroup ==
    [ mdUpdateActionChar                 |-> [i \in 1 .. 1 |-> 0],
      mdEntryType                        |-> [i \in 1 .. 1 |-> 0],
      rptSeq                             |-> [i \in 1 .. 4 |-> 0],
      mdEntryPxDecimal                   |-> ZeroMdEntryPxDecimal2,
      mdEntrySizeOptional                |-> [i \in 1 .. 8 |-> 0],
      calFutPx                           |-> ZeroCalFutPx,
      mdEntryPositionNo                  |-> [i \in 1 .. 4 |-> 0],
      numberOfOrders                     |-> [i \in 1 .. 4 |-> 0],
      tradeId                            |-> [i \in 1 .. 4 |-> 0],
      aggressorSide                      |-> [i \in 1 .. 1 |-> 0],
      symbol                             |-> [i \in 1 .. 50 |-> 0],
      securityGroup26                    |-> [i \in 1 .. 26 |-> 0],
      securityType                       |-> [i \in 1 .. 9 |-> 0],
      securityExchange                   |-> [i \in 1 .. 4 |-> 0],
      productOptional                    |-> [i \in 1 .. 1 |-> 0],
      maturityDate                       |-> [i \in 1 .. 2 |-> 0],
      referenceId50                      |-> [i \in 1 .. 50 |-> 0],
      erisSecurityAltIdGroups            |-> ZeroErisSecurityAltIdGroups,
      incrementalRefreshErisEventsGroups |-> ZeroIncrementalRefreshErisEventsGroups ]

(* Eris Original Group at zero, then each field in turn at the values it is checked at *)
CheckedErisOriginalGroup ==
    { ZeroErisOriginalGroup }
        \cup { [ZeroErisOriginalGroup EXCEPT !.mdUpdateActionChar = one] : one \in Sample(1) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.mdEntryPxDecimal = one] : one \in CheckedMdEntryPxDecimal2 }
        \cup { [ZeroErisOriginalGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.calFutPx = one] : one \in CheckedCalFutPx }
        \cup { [ZeroErisOriginalGroup EXCEPT !.mdEntryPositionNo = one] : one \in Sample(4) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.securityGroup26 = one] : one \in Sample(26) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.securityType = one] : one \in Sample(9) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.productOptional = one] : one \in Sample(1) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.referenceId50 = one] : one \in Sample(50) }
        \cup { [ZeroErisOriginalGroup EXCEPT !.erisSecurityAltIdGroups = one] : one \in CheckedErisSecurityAltIdGroups }
        \cup { [ZeroErisOriginalGroup EXCEPT !.incrementalRefreshErisEventsGroups = one] : one \in CheckedIncrementalRefreshErisEventsGroups }

(* A run of Eris Original Group, written one after another *)
RECURSIVE EncodeErisOriginalGroupList(_)
EncodeErisOriginalGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisOriginalGroup(Head(messages)) \o EncodeErisOriginalGroupList(Tail(messages))

(* As many Eris Original Group as the field that counts them says *)
RECURSIVE ReadErisOriginalGroupList(_, _)
ReadErisOriginalGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisOriginalGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisOriginalGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Original Group of each kind, for the lists that carry them *)
OneErisOriginalGroup == { ZeroErisOriginalGroup }

(***************************************************************************)
(* Eris Original Groups                                                    *)
(***************************************************************************)

ErisOriginalGroups ==
    [ blockLength       : Sample(2),
      erisOriginalGroup : SampleLists(OneErisOriginalGroup) ]

EncodeErisOriginalGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisOriginalGroup), 1)
        \o EncodeErisOriginalGroupList(message.erisOriginalGroup)

DecodeErisOriginalGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisOriginalGroup == ReadErisOriginalGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~erisOriginalGroup.ok THEN Fail ELSE
    Ok([ blockLength       |-> blockLength.value,
         erisOriginalGroup |-> erisOriginalGroup.value ], erisOriginalGroup.rest)

ZeroErisOriginalGroups ==
    [ blockLength       |-> [i \in 1 .. 2 |-> 0],
      erisOriginalGroup |-> << >> ]

(* Eris Original Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisOriginalGroups ==
    { ZeroErisOriginalGroups }
        \cup { [ZeroErisOriginalGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisOriginalGroups EXCEPT !.erisOriginalGroup = one] : one \in SampleLists(OneErisOriginalGroup) }

(***************************************************************************)
(* Md Incremental Refresh Eris Original                                    *)
(***************************************************************************)

MdIncrementalRefreshErisOriginal ==
    [ transactTime               : Sample(8),
      matchEventIndicator        : Sample(1),
      batchTotalMessagesOptional : Sample(2),
      erisOriginalGroups         : ErisOriginalGroups ]

EncodeMdIncrementalRefreshErisOriginal(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.batchTotalMessagesOptional
        \o EncodeErisOriginalGroups(message.erisOriginalGroups)

DecodeMdIncrementalRefreshErisOriginal(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessagesOptional == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessagesOptional.ok THEN Fail ELSE
    LET erisOriginalGroups == DecodeErisOriginalGroups(batchTotalMessagesOptional.rest) IN IF ~erisOriginalGroups.ok THEN Fail ELSE
    Ok([ transactTime               |-> transactTime.value,
         matchEventIndicator        |-> matchEventIndicator.value,
         batchTotalMessagesOptional |-> batchTotalMessagesOptional.value,
         erisOriginalGroups         |-> erisOriginalGroups.value ], erisOriginalGroups.rest)

ZeroMdIncrementalRefreshErisOriginal ==
    [ transactTime               |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator        |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessagesOptional |-> [i \in 1 .. 2 |-> 0],
      erisOriginalGroups         |-> ZeroErisOriginalGroups ]

(* Md Incremental Refresh Eris Original at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshErisOriginal ==
    { ZeroMdIncrementalRefreshErisOriginal }
        \cup { [ZeroMdIncrementalRefreshErisOriginal EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshErisOriginal EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshErisOriginal EXCEPT !.batchTotalMessagesOptional = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshErisOriginal EXCEPT !.erisOriginalGroups = one] : one \in CheckedErisOriginalGroups }

(***************************************************************************)
(* Md Entry Px Decimal: 9 bytes                                            *)
(***************************************************************************)

MdEntryPxDecimal3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeMdEntryPxDecimal3(message) ==
    message.mantissa
        \o message.exponent

DecodeMdEntryPxDecimal3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroMdEntryPxDecimal3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Px Decimal at zero, then each field in turn at the values it is checked at *)
CheckedMdEntryPxDecimal3 ==
    { ZeroMdEntryPxDecimal3 }
        \cup { [ZeroMdEntryPxDecimal3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMdEntryPxDecimal3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Cal Fut Px: 9 bytes                                                     *)
(***************************************************************************)

CalFutPx2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeCalFutPx2(message) ==
    message.mantissa
        \o message.exponent

DecodeCalFutPx2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroCalFutPx2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Cal Fut Px at zero, then each field in turn at the values it is checked at *)
CheckedCalFutPx2 ==
    { ZeroCalFutPx2 }
        \cup { [ZeroCalFutPx2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroCalFutPx2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Eris Security Alt Id Group: 27 bytes                                    *)
(***************************************************************************)

ErisSecurityAltIdGroup2 ==
    [ securityAltId       : Sample(26),
      securityAltIdSource : Sample(1) ]

EncodeErisSecurityAltIdGroup2(message) ==
    message.securityAltId
        \o message.securityAltIdSource

DecodeErisSecurityAltIdGroup2(bytes) ==
    LET securityAltId == ReadBytes(bytes, 26) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId.rest, 1) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    Ok([ securityAltId       |-> securityAltId.value,
         securityAltIdSource |-> securityAltIdSource.value ], securityAltIdSource.rest)

ZeroErisSecurityAltIdGroup2 ==
    [ securityAltId       |-> [i \in 1 .. 26 |-> 0],
      securityAltIdSource |-> [i \in 1 .. 1 |-> 0] ]

(* Eris Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedErisSecurityAltIdGroup2 ==
    { ZeroErisSecurityAltIdGroup2 }
        \cup { [ZeroErisSecurityAltIdGroup2 EXCEPT !.securityAltId = one] : one \in Sample(26) }
        \cup { [ZeroErisSecurityAltIdGroup2 EXCEPT !.securityAltIdSource = one] : one \in Sample(1) }

(* A run of Eris Security Alt Id Group, written one after another *)
RECURSIVE EncodeErisSecurityAltIdGroup2List(_)
EncodeErisSecurityAltIdGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisSecurityAltIdGroup2(Head(messages)) \o EncodeErisSecurityAltIdGroup2List(Tail(messages))

(* As many Eris Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadErisSecurityAltIdGroup2List(_, _)
ReadErisSecurityAltIdGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisSecurityAltIdGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisSecurityAltIdGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Security Alt Id Group of each kind, for the lists that carry them *)
OneErisSecurityAltIdGroup2 == { ZeroErisSecurityAltIdGroup2 }

(***************************************************************************)
(* Eris Security Alt Id Groups                                             *)
(***************************************************************************)

ErisSecurityAltIdGroups2 ==
    [ blockLength            : Sample(2),
      erisSecurityAltIdGroup : SampleLists(OneErisSecurityAltIdGroup2) ]

EncodeErisSecurityAltIdGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisSecurityAltIdGroup), 1)
        \o EncodeErisSecurityAltIdGroup2List(message.erisSecurityAltIdGroup)

DecodeErisSecurityAltIdGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisSecurityAltIdGroup == ReadErisSecurityAltIdGroup2List(numInGroup8.rest, numInGroup8.value) IN IF ~erisSecurityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         erisSecurityAltIdGroup |-> erisSecurityAltIdGroup.value ], erisSecurityAltIdGroup.rest)

ZeroErisSecurityAltIdGroups2 ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      erisSecurityAltIdGroup |-> << >> ]

(* Eris Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisSecurityAltIdGroups2 ==
    { ZeroErisSecurityAltIdGroups2 }
        \cup { [ZeroErisSecurityAltIdGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisSecurityAltIdGroups2 EXCEPT !.erisSecurityAltIdGroup = one] : one \in SampleLists(OneErisSecurityAltIdGroup2) }

(***************************************************************************)
(* Incremental Refresh Eris Events Group: 9 bytes                          *)
(***************************************************************************)

IncrementalRefreshErisEventsGroup2 ==
    [ eventType         : Sample(1),
      eventTimeOptional : Sample(8) ]

EncodeIncrementalRefreshErisEventsGroup2(message) ==
    message.eventType
        \o message.eventTimeOptional

DecodeIncrementalRefreshErisEventsGroup2(bytes) ==
    LET eventType == ReadBytes(bytes, 1) IN IF ~eventType.ok THEN Fail ELSE
    LET eventTimeOptional == ReadBytes(eventType.rest, 8) IN IF ~eventTimeOptional.ok THEN Fail ELSE
    Ok([ eventType         |-> eventType.value,
         eventTimeOptional |-> eventTimeOptional.value ], eventTimeOptional.rest)

ZeroIncrementalRefreshErisEventsGroup2 ==
    [ eventType         |-> [i \in 1 .. 1 |-> 0],
      eventTimeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Incremental Refresh Eris Events Group at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshErisEventsGroup2 ==
    { ZeroIncrementalRefreshErisEventsGroup2 }
        \cup { [ZeroIncrementalRefreshErisEventsGroup2 EXCEPT !.eventType = one] : one \in Sample(1) }
        \cup { [ZeroIncrementalRefreshErisEventsGroup2 EXCEPT !.eventTimeOptional = one] : one \in Sample(8) }

(* A run of Incremental Refresh Eris Events Group, written one after another *)
RECURSIVE EncodeIncrementalRefreshErisEventsGroup2List(_)
EncodeIncrementalRefreshErisEventsGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeIncrementalRefreshErisEventsGroup2(Head(messages)) \o EncodeIncrementalRefreshErisEventsGroup2List(Tail(messages))

(* As many Incremental Refresh Eris Events Group as the field that counts them says *)
RECURSIVE ReadIncrementalRefreshErisEventsGroup2List(_, _)
ReadIncrementalRefreshErisEventsGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeIncrementalRefreshErisEventsGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadIncrementalRefreshErisEventsGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Incremental Refresh Eris Events Group of each kind, for the lists that carry them *)
OneIncrementalRefreshErisEventsGroup2 == { ZeroIncrementalRefreshErisEventsGroup2 }

(***************************************************************************)
(* Incremental Refresh Eris Events Groups                                  *)
(***************************************************************************)

IncrementalRefreshErisEventsGroups2 ==
    [ blockLength                       : Sample(2),
      incrementalRefreshErisEventsGroup : SampleLists(OneIncrementalRefreshErisEventsGroup2) ]

EncodeIncrementalRefreshErisEventsGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.incrementalRefreshErisEventsGroup), 1)
        \o EncodeIncrementalRefreshErisEventsGroup2List(message.incrementalRefreshErisEventsGroup)

DecodeIncrementalRefreshErisEventsGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET incrementalRefreshErisEventsGroup == ReadIncrementalRefreshErisEventsGroup2List(numInGroup8.rest, numInGroup8.value) IN IF ~incrementalRefreshErisEventsGroup.ok THEN Fail ELSE
    Ok([ blockLength                       |-> blockLength.value,
         incrementalRefreshErisEventsGroup |-> incrementalRefreshErisEventsGroup.value ], incrementalRefreshErisEventsGroup.rest)

ZeroIncrementalRefreshErisEventsGroups2 ==
    [ blockLength                       |-> [i \in 1 .. 2 |-> 0],
      incrementalRefreshErisEventsGroup |-> << >> ]

(* Incremental Refresh Eris Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedIncrementalRefreshErisEventsGroups2 ==
    { ZeroIncrementalRefreshErisEventsGroups2 }
        \cup { [ZeroIncrementalRefreshErisEventsGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroIncrementalRefreshErisEventsGroups2 EXCEPT !.incrementalRefreshErisEventsGroup = one] : one \in SampleLists(OneIncrementalRefreshErisEventsGroup2) }

(***************************************************************************)
(* Eris Group                                                              *)
(***************************************************************************)

ErisGroup ==
    [ mdUpdateActionChar                 : Sample(1),
      mdEntryType                        : Sample(1),
      rptSeq                             : Sample(4),
      mdEntryPxDecimal                   : MdEntryPxDecimal3,
      mdEntrySizeOptional                : Sample(8),
      calFutPx                           : CalFutPx2,
      mdEntryPositionNo                  : Sample(4),
      numberOfOrders                     : Sample(4),
      tradeId                            : Sample(4),
      aggressorSide                      : Sample(1),
      symbol                             : Sample(50),
      securityGroup26                    : Sample(26),
      securityType                       : Sample(9),
      securityExchange                   : Sample(4),
      productOptional                    : Sample(1),
      maturityDate                       : Sample(2),
      referenceId50                      : Sample(50),
      mdQuoteType                        : Sample(1),
      erisSecurityAltIdGroups            : ErisSecurityAltIdGroups2,
      incrementalRefreshErisEventsGroups : IncrementalRefreshErisEventsGroups2 ]

EncodeErisGroup(message) ==
    message.mdUpdateActionChar
        \o message.mdEntryType
        \o message.rptSeq
        \o EncodeMdEntryPxDecimal3(message.mdEntryPxDecimal)
        \o message.mdEntrySizeOptional
        \o EncodeCalFutPx2(message.calFutPx)
        \o message.mdEntryPositionNo
        \o message.numberOfOrders
        \o message.tradeId
        \o message.aggressorSide
        \o message.symbol
        \o message.securityGroup26
        \o message.securityType
        \o message.securityExchange
        \o message.productOptional
        \o message.maturityDate
        \o message.referenceId50
        \o message.mdQuoteType
        \o EncodeErisSecurityAltIdGroups2(message.erisSecurityAltIdGroups)
        \o EncodeIncrementalRefreshErisEventsGroups2(message.incrementalRefreshErisEventsGroups)

DecodeErisGroup(bytes) ==
    LET mdUpdateActionChar == ReadBytes(bytes, 1) IN IF ~mdUpdateActionChar.ok THEN Fail ELSE
    LET mdEntryType == ReadBytes(mdUpdateActionChar.rest, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryType.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPxDecimal == DecodeMdEntryPxDecimal3(rptSeq.rest) IN IF ~mdEntryPxDecimal.ok THEN Fail ELSE
    LET mdEntrySizeOptional == ReadBytes(mdEntryPxDecimal.rest, 8) IN IF ~mdEntrySizeOptional.ok THEN Fail ELSE
    LET calFutPx == DecodeCalFutPx2(mdEntrySizeOptional.rest) IN IF ~calFutPx.ok THEN Fail ELSE
    LET mdEntryPositionNo == ReadBytes(calFutPx.rest, 4) IN IF ~mdEntryPositionNo.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(mdEntryPositionNo.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET tradeId == ReadBytes(numberOfOrders.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(tradeId.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET symbol == ReadBytes(aggressorSide.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityGroup26 == ReadBytes(symbol.rest, 26) IN IF ~securityGroup26.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityGroup26.rest, 9) IN IF ~securityType.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(securityType.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET productOptional == ReadBytes(securityExchange.rest, 1) IN IF ~productOptional.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(productOptional.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET referenceId50 == ReadBytes(maturityDate.rest, 50) IN IF ~referenceId50.ok THEN Fail ELSE
    LET mdQuoteType == ReadBytes(referenceId50.rest, 1) IN IF ~mdQuoteType.ok THEN Fail ELSE
    LET erisSecurityAltIdGroups == DecodeErisSecurityAltIdGroups2(mdQuoteType.rest) IN IF ~erisSecurityAltIdGroups.ok THEN Fail ELSE
    LET incrementalRefreshErisEventsGroups == DecodeIncrementalRefreshErisEventsGroups2(erisSecurityAltIdGroups.rest) IN IF ~incrementalRefreshErisEventsGroups.ok THEN Fail ELSE
    Ok([ mdUpdateActionChar                 |-> mdUpdateActionChar.value,
         mdEntryType                        |-> mdEntryType.value,
         rptSeq                             |-> rptSeq.value,
         mdEntryPxDecimal                   |-> mdEntryPxDecimal.value,
         mdEntrySizeOptional                |-> mdEntrySizeOptional.value,
         calFutPx                           |-> calFutPx.value,
         mdEntryPositionNo                  |-> mdEntryPositionNo.value,
         numberOfOrders                     |-> numberOfOrders.value,
         tradeId                            |-> tradeId.value,
         aggressorSide                      |-> aggressorSide.value,
         symbol                             |-> symbol.value,
         securityGroup26                    |-> securityGroup26.value,
         securityType                       |-> securityType.value,
         securityExchange                   |-> securityExchange.value,
         productOptional                    |-> productOptional.value,
         maturityDate                       |-> maturityDate.value,
         referenceId50                      |-> referenceId50.value,
         mdQuoteType                        |-> mdQuoteType.value,
         erisSecurityAltIdGroups            |-> erisSecurityAltIdGroups.value,
         incrementalRefreshErisEventsGroups |-> incrementalRefreshErisEventsGroups.value ], incrementalRefreshErisEventsGroups.rest)

ZeroErisGroup ==
    [ mdUpdateActionChar                 |-> [i \in 1 .. 1 |-> 0],
      mdEntryType                        |-> [i \in 1 .. 1 |-> 0],
      rptSeq                             |-> [i \in 1 .. 4 |-> 0],
      mdEntryPxDecimal                   |-> ZeroMdEntryPxDecimal3,
      mdEntrySizeOptional                |-> [i \in 1 .. 8 |-> 0],
      calFutPx                           |-> ZeroCalFutPx2,
      mdEntryPositionNo                  |-> [i \in 1 .. 4 |-> 0],
      numberOfOrders                     |-> [i \in 1 .. 4 |-> 0],
      tradeId                            |-> [i \in 1 .. 4 |-> 0],
      aggressorSide                      |-> [i \in 1 .. 1 |-> 0],
      symbol                             |-> [i \in 1 .. 50 |-> 0],
      securityGroup26                    |-> [i \in 1 .. 26 |-> 0],
      securityType                       |-> [i \in 1 .. 9 |-> 0],
      securityExchange                   |-> [i \in 1 .. 4 |-> 0],
      productOptional                    |-> [i \in 1 .. 1 |-> 0],
      maturityDate                       |-> [i \in 1 .. 2 |-> 0],
      referenceId50                      |-> [i \in 1 .. 50 |-> 0],
      mdQuoteType                        |-> [i \in 1 .. 1 |-> 0],
      erisSecurityAltIdGroups            |-> ZeroErisSecurityAltIdGroups2,
      incrementalRefreshErisEventsGroups |-> ZeroIncrementalRefreshErisEventsGroups2 ]

(* Eris Group at zero, then each field in turn at the values it is checked at *)
CheckedErisGroup ==
    { ZeroErisGroup }
        \cup { [ZeroErisGroup EXCEPT !.mdUpdateActionChar = one] : one \in Sample(1) }
        \cup { [ZeroErisGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroErisGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroErisGroup EXCEPT !.mdEntryPxDecimal = one] : one \in CheckedMdEntryPxDecimal3 }
        \cup { [ZeroErisGroup EXCEPT !.mdEntrySizeOptional = one] : one \in Sample(8) }
        \cup { [ZeroErisGroup EXCEPT !.calFutPx = one] : one \in CheckedCalFutPx2 }
        \cup { [ZeroErisGroup EXCEPT !.mdEntryPositionNo = one] : one \in Sample(4) }
        \cup { [ZeroErisGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroErisGroup EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroErisGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroErisGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroErisGroup EXCEPT !.securityGroup26 = one] : one \in Sample(26) }
        \cup { [ZeroErisGroup EXCEPT !.securityType = one] : one \in Sample(9) }
        \cup { [ZeroErisGroup EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroErisGroup EXCEPT !.productOptional = one] : one \in Sample(1) }
        \cup { [ZeroErisGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroErisGroup EXCEPT !.referenceId50 = one] : one \in Sample(50) }
        \cup { [ZeroErisGroup EXCEPT !.mdQuoteType = one] : one \in Sample(1) }
        \cup { [ZeroErisGroup EXCEPT !.erisSecurityAltIdGroups = one] : one \in CheckedErisSecurityAltIdGroups2 }
        \cup { [ZeroErisGroup EXCEPT !.incrementalRefreshErisEventsGroups = one] : one \in CheckedIncrementalRefreshErisEventsGroups2 }

(* A run of Eris Group, written one after another *)
RECURSIVE EncodeErisGroupList(_)
EncodeErisGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisGroup(Head(messages)) \o EncodeErisGroupList(Tail(messages))

(* As many Eris Group as the field that counts them says *)
RECURSIVE ReadErisGroupList(_, _)
ReadErisGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Group of each kind, for the lists that carry them *)
OneErisGroup == { ZeroErisGroup }

(***************************************************************************)
(* Eris Groups                                                             *)
(***************************************************************************)

ErisGroups ==
    [ blockLength : Sample(2),
      erisGroup   : SampleLists(OneErisGroup) ]

EncodeErisGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisGroup), 1)
        \o EncodeErisGroupList(message.erisGroup)

DecodeErisGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisGroup == ReadErisGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~erisGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         erisGroup   |-> erisGroup.value ], erisGroup.rest)

ZeroErisGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      erisGroup   |-> << >> ]

(* Eris Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisGroups ==
    { ZeroErisGroups }
        \cup { [ZeroErisGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisGroups EXCEPT !.erisGroup = one] : one \in SampleLists(OneErisGroup) }

(***************************************************************************)
(* Md Incremental Refresh Eris                                             *)
(***************************************************************************)

MdIncrementalRefreshEris ==
    [ transactTime               : Sample(8),
      matchEventIndicator        : Sample(1),
      batchTotalMessagesOptional : Sample(2),
      erisGroups                 : ErisGroups ]

EncodeMdIncrementalRefreshEris(message) ==
    message.transactTime
        \o message.matchEventIndicator
        \o message.batchTotalMessagesOptional
        \o EncodeErisGroups(message.erisGroups)

DecodeMdIncrementalRefreshEris(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTime.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessagesOptional == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessagesOptional.ok THEN Fail ELSE
    LET erisGroups == DecodeErisGroups(batchTotalMessagesOptional.rest) IN IF ~erisGroups.ok THEN Fail ELSE
    Ok([ transactTime               |-> transactTime.value,
         matchEventIndicator        |-> matchEventIndicator.value,
         batchTotalMessagesOptional |-> batchTotalMessagesOptional.value,
         erisGroups                 |-> erisGroups.value ], erisGroups.rest)

ZeroMdIncrementalRefreshEris ==
    [ transactTime               |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator        |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessagesOptional |-> [i \in 1 .. 2 |-> 0],
      erisGroups                 |-> ZeroErisGroups ]

(* Md Incremental Refresh Eris at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshEris ==
    { ZeroMdIncrementalRefreshEris }
        \cup { [ZeroMdIncrementalRefreshEris EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshEris EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshEris EXCEPT !.batchTotalMessagesOptional = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshEris EXCEPT !.erisGroups = one] : one \in CheckedErisGroups }

(***************************************************************************)
(* Md Entry Size: 9 bytes                                                  *)
(***************************************************************************)

MdEntrySize2 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeMdEntrySize2(message) ==
    message.mantissa
        \o message.exponent

DecodeMdEntrySize2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroMdEntrySize2 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Size at zero, then each field in turn at the values it is checked at *)
CheckedMdEntrySize2 ==
    { ZeroMdEntrySize2 }
        \cup { [ZeroMdEntrySize2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMdEntrySize2 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear3 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear3(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear3(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear3 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear3 ==
    { ZeroMaturityMonthYear3 }
        \cup { [ZeroMaturityMonthYear3 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear3 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear3 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear3 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Strike Price Decimal: 9 bytes                                           *)
(***************************************************************************)

StrikePriceDecimal ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeStrikePriceDecimal(message) ==
    message.mantissa
        \o message.exponent

DecodeStrikePriceDecimal(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroStrikePriceDecimal ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Strike Price Decimal at zero, then each field in turn at the values it is checked at *)
CheckedStrikePriceDecimal ==
    { ZeroStrikePriceDecimal }
        \cup { [ZeroStrikePriceDecimal EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroStrikePriceDecimal EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Unit Of Measure Qty Decimal: 9 bytes                                    *)
(***************************************************************************)

UnitOfMeasureQtyDecimal ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeUnitOfMeasureQtyDecimal(message) ==
    message.mantissa
        \o message.exponent

DecodeUnitOfMeasureQtyDecimal(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroUnitOfMeasureQtyDecimal ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Unit Of Measure Qty Decimal at zero, then each field in turn at the values it is checked at *)
CheckedUnitOfMeasureQtyDecimal ==
    { ZeroUnitOfMeasureQtyDecimal }
        \cup { [ZeroUnitOfMeasureQtyDecimal EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroUnitOfMeasureQtyDecimal EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Underlying Maturity Month Year: 5 bytes                                 *)
(***************************************************************************)

UnderlyingMaturityMonthYear3 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeUnderlyingMaturityMonthYear3(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeUnderlyingMaturityMonthYear3(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroUnderlyingMaturityMonthYear3 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingMaturityMonthYear3 ==
    { ZeroUnderlyingMaturityMonthYear3 }
        \cup { [ZeroUnderlyingMaturityMonthYear3 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingMaturityMonthYear3 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear3 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear3 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Block Underlyings Group: 68 bytes                                       *)
(***************************************************************************)

BlockUnderlyingsGroup3 ==
    [ underlyingSymbol            : Sample(50),
      underlyingMaturityMonthYear : UnderlyingMaturityMonthYear3,
      underlyingSecurityType      : Sample(9),
      underlyingSecurityExchange  : Sample(4) ]

EncodeBlockUnderlyingsGroup3(message) ==
    message.underlyingSymbol
        \o EncodeUnderlyingMaturityMonthYear3(message.underlyingMaturityMonthYear)
        \o message.underlyingSecurityType
        \o message.underlyingSecurityExchange

DecodeBlockUnderlyingsGroup3(bytes) ==
    LET underlyingSymbol == ReadBytes(bytes, 50) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingMaturityMonthYear == DecodeUnderlyingMaturityMonthYear3(underlyingSymbol.rest) IN IF ~underlyingMaturityMonthYear.ok THEN Fail ELSE
    LET underlyingSecurityType == ReadBytes(underlyingMaturityMonthYear.rest, 9) IN IF ~underlyingSecurityType.ok THEN Fail ELSE
    LET underlyingSecurityExchange == ReadBytes(underlyingSecurityType.rest, 4) IN IF ~underlyingSecurityExchange.ok THEN Fail ELSE
    Ok([ underlyingSymbol            |-> underlyingSymbol.value,
         underlyingMaturityMonthYear |-> underlyingMaturityMonthYear.value,
         underlyingSecurityType      |-> underlyingSecurityType.value,
         underlyingSecurityExchange  |-> underlyingSecurityExchange.value ], underlyingSecurityExchange.rest)

ZeroBlockUnderlyingsGroup3 ==
    [ underlyingSymbol            |-> [i \in 1 .. 50 |-> 0],
      underlyingMaturityMonthYear |-> ZeroUnderlyingMaturityMonthYear3,
      underlyingSecurityType      |-> [i \in 1 .. 9 |-> 0],
      underlyingSecurityExchange  |-> [i \in 1 .. 4 |-> 0] ]

(* Block Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroup3 ==
    { ZeroBlockUnderlyingsGroup3 }
        \cup { [ZeroBlockUnderlyingsGroup3 EXCEPT !.underlyingSymbol = one] : one \in Sample(50) }
        \cup { [ZeroBlockUnderlyingsGroup3 EXCEPT !.underlyingMaturityMonthYear = one] : one \in CheckedUnderlyingMaturityMonthYear3 }
        \cup { [ZeroBlockUnderlyingsGroup3 EXCEPT !.underlyingSecurityType = one] : one \in Sample(9) }
        \cup { [ZeroBlockUnderlyingsGroup3 EXCEPT !.underlyingSecurityExchange = one] : one \in Sample(4) }

(* A run of Block Underlyings Group, written one after another *)
RECURSIVE EncodeBlockUnderlyingsGroup3List(_)
EncodeBlockUnderlyingsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBlockUnderlyingsGroup3(Head(messages)) \o EncodeBlockUnderlyingsGroup3List(Tail(messages))

(* As many Block Underlyings Group as the field that counts them says *)
RECURSIVE ReadBlockUnderlyingsGroup3List(_, _)
ReadBlockUnderlyingsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBlockUnderlyingsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBlockUnderlyingsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Block Underlyings Group of each kind, for the lists that carry them *)
OneBlockUnderlyingsGroup3 == { ZeroBlockUnderlyingsGroup3 }

(***************************************************************************)
(* Block Underlyings Groups                                                *)
(***************************************************************************)

BlockUnderlyingsGroups3 ==
    [ blockLength           : Sample(2),
      blockUnderlyingsGroup : SampleLists(OneBlockUnderlyingsGroup3) ]

EncodeBlockUnderlyingsGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.blockUnderlyingsGroup), 1)
        \o EncodeBlockUnderlyingsGroup3List(message.blockUnderlyingsGroup)

DecodeBlockUnderlyingsGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET blockUnderlyingsGroup == ReadBlockUnderlyingsGroup3List(numInGroup8.rest, numInGroup8.value) IN IF ~blockUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         blockUnderlyingsGroup |-> blockUnderlyingsGroup.value ], blockUnderlyingsGroup.rest)

ZeroBlockUnderlyingsGroups3 ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      blockUnderlyingsGroup |-> << >> ]

(* Block Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroups3 ==
    { ZeroBlockUnderlyingsGroups3 }
        \cup { [ZeroBlockUnderlyingsGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBlockUnderlyingsGroups3 EXCEPT !.blockUnderlyingsGroup = one] : one \in SampleLists(OneBlockUnderlyingsGroup3) }

(***************************************************************************)
(* Otc Security Alt Id Group: 51 bytes                                     *)
(***************************************************************************)

OtcSecurityAltIdGroup ==
    [ securityAltId50     : Sample(50),
      securityAltIdSource : Sample(1) ]

EncodeOtcSecurityAltIdGroup(message) ==
    message.securityAltId50
        \o message.securityAltIdSource

DecodeOtcSecurityAltIdGroup(bytes) ==
    LET securityAltId50 == ReadBytes(bytes, 50) IN IF ~securityAltId50.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId50.rest, 1) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    Ok([ securityAltId50     |-> securityAltId50.value,
         securityAltIdSource |-> securityAltIdSource.value ], securityAltIdSource.rest)

ZeroOtcSecurityAltIdGroup ==
    [ securityAltId50     |-> [i \in 1 .. 50 |-> 0],
      securityAltIdSource |-> [i \in 1 .. 1 |-> 0] ]

(* Otc Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedOtcSecurityAltIdGroup ==
    { ZeroOtcSecurityAltIdGroup }
        \cup { [ZeroOtcSecurityAltIdGroup EXCEPT !.securityAltId50 = one] : one \in Sample(50) }
        \cup { [ZeroOtcSecurityAltIdGroup EXCEPT !.securityAltIdSource = one] : one \in Sample(1) }

(* A run of Otc Security Alt Id Group, written one after another *)
RECURSIVE EncodeOtcSecurityAltIdGroupList(_)
EncodeOtcSecurityAltIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOtcSecurityAltIdGroup(Head(messages)) \o EncodeOtcSecurityAltIdGroupList(Tail(messages))

(* As many Otc Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadOtcSecurityAltIdGroupList(_, _)
ReadOtcSecurityAltIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOtcSecurityAltIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOtcSecurityAltIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Otc Security Alt Id Group of each kind, for the lists that carry them *)
OneOtcSecurityAltIdGroup == { ZeroOtcSecurityAltIdGroup }

(***************************************************************************)
(* Otc Security Alt Id Groups                                              *)
(***************************************************************************)

OtcSecurityAltIdGroups ==
    [ blockLength           : Sample(2),
      otcSecurityAltIdGroup : SampleLists(OneOtcSecurityAltIdGroup) ]

EncodeOtcSecurityAltIdGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.otcSecurityAltIdGroup), 1)
        \o EncodeOtcSecurityAltIdGroupList(message.otcSecurityAltIdGroup)

DecodeOtcSecurityAltIdGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET otcSecurityAltIdGroup == ReadOtcSecurityAltIdGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~otcSecurityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         otcSecurityAltIdGroup |-> otcSecurityAltIdGroup.value ], otcSecurityAltIdGroup.rest)

ZeroOtcSecurityAltIdGroups ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      otcSecurityAltIdGroup |-> << >> ]

(* Otc Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtcSecurityAltIdGroups ==
    { ZeroOtcSecurityAltIdGroups }
        \cup { [ZeroOtcSecurityAltIdGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOtcSecurityAltIdGroups EXCEPT !.otcSecurityAltIdGroup = one] : one \in SampleLists(OneOtcSecurityAltIdGroup) }

(***************************************************************************)
(* Otc Original Group                                                      *)
(***************************************************************************)

OtcOriginalGroup ==
    [ mdEntryType                   : Sample(1),
      rptSeq                        : Sample(4),
      mdEntryPxOptional             : Sample(8),
      mdEntrySize                   : MdEntrySize2,
      symbol                        : Sample(50),
      securityGroup12               : Sample(12),
      securityType                  : Sample(9),
      maturityMonthYear             : MaturityMonthYear3,
      securityExchange              : Sample(4),
      productOptional               : Sample(1),
      maturityDate                  : Sample(2),
      couponRate                    : Sample(4),
      restructuringType             : Sample(2),
      seniority                     : Sample(2),
      notionalPercentageOutstanding : Sample(4),
      putOrCall                     : Sample(1),
      strikePriceDecimal            : StrikePriceDecimal,
      unitOfMeasure                 : Sample(5),
      unitOfMeasureCurrency         : Sample(3),
      unitOfMeasureQtyDecimal       : UnitOfMeasureQtyDecimal,
      mdEntryDate                   : Sample(4),
      openCloseSettlFlag            : Sample(1),
      priceType                     : Sample(2),
      settlDate                     : Sample(2),
      quoteCondition                : Sample(1),
      marketSector                  : Sample(26),
      sectorGroup                   : Sample(2),
      sectorSubGroup                : Sample(26),
      productComplex                : Sample(26),
      securitySubType               : Sample(2),
      volType                       : Sample(2),
      referenceId100                : Sample(100),
      blockUnderlyingsGroups        : BlockUnderlyingsGroups3,
      otcSecurityAltIdGroups        : OtcSecurityAltIdGroups ]

EncodeOtcOriginalGroup(message) ==
    message.mdEntryType
        \o message.rptSeq
        \o message.mdEntryPxOptional
        \o EncodeMdEntrySize2(message.mdEntrySize)
        \o message.symbol
        \o message.securityGroup12
        \o message.securityType
        \o EncodeMaturityMonthYear3(message.maturityMonthYear)
        \o message.securityExchange
        \o message.productOptional
        \o message.maturityDate
        \o message.couponRate
        \o message.restructuringType
        \o message.seniority
        \o message.notionalPercentageOutstanding
        \o message.putOrCall
        \o EncodeStrikePriceDecimal(message.strikePriceDecimal)
        \o message.unitOfMeasure
        \o message.unitOfMeasureCurrency
        \o EncodeUnitOfMeasureQtyDecimal(message.unitOfMeasureQtyDecimal)
        \o message.mdEntryDate
        \o message.openCloseSettlFlag
        \o message.priceType
        \o message.settlDate
        \o message.quoteCondition
        \o message.marketSector
        \o message.sectorGroup
        \o message.sectorSubGroup
        \o message.productComplex
        \o message.securitySubType
        \o message.volType
        \o message.referenceId100
        \o EncodeBlockUnderlyingsGroups3(message.blockUnderlyingsGroups)
        \o EncodeOtcSecurityAltIdGroups(message.otcSecurityAltIdGroups)

DecodeOtcOriginalGroup(bytes) ==
    LET mdEntryType == ReadBytes(bytes, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryType.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPxOptional == ReadBytes(rptSeq.rest, 8) IN IF ~mdEntryPxOptional.ok THEN Fail ELSE
    LET mdEntrySize == DecodeMdEntrySize2(mdEntryPxOptional.rest) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET symbol == ReadBytes(mdEntrySize.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityGroup12 == ReadBytes(symbol.rest, 12) IN IF ~securityGroup12.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityGroup12.rest, 9) IN IF ~securityType.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear3(securityType.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(maturityMonthYear.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET productOptional == ReadBytes(securityExchange.rest, 1) IN IF ~productOptional.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(productOptional.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET couponRate == ReadBytes(maturityDate.rest, 4) IN IF ~couponRate.ok THEN Fail ELSE
    LET restructuringType == ReadBytes(couponRate.rest, 2) IN IF ~restructuringType.ok THEN Fail ELSE
    LET seniority == ReadBytes(restructuringType.rest, 2) IN IF ~seniority.ok THEN Fail ELSE
    LET notionalPercentageOutstanding == ReadBytes(seniority.rest, 4) IN IF ~notionalPercentageOutstanding.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(notionalPercentageOutstanding.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET strikePriceDecimal == DecodeStrikePriceDecimal(putOrCall.rest) IN IF ~strikePriceDecimal.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(strikePriceDecimal.rest, 5) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureCurrency == ReadBytes(unitOfMeasure.rest, 3) IN IF ~unitOfMeasureCurrency.ok THEN Fail ELSE
    LET unitOfMeasureQtyDecimal == DecodeUnitOfMeasureQtyDecimal(unitOfMeasureCurrency.rest) IN IF ~unitOfMeasureQtyDecimal.ok THEN Fail ELSE
    LET mdEntryDate == ReadBytes(unitOfMeasureQtyDecimal.rest, 4) IN IF ~mdEntryDate.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(mdEntryDate.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET priceType == ReadBytes(openCloseSettlFlag.rest, 2) IN IF ~priceType.ok THEN Fail ELSE
    LET settlDate == ReadBytes(priceType.rest, 2) IN IF ~settlDate.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(settlDate.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET marketSector == ReadBytes(quoteCondition.rest, 26) IN IF ~marketSector.ok THEN Fail ELSE
    LET sectorGroup == ReadBytes(marketSector.rest, 2) IN IF ~sectorGroup.ok THEN Fail ELSE
    LET sectorSubGroup == ReadBytes(sectorGroup.rest, 26) IN IF ~sectorSubGroup.ok THEN Fail ELSE
    LET productComplex == ReadBytes(sectorSubGroup.rest, 26) IN IF ~productComplex.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(productComplex.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET volType == ReadBytes(securitySubType.rest, 2) IN IF ~volType.ok THEN Fail ELSE
    LET referenceId100 == ReadBytes(volType.rest, 100) IN IF ~referenceId100.ok THEN Fail ELSE
    LET blockUnderlyingsGroups == DecodeBlockUnderlyingsGroups3(referenceId100.rest) IN IF ~blockUnderlyingsGroups.ok THEN Fail ELSE
    LET otcSecurityAltIdGroups == DecodeOtcSecurityAltIdGroups(blockUnderlyingsGroups.rest) IN IF ~otcSecurityAltIdGroups.ok THEN Fail ELSE
    Ok([ mdEntryType                   |-> mdEntryType.value,
         rptSeq                        |-> rptSeq.value,
         mdEntryPxOptional             |-> mdEntryPxOptional.value,
         mdEntrySize                   |-> mdEntrySize.value,
         symbol                        |-> symbol.value,
         securityGroup12               |-> securityGroup12.value,
         securityType                  |-> securityType.value,
         maturityMonthYear             |-> maturityMonthYear.value,
         securityExchange              |-> securityExchange.value,
         productOptional               |-> productOptional.value,
         maturityDate                  |-> maturityDate.value,
         couponRate                    |-> couponRate.value,
         restructuringType             |-> restructuringType.value,
         seniority                     |-> seniority.value,
         notionalPercentageOutstanding |-> notionalPercentageOutstanding.value,
         putOrCall                     |-> putOrCall.value,
         strikePriceDecimal            |-> strikePriceDecimal.value,
         unitOfMeasure                 |-> unitOfMeasure.value,
         unitOfMeasureCurrency         |-> unitOfMeasureCurrency.value,
         unitOfMeasureQtyDecimal       |-> unitOfMeasureQtyDecimal.value,
         mdEntryDate                   |-> mdEntryDate.value,
         openCloseSettlFlag            |-> openCloseSettlFlag.value,
         priceType                     |-> priceType.value,
         settlDate                     |-> settlDate.value,
         quoteCondition                |-> quoteCondition.value,
         marketSector                  |-> marketSector.value,
         sectorGroup                   |-> sectorGroup.value,
         sectorSubGroup                |-> sectorSubGroup.value,
         productComplex                |-> productComplex.value,
         securitySubType               |-> securitySubType.value,
         volType                       |-> volType.value,
         referenceId100                |-> referenceId100.value,
         blockUnderlyingsGroups        |-> blockUnderlyingsGroups.value,
         otcSecurityAltIdGroups        |-> otcSecurityAltIdGroups.value ], otcSecurityAltIdGroups.rest)

ZeroOtcOriginalGroup ==
    [ mdEntryType                   |-> [i \in 1 .. 1 |-> 0],
      rptSeq                        |-> [i \in 1 .. 4 |-> 0],
      mdEntryPxOptional             |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize                   |-> ZeroMdEntrySize2,
      symbol                        |-> [i \in 1 .. 50 |-> 0],
      securityGroup12               |-> [i \in 1 .. 12 |-> 0],
      securityType                  |-> [i \in 1 .. 9 |-> 0],
      maturityMonthYear             |-> ZeroMaturityMonthYear3,
      securityExchange              |-> [i \in 1 .. 4 |-> 0],
      productOptional               |-> [i \in 1 .. 1 |-> 0],
      maturityDate                  |-> [i \in 1 .. 2 |-> 0],
      couponRate                    |-> [i \in 1 .. 4 |-> 0],
      restructuringType             |-> [i \in 1 .. 2 |-> 0],
      seniority                     |-> [i \in 1 .. 2 |-> 0],
      notionalPercentageOutstanding |-> [i \in 1 .. 4 |-> 0],
      putOrCall                     |-> [i \in 1 .. 1 |-> 0],
      strikePriceDecimal            |-> ZeroStrikePriceDecimal,
      unitOfMeasure                 |-> [i \in 1 .. 5 |-> 0],
      unitOfMeasureCurrency         |-> [i \in 1 .. 3 |-> 0],
      unitOfMeasureQtyDecimal       |-> ZeroUnitOfMeasureQtyDecimal,
      mdEntryDate                   |-> [i \in 1 .. 4 |-> 0],
      openCloseSettlFlag            |-> [i \in 1 .. 1 |-> 0],
      priceType                     |-> [i \in 1 .. 2 |-> 0],
      settlDate                     |-> [i \in 1 .. 2 |-> 0],
      quoteCondition                |-> [i \in 1 .. 1 |-> 0],
      marketSector                  |-> [i \in 1 .. 26 |-> 0],
      sectorGroup                   |-> [i \in 1 .. 2 |-> 0],
      sectorSubGroup                |-> [i \in 1 .. 26 |-> 0],
      productComplex                |-> [i \in 1 .. 26 |-> 0],
      securitySubType               |-> [i \in 1 .. 2 |-> 0],
      volType                       |-> [i \in 1 .. 2 |-> 0],
      referenceId100                |-> [i \in 1 .. 100 |-> 0],
      blockUnderlyingsGroups        |-> ZeroBlockUnderlyingsGroups3,
      otcSecurityAltIdGroups        |-> ZeroOtcSecurityAltIdGroups ]

(* Otc Original Group at zero, then each field in turn at the values it is checked at *)
CheckedOtcOriginalGroup ==
    { ZeroOtcOriginalGroup }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.mdEntryPxOptional = one] : one \in Sample(8) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.mdEntrySize = one] : one \in CheckedMdEntrySize2 }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.securityGroup12 = one] : one \in Sample(12) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.securityType = one] : one \in Sample(9) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear3 }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.productOptional = one] : one \in Sample(1) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.couponRate = one] : one \in Sample(4) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.restructuringType = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.seniority = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.notionalPercentageOutstanding = one] : one \in Sample(4) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.strikePriceDecimal = one] : one \in CheckedStrikePriceDecimal }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.unitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.unitOfMeasureCurrency = one] : one \in Sample(3) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.unitOfMeasureQtyDecimal = one] : one \in CheckedUnitOfMeasureQtyDecimal }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.mdEntryDate = one] : one \in Sample(4) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.priceType = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.settlDate = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.marketSector = one] : one \in Sample(26) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.sectorGroup = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.sectorSubGroup = one] : one \in Sample(26) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.productComplex = one] : one \in Sample(26) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.volType = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.referenceId100 = one] : one \in Sample(100) }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.blockUnderlyingsGroups = one] : one \in CheckedBlockUnderlyingsGroups3 }
        \cup { [ZeroOtcOriginalGroup EXCEPT !.otcSecurityAltIdGroups = one] : one \in CheckedOtcSecurityAltIdGroups }

(* A run of Otc Original Group, written one after another *)
RECURSIVE EncodeOtcOriginalGroupList(_)
EncodeOtcOriginalGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOtcOriginalGroup(Head(messages)) \o EncodeOtcOriginalGroupList(Tail(messages))

(* As many Otc Original Group as the field that counts them says *)
RECURSIVE ReadOtcOriginalGroupList(_, _)
ReadOtcOriginalGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOtcOriginalGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOtcOriginalGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Otc Original Group of each kind, for the lists that carry them *)
OneOtcOriginalGroup == { ZeroOtcOriginalGroup }

(***************************************************************************)
(* Otc Original Groups                                                     *)
(***************************************************************************)

OtcOriginalGroups ==
    [ blockLength      : Sample(2),
      otcOriginalGroup : SampleLists(OneOtcOriginalGroup) ]

EncodeOtcOriginalGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.otcOriginalGroup), 1)
        \o EncodeOtcOriginalGroupList(message.otcOriginalGroup)

DecodeOtcOriginalGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET otcOriginalGroup == ReadOtcOriginalGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~otcOriginalGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         otcOriginalGroup |-> otcOriginalGroup.value ], otcOriginalGroup.rest)

ZeroOtcOriginalGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      otcOriginalGroup |-> << >> ]

(* Otc Original Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtcOriginalGroups ==
    { ZeroOtcOriginalGroups }
        \cup { [ZeroOtcOriginalGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOtcOriginalGroups EXCEPT !.otcOriginalGroup = one] : one \in SampleLists(OneOtcOriginalGroup) }

(***************************************************************************)
(* Md Incremental Refresh Otc Original                                     *)
(***************************************************************************)

MdIncrementalRefreshOtcOriginal ==
    [ transactTime               : Sample(8),
      tradeDate                  : Sample(2),
      matchEventIndicator        : Sample(1),
      batchTotalMessagesOptional : Sample(2),
      otcOriginalGroups          : OtcOriginalGroups ]

EncodeMdIncrementalRefreshOtcOriginal(message) ==
    message.transactTime
        \o message.tradeDate
        \o message.matchEventIndicator
        \o message.batchTotalMessagesOptional
        \o EncodeOtcOriginalGroups(message.otcOriginalGroups)

DecodeMdIncrementalRefreshOtcOriginal(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(transactTime.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(tradeDate.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessagesOptional == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessagesOptional.ok THEN Fail ELSE
    LET otcOriginalGroups == DecodeOtcOriginalGroups(batchTotalMessagesOptional.rest) IN IF ~otcOriginalGroups.ok THEN Fail ELSE
    Ok([ transactTime               |-> transactTime.value,
         tradeDate                  |-> tradeDate.value,
         matchEventIndicator        |-> matchEventIndicator.value,
         batchTotalMessagesOptional |-> batchTotalMessagesOptional.value,
         otcOriginalGroups          |-> otcOriginalGroups.value ], otcOriginalGroups.rest)

ZeroMdIncrementalRefreshOtcOriginal ==
    [ transactTime               |-> [i \in 1 .. 8 |-> 0],
      tradeDate                  |-> [i \in 1 .. 2 |-> 0],
      matchEventIndicator        |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessagesOptional |-> [i \in 1 .. 2 |-> 0],
      otcOriginalGroups          |-> ZeroOtcOriginalGroups ]

(* Md Incremental Refresh Otc Original at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshOtcOriginal ==
    { ZeroMdIncrementalRefreshOtcOriginal }
        \cup { [ZeroMdIncrementalRefreshOtcOriginal EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshOtcOriginal EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshOtcOriginal EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshOtcOriginal EXCEPT !.batchTotalMessagesOptional = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshOtcOriginal EXCEPT !.otcOriginalGroups = one] : one \in CheckedOtcOriginalGroups }

(***************************************************************************)
(* Min Price Increment: 9 bytes                                            *)
(***************************************************************************)

MinPriceIncrement ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeMinPriceIncrement(message) ==
    message.mantissa
        \o message.exponent

DecodeMinPriceIncrement(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroMinPriceIncrement ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Min Price Increment at zero, then each field in turn at the values it is checked at *)
CheckedMinPriceIncrement ==
    { ZeroMinPriceIncrement }
        \cup { [ZeroMinPriceIncrement EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMinPriceIncrement EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Eris Feed Types Group: 4 bytes                                          *)
(***************************************************************************)

ErisFeedTypesGroup ==
    [ mdFeedType3 : Sample(3),
      marketDepth : Sample(1) ]

EncodeErisFeedTypesGroup(message) ==
    message.mdFeedType3
        \o message.marketDepth

DecodeErisFeedTypesGroup(bytes) ==
    LET mdFeedType3 == ReadBytes(bytes, 3) IN IF ~mdFeedType3.ok THEN Fail ELSE
    LET marketDepth == ReadBytes(mdFeedType3.rest, 1) IN IF ~marketDepth.ok THEN Fail ELSE
    Ok([ mdFeedType3 |-> mdFeedType3.value,
         marketDepth |-> marketDepth.value ], marketDepth.rest)

ZeroErisFeedTypesGroup ==
    [ mdFeedType3 |-> [i \in 1 .. 3 |-> 0],
      marketDepth |-> [i \in 1 .. 1 |-> 0] ]

(* Eris Feed Types Group at zero, then each field in turn at the values it is checked at *)
CheckedErisFeedTypesGroup ==
    { ZeroErisFeedTypesGroup }
        \cup { [ZeroErisFeedTypesGroup EXCEPT !.mdFeedType3 = one] : one \in Sample(3) }
        \cup { [ZeroErisFeedTypesGroup EXCEPT !.marketDepth = one] : one \in Sample(1) }

(* A run of Eris Feed Types Group, written one after another *)
RECURSIVE EncodeErisFeedTypesGroupList(_)
EncodeErisFeedTypesGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisFeedTypesGroup(Head(messages)) \o EncodeErisFeedTypesGroupList(Tail(messages))

(* As many Eris Feed Types Group as the field that counts them says *)
RECURSIVE ReadErisFeedTypesGroupList(_, _)
ReadErisFeedTypesGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisFeedTypesGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisFeedTypesGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Feed Types Group of each kind, for the lists that carry them *)
OneErisFeedTypesGroup == { ZeroErisFeedTypesGroup }

(***************************************************************************)
(* Eris Feed Types Groups                                                  *)
(***************************************************************************)

ErisFeedTypesGroups ==
    [ blockLength        : Sample(2),
      erisFeedTypesGroup : SampleLists(OneErisFeedTypesGroup) ]

EncodeErisFeedTypesGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisFeedTypesGroup), 1)
        \o EncodeErisFeedTypesGroupList(message.erisFeedTypesGroup)

DecodeErisFeedTypesGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisFeedTypesGroup == ReadErisFeedTypesGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~erisFeedTypesGroup.ok THEN Fail ELSE
    Ok([ blockLength        |-> blockLength.value,
         erisFeedTypesGroup |-> erisFeedTypesGroup.value ], erisFeedTypesGroup.rest)

ZeroErisFeedTypesGroups ==
    [ blockLength        |-> [i \in 1 .. 2 |-> 0],
      erisFeedTypesGroup |-> << >> ]

(* Eris Feed Types Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisFeedTypesGroups ==
    { ZeroErisFeedTypesGroups }
        \cup { [ZeroErisFeedTypesGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisFeedTypesGroups EXCEPT !.erisFeedTypesGroup = one] : one \in SampleLists(OneErisFeedTypesGroup) }

(***************************************************************************)
(* Events Group: 9 bytes                                                   *)
(***************************************************************************)

EventsGroup3 ==
    [ eventTypeOptional : Sample(1),
      eventTimeOptional : Sample(8) ]

EncodeEventsGroup3(message) ==
    message.eventTypeOptional
        \o message.eventTimeOptional

DecodeEventsGroup3(bytes) ==
    LET eventTypeOptional == ReadBytes(bytes, 1) IN IF ~eventTypeOptional.ok THEN Fail ELSE
    LET eventTimeOptional == ReadBytes(eventTypeOptional.rest, 8) IN IF ~eventTimeOptional.ok THEN Fail ELSE
    Ok([ eventTypeOptional |-> eventTypeOptional.value,
         eventTimeOptional |-> eventTimeOptional.value ], eventTimeOptional.rest)

ZeroEventsGroup3 ==
    [ eventTypeOptional |-> [i \in 1 .. 1 |-> 0],
      eventTimeOptional |-> [i \in 1 .. 8 |-> 0] ]

(* Events Group at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroup3 ==
    { ZeroEventsGroup3 }
        \cup { [ZeroEventsGroup3 EXCEPT !.eventTypeOptional = one] : one \in Sample(1) }
        \cup { [ZeroEventsGroup3 EXCEPT !.eventTimeOptional = one] : one \in Sample(8) }

(* A run of Events Group, written one after another *)
RECURSIVE EncodeEventsGroup3List(_)
EncodeEventsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeEventsGroup3(Head(messages)) \o EncodeEventsGroup3List(Tail(messages))

(* As many Events Group as the field that counts them says *)
RECURSIVE ReadEventsGroup3List(_, _)
ReadEventsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeEventsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadEventsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Events Group of each kind, for the lists that carry them *)
OneEventsGroup3 == { ZeroEventsGroup3 }

(***************************************************************************)
(* Events Groups                                                           *)
(***************************************************************************)

EventsGroups3 ==
    [ blockLength : Sample(2),
      eventsGroup : SampleLists(OneEventsGroup3) ]

EncodeEventsGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.eventsGroup), 1)
        \o EncodeEventsGroup3List(message.eventsGroup)

DecodeEventsGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET eventsGroup == ReadEventsGroup3List(numInGroup8.rest, numInGroup8.value) IN IF ~eventsGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         eventsGroup |-> eventsGroup.value ], eventsGroup.rest)

ZeroEventsGroups3 ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      eventsGroup |-> << >> ]

(* Events Groups at zero, then each field in turn at the values it is checked at *)
CheckedEventsGroups3 ==
    { ZeroEventsGroups3 }
        \cup { [ZeroEventsGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroEventsGroups3 EXCEPT !.eventsGroup = one] : one \in SampleLists(OneEventsGroup3) }

(***************************************************************************)
(* Eris Security Alt Id Group: 27 bytes                                    *)
(***************************************************************************)

ErisSecurityAltIdGroup3 ==
    [ securityAltId       : Sample(26),
      securityAltIdSource : Sample(1) ]

EncodeErisSecurityAltIdGroup3(message) ==
    message.securityAltId
        \o message.securityAltIdSource

DecodeErisSecurityAltIdGroup3(bytes) ==
    LET securityAltId == ReadBytes(bytes, 26) IN IF ~securityAltId.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId.rest, 1) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    Ok([ securityAltId       |-> securityAltId.value,
         securityAltIdSource |-> securityAltIdSource.value ], securityAltIdSource.rest)

ZeroErisSecurityAltIdGroup3 ==
    [ securityAltId       |-> [i \in 1 .. 26 |-> 0],
      securityAltIdSource |-> [i \in 1 .. 1 |-> 0] ]

(* Eris Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedErisSecurityAltIdGroup3 ==
    { ZeroErisSecurityAltIdGroup3 }
        \cup { [ZeroErisSecurityAltIdGroup3 EXCEPT !.securityAltId = one] : one \in Sample(26) }
        \cup { [ZeroErisSecurityAltIdGroup3 EXCEPT !.securityAltIdSource = one] : one \in Sample(1) }

(* A run of Eris Security Alt Id Group, written one after another *)
RECURSIVE EncodeErisSecurityAltIdGroup3List(_)
EncodeErisSecurityAltIdGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisSecurityAltIdGroup3(Head(messages)) \o EncodeErisSecurityAltIdGroup3List(Tail(messages))

(* As many Eris Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadErisSecurityAltIdGroup3List(_, _)
ReadErisSecurityAltIdGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisSecurityAltIdGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisSecurityAltIdGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Security Alt Id Group of each kind, for the lists that carry them *)
OneErisSecurityAltIdGroup3 == { ZeroErisSecurityAltIdGroup3 }

(***************************************************************************)
(* Eris Security Alt Id Groups                                             *)
(***************************************************************************)

ErisSecurityAltIdGroups3 ==
    [ blockLength            : Sample(2),
      erisSecurityAltIdGroup : SampleLists(OneErisSecurityAltIdGroup3) ]

EncodeErisSecurityAltIdGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisSecurityAltIdGroup), 1)
        \o EncodeErisSecurityAltIdGroup3List(message.erisSecurityAltIdGroup)

DecodeErisSecurityAltIdGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisSecurityAltIdGroup == ReadErisSecurityAltIdGroup3List(numInGroup8.rest, numInGroup8.value) IN IF ~erisSecurityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength            |-> blockLength.value,
         erisSecurityAltIdGroup |-> erisSecurityAltIdGroup.value ], erisSecurityAltIdGroup.rest)

ZeroErisSecurityAltIdGroups3 ==
    [ blockLength            |-> [i \in 1 .. 2 |-> 0],
      erisSecurityAltIdGroup |-> << >> ]

(* Eris Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisSecurityAltIdGroups3 ==
    { ZeroErisSecurityAltIdGroups3 }
        \cup { [ZeroErisSecurityAltIdGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisSecurityAltIdGroups3 EXCEPT !.erisSecurityAltIdGroup = one] : one \in SampleLists(OneErisSecurityAltIdGroup3) }

(***************************************************************************)
(* Previous Fixing Rate: 9 bytes                                           *)
(***************************************************************************)

PreviousFixingRate ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodePreviousFixingRate(message) ==
    message.mantissa
        \o message.exponent

DecodePreviousFixingRate(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroPreviousFixingRate ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Previous Fixing Rate at zero, then each field in turn at the values it is checked at *)
CheckedPreviousFixingRate ==
    { ZeroPreviousFixingRate }
        \cup { [ZeroPreviousFixingRate EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroPreviousFixingRate EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Interpolation Factor: 9 bytes                                           *)
(***************************************************************************)

InterpolationFactor ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeInterpolationFactor(message) ==
    message.mantissa
        \o message.exponent

DecodeInterpolationFactor(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroInterpolationFactor ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Interpolation Factor at zero, then each field in turn at the values it is checked at *)
CheckedInterpolationFactor ==
    { ZeroInterpolationFactor }
        \cup { [ZeroInterpolationFactor EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroInterpolationFactor EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Eris Leg Security Alt Id Group: 27 bytes                                *)
(***************************************************************************)

ErisLegSecurityAltIdGroup ==
    [ legSecurityAltId       : Sample(26),
      legSecurityAltIdSource : Sample(1) ]

EncodeErisLegSecurityAltIdGroup(message) ==
    message.legSecurityAltId
        \o message.legSecurityAltIdSource

DecodeErisLegSecurityAltIdGroup(bytes) ==
    LET legSecurityAltId == ReadBytes(bytes, 26) IN IF ~legSecurityAltId.ok THEN Fail ELSE
    LET legSecurityAltIdSource == ReadBytes(legSecurityAltId.rest, 1) IN IF ~legSecurityAltIdSource.ok THEN Fail ELSE
    Ok([ legSecurityAltId       |-> legSecurityAltId.value,
         legSecurityAltIdSource |-> legSecurityAltIdSource.value ], legSecurityAltIdSource.rest)

ZeroErisLegSecurityAltIdGroup ==
    [ legSecurityAltId       |-> [i \in 1 .. 26 |-> 0],
      legSecurityAltIdSource |-> [i \in 1 .. 1 |-> 0] ]

(* Eris Leg Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedErisLegSecurityAltIdGroup ==
    { ZeroErisLegSecurityAltIdGroup }
        \cup { [ZeroErisLegSecurityAltIdGroup EXCEPT !.legSecurityAltId = one] : one \in Sample(26) }
        \cup { [ZeroErisLegSecurityAltIdGroup EXCEPT !.legSecurityAltIdSource = one] : one \in Sample(1) }

(* A run of Eris Leg Security Alt Id Group, written one after another *)
RECURSIVE EncodeErisLegSecurityAltIdGroupList(_)
EncodeErisLegSecurityAltIdGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisLegSecurityAltIdGroup(Head(messages)) \o EncodeErisLegSecurityAltIdGroupList(Tail(messages))

(* As many Eris Leg Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadErisLegSecurityAltIdGroupList(_, _)
ReadErisLegSecurityAltIdGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisLegSecurityAltIdGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisLegSecurityAltIdGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Leg Security Alt Id Group of each kind, for the lists that carry them *)
OneErisLegSecurityAltIdGroup == { ZeroErisLegSecurityAltIdGroup }

(***************************************************************************)
(* Eris Leg Security Alt Id Groups                                         *)
(***************************************************************************)

ErisLegSecurityAltIdGroups ==
    [ blockLength               : Sample(2),
      erisLegSecurityAltIdGroup : SampleLists(OneErisLegSecurityAltIdGroup) ]

EncodeErisLegSecurityAltIdGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisLegSecurityAltIdGroup), 1)
        \o EncodeErisLegSecurityAltIdGroupList(message.erisLegSecurityAltIdGroup)

DecodeErisLegSecurityAltIdGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisLegSecurityAltIdGroup == ReadErisLegSecurityAltIdGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~erisLegSecurityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength               |-> blockLength.value,
         erisLegSecurityAltIdGroup |-> erisLegSecurityAltIdGroup.value ], erisLegSecurityAltIdGroup.rest)

ZeroErisLegSecurityAltIdGroups ==
    [ blockLength               |-> [i \in 1 .. 2 |-> 0],
      erisLegSecurityAltIdGroup |-> << >> ]

(* Eris Leg Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisLegSecurityAltIdGroups ==
    { ZeroErisLegSecurityAltIdGroups }
        \cup { [ZeroErisLegSecurityAltIdGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisLegSecurityAltIdGroups EXCEPT !.erisLegSecurityAltIdGroup = one] : one \in SampleLists(OneErisLegSecurityAltIdGroup) }

(***************************************************************************)
(* Eris Legs Group                                                         *)
(***************************************************************************)

ErisLegsGroup ==
    [ legBenchmarkCurveName      : Sample(5),
      rateDescriptor             : Sample(8),
      previousFixingDate         : Sample(2),
      legPayFrequencey           : Sample(3),
      previousFixingRate         : PreviousFixingRate,
      legSymbol                  : Sample(50),
      erisLegRatioQty            : Sample(4),
      legSide                    : Sample(1),
      legCurrency                : Sample(3),
      legSecurityType4           : Sample(8),
      legSecurityGroup           : Sample(12),
      legDateOffset              : Sample(1),
      interpolationFactor        : InterpolationFactor,
      erisLegSecurityAltIdGroups : ErisLegSecurityAltIdGroups ]

EncodeErisLegsGroup(message) ==
    message.legBenchmarkCurveName
        \o message.rateDescriptor
        \o message.previousFixingDate
        \o message.legPayFrequencey
        \o EncodePreviousFixingRate(message.previousFixingRate)
        \o message.legSymbol
        \o message.erisLegRatioQty
        \o message.legSide
        \o message.legCurrency
        \o message.legSecurityType4
        \o message.legSecurityGroup
        \o message.legDateOffset
        \o EncodeInterpolationFactor(message.interpolationFactor)
        \o EncodeErisLegSecurityAltIdGroups(message.erisLegSecurityAltIdGroups)

DecodeErisLegsGroup(bytes) ==
    LET legBenchmarkCurveName == ReadBytes(bytes, 5) IN IF ~legBenchmarkCurveName.ok THEN Fail ELSE
    LET rateDescriptor == ReadBytes(legBenchmarkCurveName.rest, 8) IN IF ~rateDescriptor.ok THEN Fail ELSE
    LET previousFixingDate == ReadBytes(rateDescriptor.rest, 2) IN IF ~previousFixingDate.ok THEN Fail ELSE
    LET legPayFrequencey == ReadBytes(previousFixingDate.rest, 3) IN IF ~legPayFrequencey.ok THEN Fail ELSE
    LET previousFixingRate == DecodePreviousFixingRate(legPayFrequencey.rest) IN IF ~previousFixingRate.ok THEN Fail ELSE
    LET legSymbol == ReadBytes(previousFixingRate.rest, 50) IN IF ~legSymbol.ok THEN Fail ELSE
    LET erisLegRatioQty == ReadBytes(legSymbol.rest, 4) IN IF ~erisLegRatioQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(erisLegRatioQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legCurrency == ReadBytes(legSide.rest, 3) IN IF ~legCurrency.ok THEN Fail ELSE
    LET legSecurityType4 == ReadBytes(legCurrency.rest, 8) IN IF ~legSecurityType4.ok THEN Fail ELSE
    LET legSecurityGroup == ReadBytes(legSecurityType4.rest, 12) IN IF ~legSecurityGroup.ok THEN Fail ELSE
    LET legDateOffset == ReadBytes(legSecurityGroup.rest, 1) IN IF ~legDateOffset.ok THEN Fail ELSE
    LET interpolationFactor == DecodeInterpolationFactor(legDateOffset.rest) IN IF ~interpolationFactor.ok THEN Fail ELSE
    LET erisLegSecurityAltIdGroups == DecodeErisLegSecurityAltIdGroups(interpolationFactor.rest) IN IF ~erisLegSecurityAltIdGroups.ok THEN Fail ELSE
    Ok([ legBenchmarkCurveName      |-> legBenchmarkCurveName.value,
         rateDescriptor             |-> rateDescriptor.value,
         previousFixingDate         |-> previousFixingDate.value,
         legPayFrequencey           |-> legPayFrequencey.value,
         previousFixingRate         |-> previousFixingRate.value,
         legSymbol                  |-> legSymbol.value,
         erisLegRatioQty            |-> erisLegRatioQty.value,
         legSide                    |-> legSide.value,
         legCurrency                |-> legCurrency.value,
         legSecurityType4           |-> legSecurityType4.value,
         legSecurityGroup           |-> legSecurityGroup.value,
         legDateOffset              |-> legDateOffset.value,
         interpolationFactor        |-> interpolationFactor.value,
         erisLegSecurityAltIdGroups |-> erisLegSecurityAltIdGroups.value ], erisLegSecurityAltIdGroups.rest)

ZeroErisLegsGroup ==
    [ legBenchmarkCurveName      |-> [i \in 1 .. 5 |-> 0],
      rateDescriptor             |-> [i \in 1 .. 8 |-> 0],
      previousFixingDate         |-> [i \in 1 .. 2 |-> 0],
      legPayFrequencey           |-> [i \in 1 .. 3 |-> 0],
      previousFixingRate         |-> ZeroPreviousFixingRate,
      legSymbol                  |-> [i \in 1 .. 50 |-> 0],
      erisLegRatioQty            |-> [i \in 1 .. 4 |-> 0],
      legSide                    |-> [i \in 1 .. 1 |-> 0],
      legCurrency                |-> [i \in 1 .. 3 |-> 0],
      legSecurityType4           |-> [i \in 1 .. 8 |-> 0],
      legSecurityGroup           |-> [i \in 1 .. 12 |-> 0],
      legDateOffset              |-> [i \in 1 .. 1 |-> 0],
      interpolationFactor        |-> ZeroInterpolationFactor,
      erisLegSecurityAltIdGroups |-> ZeroErisLegSecurityAltIdGroups ]

(* Eris Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedErisLegsGroup ==
    { ZeroErisLegsGroup }
        \cup { [ZeroErisLegsGroup EXCEPT !.legBenchmarkCurveName = one] : one \in Sample(5) }
        \cup { [ZeroErisLegsGroup EXCEPT !.rateDescriptor = one] : one \in Sample(8) }
        \cup { [ZeroErisLegsGroup EXCEPT !.previousFixingDate = one] : one \in Sample(2) }
        \cup { [ZeroErisLegsGroup EXCEPT !.legPayFrequencey = one] : one \in Sample(3) }
        \cup { [ZeroErisLegsGroup EXCEPT !.previousFixingRate = one] : one \in CheckedPreviousFixingRate }
        \cup { [ZeroErisLegsGroup EXCEPT !.legSymbol = one] : one \in Sample(50) }
        \cup { [ZeroErisLegsGroup EXCEPT !.erisLegRatioQty = one] : one \in Sample(4) }
        \cup { [ZeroErisLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroErisLegsGroup EXCEPT !.legCurrency = one] : one \in Sample(3) }
        \cup { [ZeroErisLegsGroup EXCEPT !.legSecurityType4 = one] : one \in Sample(8) }
        \cup { [ZeroErisLegsGroup EXCEPT !.legSecurityGroup = one] : one \in Sample(12) }
        \cup { [ZeroErisLegsGroup EXCEPT !.legDateOffset = one] : one \in Sample(1) }
        \cup { [ZeroErisLegsGroup EXCEPT !.interpolationFactor = one] : one \in CheckedInterpolationFactor }
        \cup { [ZeroErisLegsGroup EXCEPT !.erisLegSecurityAltIdGroups = one] : one \in CheckedErisLegSecurityAltIdGroups }

(* A run of Eris Legs Group, written one after another *)
RECURSIVE EncodeErisLegsGroupList(_)
EncodeErisLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeErisLegsGroup(Head(messages)) \o EncodeErisLegsGroupList(Tail(messages))

(* As many Eris Legs Group as the field that counts them says *)
RECURSIVE ReadErisLegsGroupList(_, _)
ReadErisLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeErisLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadErisLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Eris Legs Group of each kind, for the lists that carry them *)
OneErisLegsGroup == { ZeroErisLegsGroup }

(***************************************************************************)
(* Eris Legs Groups                                                        *)
(***************************************************************************)

ErisLegsGroups ==
    [ blockLength   : Sample(2),
      erisLegsGroup : SampleLists(OneErisLegsGroup) ]

EncodeErisLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.erisLegsGroup), 1)
        \o EncodeErisLegsGroupList(message.erisLegsGroup)

DecodeErisLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET erisLegsGroup == ReadErisLegsGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~erisLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength   |-> blockLength.value,
         erisLegsGroup |-> erisLegsGroup.value ], erisLegsGroup.rest)

ZeroErisLegsGroups ==
    [ blockLength   |-> [i \in 1 .. 2 |-> 0],
      erisLegsGroup |-> << >> ]

(* Eris Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedErisLegsGroups ==
    { ZeroErisLegsGroups }
        \cup { [ZeroErisLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroErisLegsGroups EXCEPT !.erisLegsGroup = one] : one \in SampleLists(OneErisLegsGroup) }

(***************************************************************************)
(* Md Instrument Definition Eris                                           *)
(***************************************************************************)

MdInstrumentDefinitionEris ==
    [ securityGroup12         : Sample(12),
      symbol                  : Sample(50),
      securityType4           : Sample(4),
      productOptional         : Sample(1),
      securityExchange        : Sample(4),
      maturityDate            : Sample(2),
      currency                : Sample(3),
      minPriceIncrement       : MinPriceIncrement,
      securityUpdateAction    : Sample(1),
      rateType                : Sample(2),
      couponRate              : Sample(4),
      userDefinedInstrument   : Sample(1),
      applId                  : Sample(2),
      erisFeedTypesGroups     : ErisFeedTypesGroups,
      eventsGroups            : EventsGroups3,
      erisSecurityAltIdGroups : ErisSecurityAltIdGroups3,
      erisLegsGroups          : ErisLegsGroups ]

EncodeMdInstrumentDefinitionEris(message) ==
    message.securityGroup12
        \o message.symbol
        \o message.securityType4
        \o message.productOptional
        \o message.securityExchange
        \o message.maturityDate
        \o message.currency
        \o EncodeMinPriceIncrement(message.minPriceIncrement)
        \o message.securityUpdateAction
        \o message.rateType
        \o message.couponRate
        \o message.userDefinedInstrument
        \o message.applId
        \o EncodeErisFeedTypesGroups(message.erisFeedTypesGroups)
        \o EncodeEventsGroups3(message.eventsGroups)
        \o EncodeErisSecurityAltIdGroups3(message.erisSecurityAltIdGroups)
        \o EncodeErisLegsGroups(message.erisLegsGroups)

DecodeMdInstrumentDefinitionEris(bytes) ==
    LET securityGroup12 == ReadBytes(bytes, 12) IN IF ~securityGroup12.ok THEN Fail ELSE
    LET symbol == ReadBytes(securityGroup12.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityType4 == ReadBytes(symbol.rest, 4) IN IF ~securityType4.ok THEN Fail ELSE
    LET productOptional == ReadBytes(securityType4.rest, 1) IN IF ~productOptional.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(productOptional.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityExchange.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET currency == ReadBytes(maturityDate.rest, 3) IN IF ~currency.ok THEN Fail ELSE
    LET minPriceIncrement == DecodeMinPriceIncrement(currency.rest) IN IF ~minPriceIncrement.ok THEN Fail ELSE
    LET securityUpdateAction == ReadBytes(minPriceIncrement.rest, 1) IN IF ~securityUpdateAction.ok THEN Fail ELSE
    LET rateType == ReadBytes(securityUpdateAction.rest, 2) IN IF ~rateType.ok THEN Fail ELSE
    LET couponRate == ReadBytes(rateType.rest, 4) IN IF ~couponRate.ok THEN Fail ELSE
    LET userDefinedInstrument == ReadBytes(couponRate.rest, 1) IN IF ~userDefinedInstrument.ok THEN Fail ELSE
    LET applId == ReadBytes(userDefinedInstrument.rest, 2) IN IF ~applId.ok THEN Fail ELSE
    LET erisFeedTypesGroups == DecodeErisFeedTypesGroups(applId.rest) IN IF ~erisFeedTypesGroups.ok THEN Fail ELSE
    LET eventsGroups == DecodeEventsGroups3(erisFeedTypesGroups.rest) IN IF ~eventsGroups.ok THEN Fail ELSE
    LET erisSecurityAltIdGroups == DecodeErisSecurityAltIdGroups3(eventsGroups.rest) IN IF ~erisSecurityAltIdGroups.ok THEN Fail ELSE
    LET erisLegsGroups == DecodeErisLegsGroups(erisSecurityAltIdGroups.rest) IN IF ~erisLegsGroups.ok THEN Fail ELSE
    Ok([ securityGroup12         |-> securityGroup12.value,
         symbol                  |-> symbol.value,
         securityType4           |-> securityType4.value,
         productOptional         |-> productOptional.value,
         securityExchange        |-> securityExchange.value,
         maturityDate            |-> maturityDate.value,
         currency                |-> currency.value,
         minPriceIncrement       |-> minPriceIncrement.value,
         securityUpdateAction    |-> securityUpdateAction.value,
         rateType                |-> rateType.value,
         couponRate              |-> couponRate.value,
         userDefinedInstrument   |-> userDefinedInstrument.value,
         applId                  |-> applId.value,
         erisFeedTypesGroups     |-> erisFeedTypesGroups.value,
         eventsGroups            |-> eventsGroups.value,
         erisSecurityAltIdGroups |-> erisSecurityAltIdGroups.value,
         erisLegsGroups          |-> erisLegsGroups.value ], erisLegsGroups.rest)

ZeroMdInstrumentDefinitionEris ==
    [ securityGroup12         |-> [i \in 1 .. 12 |-> 0],
      symbol                  |-> [i \in 1 .. 50 |-> 0],
      securityType4           |-> [i \in 1 .. 4 |-> 0],
      productOptional         |-> [i \in 1 .. 1 |-> 0],
      securityExchange        |-> [i \in 1 .. 4 |-> 0],
      maturityDate            |-> [i \in 1 .. 2 |-> 0],
      currency                |-> [i \in 1 .. 3 |-> 0],
      minPriceIncrement       |-> ZeroMinPriceIncrement,
      securityUpdateAction    |-> [i \in 1 .. 1 |-> 0],
      rateType                |-> [i \in 1 .. 2 |-> 0],
      couponRate              |-> [i \in 1 .. 4 |-> 0],
      userDefinedInstrument   |-> [i \in 1 .. 1 |-> 0],
      applId                  |-> [i \in 1 .. 2 |-> 0],
      erisFeedTypesGroups     |-> ZeroErisFeedTypesGroups,
      eventsGroups            |-> ZeroEventsGroups3,
      erisSecurityAltIdGroups |-> ZeroErisSecurityAltIdGroups3,
      erisLegsGroups          |-> ZeroErisLegsGroups ]

(* Md Instrument Definition Eris at zero, then each field in turn at the values it is checked at *)
CheckedMdInstrumentDefinitionEris ==
    { ZeroMdInstrumentDefinitionEris }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.securityGroup12 = one] : one \in Sample(12) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.securityType4 = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.productOptional = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.currency = one] : one \in Sample(3) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.minPriceIncrement = one] : one \in CheckedMinPriceIncrement }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.securityUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.rateType = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.couponRate = one] : one \in Sample(4) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.userDefinedInstrument = one] : one \in Sample(1) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.applId = one] : one \in Sample(2) }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.erisFeedTypesGroups = one] : one \in CheckedErisFeedTypesGroups }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.eventsGroups = one] : one \in CheckedEventsGroups3 }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.erisSecurityAltIdGroups = one] : one \in CheckedErisSecurityAltIdGroups3 }
        \cup { [ZeroMdInstrumentDefinitionEris EXCEPT !.erisLegsGroups = one] : one \in CheckedErisLegsGroups }

(***************************************************************************)
(* Md Entry Size: 9 bytes                                                  *)
(***************************************************************************)

MdEntrySize3 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeMdEntrySize3(message) ==
    message.mantissa
        \o message.exponent

DecodeMdEntrySize3(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroMdEntrySize3 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Size at zero, then each field in turn at the values it is checked at *)
CheckedMdEntrySize3 ==
    { ZeroMdEntrySize3 }
        \cup { [ZeroMdEntrySize3 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMdEntrySize3 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear4 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear4(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear4(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear4 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear4 ==
    { ZeroMaturityMonthYear4 }
        \cup { [ZeroMaturityMonthYear4 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear4 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear4 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear4 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Unit Of Measure Qty Decimal Optional: 9 bytes                           *)
(***************************************************************************)

UnitOfMeasureQtyDecimalOptional ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeUnitOfMeasureQtyDecimalOptional(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeUnitOfMeasureQtyDecimalOptional(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroUnitOfMeasureQtyDecimalOptional ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Unit Of Measure Qty Decimal Optional at zero, then each field in turn at the values it is checked at *)
CheckedUnitOfMeasureQtyDecimalOptional ==
    { ZeroUnitOfMeasureQtyDecimalOptional }
        \cup { [ZeroUnitOfMeasureQtyDecimalOptional EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroUnitOfMeasureQtyDecimalOptional EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Strike Price Decimal Optional: 9 bytes                                  *)
(***************************************************************************)

StrikePriceDecimalOptional ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeStrikePriceDecimalOptional(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeStrikePriceDecimalOptional(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroStrikePriceDecimalOptional ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Strike Price Decimal Optional at zero, then each field in turn at the values it is checked at *)
CheckedStrikePriceDecimalOptional ==
    { ZeroStrikePriceDecimalOptional }
        \cup { [ZeroStrikePriceDecimalOptional EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroStrikePriceDecimalOptional EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Underlying Maturity Month Year: 5 bytes                                 *)
(***************************************************************************)

UnderlyingMaturityMonthYear4 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeUnderlyingMaturityMonthYear4(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeUnderlyingMaturityMonthYear4(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroUnderlyingMaturityMonthYear4 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingMaturityMonthYear4 ==
    { ZeroUnderlyingMaturityMonthYear4 }
        \cup { [ZeroUnderlyingMaturityMonthYear4 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingMaturityMonthYear4 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear4 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear4 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Block Underlyings Group: 68 bytes                                       *)
(***************************************************************************)

BlockUnderlyingsGroup4 ==
    [ underlyingSymbol            : Sample(50),
      underlyingMaturityMonthYear : UnderlyingMaturityMonthYear4,
      underlyingSecurityType      : Sample(9),
      underlyingSecurityExchange  : Sample(4) ]

EncodeBlockUnderlyingsGroup4(message) ==
    message.underlyingSymbol
        \o EncodeUnderlyingMaturityMonthYear4(message.underlyingMaturityMonthYear)
        \o message.underlyingSecurityType
        \o message.underlyingSecurityExchange

DecodeBlockUnderlyingsGroup4(bytes) ==
    LET underlyingSymbol == ReadBytes(bytes, 50) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingMaturityMonthYear == DecodeUnderlyingMaturityMonthYear4(underlyingSymbol.rest) IN IF ~underlyingMaturityMonthYear.ok THEN Fail ELSE
    LET underlyingSecurityType == ReadBytes(underlyingMaturityMonthYear.rest, 9) IN IF ~underlyingSecurityType.ok THEN Fail ELSE
    LET underlyingSecurityExchange == ReadBytes(underlyingSecurityType.rest, 4) IN IF ~underlyingSecurityExchange.ok THEN Fail ELSE
    Ok([ underlyingSymbol            |-> underlyingSymbol.value,
         underlyingMaturityMonthYear |-> underlyingMaturityMonthYear.value,
         underlyingSecurityType      |-> underlyingSecurityType.value,
         underlyingSecurityExchange  |-> underlyingSecurityExchange.value ], underlyingSecurityExchange.rest)

ZeroBlockUnderlyingsGroup4 ==
    [ underlyingSymbol            |-> [i \in 1 .. 50 |-> 0],
      underlyingMaturityMonthYear |-> ZeroUnderlyingMaturityMonthYear4,
      underlyingSecurityType      |-> [i \in 1 .. 9 |-> 0],
      underlyingSecurityExchange  |-> [i \in 1 .. 4 |-> 0] ]

(* Block Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroup4 ==
    { ZeroBlockUnderlyingsGroup4 }
        \cup { [ZeroBlockUnderlyingsGroup4 EXCEPT !.underlyingSymbol = one] : one \in Sample(50) }
        \cup { [ZeroBlockUnderlyingsGroup4 EXCEPT !.underlyingMaturityMonthYear = one] : one \in CheckedUnderlyingMaturityMonthYear4 }
        \cup { [ZeroBlockUnderlyingsGroup4 EXCEPT !.underlyingSecurityType = one] : one \in Sample(9) }
        \cup { [ZeroBlockUnderlyingsGroup4 EXCEPT !.underlyingSecurityExchange = one] : one \in Sample(4) }

(* A run of Block Underlyings Group, written one after another *)
RECURSIVE EncodeBlockUnderlyingsGroup4List(_)
EncodeBlockUnderlyingsGroup4List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBlockUnderlyingsGroup4(Head(messages)) \o EncodeBlockUnderlyingsGroup4List(Tail(messages))

(* As many Block Underlyings Group as the field that counts them says *)
RECURSIVE ReadBlockUnderlyingsGroup4List(_, _)
ReadBlockUnderlyingsGroup4List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBlockUnderlyingsGroup4(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBlockUnderlyingsGroup4List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Block Underlyings Group of each kind, for the lists that carry them *)
OneBlockUnderlyingsGroup4 == { ZeroBlockUnderlyingsGroup4 }

(***************************************************************************)
(* Block Underlyings Groups                                                *)
(***************************************************************************)

BlockUnderlyingsGroups4 ==
    [ blockLength           : Sample(2),
      blockUnderlyingsGroup : SampleLists(OneBlockUnderlyingsGroup4) ]

EncodeBlockUnderlyingsGroups4(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.blockUnderlyingsGroup), 1)
        \o EncodeBlockUnderlyingsGroup4List(message.blockUnderlyingsGroup)

DecodeBlockUnderlyingsGroups4(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET blockUnderlyingsGroup == ReadBlockUnderlyingsGroup4List(numInGroup8.rest, numInGroup8.value) IN IF ~blockUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         blockUnderlyingsGroup |-> blockUnderlyingsGroup.value ], blockUnderlyingsGroup.rest)

ZeroBlockUnderlyingsGroups4 ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      blockUnderlyingsGroup |-> << >> ]

(* Block Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroups4 ==
    { ZeroBlockUnderlyingsGroups4 }
        \cup { [ZeroBlockUnderlyingsGroups4 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBlockUnderlyingsGroups4 EXCEPT !.blockUnderlyingsGroup = one] : one \in SampleLists(OneBlockUnderlyingsGroup4) }

(***************************************************************************)
(* Trade Blocks Party Ids Group: 52 bytes                                  *)
(***************************************************************************)

TradeBlocksPartyIdsGroup3 ==
    [ partyId   : Sample(50),
      partyRole : Sample(2) ]

EncodeTradeBlocksPartyIdsGroup3(message) ==
    message.partyId
        \o message.partyRole

DecodeTradeBlocksPartyIdsGroup3(bytes) ==
    LET partyId == ReadBytes(bytes, 50) IN IF ~partyId.ok THEN Fail ELSE
    LET partyRole == ReadBytes(partyId.rest, 2) IN IF ~partyRole.ok THEN Fail ELSE
    Ok([ partyId   |-> partyId.value,
         partyRole |-> partyRole.value ], partyRole.rest)

ZeroTradeBlocksPartyIdsGroup3 ==
    [ partyId   |-> [i \in 1 .. 50 |-> 0],
      partyRole |-> [i \in 1 .. 2 |-> 0] ]

(* Trade Blocks Party Ids Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksPartyIdsGroup3 ==
    { ZeroTradeBlocksPartyIdsGroup3 }
        \cup { [ZeroTradeBlocksPartyIdsGroup3 EXCEPT !.partyId = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksPartyIdsGroup3 EXCEPT !.partyRole = one] : one \in Sample(2) }

(* A run of Trade Blocks Party Ids Group, written one after another *)
RECURSIVE EncodeTradeBlocksPartyIdsGroup3List(_)
EncodeTradeBlocksPartyIdsGroup3List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksPartyIdsGroup3(Head(messages)) \o EncodeTradeBlocksPartyIdsGroup3List(Tail(messages))

(* As many Trade Blocks Party Ids Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksPartyIdsGroup3List(_, _)
ReadTradeBlocksPartyIdsGroup3List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksPartyIdsGroup3(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksPartyIdsGroup3List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Party Ids Group of each kind, for the lists that carry them *)
OneTradeBlocksPartyIdsGroup3 == { ZeroTradeBlocksPartyIdsGroup3 }

(***************************************************************************)
(* Trade Blocks Party Ids Groups                                           *)
(***************************************************************************)

TradeBlocksPartyIdsGroups3 ==
    [ blockLength              : Sample(2),
      tradeBlocksPartyIdsGroup : SampleLists(OneTradeBlocksPartyIdsGroup3) ]

EncodeTradeBlocksPartyIdsGroups3(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksPartyIdsGroup), 1)
        \o EncodeTradeBlocksPartyIdsGroup3List(message.tradeBlocksPartyIdsGroup)

DecodeTradeBlocksPartyIdsGroups3(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksPartyIdsGroup == ReadTradeBlocksPartyIdsGroup3List(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksPartyIdsGroup.ok THEN Fail ELSE
    Ok([ blockLength              |-> blockLength.value,
         tradeBlocksPartyIdsGroup |-> tradeBlocksPartyIdsGroup.value ], tradeBlocksPartyIdsGroup.rest)

ZeroTradeBlocksPartyIdsGroups3 ==
    [ blockLength              |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksPartyIdsGroup |-> << >> ]

(* Trade Blocks Party Ids Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksPartyIdsGroups3 ==
    { ZeroTradeBlocksPartyIdsGroups3 }
        \cup { [ZeroTradeBlocksPartyIdsGroups3 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksPartyIdsGroups3 EXCEPT !.tradeBlocksPartyIdsGroup = one] : one \in SampleLists(OneTradeBlocksPartyIdsGroup3) }

(***************************************************************************)
(* Leg Maturity Month Year: 5 bytes                                        *)
(***************************************************************************)

LegMaturityMonthYear3 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeLegMaturityMonthYear3(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeLegMaturityMonthYear3(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroLegMaturityMonthYear3 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedLegMaturityMonthYear3 ==
    { ZeroLegMaturityMonthYear3 }
        \cup { [ZeroLegMaturityMonthYear3 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroLegMaturityMonthYear3 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroLegMaturityMonthYear3 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroLegMaturityMonthYear3 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Leg Strike Price Decimal 64 Null: 9 bytes                               *)
(***************************************************************************)

LegStrikePriceDecimal64Null ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeLegStrikePriceDecimal64Null(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeLegStrikePriceDecimal64Null(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroLegStrikePriceDecimal64Null ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Strike Price Decimal 64 Null at zero, then each field in turn at the values it is checked at *)
CheckedLegStrikePriceDecimal64Null ==
    { ZeroLegStrikePriceDecimal64Null }
        \cup { [ZeroLegStrikePriceDecimal64Null EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroLegStrikePriceDecimal64Null EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Leg Unit Of Measure Qty Decimal 64 Null: 9 bytes                        *)
(***************************************************************************)

LegUnitOfMeasureQtyDecimal64Null ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeLegUnitOfMeasureQtyDecimal64Null(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeLegUnitOfMeasureQtyDecimal64Null(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroLegUnitOfMeasureQtyDecimal64Null ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Leg Unit Of Measure Qty Decimal 64 Null at zero, then each field in turn at the values it is checked at *)
CheckedLegUnitOfMeasureQtyDecimal64Null ==
    { ZeroLegUnitOfMeasureQtyDecimal64Null }
        \cup { [ZeroLegUnitOfMeasureQtyDecimal64Null EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroLegUnitOfMeasureQtyDecimal64Null EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Trade Blocks Legs Group: 137 bytes                                      *)
(***************************************************************************)

TradeBlocksLegsGroup ==
    [ legSymbol                        : Sample(50),
      legSecurityId                    : Sample(8),
      legSecurityGroup                 : Sample(12),
      legId                            : Sample(17),
      legSecurityType                  : Sample(9),
      legMaturityMonthYear             : LegMaturityMonthYear3,
      legMaturityDate                  : Sample(2),
      legStrikePriceDecimal64Null      : LegStrikePriceDecimal64Null,
      legUnitOfMeasure                 : Sample(5),
      legUnitOfMeasureQtyDecimal64Null : LegUnitOfMeasureQtyDecimal64Null,
      legSecurityExchange              : Sample(4),
      legRatioQty                      : Sample(2),
      legSide                          : Sample(1),
      legPutOrCall                     : Sample(1),
      legUnitOfMeasureCurrency         : Sample(3) ]

EncodeTradeBlocksLegsGroup(message) ==
    message.legSymbol
        \o message.legSecurityId
        \o message.legSecurityGroup
        \o message.legId
        \o message.legSecurityType
        \o EncodeLegMaturityMonthYear3(message.legMaturityMonthYear)
        \o message.legMaturityDate
        \o EncodeLegStrikePriceDecimal64Null(message.legStrikePriceDecimal64Null)
        \o message.legUnitOfMeasure
        \o EncodeLegUnitOfMeasureQtyDecimal64Null(message.legUnitOfMeasureQtyDecimal64Null)
        \o message.legSecurityExchange
        \o message.legRatioQty
        \o message.legSide
        \o message.legPutOrCall
        \o message.legUnitOfMeasureCurrency

DecodeTradeBlocksLegsGroup(bytes) ==
    LET legSymbol == ReadBytes(bytes, 50) IN IF ~legSymbol.ok THEN Fail ELSE
    LET legSecurityId == ReadBytes(legSymbol.rest, 8) IN IF ~legSecurityId.ok THEN Fail ELSE
    LET legSecurityGroup == ReadBytes(legSecurityId.rest, 12) IN IF ~legSecurityGroup.ok THEN Fail ELSE
    LET legId == ReadBytes(legSecurityGroup.rest, 17) IN IF ~legId.ok THEN Fail ELSE
    LET legSecurityType == ReadBytes(legId.rest, 9) IN IF ~legSecurityType.ok THEN Fail ELSE
    LET legMaturityMonthYear == DecodeLegMaturityMonthYear3(legSecurityType.rest) IN IF ~legMaturityMonthYear.ok THEN Fail ELSE
    LET legMaturityDate == ReadBytes(legMaturityMonthYear.rest, 2) IN IF ~legMaturityDate.ok THEN Fail ELSE
    LET legStrikePriceDecimal64Null == DecodeLegStrikePriceDecimal64Null(legMaturityDate.rest) IN IF ~legStrikePriceDecimal64Null.ok THEN Fail ELSE
    LET legUnitOfMeasure == ReadBytes(legStrikePriceDecimal64Null.rest, 5) IN IF ~legUnitOfMeasure.ok THEN Fail ELSE
    LET legUnitOfMeasureQtyDecimal64Null == DecodeLegUnitOfMeasureQtyDecimal64Null(legUnitOfMeasure.rest) IN IF ~legUnitOfMeasureQtyDecimal64Null.ok THEN Fail ELSE
    LET legSecurityExchange == ReadBytes(legUnitOfMeasureQtyDecimal64Null.rest, 4) IN IF ~legSecurityExchange.ok THEN Fail ELSE
    LET legRatioQty == ReadBytes(legSecurityExchange.rest, 2) IN IF ~legRatioQty.ok THEN Fail ELSE
    LET legSide == ReadBytes(legRatioQty.rest, 1) IN IF ~legSide.ok THEN Fail ELSE
    LET legPutOrCall == ReadBytes(legSide.rest, 1) IN IF ~legPutOrCall.ok THEN Fail ELSE
    LET legUnitOfMeasureCurrency == ReadBytes(legPutOrCall.rest, 3) IN IF ~legUnitOfMeasureCurrency.ok THEN Fail ELSE
    Ok([ legSymbol                        |-> legSymbol.value,
         legSecurityId                    |-> legSecurityId.value,
         legSecurityGroup                 |-> legSecurityGroup.value,
         legId                            |-> legId.value,
         legSecurityType                  |-> legSecurityType.value,
         legMaturityMonthYear             |-> legMaturityMonthYear.value,
         legMaturityDate                  |-> legMaturityDate.value,
         legStrikePriceDecimal64Null      |-> legStrikePriceDecimal64Null.value,
         legUnitOfMeasure                 |-> legUnitOfMeasure.value,
         legUnitOfMeasureQtyDecimal64Null |-> legUnitOfMeasureQtyDecimal64Null.value,
         legSecurityExchange              |-> legSecurityExchange.value,
         legRatioQty                      |-> legRatioQty.value,
         legSide                          |-> legSide.value,
         legPutOrCall                     |-> legPutOrCall.value,
         legUnitOfMeasureCurrency         |-> legUnitOfMeasureCurrency.value ], legUnitOfMeasureCurrency.rest)

ZeroTradeBlocksLegsGroup ==
    [ legSymbol                        |-> [i \in 1 .. 50 |-> 0],
      legSecurityId                    |-> [i \in 1 .. 8 |-> 0],
      legSecurityGroup                 |-> [i \in 1 .. 12 |-> 0],
      legId                            |-> [i \in 1 .. 17 |-> 0],
      legSecurityType                  |-> [i \in 1 .. 9 |-> 0],
      legMaturityMonthYear             |-> ZeroLegMaturityMonthYear3,
      legMaturityDate                  |-> [i \in 1 .. 2 |-> 0],
      legStrikePriceDecimal64Null      |-> ZeroLegStrikePriceDecimal64Null,
      legUnitOfMeasure                 |-> [i \in 1 .. 5 |-> 0],
      legUnitOfMeasureQtyDecimal64Null |-> ZeroLegUnitOfMeasureQtyDecimal64Null,
      legSecurityExchange              |-> [i \in 1 .. 4 |-> 0],
      legRatioQty                      |-> [i \in 1 .. 2 |-> 0],
      legSide                          |-> [i \in 1 .. 1 |-> 0],
      legPutOrCall                     |-> [i \in 1 .. 1 |-> 0],
      legUnitOfMeasureCurrency         |-> [i \in 1 .. 3 |-> 0] ]

(* Trade Blocks Legs Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksLegsGroup ==
    { ZeroTradeBlocksLegsGroup }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legSymbol = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legSecurityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legSecurityGroup = one] : one \in Sample(12) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legId = one] : one \in Sample(17) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legSecurityType = one] : one \in Sample(9) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legMaturityMonthYear = one] : one \in CheckedLegMaturityMonthYear3 }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legMaturityDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legStrikePriceDecimal64Null = one] : one \in CheckedLegStrikePriceDecimal64Null }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legUnitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legUnitOfMeasureQtyDecimal64Null = one] : one \in CheckedLegUnitOfMeasureQtyDecimal64Null }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legSecurityExchange = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legRatioQty = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legPutOrCall = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksLegsGroup EXCEPT !.legUnitOfMeasureCurrency = one] : one \in Sample(3) }

(* A run of Trade Blocks Legs Group, written one after another *)
RECURSIVE EncodeTradeBlocksLegsGroupList(_)
EncodeTradeBlocksLegsGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksLegsGroup(Head(messages)) \o EncodeTradeBlocksLegsGroupList(Tail(messages))

(* As many Trade Blocks Legs Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksLegsGroupList(_, _)
ReadTradeBlocksLegsGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksLegsGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksLegsGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Legs Group of each kind, for the lists that carry them *)
OneTradeBlocksLegsGroup == { ZeroTradeBlocksLegsGroup }

(***************************************************************************)
(* Trade Blocks Legs Groups                                                *)
(***************************************************************************)

TradeBlocksLegsGroups ==
    [ blockLength          : Sample(2),
      tradeBlocksLegsGroup : SampleLists(OneTradeBlocksLegsGroup) ]

EncodeTradeBlocksLegsGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksLegsGroup), 1)
        \o EncodeTradeBlocksLegsGroupList(message.tradeBlocksLegsGroup)

DecodeTradeBlocksLegsGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksLegsGroup == ReadTradeBlocksLegsGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksLegsGroup.ok THEN Fail ELSE
    Ok([ blockLength          |-> blockLength.value,
         tradeBlocksLegsGroup |-> tradeBlocksLegsGroup.value ], tradeBlocksLegsGroup.rest)

ZeroTradeBlocksLegsGroups ==
    [ blockLength          |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksLegsGroup |-> << >> ]

(* Trade Blocks Legs Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksLegsGroups ==
    { ZeroTradeBlocksLegsGroups }
        \cup { [ZeroTradeBlocksLegsGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksLegsGroups EXCEPT !.tradeBlocksLegsGroup = one] : one \in SampleLists(OneTradeBlocksLegsGroup) }

(***************************************************************************)
(* Trade Blocks Group                                                      *)
(***************************************************************************)

TradeBlocksGroup ==
    [ mdUpdateAction                  : Sample(1),
      securityId                      : Sample(8),
      rptSeq                          : Sample(4),
      mdEntryPx                       : Sample(8),
      mdEntrySize                     : MdEntrySize3,
      numberOfOrders                  : Sample(4),
      tradeId                         : Sample(4),
      aggressorSide                   : Sample(1),
      symbol                          : Sample(50),
      securityGroup12                 : Sample(12),
      securityType                    : Sample(9),
      securitySubType                 : Sample(2),
      maturityMonthYear               : MaturityMonthYear4,
      securityExchange4               : Sample(4),
      maturityDate                    : Sample(2),
      unitOfMeasure                   : Sample(5),
      unitOfMeasureCurrency3          : Sample(3),
      unitOfMeasureQtyDecimalOptional : UnitOfMeasureQtyDecimalOptional,
      couponRate                      : Sample(4),
      priceType                       : Sample(2),
      trdType                         : Sample(1),
      mdEntryId                       : Sample(26),
      putOrCall                       : Sample(1),
      strikePriceDecimalOptional      : StrikePriceDecimalOptional,
      restructuringType               : Sample(2),
      seniority                       : Sample(2),
      referenceId100                  : Sample(100),
      strategyLinkId                  : Sample(26),
      legRefId                        : Sample(17),
      blockUnderlyingsGroups          : BlockUnderlyingsGroups4,
      tradeBlocksPartyIdsGroups       : TradeBlocksPartyIdsGroups3,
      tradeBlocksLegsGroups           : TradeBlocksLegsGroups ]

EncodeTradeBlocksGroup(message) ==
    message.mdUpdateAction
        \o message.securityId
        \o message.rptSeq
        \o message.mdEntryPx
        \o EncodeMdEntrySize3(message.mdEntrySize)
        \o message.numberOfOrders
        \o message.tradeId
        \o message.aggressorSide
        \o message.symbol
        \o message.securityGroup12
        \o message.securityType
        \o message.securitySubType
        \o EncodeMaturityMonthYear4(message.maturityMonthYear)
        \o message.securityExchange4
        \o message.maturityDate
        \o message.unitOfMeasure
        \o message.unitOfMeasureCurrency3
        \o EncodeUnitOfMeasureQtyDecimalOptional(message.unitOfMeasureQtyDecimalOptional)
        \o message.couponRate
        \o message.priceType
        \o message.trdType
        \o message.mdEntryId
        \o message.putOrCall
        \o EncodeStrikePriceDecimalOptional(message.strikePriceDecimalOptional)
        \o message.restructuringType
        \o message.seniority
        \o message.referenceId100
        \o message.strategyLinkId
        \o message.legRefId
        \o EncodeBlockUnderlyingsGroups4(message.blockUnderlyingsGroups)
        \o EncodeTradeBlocksPartyIdsGroups3(message.tradeBlocksPartyIdsGroups)
        \o EncodeTradeBlocksLegsGroups(message.tradeBlocksLegsGroups)

DecodeTradeBlocksGroup(bytes) ==
    LET mdUpdateAction == ReadBytes(bytes, 1) IN IF ~mdUpdateAction.ok THEN Fail ELSE
    LET securityId == ReadBytes(mdUpdateAction.rest, 8) IN IF ~securityId.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(securityId.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(rptSeq.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == DecodeMdEntrySize3(mdEntryPx.rest) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET numberOfOrders == ReadBytes(mdEntrySize.rest, 4) IN IF ~numberOfOrders.ok THEN Fail ELSE
    LET tradeId == ReadBytes(numberOfOrders.rest, 4) IN IF ~tradeId.ok THEN Fail ELSE
    LET aggressorSide == ReadBytes(tradeId.rest, 1) IN IF ~aggressorSide.ok THEN Fail ELSE
    LET symbol == ReadBytes(aggressorSide.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityGroup12 == ReadBytes(symbol.rest, 12) IN IF ~securityGroup12.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityGroup12.rest, 9) IN IF ~securityType.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(securityType.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear4(securitySubType.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET securityExchange4 == ReadBytes(maturityMonthYear.rest, 4) IN IF ~securityExchange4.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(securityExchange4.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(maturityDate.rest, 5) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureCurrency3 == ReadBytes(unitOfMeasure.rest, 3) IN IF ~unitOfMeasureCurrency3.ok THEN Fail ELSE
    LET unitOfMeasureQtyDecimalOptional == DecodeUnitOfMeasureQtyDecimalOptional(unitOfMeasureCurrency3.rest) IN IF ~unitOfMeasureQtyDecimalOptional.ok THEN Fail ELSE
    LET couponRate == ReadBytes(unitOfMeasureQtyDecimalOptional.rest, 4) IN IF ~couponRate.ok THEN Fail ELSE
    LET priceType == ReadBytes(couponRate.rest, 2) IN IF ~priceType.ok THEN Fail ELSE
    LET trdType == ReadBytes(priceType.rest, 1) IN IF ~trdType.ok THEN Fail ELSE
    LET mdEntryId == ReadBytes(trdType.rest, 26) IN IF ~mdEntryId.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(mdEntryId.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET strikePriceDecimalOptional == DecodeStrikePriceDecimalOptional(putOrCall.rest) IN IF ~strikePriceDecimalOptional.ok THEN Fail ELSE
    LET restructuringType == ReadBytes(strikePriceDecimalOptional.rest, 2) IN IF ~restructuringType.ok THEN Fail ELSE
    LET seniority == ReadBytes(restructuringType.rest, 2) IN IF ~seniority.ok THEN Fail ELSE
    LET referenceId100 == ReadBytes(seniority.rest, 100) IN IF ~referenceId100.ok THEN Fail ELSE
    LET strategyLinkId == ReadBytes(referenceId100.rest, 26) IN IF ~strategyLinkId.ok THEN Fail ELSE
    LET legRefId == ReadBytes(strategyLinkId.rest, 17) IN IF ~legRefId.ok THEN Fail ELSE
    LET blockUnderlyingsGroups == DecodeBlockUnderlyingsGroups4(legRefId.rest) IN IF ~blockUnderlyingsGroups.ok THEN Fail ELSE
    LET tradeBlocksPartyIdsGroups == DecodeTradeBlocksPartyIdsGroups3(blockUnderlyingsGroups.rest) IN IF ~tradeBlocksPartyIdsGroups.ok THEN Fail ELSE
    LET tradeBlocksLegsGroups == DecodeTradeBlocksLegsGroups(tradeBlocksPartyIdsGroups.rest) IN IF ~tradeBlocksLegsGroups.ok THEN Fail ELSE
    Ok([ mdUpdateAction                  |-> mdUpdateAction.value,
         securityId                      |-> securityId.value,
         rptSeq                          |-> rptSeq.value,
         mdEntryPx                       |-> mdEntryPx.value,
         mdEntrySize                     |-> mdEntrySize.value,
         numberOfOrders                  |-> numberOfOrders.value,
         tradeId                         |-> tradeId.value,
         aggressorSide                   |-> aggressorSide.value,
         symbol                          |-> symbol.value,
         securityGroup12                 |-> securityGroup12.value,
         securityType                    |-> securityType.value,
         securitySubType                 |-> securitySubType.value,
         maturityMonthYear               |-> maturityMonthYear.value,
         securityExchange4               |-> securityExchange4.value,
         maturityDate                    |-> maturityDate.value,
         unitOfMeasure                   |-> unitOfMeasure.value,
         unitOfMeasureCurrency3          |-> unitOfMeasureCurrency3.value,
         unitOfMeasureQtyDecimalOptional |-> unitOfMeasureQtyDecimalOptional.value,
         couponRate                      |-> couponRate.value,
         priceType                       |-> priceType.value,
         trdType                         |-> trdType.value,
         mdEntryId                       |-> mdEntryId.value,
         putOrCall                       |-> putOrCall.value,
         strikePriceDecimalOptional      |-> strikePriceDecimalOptional.value,
         restructuringType               |-> restructuringType.value,
         seniority                       |-> seniority.value,
         referenceId100                  |-> referenceId100.value,
         strategyLinkId                  |-> strategyLinkId.value,
         legRefId                        |-> legRefId.value,
         blockUnderlyingsGroups          |-> blockUnderlyingsGroups.value,
         tradeBlocksPartyIdsGroups       |-> tradeBlocksPartyIdsGroups.value,
         tradeBlocksLegsGroups           |-> tradeBlocksLegsGroups.value ], tradeBlocksLegsGroups.rest)

ZeroTradeBlocksGroup ==
    [ mdUpdateAction                  |-> [i \in 1 .. 1 |-> 0],
      securityId                      |-> [i \in 1 .. 8 |-> 0],
      rptSeq                          |-> [i \in 1 .. 4 |-> 0],
      mdEntryPx                       |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize                     |-> ZeroMdEntrySize3,
      numberOfOrders                  |-> [i \in 1 .. 4 |-> 0],
      tradeId                         |-> [i \in 1 .. 4 |-> 0],
      aggressorSide                   |-> [i \in 1 .. 1 |-> 0],
      symbol                          |-> [i \in 1 .. 50 |-> 0],
      securityGroup12                 |-> [i \in 1 .. 12 |-> 0],
      securityType                    |-> [i \in 1 .. 9 |-> 0],
      securitySubType                 |-> [i \in 1 .. 2 |-> 0],
      maturityMonthYear               |-> ZeroMaturityMonthYear4,
      securityExchange4               |-> [i \in 1 .. 4 |-> 0],
      maturityDate                    |-> [i \in 1 .. 2 |-> 0],
      unitOfMeasure                   |-> [i \in 1 .. 5 |-> 0],
      unitOfMeasureCurrency3          |-> [i \in 1 .. 3 |-> 0],
      unitOfMeasureQtyDecimalOptional |-> ZeroUnitOfMeasureQtyDecimalOptional,
      couponRate                      |-> [i \in 1 .. 4 |-> 0],
      priceType                       |-> [i \in 1 .. 2 |-> 0],
      trdType                         |-> [i \in 1 .. 1 |-> 0],
      mdEntryId                       |-> [i \in 1 .. 26 |-> 0],
      putOrCall                       |-> [i \in 1 .. 1 |-> 0],
      strikePriceDecimalOptional      |-> ZeroStrikePriceDecimalOptional,
      restructuringType               |-> [i \in 1 .. 2 |-> 0],
      seniority                       |-> [i \in 1 .. 2 |-> 0],
      referenceId100                  |-> [i \in 1 .. 100 |-> 0],
      strategyLinkId                  |-> [i \in 1 .. 26 |-> 0],
      legRefId                        |-> [i \in 1 .. 17 |-> 0],
      blockUnderlyingsGroups          |-> ZeroBlockUnderlyingsGroups4,
      tradeBlocksPartyIdsGroups       |-> ZeroTradeBlocksPartyIdsGroups3,
      tradeBlocksLegsGroups           |-> ZeroTradeBlocksLegsGroups ]

(* Trade Blocks Group at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksGroup ==
    { ZeroTradeBlocksGroup }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.mdUpdateAction = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.securityId = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.mdEntrySize = one] : one \in CheckedMdEntrySize3 }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.numberOfOrders = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.tradeId = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.aggressorSide = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.securityGroup12 = one] : one \in Sample(12) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.securityType = one] : one \in Sample(9) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear4 }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.securityExchange4 = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.unitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.unitOfMeasureCurrency3 = one] : one \in Sample(3) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.unitOfMeasureQtyDecimalOptional = one] : one \in CheckedUnitOfMeasureQtyDecimalOptional }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.couponRate = one] : one \in Sample(4) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.priceType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.trdType = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.mdEntryId = one] : one \in Sample(26) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.strikePriceDecimalOptional = one] : one \in CheckedStrikePriceDecimalOptional }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.restructuringType = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.seniority = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.referenceId100 = one] : one \in Sample(100) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.strategyLinkId = one] : one \in Sample(26) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.legRefId = one] : one \in Sample(17) }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.blockUnderlyingsGroups = one] : one \in CheckedBlockUnderlyingsGroups4 }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.tradeBlocksPartyIdsGroups = one] : one \in CheckedTradeBlocksPartyIdsGroups3 }
        \cup { [ZeroTradeBlocksGroup EXCEPT !.tradeBlocksLegsGroups = one] : one \in CheckedTradeBlocksLegsGroups }

(* A run of Trade Blocks Group, written one after another *)
RECURSIVE EncodeTradeBlocksGroupList(_)
EncodeTradeBlocksGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTradeBlocksGroup(Head(messages)) \o EncodeTradeBlocksGroupList(Tail(messages))

(* As many Trade Blocks Group as the field that counts them says *)
RECURSIVE ReadTradeBlocksGroupList(_, _)
ReadTradeBlocksGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeTradeBlocksGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTradeBlocksGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Trade Blocks Group of each kind, for the lists that carry them *)
OneTradeBlocksGroup == { ZeroTradeBlocksGroup }

(***************************************************************************)
(* Trade Blocks Groups                                                     *)
(***************************************************************************)

TradeBlocksGroups ==
    [ blockLength      : Sample(2),
      tradeBlocksGroup : SampleLists(OneTradeBlocksGroup) ]

EncodeTradeBlocksGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.tradeBlocksGroup), 1)
        \o EncodeTradeBlocksGroupList(message.tradeBlocksGroup)

DecodeTradeBlocksGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET tradeBlocksGroup == ReadTradeBlocksGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~tradeBlocksGroup.ok THEN Fail ELSE
    Ok([ blockLength      |-> blockLength.value,
         tradeBlocksGroup |-> tradeBlocksGroup.value ], tradeBlocksGroup.rest)

ZeroTradeBlocksGroups ==
    [ blockLength      |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksGroup |-> << >> ]

(* Trade Blocks Groups at zero, then each field in turn at the values it is checked at *)
CheckedTradeBlocksGroups ==
    { ZeroTradeBlocksGroups }
        \cup { [ZeroTradeBlocksGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTradeBlocksGroups EXCEPT !.tradeBlocksGroup = one] : one \in SampleLists(OneTradeBlocksGroup) }

(***************************************************************************)
(* Md Incremental Refresh Trade Blocks                                     *)
(***************************************************************************)

MdIncrementalRefreshTradeBlocks ==
    [ transactTimeOptional : Sample(8),
      matchEventIndicator  : Sample(1),
      batchTotalMessages   : Sample(2),
      tradeDate            : Sample(2),
      tradeBlocksGroups    : TradeBlocksGroups ]

EncodeMdIncrementalRefreshTradeBlocks(message) ==
    message.transactTimeOptional
        \o message.matchEventIndicator
        \o message.batchTotalMessages
        \o message.tradeDate
        \o EncodeTradeBlocksGroups(message.tradeBlocksGroups)

DecodeMdIncrementalRefreshTradeBlocks(bytes) ==
    LET transactTimeOptional == ReadBytes(bytes, 8) IN IF ~transactTimeOptional.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(transactTimeOptional.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessages == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessages.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(batchTotalMessages.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET tradeBlocksGroups == DecodeTradeBlocksGroups(tradeDate.rest) IN IF ~tradeBlocksGroups.ok THEN Fail ELSE
    Ok([ transactTimeOptional |-> transactTimeOptional.value,
         matchEventIndicator  |-> matchEventIndicator.value,
         batchTotalMessages   |-> batchTotalMessages.value,
         tradeDate            |-> tradeDate.value,
         tradeBlocksGroups    |-> tradeBlocksGroups.value ], tradeBlocksGroups.rest)

ZeroMdIncrementalRefreshTradeBlocks ==
    [ transactTimeOptional |-> [i \in 1 .. 8 |-> 0],
      matchEventIndicator  |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessages   |-> [i \in 1 .. 2 |-> 0],
      tradeDate            |-> [i \in 1 .. 2 |-> 0],
      tradeBlocksGroups    |-> ZeroTradeBlocksGroups ]

(* Md Incremental Refresh Trade Blocks at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshTradeBlocks ==
    { ZeroMdIncrementalRefreshTradeBlocks }
        \cup { [ZeroMdIncrementalRefreshTradeBlocks EXCEPT !.transactTimeOptional = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocks EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocks EXCEPT !.batchTotalMessages = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocks EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshTradeBlocks EXCEPT !.tradeBlocksGroups = one] : one \in CheckedTradeBlocksGroups }

(***************************************************************************)
(* Md Entry Size: 9 bytes                                                  *)
(***************************************************************************)

MdEntrySize4 ==
    [ mantissa : Sample(8),
      exponent : Sample(1) ]

EncodeMdEntrySize4(message) ==
    message.mantissa
        \o message.exponent

DecodeMdEntrySize4(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponent == ReadBytes(mantissa.rest, 1) IN IF ~exponent.ok THEN Fail ELSE
    Ok([ mantissa |-> mantissa.value,
         exponent |-> exponent.value ], exponent.rest)

ZeroMdEntrySize4 ==
    [ mantissa |-> [i \in 1 .. 8 |-> 0],
      exponent |-> [i \in 1 .. 1 |-> 0] ]

(* Md Entry Size at zero, then each field in turn at the values it is checked at *)
CheckedMdEntrySize4 ==
    { ZeroMdEntrySize4 }
        \cup { [ZeroMdEntrySize4 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroMdEntrySize4 EXCEPT !.exponent = one] : one \in Sample(1) }

(***************************************************************************)
(* Maturity Month Year: 5 bytes                                            *)
(***************************************************************************)

MaturityMonthYear5 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeMaturityMonthYear5(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeMaturityMonthYear5(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroMaturityMonthYear5 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedMaturityMonthYear5 ==
    { ZeroMaturityMonthYear5 }
        \cup { [ZeroMaturityMonthYear5 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroMaturityMonthYear5 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear5 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroMaturityMonthYear5 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Strike Price Decimal Optional: 9 bytes                                  *)
(***************************************************************************)

StrikePriceDecimalOptional2 ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeStrikePriceDecimalOptional2(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeStrikePriceDecimalOptional2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroStrikePriceDecimalOptional2 ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Strike Price Decimal Optional at zero, then each field in turn at the values it is checked at *)
CheckedStrikePriceDecimalOptional2 ==
    { ZeroStrikePriceDecimalOptional2 }
        \cup { [ZeroStrikePriceDecimalOptional2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroStrikePriceDecimalOptional2 EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Unit Of Measure Qty Decimal Optional: 9 bytes                           *)
(***************************************************************************)

UnitOfMeasureQtyDecimalOptional2 ==
    [ mantissa         : Sample(8),
      exponentOptional : Sample(1) ]

EncodeUnitOfMeasureQtyDecimalOptional2(message) ==
    message.mantissa
        \o message.exponentOptional

DecodeUnitOfMeasureQtyDecimalOptional2(bytes) ==
    LET mantissa == ReadBytes(bytes, 8) IN IF ~mantissa.ok THEN Fail ELSE
    LET exponentOptional == ReadBytes(mantissa.rest, 1) IN IF ~exponentOptional.ok THEN Fail ELSE
    Ok([ mantissa         |-> mantissa.value,
         exponentOptional |-> exponentOptional.value ], exponentOptional.rest)

ZeroUnitOfMeasureQtyDecimalOptional2 ==
    [ mantissa         |-> [i \in 1 .. 8 |-> 0],
      exponentOptional |-> [i \in 1 .. 1 |-> 0] ]

(* Unit Of Measure Qty Decimal Optional at zero, then each field in turn at the values it is checked at *)
CheckedUnitOfMeasureQtyDecimalOptional2 ==
    { ZeroUnitOfMeasureQtyDecimalOptional2 }
        \cup { [ZeroUnitOfMeasureQtyDecimalOptional2 EXCEPT !.mantissa = one] : one \in Sample(8) }
        \cup { [ZeroUnitOfMeasureQtyDecimalOptional2 EXCEPT !.exponentOptional = one] : one \in Sample(1) }

(***************************************************************************)
(* Underlying Maturity Month Year: 5 bytes                                 *)
(***************************************************************************)

UnderlyingMaturityMonthYear5 ==
    [ year  : Sample(2),
      month : Sample(1),
      day   : Sample(1),
      week  : Sample(1) ]

EncodeUnderlyingMaturityMonthYear5(message) ==
    message.year
        \o message.month
        \o message.day
        \o message.week

DecodeUnderlyingMaturityMonthYear5(bytes) ==
    LET year == ReadBytes(bytes, 2) IN IF ~year.ok THEN Fail ELSE
    LET month == ReadBytes(year.rest, 1) IN IF ~month.ok THEN Fail ELSE
    LET day == ReadBytes(month.rest, 1) IN IF ~day.ok THEN Fail ELSE
    LET week == ReadBytes(day.rest, 1) IN IF ~week.ok THEN Fail ELSE
    Ok([ year  |-> year.value,
         month |-> month.value,
         day   |-> day.value,
         week  |-> week.value ], week.rest)

ZeroUnderlyingMaturityMonthYear5 ==
    [ year  |-> [i \in 1 .. 2 |-> 0],
      month |-> [i \in 1 .. 1 |-> 0],
      day   |-> [i \in 1 .. 1 |-> 0],
      week  |-> [i \in 1 .. 1 |-> 0] ]

(* Underlying Maturity Month Year at zero, then each field in turn at the values it is checked at *)
CheckedUnderlyingMaturityMonthYear5 ==
    { ZeroUnderlyingMaturityMonthYear5 }
        \cup { [ZeroUnderlyingMaturityMonthYear5 EXCEPT !.year = one] : one \in Sample(2) }
        \cup { [ZeroUnderlyingMaturityMonthYear5 EXCEPT !.month = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear5 EXCEPT !.day = one] : one \in Sample(1) }
        \cup { [ZeroUnderlyingMaturityMonthYear5 EXCEPT !.week = one] : one \in Sample(1) }

(***************************************************************************)
(* Block Underlyings Group: 68 bytes                                       *)
(***************************************************************************)

BlockUnderlyingsGroup5 ==
    [ underlyingSymbol            : Sample(50),
      underlyingMaturityMonthYear : UnderlyingMaturityMonthYear5,
      underlyingSecurityType      : Sample(9),
      underlyingSecurityExchange  : Sample(4) ]

EncodeBlockUnderlyingsGroup5(message) ==
    message.underlyingSymbol
        \o EncodeUnderlyingMaturityMonthYear5(message.underlyingMaturityMonthYear)
        \o message.underlyingSecurityType
        \o message.underlyingSecurityExchange

DecodeBlockUnderlyingsGroup5(bytes) ==
    LET underlyingSymbol == ReadBytes(bytes, 50) IN IF ~underlyingSymbol.ok THEN Fail ELSE
    LET underlyingMaturityMonthYear == DecodeUnderlyingMaturityMonthYear5(underlyingSymbol.rest) IN IF ~underlyingMaturityMonthYear.ok THEN Fail ELSE
    LET underlyingSecurityType == ReadBytes(underlyingMaturityMonthYear.rest, 9) IN IF ~underlyingSecurityType.ok THEN Fail ELSE
    LET underlyingSecurityExchange == ReadBytes(underlyingSecurityType.rest, 4) IN IF ~underlyingSecurityExchange.ok THEN Fail ELSE
    Ok([ underlyingSymbol            |-> underlyingSymbol.value,
         underlyingMaturityMonthYear |-> underlyingMaturityMonthYear.value,
         underlyingSecurityType      |-> underlyingSecurityType.value,
         underlyingSecurityExchange  |-> underlyingSecurityExchange.value ], underlyingSecurityExchange.rest)

ZeroBlockUnderlyingsGroup5 ==
    [ underlyingSymbol            |-> [i \in 1 .. 50 |-> 0],
      underlyingMaturityMonthYear |-> ZeroUnderlyingMaturityMonthYear5,
      underlyingSecurityType      |-> [i \in 1 .. 9 |-> 0],
      underlyingSecurityExchange  |-> [i \in 1 .. 4 |-> 0] ]

(* Block Underlyings Group at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroup5 ==
    { ZeroBlockUnderlyingsGroup5 }
        \cup { [ZeroBlockUnderlyingsGroup5 EXCEPT !.underlyingSymbol = one] : one \in Sample(50) }
        \cup { [ZeroBlockUnderlyingsGroup5 EXCEPT !.underlyingMaturityMonthYear = one] : one \in CheckedUnderlyingMaturityMonthYear5 }
        \cup { [ZeroBlockUnderlyingsGroup5 EXCEPT !.underlyingSecurityType = one] : one \in Sample(9) }
        \cup { [ZeroBlockUnderlyingsGroup5 EXCEPT !.underlyingSecurityExchange = one] : one \in Sample(4) }

(* A run of Block Underlyings Group, written one after another *)
RECURSIVE EncodeBlockUnderlyingsGroup5List(_)
EncodeBlockUnderlyingsGroup5List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeBlockUnderlyingsGroup5(Head(messages)) \o EncodeBlockUnderlyingsGroup5List(Tail(messages))

(* As many Block Underlyings Group as the field that counts them says *)
RECURSIVE ReadBlockUnderlyingsGroup5List(_, _)
ReadBlockUnderlyingsGroup5List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeBlockUnderlyingsGroup5(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadBlockUnderlyingsGroup5List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Block Underlyings Group of each kind, for the lists that carry them *)
OneBlockUnderlyingsGroup5 == { ZeroBlockUnderlyingsGroup5 }

(***************************************************************************)
(* Block Underlyings Groups                                                *)
(***************************************************************************)

BlockUnderlyingsGroups5 ==
    [ blockLength           : Sample(2),
      blockUnderlyingsGroup : SampleLists(OneBlockUnderlyingsGroup5) ]

EncodeBlockUnderlyingsGroups5(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.blockUnderlyingsGroup), 1)
        \o EncodeBlockUnderlyingsGroup5List(message.blockUnderlyingsGroup)

DecodeBlockUnderlyingsGroups5(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET blockUnderlyingsGroup == ReadBlockUnderlyingsGroup5List(numInGroup8.rest, numInGroup8.value) IN IF ~blockUnderlyingsGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         blockUnderlyingsGroup |-> blockUnderlyingsGroup.value ], blockUnderlyingsGroup.rest)

ZeroBlockUnderlyingsGroups5 ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      blockUnderlyingsGroup |-> << >> ]

(* Block Underlyings Groups at zero, then each field in turn at the values it is checked at *)
CheckedBlockUnderlyingsGroups5 ==
    { ZeroBlockUnderlyingsGroups5 }
        \cup { [ZeroBlockUnderlyingsGroups5 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroBlockUnderlyingsGroups5 EXCEPT !.blockUnderlyingsGroup = one] : one \in SampleLists(OneBlockUnderlyingsGroup5) }

(***************************************************************************)
(* Otc Security Alt Id Group: 51 bytes                                     *)
(***************************************************************************)

OtcSecurityAltIdGroup2 ==
    [ securityAltId50     : Sample(50),
      securityAltIdSource : Sample(1) ]

EncodeOtcSecurityAltIdGroup2(message) ==
    message.securityAltId50
        \o message.securityAltIdSource

DecodeOtcSecurityAltIdGroup2(bytes) ==
    LET securityAltId50 == ReadBytes(bytes, 50) IN IF ~securityAltId50.ok THEN Fail ELSE
    LET securityAltIdSource == ReadBytes(securityAltId50.rest, 1) IN IF ~securityAltIdSource.ok THEN Fail ELSE
    Ok([ securityAltId50     |-> securityAltId50.value,
         securityAltIdSource |-> securityAltIdSource.value ], securityAltIdSource.rest)

ZeroOtcSecurityAltIdGroup2 ==
    [ securityAltId50     |-> [i \in 1 .. 50 |-> 0],
      securityAltIdSource |-> [i \in 1 .. 1 |-> 0] ]

(* Otc Security Alt Id Group at zero, then each field in turn at the values it is checked at *)
CheckedOtcSecurityAltIdGroup2 ==
    { ZeroOtcSecurityAltIdGroup2 }
        \cup { [ZeroOtcSecurityAltIdGroup2 EXCEPT !.securityAltId50 = one] : one \in Sample(50) }
        \cup { [ZeroOtcSecurityAltIdGroup2 EXCEPT !.securityAltIdSource = one] : one \in Sample(1) }

(* A run of Otc Security Alt Id Group, written one after another *)
RECURSIVE EncodeOtcSecurityAltIdGroup2List(_)
EncodeOtcSecurityAltIdGroup2List(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOtcSecurityAltIdGroup2(Head(messages)) \o EncodeOtcSecurityAltIdGroup2List(Tail(messages))

(* As many Otc Security Alt Id Group as the field that counts them says *)
RECURSIVE ReadOtcSecurityAltIdGroup2List(_, _)
ReadOtcSecurityAltIdGroup2List(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOtcSecurityAltIdGroup2(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOtcSecurityAltIdGroup2List(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Otc Security Alt Id Group of each kind, for the lists that carry them *)
OneOtcSecurityAltIdGroup2 == { ZeroOtcSecurityAltIdGroup2 }

(***************************************************************************)
(* Otc Security Alt Id Groups                                              *)
(***************************************************************************)

OtcSecurityAltIdGroups2 ==
    [ blockLength           : Sample(2),
      otcSecurityAltIdGroup : SampleLists(OneOtcSecurityAltIdGroup2) ]

EncodeOtcSecurityAltIdGroups2(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.otcSecurityAltIdGroup), 1)
        \o EncodeOtcSecurityAltIdGroup2List(message.otcSecurityAltIdGroup)

DecodeOtcSecurityAltIdGroups2(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET otcSecurityAltIdGroup == ReadOtcSecurityAltIdGroup2List(numInGroup8.rest, numInGroup8.value) IN IF ~otcSecurityAltIdGroup.ok THEN Fail ELSE
    Ok([ blockLength           |-> blockLength.value,
         otcSecurityAltIdGroup |-> otcSecurityAltIdGroup.value ], otcSecurityAltIdGroup.rest)

ZeroOtcSecurityAltIdGroups2 ==
    [ blockLength           |-> [i \in 1 .. 2 |-> 0],
      otcSecurityAltIdGroup |-> << >> ]

(* Otc Security Alt Id Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtcSecurityAltIdGroups2 ==
    { ZeroOtcSecurityAltIdGroups2 }
        \cup { [ZeroOtcSecurityAltIdGroups2 EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOtcSecurityAltIdGroups2 EXCEPT !.otcSecurityAltIdGroup = one] : one \in SampleLists(OneOtcSecurityAltIdGroup2) }

(***************************************************************************)
(* Otc Group                                                               *)
(***************************************************************************)

OtcGroup ==
    [ mdEntryType                     : Sample(1),
      rptSeq                          : Sample(4),
      mdEntryPx                       : Sample(8),
      mdEntrySize                     : MdEntrySize4,
      symbol                          : Sample(50),
      securityGroup12                 : Sample(12),
      securityType                    : Sample(9),
      maturityMonthYear               : MaturityMonthYear5,
      securityExchange                : Sample(4),
      productOptional                 : Sample(1),
      maturityDate                    : Sample(2),
      couponRate                      : Sample(4),
      restructuringType               : Sample(2),
      seniority                       : Sample(2),
      notionalPercentageOutstanding   : Sample(4),
      putOrCall                       : Sample(1),
      strikePriceDecimalOptional      : StrikePriceDecimalOptional2,
      unitOfMeasure                   : Sample(5),
      unitOfMeasureCurrency           : Sample(3),
      unitOfMeasureQtyDecimalOptional : UnitOfMeasureQtyDecimalOptional2,
      mdEntryDate                     : Sample(4),
      openCloseSettlFlag              : Sample(1),
      priceType                       : Sample(2),
      settlDate                       : Sample(2),
      quoteCondition                  : Sample(1),
      marketSector                    : Sample(26),
      sectorGroup                     : Sample(2),
      sectorSubGroup                  : Sample(26),
      productComplex                  : Sample(26),
      securitySubType                 : Sample(2),
      volType                         : Sample(2),
      referenceId100                  : Sample(100),
      blockUnderlyingsGroups          : BlockUnderlyingsGroups5,
      otcSecurityAltIdGroups          : OtcSecurityAltIdGroups2 ]

EncodeOtcGroup(message) ==
    message.mdEntryType
        \o message.rptSeq
        \o message.mdEntryPx
        \o EncodeMdEntrySize4(message.mdEntrySize)
        \o message.symbol
        \o message.securityGroup12
        \o message.securityType
        \o EncodeMaturityMonthYear5(message.maturityMonthYear)
        \o message.securityExchange
        \o message.productOptional
        \o message.maturityDate
        \o message.couponRate
        \o message.restructuringType
        \o message.seniority
        \o message.notionalPercentageOutstanding
        \o message.putOrCall
        \o EncodeStrikePriceDecimalOptional2(message.strikePriceDecimalOptional)
        \o message.unitOfMeasure
        \o message.unitOfMeasureCurrency
        \o EncodeUnitOfMeasureQtyDecimalOptional2(message.unitOfMeasureQtyDecimalOptional)
        \o message.mdEntryDate
        \o message.openCloseSettlFlag
        \o message.priceType
        \o message.settlDate
        \o message.quoteCondition
        \o message.marketSector
        \o message.sectorGroup
        \o message.sectorSubGroup
        \o message.productComplex
        \o message.securitySubType
        \o message.volType
        \o message.referenceId100
        \o EncodeBlockUnderlyingsGroups5(message.blockUnderlyingsGroups)
        \o EncodeOtcSecurityAltIdGroups2(message.otcSecurityAltIdGroups)

DecodeOtcGroup(bytes) ==
    LET mdEntryType == ReadBytes(bytes, 1) IN IF ~mdEntryType.ok THEN Fail ELSE
    LET rptSeq == ReadBytes(mdEntryType.rest, 4) IN IF ~rptSeq.ok THEN Fail ELSE
    LET mdEntryPx == ReadBytes(rptSeq.rest, 8) IN IF ~mdEntryPx.ok THEN Fail ELSE
    LET mdEntrySize == DecodeMdEntrySize4(mdEntryPx.rest) IN IF ~mdEntrySize.ok THEN Fail ELSE
    LET symbol == ReadBytes(mdEntrySize.rest, 50) IN IF ~symbol.ok THEN Fail ELSE
    LET securityGroup12 == ReadBytes(symbol.rest, 12) IN IF ~securityGroup12.ok THEN Fail ELSE
    LET securityType == ReadBytes(securityGroup12.rest, 9) IN IF ~securityType.ok THEN Fail ELSE
    LET maturityMonthYear == DecodeMaturityMonthYear5(securityType.rest) IN IF ~maturityMonthYear.ok THEN Fail ELSE
    LET securityExchange == ReadBytes(maturityMonthYear.rest, 4) IN IF ~securityExchange.ok THEN Fail ELSE
    LET productOptional == ReadBytes(securityExchange.rest, 1) IN IF ~productOptional.ok THEN Fail ELSE
    LET maturityDate == ReadBytes(productOptional.rest, 2) IN IF ~maturityDate.ok THEN Fail ELSE
    LET couponRate == ReadBytes(maturityDate.rest, 4) IN IF ~couponRate.ok THEN Fail ELSE
    LET restructuringType == ReadBytes(couponRate.rest, 2) IN IF ~restructuringType.ok THEN Fail ELSE
    LET seniority == ReadBytes(restructuringType.rest, 2) IN IF ~seniority.ok THEN Fail ELSE
    LET notionalPercentageOutstanding == ReadBytes(seniority.rest, 4) IN IF ~notionalPercentageOutstanding.ok THEN Fail ELSE
    LET putOrCall == ReadBytes(notionalPercentageOutstanding.rest, 1) IN IF ~putOrCall.ok THEN Fail ELSE
    LET strikePriceDecimalOptional == DecodeStrikePriceDecimalOptional2(putOrCall.rest) IN IF ~strikePriceDecimalOptional.ok THEN Fail ELSE
    LET unitOfMeasure == ReadBytes(strikePriceDecimalOptional.rest, 5) IN IF ~unitOfMeasure.ok THEN Fail ELSE
    LET unitOfMeasureCurrency == ReadBytes(unitOfMeasure.rest, 3) IN IF ~unitOfMeasureCurrency.ok THEN Fail ELSE
    LET unitOfMeasureQtyDecimalOptional == DecodeUnitOfMeasureQtyDecimalOptional2(unitOfMeasureCurrency.rest) IN IF ~unitOfMeasureQtyDecimalOptional.ok THEN Fail ELSE
    LET mdEntryDate == ReadBytes(unitOfMeasureQtyDecimalOptional.rest, 4) IN IF ~mdEntryDate.ok THEN Fail ELSE
    LET openCloseSettlFlag == ReadBytes(mdEntryDate.rest, 1) IN IF ~openCloseSettlFlag.ok THEN Fail ELSE
    LET priceType == ReadBytes(openCloseSettlFlag.rest, 2) IN IF ~priceType.ok THEN Fail ELSE
    LET settlDate == ReadBytes(priceType.rest, 2) IN IF ~settlDate.ok THEN Fail ELSE
    LET quoteCondition == ReadBytes(settlDate.rest, 1) IN IF ~quoteCondition.ok THEN Fail ELSE
    LET marketSector == ReadBytes(quoteCondition.rest, 26) IN IF ~marketSector.ok THEN Fail ELSE
    LET sectorGroup == ReadBytes(marketSector.rest, 2) IN IF ~sectorGroup.ok THEN Fail ELSE
    LET sectorSubGroup == ReadBytes(sectorGroup.rest, 26) IN IF ~sectorSubGroup.ok THEN Fail ELSE
    LET productComplex == ReadBytes(sectorSubGroup.rest, 26) IN IF ~productComplex.ok THEN Fail ELSE
    LET securitySubType == ReadBytes(productComplex.rest, 2) IN IF ~securitySubType.ok THEN Fail ELSE
    LET volType == ReadBytes(securitySubType.rest, 2) IN IF ~volType.ok THEN Fail ELSE
    LET referenceId100 == ReadBytes(volType.rest, 100) IN IF ~referenceId100.ok THEN Fail ELSE
    LET blockUnderlyingsGroups == DecodeBlockUnderlyingsGroups5(referenceId100.rest) IN IF ~blockUnderlyingsGroups.ok THEN Fail ELSE
    LET otcSecurityAltIdGroups == DecodeOtcSecurityAltIdGroups2(blockUnderlyingsGroups.rest) IN IF ~otcSecurityAltIdGroups.ok THEN Fail ELSE
    Ok([ mdEntryType                     |-> mdEntryType.value,
         rptSeq                          |-> rptSeq.value,
         mdEntryPx                       |-> mdEntryPx.value,
         mdEntrySize                     |-> mdEntrySize.value,
         symbol                          |-> symbol.value,
         securityGroup12                 |-> securityGroup12.value,
         securityType                    |-> securityType.value,
         maturityMonthYear               |-> maturityMonthYear.value,
         securityExchange                |-> securityExchange.value,
         productOptional                 |-> productOptional.value,
         maturityDate                    |-> maturityDate.value,
         couponRate                      |-> couponRate.value,
         restructuringType               |-> restructuringType.value,
         seniority                       |-> seniority.value,
         notionalPercentageOutstanding   |-> notionalPercentageOutstanding.value,
         putOrCall                       |-> putOrCall.value,
         strikePriceDecimalOptional      |-> strikePriceDecimalOptional.value,
         unitOfMeasure                   |-> unitOfMeasure.value,
         unitOfMeasureCurrency           |-> unitOfMeasureCurrency.value,
         unitOfMeasureQtyDecimalOptional |-> unitOfMeasureQtyDecimalOptional.value,
         mdEntryDate                     |-> mdEntryDate.value,
         openCloseSettlFlag              |-> openCloseSettlFlag.value,
         priceType                       |-> priceType.value,
         settlDate                       |-> settlDate.value,
         quoteCondition                  |-> quoteCondition.value,
         marketSector                    |-> marketSector.value,
         sectorGroup                     |-> sectorGroup.value,
         sectorSubGroup                  |-> sectorSubGroup.value,
         productComplex                  |-> productComplex.value,
         securitySubType                 |-> securitySubType.value,
         volType                         |-> volType.value,
         referenceId100                  |-> referenceId100.value,
         blockUnderlyingsGroups          |-> blockUnderlyingsGroups.value,
         otcSecurityAltIdGroups          |-> otcSecurityAltIdGroups.value ], otcSecurityAltIdGroups.rest)

ZeroOtcGroup ==
    [ mdEntryType                     |-> [i \in 1 .. 1 |-> 0],
      rptSeq                          |-> [i \in 1 .. 4 |-> 0],
      mdEntryPx                       |-> [i \in 1 .. 8 |-> 0],
      mdEntrySize                     |-> ZeroMdEntrySize4,
      symbol                          |-> [i \in 1 .. 50 |-> 0],
      securityGroup12                 |-> [i \in 1 .. 12 |-> 0],
      securityType                    |-> [i \in 1 .. 9 |-> 0],
      maturityMonthYear               |-> ZeroMaturityMonthYear5,
      securityExchange                |-> [i \in 1 .. 4 |-> 0],
      productOptional                 |-> [i \in 1 .. 1 |-> 0],
      maturityDate                    |-> [i \in 1 .. 2 |-> 0],
      couponRate                      |-> [i \in 1 .. 4 |-> 0],
      restructuringType               |-> [i \in 1 .. 2 |-> 0],
      seniority                       |-> [i \in 1 .. 2 |-> 0],
      notionalPercentageOutstanding   |-> [i \in 1 .. 4 |-> 0],
      putOrCall                       |-> [i \in 1 .. 1 |-> 0],
      strikePriceDecimalOptional      |-> ZeroStrikePriceDecimalOptional2,
      unitOfMeasure                   |-> [i \in 1 .. 5 |-> 0],
      unitOfMeasureCurrency           |-> [i \in 1 .. 3 |-> 0],
      unitOfMeasureQtyDecimalOptional |-> ZeroUnitOfMeasureQtyDecimalOptional2,
      mdEntryDate                     |-> [i \in 1 .. 4 |-> 0],
      openCloseSettlFlag              |-> [i \in 1 .. 1 |-> 0],
      priceType                       |-> [i \in 1 .. 2 |-> 0],
      settlDate                       |-> [i \in 1 .. 2 |-> 0],
      quoteCondition                  |-> [i \in 1 .. 1 |-> 0],
      marketSector                    |-> [i \in 1 .. 26 |-> 0],
      sectorGroup                     |-> [i \in 1 .. 2 |-> 0],
      sectorSubGroup                  |-> [i \in 1 .. 26 |-> 0],
      productComplex                  |-> [i \in 1 .. 26 |-> 0],
      securitySubType                 |-> [i \in 1 .. 2 |-> 0],
      volType                         |-> [i \in 1 .. 2 |-> 0],
      referenceId100                  |-> [i \in 1 .. 100 |-> 0],
      blockUnderlyingsGroups          |-> ZeroBlockUnderlyingsGroups5,
      otcSecurityAltIdGroups          |-> ZeroOtcSecurityAltIdGroups2 ]

(* Otc Group at zero, then each field in turn at the values it is checked at *)
CheckedOtcGroup ==
    { ZeroOtcGroup }
        \cup { [ZeroOtcGroup EXCEPT !.mdEntryType = one] : one \in Sample(1) }
        \cup { [ZeroOtcGroup EXCEPT !.rptSeq = one] : one \in Sample(4) }
        \cup { [ZeroOtcGroup EXCEPT !.mdEntryPx = one] : one \in Sample(8) }
        \cup { [ZeroOtcGroup EXCEPT !.mdEntrySize = one] : one \in CheckedMdEntrySize4 }
        \cup { [ZeroOtcGroup EXCEPT !.symbol = one] : one \in Sample(50) }
        \cup { [ZeroOtcGroup EXCEPT !.securityGroup12 = one] : one \in Sample(12) }
        \cup { [ZeroOtcGroup EXCEPT !.securityType = one] : one \in Sample(9) }
        \cup { [ZeroOtcGroup EXCEPT !.maturityMonthYear = one] : one \in CheckedMaturityMonthYear5 }
        \cup { [ZeroOtcGroup EXCEPT !.securityExchange = one] : one \in Sample(4) }
        \cup { [ZeroOtcGroup EXCEPT !.productOptional = one] : one \in Sample(1) }
        \cup { [ZeroOtcGroup EXCEPT !.maturityDate = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroup EXCEPT !.couponRate = one] : one \in Sample(4) }
        \cup { [ZeroOtcGroup EXCEPT !.restructuringType = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroup EXCEPT !.seniority = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroup EXCEPT !.notionalPercentageOutstanding = one] : one \in Sample(4) }
        \cup { [ZeroOtcGroup EXCEPT !.putOrCall = one] : one \in Sample(1) }
        \cup { [ZeroOtcGroup EXCEPT !.strikePriceDecimalOptional = one] : one \in CheckedStrikePriceDecimalOptional2 }
        \cup { [ZeroOtcGroup EXCEPT !.unitOfMeasure = one] : one \in Sample(5) }
        \cup { [ZeroOtcGroup EXCEPT !.unitOfMeasureCurrency = one] : one \in Sample(3) }
        \cup { [ZeroOtcGroup EXCEPT !.unitOfMeasureQtyDecimalOptional = one] : one \in CheckedUnitOfMeasureQtyDecimalOptional2 }
        \cup { [ZeroOtcGroup EXCEPT !.mdEntryDate = one] : one \in Sample(4) }
        \cup { [ZeroOtcGroup EXCEPT !.openCloseSettlFlag = one] : one \in Sample(1) }
        \cup { [ZeroOtcGroup EXCEPT !.priceType = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroup EXCEPT !.settlDate = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroup EXCEPT !.quoteCondition = one] : one \in Sample(1) }
        \cup { [ZeroOtcGroup EXCEPT !.marketSector = one] : one \in Sample(26) }
        \cup { [ZeroOtcGroup EXCEPT !.sectorGroup = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroup EXCEPT !.sectorSubGroup = one] : one \in Sample(26) }
        \cup { [ZeroOtcGroup EXCEPT !.productComplex = one] : one \in Sample(26) }
        \cup { [ZeroOtcGroup EXCEPT !.securitySubType = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroup EXCEPT !.volType = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroup EXCEPT !.referenceId100 = one] : one \in Sample(100) }
        \cup { [ZeroOtcGroup EXCEPT !.blockUnderlyingsGroups = one] : one \in CheckedBlockUnderlyingsGroups5 }
        \cup { [ZeroOtcGroup EXCEPT !.otcSecurityAltIdGroups = one] : one \in CheckedOtcSecurityAltIdGroups2 }

(* A run of Otc Group, written one after another *)
RECURSIVE EncodeOtcGroupList(_)
EncodeOtcGroupList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeOtcGroup(Head(messages)) \o EncodeOtcGroupList(Tail(messages))

(* As many Otc Group as the field that counts them says *)
RECURSIVE ReadOtcGroupList(_, _)
ReadOtcGroupList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeOtcGroup(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadOtcGroupList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Otc Group of each kind, for the lists that carry them *)
OneOtcGroup == { ZeroOtcGroup }

(***************************************************************************)
(* Otc Groups                                                              *)
(***************************************************************************)

OtcGroups ==
    [ blockLength : Sample(2),
      otcGroup    : SampleLists(OneOtcGroup) ]

EncodeOtcGroups(message) ==
    message.blockLength
        \o EncodeUIntBE(Len(message.otcGroup), 1)
        \o EncodeOtcGroupList(message.otcGroup)

DecodeOtcGroups(bytes) ==
    LET blockLength == ReadBytes(bytes, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET numInGroup8 == ReadUIntBE(blockLength.rest, 1) IN IF ~numInGroup8.ok THEN Fail ELSE
    LET otcGroup == ReadOtcGroupList(numInGroup8.rest, numInGroup8.value) IN IF ~otcGroup.ok THEN Fail ELSE
    Ok([ blockLength |-> blockLength.value,
         otcGroup    |-> otcGroup.value ], otcGroup.rest)

ZeroOtcGroups ==
    [ blockLength |-> [i \in 1 .. 2 |-> 0],
      otcGroup    |-> << >> ]

(* Otc Groups at zero, then each field in turn at the values it is checked at *)
CheckedOtcGroups ==
    { ZeroOtcGroups }
        \cup { [ZeroOtcGroups EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroOtcGroups EXCEPT !.otcGroup = one] : one \in SampleLists(OneOtcGroup) }

(***************************************************************************)
(* Md Incremental Refresh Otc                                              *)
(***************************************************************************)

MdIncrementalRefreshOtc ==
    [ transactTime               : Sample(8),
      tradeDate                  : Sample(2),
      matchEventIndicator        : Sample(1),
      batchTotalMessagesOptional : Sample(2),
      otcGroups                  : OtcGroups ]

EncodeMdIncrementalRefreshOtc(message) ==
    message.transactTime
        \o message.tradeDate
        \o message.matchEventIndicator
        \o message.batchTotalMessagesOptional
        \o EncodeOtcGroups(message.otcGroups)

DecodeMdIncrementalRefreshOtc(bytes) ==
    LET transactTime == ReadBytes(bytes, 8) IN IF ~transactTime.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(transactTime.rest, 2) IN IF ~tradeDate.ok THEN Fail ELSE
    LET matchEventIndicator == ReadBytes(tradeDate.rest, 1) IN IF ~matchEventIndicator.ok THEN Fail ELSE
    LET batchTotalMessagesOptional == ReadBytes(matchEventIndicator.rest, 2) IN IF ~batchTotalMessagesOptional.ok THEN Fail ELSE
    LET otcGroups == DecodeOtcGroups(batchTotalMessagesOptional.rest) IN IF ~otcGroups.ok THEN Fail ELSE
    Ok([ transactTime               |-> transactTime.value,
         tradeDate                  |-> tradeDate.value,
         matchEventIndicator        |-> matchEventIndicator.value,
         batchTotalMessagesOptional |-> batchTotalMessagesOptional.value,
         otcGroups                  |-> otcGroups.value ], otcGroups.rest)

ZeroMdIncrementalRefreshOtc ==
    [ transactTime               |-> [i \in 1 .. 8 |-> 0],
      tradeDate                  |-> [i \in 1 .. 2 |-> 0],
      matchEventIndicator        |-> [i \in 1 .. 1 |-> 0],
      batchTotalMessagesOptional |-> [i \in 1 .. 2 |-> 0],
      otcGroups                  |-> ZeroOtcGroups ]

(* Md Incremental Refresh Otc at zero, then each field in turn at the values it is checked at *)
CheckedMdIncrementalRefreshOtc ==
    { ZeroMdIncrementalRefreshOtc }
        \cup { [ZeroMdIncrementalRefreshOtc EXCEPT !.transactTime = one] : one \in Sample(8) }
        \cup { [ZeroMdIncrementalRefreshOtc EXCEPT !.tradeDate = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshOtc EXCEPT !.matchEventIndicator = one] : one \in Sample(1) }
        \cup { [ZeroMdIncrementalRefreshOtc EXCEPT !.batchTotalMessagesOptional = one] : one \in Sample(2) }
        \cup { [ZeroMdIncrementalRefreshOtc EXCEPT !.otcGroups = one] : one \in CheckedOtcGroups }

(***************************************************************************)
(* Payload, selected by Template Id                                        *)
(***************************************************************************)

AdminHeartbeatCode == 312  \* 0x138
AdminLoginCode == 315  \* 0x13b
AdminLogoutCode == 316  \* 0x13c
MdIncrementalRefreshErisReferenceDataAndDailyStatisticsCode == 333  \* 0x14d
MdNewsIndicesCode == 339  \* 0x153
MdIncrementalRefreshTradeBlocksOriginalCode == 340  \* 0x154
QuoteRequestCode == 345  \* 0x159
MdInstrumentDefinitionIndicesCode == 347  \* 0x15b
MdIncrementalRefreshIndicesCode == 348  \* 0x15c
MdIncrementalRefreshTradeBlocksLegacyCode == 349  \* 0x15d
MdIncrementalRefreshErisOriginalCode == 351  \* 0x15f
MdIncrementalRefreshErisCode == 353  \* 0x161
MdIncrementalRefreshOtcOriginalCode == 356  \* 0x164
MdInstrumentDefinitionErisCode == 363  \* 0x16b
MdIncrementalRefreshTradeBlocksCode == 365  \* 0x16d
MdIncrementalRefreshOtcCode == 366  \* 0x16e

Payload ==
    [ tag : {AdminHeartbeatCode}, body : {[empty |-> 0]} ]
        \cup [ tag : {AdminLoginCode}, body : AdminLogin ]
        \cup [ tag : {AdminLogoutCode}, body : AdminLogout ]
        \cup [ tag : {MdIncrementalRefreshErisReferenceDataAndDailyStatisticsCode}, body : MdIncrementalRefreshErisReferenceDataAndDailyStatistics ]
        \cup [ tag : {MdNewsIndicesCode}, body : MdNewsIndices ]
        \cup [ tag : {MdIncrementalRefreshTradeBlocksOriginalCode}, body : MdIncrementalRefreshTradeBlocksOriginal ]
        \cup [ tag : {QuoteRequestCode}, body : QuoteRequest ]
        \cup [ tag : {MdInstrumentDefinitionIndicesCode}, body : MdInstrumentDefinitionIndices ]
        \cup [ tag : {MdIncrementalRefreshIndicesCode}, body : MdIncrementalRefreshIndices ]
        \cup [ tag : {MdIncrementalRefreshTradeBlocksLegacyCode}, body : MdIncrementalRefreshTradeBlocksLegacy ]
        \cup [ tag : {MdIncrementalRefreshErisOriginalCode}, body : MdIncrementalRefreshErisOriginal ]
        \cup [ tag : {MdIncrementalRefreshErisCode}, body : MdIncrementalRefreshEris ]
        \cup [ tag : {MdIncrementalRefreshOtcOriginalCode}, body : MdIncrementalRefreshOtcOriginal ]
        \cup [ tag : {MdInstrumentDefinitionErisCode}, body : MdInstrumentDefinitionEris ]
        \cup [ tag : {MdIncrementalRefreshTradeBlocksCode}, body : MdIncrementalRefreshTradeBlocks ]
        \cup [ tag : {MdIncrementalRefreshOtcCode}, body : MdIncrementalRefreshOtc ]

EncodePayload(message) ==
    CASE message.tag = AdminHeartbeatCode -> << >>
      [] message.tag = AdminLoginCode -> EncodeAdminLogin(message.body)
      [] message.tag = AdminLogoutCode -> EncodeAdminLogout(message.body)
      [] message.tag = MdIncrementalRefreshErisReferenceDataAndDailyStatisticsCode -> EncodeMdIncrementalRefreshErisReferenceDataAndDailyStatistics(message.body)
      [] message.tag = MdNewsIndicesCode -> EncodeMdNewsIndices(message.body)
      [] message.tag = MdIncrementalRefreshTradeBlocksOriginalCode -> EncodeMdIncrementalRefreshTradeBlocksOriginal(message.body)
      [] message.tag = QuoteRequestCode -> EncodeQuoteRequest(message.body)
      [] message.tag = MdInstrumentDefinitionIndicesCode -> EncodeMdInstrumentDefinitionIndices(message.body)
      [] message.tag = MdIncrementalRefreshIndicesCode -> EncodeMdIncrementalRefreshIndices(message.body)
      [] message.tag = MdIncrementalRefreshTradeBlocksLegacyCode -> EncodeMdIncrementalRefreshTradeBlocksLegacy(message.body)
      [] message.tag = MdIncrementalRefreshErisOriginalCode -> EncodeMdIncrementalRefreshErisOriginal(message.body)
      [] message.tag = MdIncrementalRefreshErisCode -> EncodeMdIncrementalRefreshEris(message.body)
      [] message.tag = MdIncrementalRefreshOtcOriginalCode -> EncodeMdIncrementalRefreshOtcOriginal(message.body)
      [] message.tag = MdInstrumentDefinitionErisCode -> EncodeMdInstrumentDefinitionEris(message.body)
      [] message.tag = MdIncrementalRefreshTradeBlocksCode -> EncodeMdIncrementalRefreshTradeBlocks(message.body)
      [] message.tag = MdIncrementalRefreshOtcCode -> EncodeMdIncrementalRefreshOtc(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = AdminHeartbeatCode -> Ok([empty |-> 0], bytes)
              [] tag = AdminLoginCode -> DecodeAdminLogin(bytes)
              [] tag = AdminLogoutCode -> DecodeAdminLogout(bytes)
              [] tag = MdIncrementalRefreshErisReferenceDataAndDailyStatisticsCode -> DecodeMdIncrementalRefreshErisReferenceDataAndDailyStatistics(bytes)
              [] tag = MdNewsIndicesCode -> DecodeMdNewsIndices(bytes)
              [] tag = MdIncrementalRefreshTradeBlocksOriginalCode -> DecodeMdIncrementalRefreshTradeBlocksOriginal(bytes)
              [] tag = QuoteRequestCode -> DecodeQuoteRequest(bytes)
              [] tag = MdInstrumentDefinitionIndicesCode -> DecodeMdInstrumentDefinitionIndices(bytes)
              [] tag = MdIncrementalRefreshIndicesCode -> DecodeMdIncrementalRefreshIndices(bytes)
              [] tag = MdIncrementalRefreshTradeBlocksLegacyCode -> DecodeMdIncrementalRefreshTradeBlocksLegacy(bytes)
              [] tag = MdIncrementalRefreshErisOriginalCode -> DecodeMdIncrementalRefreshErisOriginal(bytes)
              [] tag = MdIncrementalRefreshErisCode -> DecodeMdIncrementalRefreshEris(bytes)
              [] tag = MdIncrementalRefreshOtcOriginalCode -> DecodeMdIncrementalRefreshOtcOriginal(bytes)
              [] tag = MdInstrumentDefinitionErisCode -> DecodeMdInstrumentDefinitionEris(bytes)
              [] tag = MdIncrementalRefreshTradeBlocksCode -> DecodeMdIncrementalRefreshTradeBlocks(bytes)
              [] tag = MdIncrementalRefreshOtcCode -> DecodeMdIncrementalRefreshOtc(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]] }
        \cup { [tag |-> AdminLoginCode, body |-> one] : one \in CheckedAdminLogin }
        \cup { [tag |-> AdminLogoutCode, body |-> one] : one \in CheckedAdminLogout }
        \cup { [tag |-> MdIncrementalRefreshErisReferenceDataAndDailyStatisticsCode, body |-> one] : one \in CheckedMdIncrementalRefreshErisReferenceDataAndDailyStatistics }
        \cup { [tag |-> MdNewsIndicesCode, body |-> one] : one \in CheckedMdNewsIndices }
        \cup { [tag |-> MdIncrementalRefreshTradeBlocksOriginalCode, body |-> one] : one \in CheckedMdIncrementalRefreshTradeBlocksOriginal }
        \cup { [tag |-> QuoteRequestCode, body |-> one] : one \in CheckedQuoteRequest }
        \cup { [tag |-> MdInstrumentDefinitionIndicesCode, body |-> one] : one \in CheckedMdInstrumentDefinitionIndices }
        \cup { [tag |-> MdIncrementalRefreshIndicesCode, body |-> one] : one \in CheckedMdIncrementalRefreshIndices }
        \cup { [tag |-> MdIncrementalRefreshTradeBlocksLegacyCode, body |-> one] : one \in CheckedMdIncrementalRefreshTradeBlocksLegacy }
        \cup { [tag |-> MdIncrementalRefreshErisOriginalCode, body |-> one] : one \in CheckedMdIncrementalRefreshErisOriginal }
        \cup { [tag |-> MdIncrementalRefreshErisCode, body |-> one] : one \in CheckedMdIncrementalRefreshEris }
        \cup { [tag |-> MdIncrementalRefreshOtcOriginalCode, body |-> one] : one \in CheckedMdIncrementalRefreshOtcOriginal }
        \cup { [tag |-> MdInstrumentDefinitionErisCode, body |-> one] : one \in CheckedMdInstrumentDefinitionEris }
        \cup { [tag |-> MdIncrementalRefreshTradeBlocksCode, body |-> one] : one \in CheckedMdIncrementalRefreshTradeBlocks }
        \cup { [tag |-> MdIncrementalRefreshOtcCode, body |-> one] : one \in CheckedMdIncrementalRefreshOtc }

(***************************************************************************)
(* Tcp Frame, framed by Message Size                                       *)
(***************************************************************************)

TcpFrame ==
    [ technicalHeader : TechnicalHeader,
      blockLength     : Sample(2),
      schemaId        : Sample(2),
      version         : Sample(2),
      payload         : Payload ]

EncodeTcpFrameBody(message) ==
    message.blockLength
        \o EncodeUIntLE(message.payload.tag, 2)
        \o message.schemaId
        \o message.version
        \o EncodePayload(message.payload)

(* Message Size counts the bytes it frames, so it is written from them *)
EncodeTcpFrame(message) ==
    LET body == EncodeTcpFrameBody(message)
    IN  EncodeTechnicalHeader(message.technicalHeader) \o EncodeUIntLE(Len(body) + 2, 2) \o body

DecodeTcpFrame(bytes) ==
    LET technicalHeader == DecodeTechnicalHeader(bytes) IN IF ~technicalHeader.ok THEN Fail ELSE
    LET length == ReadUIntLE(technicalHeader.rest, 2) IN IF ~length.ok THEN Fail ELSE
    LET size == length.value - 2 IN
    IF size < 0 \/ Len(length.rest) < size THEN Fail ELSE
    LET framed == SubSeq(length.rest, 1, size)
        beyond == SubSeq(length.rest, size + 1, Len(length.rest))
    IN
    LET blockLength == ReadBytes(framed, 2) IN IF ~blockLength.ok THEN Fail ELSE
    LET templateId == ReadUIntLE(blockLength.rest, 2) IN IF ~templateId.ok THEN Fail ELSE
    LET schemaId == ReadBytes(templateId.rest, 2) IN IF ~schemaId.ok THEN Fail ELSE
    LET version == ReadBytes(schemaId.rest, 2) IN IF ~version.ok THEN Fail ELSE
    LET payload == DecodePayload(templateId.value, version.rest) IN IF ~payload.ok THEN Fail ELSE
    IF payload.rest # << >> THEN Fail ELSE
    Ok([ technicalHeader |-> technicalHeader.value,
         blockLength     |-> blockLength.value,
         schemaId        |-> schemaId.value,
         version         |-> version.value,
         payload         |-> payload.value ], beyond)

ZeroTcpFrame ==
    [ technicalHeader |-> ZeroTechnicalHeader,
      blockLength     |-> [i \in 1 .. 2 |-> 0],
      schemaId        |-> [i \in 1 .. 2 |-> 0],
      version         |-> [i \in 1 .. 2 |-> 0],
      payload         |-> ZeroPayload ]

(* Tcp Frame at zero, then each field in turn at the values it is checked at *)
CheckedTcpFrame ==
    { ZeroTcpFrame }
        \cup { [ZeroTcpFrame EXCEPT !.technicalHeader = one] : one \in CheckedTechnicalHeader }
        \cup { [ZeroTcpFrame EXCEPT !.blockLength = one] : one \in Sample(2) }
        \cup { [ZeroTcpFrame EXCEPT !.schemaId = one] : one \in Sample(2) }
        \cup { [ZeroTcpFrame EXCEPT !.version = one] : one \in Sample(2) }
        \cup { [ZeroTcpFrame EXCEPT !.payload = one] : one \in CheckedPayload }

(* A run of Tcp Frame, written one after another *)
RECURSIVE EncodeTcpFrameList(_)
EncodeTcpFrameList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeTcpFrame(Head(messages)) \o EncodeTcpFrameList(Tail(messages))

(* As many Tcp Frame as the bytes hold, which is what its payload rule states. *)
(* Each one takes bytes off the reader, so the run ends where the data does. *)
RECURSIVE ReadTcpFrameAll(_)
ReadTcpFrameAll(bytes) ==
    IF bytes = << >>
    THEN Ok(<< >>, << >>)
    ELSE LET one == DecodeTcpFrame(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadTcpFrameAll(one.rest)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Tcp Frame of each kind, for the lists that carry them *)
OneTcpFrame ==
    { [ZeroTcpFrame EXCEPT !.payload = [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> AdminLoginCode, body |-> ZeroAdminLogin]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> AdminLogoutCode, body |-> ZeroAdminLogout]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshErisReferenceDataAndDailyStatisticsCode, body |-> ZeroMdIncrementalRefreshErisReferenceDataAndDailyStatistics]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdNewsIndicesCode, body |-> ZeroMdNewsIndices]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeBlocksOriginalCode, body |-> ZeroMdIncrementalRefreshTradeBlocksOriginal]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> QuoteRequestCode, body |-> ZeroQuoteRequest]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdInstrumentDefinitionIndicesCode, body |-> ZeroMdInstrumentDefinitionIndices]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshIndicesCode, body |-> ZeroMdIncrementalRefreshIndices]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeBlocksLegacyCode, body |-> ZeroMdIncrementalRefreshTradeBlocksLegacy]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshErisOriginalCode, body |-> ZeroMdIncrementalRefreshErisOriginal]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshErisCode, body |-> ZeroMdIncrementalRefreshEris]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshOtcOriginalCode, body |-> ZeroMdIncrementalRefreshOtcOriginal]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdInstrumentDefinitionErisCode, body |-> ZeroMdInstrumentDefinitionEris]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeBlocksCode, body |-> ZeroMdIncrementalRefreshTradeBlocks]],
      [ZeroTcpFrame EXCEPT !.payload = [tag |-> MdIncrementalRefreshOtcCode, body |-> ZeroMdIncrementalRefreshOtc]] }

(***************************************************************************)
(* Tcp Packet                                                              *)
(***************************************************************************)

TcpPacket ==
    [ tcpFrame : SampleLists(OneTcpFrame) ]

EncodeTcpPacket(message) ==
    EncodeTcpFrameList(message.tcpFrame)

DecodeTcpPacket(bytes) ==
    LET tcpFrame == ReadTcpFrameAll(bytes) IN IF ~tcpFrame.ok THEN Fail ELSE
    Ok([ tcpFrame |-> tcpFrame.value ], tcpFrame.rest)

ZeroTcpPacket ==
    [ tcpFrame |-> << >> ]

(* Tcp Packet at zero, then each field in turn at the values it is checked at *)
CheckedTcpPacket ==
    { ZeroTcpPacket }
        \cup { [ZeroTcpPacket EXCEPT !.tcpFrame = one] : one \in SampleLists(OneTcpFrame) }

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

(* Every Technical Header decodes back to what was encoded, and leaves nothing over *)
RoundTripTechnicalHeader ==
    \A message \in CheckedTechnicalHeader :
        LET read == DecodeTechnicalHeader(EncodeTechnicalHeader(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Admin Login decodes back to what was encoded, and leaves nothing over *)
RoundTripAdminLogin ==
    \A message \in CheckedAdminLogin :
        LET read == DecodeAdminLogin(EncodeAdminLogin(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Admin Logout decodes back to what was encoded, and leaves nothing over *)
RoundTripAdminLogout ==
    \A message \in CheckedAdminLogout :
        LET read == DecodeAdminLogout(EncodeAdminLogout(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Px Decimal Optional decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntryPxDecimalOptional ==
    \A message \in CheckedMdEntryPxDecimalOptional :
        LET read == DecodeMdEntryPxDecimalOptional(EncodeMdEntryPxDecimalOptional(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cal Fut Px Optional decodes back to what was encoded, and leaves nothing over *)
RoundTripCalFutPxOptional ==
    \A message \in CheckedCalFutPxOptional :
        LET read == DecodeCalFutPxOptional(EncodeCalFutPxOptional(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Coupon Rate Optional decodes back to what was encoded, and leaves nothing over *)
RoundTripCouponRateOptional ==
    \A message \in CheckedCouponRateOptional :
        LET read == DecodeCouponRateOptional(EncodeCouponRateOptional(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fair Coupon Pct decodes back to what was encoded, and leaves nothing over *)
RoundTripFairCouponPct ==
    \A message \in CheckedFairCouponPct :
        LET read == DecodeFairCouponPct(EncodeFairCouponPct(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Purchase Rate decodes back to what was encoded, and leaves nothing over *)
RoundTripLegPurchaseRate ==
    \A message \in CheckedLegPurchaseRate :
        LET read == DecodeLegPurchaseRate(EncodeLegPurchaseRate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fixed Npv decodes back to what was encoded, and leaves nothing over *)
RoundTripFixedNpv ==
    \A message \in CheckedFixedNpv :
        LET read == DecodeFixedNpv(EncodeFixedNpv(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Float Npv decodes back to what was encoded, and leaves nothing over *)
RoundTripFloatNpv ==
    \A message \in CheckedFloatNpv :
        LET read == DecodeFloatNpv(EncodeFloatNpv(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Npv decodes back to what was encoded, and leaves nothing over *)
RoundTripNpv ==
    \A message \in CheckedNpv :
        LET read == DecodeNpv(EncodeNpv(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Accrued Coupons decodes back to what was encoded, and leaves nothing over *)
RoundTripAccruedCoupons ==
    \A message \in CheckedAccruedCoupons :
        LET read == DecodeAccruedCoupons(EncodeAccruedCoupons(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Daily Incremental Eris Pai decodes back to what was encoded, and leaves nothing over *)
RoundTripDailyIncrementalErisPai ==
    \A message \in CheckedDailyIncrementalErisPai :
        LET read == DecodeDailyIncrementalErisPai(EncodeDailyIncrementalErisPai(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Pai decodes back to what was encoded, and leaves nothing over *)
RoundTripErisPai ==
    \A message \in CheckedErisPai :
        LET read == DecodeErisPai(EncodeErisPai(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fed Funds Rate decodes back to what was encoded, and leaves nothing over *)
RoundTripFedFundsRate ==
    \A message \in CheckedFedFundsRate :
        LET read == DecodeFedFundsRate(EncodeFedFundsRate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Min Price Increment Optional decodes back to what was encoded, and leaves nothing over *)
RoundTripMinPriceIncrementOptional ==
    \A message \in CheckedMinPriceIncrementOptional :
        LET read == DecodeMinPriceIncrementOptional(EncodeMinPriceIncrementOptional(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Fixed Payment decodes back to what was encoded, and leaves nothing over *)
RoundTripFixedPayment ==
    \A message \in CheckedFixedPayment :
        LET read == DecodeFixedPayment(EncodeFixedPayment(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Floating Payment decodes back to what was encoded, and leaves nothing over *)
RoundTripFloatingPayment ==
    \A message \in CheckedFloatingPayment :
        LET read == DecodeFloatingPayment(EncodeFloatingPayment(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Next Fixed Payment Amount decodes back to what was encoded, and leaves nothing over *)
RoundTripNextFixedPaymentAmount ==
    \A message \in CheckedNextFixedPaymentAmount :
        LET read == DecodeNextFixedPaymentAmount(EncodeNextFixedPaymentAmount(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Next Floating Payment Amount decodes back to what was encoded, and leaves nothing over *)
RoundTripNextFloatingPaymentAmount ==
    \A message \in CheckedNextFloatingPaymentAmount :
        LET read == DecodeNextFloatingPaymentAmount(EncodeNextFloatingPaymentAmount(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Previous Eris Pai decodes back to what was encoded, and leaves nothing over *)
RoundTripPreviousErisPai ==
    \A message \in CheckedPreviousErisPai :
        LET read == DecodePreviousErisPai(EncodePreviousErisPai(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Contract Multiplier decodes back to what was encoded, and leaves nothing over *)
RoundTripLegContractMultiplier ==
    \A message \in CheckedLegContractMultiplier :
        LET read == DecodeLegContractMultiplier(EncodeLegContractMultiplier(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Pv 01 decodes back to what was encoded, and leaves nothing over *)
RoundTripPv01 ==
    \A message \in CheckedPv01 :
        LET read == DecodePv01(EncodePv01(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Dv 01 decodes back to what was encoded, and leaves nothing over *)
RoundTripDv01 ==
    \A message \in CheckedDv01 :
        LET read == DecodeDv01(EncodeDv01(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Settlement Npv decodes back to what was encoded, and leaves nothing over *)
RoundTripSettlementNpv ==
    \A message \in CheckedSettlementNpv :
        LET read == DecodeSettlementNpv(EncodeSettlementNpv(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Final Settlement Futures Price decodes back to what was encoded, and leaves nothing over *)
RoundTripFinalSettlementFuturesPrice ==
    \A message \in CheckedFinalSettlementFuturesPrice :
        LET read == DecodeFinalSettlementFuturesPrice(EncodeFinalSettlementFuturesPrice(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Reference Data Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisReferenceDataSecurityAltIdGroup ==
    \A message \in CheckedErisReferenceDataSecurityAltIdGroup :
        LET read == DecodeErisReferenceDataSecurityAltIdGroup(EncodeErisReferenceDataSecurityAltIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Reference Data Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisReferenceDataSecurityAltIdGroups ==
    \A message \in CheckedErisReferenceDataSecurityAltIdGroups :
        LET read == DecodeErisReferenceDataSecurityAltIdGroups(EncodeErisReferenceDataSecurityAltIdGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Eris Related Instruments Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshErisRelatedInstrumentsGroup ==
    \A message \in CheckedIncrementalRefreshErisRelatedInstrumentsGroup :
        LET read == DecodeIncrementalRefreshErisRelatedInstrumentsGroup(EncodeIncrementalRefreshErisRelatedInstrumentsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Eris Related Instruments Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshErisRelatedInstrumentsGroups ==
    \A message \in CheckedIncrementalRefreshErisRelatedInstrumentsGroups :
        LET read == DecodeIncrementalRefreshErisRelatedInstrumentsGroups(EncodeIncrementalRefreshErisRelatedInstrumentsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup ==
    \A message \in CheckedEventsGroup :
        LET read == DecodeEventsGroup(EncodeEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups ==
    \A message \in CheckedEventsGroups :
        LET read == DecodeEventsGroups(EncodeEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Reference Data Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisReferenceDataGroup ==
    \A message \in CheckedErisReferenceDataGroup :
        LET read == DecodeErisReferenceDataGroup(EncodeErisReferenceDataGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Reference Data Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisReferenceDataGroups ==
    \A message \in CheckedErisReferenceDataGroups :
        LET read == DecodeErisReferenceDataGroups(EncodeErisReferenceDataGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Eris Reference Data And Daily Statistics decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshErisReferenceDataAndDailyStatistics ==
    \A message \in CheckedMdIncrementalRefreshErisReferenceDataAndDailyStatistics :
        LET read == DecodeMdIncrementalRefreshErisReferenceDataAndDailyStatistics(EncodeMdIncrementalRefreshErisReferenceDataAndDailyStatistics(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every News Indices Related Sym Group decodes back to what was encoded, and leaves nothing over *)
RoundTripNewsIndicesRelatedSymGroup ==
    \A message \in CheckedNewsIndicesRelatedSymGroup :
        LET read == DecodeNewsIndicesRelatedSymGroup(EncodeNewsIndicesRelatedSymGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every News Indices Related Sym Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripNewsIndicesRelatedSymGroups ==
    \A message \in CheckedNewsIndicesRelatedSymGroups :
        LET read == DecodeNewsIndicesRelatedSymGroups(EncodeNewsIndicesRelatedSymGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lines Of Text Group decodes back to what was encoded, and leaves nothing over *)
RoundTripLinesOfTextGroup ==
    \A message \in CheckedLinesOfTextGroup :
        LET read == DecodeLinesOfTextGroup(EncodeLinesOfTextGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Lines Of Text Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripLinesOfTextGroups ==
    \A message \in CheckedLinesOfTextGroups :
        LET read == DecodeLinesOfTextGroups(EncodeLinesOfTextGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md News Indices decodes back to what was encoded, and leaves nothing over *)
RoundTripMdNewsIndices ==
    \A message \in CheckedMdNewsIndices :
        LET read == DecodeMdNewsIndices(EncodeMdNewsIndices(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear ==
    \A message \in CheckedMaturityMonthYear :
        LET read == DecodeMaturityMonthYear(EncodeMaturityMonthYear(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingMaturityMonthYear ==
    \A message \in CheckedUnderlyingMaturityMonthYear :
        LET read == DecodeUnderlyingMaturityMonthYear(EncodeUnderlyingMaturityMonthYear(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroup ==
    \A message \in CheckedBlockUnderlyingsGroup :
        LET read == DecodeBlockUnderlyingsGroup(EncodeBlockUnderlyingsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroups ==
    \A message \in CheckedBlockUnderlyingsGroups :
        LET read == DecodeBlockUnderlyingsGroups(EncodeBlockUnderlyingsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Party Ids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksPartyIdsGroup ==
    \A message \in CheckedTradeBlocksPartyIdsGroup :
        LET read == DecodeTradeBlocksPartyIdsGroup(EncodeTradeBlocksPartyIdsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Party Ids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksPartyIdsGroups ==
    \A message \in CheckedTradeBlocksPartyIdsGroups :
        LET read == DecodeTradeBlocksPartyIdsGroups(EncodeTradeBlocksPartyIdsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripLegMaturityMonthYear ==
    \A message \in CheckedLegMaturityMonthYear :
        LET read == DecodeLegMaturityMonthYear(EncodeLegMaturityMonthYear(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Original Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksOriginalLegsGroup ==
    \A message \in CheckedTradeBlocksOriginalLegsGroup :
        LET read == DecodeTradeBlocksOriginalLegsGroup(EncodeTradeBlocksOriginalLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Original Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksOriginalLegsGroups ==
    \A message \in CheckedTradeBlocksOriginalLegsGroups :
        LET read == DecodeTradeBlocksOriginalLegsGroups(EncodeTradeBlocksOriginalLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Original Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksOriginalGroup ==
    \A message \in CheckedTradeBlocksOriginalGroup :
        LET read == DecodeTradeBlocksOriginalGroup(EncodeTradeBlocksOriginalGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Original Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksOriginalGroups ==
    \A message \in CheckedTradeBlocksOriginalGroups :
        LET read == DecodeTradeBlocksOriginalGroups(EncodeTradeBlocksOriginalGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Trade Blocks Original decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshTradeBlocksOriginal ==
    \A message \in CheckedMdIncrementalRefreshTradeBlocksOriginal :
        LET read == DecodeMdIncrementalRefreshTradeBlocksOriginal(EncodeMdIncrementalRefreshTradeBlocksOriginal(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup2 ==
    \A message \in CheckedEventsGroup2 :
        LET read == DecodeEventsGroup2(EncodeEventsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups2 ==
    \A message \in CheckedEventsGroups2 :
        LET read == DecodeEventsGroups2(EncodeEventsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Related Sym Group decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestRelatedSymGroup ==
    \A message \in CheckedQuoteRequestRelatedSymGroup :
        LET read == DecodeQuoteRequestRelatedSymGroup(EncodeQuoteRequestRelatedSymGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request Related Sym Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequestRelatedSymGroups ==
    \A message \in CheckedQuoteRequestRelatedSymGroups :
        LET read == DecodeQuoteRequestRelatedSymGroups(EncodeQuoteRequestRelatedSymGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Quote Request decodes back to what was encoded, and leaves nothing over *)
RoundTripQuoteRequest ==
    \A message \in CheckedQuoteRequest :
        LET read == DecodeQuoteRequest(EncodeQuoteRequest(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Group decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroup ==
    \A message \in CheckedInstAttribGroup :
        LET read == DecodeInstAttribGroup(EncodeInstAttribGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Inst Attrib Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripInstAttribGroups ==
    \A message \in CheckedInstAttribGroups :
        LET read == DecodeInstAttribGroups(EncodeInstAttribGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Indices Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIndicesEventsGroup ==
    \A message \in CheckedIndicesEventsGroup :
        LET read == DecodeIndicesEventsGroup(EncodeIndicesEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Indices Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIndicesEventsGroups ==
    \A message \in CheckedIndicesEventsGroups :
        LET read == DecodeIndicesEventsGroups(EncodeIndicesEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Instrument Definition Indices decodes back to what was encoded, and leaves nothing over *)
RoundTripMdInstrumentDefinitionIndices ==
    \A message \in CheckedMdInstrumentDefinitionIndices :
        LET read == DecodeMdInstrumentDefinitionIndices(EncodeMdInstrumentDefinitionIndices(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Px Decimal decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntryPxDecimal ==
    \A message \in CheckedMdEntryPxDecimal :
        LET read == DecodeMdEntryPxDecimal(EncodeMdEntryPxDecimal(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Yield decodes back to what was encoded, and leaves nothing over *)
RoundTripYield ==
    \A message \in CheckedYield :
        LET read == DecodeYield(EncodeYield(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Net Chg Prev Day decodes back to what was encoded, and leaves nothing over *)
RoundTripNetChgPrevDay ==
    \A message \in CheckedNetChgPrevDay :
        LET read == DecodeNetChgPrevDay(EncodeNetChgPrevDay(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Net Pct Chg decodes back to what was encoded, and leaves nothing over *)
RoundTripNetPctChg ==
    \A message \in CheckedNetPctChg :
        LET read == DecodeNetPctChg(EncodeNetPctChg(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Percent Trading decodes back to what was encoded, and leaves nothing over *)
RoundTripPercentTrading ==
    \A message \in CheckedPercentTrading :
        LET read == DecodePercentTrading(EncodePercentTrading(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Indices Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshIndicesGroup ==
    \A message \in CheckedIncrementalRefreshIndicesGroup :
        LET read == DecodeIncrementalRefreshIndicesGroup(EncodeIncrementalRefreshIndicesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Indices Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshIndicesGroups ==
    \A message \in CheckedIncrementalRefreshIndicesGroups :
        LET read == DecodeIncrementalRefreshIndicesGroups(EncodeIncrementalRefreshIndicesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Indices decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshIndices ==
    \A message \in CheckedMdIncrementalRefreshIndices :
        LET read == DecodeMdIncrementalRefreshIndices(EncodeMdIncrementalRefreshIndices(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Size decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntrySize ==
    \A message \in CheckedMdEntrySize :
        LET read == DecodeMdEntrySize(EncodeMdEntrySize(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear2 ==
    \A message \in CheckedMaturityMonthYear2 :
        LET read == DecodeMaturityMonthYear2(EncodeMaturityMonthYear2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingMaturityMonthYear2 ==
    \A message \in CheckedUnderlyingMaturityMonthYear2 :
        LET read == DecodeUnderlyingMaturityMonthYear2(EncodeUnderlyingMaturityMonthYear2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroup2 ==
    \A message \in CheckedBlockUnderlyingsGroup2 :
        LET read == DecodeBlockUnderlyingsGroup2(EncodeBlockUnderlyingsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroups2 ==
    \A message \in CheckedBlockUnderlyingsGroups2 :
        LET read == DecodeBlockUnderlyingsGroups2(EncodeBlockUnderlyingsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Party Ids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksPartyIdsGroup2 ==
    \A message \in CheckedTradeBlocksPartyIdsGroup2 :
        LET read == DecodeTradeBlocksPartyIdsGroup2(EncodeTradeBlocksPartyIdsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Party Ids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksPartyIdsGroups2 ==
    \A message \in CheckedTradeBlocksPartyIdsGroups2 :
        LET read == DecodeTradeBlocksPartyIdsGroups2(EncodeTradeBlocksPartyIdsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripLegMaturityMonthYear2 ==
    \A message \in CheckedLegMaturityMonthYear2 :
        LET read == DecodeLegMaturityMonthYear2(EncodeLegMaturityMonthYear2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Original Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksOriginalLegsGroup2 ==
    \A message \in CheckedTradeBlocksOriginalLegsGroup2 :
        LET read == DecodeTradeBlocksOriginalLegsGroup2(EncodeTradeBlocksOriginalLegsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Original Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksOriginalLegsGroups2 ==
    \A message \in CheckedTradeBlocksOriginalLegsGroups2 :
        LET read == DecodeTradeBlocksOriginalLegsGroups2(EncodeTradeBlocksOriginalLegsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Legacy Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksLegacyGroup ==
    \A message \in CheckedTradeBlocksLegacyGroup :
        LET read == DecodeTradeBlocksLegacyGroup(EncodeTradeBlocksLegacyGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Legacy Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksLegacyGroups ==
    \A message \in CheckedTradeBlocksLegacyGroups :
        LET read == DecodeTradeBlocksLegacyGroups(EncodeTradeBlocksLegacyGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Trade Blocks Legacy decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshTradeBlocksLegacy ==
    \A message \in CheckedMdIncrementalRefreshTradeBlocksLegacy :
        LET read == DecodeMdIncrementalRefreshTradeBlocksLegacy(EncodeMdIncrementalRefreshTradeBlocksLegacy(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Px Decimal decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntryPxDecimal2 ==
    \A message \in CheckedMdEntryPxDecimal2 :
        LET read == DecodeMdEntryPxDecimal2(EncodeMdEntryPxDecimal2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cal Fut Px decodes back to what was encoded, and leaves nothing over *)
RoundTripCalFutPx ==
    \A message \in CheckedCalFutPx :
        LET read == DecodeCalFutPx(EncodeCalFutPx(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisSecurityAltIdGroup ==
    \A message \in CheckedErisSecurityAltIdGroup :
        LET read == DecodeErisSecurityAltIdGroup(EncodeErisSecurityAltIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisSecurityAltIdGroups ==
    \A message \in CheckedErisSecurityAltIdGroups :
        LET read == DecodeErisSecurityAltIdGroups(EncodeErisSecurityAltIdGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Eris Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshErisEventsGroup ==
    \A message \in CheckedIncrementalRefreshErisEventsGroup :
        LET read == DecodeIncrementalRefreshErisEventsGroup(EncodeIncrementalRefreshErisEventsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Eris Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshErisEventsGroups ==
    \A message \in CheckedIncrementalRefreshErisEventsGroups :
        LET read == DecodeIncrementalRefreshErisEventsGroups(EncodeIncrementalRefreshErisEventsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Original Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisOriginalGroup ==
    \A message \in CheckedErisOriginalGroup :
        LET read == DecodeErisOriginalGroup(EncodeErisOriginalGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Original Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisOriginalGroups ==
    \A message \in CheckedErisOriginalGroups :
        LET read == DecodeErisOriginalGroups(EncodeErisOriginalGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Eris Original decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshErisOriginal ==
    \A message \in CheckedMdIncrementalRefreshErisOriginal :
        LET read == DecodeMdIncrementalRefreshErisOriginal(EncodeMdIncrementalRefreshErisOriginal(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Px Decimal decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntryPxDecimal3 ==
    \A message \in CheckedMdEntryPxDecimal3 :
        LET read == DecodeMdEntryPxDecimal3(EncodeMdEntryPxDecimal3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Cal Fut Px decodes back to what was encoded, and leaves nothing over *)
RoundTripCalFutPx2 ==
    \A message \in CheckedCalFutPx2 :
        LET read == DecodeCalFutPx2(EncodeCalFutPx2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisSecurityAltIdGroup2 ==
    \A message \in CheckedErisSecurityAltIdGroup2 :
        LET read == DecodeErisSecurityAltIdGroup2(EncodeErisSecurityAltIdGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisSecurityAltIdGroups2 ==
    \A message \in CheckedErisSecurityAltIdGroups2 :
        LET read == DecodeErisSecurityAltIdGroups2(EncodeErisSecurityAltIdGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Eris Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshErisEventsGroup2 ==
    \A message \in CheckedIncrementalRefreshErisEventsGroup2 :
        LET read == DecodeIncrementalRefreshErisEventsGroup2(EncodeIncrementalRefreshErisEventsGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Incremental Refresh Eris Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripIncrementalRefreshErisEventsGroups2 ==
    \A message \in CheckedIncrementalRefreshErisEventsGroups2 :
        LET read == DecodeIncrementalRefreshErisEventsGroups2(EncodeIncrementalRefreshErisEventsGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisGroup ==
    \A message \in CheckedErisGroup :
        LET read == DecodeErisGroup(EncodeErisGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisGroups ==
    \A message \in CheckedErisGroups :
        LET read == DecodeErisGroups(EncodeErisGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Eris decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshEris ==
    \A message \in CheckedMdIncrementalRefreshEris :
        LET read == DecodeMdIncrementalRefreshEris(EncodeMdIncrementalRefreshEris(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Size decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntrySize2 ==
    \A message \in CheckedMdEntrySize2 :
        LET read == DecodeMdEntrySize2(EncodeMdEntrySize2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear3 ==
    \A message \in CheckedMaturityMonthYear3 :
        LET read == DecodeMaturityMonthYear3(EncodeMaturityMonthYear3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strike Price Decimal decodes back to what was encoded, and leaves nothing over *)
RoundTripStrikePriceDecimal ==
    \A message \in CheckedStrikePriceDecimal :
        LET read == DecodeStrikePriceDecimal(EncodeStrikePriceDecimal(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Of Measure Qty Decimal decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitOfMeasureQtyDecimal ==
    \A message \in CheckedUnitOfMeasureQtyDecimal :
        LET read == DecodeUnitOfMeasureQtyDecimal(EncodeUnitOfMeasureQtyDecimal(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingMaturityMonthYear3 ==
    \A message \in CheckedUnderlyingMaturityMonthYear3 :
        LET read == DecodeUnderlyingMaturityMonthYear3(EncodeUnderlyingMaturityMonthYear3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroup3 ==
    \A message \in CheckedBlockUnderlyingsGroup3 :
        LET read == DecodeBlockUnderlyingsGroup3(EncodeBlockUnderlyingsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroups3 ==
    \A message \in CheckedBlockUnderlyingsGroups3 :
        LET read == DecodeBlockUnderlyingsGroups3(EncodeBlockUnderlyingsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcSecurityAltIdGroup ==
    \A message \in CheckedOtcSecurityAltIdGroup :
        LET read == DecodeOtcSecurityAltIdGroup(EncodeOtcSecurityAltIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcSecurityAltIdGroups ==
    \A message \in CheckedOtcSecurityAltIdGroups :
        LET read == DecodeOtcSecurityAltIdGroups(EncodeOtcSecurityAltIdGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Original Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcOriginalGroup ==
    \A message \in CheckedOtcOriginalGroup :
        LET read == DecodeOtcOriginalGroup(EncodeOtcOriginalGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Original Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcOriginalGroups ==
    \A message \in CheckedOtcOriginalGroups :
        LET read == DecodeOtcOriginalGroups(EncodeOtcOriginalGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Otc Original decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshOtcOriginal ==
    \A message \in CheckedMdIncrementalRefreshOtcOriginal :
        LET read == DecodeMdIncrementalRefreshOtcOriginal(EncodeMdIncrementalRefreshOtcOriginal(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Min Price Increment decodes back to what was encoded, and leaves nothing over *)
RoundTripMinPriceIncrement ==
    \A message \in CheckedMinPriceIncrement :
        LET read == DecodeMinPriceIncrement(EncodeMinPriceIncrement(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Feed Types Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisFeedTypesGroup ==
    \A message \in CheckedErisFeedTypesGroup :
        LET read == DecodeErisFeedTypesGroup(EncodeErisFeedTypesGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Feed Types Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisFeedTypesGroups ==
    \A message \in CheckedErisFeedTypesGroups :
        LET read == DecodeErisFeedTypesGroups(EncodeErisFeedTypesGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Group decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroup3 ==
    \A message \in CheckedEventsGroup3 :
        LET read == DecodeEventsGroup3(EncodeEventsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Events Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripEventsGroups3 ==
    \A message \in CheckedEventsGroups3 :
        LET read == DecodeEventsGroups3(EncodeEventsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisSecurityAltIdGroup3 ==
    \A message \in CheckedErisSecurityAltIdGroup3 :
        LET read == DecodeErisSecurityAltIdGroup3(EncodeErisSecurityAltIdGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisSecurityAltIdGroups3 ==
    \A message \in CheckedErisSecurityAltIdGroups3 :
        LET read == DecodeErisSecurityAltIdGroups3(EncodeErisSecurityAltIdGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Previous Fixing Rate decodes back to what was encoded, and leaves nothing over *)
RoundTripPreviousFixingRate ==
    \A message \in CheckedPreviousFixingRate :
        LET read == DecodePreviousFixingRate(EncodePreviousFixingRate(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Interpolation Factor decodes back to what was encoded, and leaves nothing over *)
RoundTripInterpolationFactor ==
    \A message \in CheckedInterpolationFactor :
        LET read == DecodeInterpolationFactor(EncodeInterpolationFactor(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Leg Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisLegSecurityAltIdGroup ==
    \A message \in CheckedErisLegSecurityAltIdGroup :
        LET read == DecodeErisLegSecurityAltIdGroup(EncodeErisLegSecurityAltIdGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Leg Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisLegSecurityAltIdGroups ==
    \A message \in CheckedErisLegSecurityAltIdGroups :
        LET read == DecodeErisLegSecurityAltIdGroups(EncodeErisLegSecurityAltIdGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripErisLegsGroup ==
    \A message \in CheckedErisLegsGroup :
        LET read == DecodeErisLegsGroup(EncodeErisLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Eris Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripErisLegsGroups ==
    \A message \in CheckedErisLegsGroups :
        LET read == DecodeErisLegsGroups(EncodeErisLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Instrument Definition Eris decodes back to what was encoded, and leaves nothing over *)
RoundTripMdInstrumentDefinitionEris ==
    \A message \in CheckedMdInstrumentDefinitionEris :
        LET read == DecodeMdInstrumentDefinitionEris(EncodeMdInstrumentDefinitionEris(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Size decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntrySize3 ==
    \A message \in CheckedMdEntrySize3 :
        LET read == DecodeMdEntrySize3(EncodeMdEntrySize3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear4 ==
    \A message \in CheckedMaturityMonthYear4 :
        LET read == DecodeMaturityMonthYear4(EncodeMaturityMonthYear4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Of Measure Qty Decimal Optional decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitOfMeasureQtyDecimalOptional ==
    \A message \in CheckedUnitOfMeasureQtyDecimalOptional :
        LET read == DecodeUnitOfMeasureQtyDecimalOptional(EncodeUnitOfMeasureQtyDecimalOptional(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strike Price Decimal Optional decodes back to what was encoded, and leaves nothing over *)
RoundTripStrikePriceDecimalOptional ==
    \A message \in CheckedStrikePriceDecimalOptional :
        LET read == DecodeStrikePriceDecimalOptional(EncodeStrikePriceDecimalOptional(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingMaturityMonthYear4 ==
    \A message \in CheckedUnderlyingMaturityMonthYear4 :
        LET read == DecodeUnderlyingMaturityMonthYear4(EncodeUnderlyingMaturityMonthYear4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroup4 ==
    \A message \in CheckedBlockUnderlyingsGroup4 :
        LET read == DecodeBlockUnderlyingsGroup4(EncodeBlockUnderlyingsGroup4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroups4 ==
    \A message \in CheckedBlockUnderlyingsGroups4 :
        LET read == DecodeBlockUnderlyingsGroups4(EncodeBlockUnderlyingsGroups4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Party Ids Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksPartyIdsGroup3 ==
    \A message \in CheckedTradeBlocksPartyIdsGroup3 :
        LET read == DecodeTradeBlocksPartyIdsGroup3(EncodeTradeBlocksPartyIdsGroup3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Party Ids Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksPartyIdsGroups3 ==
    \A message \in CheckedTradeBlocksPartyIdsGroups3 :
        LET read == DecodeTradeBlocksPartyIdsGroups3(EncodeTradeBlocksPartyIdsGroups3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripLegMaturityMonthYear3 ==
    \A message \in CheckedLegMaturityMonthYear3 :
        LET read == DecodeLegMaturityMonthYear3(EncodeLegMaturityMonthYear3(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Strike Price Decimal 64 Null decodes back to what was encoded, and leaves nothing over *)
RoundTripLegStrikePriceDecimal64Null ==
    \A message \in CheckedLegStrikePriceDecimal64Null :
        LET read == DecodeLegStrikePriceDecimal64Null(EncodeLegStrikePriceDecimal64Null(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Leg Unit Of Measure Qty Decimal 64 Null decodes back to what was encoded, and leaves nothing over *)
RoundTripLegUnitOfMeasureQtyDecimal64Null ==
    \A message \in CheckedLegUnitOfMeasureQtyDecimal64Null :
        LET read == DecodeLegUnitOfMeasureQtyDecimal64Null(EncodeLegUnitOfMeasureQtyDecimal64Null(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Legs Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksLegsGroup ==
    \A message \in CheckedTradeBlocksLegsGroup :
        LET read == DecodeTradeBlocksLegsGroup(EncodeTradeBlocksLegsGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Legs Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksLegsGroups ==
    \A message \in CheckedTradeBlocksLegsGroups :
        LET read == DecodeTradeBlocksLegsGroups(EncodeTradeBlocksLegsGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Group decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksGroup ==
    \A message \in CheckedTradeBlocksGroup :
        LET read == DecodeTradeBlocksGroup(EncodeTradeBlocksGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trade Blocks Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripTradeBlocksGroups ==
    \A message \in CheckedTradeBlocksGroups :
        LET read == DecodeTradeBlocksGroups(EncodeTradeBlocksGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Trade Blocks decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshTradeBlocks ==
    \A message \in CheckedMdIncrementalRefreshTradeBlocks :
        LET read == DecodeMdIncrementalRefreshTradeBlocks(EncodeMdIncrementalRefreshTradeBlocks(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Entry Size decodes back to what was encoded, and leaves nothing over *)
RoundTripMdEntrySize4 ==
    \A message \in CheckedMdEntrySize4 :
        LET read == DecodeMdEntrySize4(EncodeMdEntrySize4(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripMaturityMonthYear5 ==
    \A message \in CheckedMaturityMonthYear5 :
        LET read == DecodeMaturityMonthYear5(EncodeMaturityMonthYear5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Strike Price Decimal Optional decodes back to what was encoded, and leaves nothing over *)
RoundTripStrikePriceDecimalOptional2 ==
    \A message \in CheckedStrikePriceDecimalOptional2 :
        LET read == DecodeStrikePriceDecimalOptional2(EncodeStrikePriceDecimalOptional2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Unit Of Measure Qty Decimal Optional decodes back to what was encoded, and leaves nothing over *)
RoundTripUnitOfMeasureQtyDecimalOptional2 ==
    \A message \in CheckedUnitOfMeasureQtyDecimalOptional2 :
        LET read == DecodeUnitOfMeasureQtyDecimalOptional2(EncodeUnitOfMeasureQtyDecimalOptional2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Underlying Maturity Month Year decodes back to what was encoded, and leaves nothing over *)
RoundTripUnderlyingMaturityMonthYear5 ==
    \A message \in CheckedUnderlyingMaturityMonthYear5 :
        LET read == DecodeUnderlyingMaturityMonthYear5(EncodeUnderlyingMaturityMonthYear5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Group decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroup5 ==
    \A message \in CheckedBlockUnderlyingsGroup5 :
        LET read == DecodeBlockUnderlyingsGroup5(EncodeBlockUnderlyingsGroup5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Block Underlyings Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripBlockUnderlyingsGroups5 ==
    \A message \in CheckedBlockUnderlyingsGroups5 :
        LET read == DecodeBlockUnderlyingsGroups5(EncodeBlockUnderlyingsGroups5(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Security Alt Id Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcSecurityAltIdGroup2 ==
    \A message \in CheckedOtcSecurityAltIdGroup2 :
        LET read == DecodeOtcSecurityAltIdGroup2(EncodeOtcSecurityAltIdGroup2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Security Alt Id Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcSecurityAltIdGroups2 ==
    \A message \in CheckedOtcSecurityAltIdGroups2 :
        LET read == DecodeOtcSecurityAltIdGroups2(EncodeOtcSecurityAltIdGroups2(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Group decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcGroup ==
    \A message \in CheckedOtcGroup :
        LET read == DecodeOtcGroup(EncodeOtcGroup(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Otc Groups decodes back to what was encoded, and leaves nothing over *)
RoundTripOtcGroups ==
    \A message \in CheckedOtcGroups :
        LET read == DecodeOtcGroups(EncodeOtcGroups(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Md Incremental Refresh Otc decodes back to what was encoded, and leaves nothing over *)
RoundTripMdIncrementalRefreshOtc ==
    \A message \in CheckedMdIncrementalRefreshOtc :
        LET read == DecodeMdIncrementalRefreshOtc(EncodeMdIncrementalRefreshOtc(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tcp Frame decodes back to what was encoded, and leaves nothing over *)
RoundTripTcpFrame ==
    \A message \in CheckedTcpFrame :
        LET read == DecodeTcpFrame(EncodeTcpFrame(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Tcp Packet decodes back to what was encoded, and leaves nothing over *)
RoundTripTcpPacket ==
    \A message \in CheckedTcpPacket :
        LET read == DecodeTcpPacket(EncodeTcpPacket(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* A Payload is selected by the Template Id it is written under *)
SelectsPayload ==
    \A message \in CheckedPayload :
        LET sent == EncodePayload(message)
            read == DecodePayload(message.tag, sent)
        IN  read.ok /\ read.value.tag = message.tag

(* Message Size is written from the bytes it frames *)
FramesTcpFrame ==
    \A message \in CheckedTcpFrame :
        LET bytes == EncodeTcpFrame(message)
        IN  DecodeUIntLE(SubSeq(bytes, 15, 16)) = Len(bytes) - 14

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

(* Technical Header laid out: what each field holds, and the bytes the model sends it as *)
LaidTechnicalHeader ==
    << [ value |-> [ encodingType          |-> Placed(1, 2),
                     messageSequenceNumber |-> Placed(3, 4),
                     tcpSendingTime        |-> Placed(7, 8) ],
         sent  |-> Placed(1, 14) ] >>

(* Technical Header writes every byte where the model places it, and reads it from there *)
LayoutTechnicalHeader ==
    \A at \in DOMAIN LaidTechnicalHeader :
        LET laid == LaidTechnicalHeader[at]
            read == DecodeTechnicalHeader(laid.sent)
        IN  /\ EncodeTechnicalHeader(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Admin Login laid out: what each field holds, and the bytes the model sends it as *)
LaidAdminLogin ==
    << [ value |-> [ heartBtInt |-> Placed(1, 1) ],
         sent  |-> Placed(1, 1) ] >>

(* Admin Login writes every byte where the model places it, and reads it from there *)
LayoutAdminLogin ==
    \A at \in DOMAIN LaidAdminLogin :
        LET laid == LaidAdminLogin[at]
            read == DecodeAdminLogin(laid.sent)
        IN  /\ EncodeAdminLogin(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Admin Logout laid out: what each field holds, and the bytes the model sends it as *)
LaidAdminLogout ==
    << [ value |-> [ text |-> Placed(1, 180) ],
         sent  |-> Placed(1, 180) ] >>

(* Admin Logout writes every byte where the model places it, and reads it from there *)
LayoutAdminLogout ==
    \A at \in DOMAIN LaidAdminLogout :
        LET laid == LaidAdminLogout[at]
            read == DecodeAdminLogout(laid.sent)
        IN  /\ EncodeAdminLogout(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Px Decimal Optional laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntryPxDecimalOptional ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Md Entry Px Decimal Optional writes every byte where the model places it, and reads it from there *)
LayoutMdEntryPxDecimalOptional ==
    \A at \in DOMAIN LaidMdEntryPxDecimalOptional :
        LET laid == LaidMdEntryPxDecimalOptional[at]
            read == DecodeMdEntryPxDecimalOptional(laid.sent)
        IN  /\ EncodeMdEntryPxDecimalOptional(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cal Fut Px Optional laid out: what each field holds, and the bytes the model sends it as *)
LaidCalFutPxOptional ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Cal Fut Px Optional writes every byte where the model places it, and reads it from there *)
LayoutCalFutPxOptional ==
    \A at \in DOMAIN LaidCalFutPxOptional :
        LET laid == LaidCalFutPxOptional[at]
            read == DecodeCalFutPxOptional(laid.sent)
        IN  /\ EncodeCalFutPxOptional(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Coupon Rate Optional laid out: what each field holds, and the bytes the model sends it as *)
LaidCouponRateOptional ==
    << [ value |-> [ mantissa32       |-> Placed(1, 4),
                     exponentOptional |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Coupon Rate Optional writes every byte where the model places it, and reads it from there *)
LayoutCouponRateOptional ==
    \A at \in DOMAIN LaidCouponRateOptional :
        LET laid == LaidCouponRateOptional[at]
            read == DecodeCouponRateOptional(laid.sent)
        IN  /\ EncodeCouponRateOptional(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fair Coupon Pct laid out: what each field holds, and the bytes the model sends it as *)
LaidFairCouponPct ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fair Coupon Pct writes every byte where the model places it, and reads it from there *)
LayoutFairCouponPct ==
    \A at \in DOMAIN LaidFairCouponPct :
        LET laid == LaidFairCouponPct[at]
            read == DecodeFairCouponPct(laid.sent)
        IN  /\ EncodeFairCouponPct(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Purchase Rate laid out: what each field holds, and the bytes the model sends it as *)
LaidLegPurchaseRate ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Leg Purchase Rate writes every byte where the model places it, and reads it from there *)
LayoutLegPurchaseRate ==
    \A at \in DOMAIN LaidLegPurchaseRate :
        LET laid == LaidLegPurchaseRate[at]
            read == DecodeLegPurchaseRate(laid.sent)
        IN  /\ EncodeLegPurchaseRate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fixed Npv laid out: what each field holds, and the bytes the model sends it as *)
LaidFixedNpv ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fixed Npv writes every byte where the model places it, and reads it from there *)
LayoutFixedNpv ==
    \A at \in DOMAIN LaidFixedNpv :
        LET laid == LaidFixedNpv[at]
            read == DecodeFixedNpv(laid.sent)
        IN  /\ EncodeFixedNpv(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Float Npv laid out: what each field holds, and the bytes the model sends it as *)
LaidFloatNpv ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Float Npv writes every byte where the model places it, and reads it from there *)
LayoutFloatNpv ==
    \A at \in DOMAIN LaidFloatNpv :
        LET laid == LaidFloatNpv[at]
            read == DecodeFloatNpv(laid.sent)
        IN  /\ EncodeFloatNpv(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Npv laid out: what each field holds, and the bytes the model sends it as *)
LaidNpv ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Npv writes every byte where the model places it, and reads it from there *)
LayoutNpv ==
    \A at \in DOMAIN LaidNpv :
        LET laid == LaidNpv[at]
            read == DecodeNpv(laid.sent)
        IN  /\ EncodeNpv(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Accrued Coupons laid out: what each field holds, and the bytes the model sends it as *)
LaidAccruedCoupons ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Accrued Coupons writes every byte where the model places it, and reads it from there *)
LayoutAccruedCoupons ==
    \A at \in DOMAIN LaidAccruedCoupons :
        LET laid == LaidAccruedCoupons[at]
            read == DecodeAccruedCoupons(laid.sent)
        IN  /\ EncodeAccruedCoupons(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Daily Incremental Eris Pai laid out: what each field holds, and the bytes the model sends it as *)
LaidDailyIncrementalErisPai ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Daily Incremental Eris Pai writes every byte where the model places it, and reads it from there *)
LayoutDailyIncrementalErisPai ==
    \A at \in DOMAIN LaidDailyIncrementalErisPai :
        LET laid == LaidDailyIncrementalErisPai[at]
            read == DecodeDailyIncrementalErisPai(laid.sent)
        IN  /\ EncodeDailyIncrementalErisPai(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Pai laid out: what each field holds, and the bytes the model sends it as *)
LaidErisPai ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Eris Pai writes every byte where the model places it, and reads it from there *)
LayoutErisPai ==
    \A at \in DOMAIN LaidErisPai :
        LET laid == LaidErisPai[at]
            read == DecodeErisPai(laid.sent)
        IN  /\ EncodeErisPai(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fed Funds Rate laid out: what each field holds, and the bytes the model sends it as *)
LaidFedFundsRate ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fed Funds Rate writes every byte where the model places it, and reads it from there *)
LayoutFedFundsRate ==
    \A at \in DOMAIN LaidFedFundsRate :
        LET laid == LaidFedFundsRate[at]
            read == DecodeFedFundsRate(laid.sent)
        IN  /\ EncodeFedFundsRate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Min Price Increment Optional laid out: what each field holds, and the bytes the model sends it as *)
LaidMinPriceIncrementOptional ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Min Price Increment Optional writes every byte where the model places it, and reads it from there *)
LayoutMinPriceIncrementOptional ==
    \A at \in DOMAIN LaidMinPriceIncrementOptional :
        LET laid == LaidMinPriceIncrementOptional[at]
            read == DecodeMinPriceIncrementOptional(laid.sent)
        IN  /\ EncodeMinPriceIncrementOptional(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Fixed Payment laid out: what each field holds, and the bytes the model sends it as *)
LaidFixedPayment ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Fixed Payment writes every byte where the model places it, and reads it from there *)
LayoutFixedPayment ==
    \A at \in DOMAIN LaidFixedPayment :
        LET laid == LaidFixedPayment[at]
            read == DecodeFixedPayment(laid.sent)
        IN  /\ EncodeFixedPayment(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Floating Payment laid out: what each field holds, and the bytes the model sends it as *)
LaidFloatingPayment ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Floating Payment writes every byte where the model places it, and reads it from there *)
LayoutFloatingPayment ==
    \A at \in DOMAIN LaidFloatingPayment :
        LET laid == LaidFloatingPayment[at]
            read == DecodeFloatingPayment(laid.sent)
        IN  /\ EncodeFloatingPayment(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Next Fixed Payment Amount laid out: what each field holds, and the bytes the model sends it as *)
LaidNextFixedPaymentAmount ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Next Fixed Payment Amount writes every byte where the model places it, and reads it from there *)
LayoutNextFixedPaymentAmount ==
    \A at \in DOMAIN LaidNextFixedPaymentAmount :
        LET laid == LaidNextFixedPaymentAmount[at]
            read == DecodeNextFixedPaymentAmount(laid.sent)
        IN  /\ EncodeNextFixedPaymentAmount(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Next Floating Payment Amount laid out: what each field holds, and the bytes the model sends it as *)
LaidNextFloatingPaymentAmount ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Next Floating Payment Amount writes every byte where the model places it, and reads it from there *)
LayoutNextFloatingPaymentAmount ==
    \A at \in DOMAIN LaidNextFloatingPaymentAmount :
        LET laid == LaidNextFloatingPaymentAmount[at]
            read == DecodeNextFloatingPaymentAmount(laid.sent)
        IN  /\ EncodeNextFloatingPaymentAmount(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Previous Eris Pai laid out: what each field holds, and the bytes the model sends it as *)
LaidPreviousErisPai ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Previous Eris Pai writes every byte where the model places it, and reads it from there *)
LayoutPreviousErisPai ==
    \A at \in DOMAIN LaidPreviousErisPai :
        LET laid == LaidPreviousErisPai[at]
            read == DecodePreviousErisPai(laid.sent)
        IN  /\ EncodePreviousErisPai(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Contract Multiplier laid out: what each field holds, and the bytes the model sends it as *)
LaidLegContractMultiplier ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Leg Contract Multiplier writes every byte where the model places it, and reads it from there *)
LayoutLegContractMultiplier ==
    \A at \in DOMAIN LaidLegContractMultiplier :
        LET laid == LaidLegContractMultiplier[at]
            read == DecodeLegContractMultiplier(laid.sent)
        IN  /\ EncodeLegContractMultiplier(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Pv 01 laid out: what each field holds, and the bytes the model sends it as *)
LaidPv01 ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Pv 01 writes every byte where the model places it, and reads it from there *)
LayoutPv01 ==
    \A at \in DOMAIN LaidPv01 :
        LET laid == LaidPv01[at]
            read == DecodePv01(laid.sent)
        IN  /\ EncodePv01(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Dv 01 laid out: what each field holds, and the bytes the model sends it as *)
LaidDv01 ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Dv 01 writes every byte where the model places it, and reads it from there *)
LayoutDv01 ==
    \A at \in DOMAIN LaidDv01 :
        LET laid == LaidDv01[at]
            read == DecodeDv01(laid.sent)
        IN  /\ EncodeDv01(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Settlement Npv laid out: what each field holds, and the bytes the model sends it as *)
LaidSettlementNpv ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Settlement Npv writes every byte where the model places it, and reads it from there *)
LayoutSettlementNpv ==
    \A at \in DOMAIN LaidSettlementNpv :
        LET laid == LaidSettlementNpv[at]
            read == DecodeSettlementNpv(laid.sent)
        IN  /\ EncodeSettlementNpv(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Final Settlement Futures Price laid out: what each field holds, and the bytes the model sends it as *)
LaidFinalSettlementFuturesPrice ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Final Settlement Futures Price writes every byte where the model places it, and reads it from there *)
LayoutFinalSettlementFuturesPrice ==
    \A at \in DOMAIN LaidFinalSettlementFuturesPrice :
        LET laid == LaidFinalSettlementFuturesPrice[at]
            read == DecodeFinalSettlementFuturesPrice(laid.sent)
        IN  /\ EncodeFinalSettlementFuturesPrice(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Reference Data Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisReferenceDataSecurityAltIdGroup ==
    << [ value |-> [ securityAltId               |-> Placed(1, 26),
                     securityAltIdSourceOptional |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Eris Reference Data Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutErisReferenceDataSecurityAltIdGroup ==
    \A at \in DOMAIN LaidErisReferenceDataSecurityAltIdGroup :
        LET laid == LaidErisReferenceDataSecurityAltIdGroup[at]
            read == DecodeErisReferenceDataSecurityAltIdGroup(laid.sent)
        IN  /\ EncodeErisReferenceDataSecurityAltIdGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Reference Data Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisReferenceDataSecurityAltIdGroups ==
    << [ value |-> [ blockLength                         |-> Placed(1, 2),
                     erisReferenceDataSecurityAltIdGroup |-> <<LaidErisReferenceDataSecurityAltIdGroup[1].value, LaidErisReferenceDataSecurityAltIdGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisReferenceDataSecurityAltIdGroup[1].sent \o LaidErisReferenceDataSecurityAltIdGroup[1].sent ] >>

(* Eris Reference Data Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutErisReferenceDataSecurityAltIdGroups ==
    \A at \in DOMAIN LaidErisReferenceDataSecurityAltIdGroups :
        LET laid == LaidErisReferenceDataSecurityAltIdGroups[at]
            read == DecodeErisReferenceDataSecurityAltIdGroups(laid.sent)
        IN  /\ EncodeErisReferenceDataSecurityAltIdGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Eris Related Instruments Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshErisRelatedInstrumentsGroup ==
    << [ value |-> [ relatedInstrumentType |-> Placed(1, 1),
                     relatedSymbol         |-> Placed(2, 50),
                     relatedSecurityGroup  |-> Placed(52, 26) ],
         sent  |-> Placed(1, 77) ] >>

(* Incremental Refresh Eris Related Instruments Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshErisRelatedInstrumentsGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshErisRelatedInstrumentsGroup :
        LET laid == LaidIncrementalRefreshErisRelatedInstrumentsGroup[at]
            read == DecodeIncrementalRefreshErisRelatedInstrumentsGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshErisRelatedInstrumentsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Eris Related Instruments Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshErisRelatedInstrumentsGroups ==
    << [ value |-> [ blockLength                                   |-> Placed(1, 2),
                     incrementalRefreshErisRelatedInstrumentsGroup |-> <<LaidIncrementalRefreshErisRelatedInstrumentsGroup[1].value, LaidIncrementalRefreshErisRelatedInstrumentsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshErisRelatedInstrumentsGroup[1].sent \o LaidIncrementalRefreshErisRelatedInstrumentsGroup[1].sent ] >>

(* Incremental Refresh Eris Related Instruments Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshErisRelatedInstrumentsGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshErisRelatedInstrumentsGroups :
        LET laid == LaidIncrementalRefreshErisRelatedInstrumentsGroups[at]
            read == DecodeIncrementalRefreshErisRelatedInstrumentsGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshErisRelatedInstrumentsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup ==
    << [ value |-> [ eventTypeOptional |-> Placed(1, 1),
                     eventTimeOptional |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup ==
    \A at \in DOMAIN LaidEventsGroup :
        LET laid == LaidEventsGroup[at]
            read == DecodeEventsGroup(laid.sent)
        IN  /\ EncodeEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup[1].value, LaidEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup[1].sent \o LaidEventsGroup[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups ==
    \A at \in DOMAIN LaidEventsGroups :
        LET laid == LaidEventsGroups[at]
            read == DecodeEventsGroups(laid.sent)
        IN  /\ EncodeEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Reference Data Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisReferenceDataGroup ==
    LET first ==
            [ mdUpdateActionChar                             |-> Placed(1, 1),
              mdEntryType                                    |-> Placed(2, 1),
              rptSeq                                         |-> Placed(3, 4),
              mdEntryPxDecimalOptional                       |-> LaidMdEntryPxDecimalOptional[1].value,
              openCloseSettlFlag                             |-> Placed(16, 1),
              settlPriceType                                 |-> Placed(17, 1),
              calFutPxOptional                               |-> LaidCalFutPxOptional[1].value,
              referenceId50                                  |-> Placed(27, 50),
              mdEntrySizeOptional                            |-> Placed(77, 8),
              symbol                                         |-> Placed(85, 50),
              securityGroup26                                |-> Placed(135, 26),
              productOptional                                |-> Placed(161, 1),
              securityType                                   |-> Placed(162, 9),
              securityExchange                               |-> Placed(171, 4),
              maturityDate                                   |-> Placed(175, 2),
              couponRateOptional                             |-> LaidCouponRateOptional[1].value,
              tradeDate                                      |-> Placed(182, 2),
              fairCouponPct                                  |-> LaidFairCouponPct[1].value,
              legPurchaseRate                                |-> LaidLegPurchaseRate[1].value,
              fixedNpv                                       |-> LaidFixedNpv[1].value,
              floatNpv                                       |-> LaidFloatNpv[1].value,
              npv                                            |-> LaidNpv[1].value,
              accruedCoupons                                 |-> LaidAccruedCoupons[1].value,
              dailyIncrementalErisPai                        |-> LaidDailyIncrementalErisPai[1].value,
              erisPai                                        |-> LaidErisPai[1].value,
              fedFundsRate                                   |-> LaidFedFundsRate[1].value,
              minPriceIncrementOptional                      |-> LaidMinPriceIncrementOptional[1].value,
              fixedPayment                                   |-> LaidFixedPayment[1].value,
              floatingPayment                                |-> LaidFloatingPayment[1].value,
              nextFixedPaymentDate                           |-> Placed(292, 2),
              nextFixedPaymentAmount                         |-> LaidNextFixedPaymentAmount[1].value,
              nextFloatingPaymentAmount                      |-> LaidNextFloatingPaymentAmount[1].value,
              tradingReferenceDate                           |-> Placed(312, 2),
              previousErisPai                                |-> LaidPreviousErisPai[1].value,
              fedFundsDate                                   |-> Placed(323, 2),
              accrualDays                                    |-> Placed(325, 4),
              nominal                                        |-> Placed(329, 8),
              legCreditRating                                |-> Placed(337, 6),
              legContractMultiplier                          |-> LaidLegContractMultiplier[1].value,
              nextFloatingPaymentDate                        |-> Placed(352, 2),
              pv01                                           |-> LaidPv01[1].value,
              dv01                                           |-> LaidDv01[1].value,
              settlementNpv                                  |-> LaidSettlementNpv[1].value,
              finalSettlementFuturesPrice                    |-> LaidFinalSettlementFuturesPrice[1].value,
              securityDescription                            |-> Placed(390, 30),
              erisReferenceDataSecurityAltIdGroups           |-> LaidErisReferenceDataSecurityAltIdGroups[1].value,
              incrementalRefreshErisRelatedInstrumentsGroups |-> LaidIncrementalRefreshErisRelatedInstrumentsGroups[1].value,
              eventsGroups                                   |-> LaidEventsGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 6) \o LaidMdEntryPxDecimalOptional[1].sent \o Placed(16, 2) \o LaidCalFutPxOptional[1].sent \o Placed(27, 150) \o LaidCouponRateOptional[1].sent \o Placed(182, 2) \o LaidFairCouponPct[1].sent \o LaidLegPurchaseRate[1].sent \o LaidFixedNpv[1].sent \o LaidFloatNpv[1].sent \o LaidNpv[1].sent \o LaidAccruedCoupons[1].sent \o LaidDailyIncrementalErisPai[1].sent \o LaidErisPai[1].sent \o LaidFedFundsRate[1].sent \o LaidMinPriceIncrementOptional[1].sent \o LaidFixedPayment[1].sent \o LaidFloatingPayment[1].sent \o Placed(292, 2) \o LaidNextFixedPaymentAmount[1].sent \o LaidNextFloatingPaymentAmount[1].sent \o Placed(312, 2) \o LaidPreviousErisPai[1].sent \o Placed(323, 20) \o LaidLegContractMultiplier[1].sent \o Placed(352, 2) \o LaidPv01[1].sent \o LaidDv01[1].sent \o LaidSettlementNpv[1].sent \o LaidFinalSettlementFuturesPrice[1].sent \o Placed(390, 30) \o LaidErisReferenceDataSecurityAltIdGroups[1].sent \o LaidIncrementalRefreshErisRelatedInstrumentsGroups[1].sent \o LaidEventsGroups[1].sent ],
       [ value |-> [first EXCEPT !.mdUpdateActionChar = Paged(1, 1), !.mdEntryType = Paged(2, 1), !.rptSeq = Paged(3, 4), !.openCloseSettlFlag = Paged(16, 1), !.settlPriceType = Paged(17, 1), !.referenceId50 = Paged(27, 50), !.mdEntrySizeOptional = Paged(77, 8), !.symbol = Paged(85, 50), !.securityGroup26 = Paged(135, 26), !.productOptional = Paged(161, 1), !.securityType = Paged(162, 9), !.securityExchange = Paged(171, 4), !.maturityDate = Paged(175, 2), !.tradeDate = Paged(182, 2), !.nextFixedPaymentDate = Paged(292, 2), !.tradingReferenceDate = Paged(312, 2), !.fedFundsDate = Paged(323, 2), !.accrualDays = Paged(325, 4), !.nominal = Paged(329, 8), !.legCreditRating = Paged(337, 6), !.nextFloatingPaymentDate = Paged(352, 2), !.securityDescription = Paged(390, 30)],
         sent  |-> Paged(1, 6) \o LaidMdEntryPxDecimalOptional[1].sent \o Paged(16, 2) \o LaidCalFutPxOptional[1].sent \o Paged(27, 150) \o LaidCouponRateOptional[1].sent \o Paged(182, 2) \o LaidFairCouponPct[1].sent \o LaidLegPurchaseRate[1].sent \o LaidFixedNpv[1].sent \o LaidFloatNpv[1].sent \o LaidNpv[1].sent \o LaidAccruedCoupons[1].sent \o LaidDailyIncrementalErisPai[1].sent \o LaidErisPai[1].sent \o LaidFedFundsRate[1].sent \o LaidMinPriceIncrementOptional[1].sent \o LaidFixedPayment[1].sent \o LaidFloatingPayment[1].sent \o Paged(292, 2) \o LaidNextFixedPaymentAmount[1].sent \o LaidNextFloatingPaymentAmount[1].sent \o Paged(312, 2) \o LaidPreviousErisPai[1].sent \o Paged(323, 20) \o LaidLegContractMultiplier[1].sent \o Paged(352, 2) \o LaidPv01[1].sent \o LaidDv01[1].sent \o LaidSettlementNpv[1].sent \o LaidFinalSettlementFuturesPrice[1].sent \o Paged(390, 30) \o LaidErisReferenceDataSecurityAltIdGroups[1].sent \o LaidIncrementalRefreshErisRelatedInstrumentsGroups[1].sent \o LaidEventsGroups[1].sent ] >>

(* Eris Reference Data Group writes every byte where the model places it, and reads it from there *)
LayoutErisReferenceDataGroup ==
    \A at \in DOMAIN LaidErisReferenceDataGroup :
        LET laid == LaidErisReferenceDataGroup[at]
            read == DecodeErisReferenceDataGroup(laid.sent)
        IN  /\ EncodeErisReferenceDataGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Reference Data Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisReferenceDataGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     erisReferenceDataGroup |-> <<LaidErisReferenceDataGroup[1].value, LaidErisReferenceDataGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisReferenceDataGroup[1].sent \o LaidErisReferenceDataGroup[1].sent ] >>

(* Eris Reference Data Groups writes every byte where the model places it, and reads it from there *)
LayoutErisReferenceDataGroups ==
    \A at \in DOMAIN LaidErisReferenceDataGroups :
        LET laid == LaidErisReferenceDataGroups[at]
            read == DecodeErisReferenceDataGroups(laid.sent)
        IN  /\ EncodeErisReferenceDataGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Eris Reference Data And Daily Statistics laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshErisReferenceDataAndDailyStatistics ==
    << [ value |-> [ transactTime               |-> Placed(1, 8),
                     matchEventIndicator        |-> Placed(9, 1),
                     batchTotalMessagesOptional |-> Placed(10, 2),
                     erisReferenceDataGroups    |-> LaidErisReferenceDataGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidErisReferenceDataGroups[1].sent ] >>

(* Md Incremental Refresh Eris Reference Data And Daily Statistics writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshErisReferenceDataAndDailyStatistics ==
    \A at \in DOMAIN LaidMdIncrementalRefreshErisReferenceDataAndDailyStatistics :
        LET laid == LaidMdIncrementalRefreshErisReferenceDataAndDailyStatistics[at]
            read == DecodeMdIncrementalRefreshErisReferenceDataAndDailyStatistics(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshErisReferenceDataAndDailyStatistics(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* News Indices Related Sym Group laid out: what each field holds, and the bytes the model sends it as *)
LaidNewsIndicesRelatedSymGroup ==
    << [ value |-> [ symbol |-> Placed(1, 50) ],
         sent  |-> Placed(1, 50) ] >>

(* News Indices Related Sym Group writes every byte where the model places it, and reads it from there *)
LayoutNewsIndicesRelatedSymGroup ==
    \A at \in DOMAIN LaidNewsIndicesRelatedSymGroup :
        LET laid == LaidNewsIndicesRelatedSymGroup[at]
            read == DecodeNewsIndicesRelatedSymGroup(laid.sent)
        IN  /\ EncodeNewsIndicesRelatedSymGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* News Indices Related Sym Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidNewsIndicesRelatedSymGroups ==
    << [ value |-> [ blockLength                |-> Placed(1, 2),
                     newsIndicesRelatedSymGroup |-> <<LaidNewsIndicesRelatedSymGroup[1].value, LaidNewsIndicesRelatedSymGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidNewsIndicesRelatedSymGroup[1].sent \o LaidNewsIndicesRelatedSymGroup[1].sent ] >>

(* News Indices Related Sym Groups writes every byte where the model places it, and reads it from there *)
LayoutNewsIndicesRelatedSymGroups ==
    \A at \in DOMAIN LaidNewsIndicesRelatedSymGroups :
        LET laid == LaidNewsIndicesRelatedSymGroups[at]
            read == DecodeNewsIndicesRelatedSymGroups(laid.sent)
        IN  /\ EncodeNewsIndicesRelatedSymGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lines Of Text Group laid out: what each field holds, and the bytes the model sends it as *)
LaidLinesOfTextGroup ==
    << [ value |-> [ text500 |-> Placed(1, 500) ],
         sent  |-> Placed(1, 500) ],
       [ value |-> [ text500 |-> Paged(1, 500) ],
         sent  |-> Paged(1, 500) ] >>

(* Lines Of Text Group writes every byte where the model places it, and reads it from there *)
LayoutLinesOfTextGroup ==
    \A at \in DOMAIN LaidLinesOfTextGroup :
        LET laid == LaidLinesOfTextGroup[at]
            read == DecodeLinesOfTextGroup(laid.sent)
        IN  /\ EncodeLinesOfTextGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Lines Of Text Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidLinesOfTextGroups ==
    << [ value |-> [ blockLength      |-> Placed(1, 2),
                     linesOfTextGroup |-> <<LaidLinesOfTextGroup[1].value, LaidLinesOfTextGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidLinesOfTextGroup[1].sent \o LaidLinesOfTextGroup[1].sent ] >>

(* Lines Of Text Groups writes every byte where the model places it, and reads it from there *)
LayoutLinesOfTextGroups ==
    \A at \in DOMAIN LaidLinesOfTextGroups :
        LET laid == LaidLinesOfTextGroups[at]
            read == DecodeLinesOfTextGroups(laid.sent)
        IN  /\ EncodeLinesOfTextGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md News Indices laid out: what each field holds, and the bytes the model sends it as *)
LaidMdNewsIndices ==
    << [ value |-> [ headline                    |-> Placed(1, 50),
                     origTime                    |-> Placed(51, 8),
                     mdFeedType                  |-> Placed(59, 2),
                     newsIndicesRelatedSymGroups |-> LaidNewsIndicesRelatedSymGroups[1].value,
                     linesOfTextGroups           |-> LaidLinesOfTextGroups[1].value ],
         sent  |-> Placed(1, 60) \o LaidNewsIndicesRelatedSymGroups[1].sent \o LaidLinesOfTextGroups[1].sent ] >>

(* Md News Indices writes every byte where the model places it, and reads it from there *)
LayoutMdNewsIndices ==
    \A at \in DOMAIN LaidMdNewsIndices :
        LET laid == LaidMdNewsIndices[at]
            read == DecodeMdNewsIndices(laid.sent)
        IN  /\ EncodeMdNewsIndices(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear ==
    \A at \in DOMAIN LaidMaturityMonthYear :
        LET laid == LaidMaturityMonthYear[at]
            read == DecodeMaturityMonthYear(laid.sent)
        IN  /\ EncodeMaturityMonthYear(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingMaturityMonthYear ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Underlying Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingMaturityMonthYear ==
    \A at \in DOMAIN LaidUnderlyingMaturityMonthYear :
        LET laid == LaidUnderlyingMaturityMonthYear[at]
            read == DecodeUnderlyingMaturityMonthYear(laid.sent)
        IN  /\ EncodeUnderlyingMaturityMonthYear(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroup ==
    << [ value |-> [ underlyingSymbol            |-> Placed(1, 50),
                     underlyingMaturityMonthYear |-> LaidUnderlyingMaturityMonthYear[1].value,
                     underlyingSecurityType      |-> Placed(56, 9),
                     underlyingSecurityExchange  |-> Placed(65, 4) ],
         sent  |-> Placed(1, 50) \o LaidUnderlyingMaturityMonthYear[1].sent \o Placed(56, 13) ] >>

(* Block Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroup ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroup :
        LET laid == LaidBlockUnderlyingsGroup[at]
            read == DecodeBlockUnderlyingsGroup(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroups ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     blockUnderlyingsGroup |-> <<LaidBlockUnderlyingsGroup[1].value, LaidBlockUnderlyingsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidBlockUnderlyingsGroup[1].sent \o LaidBlockUnderlyingsGroup[1].sent ] >>

(* Block Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroups ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroups :
        LET laid == LaidBlockUnderlyingsGroups[at]
            read == DecodeBlockUnderlyingsGroups(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Party Ids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksPartyIdsGroup ==
    << [ value |-> [ partyId   |-> Placed(1, 50),
                     partyRole |-> Placed(51, 2) ],
         sent  |-> Placed(1, 52) ] >>

(* Trade Blocks Party Ids Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksPartyIdsGroup ==
    \A at \in DOMAIN LaidTradeBlocksPartyIdsGroup :
        LET laid == LaidTradeBlocksPartyIdsGroup[at]
            read == DecodeTradeBlocksPartyIdsGroup(laid.sent)
        IN  /\ EncodeTradeBlocksPartyIdsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Party Ids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksPartyIdsGroups ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     tradeBlocksPartyIdsGroup |-> <<LaidTradeBlocksPartyIdsGroup[1].value, LaidTradeBlocksPartyIdsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksPartyIdsGroup[1].sent \o LaidTradeBlocksPartyIdsGroup[1].sent ] >>

(* Trade Blocks Party Ids Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksPartyIdsGroups ==
    \A at \in DOMAIN LaidTradeBlocksPartyIdsGroups :
        LET laid == LaidTradeBlocksPartyIdsGroups[at]
            read == DecodeTradeBlocksPartyIdsGroups(laid.sent)
        IN  /\ EncodeTradeBlocksPartyIdsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidLegMaturityMonthYear ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Leg Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutLegMaturityMonthYear ==
    \A at \in DOMAIN LaidLegMaturityMonthYear :
        LET laid == LaidLegMaturityMonthYear[at]
            read == DecodeLegMaturityMonthYear(laid.sent)
        IN  /\ EncodeLegMaturityMonthYear(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Original Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksOriginalLegsGroup ==
    << [ value |-> [ legSymbol                |-> Placed(1, 50),
                     legSecurityId            |-> Placed(51, 8),
                     legSecurityGroup         |-> Placed(59, 12),
                     legId                    |-> Placed(71, 17),
                     legSecurityType          |-> Placed(88, 9),
                     legMaturityMonthYear     |-> LaidLegMaturityMonthYear[1].value,
                     legMaturityDate          |-> Placed(102, 2),
                     legStrikePrice           |-> Placed(104, 8),
                     legUnitOfMeasure         |-> Placed(112, 5),
                     legUnitOfMeasureQty      |-> Placed(117, 8),
                     legSecurityExchange      |-> Placed(125, 4),
                     legRatioQty              |-> Placed(129, 2),
                     legSide                  |-> Placed(131, 1),
                     legPutOrCall             |-> Placed(132, 1),
                     legUnitOfMeasureCurrency |-> Placed(133, 3) ],
         sent  |-> Placed(1, 96) \o LaidLegMaturityMonthYear[1].sent \o Placed(102, 34) ] >>

(* Trade Blocks Original Legs Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksOriginalLegsGroup ==
    \A at \in DOMAIN LaidTradeBlocksOriginalLegsGroup :
        LET laid == LaidTradeBlocksOriginalLegsGroup[at]
            read == DecodeTradeBlocksOriginalLegsGroup(laid.sent)
        IN  /\ EncodeTradeBlocksOriginalLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Original Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksOriginalLegsGroups ==
    << [ value |-> [ blockLength                  |-> Placed(1, 2),
                     tradeBlocksOriginalLegsGroup |-> <<LaidTradeBlocksOriginalLegsGroup[1].value, LaidTradeBlocksOriginalLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksOriginalLegsGroup[1].sent \o LaidTradeBlocksOriginalLegsGroup[1].sent ] >>

(* Trade Blocks Original Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksOriginalLegsGroups ==
    \A at \in DOMAIN LaidTradeBlocksOriginalLegsGroups :
        LET laid == LaidTradeBlocksOriginalLegsGroups[at]
            read == DecodeTradeBlocksOriginalLegsGroups(laid.sent)
        IN  /\ EncodeTradeBlocksOriginalLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Original Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksOriginalGroup ==
    LET first ==
            [ mdUpdateAction                |-> Placed(1, 1),
              securityId                    |-> Placed(2, 8),
              rptSeq                        |-> Placed(10, 4),
              mdEntryPxOptional             |-> Placed(14, 8),
              mdEntrySizeOptional           |-> Placed(22, 8),
              numberOfOrders                |-> Placed(30, 4),
              tradeId                       |-> Placed(34, 4),
              aggressorSide                 |-> Placed(38, 1),
              symbol                        |-> Placed(39, 50),
              securityGroup12               |-> Placed(89, 12),
              securityType                  |-> Placed(101, 9),
              securitySubType               |-> Placed(110, 2),
              maturityMonthYear             |-> LaidMaturityMonthYear[1].value,
              securityExchange4             |-> Placed(117, 4),
              maturityDate                  |-> Placed(121, 2),
              unitOfMeasure                 |-> Placed(123, 5),
              unitOfMeasureCurrency3        |-> Placed(128, 3),
              unitOfMeasureQtyOptional      |-> Placed(131, 8),
              couponRate                    |-> Placed(139, 4),
              priceType                     |-> Placed(143, 2),
              trdType                       |-> Placed(145, 1),
              mdEntryId                     |-> Placed(146, 26),
              putOrCall                     |-> Placed(172, 1),
              strikePrice                   |-> Placed(173, 8),
              restructuringType             |-> Placed(181, 2),
              seniority                     |-> Placed(183, 2),
              referenceId100                |-> Placed(185, 100),
              strategyLinkId                |-> Placed(285, 26),
              legRefId                      |-> Placed(311, 17),
              blockUnderlyingsGroups        |-> LaidBlockUnderlyingsGroups[1].value,
              tradeBlocksPartyIdsGroups     |-> LaidTradeBlocksPartyIdsGroups[1].value,
              tradeBlocksOriginalLegsGroups |-> LaidTradeBlocksOriginalLegsGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 111) \o LaidMaturityMonthYear[1].sent \o Placed(117, 211) \o LaidBlockUnderlyingsGroups[1].sent \o LaidTradeBlocksPartyIdsGroups[1].sent \o LaidTradeBlocksOriginalLegsGroups[1].sent ],
       [ value |-> [first EXCEPT !.mdUpdateAction = Paged(1, 1), !.securityId = Paged(2, 8), !.rptSeq = Paged(10, 4), !.mdEntryPxOptional = Paged(14, 8), !.mdEntrySizeOptional = Paged(22, 8), !.numberOfOrders = Paged(30, 4), !.tradeId = Paged(34, 4), !.aggressorSide = Paged(38, 1), !.symbol = Paged(39, 50), !.securityGroup12 = Paged(89, 12), !.securityType = Paged(101, 9), !.securitySubType = Paged(110, 2), !.securityExchange4 = Paged(117, 4), !.maturityDate = Paged(121, 2), !.unitOfMeasure = Paged(123, 5), !.unitOfMeasureCurrency3 = Paged(128, 3), !.unitOfMeasureQtyOptional = Paged(131, 8), !.couponRate = Paged(139, 4), !.priceType = Paged(143, 2), !.trdType = Paged(145, 1), !.mdEntryId = Paged(146, 26), !.putOrCall = Paged(172, 1), !.strikePrice = Paged(173, 8), !.restructuringType = Paged(181, 2), !.seniority = Paged(183, 2), !.referenceId100 = Paged(185, 100), !.strategyLinkId = Paged(285, 26), !.legRefId = Paged(311, 17)],
         sent  |-> Paged(1, 111) \o LaidMaturityMonthYear[1].sent \o Paged(117, 211) \o LaidBlockUnderlyingsGroups[1].sent \o LaidTradeBlocksPartyIdsGroups[1].sent \o LaidTradeBlocksOriginalLegsGroups[1].sent ] >>

(* Trade Blocks Original Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksOriginalGroup ==
    \A at \in DOMAIN LaidTradeBlocksOriginalGroup :
        LET laid == LaidTradeBlocksOriginalGroup[at]
            read == DecodeTradeBlocksOriginalGroup(laid.sent)
        IN  /\ EncodeTradeBlocksOriginalGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Original Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksOriginalGroups ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     tradeBlocksOriginalGroup |-> <<LaidTradeBlocksOriginalGroup[1].value, LaidTradeBlocksOriginalGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksOriginalGroup[1].sent \o LaidTradeBlocksOriginalGroup[1].sent ] >>

(* Trade Blocks Original Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksOriginalGroups ==
    \A at \in DOMAIN LaidTradeBlocksOriginalGroups :
        LET laid == LaidTradeBlocksOriginalGroups[at]
            read == DecodeTradeBlocksOriginalGroups(laid.sent)
        IN  /\ EncodeTradeBlocksOriginalGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Trade Blocks Original laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshTradeBlocksOriginal ==
    << [ value |-> [ transactTime              |-> Placed(1, 8),
                     matchEventIndicator       |-> Placed(9, 1),
                     batchTotalMessages        |-> Placed(10, 2),
                     tradeBlocksOriginalGroups |-> LaidTradeBlocksOriginalGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidTradeBlocksOriginalGroups[1].sent ] >>

(* Md Incremental Refresh Trade Blocks Original writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshTradeBlocksOriginal ==
    \A at \in DOMAIN LaidMdIncrementalRefreshTradeBlocksOriginal :
        LET laid == LaidMdIncrementalRefreshTradeBlocksOriginal[at]
            read == DecodeMdIncrementalRefreshTradeBlocksOriginal(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshTradeBlocksOriginal(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup2 ==
    << [ value |-> [ eventTypeOptional |-> Placed(1, 1),
                     eventTimeOptional |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup2 ==
    \A at \in DOMAIN LaidEventsGroup2 :
        LET laid == LaidEventsGroup2[at]
            read == DecodeEventsGroup2(laid.sent)
        IN  /\ EncodeEventsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups2 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup2[1].value, LaidEventsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup2[1].sent \o LaidEventsGroup2[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups2 ==
    \A at \in DOMAIN LaidEventsGroups2 :
        LET laid == LaidEventsGroups2[at]
            read == DecodeEventsGroups2(laid.sent)
        IN  /\ EncodeEventsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Related Sym Group laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestRelatedSymGroup ==
    << [ value |-> [ symbol           |-> Placed(1, 50),
                     couponRate       |-> Placed(51, 4),
                     orderQty         |-> Placed(55, 8),
                     securityExchange |-> Placed(63, 4),
                     productOptional  |-> Placed(67, 1),
                     securityGroup26  |-> Placed(68, 26),
                     maturityDate     |-> Placed(94, 2),
                     securityType4    |-> Placed(96, 4),
                     quoteType        |-> Placed(100, 1),
                     eventsGroups     |-> LaidEventsGroups2[1].value ],
         sent  |-> Placed(1, 100) \o LaidEventsGroups2[1].sent ] >>

(* Quote Request Related Sym Group writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestRelatedSymGroup ==
    \A at \in DOMAIN LaidQuoteRequestRelatedSymGroup :
        LET laid == LaidQuoteRequestRelatedSymGroup[at]
            read == DecodeQuoteRequestRelatedSymGroup(laid.sent)
        IN  /\ EncodeQuoteRequestRelatedSymGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request Related Sym Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequestRelatedSymGroups ==
    << [ value |-> [ blockLength                 |-> Placed(1, 2),
                     quoteRequestRelatedSymGroup |-> <<LaidQuoteRequestRelatedSymGroup[1].value, LaidQuoteRequestRelatedSymGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidQuoteRequestRelatedSymGroup[1].sent \o LaidQuoteRequestRelatedSymGroup[1].sent ] >>

(* Quote Request Related Sym Groups writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequestRelatedSymGroups ==
    \A at \in DOMAIN LaidQuoteRequestRelatedSymGroups :
        LET laid == LaidQuoteRequestRelatedSymGroups[at]
            read == DecodeQuoteRequestRelatedSymGroups(laid.sent)
        IN  /\ EncodeQuoteRequestRelatedSymGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Quote Request laid out: what each field holds, and the bytes the model sends it as *)
LaidQuoteRequest ==
    << [ value |-> [ transactTime                 |-> Placed(1, 8),
                     matchEventIndicator          |-> Placed(9, 1),
                     quoteReqId                   |-> Placed(10, 26),
                     quoteRequestRelatedSymGroups |-> LaidQuoteRequestRelatedSymGroups[1].value ],
         sent  |-> Placed(1, 35) \o LaidQuoteRequestRelatedSymGroups[1].sent ] >>

(* Quote Request writes every byte where the model places it, and reads it from there *)
LayoutQuoteRequest ==
    \A at \in DOMAIN LaidQuoteRequest :
        LET laid == LaidQuoteRequest[at]
            read == DecodeQuoteRequest(laid.sent)
        IN  /\ EncodeQuoteRequest(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Group laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroup ==
    << [ value |-> [ instAttribType  |-> Placed(1, 1),
                     instAttribValue |-> Placed(2, 100) ],
         sent  |-> Placed(1, 101) ] >>

(* Inst Attrib Group writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroup ==
    \A at \in DOMAIN LaidInstAttribGroup :
        LET laid == LaidInstAttribGroup[at]
            read == DecodeInstAttribGroup(laid.sent)
        IN  /\ EncodeInstAttribGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Inst Attrib Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidInstAttribGroups ==
    << [ value |-> [ blockLength     |-> Placed(1, 2),
                     instAttribGroup |-> <<LaidInstAttribGroup[1].value, LaidInstAttribGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidInstAttribGroup[1].sent \o LaidInstAttribGroup[1].sent ] >>

(* Inst Attrib Groups writes every byte where the model places it, and reads it from there *)
LayoutInstAttribGroups ==
    \A at \in DOMAIN LaidInstAttribGroups :
        LET laid == LaidInstAttribGroups[at]
            read == DecodeInstAttribGroups(laid.sent)
        IN  /\ EncodeInstAttribGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Indices Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIndicesEventsGroup ==
    << [ value |-> [ eventTypeIndices |-> Placed(1, 1),
                     eventTime        |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Indices Events Group writes every byte where the model places it, and reads it from there *)
LayoutIndicesEventsGroup ==
    \A at \in DOMAIN LaidIndicesEventsGroup :
        LET laid == LaidIndicesEventsGroup[at]
            read == DecodeIndicesEventsGroup(laid.sent)
        IN  /\ EncodeIndicesEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Indices Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIndicesEventsGroups ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     indicesEventsGroup |-> <<LaidIndicesEventsGroup[1].value, LaidIndicesEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2, 0>> \o LaidIndicesEventsGroup[1].sent \o LaidIndicesEventsGroup[1].sent ] >>

(* Indices Events Groups writes every byte where the model places it, and reads it from there *)
LayoutIndicesEventsGroups ==
    \A at \in DOMAIN LaidIndicesEventsGroups :
        LET laid == LaidIndicesEventsGroups[at]
            read == DecodeIndicesEventsGroups(laid.sent)
        IN  /\ EncodeIndicesEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Instrument Definition Indices laid out: what each field holds, and the bytes the model sends it as *)
LaidMdInstrumentDefinitionIndices ==
    << [ value |-> [ symbol               |-> Placed(1, 50),
                     product              |-> Placed(51, 1),
                     securityExchange     |-> Placed(52, 4),
                     currency             |-> Placed(56, 3),
                     securityUpdateAction |-> Placed(59, 1),
                     mdFeedType           |-> Placed(60, 2),
                     applId               |-> Placed(62, 2),
                     instAttribGroups     |-> LaidInstAttribGroups[1].value,
                     indicesEventsGroups  |-> LaidIndicesEventsGroups[1].value ],
         sent  |-> Placed(1, 63) \o LaidInstAttribGroups[1].sent \o LaidIndicesEventsGroups[1].sent ] >>

(* Md Instrument Definition Indices writes every byte where the model places it, and reads it from there *)
LayoutMdInstrumentDefinitionIndices ==
    \A at \in DOMAIN LaidMdInstrumentDefinitionIndices :
        LET laid == LaidMdInstrumentDefinitionIndices[at]
            read == DecodeMdInstrumentDefinitionIndices(laid.sent)
        IN  /\ EncodeMdInstrumentDefinitionIndices(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Px Decimal laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntryPxDecimal ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Md Entry Px Decimal writes every byte where the model places it, and reads it from there *)
LayoutMdEntryPxDecimal ==
    \A at \in DOMAIN LaidMdEntryPxDecimal :
        LET laid == LaidMdEntryPxDecimal[at]
            read == DecodeMdEntryPxDecimal(laid.sent)
        IN  /\ EncodeMdEntryPxDecimal(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Yield laid out: what each field holds, and the bytes the model sends it as *)
LaidYield ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Yield writes every byte where the model places it, and reads it from there *)
LayoutYield ==
    \A at \in DOMAIN LaidYield :
        LET laid == LaidYield[at]
            read == DecodeYield(laid.sent)
        IN  /\ EncodeYield(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Net Chg Prev Day laid out: what each field holds, and the bytes the model sends it as *)
LaidNetChgPrevDay ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Net Chg Prev Day writes every byte where the model places it, and reads it from there *)
LayoutNetChgPrevDay ==
    \A at \in DOMAIN LaidNetChgPrevDay :
        LET laid == LaidNetChgPrevDay[at]
            read == DecodeNetChgPrevDay(laid.sent)
        IN  /\ EncodeNetChgPrevDay(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Net Pct Chg laid out: what each field holds, and the bytes the model sends it as *)
LaidNetPctChg ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Net Pct Chg writes every byte where the model places it, and reads it from there *)
LayoutNetPctChg ==
    \A at \in DOMAIN LaidNetPctChg :
        LET laid == LaidNetPctChg[at]
            read == DecodeNetPctChg(laid.sent)
        IN  /\ EncodeNetPctChg(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Percent Trading laid out: what each field holds, and the bytes the model sends it as *)
LaidPercentTrading ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Percent Trading writes every byte where the model places it, and reads it from there *)
LayoutPercentTrading ==
    \A at \in DOMAIN LaidPercentTrading :
        LET laid == LaidPercentTrading[at]
            read == DecodePercentTrading(laid.sent)
        IN  /\ EncodePercentTrading(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Indices Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshIndicesGroup ==
    << [ value |-> [ mdEntryTypeIndices        |-> Placed(1, 1),
                     rptSeq                    |-> Placed(2, 4),
                     mdEntryPxDecimal          |-> LaidMdEntryPxDecimal[1].value,
                     mdEntrySizeOptional       |-> Placed(15, 8),
                     symbol                    |-> Placed(23, 50),
                     indicesOpenCloseSettlFlag |-> Placed(73, 1),
                     yieldType                 |-> Placed(74, 8),
                     yield                     |-> LaidYield[1].value,
                     netChgPrevDay             |-> LaidNetChgPrevDay[1].value,
                     netPctChg                 |-> LaidNetPctChg[1].value,
                     percentTrading            |-> LaidPercentTrading[1].value,
                     mdEntryCode               |-> Placed(118, 1),
                     mdEntryDate               |-> Placed(119, 4),
                     mdEntryTime               |-> Placed(123, 4),
                     referenceId50             |-> Placed(127, 50) ],
         sent  |-> Placed(1, 5) \o LaidMdEntryPxDecimal[1].sent \o Placed(15, 67) \o LaidYield[1].sent \o LaidNetChgPrevDay[1].sent \o LaidNetPctChg[1].sent \o LaidPercentTrading[1].sent \o Placed(118, 59) ] >>

(* Incremental Refresh Indices Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshIndicesGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshIndicesGroup :
        LET laid == LaidIncrementalRefreshIndicesGroup[at]
            read == DecodeIncrementalRefreshIndicesGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshIndicesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Indices Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshIndicesGroups ==
    << [ value |-> [ blockLength                    |-> Placed(1, 2),
                     incrementalRefreshIndicesGroup |-> <<LaidIncrementalRefreshIndicesGroup[1].value, LaidIncrementalRefreshIndicesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshIndicesGroup[1].sent \o LaidIncrementalRefreshIndicesGroup[1].sent ] >>

(* Incremental Refresh Indices Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshIndicesGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshIndicesGroups :
        LET laid == LaidIncrementalRefreshIndicesGroups[at]
            read == DecodeIncrementalRefreshIndicesGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshIndicesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Indices laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshIndices ==
    << [ value |-> [ transactTime                    |-> Placed(1, 8),
                     mdFeedType                      |-> Placed(9, 2),
                     matchEventIndicator             |-> Placed(11, 1),
                     batchTotalMessagesOptional      |-> Placed(12, 2),
                     incrementalRefreshIndicesGroups |-> LaidIncrementalRefreshIndicesGroups[1].value ],
         sent  |-> Placed(1, 13) \o LaidIncrementalRefreshIndicesGroups[1].sent ] >>

(* Md Incremental Refresh Indices writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshIndices ==
    \A at \in DOMAIN LaidMdIncrementalRefreshIndices :
        LET laid == LaidMdIncrementalRefreshIndices[at]
            read == DecodeMdIncrementalRefreshIndices(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshIndices(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Size laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntrySize ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Md Entry Size writes every byte where the model places it, and reads it from there *)
LayoutMdEntrySize ==
    \A at \in DOMAIN LaidMdEntrySize :
        LET laid == LaidMdEntrySize[at]
            read == DecodeMdEntrySize(laid.sent)
        IN  /\ EncodeMdEntrySize(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear2 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear2 ==
    \A at \in DOMAIN LaidMaturityMonthYear2 :
        LET laid == LaidMaturityMonthYear2[at]
            read == DecodeMaturityMonthYear2(laid.sent)
        IN  /\ EncodeMaturityMonthYear2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingMaturityMonthYear2 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Underlying Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingMaturityMonthYear2 ==
    \A at \in DOMAIN LaidUnderlyingMaturityMonthYear2 :
        LET laid == LaidUnderlyingMaturityMonthYear2[at]
            read == DecodeUnderlyingMaturityMonthYear2(laid.sent)
        IN  /\ EncodeUnderlyingMaturityMonthYear2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroup2 ==
    << [ value |-> [ underlyingSymbol            |-> Placed(1, 50),
                     underlyingMaturityMonthYear |-> LaidUnderlyingMaturityMonthYear2[1].value,
                     underlyingSecurityType      |-> Placed(56, 9),
                     underlyingSecurityExchange  |-> Placed(65, 4) ],
         sent  |-> Placed(1, 50) \o LaidUnderlyingMaturityMonthYear2[1].sent \o Placed(56, 13) ] >>

(* Block Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroup2 ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroup2 :
        LET laid == LaidBlockUnderlyingsGroup2[at]
            read == DecodeBlockUnderlyingsGroup2(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroups2 ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     blockUnderlyingsGroup |-> <<LaidBlockUnderlyingsGroup2[1].value, LaidBlockUnderlyingsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidBlockUnderlyingsGroup2[1].sent \o LaidBlockUnderlyingsGroup2[1].sent ] >>

(* Block Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroups2 ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroups2 :
        LET laid == LaidBlockUnderlyingsGroups2[at]
            read == DecodeBlockUnderlyingsGroups2(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Party Ids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksPartyIdsGroup2 ==
    << [ value |-> [ partyId   |-> Placed(1, 50),
                     partyRole |-> Placed(51, 2) ],
         sent  |-> Placed(1, 52) ] >>

(* Trade Blocks Party Ids Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksPartyIdsGroup2 ==
    \A at \in DOMAIN LaidTradeBlocksPartyIdsGroup2 :
        LET laid == LaidTradeBlocksPartyIdsGroup2[at]
            read == DecodeTradeBlocksPartyIdsGroup2(laid.sent)
        IN  /\ EncodeTradeBlocksPartyIdsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Party Ids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksPartyIdsGroups2 ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     tradeBlocksPartyIdsGroup |-> <<LaidTradeBlocksPartyIdsGroup2[1].value, LaidTradeBlocksPartyIdsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksPartyIdsGroup2[1].sent \o LaidTradeBlocksPartyIdsGroup2[1].sent ] >>

(* Trade Blocks Party Ids Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksPartyIdsGroups2 ==
    \A at \in DOMAIN LaidTradeBlocksPartyIdsGroups2 :
        LET laid == LaidTradeBlocksPartyIdsGroups2[at]
            read == DecodeTradeBlocksPartyIdsGroups2(laid.sent)
        IN  /\ EncodeTradeBlocksPartyIdsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidLegMaturityMonthYear2 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Leg Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutLegMaturityMonthYear2 ==
    \A at \in DOMAIN LaidLegMaturityMonthYear2 :
        LET laid == LaidLegMaturityMonthYear2[at]
            read == DecodeLegMaturityMonthYear2(laid.sent)
        IN  /\ EncodeLegMaturityMonthYear2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Original Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksOriginalLegsGroup2 ==
    << [ value |-> [ legSymbol                |-> Placed(1, 50),
                     legSecurityId            |-> Placed(51, 8),
                     legSecurityGroup         |-> Placed(59, 12),
                     legId                    |-> Placed(71, 17),
                     legSecurityType          |-> Placed(88, 9),
                     legMaturityMonthYear     |-> LaidLegMaturityMonthYear2[1].value,
                     legMaturityDate          |-> Placed(102, 2),
                     legStrikePrice           |-> Placed(104, 8),
                     legUnitOfMeasure         |-> Placed(112, 5),
                     legUnitOfMeasureQty      |-> Placed(117, 8),
                     legSecurityExchange      |-> Placed(125, 4),
                     legRatioQty              |-> Placed(129, 2),
                     legSide                  |-> Placed(131, 1),
                     legPutOrCall             |-> Placed(132, 1),
                     legUnitOfMeasureCurrency |-> Placed(133, 3) ],
         sent  |-> Placed(1, 96) \o LaidLegMaturityMonthYear2[1].sent \o Placed(102, 34) ] >>

(* Trade Blocks Original Legs Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksOriginalLegsGroup2 ==
    \A at \in DOMAIN LaidTradeBlocksOriginalLegsGroup2 :
        LET laid == LaidTradeBlocksOriginalLegsGroup2[at]
            read == DecodeTradeBlocksOriginalLegsGroup2(laid.sent)
        IN  /\ EncodeTradeBlocksOriginalLegsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Original Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksOriginalLegsGroups2 ==
    << [ value |-> [ blockLength                  |-> Placed(1, 2),
                     tradeBlocksOriginalLegsGroup |-> <<LaidTradeBlocksOriginalLegsGroup2[1].value, LaidTradeBlocksOriginalLegsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksOriginalLegsGroup2[1].sent \o LaidTradeBlocksOriginalLegsGroup2[1].sent ] >>

(* Trade Blocks Original Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksOriginalLegsGroups2 ==
    \A at \in DOMAIN LaidTradeBlocksOriginalLegsGroups2 :
        LET laid == LaidTradeBlocksOriginalLegsGroups2[at]
            read == DecodeTradeBlocksOriginalLegsGroups2(laid.sent)
        IN  /\ EncodeTradeBlocksOriginalLegsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Legacy Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksLegacyGroup ==
    LET first ==
            [ mdUpdateAction                |-> Placed(1, 1),
              securityId                    |-> Placed(2, 8),
              rptSeq                        |-> Placed(10, 4),
              mdEntryPxOptional             |-> Placed(14, 8),
              mdEntrySize                   |-> LaidMdEntrySize[1].value,
              numberOfOrders                |-> Placed(31, 4),
              tradeId                       |-> Placed(35, 4),
              aggressorSide                 |-> Placed(39, 1),
              symbol                        |-> Placed(40, 50),
              securityGroup12               |-> Placed(90, 12),
              securityType                  |-> Placed(102, 9),
              securitySubType               |-> Placed(111, 2),
              maturityMonthYear             |-> LaidMaturityMonthYear2[1].value,
              securityExchange4             |-> Placed(118, 4),
              maturityDate                  |-> Placed(122, 2),
              unitOfMeasure                 |-> Placed(124, 5),
              unitOfMeasureCurrency3        |-> Placed(129, 3),
              unitOfMeasureQtyOptional      |-> Placed(132, 8),
              couponRate                    |-> Placed(140, 4),
              priceType                     |-> Placed(144, 2),
              trdType                       |-> Placed(146, 1),
              mdEntryId                     |-> Placed(147, 26),
              putOrCall                     |-> Placed(173, 1),
              strikePrice                   |-> Placed(174, 8),
              restructuringType             |-> Placed(182, 2),
              seniority                     |-> Placed(184, 2),
              referenceId100                |-> Placed(186, 100),
              strategyLinkId                |-> Placed(286, 26),
              legRefId                      |-> Placed(312, 17),
              blockUnderlyingsGroups        |-> LaidBlockUnderlyingsGroups2[1].value,
              tradeBlocksPartyIdsGroups     |-> LaidTradeBlocksPartyIdsGroups2[1].value,
              tradeBlocksOriginalLegsGroups |-> LaidTradeBlocksOriginalLegsGroups2[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 21) \o LaidMdEntrySize[1].sent \o Placed(31, 82) \o LaidMaturityMonthYear2[1].sent \o Placed(118, 211) \o LaidBlockUnderlyingsGroups2[1].sent \o LaidTradeBlocksPartyIdsGroups2[1].sent \o LaidTradeBlocksOriginalLegsGroups2[1].sent ],
       [ value |-> [first EXCEPT !.mdUpdateAction = Paged(1, 1), !.securityId = Paged(2, 8), !.rptSeq = Paged(10, 4), !.mdEntryPxOptional = Paged(14, 8), !.numberOfOrders = Paged(31, 4), !.tradeId = Paged(35, 4), !.aggressorSide = Paged(39, 1), !.symbol = Paged(40, 50), !.securityGroup12 = Paged(90, 12), !.securityType = Paged(102, 9), !.securitySubType = Paged(111, 2), !.securityExchange4 = Paged(118, 4), !.maturityDate = Paged(122, 2), !.unitOfMeasure = Paged(124, 5), !.unitOfMeasureCurrency3 = Paged(129, 3), !.unitOfMeasureQtyOptional = Paged(132, 8), !.couponRate = Paged(140, 4), !.priceType = Paged(144, 2), !.trdType = Paged(146, 1), !.mdEntryId = Paged(147, 26), !.putOrCall = Paged(173, 1), !.strikePrice = Paged(174, 8), !.restructuringType = Paged(182, 2), !.seniority = Paged(184, 2), !.referenceId100 = Paged(186, 100), !.strategyLinkId = Paged(286, 26), !.legRefId = Paged(312, 17)],
         sent  |-> Paged(1, 21) \o LaidMdEntrySize[1].sent \o Paged(31, 82) \o LaidMaturityMonthYear2[1].sent \o Paged(118, 211) \o LaidBlockUnderlyingsGroups2[1].sent \o LaidTradeBlocksPartyIdsGroups2[1].sent \o LaidTradeBlocksOriginalLegsGroups2[1].sent ] >>

(* Trade Blocks Legacy Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksLegacyGroup ==
    \A at \in DOMAIN LaidTradeBlocksLegacyGroup :
        LET laid == LaidTradeBlocksLegacyGroup[at]
            read == DecodeTradeBlocksLegacyGroup(laid.sent)
        IN  /\ EncodeTradeBlocksLegacyGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Legacy Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksLegacyGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     tradeBlocksLegacyGroup |-> <<LaidTradeBlocksLegacyGroup[1].value, LaidTradeBlocksLegacyGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksLegacyGroup[1].sent \o LaidTradeBlocksLegacyGroup[1].sent ] >>

(* Trade Blocks Legacy Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksLegacyGroups ==
    \A at \in DOMAIN LaidTradeBlocksLegacyGroups :
        LET laid == LaidTradeBlocksLegacyGroups[at]
            read == DecodeTradeBlocksLegacyGroups(laid.sent)
        IN  /\ EncodeTradeBlocksLegacyGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Trade Blocks Legacy laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshTradeBlocksLegacy ==
    << [ value |-> [ transactTimeOptional    |-> Placed(1, 8),
                     matchEventIndicator     |-> Placed(9, 1),
                     batchTotalMessages      |-> Placed(10, 2),
                     tradeDate               |-> Placed(12, 2),
                     tradeBlocksLegacyGroups |-> LaidTradeBlocksLegacyGroups[1].value ],
         sent  |-> Placed(1, 13) \o LaidTradeBlocksLegacyGroups[1].sent ] >>

(* Md Incremental Refresh Trade Blocks Legacy writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshTradeBlocksLegacy ==
    \A at \in DOMAIN LaidMdIncrementalRefreshTradeBlocksLegacy :
        LET laid == LaidMdIncrementalRefreshTradeBlocksLegacy[at]
            read == DecodeMdIncrementalRefreshTradeBlocksLegacy(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshTradeBlocksLegacy(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Px Decimal laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntryPxDecimal2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Md Entry Px Decimal writes every byte where the model places it, and reads it from there *)
LayoutMdEntryPxDecimal2 ==
    \A at \in DOMAIN LaidMdEntryPxDecimal2 :
        LET laid == LaidMdEntryPxDecimal2[at]
            read == DecodeMdEntryPxDecimal2(laid.sent)
        IN  /\ EncodeMdEntryPxDecimal2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cal Fut Px laid out: what each field holds, and the bytes the model sends it as *)
LaidCalFutPx ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Cal Fut Px writes every byte where the model places it, and reads it from there *)
LayoutCalFutPx ==
    \A at \in DOMAIN LaidCalFutPx :
        LET laid == LaidCalFutPx[at]
            read == DecodeCalFutPx(laid.sent)
        IN  /\ EncodeCalFutPx(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisSecurityAltIdGroup ==
    << [ value |-> [ securityAltId       |-> Placed(1, 26),
                     securityAltIdSource |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Eris Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutErisSecurityAltIdGroup ==
    \A at \in DOMAIN LaidErisSecurityAltIdGroup :
        LET laid == LaidErisSecurityAltIdGroup[at]
            read == DecodeErisSecurityAltIdGroup(laid.sent)
        IN  /\ EncodeErisSecurityAltIdGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisSecurityAltIdGroups ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     erisSecurityAltIdGroup |-> <<LaidErisSecurityAltIdGroup[1].value, LaidErisSecurityAltIdGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisSecurityAltIdGroup[1].sent \o LaidErisSecurityAltIdGroup[1].sent ] >>

(* Eris Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutErisSecurityAltIdGroups ==
    \A at \in DOMAIN LaidErisSecurityAltIdGroups :
        LET laid == LaidErisSecurityAltIdGroups[at]
            read == DecodeErisSecurityAltIdGroups(laid.sent)
        IN  /\ EncodeErisSecurityAltIdGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Eris Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshErisEventsGroup ==
    << [ value |-> [ eventType         |-> Placed(1, 1),
                     eventTimeOptional |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Incremental Refresh Eris Events Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshErisEventsGroup ==
    \A at \in DOMAIN LaidIncrementalRefreshErisEventsGroup :
        LET laid == LaidIncrementalRefreshErisEventsGroup[at]
            read == DecodeIncrementalRefreshErisEventsGroup(laid.sent)
        IN  /\ EncodeIncrementalRefreshErisEventsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Eris Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshErisEventsGroups ==
    << [ value |-> [ blockLength                       |-> Placed(1, 2),
                     incrementalRefreshErisEventsGroup |-> <<LaidIncrementalRefreshErisEventsGroup[1].value, LaidIncrementalRefreshErisEventsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshErisEventsGroup[1].sent \o LaidIncrementalRefreshErisEventsGroup[1].sent ] >>

(* Incremental Refresh Eris Events Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshErisEventsGroups ==
    \A at \in DOMAIN LaidIncrementalRefreshErisEventsGroups :
        LET laid == LaidIncrementalRefreshErisEventsGroups[at]
            read == DecodeIncrementalRefreshErisEventsGroups(laid.sent)
        IN  /\ EncodeIncrementalRefreshErisEventsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Original Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisOriginalGroup ==
    << [ value |-> [ mdUpdateActionChar                 |-> Placed(1, 1),
                     mdEntryType                        |-> Placed(2, 1),
                     rptSeq                             |-> Placed(3, 4),
                     mdEntryPxDecimal                   |-> LaidMdEntryPxDecimal2[1].value,
                     mdEntrySizeOptional                |-> Placed(16, 8),
                     calFutPx                           |-> LaidCalFutPx[1].value,
                     mdEntryPositionNo                  |-> Placed(33, 4),
                     numberOfOrders                     |-> Placed(37, 4),
                     tradeId                            |-> Placed(41, 4),
                     aggressorSide                      |-> Placed(45, 1),
                     symbol                             |-> Placed(46, 50),
                     securityGroup26                    |-> Placed(96, 26),
                     securityType                       |-> Placed(122, 9),
                     securityExchange                   |-> Placed(131, 4),
                     productOptional                    |-> Placed(135, 1),
                     maturityDate                       |-> Placed(136, 2),
                     referenceId50                      |-> Placed(138, 50),
                     erisSecurityAltIdGroups            |-> LaidErisSecurityAltIdGroups[1].value,
                     incrementalRefreshErisEventsGroups |-> LaidIncrementalRefreshErisEventsGroups[1].value ],
         sent  |-> Placed(1, 6) \o LaidMdEntryPxDecimal2[1].sent \o Placed(16, 8) \o LaidCalFutPx[1].sent \o Placed(33, 155) \o LaidErisSecurityAltIdGroups[1].sent \o LaidIncrementalRefreshErisEventsGroups[1].sent ] >>

(* Eris Original Group writes every byte where the model places it, and reads it from there *)
LayoutErisOriginalGroup ==
    \A at \in DOMAIN LaidErisOriginalGroup :
        LET laid == LaidErisOriginalGroup[at]
            read == DecodeErisOriginalGroup(laid.sent)
        IN  /\ EncodeErisOriginalGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Original Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisOriginalGroups ==
    << [ value |-> [ blockLength       |-> Placed(1, 2),
                     erisOriginalGroup |-> <<LaidErisOriginalGroup[1].value, LaidErisOriginalGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisOriginalGroup[1].sent \o LaidErisOriginalGroup[1].sent ] >>

(* Eris Original Groups writes every byte where the model places it, and reads it from there *)
LayoutErisOriginalGroups ==
    \A at \in DOMAIN LaidErisOriginalGroups :
        LET laid == LaidErisOriginalGroups[at]
            read == DecodeErisOriginalGroups(laid.sent)
        IN  /\ EncodeErisOriginalGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Eris Original laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshErisOriginal ==
    << [ value |-> [ transactTime               |-> Placed(1, 8),
                     matchEventIndicator        |-> Placed(9, 1),
                     batchTotalMessagesOptional |-> Placed(10, 2),
                     erisOriginalGroups         |-> LaidErisOriginalGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidErisOriginalGroups[1].sent ] >>

(* Md Incremental Refresh Eris Original writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshErisOriginal ==
    \A at \in DOMAIN LaidMdIncrementalRefreshErisOriginal :
        LET laid == LaidMdIncrementalRefreshErisOriginal[at]
            read == DecodeMdIncrementalRefreshErisOriginal(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshErisOriginal(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Px Decimal laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntryPxDecimal3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Md Entry Px Decimal writes every byte where the model places it, and reads it from there *)
LayoutMdEntryPxDecimal3 ==
    \A at \in DOMAIN LaidMdEntryPxDecimal3 :
        LET laid == LaidMdEntryPxDecimal3[at]
            read == DecodeMdEntryPxDecimal3(laid.sent)
        IN  /\ EncodeMdEntryPxDecimal3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Cal Fut Px laid out: what each field holds, and the bytes the model sends it as *)
LaidCalFutPx2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Cal Fut Px writes every byte where the model places it, and reads it from there *)
LayoutCalFutPx2 ==
    \A at \in DOMAIN LaidCalFutPx2 :
        LET laid == LaidCalFutPx2[at]
            read == DecodeCalFutPx2(laid.sent)
        IN  /\ EncodeCalFutPx2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisSecurityAltIdGroup2 ==
    << [ value |-> [ securityAltId       |-> Placed(1, 26),
                     securityAltIdSource |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Eris Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutErisSecurityAltIdGroup2 ==
    \A at \in DOMAIN LaidErisSecurityAltIdGroup2 :
        LET laid == LaidErisSecurityAltIdGroup2[at]
            read == DecodeErisSecurityAltIdGroup2(laid.sent)
        IN  /\ EncodeErisSecurityAltIdGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisSecurityAltIdGroups2 ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     erisSecurityAltIdGroup |-> <<LaidErisSecurityAltIdGroup2[1].value, LaidErisSecurityAltIdGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisSecurityAltIdGroup2[1].sent \o LaidErisSecurityAltIdGroup2[1].sent ] >>

(* Eris Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutErisSecurityAltIdGroups2 ==
    \A at \in DOMAIN LaidErisSecurityAltIdGroups2 :
        LET laid == LaidErisSecurityAltIdGroups2[at]
            read == DecodeErisSecurityAltIdGroups2(laid.sent)
        IN  /\ EncodeErisSecurityAltIdGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Eris Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshErisEventsGroup2 ==
    << [ value |-> [ eventType         |-> Placed(1, 1),
                     eventTimeOptional |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Incremental Refresh Eris Events Group writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshErisEventsGroup2 ==
    \A at \in DOMAIN LaidIncrementalRefreshErisEventsGroup2 :
        LET laid == LaidIncrementalRefreshErisEventsGroup2[at]
            read == DecodeIncrementalRefreshErisEventsGroup2(laid.sent)
        IN  /\ EncodeIncrementalRefreshErisEventsGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Incremental Refresh Eris Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidIncrementalRefreshErisEventsGroups2 ==
    << [ value |-> [ blockLength                       |-> Placed(1, 2),
                     incrementalRefreshErisEventsGroup |-> <<LaidIncrementalRefreshErisEventsGroup2[1].value, LaidIncrementalRefreshErisEventsGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidIncrementalRefreshErisEventsGroup2[1].sent \o LaidIncrementalRefreshErisEventsGroup2[1].sent ] >>

(* Incremental Refresh Eris Events Groups writes every byte where the model places it, and reads it from there *)
LayoutIncrementalRefreshErisEventsGroups2 ==
    \A at \in DOMAIN LaidIncrementalRefreshErisEventsGroups2 :
        LET laid == LaidIncrementalRefreshErisEventsGroups2[at]
            read == DecodeIncrementalRefreshErisEventsGroups2(laid.sent)
        IN  /\ EncodeIncrementalRefreshErisEventsGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisGroup ==
    << [ value |-> [ mdUpdateActionChar                 |-> Placed(1, 1),
                     mdEntryType                        |-> Placed(2, 1),
                     rptSeq                             |-> Placed(3, 4),
                     mdEntryPxDecimal                   |-> LaidMdEntryPxDecimal3[1].value,
                     mdEntrySizeOptional                |-> Placed(16, 8),
                     calFutPx                           |-> LaidCalFutPx2[1].value,
                     mdEntryPositionNo                  |-> Placed(33, 4),
                     numberOfOrders                     |-> Placed(37, 4),
                     tradeId                            |-> Placed(41, 4),
                     aggressorSide                      |-> Placed(45, 1),
                     symbol                             |-> Placed(46, 50),
                     securityGroup26                    |-> Placed(96, 26),
                     securityType                       |-> Placed(122, 9),
                     securityExchange                   |-> Placed(131, 4),
                     productOptional                    |-> Placed(135, 1),
                     maturityDate                       |-> Placed(136, 2),
                     referenceId50                      |-> Placed(138, 50),
                     mdQuoteType                        |-> Placed(188, 1),
                     erisSecurityAltIdGroups            |-> LaidErisSecurityAltIdGroups2[1].value,
                     incrementalRefreshErisEventsGroups |-> LaidIncrementalRefreshErisEventsGroups2[1].value ],
         sent  |-> Placed(1, 6) \o LaidMdEntryPxDecimal3[1].sent \o Placed(16, 8) \o LaidCalFutPx2[1].sent \o Placed(33, 156) \o LaidErisSecurityAltIdGroups2[1].sent \o LaidIncrementalRefreshErisEventsGroups2[1].sent ] >>

(* Eris Group writes every byte where the model places it, and reads it from there *)
LayoutErisGroup ==
    \A at \in DOMAIN LaidErisGroup :
        LET laid == LaidErisGroup[at]
            read == DecodeErisGroup(laid.sent)
        IN  /\ EncodeErisGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     erisGroup   |-> <<LaidErisGroup[1].value, LaidErisGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisGroup[1].sent \o LaidErisGroup[1].sent ] >>

(* Eris Groups writes every byte where the model places it, and reads it from there *)
LayoutErisGroups ==
    \A at \in DOMAIN LaidErisGroups :
        LET laid == LaidErisGroups[at]
            read == DecodeErisGroups(laid.sent)
        IN  /\ EncodeErisGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Eris laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshEris ==
    << [ value |-> [ transactTime               |-> Placed(1, 8),
                     matchEventIndicator        |-> Placed(9, 1),
                     batchTotalMessagesOptional |-> Placed(10, 2),
                     erisGroups                 |-> LaidErisGroups[1].value ],
         sent  |-> Placed(1, 11) \o LaidErisGroups[1].sent ] >>

(* Md Incremental Refresh Eris writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshEris ==
    \A at \in DOMAIN LaidMdIncrementalRefreshEris :
        LET laid == LaidMdIncrementalRefreshEris[at]
            read == DecodeMdIncrementalRefreshEris(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshEris(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Size laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntrySize2 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Md Entry Size writes every byte where the model places it, and reads it from there *)
LayoutMdEntrySize2 ==
    \A at \in DOMAIN LaidMdEntrySize2 :
        LET laid == LaidMdEntrySize2[at]
            read == DecodeMdEntrySize2(laid.sent)
        IN  /\ EncodeMdEntrySize2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear3 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear3 ==
    \A at \in DOMAIN LaidMaturityMonthYear3 :
        LET laid == LaidMaturityMonthYear3[at]
            read == DecodeMaturityMonthYear3(laid.sent)
        IN  /\ EncodeMaturityMonthYear3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strike Price Decimal laid out: what each field holds, and the bytes the model sends it as *)
LaidStrikePriceDecimal ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Strike Price Decimal writes every byte where the model places it, and reads it from there *)
LayoutStrikePriceDecimal ==
    \A at \in DOMAIN LaidStrikePriceDecimal :
        LET laid == LaidStrikePriceDecimal[at]
            read == DecodeStrikePriceDecimal(laid.sent)
        IN  /\ EncodeStrikePriceDecimal(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Of Measure Qty Decimal laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitOfMeasureQtyDecimal ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Unit Of Measure Qty Decimal writes every byte where the model places it, and reads it from there *)
LayoutUnitOfMeasureQtyDecimal ==
    \A at \in DOMAIN LaidUnitOfMeasureQtyDecimal :
        LET laid == LaidUnitOfMeasureQtyDecimal[at]
            read == DecodeUnitOfMeasureQtyDecimal(laid.sent)
        IN  /\ EncodeUnitOfMeasureQtyDecimal(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingMaturityMonthYear3 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Underlying Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingMaturityMonthYear3 ==
    \A at \in DOMAIN LaidUnderlyingMaturityMonthYear3 :
        LET laid == LaidUnderlyingMaturityMonthYear3[at]
            read == DecodeUnderlyingMaturityMonthYear3(laid.sent)
        IN  /\ EncodeUnderlyingMaturityMonthYear3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroup3 ==
    << [ value |-> [ underlyingSymbol            |-> Placed(1, 50),
                     underlyingMaturityMonthYear |-> LaidUnderlyingMaturityMonthYear3[1].value,
                     underlyingSecurityType      |-> Placed(56, 9),
                     underlyingSecurityExchange  |-> Placed(65, 4) ],
         sent  |-> Placed(1, 50) \o LaidUnderlyingMaturityMonthYear3[1].sent \o Placed(56, 13) ] >>

(* Block Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroup3 ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroup3 :
        LET laid == LaidBlockUnderlyingsGroup3[at]
            read == DecodeBlockUnderlyingsGroup3(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroups3 ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     blockUnderlyingsGroup |-> <<LaidBlockUnderlyingsGroup3[1].value, LaidBlockUnderlyingsGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidBlockUnderlyingsGroup3[1].sent \o LaidBlockUnderlyingsGroup3[1].sent ] >>

(* Block Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroups3 ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroups3 :
        LET laid == LaidBlockUnderlyingsGroups3[at]
            read == DecodeBlockUnderlyingsGroups3(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcSecurityAltIdGroup ==
    << [ value |-> [ securityAltId50     |-> Placed(1, 50),
                     securityAltIdSource |-> Placed(51, 1) ],
         sent  |-> Placed(1, 51) ] >>

(* Otc Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutOtcSecurityAltIdGroup ==
    \A at \in DOMAIN LaidOtcSecurityAltIdGroup :
        LET laid == LaidOtcSecurityAltIdGroup[at]
            read == DecodeOtcSecurityAltIdGroup(laid.sent)
        IN  /\ EncodeOtcSecurityAltIdGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcSecurityAltIdGroups ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     otcSecurityAltIdGroup |-> <<LaidOtcSecurityAltIdGroup[1].value, LaidOtcSecurityAltIdGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOtcSecurityAltIdGroup[1].sent \o LaidOtcSecurityAltIdGroup[1].sent ] >>

(* Otc Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutOtcSecurityAltIdGroups ==
    \A at \in DOMAIN LaidOtcSecurityAltIdGroups :
        LET laid == LaidOtcSecurityAltIdGroups[at]
            read == DecodeOtcSecurityAltIdGroups(laid.sent)
        IN  /\ EncodeOtcSecurityAltIdGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Original Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcOriginalGroup ==
    LET first ==
            [ mdEntryType                   |-> Placed(1, 1),
              rptSeq                        |-> Placed(2, 4),
              mdEntryPxOptional             |-> Placed(6, 8),
              mdEntrySize                   |-> LaidMdEntrySize2[1].value,
              symbol                        |-> Placed(23, 50),
              securityGroup12               |-> Placed(73, 12),
              securityType                  |-> Placed(85, 9),
              maturityMonthYear             |-> LaidMaturityMonthYear3[1].value,
              securityExchange              |-> Placed(99, 4),
              productOptional               |-> Placed(103, 1),
              maturityDate                  |-> Placed(104, 2),
              couponRate                    |-> Placed(106, 4),
              restructuringType             |-> Placed(110, 2),
              seniority                     |-> Placed(112, 2),
              notionalPercentageOutstanding |-> Placed(114, 4),
              putOrCall                     |-> Placed(118, 1),
              strikePriceDecimal            |-> LaidStrikePriceDecimal[1].value,
              unitOfMeasure                 |-> Placed(128, 5),
              unitOfMeasureCurrency         |-> Placed(133, 3),
              unitOfMeasureQtyDecimal       |-> LaidUnitOfMeasureQtyDecimal[1].value,
              mdEntryDate                   |-> Placed(145, 4),
              openCloseSettlFlag            |-> Placed(149, 1),
              priceType                     |-> Placed(150, 2),
              settlDate                     |-> Placed(152, 2),
              quoteCondition                |-> Placed(154, 1),
              marketSector                  |-> Placed(155, 26),
              sectorGroup                   |-> Placed(181, 2),
              sectorSubGroup                |-> Placed(183, 26),
              productComplex                |-> Placed(209, 26),
              securitySubType               |-> Placed(235, 2),
              volType                       |-> Placed(237, 2),
              referenceId100                |-> Placed(239, 100),
              blockUnderlyingsGroups        |-> LaidBlockUnderlyingsGroups3[1].value,
              otcSecurityAltIdGroups        |-> LaidOtcSecurityAltIdGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 13) \o LaidMdEntrySize2[1].sent \o Placed(23, 71) \o LaidMaturityMonthYear3[1].sent \o Placed(99, 20) \o LaidStrikePriceDecimal[1].sent \o Placed(128, 8) \o LaidUnitOfMeasureQtyDecimal[1].sent \o Placed(145, 194) \o LaidBlockUnderlyingsGroups3[1].sent \o LaidOtcSecurityAltIdGroups[1].sent ],
       [ value |-> [first EXCEPT !.mdEntryType = Paged(1, 1), !.rptSeq = Paged(2, 4), !.mdEntryPxOptional = Paged(6, 8), !.symbol = Paged(23, 50), !.securityGroup12 = Paged(73, 12), !.securityType = Paged(85, 9), !.securityExchange = Paged(99, 4), !.productOptional = Paged(103, 1), !.maturityDate = Paged(104, 2), !.couponRate = Paged(106, 4), !.restructuringType = Paged(110, 2), !.seniority = Paged(112, 2), !.notionalPercentageOutstanding = Paged(114, 4), !.putOrCall = Paged(118, 1), !.unitOfMeasure = Paged(128, 5), !.unitOfMeasureCurrency = Paged(133, 3), !.mdEntryDate = Paged(145, 4), !.openCloseSettlFlag = Paged(149, 1), !.priceType = Paged(150, 2), !.settlDate = Paged(152, 2), !.quoteCondition = Paged(154, 1), !.marketSector = Paged(155, 26), !.sectorGroup = Paged(181, 2), !.sectorSubGroup = Paged(183, 26), !.productComplex = Paged(209, 26), !.securitySubType = Paged(235, 2), !.volType = Paged(237, 2), !.referenceId100 = Paged(239, 100)],
         sent  |-> Paged(1, 13) \o LaidMdEntrySize2[1].sent \o Paged(23, 71) \o LaidMaturityMonthYear3[1].sent \o Paged(99, 20) \o LaidStrikePriceDecimal[1].sent \o Paged(128, 8) \o LaidUnitOfMeasureQtyDecimal[1].sent \o Paged(145, 194) \o LaidBlockUnderlyingsGroups3[1].sent \o LaidOtcSecurityAltIdGroups[1].sent ] >>

(* Otc Original Group writes every byte where the model places it, and reads it from there *)
LayoutOtcOriginalGroup ==
    \A at \in DOMAIN LaidOtcOriginalGroup :
        LET laid == LaidOtcOriginalGroup[at]
            read == DecodeOtcOriginalGroup(laid.sent)
        IN  /\ EncodeOtcOriginalGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Original Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcOriginalGroups ==
    << [ value |-> [ blockLength      |-> Placed(1, 2),
                     otcOriginalGroup |-> <<LaidOtcOriginalGroup[1].value, LaidOtcOriginalGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOtcOriginalGroup[1].sent \o LaidOtcOriginalGroup[1].sent ] >>

(* Otc Original Groups writes every byte where the model places it, and reads it from there *)
LayoutOtcOriginalGroups ==
    \A at \in DOMAIN LaidOtcOriginalGroups :
        LET laid == LaidOtcOriginalGroups[at]
            read == DecodeOtcOriginalGroups(laid.sent)
        IN  /\ EncodeOtcOriginalGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Otc Original laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshOtcOriginal ==
    << [ value |-> [ transactTime               |-> Placed(1, 8),
                     tradeDate                  |-> Placed(9, 2),
                     matchEventIndicator        |-> Placed(11, 1),
                     batchTotalMessagesOptional |-> Placed(12, 2),
                     otcOriginalGroups          |-> LaidOtcOriginalGroups[1].value ],
         sent  |-> Placed(1, 13) \o LaidOtcOriginalGroups[1].sent ] >>

(* Md Incremental Refresh Otc Original writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshOtcOriginal ==
    \A at \in DOMAIN LaidMdIncrementalRefreshOtcOriginal :
        LET laid == LaidMdIncrementalRefreshOtcOriginal[at]
            read == DecodeMdIncrementalRefreshOtcOriginal(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshOtcOriginal(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Min Price Increment laid out: what each field holds, and the bytes the model sends it as *)
LaidMinPriceIncrement ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Min Price Increment writes every byte where the model places it, and reads it from there *)
LayoutMinPriceIncrement ==
    \A at \in DOMAIN LaidMinPriceIncrement :
        LET laid == LaidMinPriceIncrement[at]
            read == DecodeMinPriceIncrement(laid.sent)
        IN  /\ EncodeMinPriceIncrement(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Feed Types Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisFeedTypesGroup ==
    << [ value |-> [ mdFeedType3 |-> Placed(1, 3),
                     marketDepth |-> Placed(4, 1) ],
         sent  |-> Placed(1, 4) ] >>

(* Eris Feed Types Group writes every byte where the model places it, and reads it from there *)
LayoutErisFeedTypesGroup ==
    \A at \in DOMAIN LaidErisFeedTypesGroup :
        LET laid == LaidErisFeedTypesGroup[at]
            read == DecodeErisFeedTypesGroup(laid.sent)
        IN  /\ EncodeErisFeedTypesGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Feed Types Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisFeedTypesGroups ==
    << [ value |-> [ blockLength        |-> Placed(1, 2),
                     erisFeedTypesGroup |-> <<LaidErisFeedTypesGroup[1].value, LaidErisFeedTypesGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisFeedTypesGroup[1].sent \o LaidErisFeedTypesGroup[1].sent ] >>

(* Eris Feed Types Groups writes every byte where the model places it, and reads it from there *)
LayoutErisFeedTypesGroups ==
    \A at \in DOMAIN LaidErisFeedTypesGroups :
        LET laid == LaidErisFeedTypesGroups[at]
            read == DecodeErisFeedTypesGroups(laid.sent)
        IN  /\ EncodeErisFeedTypesGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Group laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroup3 ==
    << [ value |-> [ eventTypeOptional |-> Placed(1, 1),
                     eventTimeOptional |-> Placed(2, 8) ],
         sent  |-> Placed(1, 9) ] >>

(* Events Group writes every byte where the model places it, and reads it from there *)
LayoutEventsGroup3 ==
    \A at \in DOMAIN LaidEventsGroup3 :
        LET laid == LaidEventsGroup3[at]
            read == DecodeEventsGroup3(laid.sent)
        IN  /\ EncodeEventsGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Events Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidEventsGroups3 ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     eventsGroup |-> <<LaidEventsGroup3[1].value, LaidEventsGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidEventsGroup3[1].sent \o LaidEventsGroup3[1].sent ] >>

(* Events Groups writes every byte where the model places it, and reads it from there *)
LayoutEventsGroups3 ==
    \A at \in DOMAIN LaidEventsGroups3 :
        LET laid == LaidEventsGroups3[at]
            read == DecodeEventsGroups3(laid.sent)
        IN  /\ EncodeEventsGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisSecurityAltIdGroup3 ==
    << [ value |-> [ securityAltId       |-> Placed(1, 26),
                     securityAltIdSource |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Eris Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutErisSecurityAltIdGroup3 ==
    \A at \in DOMAIN LaidErisSecurityAltIdGroup3 :
        LET laid == LaidErisSecurityAltIdGroup3[at]
            read == DecodeErisSecurityAltIdGroup3(laid.sent)
        IN  /\ EncodeErisSecurityAltIdGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisSecurityAltIdGroups3 ==
    << [ value |-> [ blockLength            |-> Placed(1, 2),
                     erisSecurityAltIdGroup |-> <<LaidErisSecurityAltIdGroup3[1].value, LaidErisSecurityAltIdGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisSecurityAltIdGroup3[1].sent \o LaidErisSecurityAltIdGroup3[1].sent ] >>

(* Eris Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutErisSecurityAltIdGroups3 ==
    \A at \in DOMAIN LaidErisSecurityAltIdGroups3 :
        LET laid == LaidErisSecurityAltIdGroups3[at]
            read == DecodeErisSecurityAltIdGroups3(laid.sent)
        IN  /\ EncodeErisSecurityAltIdGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Previous Fixing Rate laid out: what each field holds, and the bytes the model sends it as *)
LaidPreviousFixingRate ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Previous Fixing Rate writes every byte where the model places it, and reads it from there *)
LayoutPreviousFixingRate ==
    \A at \in DOMAIN LaidPreviousFixingRate :
        LET laid == LaidPreviousFixingRate[at]
            read == DecodePreviousFixingRate(laid.sent)
        IN  /\ EncodePreviousFixingRate(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Interpolation Factor laid out: what each field holds, and the bytes the model sends it as *)
LaidInterpolationFactor ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Interpolation Factor writes every byte where the model places it, and reads it from there *)
LayoutInterpolationFactor ==
    \A at \in DOMAIN LaidInterpolationFactor :
        LET laid == LaidInterpolationFactor[at]
            read == DecodeInterpolationFactor(laid.sent)
        IN  /\ EncodeInterpolationFactor(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Leg Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisLegSecurityAltIdGroup ==
    << [ value |-> [ legSecurityAltId       |-> Placed(1, 26),
                     legSecurityAltIdSource |-> Placed(27, 1) ],
         sent  |-> Placed(1, 27) ] >>

(* Eris Leg Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutErisLegSecurityAltIdGroup ==
    \A at \in DOMAIN LaidErisLegSecurityAltIdGroup :
        LET laid == LaidErisLegSecurityAltIdGroup[at]
            read == DecodeErisLegSecurityAltIdGroup(laid.sent)
        IN  /\ EncodeErisLegSecurityAltIdGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Leg Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisLegSecurityAltIdGroups ==
    << [ value |-> [ blockLength               |-> Placed(1, 2),
                     erisLegSecurityAltIdGroup |-> <<LaidErisLegSecurityAltIdGroup[1].value, LaidErisLegSecurityAltIdGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisLegSecurityAltIdGroup[1].sent \o LaidErisLegSecurityAltIdGroup[1].sent ] >>

(* Eris Leg Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutErisLegSecurityAltIdGroups ==
    \A at \in DOMAIN LaidErisLegSecurityAltIdGroups :
        LET laid == LaidErisLegSecurityAltIdGroups[at]
            read == DecodeErisLegSecurityAltIdGroups(laid.sent)
        IN  /\ EncodeErisLegSecurityAltIdGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidErisLegsGroup ==
    << [ value |-> [ legBenchmarkCurveName      |-> Placed(1, 5),
                     rateDescriptor             |-> Placed(6, 8),
                     previousFixingDate         |-> Placed(14, 2),
                     legPayFrequencey           |-> Placed(16, 3),
                     previousFixingRate         |-> LaidPreviousFixingRate[1].value,
                     legSymbol                  |-> Placed(28, 50),
                     erisLegRatioQty            |-> Placed(78, 4),
                     legSide                    |-> Placed(82, 1),
                     legCurrency                |-> Placed(83, 3),
                     legSecurityType4           |-> Placed(86, 8),
                     legSecurityGroup           |-> Placed(94, 12),
                     legDateOffset              |-> Placed(106, 1),
                     interpolationFactor        |-> LaidInterpolationFactor[1].value,
                     erisLegSecurityAltIdGroups |-> LaidErisLegSecurityAltIdGroups[1].value ],
         sent  |-> Placed(1, 18) \o LaidPreviousFixingRate[1].sent \o Placed(28, 79) \o LaidInterpolationFactor[1].sent \o LaidErisLegSecurityAltIdGroups[1].sent ] >>

(* Eris Legs Group writes every byte where the model places it, and reads it from there *)
LayoutErisLegsGroup ==
    \A at \in DOMAIN LaidErisLegsGroup :
        LET laid == LaidErisLegsGroup[at]
            read == DecodeErisLegsGroup(laid.sent)
        IN  /\ EncodeErisLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Eris Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidErisLegsGroups ==
    << [ value |-> [ blockLength   |-> Placed(1, 2),
                     erisLegsGroup |-> <<LaidErisLegsGroup[1].value, LaidErisLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidErisLegsGroup[1].sent \o LaidErisLegsGroup[1].sent ] >>

(* Eris Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutErisLegsGroups ==
    \A at \in DOMAIN LaidErisLegsGroups :
        LET laid == LaidErisLegsGroups[at]
            read == DecodeErisLegsGroups(laid.sent)
        IN  /\ EncodeErisLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Instrument Definition Eris laid out: what each field holds, and the bytes the model sends it as *)
LaidMdInstrumentDefinitionEris ==
    << [ value |-> [ securityGroup12         |-> Placed(1, 12),
                     symbol                  |-> Placed(13, 50),
                     securityType4           |-> Placed(63, 4),
                     productOptional         |-> Placed(67, 1),
                     securityExchange        |-> Placed(68, 4),
                     maturityDate            |-> Placed(72, 2),
                     currency                |-> Placed(74, 3),
                     minPriceIncrement       |-> LaidMinPriceIncrement[1].value,
                     securityUpdateAction    |-> Placed(86, 1),
                     rateType                |-> Placed(87, 2),
                     couponRate              |-> Placed(89, 4),
                     userDefinedInstrument   |-> Placed(93, 1),
                     applId                  |-> Placed(94, 2),
                     erisFeedTypesGroups     |-> LaidErisFeedTypesGroups[1].value,
                     eventsGroups            |-> LaidEventsGroups3[1].value,
                     erisSecurityAltIdGroups |-> LaidErisSecurityAltIdGroups3[1].value,
                     erisLegsGroups          |-> LaidErisLegsGroups[1].value ],
         sent  |-> Placed(1, 76) \o LaidMinPriceIncrement[1].sent \o Placed(86, 10) \o LaidErisFeedTypesGroups[1].sent \o LaidEventsGroups3[1].sent \o LaidErisSecurityAltIdGroups3[1].sent \o LaidErisLegsGroups[1].sent ] >>

(* Md Instrument Definition Eris writes every byte where the model places it, and reads it from there *)
LayoutMdInstrumentDefinitionEris ==
    \A at \in DOMAIN LaidMdInstrumentDefinitionEris :
        LET laid == LaidMdInstrumentDefinitionEris[at]
            read == DecodeMdInstrumentDefinitionEris(laid.sent)
        IN  /\ EncodeMdInstrumentDefinitionEris(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Size laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntrySize3 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Md Entry Size writes every byte where the model places it, and reads it from there *)
LayoutMdEntrySize3 ==
    \A at \in DOMAIN LaidMdEntrySize3 :
        LET laid == LaidMdEntrySize3[at]
            read == DecodeMdEntrySize3(laid.sent)
        IN  /\ EncodeMdEntrySize3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear4 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear4 ==
    \A at \in DOMAIN LaidMaturityMonthYear4 :
        LET laid == LaidMaturityMonthYear4[at]
            read == DecodeMaturityMonthYear4(laid.sent)
        IN  /\ EncodeMaturityMonthYear4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Of Measure Qty Decimal Optional laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitOfMeasureQtyDecimalOptional ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Unit Of Measure Qty Decimal Optional writes every byte where the model places it, and reads it from there *)
LayoutUnitOfMeasureQtyDecimalOptional ==
    \A at \in DOMAIN LaidUnitOfMeasureQtyDecimalOptional :
        LET laid == LaidUnitOfMeasureQtyDecimalOptional[at]
            read == DecodeUnitOfMeasureQtyDecimalOptional(laid.sent)
        IN  /\ EncodeUnitOfMeasureQtyDecimalOptional(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strike Price Decimal Optional laid out: what each field holds, and the bytes the model sends it as *)
LaidStrikePriceDecimalOptional ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Strike Price Decimal Optional writes every byte where the model places it, and reads it from there *)
LayoutStrikePriceDecimalOptional ==
    \A at \in DOMAIN LaidStrikePriceDecimalOptional :
        LET laid == LaidStrikePriceDecimalOptional[at]
            read == DecodeStrikePriceDecimalOptional(laid.sent)
        IN  /\ EncodeStrikePriceDecimalOptional(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingMaturityMonthYear4 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Underlying Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingMaturityMonthYear4 ==
    \A at \in DOMAIN LaidUnderlyingMaturityMonthYear4 :
        LET laid == LaidUnderlyingMaturityMonthYear4[at]
            read == DecodeUnderlyingMaturityMonthYear4(laid.sent)
        IN  /\ EncodeUnderlyingMaturityMonthYear4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroup4 ==
    << [ value |-> [ underlyingSymbol            |-> Placed(1, 50),
                     underlyingMaturityMonthYear |-> LaidUnderlyingMaturityMonthYear4[1].value,
                     underlyingSecurityType      |-> Placed(56, 9),
                     underlyingSecurityExchange  |-> Placed(65, 4) ],
         sent  |-> Placed(1, 50) \o LaidUnderlyingMaturityMonthYear4[1].sent \o Placed(56, 13) ] >>

(* Block Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroup4 ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroup4 :
        LET laid == LaidBlockUnderlyingsGroup4[at]
            read == DecodeBlockUnderlyingsGroup4(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroup4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroups4 ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     blockUnderlyingsGroup |-> <<LaidBlockUnderlyingsGroup4[1].value, LaidBlockUnderlyingsGroup4[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidBlockUnderlyingsGroup4[1].sent \o LaidBlockUnderlyingsGroup4[1].sent ] >>

(* Block Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroups4 ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroups4 :
        LET laid == LaidBlockUnderlyingsGroups4[at]
            read == DecodeBlockUnderlyingsGroups4(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroups4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Party Ids Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksPartyIdsGroup3 ==
    << [ value |-> [ partyId   |-> Placed(1, 50),
                     partyRole |-> Placed(51, 2) ],
         sent  |-> Placed(1, 52) ] >>

(* Trade Blocks Party Ids Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksPartyIdsGroup3 ==
    \A at \in DOMAIN LaidTradeBlocksPartyIdsGroup3 :
        LET laid == LaidTradeBlocksPartyIdsGroup3[at]
            read == DecodeTradeBlocksPartyIdsGroup3(laid.sent)
        IN  /\ EncodeTradeBlocksPartyIdsGroup3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Party Ids Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksPartyIdsGroups3 ==
    << [ value |-> [ blockLength              |-> Placed(1, 2),
                     tradeBlocksPartyIdsGroup |-> <<LaidTradeBlocksPartyIdsGroup3[1].value, LaidTradeBlocksPartyIdsGroup3[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksPartyIdsGroup3[1].sent \o LaidTradeBlocksPartyIdsGroup3[1].sent ] >>

(* Trade Blocks Party Ids Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksPartyIdsGroups3 ==
    \A at \in DOMAIN LaidTradeBlocksPartyIdsGroups3 :
        LET laid == LaidTradeBlocksPartyIdsGroups3[at]
            read == DecodeTradeBlocksPartyIdsGroups3(laid.sent)
        IN  /\ EncodeTradeBlocksPartyIdsGroups3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidLegMaturityMonthYear3 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Leg Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutLegMaturityMonthYear3 ==
    \A at \in DOMAIN LaidLegMaturityMonthYear3 :
        LET laid == LaidLegMaturityMonthYear3[at]
            read == DecodeLegMaturityMonthYear3(laid.sent)
        IN  /\ EncodeLegMaturityMonthYear3(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Strike Price Decimal 64 Null laid out: what each field holds, and the bytes the model sends it as *)
LaidLegStrikePriceDecimal64Null ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Leg Strike Price Decimal 64 Null writes every byte where the model places it, and reads it from there *)
LayoutLegStrikePriceDecimal64Null ==
    \A at \in DOMAIN LaidLegStrikePriceDecimal64Null :
        LET laid == LaidLegStrikePriceDecimal64Null[at]
            read == DecodeLegStrikePriceDecimal64Null(laid.sent)
        IN  /\ EncodeLegStrikePriceDecimal64Null(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Leg Unit Of Measure Qty Decimal 64 Null laid out: what each field holds, and the bytes the model sends it as *)
LaidLegUnitOfMeasureQtyDecimal64Null ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Leg Unit Of Measure Qty Decimal 64 Null writes every byte where the model places it, and reads it from there *)
LayoutLegUnitOfMeasureQtyDecimal64Null ==
    \A at \in DOMAIN LaidLegUnitOfMeasureQtyDecimal64Null :
        LET laid == LaidLegUnitOfMeasureQtyDecimal64Null[at]
            read == DecodeLegUnitOfMeasureQtyDecimal64Null(laid.sent)
        IN  /\ EncodeLegUnitOfMeasureQtyDecimal64Null(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Legs Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksLegsGroup ==
    << [ value |-> [ legSymbol                        |-> Placed(1, 50),
                     legSecurityId                    |-> Placed(51, 8),
                     legSecurityGroup                 |-> Placed(59, 12),
                     legId                            |-> Placed(71, 17),
                     legSecurityType                  |-> Placed(88, 9),
                     legMaturityMonthYear             |-> LaidLegMaturityMonthYear3[1].value,
                     legMaturityDate                  |-> Placed(102, 2),
                     legStrikePriceDecimal64Null      |-> LaidLegStrikePriceDecimal64Null[1].value,
                     legUnitOfMeasure                 |-> Placed(113, 5),
                     legUnitOfMeasureQtyDecimal64Null |-> LaidLegUnitOfMeasureQtyDecimal64Null[1].value,
                     legSecurityExchange              |-> Placed(127, 4),
                     legRatioQty                      |-> Placed(131, 2),
                     legSide                          |-> Placed(133, 1),
                     legPutOrCall                     |-> Placed(134, 1),
                     legUnitOfMeasureCurrency         |-> Placed(135, 3) ],
         sent  |-> Placed(1, 96) \o LaidLegMaturityMonthYear3[1].sent \o Placed(102, 2) \o LaidLegStrikePriceDecimal64Null[1].sent \o Placed(113, 5) \o LaidLegUnitOfMeasureQtyDecimal64Null[1].sent \o Placed(127, 11) ] >>

(* Trade Blocks Legs Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksLegsGroup ==
    \A at \in DOMAIN LaidTradeBlocksLegsGroup :
        LET laid == LaidTradeBlocksLegsGroup[at]
            read == DecodeTradeBlocksLegsGroup(laid.sent)
        IN  /\ EncodeTradeBlocksLegsGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Legs Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksLegsGroups ==
    << [ value |-> [ blockLength          |-> Placed(1, 2),
                     tradeBlocksLegsGroup |-> <<LaidTradeBlocksLegsGroup[1].value, LaidTradeBlocksLegsGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksLegsGroup[1].sent \o LaidTradeBlocksLegsGroup[1].sent ] >>

(* Trade Blocks Legs Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksLegsGroups ==
    \A at \in DOMAIN LaidTradeBlocksLegsGroups :
        LET laid == LaidTradeBlocksLegsGroups[at]
            read == DecodeTradeBlocksLegsGroups(laid.sent)
        IN  /\ EncodeTradeBlocksLegsGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Group laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksGroup ==
    LET first ==
            [ mdUpdateAction                  |-> Placed(1, 1),
              securityId                      |-> Placed(2, 8),
              rptSeq                          |-> Placed(10, 4),
              mdEntryPx                       |-> Placed(14, 8),
              mdEntrySize                     |-> LaidMdEntrySize3[1].value,
              numberOfOrders                  |-> Placed(31, 4),
              tradeId                         |-> Placed(35, 4),
              aggressorSide                   |-> Placed(39, 1),
              symbol                          |-> Placed(40, 50),
              securityGroup12                 |-> Placed(90, 12),
              securityType                    |-> Placed(102, 9),
              securitySubType                 |-> Placed(111, 2),
              maturityMonthYear               |-> LaidMaturityMonthYear4[1].value,
              securityExchange4               |-> Placed(118, 4),
              maturityDate                    |-> Placed(122, 2),
              unitOfMeasure                   |-> Placed(124, 5),
              unitOfMeasureCurrency3          |-> Placed(129, 3),
              unitOfMeasureQtyDecimalOptional |-> LaidUnitOfMeasureQtyDecimalOptional[1].value,
              couponRate                      |-> Placed(141, 4),
              priceType                       |-> Placed(145, 2),
              trdType                         |-> Placed(147, 1),
              mdEntryId                       |-> Placed(148, 26),
              putOrCall                       |-> Placed(174, 1),
              strikePriceDecimalOptional      |-> LaidStrikePriceDecimalOptional[1].value,
              restructuringType               |-> Placed(184, 2),
              seniority                       |-> Placed(186, 2),
              referenceId100                  |-> Placed(188, 100),
              strategyLinkId                  |-> Placed(288, 26),
              legRefId                        |-> Placed(314, 17),
              blockUnderlyingsGroups          |-> LaidBlockUnderlyingsGroups4[1].value,
              tradeBlocksPartyIdsGroups       |-> LaidTradeBlocksPartyIdsGroups3[1].value,
              tradeBlocksLegsGroups           |-> LaidTradeBlocksLegsGroups[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 21) \o LaidMdEntrySize3[1].sent \o Placed(31, 82) \o LaidMaturityMonthYear4[1].sent \o Placed(118, 14) \o LaidUnitOfMeasureQtyDecimalOptional[1].sent \o Placed(141, 34) \o LaidStrikePriceDecimalOptional[1].sent \o Placed(184, 147) \o LaidBlockUnderlyingsGroups4[1].sent \o LaidTradeBlocksPartyIdsGroups3[1].sent \o LaidTradeBlocksLegsGroups[1].sent ],
       [ value |-> [first EXCEPT !.mdUpdateAction = Paged(1, 1), !.securityId = Paged(2, 8), !.rptSeq = Paged(10, 4), !.mdEntryPx = Paged(14, 8), !.numberOfOrders = Paged(31, 4), !.tradeId = Paged(35, 4), !.aggressorSide = Paged(39, 1), !.symbol = Paged(40, 50), !.securityGroup12 = Paged(90, 12), !.securityType = Paged(102, 9), !.securitySubType = Paged(111, 2), !.securityExchange4 = Paged(118, 4), !.maturityDate = Paged(122, 2), !.unitOfMeasure = Paged(124, 5), !.unitOfMeasureCurrency3 = Paged(129, 3), !.couponRate = Paged(141, 4), !.priceType = Paged(145, 2), !.trdType = Paged(147, 1), !.mdEntryId = Paged(148, 26), !.putOrCall = Paged(174, 1), !.restructuringType = Paged(184, 2), !.seniority = Paged(186, 2), !.referenceId100 = Paged(188, 100), !.strategyLinkId = Paged(288, 26), !.legRefId = Paged(314, 17)],
         sent  |-> Paged(1, 21) \o LaidMdEntrySize3[1].sent \o Paged(31, 82) \o LaidMaturityMonthYear4[1].sent \o Paged(118, 14) \o LaidUnitOfMeasureQtyDecimalOptional[1].sent \o Paged(141, 34) \o LaidStrikePriceDecimalOptional[1].sent \o Paged(184, 147) \o LaidBlockUnderlyingsGroups4[1].sent \o LaidTradeBlocksPartyIdsGroups3[1].sent \o LaidTradeBlocksLegsGroups[1].sent ] >>

(* Trade Blocks Group writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksGroup ==
    \A at \in DOMAIN LaidTradeBlocksGroup :
        LET laid == LaidTradeBlocksGroup[at]
            read == DecodeTradeBlocksGroup(laid.sent)
        IN  /\ EncodeTradeBlocksGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trade Blocks Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidTradeBlocksGroups ==
    << [ value |-> [ blockLength      |-> Placed(1, 2),
                     tradeBlocksGroup |-> <<LaidTradeBlocksGroup[1].value, LaidTradeBlocksGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidTradeBlocksGroup[1].sent \o LaidTradeBlocksGroup[1].sent ] >>

(* Trade Blocks Groups writes every byte where the model places it, and reads it from there *)
LayoutTradeBlocksGroups ==
    \A at \in DOMAIN LaidTradeBlocksGroups :
        LET laid == LaidTradeBlocksGroups[at]
            read == DecodeTradeBlocksGroups(laid.sent)
        IN  /\ EncodeTradeBlocksGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Trade Blocks laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshTradeBlocks ==
    << [ value |-> [ transactTimeOptional |-> Placed(1, 8),
                     matchEventIndicator  |-> Placed(9, 1),
                     batchTotalMessages   |-> Placed(10, 2),
                     tradeDate            |-> Placed(12, 2),
                     tradeBlocksGroups    |-> LaidTradeBlocksGroups[1].value ],
         sent  |-> Placed(1, 13) \o LaidTradeBlocksGroups[1].sent ] >>

(* Md Incremental Refresh Trade Blocks writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshTradeBlocks ==
    \A at \in DOMAIN LaidMdIncrementalRefreshTradeBlocks :
        LET laid == LaidMdIncrementalRefreshTradeBlocks[at]
            read == DecodeMdIncrementalRefreshTradeBlocks(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshTradeBlocks(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Entry Size laid out: what each field holds, and the bytes the model sends it as *)
LaidMdEntrySize4 ==
    << [ value |-> [ mantissa |-> Placed(1, 8),
                     exponent |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Md Entry Size writes every byte where the model places it, and reads it from there *)
LayoutMdEntrySize4 ==
    \A at \in DOMAIN LaidMdEntrySize4 :
        LET laid == LaidMdEntrySize4[at]
            read == DecodeMdEntrySize4(laid.sent)
        IN  /\ EncodeMdEntrySize4(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidMaturityMonthYear5 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutMaturityMonthYear5 ==
    \A at \in DOMAIN LaidMaturityMonthYear5 :
        LET laid == LaidMaturityMonthYear5[at]
            read == DecodeMaturityMonthYear5(laid.sent)
        IN  /\ EncodeMaturityMonthYear5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Strike Price Decimal Optional laid out: what each field holds, and the bytes the model sends it as *)
LaidStrikePriceDecimalOptional2 ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Strike Price Decimal Optional writes every byte where the model places it, and reads it from there *)
LayoutStrikePriceDecimalOptional2 ==
    \A at \in DOMAIN LaidStrikePriceDecimalOptional2 :
        LET laid == LaidStrikePriceDecimalOptional2[at]
            read == DecodeStrikePriceDecimalOptional2(laid.sent)
        IN  /\ EncodeStrikePriceDecimalOptional2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Unit Of Measure Qty Decimal Optional laid out: what each field holds, and the bytes the model sends it as *)
LaidUnitOfMeasureQtyDecimalOptional2 ==
    << [ value |-> [ mantissa         |-> Placed(1, 8),
                     exponentOptional |-> Placed(9, 1) ],
         sent  |-> Placed(1, 9) ] >>

(* Unit Of Measure Qty Decimal Optional writes every byte where the model places it, and reads it from there *)
LayoutUnitOfMeasureQtyDecimalOptional2 ==
    \A at \in DOMAIN LaidUnitOfMeasureQtyDecimalOptional2 :
        LET laid == LaidUnitOfMeasureQtyDecimalOptional2[at]
            read == DecodeUnitOfMeasureQtyDecimalOptional2(laid.sent)
        IN  /\ EncodeUnitOfMeasureQtyDecimalOptional2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Underlying Maturity Month Year laid out: what each field holds, and the bytes the model sends it as *)
LaidUnderlyingMaturityMonthYear5 ==
    << [ value |-> [ year  |-> Placed(1, 2),
                     month |-> Placed(3, 1),
                     day   |-> Placed(4, 1),
                     week  |-> Placed(5, 1) ],
         sent  |-> Placed(1, 5) ] >>

(* Underlying Maturity Month Year writes every byte where the model places it, and reads it from there *)
LayoutUnderlyingMaturityMonthYear5 ==
    \A at \in DOMAIN LaidUnderlyingMaturityMonthYear5 :
        LET laid == LaidUnderlyingMaturityMonthYear5[at]
            read == DecodeUnderlyingMaturityMonthYear5(laid.sent)
        IN  /\ EncodeUnderlyingMaturityMonthYear5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Group laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroup5 ==
    << [ value |-> [ underlyingSymbol            |-> Placed(1, 50),
                     underlyingMaturityMonthYear |-> LaidUnderlyingMaturityMonthYear5[1].value,
                     underlyingSecurityType      |-> Placed(56, 9),
                     underlyingSecurityExchange  |-> Placed(65, 4) ],
         sent  |-> Placed(1, 50) \o LaidUnderlyingMaturityMonthYear5[1].sent \o Placed(56, 13) ] >>

(* Block Underlyings Group writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroup5 ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroup5 :
        LET laid == LaidBlockUnderlyingsGroup5[at]
            read == DecodeBlockUnderlyingsGroup5(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroup5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Block Underlyings Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidBlockUnderlyingsGroups5 ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     blockUnderlyingsGroup |-> <<LaidBlockUnderlyingsGroup5[1].value, LaidBlockUnderlyingsGroup5[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidBlockUnderlyingsGroup5[1].sent \o LaidBlockUnderlyingsGroup5[1].sent ] >>

(* Block Underlyings Groups writes every byte where the model places it, and reads it from there *)
LayoutBlockUnderlyingsGroups5 ==
    \A at \in DOMAIN LaidBlockUnderlyingsGroups5 :
        LET laid == LaidBlockUnderlyingsGroups5[at]
            read == DecodeBlockUnderlyingsGroups5(laid.sent)
        IN  /\ EncodeBlockUnderlyingsGroups5(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Security Alt Id Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcSecurityAltIdGroup2 ==
    << [ value |-> [ securityAltId50     |-> Placed(1, 50),
                     securityAltIdSource |-> Placed(51, 1) ],
         sent  |-> Placed(1, 51) ] >>

(* Otc Security Alt Id Group writes every byte where the model places it, and reads it from there *)
LayoutOtcSecurityAltIdGroup2 ==
    \A at \in DOMAIN LaidOtcSecurityAltIdGroup2 :
        LET laid == LaidOtcSecurityAltIdGroup2[at]
            read == DecodeOtcSecurityAltIdGroup2(laid.sent)
        IN  /\ EncodeOtcSecurityAltIdGroup2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Security Alt Id Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcSecurityAltIdGroups2 ==
    << [ value |-> [ blockLength           |-> Placed(1, 2),
                     otcSecurityAltIdGroup |-> <<LaidOtcSecurityAltIdGroup2[1].value, LaidOtcSecurityAltIdGroup2[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOtcSecurityAltIdGroup2[1].sent \o LaidOtcSecurityAltIdGroup2[1].sent ] >>

(* Otc Security Alt Id Groups writes every byte where the model places it, and reads it from there *)
LayoutOtcSecurityAltIdGroups2 ==
    \A at \in DOMAIN LaidOtcSecurityAltIdGroups2 :
        LET laid == LaidOtcSecurityAltIdGroups2[at]
            read == DecodeOtcSecurityAltIdGroups2(laid.sent)
        IN  /\ EncodeOtcSecurityAltIdGroups2(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Group laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcGroup ==
    LET first ==
            [ mdEntryType                     |-> Placed(1, 1),
              rptSeq                          |-> Placed(2, 4),
              mdEntryPx                       |-> Placed(6, 8),
              mdEntrySize                     |-> LaidMdEntrySize4[1].value,
              symbol                          |-> Placed(23, 50),
              securityGroup12                 |-> Placed(73, 12),
              securityType                    |-> Placed(85, 9),
              maturityMonthYear               |-> LaidMaturityMonthYear5[1].value,
              securityExchange                |-> Placed(99, 4),
              productOptional                 |-> Placed(103, 1),
              maturityDate                    |-> Placed(104, 2),
              couponRate                      |-> Placed(106, 4),
              restructuringType               |-> Placed(110, 2),
              seniority                       |-> Placed(112, 2),
              notionalPercentageOutstanding   |-> Placed(114, 4),
              putOrCall                       |-> Placed(118, 1),
              strikePriceDecimalOptional      |-> LaidStrikePriceDecimalOptional2[1].value,
              unitOfMeasure                   |-> Placed(128, 5),
              unitOfMeasureCurrency           |-> Placed(133, 3),
              unitOfMeasureQtyDecimalOptional |-> LaidUnitOfMeasureQtyDecimalOptional2[1].value,
              mdEntryDate                     |-> Placed(145, 4),
              openCloseSettlFlag              |-> Placed(149, 1),
              priceType                       |-> Placed(150, 2),
              settlDate                       |-> Placed(152, 2),
              quoteCondition                  |-> Placed(154, 1),
              marketSector                    |-> Placed(155, 26),
              sectorGroup                     |-> Placed(181, 2),
              sectorSubGroup                  |-> Placed(183, 26),
              productComplex                  |-> Placed(209, 26),
              securitySubType                 |-> Placed(235, 2),
              volType                         |-> Placed(237, 2),
              referenceId100                  |-> Placed(239, 100),
              blockUnderlyingsGroups          |-> LaidBlockUnderlyingsGroups5[1].value,
              otcSecurityAltIdGroups          |-> LaidOtcSecurityAltIdGroups2[1].value ]
    IN
    << [ value |-> first,
         sent  |-> Placed(1, 13) \o LaidMdEntrySize4[1].sent \o Placed(23, 71) \o LaidMaturityMonthYear5[1].sent \o Placed(99, 20) \o LaidStrikePriceDecimalOptional2[1].sent \o Placed(128, 8) \o LaidUnitOfMeasureQtyDecimalOptional2[1].sent \o Placed(145, 194) \o LaidBlockUnderlyingsGroups5[1].sent \o LaidOtcSecurityAltIdGroups2[1].sent ],
       [ value |-> [first EXCEPT !.mdEntryType = Paged(1, 1), !.rptSeq = Paged(2, 4), !.mdEntryPx = Paged(6, 8), !.symbol = Paged(23, 50), !.securityGroup12 = Paged(73, 12), !.securityType = Paged(85, 9), !.securityExchange = Paged(99, 4), !.productOptional = Paged(103, 1), !.maturityDate = Paged(104, 2), !.couponRate = Paged(106, 4), !.restructuringType = Paged(110, 2), !.seniority = Paged(112, 2), !.notionalPercentageOutstanding = Paged(114, 4), !.putOrCall = Paged(118, 1), !.unitOfMeasure = Paged(128, 5), !.unitOfMeasureCurrency = Paged(133, 3), !.mdEntryDate = Paged(145, 4), !.openCloseSettlFlag = Paged(149, 1), !.priceType = Paged(150, 2), !.settlDate = Paged(152, 2), !.quoteCondition = Paged(154, 1), !.marketSector = Paged(155, 26), !.sectorGroup = Paged(181, 2), !.sectorSubGroup = Paged(183, 26), !.productComplex = Paged(209, 26), !.securitySubType = Paged(235, 2), !.volType = Paged(237, 2), !.referenceId100 = Paged(239, 100)],
         sent  |-> Paged(1, 13) \o LaidMdEntrySize4[1].sent \o Paged(23, 71) \o LaidMaturityMonthYear5[1].sent \o Paged(99, 20) \o LaidStrikePriceDecimalOptional2[1].sent \o Paged(128, 8) \o LaidUnitOfMeasureQtyDecimalOptional2[1].sent \o Paged(145, 194) \o LaidBlockUnderlyingsGroups5[1].sent \o LaidOtcSecurityAltIdGroups2[1].sent ] >>

(* Otc Group writes every byte where the model places it, and reads it from there *)
LayoutOtcGroup ==
    \A at \in DOMAIN LaidOtcGroup :
        LET laid == LaidOtcGroup[at]
            read == DecodeOtcGroup(laid.sent)
        IN  /\ EncodeOtcGroup(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Otc Groups laid out: what each field holds, and the bytes the model sends it as *)
LaidOtcGroups ==
    << [ value |-> [ blockLength |-> Placed(1, 2),
                     otcGroup    |-> <<LaidOtcGroup[1].value, LaidOtcGroup[1].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o LaidOtcGroup[1].sent \o LaidOtcGroup[1].sent ] >>

(* Otc Groups writes every byte where the model places it, and reads it from there *)
LayoutOtcGroups ==
    \A at \in DOMAIN LaidOtcGroups :
        LET laid == LaidOtcGroups[at]
            read == DecodeOtcGroups(laid.sent)
        IN  /\ EncodeOtcGroups(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Md Incremental Refresh Otc laid out: what each field holds, and the bytes the model sends it as *)
LaidMdIncrementalRefreshOtc ==
    << [ value |-> [ transactTime               |-> Placed(1, 8),
                     tradeDate                  |-> Placed(9, 2),
                     matchEventIndicator        |-> Placed(11, 1),
                     batchTotalMessagesOptional |-> Placed(12, 2),
                     otcGroups                  |-> LaidOtcGroups[1].value ],
         sent  |-> Placed(1, 13) \o LaidOtcGroups[1].sent ] >>

(* Md Incremental Refresh Otc writes every byte where the model places it, and reads it from there *)
LayoutMdIncrementalRefreshOtc ==
    \A at \in DOMAIN LaidMdIncrementalRefreshOtc :
        LET laid == LaidMdIncrementalRefreshOtc[at]
            read == DecodeMdIncrementalRefreshOtc(laid.sent)
        IN  /\ EncodeMdIncrementalRefreshOtc(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tcp Frame laid out: what each field holds, and the bytes the model sends it as *)
LaidTcpFrame ==
    LET first ==
            [ technicalHeader |-> LaidTechnicalHeader[1].value,
              blockLength     |-> Placed(17, 2),
              schemaId        |-> Placed(21, 2),
              version         |-> Placed(23, 2),
              payload         |-> [tag |-> AdminHeartbeatCode, body |-> [empty |-> 0]] ]
    IN
    << [ value |-> first,
         sent  |-> LaidTechnicalHeader[1].sent \o <<10, 0>> \o Placed(17, 2) \o <<56, 1>> \o Placed(21, 4) ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AdminLoginCode, body |-> LaidAdminLogin[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<11, 0>> \o Placed(17, 2) \o <<59, 1>> \o Placed(21, 4) \o LaidAdminLogin[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> AdminLogoutCode, body |-> LaidAdminLogout[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<190, 0>> \o Placed(17, 2) \o <<60, 1>> \o Placed(21, 4) \o LaidAdminLogout[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshErisReferenceDataAndDailyStatisticsCode, body |-> LaidMdIncrementalRefreshErisReferenceDataAndDailyStatistics[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<52, 5>> \o Placed(17, 2) \o <<77, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshErisReferenceDataAndDailyStatistics[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdNewsIndicesCode, body |-> LaidMdNewsIndices[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<152, 4>> \o Placed(17, 2) \o <<83, 1>> \o Placed(21, 4) \o LaidMdNewsIndices[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeBlocksOriginalCode, body |-> LaidMdIncrementalRefreshTradeBlocksOriginal[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<180, 6>> \o Placed(17, 2) \o <<84, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshTradeBlocksOriginal[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> QuoteRequestCode, body |-> LaidQuoteRequest[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<34, 1>> \o Placed(17, 2) \o <<89, 1>> \o Placed(21, 4) \o LaidQuoteRequest[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdInstrumentDefinitionIndicesCode, body |-> LaidMdInstrumentDefinitionIndices[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<45, 1>> \o Placed(17, 2) \o <<91, 1>> \o Placed(21, 4) \o LaidMdInstrumentDefinitionIndices[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshIndicesCode, body |-> LaidMdIncrementalRefreshIndices[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<122, 1>> \o Placed(17, 2) \o <<92, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshIndices[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeBlocksLegacyCode, body |-> LaidMdIncrementalRefreshTradeBlocksLegacy[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<184, 6>> \o Placed(17, 2) \o <<93, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshTradeBlocksLegacy[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshErisOriginalCode, body |-> LaidMdIncrementalRefreshErisOriginal[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<42, 2>> \o Placed(17, 2) \o <<95, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshErisOriginal[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshErisCode, body |-> LaidMdIncrementalRefreshEris[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<44, 2>> \o Placed(17, 2) \o <<97, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshEris[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshOtcOriginalCode, body |-> LaidMdIncrementalRefreshOtcOriginal[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<166, 4>> \o Placed(17, 2) \o <<100, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshOtcOriginal[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdInstrumentDefinitionErisCode, body |-> LaidMdInstrumentDefinitionEris[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<29, 2>> \o Placed(17, 2) \o <<107, 1>> \o Placed(21, 4) \o LaidMdInstrumentDefinitionEris[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshTradeBlocksCode, body |-> LaidMdIncrementalRefreshTradeBlocks[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<196, 6>> \o Placed(17, 2) \o <<109, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshTradeBlocks[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> MdIncrementalRefreshOtcCode, body |-> LaidMdIncrementalRefreshOtc[1].value]],
         sent  |-> LaidTechnicalHeader[1].sent \o <<166, 4>> \o Placed(17, 2) \o <<110, 1>> \o Placed(21, 4) \o LaidMdIncrementalRefreshOtc[1].sent ] >>

(* Tcp Frame writes every byte where the model places it, and reads it from there *)
LayoutTcpFrame ==
    \A at \in DOMAIN LaidTcpFrame :
        LET laid == LaidTcpFrame[at]
            read == DecodeTcpFrame(laid.sent)
        IN  /\ EncodeTcpFrame(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Tcp Packet laid out: what each field holds, and the bytes the model sends it as *)
LaidTcpPacket ==
    << [ value |-> [ tcpFrame |-> <<LaidTcpFrame[1].value, LaidTcpFrame[2].value>> ],
         sent  |-> LaidTcpFrame[1].sent \o LaidTcpFrame[2].sent ] >>

(* Tcp Packet writes every byte where the model places it, and reads it from there *)
LayoutTcpPacket ==
    \A at \in DOMAIN LaidTcpPacket :
        LET laid == LaidTcpPacket[at]
            read == DecodeTcpPacket(laid.sent)
        IN  /\ EncodeTcpPacket(laid.value) = laid.sent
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

-------------- MODULE LmeSelect_DailySummariesSnapshot_v4_18 ---------------
(***************************************************************************)
(* The London Metal Exchange LMEsource DailySummaries Refresh v4.18        *)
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
(* Sequence Reset Message: 4 bytes                                         *)
(***************************************************************************)

SequenceResetMessage ==
    [ newSeqNo : Sample(4) ]

EncodeSequenceResetMessage(message) ==
    message.newSeqNo

DecodeSequenceResetMessage(bytes) ==
    LET newSeqNo == ReadBytes(bytes, 4) IN IF ~newSeqNo.ok THEN Fail ELSE
    Ok([ newSeqNo |-> newSeqNo.value ], newSeqNo.rest)

ZeroSequenceResetMessage ==
    [ newSeqNo |-> [i \in 1 .. 4 |-> 0] ]

(* Sequence Reset Message at zero, then each field in turn at the values it is checked at *)
CheckedSequenceResetMessage ==
    { ZeroSequenceResetMessage }
        \cup { [ZeroSequenceResetMessage EXCEPT !.newSeqNo = one] : one \in Sample(4) }

(***************************************************************************)
(* Open Interest Message: 32 bytes                                         *)
(***************************************************************************)

OpenInterestMessage ==
    [ businessDate     : Sample(4),
      openInterestType : Sample(1),
      instrumentId     : Sample(8),
      productCode      : Sample(2),
      contractCode     : Sample(12),
      contractType     : Sample(1),
      volume           : Sample(4) ]

EncodeOpenInterestMessage(message) ==
    message.businessDate
        \o message.openInterestType
        \o message.instrumentId
        \o message.productCode
        \o message.contractCode
        \o message.contractType
        \o message.volume

DecodeOpenInterestMessage(bytes) ==
    LET businessDate == ReadBytes(bytes, 4) IN IF ~businessDate.ok THEN Fail ELSE
    LET openInterestType == ReadBytes(businessDate.rest, 1) IN IF ~openInterestType.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(openInterestType.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET productCode == ReadBytes(instrumentId.rest, 2) IN IF ~productCode.ok THEN Fail ELSE
    LET contractCode == ReadBytes(productCode.rest, 12) IN IF ~contractCode.ok THEN Fail ELSE
    LET contractType == ReadBytes(contractCode.rest, 1) IN IF ~contractType.ok THEN Fail ELSE
    LET volume == ReadBytes(contractType.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ businessDate     |-> businessDate.value,
         openInterestType |-> openInterestType.value,
         instrumentId     |-> instrumentId.value,
         productCode      |-> productCode.value,
         contractCode     |-> contractCode.value,
         contractType     |-> contractType.value,
         volume           |-> volume.value ], volume.rest)

ZeroOpenInterestMessage ==
    [ businessDate     |-> [i \in 1 .. 4 |-> 0],
      openInterestType |-> [i \in 1 .. 1 |-> 0],
      instrumentId     |-> [i \in 1 .. 8 |-> 0],
      productCode      |-> [i \in 1 .. 2 |-> 0],
      contractCode     |-> [i \in 1 .. 12 |-> 0],
      contractType     |-> [i \in 1 .. 1 |-> 0],
      volume           |-> [i \in 1 .. 4 |-> 0] ]

(* Open Interest Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenInterestMessage ==
    { ZeroOpenInterestMessage }
        \cup { [ZeroOpenInterestMessage EXCEPT !.businessDate = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.openInterestType = one] : one \in Sample(1) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.productCode = one] : one \in Sample(2) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.contractCode = one] : one \in Sample(12) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.contractType = one] : one \in Sample(1) }
        \cup { [ZeroOpenInterestMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Date Bands: 12 bytes                                                    *)
(***************************************************************************)

DateBands ==
    [ fromDate : Sample(4),
      toDate   : Sample(4),
      volume   : Sample(4) ]

EncodeDateBands(message) ==
    message.fromDate
        \o message.toDate
        \o message.volume

DecodeDateBands(bytes) ==
    LET fromDate == ReadBytes(bytes, 4) IN IF ~fromDate.ok THEN Fail ELSE
    LET toDate == ReadBytes(fromDate.rest, 4) IN IF ~toDate.ok THEN Fail ELSE
    LET volume == ReadBytes(toDate.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ fromDate |-> fromDate.value,
         toDate   |-> toDate.value,
         volume   |-> volume.value ], volume.rest)

ZeroDateBands ==
    [ fromDate |-> [i \in 1 .. 4 |-> 0],
      toDate   |-> [i \in 1 .. 4 |-> 0],
      volume   |-> [i \in 1 .. 4 |-> 0] ]

(* Date Bands at zero, then each field in turn at the values it is checked at *)
CheckedDateBands ==
    { ZeroDateBands }
        \cup { [ZeroDateBands EXCEPT !.fromDate = one] : one \in Sample(4) }
        \cup { [ZeroDateBands EXCEPT !.toDate = one] : one \in Sample(4) }
        \cup { [ZeroDateBands EXCEPT !.volume = one] : one \in Sample(4) }

(* A run of Date Bands, written one after another *)
RECURSIVE EncodeDateBandsList(_)
EncodeDateBandsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeDateBands(Head(messages)) \o EncodeDateBandsList(Tail(messages))

(* As many Date Bands as the field that counts them says *)
RECURSIVE ReadDateBandsList(_, _)
ReadDateBandsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeDateBands(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadDateBandsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Date Bands of each kind, for the lists that carry them *)
OneDateBands == { ZeroDateBands }

(***************************************************************************)
(* Open Interest Band Message                                              *)
(***************************************************************************)

OpenInterestBandMessage ==
    [ businessDate : Sample(4),
      productCode  : Sample(2),
      contractCode : Sample(12),
      contractType : Sample(1),
      currencyCode : Sample(3),
      dateBands    : SampleLists(OneDateBands) ]

EncodeOpenInterestBandMessage(message) ==
    message.businessDate
        \o message.productCode
        \o message.contractCode
        \o message.contractType
        \o message.currencyCode
        \o EncodeUIntLE(Len(message.dateBands), 4)
        \o EncodeDateBandsList(message.dateBands)

DecodeOpenInterestBandMessage(bytes) ==
    LET businessDate == ReadBytes(bytes, 4) IN IF ~businessDate.ok THEN Fail ELSE
    LET productCode == ReadBytes(businessDate.rest, 2) IN IF ~productCode.ok THEN Fail ELSE
    LET contractCode == ReadBytes(productCode.rest, 12) IN IF ~contractCode.ok THEN Fail ELSE
    LET contractType == ReadBytes(contractCode.rest, 1) IN IF ~contractType.ok THEN Fail ELSE
    LET currencyCode == ReadBytes(contractType.rest, 3) IN IF ~currencyCode.ok THEN Fail ELSE
    LET dateBandCount == ReadUIntLE(currencyCode.rest, 4) IN IF ~dateBandCount.ok THEN Fail ELSE
    LET dateBands == ReadDateBandsList(dateBandCount.rest, dateBandCount.value) IN IF ~dateBands.ok THEN Fail ELSE
    Ok([ businessDate |-> businessDate.value,
         productCode  |-> productCode.value,
         contractCode |-> contractCode.value,
         contractType |-> contractType.value,
         currencyCode |-> currencyCode.value,
         dateBands    |-> dateBands.value ], dateBands.rest)

ZeroOpenInterestBandMessage ==
    [ businessDate |-> [i \in 1 .. 4 |-> 0],
      productCode  |-> [i \in 1 .. 2 |-> 0],
      contractCode |-> [i \in 1 .. 12 |-> 0],
      contractType |-> [i \in 1 .. 1 |-> 0],
      currencyCode |-> [i \in 1 .. 3 |-> 0],
      dateBands    |-> << >> ]

(* Open Interest Band Message at zero, then each field in turn at the values it is checked at *)
CheckedOpenInterestBandMessage ==
    { ZeroOpenInterestBandMessage }
        \cup { [ZeroOpenInterestBandMessage EXCEPT !.businessDate = one] : one \in Sample(4) }
        \cup { [ZeroOpenInterestBandMessage EXCEPT !.productCode = one] : one \in Sample(2) }
        \cup { [ZeroOpenInterestBandMessage EXCEPT !.contractCode = one] : one \in Sample(12) }
        \cup { [ZeroOpenInterestBandMessage EXCEPT !.contractType = one] : one \in Sample(1) }
        \cup { [ZeroOpenInterestBandMessage EXCEPT !.currencyCode = one] : one \in Sample(3) }
        \cup { [ZeroOpenInterestBandMessage EXCEPT !.dateBands = one] : one \in SampleLists(OneDateBands) }

(***************************************************************************)
(* Long Prompt Dates: 14 bytes                                             *)
(***************************************************************************)

LongPromptDates ==
    [ promptDateLabel  : Sample(6),
      expiryDate       : Sample(4),
      participantCount : Sample(4) ]

EncodeLongPromptDates(message) ==
    message.promptDateLabel
        \o message.expiryDate
        \o message.participantCount

DecodeLongPromptDates(bytes) ==
    LET promptDateLabel == ReadBytes(bytes, 6) IN IF ~promptDateLabel.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(promptDateLabel.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET participantCount == ReadBytes(expiryDate.rest, 4) IN IF ~participantCount.ok THEN Fail ELSE
    Ok([ promptDateLabel  |-> promptDateLabel.value,
         expiryDate       |-> expiryDate.value,
         participantCount |-> participantCount.value ], participantCount.rest)

ZeroLongPromptDates ==
    [ promptDateLabel  |-> [i \in 1 .. 6 |-> 0],
      expiryDate       |-> [i \in 1 .. 4 |-> 0],
      participantCount |-> [i \in 1 .. 4 |-> 0] ]

(* Long Prompt Dates at zero, then each field in turn at the values it is checked at *)
CheckedLongPromptDates ==
    { ZeroLongPromptDates }
        \cup { [ZeroLongPromptDates EXCEPT !.promptDateLabel = one] : one \in Sample(6) }
        \cup { [ZeroLongPromptDates EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroLongPromptDates EXCEPT !.participantCount = one] : one \in Sample(4) }

(* A run of Long Prompt Dates, written one after another *)
RECURSIVE EncodeLongPromptDatesList(_)
EncodeLongPromptDatesList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongPromptDates(Head(messages)) \o EncodeLongPromptDatesList(Tail(messages))

(* As many Long Prompt Dates as the field that counts them says *)
RECURSIVE ReadLongPromptDatesList(_, _)
ReadLongPromptDatesList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongPromptDates(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongPromptDatesList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Prompt Dates of each kind, for the lists that carry them *)
OneLongPromptDates == { ZeroLongPromptDates }

(***************************************************************************)
(* Long Position Bands                                                     *)
(***************************************************************************)

LongPositionBands ==
    [ longPositionLowerValue : Sample(8),
      longPositionUpperValue : Sample(8),
      longPromptDates        : SampleLists(OneLongPromptDates) ]

EncodeLongPositionBands(message) ==
    message.longPositionLowerValue
        \o message.longPositionUpperValue
        \o EncodeUIntLE(Len(message.longPromptDates), 4)
        \o EncodeLongPromptDatesList(message.longPromptDates)

DecodeLongPositionBands(bytes) ==
    LET longPositionLowerValue == ReadBytes(bytes, 8) IN IF ~longPositionLowerValue.ok THEN Fail ELSE
    LET longPositionUpperValue == ReadBytes(longPositionLowerValue.rest, 8) IN IF ~longPositionUpperValue.ok THEN Fail ELSE
    LET longPositionPromptDateCount == ReadUIntLE(longPositionUpperValue.rest, 4) IN IF ~longPositionPromptDateCount.ok THEN Fail ELSE
    LET longPromptDates == ReadLongPromptDatesList(longPositionPromptDateCount.rest, longPositionPromptDateCount.value) IN IF ~longPromptDates.ok THEN Fail ELSE
    Ok([ longPositionLowerValue |-> longPositionLowerValue.value,
         longPositionUpperValue |-> longPositionUpperValue.value,
         longPromptDates        |-> longPromptDates.value ], longPromptDates.rest)

ZeroLongPositionBands ==
    [ longPositionLowerValue |-> [i \in 1 .. 8 |-> 0],
      longPositionUpperValue |-> [i \in 1 .. 8 |-> 0],
      longPromptDates        |-> << >> ]

(* Long Position Bands at zero, then each field in turn at the values it is checked at *)
CheckedLongPositionBands ==
    { ZeroLongPositionBands }
        \cup { [ZeroLongPositionBands EXCEPT !.longPositionLowerValue = one] : one \in Sample(8) }
        \cup { [ZeroLongPositionBands EXCEPT !.longPositionUpperValue = one] : one \in Sample(8) }
        \cup { [ZeroLongPositionBands EXCEPT !.longPromptDates = one] : one \in SampleLists(OneLongPromptDates) }

(* A run of Long Position Bands, written one after another *)
RECURSIVE EncodeLongPositionBandsList(_)
EncodeLongPositionBandsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeLongPositionBands(Head(messages)) \o EncodeLongPositionBandsList(Tail(messages))

(* As many Long Position Bands as the field that counts them says *)
RECURSIVE ReadLongPositionBandsList(_, _)
ReadLongPositionBandsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeLongPositionBands(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadLongPositionBandsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Long Position Bands of each kind, for the lists that carry them *)
OneLongPositionBands == { ZeroLongPositionBands }

(***************************************************************************)
(* Short Prompt Dates: 14 bytes                                            *)
(***************************************************************************)

ShortPromptDates ==
    [ promptDateLabel  : Sample(6),
      expiryDate       : Sample(4),
      participantCount : Sample(4) ]

EncodeShortPromptDates(message) ==
    message.promptDateLabel
        \o message.expiryDate
        \o message.participantCount

DecodeShortPromptDates(bytes) ==
    LET promptDateLabel == ReadBytes(bytes, 6) IN IF ~promptDateLabel.ok THEN Fail ELSE
    LET expiryDate == ReadBytes(promptDateLabel.rest, 4) IN IF ~expiryDate.ok THEN Fail ELSE
    LET participantCount == ReadBytes(expiryDate.rest, 4) IN IF ~participantCount.ok THEN Fail ELSE
    Ok([ promptDateLabel  |-> promptDateLabel.value,
         expiryDate       |-> expiryDate.value,
         participantCount |-> participantCount.value ], participantCount.rest)

ZeroShortPromptDates ==
    [ promptDateLabel  |-> [i \in 1 .. 6 |-> 0],
      expiryDate       |-> [i \in 1 .. 4 |-> 0],
      participantCount |-> [i \in 1 .. 4 |-> 0] ]

(* Short Prompt Dates at zero, then each field in turn at the values it is checked at *)
CheckedShortPromptDates ==
    { ZeroShortPromptDates }
        \cup { [ZeroShortPromptDates EXCEPT !.promptDateLabel = one] : one \in Sample(6) }
        \cup { [ZeroShortPromptDates EXCEPT !.expiryDate = one] : one \in Sample(4) }
        \cup { [ZeroShortPromptDates EXCEPT !.participantCount = one] : one \in Sample(4) }

(* A run of Short Prompt Dates, written one after another *)
RECURSIVE EncodeShortPromptDatesList(_)
EncodeShortPromptDatesList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortPromptDates(Head(messages)) \o EncodeShortPromptDatesList(Tail(messages))

(* As many Short Prompt Dates as the field that counts them says *)
RECURSIVE ReadShortPromptDatesList(_, _)
ReadShortPromptDatesList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortPromptDates(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortPromptDatesList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Prompt Dates of each kind, for the lists that carry them *)
OneShortPromptDates == { ZeroShortPromptDates }

(***************************************************************************)
(* Short Position Bands                                                    *)
(***************************************************************************)

ShortPositionBands ==
    [ shortPositionLowerValue : Sample(8),
      shortPositionUpperValue : Sample(8),
      shortPromptDates        : SampleLists(OneShortPromptDates) ]

EncodeShortPositionBands(message) ==
    message.shortPositionLowerValue
        \o message.shortPositionUpperValue
        \o EncodeUIntLE(Len(message.shortPromptDates), 4)
        \o EncodeShortPromptDatesList(message.shortPromptDates)

DecodeShortPositionBands(bytes) ==
    LET shortPositionLowerValue == ReadBytes(bytes, 8) IN IF ~shortPositionLowerValue.ok THEN Fail ELSE
    LET shortPositionUpperValue == ReadBytes(shortPositionLowerValue.rest, 8) IN IF ~shortPositionUpperValue.ok THEN Fail ELSE
    LET shortPositionPromptDateCount == ReadUIntLE(shortPositionUpperValue.rest, 4) IN IF ~shortPositionPromptDateCount.ok THEN Fail ELSE
    LET shortPromptDates == ReadShortPromptDatesList(shortPositionPromptDateCount.rest, shortPositionPromptDateCount.value) IN IF ~shortPromptDates.ok THEN Fail ELSE
    Ok([ shortPositionLowerValue |-> shortPositionLowerValue.value,
         shortPositionUpperValue |-> shortPositionUpperValue.value,
         shortPromptDates        |-> shortPromptDates.value ], shortPromptDates.rest)

ZeroShortPositionBands ==
    [ shortPositionLowerValue |-> [i \in 1 .. 8 |-> 0],
      shortPositionUpperValue |-> [i \in 1 .. 8 |-> 0],
      shortPromptDates        |-> << >> ]

(* Short Position Bands at zero, then each field in turn at the values it is checked at *)
CheckedShortPositionBands ==
    { ZeroShortPositionBands }
        \cup { [ZeroShortPositionBands EXCEPT !.shortPositionLowerValue = one] : one \in Sample(8) }
        \cup { [ZeroShortPositionBands EXCEPT !.shortPositionUpperValue = one] : one \in Sample(8) }
        \cup { [ZeroShortPositionBands EXCEPT !.shortPromptDates = one] : one \in SampleLists(OneShortPromptDates) }

(* A run of Short Position Bands, written one after another *)
RECURSIVE EncodeShortPositionBandsList(_)
EncodeShortPositionBandsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeShortPositionBands(Head(messages)) \o EncodeShortPositionBandsList(Tail(messages))

(* As many Short Position Bands as the field that counts them says *)
RECURSIVE ReadShortPositionBandsList(_, _)
ReadShortPositionBandsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeShortPositionBands(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadShortPositionBandsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Short Position Bands of each kind, for the lists that carry them *)
OneShortPositionBands == { ZeroShortPositionBands }

(***************************************************************************)
(* Position Band Message                                                   *)
(***************************************************************************)

PositionBandMessage ==
    [ businessDate       : Sample(4),
      productCode        : Sample(2),
      longPositionBands  : SampleLists(OneLongPositionBands),
      shortPositionBands : SampleLists(OneShortPositionBands) ]

EncodePositionBandMessage(message) ==
    message.businessDate
        \o message.productCode
        \o EncodeUIntLE(Len(message.longPositionBands), 4)
        \o EncodeUIntLE(Len(message.shortPositionBands), 4)
        \o EncodeLongPositionBandsList(message.longPositionBands)
        \o EncodeShortPositionBandsList(message.shortPositionBands)

DecodePositionBandMessage(bytes) ==
    LET businessDate == ReadBytes(bytes, 4) IN IF ~businessDate.ok THEN Fail ELSE
    LET productCode == ReadBytes(businessDate.rest, 2) IN IF ~productCode.ok THEN Fail ELSE
    LET longPositionBandCount == ReadUIntLE(productCode.rest, 4) IN IF ~longPositionBandCount.ok THEN Fail ELSE
    LET shortPositionBandCount == ReadUIntLE(longPositionBandCount.rest, 4) IN IF ~shortPositionBandCount.ok THEN Fail ELSE
    LET longPositionBands == ReadLongPositionBandsList(shortPositionBandCount.rest, longPositionBandCount.value) IN IF ~longPositionBands.ok THEN Fail ELSE
    LET shortPositionBands == ReadShortPositionBandsList(longPositionBands.rest, shortPositionBandCount.value) IN IF ~shortPositionBands.ok THEN Fail ELSE
    Ok([ businessDate       |-> businessDate.value,
         productCode        |-> productCode.value,
         longPositionBands  |-> longPositionBands.value,
         shortPositionBands |-> shortPositionBands.value ], shortPositionBands.rest)

ZeroPositionBandMessage ==
    [ businessDate       |-> [i \in 1 .. 4 |-> 0],
      productCode        |-> [i \in 1 .. 2 |-> 0],
      longPositionBands  |-> << >>,
      shortPositionBands |-> << >> ]

(* Position Band Message at zero, then each field in turn at the values it is checked at *)
CheckedPositionBandMessage ==
    { ZeroPositionBandMessage }
        \cup { [ZeroPositionBandMessage EXCEPT !.businessDate = one] : one \in Sample(4) }
        \cup { [ZeroPositionBandMessage EXCEPT !.productCode = one] : one \in Sample(2) }
        \cup { [ZeroPositionBandMessage EXCEPT !.longPositionBands = one] : one \in SampleLists(OneLongPositionBands) }
        \cup { [ZeroPositionBandMessage EXCEPT !.shortPositionBands = one] : one \in SampleLists(OneShortPositionBands) }

(***************************************************************************)
(* Warrant Bands: 20 bytes                                                 *)
(***************************************************************************)

WarrantBands ==
    [ lowerValue       : Sample(8),
      upperValue       : Sample(8),
      participantCount : Sample(4) ]

EncodeWarrantBands(message) ==
    message.lowerValue
        \o message.upperValue
        \o message.participantCount

DecodeWarrantBands(bytes) ==
    LET lowerValue == ReadBytes(bytes, 8) IN IF ~lowerValue.ok THEN Fail ELSE
    LET upperValue == ReadBytes(lowerValue.rest, 8) IN IF ~upperValue.ok THEN Fail ELSE
    LET participantCount == ReadBytes(upperValue.rest, 4) IN IF ~participantCount.ok THEN Fail ELSE
    Ok([ lowerValue       |-> lowerValue.value,
         upperValue       |-> upperValue.value,
         participantCount |-> participantCount.value ], participantCount.rest)

ZeroWarrantBands ==
    [ lowerValue       |-> [i \in 1 .. 8 |-> 0],
      upperValue       |-> [i \in 1 .. 8 |-> 0],
      participantCount |-> [i \in 1 .. 4 |-> 0] ]

(* Warrant Bands at zero, then each field in turn at the values it is checked at *)
CheckedWarrantBands ==
    { ZeroWarrantBands }
        \cup { [ZeroWarrantBands EXCEPT !.lowerValue = one] : one \in Sample(8) }
        \cup { [ZeroWarrantBands EXCEPT !.upperValue = one] : one \in Sample(8) }
        \cup { [ZeroWarrantBands EXCEPT !.participantCount = one] : one \in Sample(4) }

(* A run of Warrant Bands, written one after another *)
RECURSIVE EncodeWarrantBandsList(_)
EncodeWarrantBandsList(messages) ==
    IF messages = << >>
    THEN << >>
    ELSE EncodeWarrantBands(Head(messages)) \o EncodeWarrantBandsList(Tail(messages))

(* As many Warrant Bands as the field that counts them says *)
RECURSIVE ReadWarrantBandsList(_, _)
ReadWarrantBandsList(bytes, count) ==
    IF count = 0
    THEN Ok(<< >>, bytes)
    ELSE LET one == DecodeWarrantBands(bytes)
         IN  IF ~one.ok THEN Fail
             ELSE LET more == ReadWarrantBandsList(one.rest, count - 1)
                  IN  IF ~more.ok THEN Fail
                      ELSE Ok(<<one.value>> \o more.value, more.rest)

(* One Warrant Bands of each kind, for the lists that carry them *)
OneWarrantBands == { ZeroWarrantBands }

(***************************************************************************)
(* Warrant Band Message                                                    *)
(***************************************************************************)

WarrantBandMessage ==
    [ businessDate       : Sample(4),
      warrantBandType    : Sample(4),
      productCode        : Sample(2),
      unreportedWarrants : Sample(8),
      warrantBands       : SampleLists(OneWarrantBands) ]

EncodeWarrantBandMessage(message) ==
    message.businessDate
        \o message.warrantBandType
        \o message.productCode
        \o message.unreportedWarrants
        \o EncodeUIntLE(Len(message.warrantBands), 4)
        \o EncodeWarrantBandsList(message.warrantBands)

DecodeWarrantBandMessage(bytes) ==
    LET businessDate == ReadBytes(bytes, 4) IN IF ~businessDate.ok THEN Fail ELSE
    LET warrantBandType == ReadBytes(businessDate.rest, 4) IN IF ~warrantBandType.ok THEN Fail ELSE
    LET productCode == ReadBytes(warrantBandType.rest, 2) IN IF ~productCode.ok THEN Fail ELSE
    LET unreportedWarrants == ReadBytes(productCode.rest, 8) IN IF ~unreportedWarrants.ok THEN Fail ELSE
    LET bandCount == ReadUIntLE(unreportedWarrants.rest, 4) IN IF ~bandCount.ok THEN Fail ELSE
    LET warrantBands == ReadWarrantBandsList(bandCount.rest, bandCount.value) IN IF ~warrantBands.ok THEN Fail ELSE
    Ok([ businessDate       |-> businessDate.value,
         warrantBandType    |-> warrantBandType.value,
         productCode        |-> productCode.value,
         unreportedWarrants |-> unreportedWarrants.value,
         warrantBands       |-> warrantBands.value ], warrantBands.rest)

ZeroWarrantBandMessage ==
    [ businessDate       |-> [i \in 1 .. 4 |-> 0],
      warrantBandType    |-> [i \in 1 .. 4 |-> 0],
      productCode        |-> [i \in 1 .. 2 |-> 0],
      unreportedWarrants |-> [i \in 1 .. 8 |-> 0],
      warrantBands       |-> << >> ]

(* Warrant Band Message at zero, then each field in turn at the values it is checked at *)
CheckedWarrantBandMessage ==
    { ZeroWarrantBandMessage }
        \cup { [ZeroWarrantBandMessage EXCEPT !.businessDate = one] : one \in Sample(4) }
        \cup { [ZeroWarrantBandMessage EXCEPT !.warrantBandType = one] : one \in Sample(4) }
        \cup { [ZeroWarrantBandMessage EXCEPT !.productCode = one] : one \in Sample(2) }
        \cup { [ZeroWarrantBandMessage EXCEPT !.unreportedWarrants = one] : one \in Sample(8) }
        \cup { [ZeroWarrantBandMessage EXCEPT !.warrantBands = one] : one \in SampleLists(OneWarrantBands) }

(***************************************************************************)
(* Trading Volume Message: 36 bytes                                        *)
(***************************************************************************)

TradingVolumeMessage ==
    [ businessDate    : Sample(4),
      tradeDate       : Sample(4),
      calculationType : Sample(1),
      instrumentId    : Sample(8),
      productCode     : Sample(2),
      contractCode    : Sample(12),
      contractType    : Sample(1),
      volume          : Sample(4) ]

EncodeTradingVolumeMessage(message) ==
    message.businessDate
        \o message.tradeDate
        \o message.calculationType
        \o message.instrumentId
        \o message.productCode
        \o message.contractCode
        \o message.contractType
        \o message.volume

DecodeTradingVolumeMessage(bytes) ==
    LET businessDate == ReadBytes(bytes, 4) IN IF ~businessDate.ok THEN Fail ELSE
    LET tradeDate == ReadBytes(businessDate.rest, 4) IN IF ~tradeDate.ok THEN Fail ELSE
    LET calculationType == ReadBytes(tradeDate.rest, 1) IN IF ~calculationType.ok THEN Fail ELSE
    LET instrumentId == ReadBytes(calculationType.rest, 8) IN IF ~instrumentId.ok THEN Fail ELSE
    LET productCode == ReadBytes(instrumentId.rest, 2) IN IF ~productCode.ok THEN Fail ELSE
    LET contractCode == ReadBytes(productCode.rest, 12) IN IF ~contractCode.ok THEN Fail ELSE
    LET contractType == ReadBytes(contractCode.rest, 1) IN IF ~contractType.ok THEN Fail ELSE
    LET volume == ReadBytes(contractType.rest, 4) IN IF ~volume.ok THEN Fail ELSE
    Ok([ businessDate    |-> businessDate.value,
         tradeDate       |-> tradeDate.value,
         calculationType |-> calculationType.value,
         instrumentId    |-> instrumentId.value,
         productCode     |-> productCode.value,
         contractCode    |-> contractCode.value,
         contractType    |-> contractType.value,
         volume          |-> volume.value ], volume.rest)

ZeroTradingVolumeMessage ==
    [ businessDate    |-> [i \in 1 .. 4 |-> 0],
      tradeDate       |-> [i \in 1 .. 4 |-> 0],
      calculationType |-> [i \in 1 .. 1 |-> 0],
      instrumentId    |-> [i \in 1 .. 8 |-> 0],
      productCode     |-> [i \in 1 .. 2 |-> 0],
      contractCode    |-> [i \in 1 .. 12 |-> 0],
      contractType    |-> [i \in 1 .. 1 |-> 0],
      volume          |-> [i \in 1 .. 4 |-> 0] ]

(* Trading Volume Message at zero, then each field in turn at the values it is checked at *)
CheckedTradingVolumeMessage ==
    { ZeroTradingVolumeMessage }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.businessDate = one] : one \in Sample(4) }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.tradeDate = one] : one \in Sample(4) }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.calculationType = one] : one \in Sample(1) }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.instrumentId = one] : one \in Sample(8) }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.productCode = one] : one \in Sample(2) }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.contractCode = one] : one \in Sample(12) }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.contractType = one] : one \in Sample(1) }
        \cup { [ZeroTradingVolumeMessage EXCEPT !.volume = one] : one \in Sample(4) }

(***************************************************************************)
(* Refresh Complete Message: 4 bytes                                       *)
(***************************************************************************)

RefreshCompleteMessage ==
    [ lastSeqNum : Sample(4) ]

EncodeRefreshCompleteMessage(message) ==
    message.lastSeqNum

DecodeRefreshCompleteMessage(bytes) ==
    LET lastSeqNum == ReadBytes(bytes, 4) IN IF ~lastSeqNum.ok THEN Fail ELSE
    Ok([ lastSeqNum |-> lastSeqNum.value ], lastSeqNum.rest)

ZeroRefreshCompleteMessage ==
    [ lastSeqNum |-> [i \in 1 .. 4 |-> 0] ]

(* Refresh Complete Message at zero, then each field in turn at the values it is checked at *)
CheckedRefreshCompleteMessage ==
    { ZeroRefreshCompleteMessage }
        \cup { [ZeroRefreshCompleteMessage EXCEPT !.lastSeqNum = one] : one \in Sample(4) }

(***************************************************************************)
(* Payload, selected by Msg Type                                           *)
(***************************************************************************)

SequenceResetMessageCode == 100  \* 0x64
OpenInterestMessageCode == 420  \* 0x1a4
OpenInterestBandMessageCode == 421  \* 0x1a5
PositionBandMessageCode == 422  \* 0x1a6
WarrantBandMessageCode == 423  \* 0x1a7
TradingVolumeMessageCode == 424  \* 0x1a8
RefreshCompleteMessageCode == 203  \* 0xcb

Payload ==
    [ tag : {SequenceResetMessageCode}, body : SequenceResetMessage ]
        \cup [ tag : {OpenInterestMessageCode}, body : OpenInterestMessage ]
        \cup [ tag : {OpenInterestBandMessageCode}, body : OpenInterestBandMessage ]
        \cup [ tag : {PositionBandMessageCode}, body : PositionBandMessage ]
        \cup [ tag : {WarrantBandMessageCode}, body : WarrantBandMessage ]
        \cup [ tag : {TradingVolumeMessageCode}, body : TradingVolumeMessage ]
        \cup [ tag : {RefreshCompleteMessageCode}, body : RefreshCompleteMessage ]

EncodePayload(message) ==
    CASE message.tag = SequenceResetMessageCode -> EncodeSequenceResetMessage(message.body)
      [] message.tag = OpenInterestMessageCode -> EncodeOpenInterestMessage(message.body)
      [] message.tag = OpenInterestBandMessageCode -> EncodeOpenInterestBandMessage(message.body)
      [] message.tag = PositionBandMessageCode -> EncodePositionBandMessage(message.body)
      [] message.tag = WarrantBandMessageCode -> EncodeWarrantBandMessage(message.body)
      [] message.tag = TradingVolumeMessageCode -> EncodeTradingVolumeMessage(message.body)
      [] message.tag = RefreshCompleteMessageCode -> EncodeRefreshCompleteMessage(message.body)

DecodePayload(tag, bytes) ==
    LET read ==
            CASE tag = SequenceResetMessageCode -> DecodeSequenceResetMessage(bytes)
              [] tag = OpenInterestMessageCode -> DecodeOpenInterestMessage(bytes)
              [] tag = OpenInterestBandMessageCode -> DecodeOpenInterestBandMessage(bytes)
              [] tag = PositionBandMessageCode -> DecodePositionBandMessage(bytes)
              [] tag = WarrantBandMessageCode -> DecodeWarrantBandMessage(bytes)
              [] tag = TradingVolumeMessageCode -> DecodeTradingVolumeMessage(bytes)
              [] tag = RefreshCompleteMessageCode -> DecodeRefreshCompleteMessage(bytes)
              [] OTHER -> Fail
    IN  IF ~read.ok THEN Fail ELSE Ok([tag |-> tag, body |-> read.value], read.rest)

ZeroPayload == [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]

(* Each Payload in turn, at the values the message it names is checked at *)
CheckedPayload ==
    { [tag |-> SequenceResetMessageCode, body |-> one] : one \in CheckedSequenceResetMessage }
        \cup { [tag |-> OpenInterestMessageCode, body |-> one] : one \in CheckedOpenInterestMessage }
        \cup { [tag |-> OpenInterestBandMessageCode, body |-> one] : one \in CheckedOpenInterestBandMessage }
        \cup { [tag |-> PositionBandMessageCode, body |-> one] : one \in CheckedPositionBandMessage }
        \cup { [tag |-> WarrantBandMessageCode, body |-> one] : one \in CheckedWarrantBandMessage }
        \cup { [tag |-> TradingVolumeMessageCode, body |-> one] : one \in CheckedTradingVolumeMessage }
        \cup { [tag |-> RefreshCompleteMessageCode, body |-> one] : one \in CheckedRefreshCompleteMessage }

(***************************************************************************)
(* Message                                                                 *)
(***************************************************************************)

Message ==
    [ msgSize : 0 .. 255,
      payload : Payload ]

EncodeMessage(message) ==
    EncodeUIntLE(message.msgSize, 2)
        \o EncodeUIntLE(message.payload.tag, 2)
        \o EncodePayload(message.payload)

DecodeMessage(bytes) ==
    LET msgSize == ReadUIntLE(bytes, 2) IN IF ~msgSize.ok THEN Fail ELSE
    LET msgType == ReadUIntLE(msgSize.rest, 2) IN IF ~msgType.ok THEN Fail ELSE
    LET payload == DecodePayload(msgType.value, msgType.rest) IN IF ~payload.ok THEN Fail ELSE
    Ok([ msgSize |-> msgSize.value,
         payload |-> payload.value ], payload.rest)

ZeroMessage ==
    [ msgSize |-> 0,
      payload |-> ZeroPayload ]

(* Message at zero, then each field in turn at the values it is checked at *)
CheckedMessage ==
    { ZeroMessage }
        \cup { [ZeroMessage EXCEPT !.msgSize = one] : one \in {0, 1, 255} }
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
    { [ZeroMessage EXCEPT !.payload = [tag |-> SequenceResetMessageCode, body |-> ZeroSequenceResetMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenInterestMessageCode, body |-> ZeroOpenInterestMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> OpenInterestBandMessageCode, body |-> ZeroOpenInterestBandMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> PositionBandMessageCode, body |-> ZeroPositionBandMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> WarrantBandMessageCode, body |-> ZeroWarrantBandMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> TradingVolumeMessageCode, body |-> ZeroTradingVolumeMessage]],
      [ZeroMessage EXCEPT !.payload = [tag |-> RefreshCompleteMessageCode, body |-> ZeroRefreshCompleteMessage]] }

(***************************************************************************)
(* Packet                                                                  *)
(***************************************************************************)

Packet ==
    [ pktSize  : Sample(2),
      filler   : Sample(1),
      seqNum   : Sample(4),
      sendTime : Sample(8),
      message  : SampleLists(OneMessage) ]

EncodePacket(message) ==
    message.pktSize
        \o EncodeUIntBE(Len(message.message), 1)
        \o message.filler
        \o message.seqNum
        \o message.sendTime
        \o EncodeMessageList(message.message)

DecodePacket(bytes) ==
    LET pktSize == ReadBytes(bytes, 2) IN IF ~pktSize.ok THEN Fail ELSE
    LET msgCount == ReadUIntBE(pktSize.rest, 1) IN IF ~msgCount.ok THEN Fail ELSE
    LET filler == ReadBytes(msgCount.rest, 1) IN IF ~filler.ok THEN Fail ELSE
    LET seqNum == ReadBytes(filler.rest, 4) IN IF ~seqNum.ok THEN Fail ELSE
    LET sendTime == ReadBytes(seqNum.rest, 8) IN IF ~sendTime.ok THEN Fail ELSE
    LET message == ReadMessageList(sendTime.rest, msgCount.value) IN IF ~message.ok THEN Fail ELSE
    Ok([ pktSize  |-> pktSize.value,
         filler   |-> filler.value,
         seqNum   |-> seqNum.value,
         sendTime |-> sendTime.value,
         message  |-> message.value ], message.rest)

ZeroPacket ==
    [ pktSize  |-> [i \in 1 .. 2 |-> 0],
      filler   |-> [i \in 1 .. 1 |-> 0],
      seqNum   |-> [i \in 1 .. 4 |-> 0],
      sendTime |-> [i \in 1 .. 8 |-> 0],
      message  |-> << >> ]

(* Packet at zero, then each field in turn at the values it is checked at *)
CheckedPacket ==
    { ZeroPacket }
        \cup { [ZeroPacket EXCEPT !.pktSize = one] : one \in Sample(2) }
        \cup { [ZeroPacket EXCEPT !.filler = one] : one \in Sample(1) }
        \cup { [ZeroPacket EXCEPT !.seqNum = one] : one \in Sample(4) }
        \cup { [ZeroPacket EXCEPT !.sendTime = one] : one \in Sample(8) }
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

(* Every Sequence Reset Message decodes back to what was encoded, and leaves nothing over *)
RoundTripSequenceResetMessage ==
    \A message \in CheckedSequenceResetMessage :
        LET read == DecodeSequenceResetMessage(EncodeSequenceResetMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open Interest Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenInterestMessage ==
    \A message \in CheckedOpenInterestMessage :
        LET read == DecodeOpenInterestMessage(EncodeOpenInterestMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Date Bands decodes back to what was encoded, and leaves nothing over *)
RoundTripDateBands ==
    \A message \in CheckedDateBands :
        LET read == DecodeDateBands(EncodeDateBands(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Open Interest Band Message decodes back to what was encoded, and leaves nothing over *)
RoundTripOpenInterestBandMessage ==
    \A message \in CheckedOpenInterestBandMessage :
        LET read == DecodeOpenInterestBandMessage(EncodeOpenInterestBandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Prompt Dates decodes back to what was encoded, and leaves nothing over *)
RoundTripLongPromptDates ==
    \A message \in CheckedLongPromptDates :
        LET read == DecodeLongPromptDates(EncodeLongPromptDates(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Long Position Bands decodes back to what was encoded, and leaves nothing over *)
RoundTripLongPositionBands ==
    \A message \in CheckedLongPositionBands :
        LET read == DecodeLongPositionBands(EncodeLongPositionBands(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Prompt Dates decodes back to what was encoded, and leaves nothing over *)
RoundTripShortPromptDates ==
    \A message \in CheckedShortPromptDates :
        LET read == DecodeShortPromptDates(EncodeShortPromptDates(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Short Position Bands decodes back to what was encoded, and leaves nothing over *)
RoundTripShortPositionBands ==
    \A message \in CheckedShortPositionBands :
        LET read == DecodeShortPositionBands(EncodeShortPositionBands(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Position Band Message decodes back to what was encoded, and leaves nothing over *)
RoundTripPositionBandMessage ==
    \A message \in CheckedPositionBandMessage :
        LET read == DecodePositionBandMessage(EncodePositionBandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Warrant Bands decodes back to what was encoded, and leaves nothing over *)
RoundTripWarrantBands ==
    \A message \in CheckedWarrantBands :
        LET read == DecodeWarrantBands(EncodeWarrantBands(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Warrant Band Message decodes back to what was encoded, and leaves nothing over *)
RoundTripWarrantBandMessage ==
    \A message \in CheckedWarrantBandMessage :
        LET read == DecodeWarrantBandMessage(EncodeWarrantBandMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Trading Volume Message decodes back to what was encoded, and leaves nothing over *)
RoundTripTradingVolumeMessage ==
    \A message \in CheckedTradingVolumeMessage :
        LET read == DecodeTradingVolumeMessage(EncodeTradingVolumeMessage(message))
        IN  /\ read.ok
            /\ read.value = message
            /\ read.rest = << >>

(* Every Refresh Complete Message decodes back to what was encoded, and leaves nothing over *)
RoundTripRefreshCompleteMessage ==
    \A message \in CheckedRefreshCompleteMessage :
        LET read == DecodeRefreshCompleteMessage(EncodeRefreshCompleteMessage(message))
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

(* A Payload is selected by the Msg Type it is written under *)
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

(* Sequence Reset Message laid out: what each field holds, and the bytes the model sends it as *)
LaidSequenceResetMessage ==
    << [ value |-> [ newSeqNo |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Sequence Reset Message writes every byte where the model places it, and reads it from there *)
LayoutSequenceResetMessage ==
    \A at \in DOMAIN LaidSequenceResetMessage :
        LET laid == LaidSequenceResetMessage[at]
            read == DecodeSequenceResetMessage(laid.sent)
        IN  /\ EncodeSequenceResetMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Interest Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenInterestMessage ==
    << [ value |-> [ businessDate     |-> Placed(1, 4),
                     openInterestType |-> Placed(5, 1),
                     instrumentId     |-> Placed(6, 8),
                     productCode      |-> Placed(14, 2),
                     contractCode     |-> Placed(16, 12),
                     contractType     |-> Placed(28, 1),
                     volume           |-> Placed(29, 4) ],
         sent  |-> Placed(1, 32) ] >>

(* Open Interest Message writes every byte where the model places it, and reads it from there *)
LayoutOpenInterestMessage ==
    \A at \in DOMAIN LaidOpenInterestMessage :
        LET laid == LaidOpenInterestMessage[at]
            read == DecodeOpenInterestMessage(laid.sent)
        IN  /\ EncodeOpenInterestMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Date Bands laid out: what each field holds, and the bytes the model sends it as *)
LaidDateBands ==
    << [ value |-> [ fromDate |-> Placed(1, 4),
                     toDate   |-> Placed(5, 4),
                     volume   |-> Placed(9, 4) ],
         sent  |-> Placed(1, 12) ] >>

(* Date Bands writes every byte where the model places it, and reads it from there *)
LayoutDateBands ==
    \A at \in DOMAIN LaidDateBands :
        LET laid == LaidDateBands[at]
            read == DecodeDateBands(laid.sent)
        IN  /\ EncodeDateBands(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Open Interest Band Message laid out: what each field holds, and the bytes the model sends it as *)
LaidOpenInterestBandMessage ==
    << [ value |-> [ businessDate |-> Placed(1, 4),
                     productCode  |-> Placed(5, 2),
                     contractCode |-> Placed(7, 12),
                     contractType |-> Placed(19, 1),
                     currencyCode |-> Placed(20, 3),
                     dateBands    |-> <<LaidDateBands[1].value, LaidDateBands[1].value>> ],
         sent  |-> Placed(1, 22) \o <<2, 0, 0, 0>> \o LaidDateBands[1].sent \o LaidDateBands[1].sent ] >>

(* Open Interest Band Message writes every byte where the model places it, and reads it from there *)
LayoutOpenInterestBandMessage ==
    \A at \in DOMAIN LaidOpenInterestBandMessage :
        LET laid == LaidOpenInterestBandMessage[at]
            read == DecodeOpenInterestBandMessage(laid.sent)
        IN  /\ EncodeOpenInterestBandMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Prompt Dates laid out: what each field holds, and the bytes the model sends it as *)
LaidLongPromptDates ==
    << [ value |-> [ promptDateLabel  |-> Placed(1, 6),
                     expiryDate       |-> Placed(7, 4),
                     participantCount |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Long Prompt Dates writes every byte where the model places it, and reads it from there *)
LayoutLongPromptDates ==
    \A at \in DOMAIN LaidLongPromptDates :
        LET laid == LaidLongPromptDates[at]
            read == DecodeLongPromptDates(laid.sent)
        IN  /\ EncodeLongPromptDates(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Long Position Bands laid out: what each field holds, and the bytes the model sends it as *)
LaidLongPositionBands ==
    << [ value |-> [ longPositionLowerValue |-> Placed(1, 8),
                     longPositionUpperValue |-> Placed(9, 8),
                     longPromptDates        |-> <<LaidLongPromptDates[1].value, LaidLongPromptDates[1].value>> ],
         sent  |-> Placed(1, 16) \o <<2, 0, 0, 0>> \o LaidLongPromptDates[1].sent \o LaidLongPromptDates[1].sent ] >>

(* Long Position Bands writes every byte where the model places it, and reads it from there *)
LayoutLongPositionBands ==
    \A at \in DOMAIN LaidLongPositionBands :
        LET laid == LaidLongPositionBands[at]
            read == DecodeLongPositionBands(laid.sent)
        IN  /\ EncodeLongPositionBands(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Prompt Dates laid out: what each field holds, and the bytes the model sends it as *)
LaidShortPromptDates ==
    << [ value |-> [ promptDateLabel  |-> Placed(1, 6),
                     expiryDate       |-> Placed(7, 4),
                     participantCount |-> Placed(11, 4) ],
         sent  |-> Placed(1, 14) ] >>

(* Short Prompt Dates writes every byte where the model places it, and reads it from there *)
LayoutShortPromptDates ==
    \A at \in DOMAIN LaidShortPromptDates :
        LET laid == LaidShortPromptDates[at]
            read == DecodeShortPromptDates(laid.sent)
        IN  /\ EncodeShortPromptDates(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Short Position Bands laid out: what each field holds, and the bytes the model sends it as *)
LaidShortPositionBands ==
    << [ value |-> [ shortPositionLowerValue |-> Placed(1, 8),
                     shortPositionUpperValue |-> Placed(9, 8),
                     shortPromptDates        |-> <<LaidShortPromptDates[1].value, LaidShortPromptDates[1].value>> ],
         sent  |-> Placed(1, 16) \o <<2, 0, 0, 0>> \o LaidShortPromptDates[1].sent \o LaidShortPromptDates[1].sent ] >>

(* Short Position Bands writes every byte where the model places it, and reads it from there *)
LayoutShortPositionBands ==
    \A at \in DOMAIN LaidShortPositionBands :
        LET laid == LaidShortPositionBands[at]
            read == DecodeShortPositionBands(laid.sent)
        IN  /\ EncodeShortPositionBands(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Position Band Message laid out: what each field holds, and the bytes the model sends it as *)
LaidPositionBandMessage ==
    << [ value |-> [ businessDate       |-> Placed(1, 4),
                     productCode        |-> Placed(5, 2),
                     longPositionBands  |-> <<LaidLongPositionBands[1].value, LaidLongPositionBands[1].value>>,
                     shortPositionBands |-> <<LaidShortPositionBands[1].value, LaidShortPositionBands[1].value>> ],
         sent  |-> Placed(1, 6) \o <<2, 0, 0, 0, 2, 0, 0, 0>> \o LaidLongPositionBands[1].sent \o LaidLongPositionBands[1].sent \o LaidShortPositionBands[1].sent \o LaidShortPositionBands[1].sent ] >>

(* Position Band Message writes every byte where the model places it, and reads it from there *)
LayoutPositionBandMessage ==
    \A at \in DOMAIN LaidPositionBandMessage :
        LET laid == LaidPositionBandMessage[at]
            read == DecodePositionBandMessage(laid.sent)
        IN  /\ EncodePositionBandMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Warrant Bands laid out: what each field holds, and the bytes the model sends it as *)
LaidWarrantBands ==
    << [ value |-> [ lowerValue       |-> Placed(1, 8),
                     upperValue       |-> Placed(9, 8),
                     participantCount |-> Placed(17, 4) ],
         sent  |-> Placed(1, 20) ] >>

(* Warrant Bands writes every byte where the model places it, and reads it from there *)
LayoutWarrantBands ==
    \A at \in DOMAIN LaidWarrantBands :
        LET laid == LaidWarrantBands[at]
            read == DecodeWarrantBands(laid.sent)
        IN  /\ EncodeWarrantBands(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Warrant Band Message laid out: what each field holds, and the bytes the model sends it as *)
LaidWarrantBandMessage ==
    << [ value |-> [ businessDate       |-> Placed(1, 4),
                     warrantBandType    |-> Placed(5, 4),
                     productCode        |-> Placed(9, 2),
                     unreportedWarrants |-> Placed(11, 8),
                     warrantBands       |-> <<LaidWarrantBands[1].value, LaidWarrantBands[1].value>> ],
         sent  |-> Placed(1, 18) \o <<2, 0, 0, 0>> \o LaidWarrantBands[1].sent \o LaidWarrantBands[1].sent ] >>

(* Warrant Band Message writes every byte where the model places it, and reads it from there *)
LayoutWarrantBandMessage ==
    \A at \in DOMAIN LaidWarrantBandMessage :
        LET laid == LaidWarrantBandMessage[at]
            read == DecodeWarrantBandMessage(laid.sent)
        IN  /\ EncodeWarrantBandMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Trading Volume Message laid out: what each field holds, and the bytes the model sends it as *)
LaidTradingVolumeMessage ==
    << [ value |-> [ businessDate    |-> Placed(1, 4),
                     tradeDate       |-> Placed(5, 4),
                     calculationType |-> Placed(9, 1),
                     instrumentId    |-> Placed(10, 8),
                     productCode     |-> Placed(18, 2),
                     contractCode    |-> Placed(20, 12),
                     contractType    |-> Placed(32, 1),
                     volume          |-> Placed(33, 4) ],
         sent  |-> Placed(1, 36) ] >>

(* Trading Volume Message writes every byte where the model places it, and reads it from there *)
LayoutTradingVolumeMessage ==
    \A at \in DOMAIN LaidTradingVolumeMessage :
        LET laid == LaidTradingVolumeMessage[at]
            read == DecodeTradingVolumeMessage(laid.sent)
        IN  /\ EncodeTradingVolumeMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Refresh Complete Message laid out: what each field holds, and the bytes the model sends it as *)
LaidRefreshCompleteMessage ==
    << [ value |-> [ lastSeqNum |-> Placed(1, 4) ],
         sent  |-> Placed(1, 4) ] >>

(* Refresh Complete Message writes every byte where the model places it, and reads it from there *)
LayoutRefreshCompleteMessage ==
    \A at \in DOMAIN LaidRefreshCompleteMessage :
        LET laid == LaidRefreshCompleteMessage[at]
            read == DecodeRefreshCompleteMessage(laid.sent)
        IN  /\ EncodeRefreshCompleteMessage(laid.value) = laid.sent
            /\ read.ok
            /\ read.value = laid.value
            /\ read.rest = << >>

(* Message laid out: what each field holds, and the bytes the model sends it as *)
LaidMessage ==
    LET first ==
            [ msgSize |-> 513,
              payload |-> [tag |-> SequenceResetMessageCode, body |-> LaidSequenceResetMessage[1].value] ]
    IN
    << [ value |-> first,
         sent  |-> <<1, 2, 100, 0>> \o LaidSequenceResetMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OpenInterestMessageCode, body |-> LaidOpenInterestMessage[1].value]],
         sent  |-> <<1, 2, 164, 1>> \o LaidOpenInterestMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> OpenInterestBandMessageCode, body |-> LaidOpenInterestBandMessage[1].value]],
         sent  |-> <<1, 2, 165, 1>> \o LaidOpenInterestBandMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> PositionBandMessageCode, body |-> LaidPositionBandMessage[1].value]],
         sent  |-> <<1, 2, 166, 1>> \o LaidPositionBandMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> WarrantBandMessageCode, body |-> LaidWarrantBandMessage[1].value]],
         sent  |-> <<1, 2, 167, 1>> \o LaidWarrantBandMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> TradingVolumeMessageCode, body |-> LaidTradingVolumeMessage[1].value]],
         sent  |-> <<1, 2, 168, 1>> \o LaidTradingVolumeMessage[1].sent ],
       [ value |-> [first EXCEPT !.payload = [tag |-> RefreshCompleteMessageCode, body |-> LaidRefreshCompleteMessage[1].value]],
         sent  |-> <<1, 2, 203, 0>> \o LaidRefreshCompleteMessage[1].sent ] >>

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
    << [ value |-> [ pktSize  |-> Placed(1, 2),
                     filler   |-> Placed(4, 1),
                     seqNum   |-> Placed(5, 4),
                     sendTime |-> Placed(9, 8),
                     message  |-> <<LaidMessage[1].value, LaidMessage[2].value>> ],
         sent  |-> Placed(1, 2) \o <<2>> \o Placed(4, 13) \o LaidMessage[1].sent \o LaidMessage[2].sent ] >>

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
